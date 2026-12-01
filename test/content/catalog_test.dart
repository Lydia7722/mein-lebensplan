import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/content/catalog_validator.dart';
import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

Catalog _loadFromDisk() =>
    parseCatalog(File(catalogAssetPath).readAsStringSync());

void main() {
  late Catalog catalog;

  setUpAll(() {
    catalog = _loadFromDisk();
  });

  test('Katalog ist strukturell gültig', () {
    final report = validateCatalog(catalog);
    expect(report.errors, isEmpty);
  });

  test('alle zehn Bereiche und sieben Perspektiven haben Kernfragen', () {
    for (final area in LifeArea.values) {
      for (final perspective in Perspective.values) {
        expect(
          catalog.coreQuestions(area, perspective),
          isNotEmpty,
          reason: '${area.code}.${perspective.code}',
        );
      }
    }
  });

  test('jede Kernfrage mit rank 0 hat Optionen inkl. „Etwas anderes“', () {
    for (final q in catalog.questions.where(
      (q) => q.kind == QuestionKind.core && q.rank == 0,
    )) {
      final options = q.optionIds.map(catalog.option).toList();
      expect(options, isNotEmpty, reason: q.id);
      expect(options.any((o) => o!.isOther), isTrue, reason: q.id);
    }
  });

  test('Präzisierung 1: Folgefragen unter den Kernfragen sind über einen '
      'ausgelösten Pfad erreichbar', () {
    // Eigenständige Kernfragen wählt Free nach Plan §4.5 aus (geprüft in S2
    // mit selectCoreQuestion). Folgefragen wie „Warum ist dir das wichtig?“
    // sind nur als Pfadschritt sinnvoll und müssen deshalb in einem Pfad
    // stehen, den eine Option auslöst.
    final triggeredPathQuestions = {
      for (final p in catalog.paths)
        if (p.triggerOptionIds.isNotEmpty || p.triggerTensionPair != null)
          ...p.questionIds,
    };
    for (final q in catalog.questions.where(
      (q) => q.kind == QuestionKind.core && q.followUp,
    )) {
      expect(triggeredPathQuestions, contains(q.id), reason: q.id);
    }
  });

  test('die zwölf Vertiefungspfade der Recherche sind angebunden', () {
    final researchPaths = catalog.paths
        .where((p) => p.meta.source.startsWith('TXT'))
        .toList();
    expect(researchPaths.where((p) => !p.id.endsWith('.why')), hasLength(12));
    for (final p in researchPaths) {
      expect(
        p.triggerOptionIds.isNotEmpty || p.triggerTensionPair != null,
        isTrue,
        reason: p.id,
      );
    }
  });

  test('Schutzsignal nie in der Perspektive Erleben (P3)', () {
    final experienceOptionIds = {
      for (final q in catalog.questions)
        if (q.perspective == Perspective.experience) ...q.optionIds,
    };
    for (final id in experienceOptionIds) {
      expect(
        catalog.option(id)!.protection,
        isNot(ProtectionTag.signal),
        reason: id,
      );
    }
  });

  test('Situation schließt nicht auf Erleben (RM 3.1)', () {
    const neutral = [
      'Es ist eng, aber derzeit machbar.',
      'Meine Gesundheit ist derzeit stabil.',
      'Ich bin arbeitslos oder suche Arbeit.',
    ];
    for (final label in neutral) {
      final option = catalog.options.firstWhere((o) => o.label == label);
      expect(option.burden, BurdenTag.none, reason: label);
    }
  });

  test('alle Bereiche sind redaktionell überarbeitet (K8)', () {
    for (final q in catalog.questions) {
      expect(q.meta.editorial, EditorialStatus.edited, reason: q.id);
    }
  });

  test('Mindestanforderungen K1–K5 (PO-Auftrag 2026-11-29)', () {
    expect(checkContentMinimums(catalog), isEmpty);
  });

  test('Aufteilung von o.love.situation.05 (2026-12-01, FP)', () {
    final q = catalog.question('q.love.situation.1')!;
    final old = catalog.option('o.love.situation.05')!;
    expect(old.meta.deprecated, isTrue);
    expect(q.optionIds, isNot(contains(old.id)));
    expect(q.retiredOptionIds, [old.id]);
    final labels = {
      for (final id in q.optionIds) catalog.option(id)!.label: id,
    };
    final separation = catalog.option(labels['Ich erlebe eine Trennung.']!)!;
    final grief = catalog.option(labels['Ich trauere um einen Menschen.']!)!;
    expect(separation.lifeSituation, LifeSituationType.separation);
    expect(grief.lifeSituation, LifeSituationType.grief);
    for (final o in [separation, grief]) {
      expect(o.protection, ProtectionTag.sensitive);
      expect(o.meta.reviewStatus, ReviewStatus.provisional);
      expect(o.id, isNot(old.id));
    }
    expect(catalog.options.last.id, isNotEmpty);
    expect(catalog.option('o.love.situation.11')!.isOther, isTrue);
    expect(q.optionIds.last, 'o.love.situation.11');
  });

  test('Metadaten-Korrekturen 2026-12-01 (FP)', () {
    final loss = catalog.option('o.meaning.situation.04')!;
    expect(loss.lifeSituation, isNull);
    expect(loss.protection, ProtectionTag.sensitive);
    final mostly = catalog.option('o.safety.love.mostly')!;
    expect(mostly.protection, ProtectionTag.sensitive);
    expect(mostly.meta.reviewStatus, ReviewStatus.provisional);
  });

  test('K7: „Gewalt und Bedrohung“ nennt beide Hilfetelefone', () {
    final h = catalog.helpResources.firstWhere((h) => h.id == 'h.violence');
    expect(h.title, 'Gewalt und Bedrohung');
    expect(h.contact, contains('116 016'));
    expect(h.contact, contains('0800 123 99 00'));
    expect(h.text, contains('Mo–Do 8–20 Uhr, Fr 8–15 Uhr'));
    expect(h.meta.reviewStatus, ReviewStatus.provisional);
  });

  test('Katalog ist reproduzierbar serialisierbar', () {
    final roundTrip = Catalog.fromJson(
      jsonDecode(jsonEncode(catalog.toJson())) as Map<String, dynamic>,
    );
    expect(jsonEncode(roundTrip.toJson()), jsonEncode(catalog.toJson()));
  });

  test('keine je vergebene ID verschwindet (ID-Register)', () {
    final registry = File(
      'tool/catalog/id_registry.txt',
    ).readAsLinesSync().where((l) => l.isNotEmpty).toSet();
    final missing = registry.difference(catalog.allIds);
    expect(missing, isEmpty);
  });

  test('Release-Test: ungeprüfte sicherheitsrelevante Inhalte blockieren', () {
    final report = validateCatalog(catalog);
    // Solange die fachliche Prüfung aussteht, muss der Release-Test
    // anschlagen. Dieser Test kehrt sich nach der Prüfung um.
    expect(report.isReleasable, isFalse);
    expect(
      report.releaseBlockers.any((b) => b.contains('Hilfehinweis')),
      isTrue,
    );
  });

  test('Validator erkennt Strukturfehler', () {
    final broken = Catalog(
      version: 1,
      questions: [
        const Question(
          id: 'q.x',
          kind: QuestionKind.core,
          text: 'Frage',
          answerType: AnswerType.multi,
          optionIds: ['o.fehlt'],
          meta: EntryMeta(source: 'Test'),
        ),
      ],
      options: const [],
      paths: const [],
      ideas: const [],
      crossLinkHints: const [],
      helpResources: const [],
    );
    final report = validateCatalog(broken);
    expect(report.errors, contains(contains('unbekannte Option o.fehlt')));
    expect(report.errors, contains(contains('Kernfrage ohne Bereich')));
    expect(report.errors, contains(contains('Kein allgemeiner Hilfehinweis')));
  });
}
