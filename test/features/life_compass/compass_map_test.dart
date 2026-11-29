// S5, U3: Kompass-Landkarte „Was ich über mich weiß“.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/features/life_compass/compass_map.dart';
import 'package:mein_lebensplan/features/reflection/reflection_providers.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

final class _Fake implements ReflectionRepository {
  final reconfirmed = <String>[];

  @override
  Future<List<StoredAnswer>> answers({bool currentOnly = true}) async => [
    StoredAnswer(
      id: 's1/a1',
      sessionId: 's1',
      questionId: 'q.work.needs.1',
      area: LifeArea.work,
      perspective: Perspective.needs,
      optionIds: const ['o.work.needs.02'],
      status: StoredAnswerStatus.named,
      createdAt: DateTime(2026, 11, 20),
    ),
    StoredAnswer(
      id: 's1/a2',
      sessionId: 's1',
      questionId: 'q.work.values.1',
      area: LifeArea.work,
      perspective: Perspective.valuesMotives,
      optionIds: const ['o.work.values.07'],
      freeText: 'Etwas Sinnvolles tun',
      status: StoredAnswerStatus.named,
      createdAt: DateTime(2026, 11, 20),
    ),
  ];

  @override
  Future<List<StoredInsight>> insights() async => [
    StoredInsight(
      id: 'b',
      type: 'B',
      status: InsightStatus.confirmed,
      text: 'Ruhe ist mir gerade in mehreren Bereichen wichtig.',
      basisAnswerIds: const [],
      createdAt: DateTime(2026, 11, 20),
      confirmedAt: DateTime(2026, 11, 20),
    ),
    StoredInsight(
      id: 'f',
      type: 'F',
      status: InsightStatus.confirmed,
      text: 'Ich will abends früher abschalten.',
      basisAnswerIds: const [],
      createdAt: DateTime(2026, 11, 20),
      sessionId: 's1',
    ),
    StoredInsight(
      id: 'old',
      type: 'E',
      status: InsightStatus.confirmed,
      text: 'Eine Richtung für mich: weniger arbeiten.',
      basisAnswerIds: const ['s1/a1'],
      createdAt: DateTime(2026, 11, 20),
      basis: InsightBasis.outdated,
    ),
  ];

  @override
  Future<List<StoredSession>> closedSessions() async => [
    StoredSession(
      id: 's1',
      startedAt: DateTime(2026, 11, 20),
      status: SessionStatus.closed,
      closedAt: DateTime(2026, 11, 20),
    ),
  ];

  @override
  Future<void> reconfirmInsight(String id) async => reconfirmed.add(id);

  @override
  Future<List<StoredExperiment>> experiments() async => const [];

  final situations = <LifeSituationType, bool>{
    LifeSituationType.retirement: true,
  };

  @override
  Future<List<LifeSituationEntry>> lifeSituations() async => [
    for (final e in situations.entries)
      LifeSituationEntry(
        type: e.key,
        since: DateTime(2026, 11),
        active: e.value,
      ),
  ];

  @override
  Future<void> setLifeSituation(
    LifeSituationType type, {
    required bool active,
  }) async => situations[type] = active;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  final catalog = parseCatalog(File(catalogAssetPath).readAsStringSync());

  testWidgets('Landkarte zeigt Bedürfnisse, Werte, Themen, Erkenntnisse, '
      'Sitzungen – ohne Punktwerte', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final fake = _Fake();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWith((ref) async => catalog),
          reflectionRepositoryProvider.overrideWithValue(fake),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: CompassMap())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(CompassTexts.title), findsOneWidget);
    expect(find.text('Arbeit & Beruf'), findsOneWidget);
    expect(find.text('Mehr Zeit und Entlastung'), findsWidgets);
    expect(find.text('Sinn und Beitrag'), findsWidgets);
    expect(find.text('„Etwas Sinnvolles tun“'), findsOneWidget);
    expect(find.text(CompassTexts.themes), findsOneWidget);
    expect(
      find.text('Ruhe ist mir gerade in mehreren Bereichen wichtig.'),
      findsOneWidget,
    );
    expect(find.text(CompassTexts.outdated), findsOneWidget);
    expect(find.text(CompassTexts.sessions), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('%'), findsNothing);

    await tester.tap(find.text(CompassTexts.stillValid));
    await tester.pumpAndSettle();
    expect(fake.reconfirmed, ['old']);

    // Lebenssituation: jederzeit „nicht mehr aktuell“ (RM §4 Nr. 3).
    expect(find.text(CompassTexts.situations), findsOneWidget);
    expect(find.text(LifeSituationType.retirement.label), findsOneWidget);
    await tester.tap(find.text(CompassTexts.notCurrent));
    await tester.pumpAndSettle();
    expect(fake.situations[LifeSituationType.retirement], isFalse);
    expect(find.text(CompassTexts.situations), findsNothing);
  });
}
