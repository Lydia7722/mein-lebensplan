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
