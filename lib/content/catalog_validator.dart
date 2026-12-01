// Prüfung des Inhaltskatalogs (reines Dart).
//
// Plan: docs/technik/UMSETZUNGSPLAN_LEBENSKOMPASS.md §3.2.
// - `errors`: strukturelle Fehler. Ein Katalog mit Fehlern wird nicht
//   geladen.
// - `releaseBlockers`: Inhalte, die vor einer Veröffentlichung fachlich
//   geprüft oder redaktionell überarbeitet werden müssen (FP1, FP7, FP8).
//   Sie verhindern nicht das Laden in der Entwicklung, aber den
//   Release-Test.

import '../reflection/model/catalog.dart';
import '../reflection/model/vocabulary.dart';

final class CatalogValidationReport {
  const CatalogValidationReport(this.errors, this.releaseBlockers);

  final List<String> errors;
  final List<String> releaseBlockers;

  bool get isValid => errors.isEmpty;
  bool get isReleasable => errors.isEmpty && releaseBlockers.isEmpty;
}

/// Höchstzahl Fragen je Vertiefungspfad (TXT 13.1, RM §7.1: max. 2–3).
const int maxPathLength = 3;

CatalogValidationReport validateCatalog(Catalog catalog) {
  final errors = <String>[];
  final blockers = <String>[];

  // 1. Eindeutige IDs über alle Eintragsarten.
  final seen = <String>{};
  void claim(String id) {
    if (!seen.add(id)) errors.add('Doppelte ID: $id');
  }

  for (final q in catalog.questions) {
    claim(q.id);
  }
  for (final o in catalog.options) {
    claim(o.id);
  }
  for (final p in catalog.paths) {
    claim(p.id);
  }
  for (final i in catalog.ideas) {
    claim(i.id);
  }
  for (final h in catalog.helpResources) {
    claim(h.id);
  }

  // 2. Fragen.
  final referencedOptions = <String>{};
  final ranksPerCell = <String, Set<int>>{};
  for (final q in catalog.questions) {
    for (final optionId in q.optionIds) {
      referencedOptions.add(optionId);
      if (catalog.option(optionId) == null) {
        errors.add('${q.id}: unbekannte Option $optionId');
      }
    }
    final needsOptions = q.answerType != AnswerType.freeText;
    if (needsOptions && q.optionIds.isEmpty) {
      errors.add('${q.id}: Antworttyp ${q.answerType.code} ohne Optionen');
    }
    if (!needsOptions && q.optionIds.isNotEmpty) {
      errors.add('${q.id}: Freitextfrage mit Optionen');
    }
    if (q.kind == QuestionKind.core) {
      if (q.area == null || q.perspective == null || q.rank == null) {
        errors.add('${q.id}: Kernfrage ohne Bereich, Perspektive oder Rang');
      } else if (!q.meta.deprecated) {
        final cell = '${q.area!.code}.${q.perspective!.code}';
        if (!(ranksPerCell[cell] ??= {}).add(q.rank!)) {
          errors.add('${q.id}: Rang ${q.rank} in Zelle $cell doppelt');
        }
      }
    }
    if (q.text.trim().isEmpty) errors.add('${q.id}: leerer Fragetext');
  }

  // 3. Jede der 70 Zellen hat eine eigenständige Kernfrage.
  for (final area in LifeArea.values) {
    for (final perspective in Perspective.values) {
      final standalone = catalog
          .coreQuestions(area, perspective)
          .where((q) => !q.followUp);
      if (standalone.isEmpty) {
        errors.add('Zelle ${area.code}.${perspective.code}: keine Kernfrage');
      }
    }
  }

  // 4. Optionen.
  for (final o in catalog.options) {
    if (o.deepeningPathId != null && catalog.path(o.deepeningPathId!) == null) {
      errors.add('${o.id}: unbekannter Pfad ${o.deepeningPathId}');
    }
    if (!o.meta.deprecated && !referencedOptions.contains(o.id)) {
      errors.add('${o.id}: von keiner Frage verwendet');
    }
    if (o.label.trim().isEmpty) errors.add('${o.id}: leeres Label');
  }

  // 4a. Zurückgezogene Optionen bleiben als `deprecated` lesbar.
  for (final q in catalog.questions) {
    for (final id in q.retiredOptionIds) {
      final o = catalog.option(id);
      if (o == null) {
        errors.add('${q.id}: zurückgezogene Option $id fehlt');
      } else if (!o.meta.deprecated) {
        errors.add('${q.id}: zurückgezogene Option $id ist nicht deprecated');
      } else if (q.optionIds.contains(id)) {
        errors.add('${q.id}: zurückgezogene Option $id wird noch angeboten');
      }
    }
  }

  // 5. Pfade.
  for (final p in catalog.paths) {
    if (p.questionIds.isEmpty) errors.add('${p.id}: Pfad ohne Fragen');
    if (p.questionIds.length > maxPathLength) {
      errors.add('${p.id}: mehr als $maxPathLength Fragen');
    }
    for (final qid in p.questionIds) {
      if (catalog.question(qid) == null) {
        errors.add('${p.id}: unbekannte Frage $qid');
      }
    }
    for (final oid in p.triggerOptionIds) {
      final option = catalog.option(oid);
      if (option == null) {
        errors.add('${p.id}: unbekannte Auslöser-Option $oid');
      } else if (option.deepeningPathId != p.id) {
        errors.add('${p.id}: Auslöser $oid verweist nicht auf diesen Pfad');
      }
    }
  }

  // 6. Hilfehinweise: mindestens ein allgemeiner Hinweis.
  if (!catalog.helpResources.any((h) => h.areas.isEmpty)) {
    errors.add('Kein allgemeiner Hilfehinweis vorhanden');
  }

  // Release-Blocker: sicherheitsrelevante, ungeprüfte Inhalte (FP1, FP7).
  for (final o in catalog.options) {
    if (o.protection != ProtectionTag.none &&
        o.meta.reviewStatus == ReviewStatus.provisional) {
      blockers.add('${o.id}: Schutzmerkmal ${o.protection.code} ungeprüft');
    }
  }
  for (final q in catalog.questions) {
    if (q.kind == QuestionKind.safety &&
        q.meta.reviewStatus == ReviewStatus.provisional) {
      blockers.add('${q.id}: Schutzprüfung ungeprüft');
    }
  }
  for (final h in catalog.helpResources) {
    if (h.meta.reviewStatus == ReviewStatus.provisional) {
      blockers.add('${h.id}: Hilfehinweis ungeprüft');
    }
  }
  // Redaktionell nicht überarbeitete Inhalte.
  final drafts = [
    ...catalog.questions
        .where((e) => e.meta.editorial == EditorialStatus.draft)
        .map((e) => e.id),
    ...catalog.options
        .where((e) => e.meta.editorial == EditorialStatus.draft)
        .map((e) => e.id),
    ...catalog.paths
        .where((e) => e.meta.editorial == EditorialStatus.draft)
        .map((e) => e.id),
  ];
  if (drafts.isNotEmpty) {
    blockers.add(
      '${drafts.length} Einträge noch im redaktionellen Entwurf '
      '(z. B. ${drafts.first})',
    );
  }

  return CatalogValidationReport(
    List.unmodifiable(errors),
    List.unmodifiable(blockers),
  );
}

