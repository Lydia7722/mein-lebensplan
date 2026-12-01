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
import 'package:mein_lebensplan/features/help_flows/help_flow_definitions.dart';
import 'package:mein_lebensplan/features/help_flows/help_flow_view.dart';
import 'package:mein_lebensplan/features/reflection/reflection_providers.dart';
import 'package:mein_lebensplan/features/reflection/reflection_texts.dart';
import 'package:mein_lebensplan/features/life_compass/life_compass_screen.dart';
import 'package:mein_lebensplan/features/today/today_screen.dart';
import 'package:mein_lebensplan/main.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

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

  final savedInsights = <StoredInsight>[];

  @override
  Future<void> saveInsight(StoredInsight insight) async =>
      savedInsights.add(insight);

  final bringAlongItems = <BringAlongItem>[];
  final experimentsSaved = <StoredExperiment>[];

  @override
  Future<void> addBringAlong(BringAlongItem item) async =>
      bringAlongItems.add(item);

  @override
  Future<void> saveExperiment(StoredExperiment e) async =>
      experimentsSaved.add(e);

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
    // A6 startet Hilfeführung 13.6 und ist seit S7 wählbar.
    expect(
      find.text('Ich möchte etwas ändern, weiß aber nicht wie'),
      findsOneWidget,
    );
    expect(find.textContaining(ReflectionTexts.comingLater), findsNothing);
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

  testWidgets('„Zurück zu Heute“ führt auch aus dem Kompass zu „Heute“', (
    tester,
  ) async {
    await pumpApp(tester, '/life-compass');
    await tester.tap(find.text('Einen Bereich näher betrachten'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Weitere Möglichkeiten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ReflectionTexts.close));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(ReflectionTexts.backToToday));
    await tester.tap(find.text(ReflectionTexts.backToToday));
    await tester.pumpAndSettle();
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(LifeCompassScreen), findsNothing);
  });

  group('Hilfeführungen (S7, NF §13)', () {
    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text).first);
      await tester.tap(find.text(text).first);
      await tester.pumpAndSettle();
    }

    testWidgets('13.3 über „Ich weiß es noch nicht → Hilfe zur Orientierung“: '
        'eigene Worte festhalten, danach Angebot (W9)', (tester) async {
      final repo = await pumpApp(tester, '/reflection?entry=direct');
      await tester.tap(find.text('Arbeit & Beruf'));
      await tester.pump();
      await tapText(tester, ReflectionTexts.next);
      await tester.tap(find.text('Ich bin berufstätig und insgesamt stabil.'));
      await tester.pump();
      await tapText(tester, ReflectionTexts.next);
      // Bis zur Richtungsfrage über „Andere Richtung wählen“.
      await tester.tap(
        find.text('Mehr Klarheit über Aufgaben und Erwartungen'),
      );
      await tester.pump();
      await tapText(tester, ReflectionTexts.next);
      await tapText(tester, ReflectionTexts.otherDirection);
      await tapText(tester, ReflectionTexts.transition(Perspective.direction));
      await tapText(tester, ReflectionTexts.dontKnow);
      await tapText(tester, ReflectionTexts.helpOrientation);

      expect(find.text(helpFlows['13.3']!.title), findsOneWidget);
      await tapText(tester, HelpFlowTexts.next);
      await tapText(tester, 'über Energie');
      expect(
        find.text('Wann hast du dich zuletzt lebendig gefühlt?'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Beim Gärtnern');
      await tapText(tester, HelpFlowTexts.next);
      // Endpunkt: eigene Worte (vorbelegt), Erkundungsexperiment, weiter.
      expect(find.text(HelpFlowTexts.keepWords), findsWidgets);
      await tester.tap(
        find.widgetWithText(FilledButton, HelpFlowTexts.keepWords),
      );
      await tester.pumpAndSettle();
      expect(repo.savedInsights.single.text, 'Beim Gärtnern');
      expect(find.text('Wie möchtest du weitermachen?'), findsOneWidget);
      final log = repo.inputs.values.single;
      expect(log.last, isA<FlowFinished>());
      // Keine Freitexte der Hilfeführung im Eingabeprotokoll.
      expect(
        log.whereType<AnswerGiven>().where((a) => a.freeText != null),
        isEmpty,
      );
    });

    testWidgets('„Ich komme nicht weiter“: freie Auswahl, 13.6 endet im '
        'Experiment-Format', (tester) async {
      await pumpApp(tester, '/reflection?entry=direct');
      await tester.tap(find.byTooltip('Weitere Möglichkeiten'));
      await tester.pumpAndSettle();
      await tapText(tester, ReflectionTexts.stuck);
      expect(find.text(HelpFlowTexts.chooseTitle), findsOneWidget);
      for (final f in helpFlows.values) {
        expect(find.text(f.title), findsOneWidget);
      }
      expect(find.text(helpFlowCloseTitle), findsOneWidget);
      await tapText(tester, helpFlows['13.6']!.title);
      for (var i = 0; i < 2; i++) {
        await tapText(tester, HelpFlowTexts.skip);
      }
      await tester.enterText(find.byType(TextField), 'Abends 10 Minuten lesen');
      await tapText(tester, HelpFlowTexts.next);
      await tapText(tester, HelpFlowTexts.skip);
      await tapText(
        tester,
        '${HelpFlowTexts.tryLittle} – ${HelpFlowTexts.tryLittleHint}',
      );
      expect(find.text('Ein kleiner Versuch'), findsOneWidget);
      expect(find.text('Abends 10 Minuten lesen'), findsOneWidget);
    });

    testWidgets('16.4: Interesse zu „Was ich mitbringe“, Versuch, danach '
        'erneut am Endpunkt (NF 16.4 Schritt 4–6)', (tester) async {
      final repo = await pumpApp(tester, '/reflection?entry=open');
      await tester.tap(find.byTooltip('Weitere Möglichkeiten'));
      await tester.pumpAndSettle();
      await tapText(tester, ReflectionTexts.stuck);
      await tapText(tester, helpFlows['13.3']!.title);
      await tapText(tester, HelpFlowTexts.next);
      await tapText(tester, 'über Energie');
      await tester.enterText(find.byType(TextField), 'Beim Malen im Urlaub');
      await tapText(tester, HelpFlowTexts.next);
      await tapText(tester, HelpFlowTexts.addInterest);
      expect(find.text(HelpFlowTexts.interestAdded), findsOneWidget);
      expect(repo.bringAlongItems.single.text, 'Beim Malen im Urlaub');
      expect(repo.bringAlongItems.single.group, 'interests');

      await tapText(
        tester,
        '${HelpFlowTexts.tryLittle} – ${HelpFlowTexts.tryLittleHint}',
      );
      await tester.enterText(
        find.byType(TextField).first,
        '30 Minuten zeichnen am Wochenende',
      );
      await tester.pump();
      await tapText(tester, 'Versuch festhalten');
      expect(repo.experimentsSaved, hasLength(1));
      // Zurück am Endpunkt der Hilfeführung, Ablauf läuft weiter.
      expect(find.text(HelpFlowTexts.experimentSaved), findsOneWidget);
      expect(find.text(HelpFlowTexts.interestAdded), findsOneWidget);
      expect(find.byType(HelpFlowView), findsOneWidget);
      await tapText(tester, ReflectionTexts.close);
      expect(find.textContaining('30 Minuten zeichnen'), findsWidgets);
    });

    testWidgets('13.1: ohne Bereichswahl ruhiger Satz, dann Angebot', (
      tester,
    ) async {
      await pumpApp(tester, '/reflection?entry=open');
      await tapText(tester, ReflectionTexts.dontKnow);
      await tapText(tester, ReflectionTexts.helpOrientation);
      expect(find.text(helpFlows['13.1']!.title), findsOneWidget);
      await tapText(tester, HelpFlowTexts.next);
      await tapText(tester, 'mit einem Gefühl');
      await tapText(tester, HelpFlowTexts.noArea);
      expect(find.text(helpFlows['13.1']!.closingText!), findsOneWidget);
      await tapText(tester, HelpFlowTexts.next);
      expect(find.byType(HelpFlowView), findsNothing);
    });
  });
}
