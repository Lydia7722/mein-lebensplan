// Test-Katalog für die Entscheidungslogik (Plan §10, Präzisierung 5).
//
// Er bildet die Beispiele NF §16 nach und ist bewusst klein. Jede Zelle
// der zehn Bereiche hat eine Kernfrage; ausgewählte Zellen tragen die
// Optionen und Pfade der Beispiele.

import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

import '../../tool/catalog/authored_content.dart' as authored;

const _meta = EntryMeta(source: 'TEST', editorial: EditorialStatus.edited);

AnswerOption opt(
  String id, {
  BurdenTag burden = BurdenTag.none,
  ProtectionTag protection = ProtectionTag.none,
  List<NeedCategory> needs = const [],
  List<ValueCategory> values = const [],
  List<TensionRef> tensions = const [],
  List<LifeArea> crossLinks = const [],
  List<CrossCutting> crossCutting = const [],
  String? path,
  DirectionTag? direction,
  FrequencyTag? frequency,
  bool resource = false,
  bool contentUncertain = false,
}) => AnswerOption(
  id: id,
  label: id,
  meta: _meta,
  burden: burden,
  protection: protection,
  needs: needs,
  values: values,
  tensions: tensions,
  crossLinks: crossLinks,
  crossCutting: crossCutting,
  deepeningPathId: path,
  direction: direction,
  frequency: frequency,
  resource: resource,
  contentUncertain: contentUncertain,
);

/// Baut einen Testkatalog. [cells]: Optionen je Zelle `area.perspective`;
/// [extraCore]: weitere Kernfragen je Zelle (Freitext).
Catalog buildFixture() {
  final options = <AnswerOption>[];
  final questions = <Question>[];
  final paths = <DeepeningPath>[];

  final cells = <String, List<AnswerOption>>{
    // Arbeit (16.1, 16.5)
    'work.situation': [
      opt('o.work.stable'),
      opt('o.work.strained', burden: BurdenTag.high, path: 'dp.work.strain'),
      opt('o.work.unsure', contentUncertain: true),
    ],
    'work.experience': [
      opt('o.work.exhausted', burden: BurdenTag.high),
      opt('o.work.stressed', burden: BurdenTag.noticeable),
      opt('o.work.content'),
    ],
    'work.needs': [
      opt(
        'o.work.relief',
        needs: [NeedCategory.rest],
        crossCutting: [CrossCutting.energy],
        path: 'dp.work.relief',
      ),
      opt('o.work.clarity', needs: [NeedCategory.structure]),
    ],
    'work.values': [
      opt('o.work.meaning', values: [ValueCategory.meaning]),
      opt(
        'o.work.security',
        values: [ValueCategory.security],
        tensions: [
          const TensionRef(TensionPair.securityFreedom, TensionPole.a),
        ],
      ),
      opt(
        'o.work.freedom',
        values: [ValueCategory.freedom],
        tensions: [
          const TensionRef(TensionPair.securityFreedom, TensionPole.b),
        ],
      ),
    ],
    'work.resources': [opt('o.work.skills', resource: true)],
    'work.tensions': [
      opt(
        'o.work.family_time',
        needs: [NeedCategory.connectedness],
        crossLinks: [LifeArea.family],
        crossCutting: [CrossCutting.energy],
        tensions: [const TensionRef(TensionPair.workPrivate, TensionPole.both)],
      ),
      opt(
        'o.work.retire_tension',
        tensions: [
          const TensionRef(TensionPair.structureSpontaneity, TensionPole.both),
        ],
        path: 'dp.work.retire',
      ),
      opt(
        'o.work.other_tension',
        tensions: [
          const TensionRef(TensionPair.structureSpontaneity, TensionPole.both),
        ],
        path: 'dp.generic.tensions',
      ),
    ],
    'work.direction': [
      opt('o.work.change', direction: DirectionTag.change),
      opt('o.work.observe', direction: DirectionTag.observe),
    ],
    // Gesundheit (16.3)
    'health.situation': [
      opt('o.health.sleep', burden: BurdenTag.noticeable),
      opt(
        'o.health.psych',
        burden: BurdenTag.high,
        protection: ProtectionTag.sensitive,
      ),
      opt('o.health.danger', protection: ProtectionTag.signal),
    ],
    'health.experience': [
      opt('o.health.overwhelmed', burden: BurdenTag.high),
      opt(
        'o.health.exhausted',
        burden: BurdenTag.high,
        path: 'dp.health.exhaustion',
      ),
    ],
    'health.needs': [
      opt(
        'o.health.more_sleep',
        needs: [NeedCategory.rest],
        path: 'dp.health.sleep',
      ),
    ],
    'health.resources': [opt('o.health.nature', resource: true)],
    // Familie (16.1)
    'family.needs': [
      opt(
        'o.family.time',
        needs: [NeedCategory.connectedness],
        crossCutting: [CrossCutting.energy],
      ),
    ],
    // Sinn (16.5)
    'meaning.direction': [opt('o.meaning.try', direction: DirectionTag.change)],
  };

  for (final area in LifeArea.values) {
    for (final p in Perspective.values) {
      final key = '${area.code}.${p.code}';
      final cellOptions = [
        ...(cells[key] ?? [opt('o.$key.default')]),
        AnswerOption(
          id: 'o.$key.other',
          label: 'Etwas anderes',
          meta: _meta,
          isOther: true,
        ),
      ];
      options.addAll(cellOptions);
      questions.add(
        Question(
          id: 'q.$key.1',
          kind: QuestionKind.core,
          area: area,
          perspective: p,
          rank: 0,
          text: key,
          answerType: AnswerType.multi,
          optionIds: [for (final o in cellOptions) o.id],
          meta: _meta,
          variants: key == 'work.values'
              ? const {
                  LifeSituationType.retirement: 'Tätigkeit und Tagesstruktur',
                }
              : const {},
        ),
      );
      questions.add(
        Question(
          id: 'q.$key.2',
          kind: QuestionKind.core,
          area: area,
          perspective: p,
          rank: 1,
          focus: const [QuestionFocus.change],
          text: '$key (Veränderung)',
          answerType: AnswerType.freeText,
          meta: _meta,
        ),
      );
    }
  }

  void addPath(
    String id,
    LifeArea? area,
    Perspective p,
    List<(String, Perspective?, List<QuestionFocus>, List<AnswerOption>)> qs, {
    List<String> triggers = const [],
  }) {
    final ids = <String>[];
    for (var i = 0; i < qs.length; i++) {
      final (qid, qp, focus, qOptions) = qs[i];
      ids.add(qid);
      options.addAll(qOptions);
      questions.add(
        Question(
          id: qid,
          kind: QuestionKind.deepening,
          area: area,
          perspective: qp ?? p,
          focus: focus,
          text: qid,
          answerType: qOptions.isEmpty ? AnswerType.freeText : AnswerType.multi,
          optionIds: [for (final o in qOptions) o.id],
          meta: _meta,
        ),
      );
    }
    paths.add(
      DeepeningPath(
        id: id,
        area: area,
        perspective: p,
        questionIds: ids,
        triggerOptionIds: triggers,
        meta: _meta,
      ),
    );
  }

  addPath(
    'dp.work.strain',
    LifeArea.work,
    Perspective.situation,
    [
      ('q.work.strain.1', null, const [], [opt('o.work.strain.time')]),
      ('q.work.strain.2', null, const [], const []),
      ('q.work.strain.3', null, const [], const []),
    ],
    triggers: ['o.work.strained'],
  );
  addPath(
    'dp.work.relief',
    LifeArea.work,
    Perspective.needs,
    [
      ('q.work.relief.1', null, const [], const []),
      ('q.work.relief.2', null, const [], const []),
    ],
    triggers: ['o.work.relief'],
  );
  addPath(
    'dp.health.sleep',
    LifeArea.health,
    Perspective.needs,
    [
      ('q.health.sleep.1', null, const [], [opt('o.health.sleep.thoughts')]),
      (
        'q.health.sleep.2',
        Perspective.resources,
        const [QuestionFocus.support],
        const [],
      ),
      (
        'q.health.sleep.3',
        Perspective.direction,
        const [QuestionFocus.smallStep],
        const [],
      ),
    ],
    triggers: ['o.health.more_sleep'],
  );
  addPath(
    'dp.health.exhaustion',
    LifeArea.health,
    Perspective.experience,
    [
      (
        'q.health.exhaustion.1',
        null,
        const [],
        [opt('o.health.always', frequency: FrequencyTag.permanent)],
      ),
      ('q.health.exhaustion.2', null, const [], const []),
    ],
    triggers: ['o.health.exhausted'],
  );
  addPath(
    'dp.work.retire',
    LifeArea.work,
    Perspective.tensions,
    [
      ('q.work.retire.1', null, const [], const []),
      ('q.work.retire.2', null, const [], const []),
    ],
    triggers: ['o.work.retire_tension'],
  );
  addPath('dp.generic.tensions', null, Perspective.tensions, [
    ('q.generic.tensions.1', null, const [], const []),
    ('q.generic.tensions.2', null, const [], const []),
    ('q.generic.tensions.3', null, const [], const []),
  ]);

  final entry = authored.entryContent();
  return Catalog(
    version: 1,
    questions: [...questions, ...entry.questions],
    options: [...options, ...entry.options],
    paths: paths,
    ideas: const [],
    crossLinkHints: const [],
    helpResources: authored.helpResources(),
  );
}