/// Inhaltliche Mindestanforderungen K1–K5 (PO-Auftrag 2026-11-29). Liefert
/// die Abweichungen; ein Test verlangt eine leere Liste.
List<String> checkContentMinimums(Catalog catalog) {
  final issues = <String>[];
  final live = catalog.questions.where((q) => !q.meta.deprecated).toList();
  final core = live.where((q) => q.kind == QuestionKind.core).toList();
  final areaCore = core.where((q) => q.area != null).toList();
  AnswerOption? opt(String id) => catalog.option(id);

  // K1: höchstens 40 % reine Freitext-Kernfragen.
  final free = areaCore.where((q) => q.optionIds.isEmpty).length;
  if (free * 100 > areaCore.length * 40) {
    issues.add('K1: $free von ${areaCore.length} Kernfragen ohne Optionen');
  }
  // K1: mindestens zwei Fragen mit Optionen je Zelle.
  for (final area in LifeArea.values) {
    for (final p in Perspective.values) {
      final n = live
          .where(
            (q) =>
                q.area == area &&
                q.perspective == p &&
                q.optionIds.isNotEmpty &&
                (q.kind == QuestionKind.core ||
                    q.kind == QuestionKind.deepening),
          )
          .length;
      if (n < 2) issues.add('K1: ${area.code}.${p.code} hat $n Fragen');
    }
  }
  // K1: ergänzte Kernfragen 4–8 Optionen plus „Etwas anderes“.
  for (final q in areaCore.where((q) => (q.rank ?? 0) > 0)) {
    if (q.optionIds.isEmpty) continue;
    final options = [for (final id in q.optionIds) ?opt(id)];
    final regular = options.where((o) => !o.isOther).length;
    if (regular < 4 || regular > 8) {
      issues.add('K1: ${q.id} hat $regular Optionen');
    }
    if (!options.any((o) => o.isOther)) {
      issues.add('K1: ${q.id} ohne „Etwas anderes“');
    }
  }
  // K2: Grundbedürfnisse in jeder Bedürfnisfrage mit Optionen.
  const base = [
    NeedCategory.autonomy,
    NeedCategory.competence,
    NeedCategory.connectedness,
  ];
  for (final q in areaCore.where(
    (q) => q.perspective == Perspective.needs && q.optionIds.isNotEmpty,
  )) {
    final needs = {for (final id in q.optionIds) ...?opt(id)?.needs};
    for (final n in base) {
      if (!needs.contains(n)) issues.add('K2: ${q.id} ohne ${n.code}');
    }
  }
  // Optionen je Bereich (über die Fragen der Zelle).
  final byArea = <LifeArea, Set<AnswerOption>>{};
  for (final q in live.where((q) => q.area != null)) {
    for (final id in q.optionIds) {
      final o = opt(id);
      if (o != null && !o.meta.deprecated) {
        (byArea[q.area!] ??= {}).add(o);
      }
    }
  }
  for (final area in LifeArea.values) {
    final options = byArea[area] ?? const <AnswerOption>{};
    // K3: mindestens 4 Optionen mit Querverbindung.
    final cross = options.where((o) => o.crossLinks.isNotEmpty).length;
    if (cross < 4) issues.add('K3: ${area.code} hat $cross Querverbindungen');
    // K4: Bereiche 4–10 mit mindestens 2 Paaren, beide Pole wählbar.
    if (area.index >= 3) {
      final poles = <TensionPair, Set<TensionPole>>{};
      for (final o in options) {
        for (final t in o.tensions) {
          (poles[t.pair] ??= {}).add(t.pole);
        }
      }
      final pairs = poles.values
          .where((s) => s.contains(TensionPole.a) && s.contains(TensionPole.b))
          .length;
      if (pairs < 2) issues.add('K4: ${area.code} hat $pairs Spannungspaare');
    }
  }
  // K5: Ideen.
  final ideas = catalog.ideas.where((i) => !i.meta.deprecated).toList();
  for (final area in LifeArea.values) {
    final own = ideas.where((i) => i.area == area).toList();
    if (own.length < 12) issues.add('K5: ${area.code} hat ${own.length} Ideen');
    final dirs = own.map((i) => i.direction).toSet();
    for (final d in [
      PossibilityDirection.m3Reduce,
      PossibilityDirection.m7Keep,
    ]) {
      if (!dirs.contains(d)) issues.add('K5: ${area.code} ohne ${d.code}');
    }
  }
  final low = ideas.where((i) => i.lowThreshold).length;
  if (low * 3 < ideas.length) {
    issues.add('K5: nur $low von ${ideas.length} Ideen niedrigschwellig');
  }
  for (final i in ideas) {
    if (i.direction == null) issues.add('K5: ${i.id} ohne Richtung');
    final t = i.text.toLowerCase();
    if (t.startsWith('du ') || t.contains('solltest') || t.contains('musst')) {
      issues.add('K5: ${i.id} imperativ');
    }
  }
  return issues;
}
