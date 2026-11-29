// S4: Reflexions-Screen und Hilfezugang (Widget-Tests).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/data/reflection/session_condenser.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/features/reflection/reflection_providers.dart';
import 'package:mein_lebensplan/features/reflection/reflection_texts.dart';
import 'package:mein_lebensplan/main.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';

/// Repository im Arbeitsspeicher (Widget-Tests ohne Datenbank-Isolate).
final class _MemoryRepository implements ReflectionRepository {
  final Map<String, List<ReflectionInput>> inputs = {};
  final Map<String, SessionStatus> statuses = {};
  int started = 0;

  @override
  Future<String> startSession() async {
    final id = 's${++started}';
    inputs[id] = [];
    statuses[id] = SessionStatus.active;
    return id;
  }

  @override
  Future<void> appendInput(String sessionId, ReflectionInput input) async =>
      inputs[sessionId]!.add(input);

  @override
  Future<List<ReflectionInput>> loadInputs(String sessionId) async => [
    ...?inputs[sessionId],
  ];

  @override
  Future<void> setSessionStatus(String sessionId, SessionStatus status) async =>
      statuses[sessionId] = status;

  @override
  Future<StoredSession?> latestOpenSession() async => null;

  @override
  Future<void> condenseSession(
    String sessionId,
    CondensedSession condensed, {
    required bool keepAnswers,
    required SessionStatus finalStatus,
  }) async => statuses[sessionId] = finalStatus;

  @override
  Future<PriorKnowledge> loadPriorKnowledge() async => PriorKnowledge.empty;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  final catalog = parseCatalog(File(catalogAssetPath).readAsStringSync());

  Future<_MemoryRepository> pumpApp(
    WidgetTester tester,
    String location,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = _MemoryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWith((ref) async => catalog),
          reflectionRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MeinLebensplanApp(),
      ),
    );
    await tester.pumpAndSettle();
    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig
            as GoRouter;
    router.go(location);
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('Hilfezugang ist ohne laufende Reflexion erreichbar (§5.7)', (
    tester,
  ) async {
    final repo = await pumpApp(tester, '/today');
    expect(find.byTooltip(ReflectionTexts.help), findsOneWidget);
    await tester.tap(find.byTooltip(ReflectionTexts.help));
    await tester.pumpAndSettle();
    expect(find.text('Akute Gefahr'), findsOneWidget);
    expect(find.text(ReflectionTexts.helpProvisional), findsOneWidget);
    expect(repo.started, 0, reason: 'keine Sitzung nötig');
  });

  testWidgets('Hilfezugang auf allen Hauptscreens', (tester) async {
    for (final location in [
      '/today',
      '/life-compass',
      '/paths',
      '/development',
      '/profile',
    ]) {
      await pumpApp(tester, location);
      expect(
        find.byTooltip(ReflectionTexts.help),
        findsOneWidget,
        reason: location,
      );
    }
  });

  testWidgets('offener Einstieg aus Heute: erste Frage, ständige '
      'Bedienelemente, kein Fortschrittsbalken', (tester) async {
    final repo = await pumpApp(tester, '/today');
    await tester.tap(find.text(ReflectionTexts.openEntry));
    await tester.pumpAndSettle();
    expect(find.text('Was beschäftigt dich gerade?'), findsOneWidget);
    expect(find.text(ReflectionTexts.dontKnow), findsOneWidget);
    expect(find.text(ReflectionTexts.skip), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('Frage 1 von'), findsNothing);
    // A6 startet eine Hilfeführung (S7) und ist noch nicht wählbar.
    expect(
      find.textContaining('Ich möchte etwas ändern, weiß aber nicht wie ('),
      findsOneWidget,
    );
    expect(repo.inputs.values.single, hasLength(1));
  });

  testWidgets('direkter Einstieg: Bereich wählen, Ausgangsfrage, Angebot, '
      'Abschluss mit Zusammenfassung aus den eigenen Angaben', (tester) async {
    final repo = await pumpApp(tester, '/reflection?entry=direct');
    expect(find.text(ReflectionTexts.directEntry), findsOneWidget);
    await tester.tap(find.text('Arbeit & Beruf'));
    await tester.pump();
    await tester.tap(find.text(ReflectionTexts.next));
    await tester.pumpAndSettle();
    expect(
      find.text('Wie sieht deine berufliche Situation derzeit aus?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ich bin berufstätig und insgesamt stabil.'));
    await tester.pump();
    await tester.tap(find.text(ReflectionTexts.next));
    await tester.pumpAndSettle();
    // Bedürfnisse (Kernlücke) → W1 → Angebot.
    await tester.tap(find.text('Mehr Klarheit über Aufgaben und Erwartungen'));
    await tester.pump();
    await tester.ensureVisible(find.text(ReflectionTexts.next));
    await tester.tap(find.text(ReflectionTexts.next));
    await tester.pumpAndSettle();
    expect(find.text('Wie möchtest du weitermachen?'), findsOneWidget);

    await tester.ensureVisible(find.text(ReflectionTexts.close));
    await tester.tap(find.text(ReflectionTexts.close));
    await tester.pumpAndSettle();
    expect(find.text(ReflectionTexts.closedSummaryIntro), findsOneWidget);
    expect(find.text('Arbeit & Beruf'), findsWidgets);
    expect(
      find.text('· Ich bin berufstätig und insgesamt stabil.'),
      findsOneWidget,
    );
    expect(repo.statuses.values.single, SessionStatus.closed);
  });

  testWidgets('Verlassen während der Reflexion gilt als Pause (NF §14)', (
    tester,
  ) async {
    final repo = await pumpApp(tester, '/today');
    await tester.tap(find.text(ReflectionTexts.openEntry));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    final log = repo.inputs.values.single;
    expect(log.last, isA<Control>());
    expect((log.last as Control).kind, ControlKind.pause);
    expect(repo.statuses.values.single, SessionStatus.paused);
  });

  testWidgets('„Das ist mir gerade zu viel“ beendet ruhig mit Hilfehinweis', (
    tester,
  ) async {
    await pumpApp(tester, '/reflection?entry=open');
    await tester.tap(find.byTooltip('Weitere Möglichkeiten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ReflectionTexts.tooMuch));
    await tester.pumpAndSettle();
    expect(find.text(ReflectionTexts.closedCalm), findsOneWidget);
    expect(find.text(ReflectionTexts.help), findsWidgets);
  });
}
