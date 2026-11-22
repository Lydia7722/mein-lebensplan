// Testregeln T1–T25 (NF §17) auf dem Test-Katalog.
// T18 (Hilfeführungen ≤ 4 Fragen) folgt mit den Inhalten der Abläufe (S7),
// T23 (Plus) mit den Plus-Schnittstellen (S9).

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/insights/candidates.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

import 'fixtures.dart';

void main() {
  final catalog = buildFixture();

  Driver work() {
    final d = Driver(catalog);
    d.send(const StartSession.direct(LifeArea.work));
    return d;
  }

  test('T1 Schutzsignal → Schutzmodus, keine Reflexion mehr', () {
    final d = Driver(catalog);
    d.send(const StartSession.direct(LifeArea.health));
    d.answer(['o.health.danger']);
    expect(d.reaction, isA<ProtectionMode>());
    expect(
      (d.reaction as ProtectionMode).helpResourceIds,
      contains('h.emergency'),
    );
    expect(d.send(const ChooseOffer('x')), isA<ProtectionMode>());
    expect(d.send(const Control(ControlKind.close)), isA<SessionClosed>());
  });

  test('T2 „Das ist mir gerade zu viel“ → ruhiger Abschluss ohne Frage', () {
    final d = work();
    d.send(const Control(ControlKind.tooMuch));
    expect((d.reaction as SessionClosed).kind, CloseKind.calm);
    expect(
      () => d.send(const ResumeSession()),
      throwsA(isA<ReflectionInputError>()),
    );
  });

  test('T3/T4 Häufigkeit und Präzisierung verändern die Belastung nicht', () {
    final d = work();
    d.answer(['o.work.strained']);
    final level = d.thread.burdenLevel;
    d.answer(['o.work.strain.time']);
    expect(d.thread.burdenLevel, level);
    expect(d.thread.highSignals, 1);
  });

  test('T5 Freitext: kein Signal, keine Kategorie, kein Bereich; zählt für '
      'die Perspektive der Frage', () {
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.answer([], text: 'Ich bin völlig erschöpft und will kündigen');
    expect(
      d.questionId,
      'q.entry.self_assign',
      reason: 'kein Bereich abgeleitet',
    );
    d.answer(['o.entry.area.work']);
    d.answer([], text: 'Mir geht es schlecht, Gewalt, Schulden, Erschöpfung');
    expect(d.thread.field(Perspective.situation), FieldStatus.named);
    expect(d.thread.burdenLevel, 0);
    expect(d.thread.sensitive, isFalse);
    expect(d.state.protectionMode, isFalse);
    expect(insightCandidates(catalog, d.state), isEmpty);
  });

  test('T6/T7/T8 B3: keine ungefragte Problemvertiefung, Stabilisierung; '
      'ausdrückliche Fortsetzung erlaubt', () {
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.answer(['o.entry.concern.a2']);
    d.answer([], text: 'Alles');
    d.answer(['o.entry.area.work']);
    d.answer(['o.work.strained']); // A2 + hoch → B3
    expect(d.thread.burdenLevel, 3);
    expect(d.events, contains(Waypoint.w10));
    // T6/T8: nur Stabilisierung, keine Problemvertiefung, kein Muster.
    expect(
      d.offerKinds,
      everyElement(
        isIn([OfferKind.stabilizeResources, OfferKind.stabilizeSelfDistance]),
      ),
    );
    expect(d.offer.helpVisible, isTrue);
    // T7: ausdrückliche Wahl → Problemvertiefung zulässig.
    d.send(const Control(ControlKind.continueLooking));
    expect(d.questionId, 'q.work.strain.1');
    expect(d.question.helpVisible, isTrue);
  });

  test('T9 B2: höchstens eine ungefragte Problemvertiefung pro Faden', () {
    final d = work();
    d.answer(['o.work.strained']);
    expect(d.questionId, 'q.work.strain.1');
    d.answer(['o.work.strain.time']);
    expect(d.thread.problemDeepenings, 1);
    d.answer(['o.work.relief']);
    // Der Problempfad wird nicht ungefragt fortgesetzt oder angeboten.
    expect(d.offer.options.where((o) => o.pathId == 'dp.work.strain'), isEmpty);
  });

  test('T10 Kern nicht vollständig → kein Möglichkeiten-Baustein', () {
    final d = work();
    d.send(const Control(ControlKind.skip));
    d.send(const Control(ControlKind.skip)); // W7, Kern unvollständig
    expect(d.events, contains(Waypoint.w7));
    expect(d.thread.kern, isNot(KernStatus.complete));
    expect(d.offerKinds, isNot(contains(OfferKind.possibilities)));
  });

  test('T12 nach einem Angebot keine Frage ohne Nutzerwahl', () {
    final d = work();
    d.answer(['o.work.stable']);
    d.answer(['o.work.clarity']); // W1 → Angebot
    expect(d.reaction, isA<ShowOffer>());
    expect(
      () => d.send(const AnswerGiven('q.work.experience.1')),
      throwsA(isA<ReflectionInputError>()),
    );
  });

  test('T13 benannte und offen gelassene Felder nicht erneut erfragen', () {
    final d = work();
    d.answer(['o.work.stable']);
    d.answer(['o.work.clarity']);
    d.send(const OtherDirection.perspective(Perspective.situation));
    expect(d.reaction, isA<ShowOffer>());
    final asked = d.state.askedQuestionIds.toList();
    expect(asked.toSet().length, asked.length);
  });

  test('T14 übernommener Wert zählt nur nach ja', () {
    final d = Driver(catalog);
    d.send(const StartSession.direct(LifeArea.work));
    d.answer(['o.work.stable']);
    d.send(const OtherDirection.perspective(Perspective.valuesMotives));
    d.answer(['o.work.meaning']);
    d.send(const OtherDirection.area(LifeArea.meaning));
    // Sinn: Lage fehlt → Situation zuerst.
    d.answer(['o.meaning.situation.default']);
    expect(d.questionId, 'q.confirm.value');
    d.answer(['o.confirm.value.other']);
    expect(d.thread.valueTakeoverConfirmed, isFalse);
    expect(d.questionId, 'q.meaning.values.1');
  });

  test('T15 Spannung (Typ C) nie unterstellt', () {
    final d = work();
    d.answer(['o.work.stable']);
    d.send(const OtherDirection.perspective(Perspective.valuesMotives));
    d.answer(['o.work.security']); // nur ein Pol
    expect(
      insightCandidates(catalog, d.state).where((c) => c.type == InsightType.c),
      isEmpty,
    );
  });

  test('T16 Lebenssituation: keine Verknüpfung, keine Lage ohne Bezug', () {
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.answer(['o.entry.concern.a3']);
    d.answer(['o.entry.situation.retirement']);
    // Bereich ohne ausdrücklichen Bezug wählen.
    d.send(const OtherDirection.area(LifeArea.health));
    expect(d.thread.lifeSituationLage, isNull);
    expect(d.questionId, 'q.health.situation.1');
  });

  test('T17 abgelehnt bleibt weg bis zu einer neuen Angabe derselben '
      'Kategorie; nicht gewählt höchstens einmal erneut', () {
    final d = work();
    d.answer(['o.work.stable']);
    d.answer(['o.work.relief']);
    d.choose(OfferKind.crossCutting);
    d.answer(['o.work.family_time']);
    d.send(const Control(ControlKind.leaveOpen)); // Frage 3 → W2
    final link = d.offer.options.firstWhere((o) => o.kind == OfferKind.link);
    d.send(RejectOffer(link.key));
    expect(d.events, contains(Waypoint.w6));
    expect(d.offerKinds, isNot(contains(OfferKind.link)));
    expect(d.state.rejected.containsKey(link.key), isTrue);
  });

  test('T19 nach 3 Fragen keine weitere ohne Fortsetzung; Fortsetzung '
      'höchstens 2 Fragen bis zum nächsten Wegpunkt', () {
    final d = work();
    d.answer(['o.work.stable']); // Ausgangsfrage
    d.answer(['o.work.clarity']); // Frage 1 → W1
    d.choose(OfferKind.transition); // Frage 2
    d.answer(['o.work.skills']);
    expect(d.reaction, isA<AskQuestion>()); // Frage 3
    expect(d.thread.budgetUsed, 3);
    d.send(const Control(ControlKind.leaveOpen));
    expect(d.events, contains(Waypoint.w2));
    expect(d.reaction, isA<ShowOffer>());
    d.send(const Control(ControlKind.continueLooking));
    expect(d.reaction, isA<AskQuestion>());
    d.send(const Control(ControlKind.skip));
    if (d.reaction is AskQuestion) {
      d.send(const Control(ControlKind.skip));
    }
    expect(d.reaction, isA<ShowOffer>());
    expect(d.thread.continuationLeft, 0);
  });

  test('T20 vor dem Kern höchstens die erste Frage eines Pfads', () {
    final d = work();
    d.answer(['o.work.strained']);
    expect(d.questionId, 'q.work.strain.1');
    d.answer(['o.work.strain.time']);
    expect(d.questionId, isNot('q.work.strain.2'));
    expect(d.questionId, 'q.work.needs.1');
  });

  test(
    'T22 jede Eingabe führt zu genau einer Reaktion; Pause und Fortsetzen',
    () {
      final d = work();
      expect(d.send(const Control(ControlKind.pause)), isA<SessionPaused>());
      expect(d.send(const ResumeSession()), isA<AskQuestion>());
      expect(d.questionId, 'q.work.situation.1');
    },
  );

  test('T24 keine zwei Optionen mit gleichem Inhalt (16.3)', () {
    final d = Driver(catalog);
    d.send(const StartSession.direct(LifeArea.health));
    d.answer(['o.health.sleep']);
    d.answer(['o.health.more_sleep']);
    d.choose(OfferKind.deepen);
    d.answer(['o.health.sleep.thoughts']);
    d.send(const Control(ControlKind.leaveOpen));
    final contents = [for (final o in d.offer.options) o.contentKey];
    expect(contents.toSet().length, contents.length);
    expect(d.offerKinds, isNot(contains(OfferKind.deepen)));
  });

  test('T25 Werte-Übernahme als erste Frage zählt als Ausgangsfrage', () {
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.answer(['o.entry.concern.a3']);
    d.answer(['o.entry.situation.retirement']);
    d.choose(OfferKind.areaSuggestion); // Arbeit, Bezug bestätigt
    d.answer(['o.work.meaning']);
    final meaning = d.offer.options.firstWhere(
      (o) => o.kind == OfferKind.areaSuggestion && o.area == LifeArea.meaning,
    );
    d.send(ChooseOffer(meaning.key));
    expect(d.questionId, 'q.confirm.value');
    expect(d.question.countsToBudget, isFalse);
    d.answer(['o.confirm.value.yes']);
    d.send(const OtherDirection.perspective(Perspective.direction));
    expect(d.thread.budgetUsed, 1);
  });

  group('Korrektur einer Antwort (Plan §6.4)', () {
    test('Belastung wird aus dem aktuellen Stand neu bewertet', () {
      final d = work();
      d.answer(['o.work.strained']);
      expect(d.thread.burdenLevel, 2);
      final id = d.thread.answerIds.first;
      d.send(AnswerRevised(id, optionIds: ['o.work.stable']));
      expect(d.thread.burdenLevel, 0);
      expect(d.state.answer(id)!.isCurrent, isFalse);
      expect(
        d.reaction,
        isA<AskQuestion>(),
        reason: 'offene Frage wird erneut gezeigt',
      );
    });

    test('abhängige Erkenntniskandidaten entfallen', () {
      final d = work();
      d.answer(['o.work.stable']);
      d.answer(['o.work.relief']);
      d.choose(OfferKind.crossCutting);
      d.answer(['o.work.family_time']);
      final tensionAnswer = d.thread.lastAnswerId!;
      d.send(const Control(ControlKind.leaveOpen)); // Frage 3 → W2
      expect(
        insightCandidates(catalog, d.state).map((c) => c.key),
        contains('D:o.work.family_time'),
      );
      d.send(
        AnswerRevised(tensionAnswer, optionIds: ['o.work.tensions.other']),
      );
      expect(
        insightCandidates(catalog, d.state).map((c) => c.key),
        isNot(contains('D:o.work.family_time')),
      );
      expect(d.offerKinds, isNot(contains(OfferKind.insight)));
      expect(d.offerKinds, isNot(contains(OfferKind.link)));
    });

    test('Korrektur zu einem Schutzsignal → Schutzmodus', () {
      final d = Driver(catalog);
      d.send(const StartSession.direct(LifeArea.health));
      d.answer(['o.health.sleep']);
      d.send(
        AnswerRevised(d.thread.answerIds.first, optionIds: ['o.health.danger']),
      );
      expect(d.reaction, isA<ProtectionMode>());
    });
  });

  test('Rückkehr: eine früher nie beantwortete Kernfrage (Plan §4.5)', () {
    final d = Driver(
      catalog,
      prior: const PriorKnowledge(
        namedCells: {'work.situation'},
        answeredQuestionIds: {
          'work.situation': ['q.work.situation.1'],
        },
      ),
    );
    d.send(const StartSession.direct(LifeArea.work));
    expect(d.questionId, 'q.work.situation.2');
  });

  test('step verändert den übergebenen Zustand nicht; replay ist '
      'deterministisch', () {
    final d = work();
    d.answer(['o.work.strained']);
    final before = d.state;
    final askedBefore = before.askedQuestionIds.length;
    final engine = ReflectionEngine(catalog);
    engine.step(
      before,
      const AnswerGiven('q.work.strain.1', optionIds: ['o.work.strain.time']),
    );
    expect(before.askedQuestionIds.length, askedBefore);

    final replayed = engine.replay(d.log);
    expect(replayed.state.askedQuestionIds, d.state.askedQuestionIds);
    expect((replayed.reaction as AskQuestion).questionId, d.questionId);
  });
}