/// Bequemer Treiber für Szenarien.
final class Driver {
  Driver(Catalog catalog, {PriorKnowledge prior = PriorKnowledge.empty})
    : engine = ReflectionEngine(catalog),
      state = SessionState(prior: prior);

  final ReflectionEngine engine;
  SessionState state;
  late Reaction reaction;
  Set<Waypoint> events = {};
  final List<ReflectionInput> log = [];

  Reaction send(ReflectionInput input) {
    final step = engine.step(state, input);
    log.add(input);
    state = step.state;
    reaction = step.reaction;
    events = step.events;
    return reaction;
  }

  String get questionId => (reaction as AskQuestion).questionId;
  AskQuestion get question => reaction as AskQuestion;
  ShowOffer get offer => reaction as ShowOffer;
  List<OfferKind> get offerKinds => [for (final o in offer.options) o.kind];
  ThreadState get thread => state.thread!;

  Reaction answer(List<String> optionIds, {String? text}) => send(
    AnswerGiven(
      questionId,
      optionIds: optionIds,
      freeText: text == null ? null : FreeText.fromUser(text),
    ),
  );

  Reaction choose(OfferKind kind, {Perspective? perspective}) {
    final option = offer.options.firstWhere(
      (o) =>
          o.kind == kind &&
          (perspective == null || o.perspective == perspective),
      orElse: () => throw StateError('Keine Option $kind in ${offer.options}'),
    );
    return send(ChooseOffer(option.key));
  }
}
