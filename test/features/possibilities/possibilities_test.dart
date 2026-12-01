// S6: Möglichkeitenraum, Experimente, Auswertung, Wege-Bezug.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/data/repositories/sqlite_reflection_repository.dart';
import 'package:mein_lebensplan/features/paths/paths_state.dart';
import 'package:mein_lebensplan/features/possibilities/experiment.dart';
import 'package:mein_lebensplan/features/possibilities/experiment_evaluation_screen.dart';
import 'package:mein_lebensplan/features/possibilities/possibility_space.dart';
import 'package:mein_lebensplan/features/reflection/reflection_controller.dart';
import 'package:mein_lebensplan/features/reflection/reflection_providers.dart';
import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

void main() {
  final catalog = parseCatalog(File(catalogAssetPath).readAsStringSync());

  /// Arbeit: Situation [situation], Pfadfragen mit der ersten Option, dann
  /// Bedürfnis „Mehr Zeit und Entlastung“ – bis zum ersten Angebot.
  SessionState workSession(List<String> situation) {
    final engine = ReflectionEngine(catalog);
    var step = engine.step(
      SessionState(),
      const StartSession.direct(LifeArea.work),
    );
    step = engine.step(
      step.state,
      AnswerGiven('q.work.situation.1', optionIds: situation),
    );
    while (step.reaction is AskQuestion) {
      final q = catalog.question((step.reaction as AskQuestion).questionId)!;
      final ids = q.id == 'q.work.needs.1'
          ? ['o.work.needs.02']
          : [q.optionIds.first];
      step = engine.step(step.state, AnswerGiven(q.id, optionIds: ids));
    }
    return step.state;
  }

  group('Möglichkeitenraum (MÖ §3.2)', () {
    test('2–4 Möglichkeiten, ≥ 2 Richtungen, M7 immer, Bezug sichtbar', () {
      final space = possibilitySpace(
        catalog,
        workSession(['o.work.situation.01']),
      );
      expect(space.length, inInclusiveRange(2, 4));
      expect(
        space.map((o) => o.direction).toSet().length,
        greaterThanOrEqualTo(2),
      );
      expect(
        space.map((o) => o.direction),
        contains(PossibilityDirection.m7Keep),
      );
      expect(
        space.first.relation,
        'Das könnte zu „Mehr Zeit und Entlastung“ passen.',
      );
      for (final o in space) {
        expect(o.text, isNot(startsWith('Du solltest')));
      }
    });

    test('bei B2 stehen entlastende Richtungen vorn', () {
      final state = workSession(['o.work.situation.02']); // stark belastet
      expect(state.thread!.burdenLevel, 2);
      final space = possibilitySpace(catalog, state);
      const relief = {
        PossibilityDirection.m3Reduce,
        PossibilityDirection.m4Support,
        PossibilityDirection.m7Keep,
      };
      expect(relief, contains(space.first.direction));
    });

    test('Ruhestand: keine Jobwechsel-Ideen, passende Ideen zuerst '
        '(2026-12-01)', () {
      final retirement = catalog
          .question('q.work.situation.1')!
          .optionIds
          .firstWhere(
            (id) =>
                catalog.option(id)!.lifeSituation ==
                LifeSituationType.retirement,
          );
      final state = workSession([retirement]);
      final ideaIds = {
        for (final o in possibilitySpace(catalog, state)) ?o.ideaId,
      };
      for (final id in ideaIds) {
        final idea = catalog.ideas.firstWhere((i) => i.id == id);
        expect(
          idea.excludedSituations,
          isNot(contains(LifeSituationType.retirement)),
          reason: idea.text,
        );
      }
      expect(
        ideaIds.any(
          (id) => catalog.ideas
              .firstWhere((i) => i.id == id)
              .situations
              .contains(LifeSituationType.retirement),
        ),
        isTrue,
      );

      // Ohne Ruhestand erscheinen die Ruhestand-Ideen nicht.
      final other = possibilitySpace(
        catalog,
        workSession(['o.work.situation.01']),
      );
      for (final o in other) {
        final idea = catalog.ideas.where((i) => i.id == o.ideaId).firstOrNull;
        expect(idea?.situations ?? const [], isEmpty);
      }
    });

    test(
      'eine Einstiegsfrage je Gesprächsstand (MÖ §2.3), ohne Fachbegriff',
      () {
        final q = possibilityEntryQuestion(
          catalog,
          workSession(['o.work.situation.01']),
        );
        expect(q, isNotEmpty);
        expect(q.toLowerCase(), isNot(contains('ressource')));
      },
    );
  });

  group('Experiment im Ablauf (mit Datenbank)', () {
    late Directory dir;
    late SqliteReflectionRepository repo;
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('poss');
      repo = await SqliteReflectionRepository.open(path: '${dir.path}/r.db');
    });
    tearDown(() async {
      await repo.close();
      dir.deleteSync(recursive: true);
    });

    Future<ProviderContainer> start() async {
      final c = ProviderContainer(
        overrides: [
          catalogProvider.overrideWith((ref) async => catalog),
          reflectionRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(c.dispose);
      final ctrl = c.read(reflectionControllerProvider.notifier);
      await ctrl.start(const StartSession.direct(LifeArea.meaning));
      // Fragen bis zum ersten Angebot beantworten (Kern vollständig).
      while (c.read(reflectionControllerProvider).reaction is AskQuestion) {
        final q = catalog.question(
          (c.read(reflectionControllerProvider).reaction as AskQuestion)
              .questionId,
        )!;
        await ctrl.send(
          AnswerGiven(
            q.id,
            optionIds: [
              q.optionIds.firstWhere((id) => !catalog.option(id)!.isOther),
            ],
          ),
        );
      }
      expect(
        c.read(reflectionControllerProvider).session!.thread!.kern,
        KernStatus.complete,
      );
      // Richtung „verändern“ → W8 → Möglichkeiten vorrangig (NF §9.3).
      await ctrl.send(const OtherDirection.perspective(Perspective.direction));
      final q = c.read(reflectionControllerProvider).reaction as AskQuestion;
      final change = catalog
          .question(q.questionId)!
          .optionIds
          .firstWhere(
            (id) => catalog.option(id)!.direction == DirectionTag.change,
          );
      await ctrl.send(AnswerGiven(q.questionId, optionIds: [change]));
      return c;
    }

    test(
      'gespeichertes Experiment ist der kleine nächste Schritt (U2)',
      () async {
        final c = await start();
        final ctrl = c.read(reflectionControllerProvider.notifier);
        final offer = c.read(reflectionControllerProvider).reaction;
        if (offer is! ShowOffer ||
            !offer.options.any((o) => o.kind == OfferKind.possibilities)) {
          fail('Kein Möglichkeitenangebot: $offer');
        }
        await ctrl.send(
          ChooseOffer(
            offer.options
                .firstWhere((o) => o.kind == OfferKind.possibilities)
                .key,
          ),
        );
        expect(
          (c.read(reflectionControllerProvider).reaction as FlowStep).kind,
          FlowKind.possibilities,
        );
        final now = DateTime.now();
        await ctrl.finishPossibilities(
          experiment: Experiment(
            id: 'x1',
            what: '30 Minuten zeichnen',
            start: now,
            end: now.add(const Duration(days: 7)),
          ),
        );
        expect(
          c.read(reflectionControllerProvider).nextStep,
          '30 Minuten zeichnen',
        );
        final stored = Experiment.fromStored((await repo.experiments()).single);
        expect(stored.what, '30 Minuten zeichnen');
        expect(stored.area, LifeArea.meaning);
        expect(
          stored.sessionId,
          c.read(reflectionControllerProvider).sessionId,
        );
        expect(c.read(reflectionControllerProvider).reaction, isA<ShowOffer>());
        // Im selben Faden keine erneute Möglichkeiten-Option (2026-12-01).
        final view = c.read(reflectionControllerProvider);
        expect(view.experimentThreads, contains(view.session!.current));
      },
    );

    test('„Die Erkenntnis reicht mir“ gilt als abgelehnt (NF §9.6)', () async {
      final c = await start();
      final ctrl = c.read(reflectionControllerProvider.notifier);
      final offer = c.read(reflectionControllerProvider).reaction as ShowOffer;
      await ctrl.send(
        ChooseOffer(
          offer.options
              .firstWhere((o) => o.kind == OfferKind.possibilities)
              .key,
        ),
      );
      await ctrl.finishPossibilities(enough: true);
      final session = c.read(reflectionControllerProvider).session!;
      expect(session.rejected.containsKey('possibilities:meaning'), isTrue);
      expect(await repo.experiments(), isEmpty);
    });
  });

  testWidgets('Auswertung: eigene Erkenntnis wird gespeichert, kein '
      'Misserfolg', (tester) async {
    final fake = _FakeRepo([
      Experiment(
        id: 'x1',
        what: 'Spaziergang nach der Arbeit',
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 8),
        area: LifeArea.health,
      ).toStored(DateTime(2026, 11, 1)),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [reflectionRepositoryProvider.overrideWithValue(fake)],
        child: const MaterialApp(
          home: ExperimentEvaluationScreen(experimentId: 'x1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Dein Versuch: „Spaziergang nach der Arbeit“'),
      findsOneWidget,
    );
    await tester.tap(find.text(EvaluationTexts.notDone));
    await tester.pumpAndSettle();
    expect(find.text(EvaluationTexts.notDoneAck), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, EvaluationTexts.meaning),
      'Mir fehlt abends Zeit.',
    );
    await tester.tap(find.text(EvaluationTexts.finish));
    await tester.pumpAndSettle();
    expect(find.text(EvaluationTexts.thanks), findsOneWidget);
    expect(fake.saved.single.status, 'evaluated');
    expect(fake.savedInsights.single.text, 'Mir fehlt abends Zeit.');
    expect(fake.savedInsights.single.type, 'F');
  });

  test('fällige Auswertung wird erkannt (NF §14)', () async {
    final now = DateTime.now();
    final fake = _FakeRepo([
      Experiment(
        id: 'due',
        what: 'x',
        start: now.subtract(const Duration(days: 8)),
        end: now.subtract(const Duration(days: 1)),
      ).toStored(now),
      Experiment(
        id: 'running',
        what: 'y',
        start: now,
        end: now.add(const Duration(days: 3)),
      ).toStored(now),
    ]);
    final c = ProviderContainer(
      overrides: [reflectionRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(c.dispose);
    expect((await c.read(dueExperimentProvider.future))?.id, 'due');
  });

  test('Wege zeigen den Bezug zu genannten Bedürfnissen (MÖ §7)', () async {
    final fake = _FakeRepo(
      const [],
      answers: [
        StoredAnswer(
          id: 's/a1',
          sessionId: 's',
          questionId: 'q.work.needs.1',
          status: StoredAnswerStatus.named,
          createdAt: DateTime(2026),
          categories: const ['need:rest'],
        ),
      ],
    );
    final c = ProviderContainer(
      overrides: [reflectionRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(c.dispose);
    await c.read(reflectionCategoriesProvider.future);
    final relations = c.read(pathRelationsProvider);
    expect(relations['entschleunigung'], [NeedCategory.rest.label]);
    expect(c.read(pathsProvider).first.id, 'entschleunigung');
  });
}

final class _FakeRepo implements ReflectionRepository {
  _FakeRepo(this.stored, {List<StoredAnswer> answers = const []})
    : answersList = answers;

  final List<StoredExperiment> stored;
  final List<StoredAnswer> answersList;
  final saved = <StoredExperiment>[];
  final savedInsights = <StoredInsight>[];

  @override
  Future<List<StoredExperiment>> experiments() async => [...stored, ...saved];

  @override
  Future<void> saveExperiment(StoredExperiment e) async => saved.add(e);

  @override
  Future<void> saveInsight(StoredInsight i) async => savedInsights.add(i);

  @override
  Future<List<StoredAnswer>> answers({bool currentOnly = true}) async =>
      answersList;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
