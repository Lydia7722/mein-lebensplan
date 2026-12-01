// S7: Hilfeführungen (NF §13), T18.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/features/help_flows/help_flow_definitions.dart';
import 'package:mein_lebensplan/features/help_flows/help_flow_view.dart';
import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

void main() {
  final catalog = parseCatalog(File(catalogAssetPath).readAsStringSync());

  test('T18: jede Hilfeführung hat höchstens 4 Fragen', () {
    for (final f in [...helpFlows.values, helpFlow135Protected]) {
      expect(f.maxQuestions, inInclusiveRange(1, 4), reason: f.id);
    }
    expect(helpFlows.keys, ['13.1', '13.2', '13.3', '13.4', '13.5', '13.6']);
  });

  test(
    'T18: Hilfeführung endet mit W9 im Angebot und startet keine weitere',
    () {
      final engine = ReflectionEngine(catalog);
      var step = engine.step(
        SessionState(),
        const StartSession.direct(LifeArea.work),
      );
      step = engine.step(step.state, const Control(ControlKind.stuck));
      expect(step.reaction, isA<FlowStep>());
      expect((step.reaction as FlowStep).kind, FlowKind.help);
      expect((step.reaction as FlowStep).helpFlowId, isNull);
      step = engine.step(step.state, const FlowFinished(FlowOutcome.completed));
      expect(step.reaction, isNot(isA<FlowStep>()));
      expect(step.state.helpFlowsCompleted, 1);
      expect(step.state.activeFlow, isNull);
    },
  );

  test('13.1: gewählter Bereich beginnt einen Faden', () {
    final engine = ReflectionEngine(catalog);
    var step = engine.step(SessionState(), const StartSession.open());
    step = engine.step(step.state, const Control(ControlKind.helpOrientation));
    expect((step.reaction as FlowStep).helpFlowId, '13.1');
    step = engine.step(
      step.state,
      const FlowFinished(FlowOutcome.completed, selectedArea: LifeArea.health),
    );
    expect(step.reaction, isA<AskQuestion>());
    expect(step.state.thread!.area, LifeArea.health);
  });

  test('Anliegen A6 startet Hilfeführung 13.6', () {
    final engine = ReflectionEngine(catalog);
    var step = engine.step(SessionState(), const StartSession.open());
    final q = (step.reaction as AskQuestion).questionId;
    step = engine.step(
      step.state,
      AnswerGiven(q, optionIds: const ['o.entry.concern.a6']),
    );
    expect((step.reaction as FlowStep).helpFlowId, '13.6');
  });

  test('13.5 bei B3 oder sensibel: Ressourcen statt Möglichkeitenführung', () {
    final s = SessionState();
    expect(resolveHelpFlow('13.5', s), same(helpFlows['13.5']));
    final engine = ReflectionEngine(catalog);
    final step = engine.step(s, const StartSession.direct(LifeArea.work));
    final state = step.state..thread!.sensitive = true;
    expect(resolveHelpFlow('13.5', state), same(helpFlow135Protected));
    final texts = [
      for (final st in helpFlow135Protected.steps)
        if (st is HelpQuestion) st.text,
    ];
    expect(texts.join(), isNot(contains('anders machen')));
  });

  test('Texte: Du-Form, keine Imperative wie „Du solltest“', () {
    for (final f in helpFlows.values) {
      void check(List<HelpStep> steps) {
        for (final s in steps) {
          final text = switch (s) {
            HelpMessage(:final text) => text,
            HelpQuestion(:final text) => text,
            HelpChoice(:final question) => question,
          };
          expect(text, isNot(contains('Sie ')), reason: f.id);
          expect(text, isNot(contains('solltest')), reason: f.id);
          if (s is HelpChoice) s.branches.values.forEach(check);
        }
      }

      check(f.steps);
    }
  });

  test('13.2: Die Antwort zählt für die ursprüngliche Frage (NF §13.2)', () {
    final engine = ReflectionEngine(catalog);
    var step = engine.step(
      SessionState(),
      const StartSession.direct(LifeArea.work),
    );
    final q = (step.reaction as AskQuestion).questionId;
    expect(q, 'q.work.situation.1');
    step = engine.step(step.state, const Control(ControlKind.helpOrientation));
    expect((step.reaction as FlowStep).helpFlowId, '13.2');
    expect(step.state.helpOrigin?.questionId, q);
    step = engine.step(
      step.state,
      FlowFinished(
        FlowOutcome.completed,
        answerText: FreeText.fromUser('Ich arbeite viel nachts.'),
      ),
    );
    final answer = step.state.answers.last;
    expect(answer.questionId, q);
    expect(answer.isNamed, isTrue);
    expect(answer.freeText!.reveal(), 'Ich arbeite viel nachts.');
    expect(step.state.helpOrigin, isNull);
    expect(step.state.activeFlow, isNull);
    expect(step.reaction, isNot(isA<FlowStep>()));
  });

  test('ohne Antwort endet 13.2 normal im Angebot', () {
    final engine = ReflectionEngine(catalog);
    var step = engine.step(
      SessionState(),
      const StartSession.direct(LifeArea.work),
    );
    final before = step.state.answers.length;
    step = engine.step(step.state, const Control(ControlKind.helpOrientation));
    step = engine.step(step.state, const FlowFinished(FlowOutcome.completed));
    expect(step.state.answers.length, before);
    expect(step.reaction, isA<ShowOffer>());
  });

  test('Altdaten: Eingabeprotokoll mit zurückgezogener Option bleibt '
      'abspielbar (o.love.situation.05)', () {
    final engine = ReflectionEngine(catalog);
    final log = <ReflectionInput>[
      const StartSession.direct(LifeArea.love),
      const AnswerGiven(
        'q.love.situation.1',
        optionIds: ['o.love.situation.05'],
      ),
    ];
    final replayed = engine.replay(log);
    final a = replayed.state.answers.last;
    expect(a.optionIds, ['o.love.situation.05']);
    expect(catalog.option('o.love.situation.05')!.label, contains('Trennung'));
  });
}
