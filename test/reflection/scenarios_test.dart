// Szenarien NF §16 auf dem Test-Katalog (Plan §8.1).

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

import 'fixtures.dart';

void main() {
  final catalog = buildFixture();

  test('16.1 offener Einstieg, berufliche Unzufriedenheit', () {
    final d = Driver(catalog);
    // 1 Einstieg mit Freitext, Selbstzuordnung Arbeit.
    d.send(const StartSession.open());
    expect(d.questionId, 'q.entry.open');
    d.answer([], text: 'Ich bin mit meinem Job unzufrieden.');
    expect(d.questionId, 'q.entry.self_assign');
    d.answer(['o.entry.area.work']);

    // 2 Ausgangsfrage Situation.
    expect(d.questionId, 'q.work.situation.1');
    expect(d.question.countsToBudget, isFalse);
    d.answer(['o.work.strained']);
    expect(d.thread.burdenLevel, 2);

    // 3 R10: erste Pfadfrage (die eine erlaubte Problemvertiefung bei B2).
    expect(d.questionId, 'q.work.strain.1');
    expect(d.thread.budgetUsed, 1);
    d.answer(['o.work.strain.time']);
    expect(d.thread.burdenLevel, 2, reason: 'Präzisierung ohne Signal');

    // 4 R11: Bedarf fehlt → Bedürfnisse.
    expect(d.questionId, 'q.work.needs.1');
    expect(d.thread.budgetUsed, 2);
    d.answer(['o.work.relief']);
    expect(d.events, contains(Waypoint.w1));

    // 5 Angebot: nur Weiterverstehen.
    expect(d.offerKinds, [
      OfferKind.deepen,
      OfferKind.transition,
      OfferKind.crossCutting,
    ]);
    expect(d.offer.options[1].perspective, Perspective.resources);
    expect(d.offer.options[0].pathId, 'dp.work.relief');
    d.choose(OfferKind.crossCutting);

    // 6 Spannungen.
    expect(d.questionId, 'q.work.tensions.1');
    expect(d.thread.budgetUsed, 3);
    d.answer(['o.work.family_time']);
    expect(d.events, contains(Waypoint.w2));

    // 7 Erkenntnis (Typ D), Verknüpfung, Möglichkeiten (zulässig).
    expect(d.offerKinds, [
      OfferKind.insight,
      OfferKind.link,
      OfferKind.possibilities,
    ]);
    expect(d.offer.options[0].insightKey, 'D:o.work.family_time');
    expect(d.offer.options[1].area, LifeArea.family);
    d.choose(OfferKind.link);

    // 8 Faden 2: Brückenangabe = Lage, R11 Bedürfnisse als Ausgangsfrage.
    expect(d.state.threads, hasLength(2));
    expect(d.questionId, 'q.family.needs.1');
    expect(d.question.countsToBudget, isFalse);
    d.answer(['o.family.time']);
    expect(d.events, contains(Waypoint.w1));

    // 9 Abschließen vorn, Erkenntnis einmal erneut, Möglichkeiten einmal
    // erneut; keine Rückverknüpfung zu Arbeit.
    expect(d.offerKinds, [
      OfferKind.close,
      OfferKind.insight,
      OfferKind.possibilities,
    ]);
    expect(d.offer.options[1].insightKey, 'D:o.work.family_time');
    d.choose(OfferKind.insight);
    expect(d.reaction, isA<FlowStep>());

    // 10 Erkenntnisablauf, vom Nutzer formuliert → W4.
    d.send(
      FlowStepAnswered(
        freeText: FreeText.fromUser('… die Zeit mit meiner Familie.'),
      ),
    );
    d.send(const FlowFinished(FlowOutcome.completed));
    expect(d.events, contains(Waypoint.w4));

    // 11 Abschließen vorn, Ressourcen als natürlicher Übergang;
    // Möglichkeiten zweimal nicht gewählt → erscheinen nicht mehr.
    expect(d.offerKinds.first, OfferKind.close);
    expect(d.offerKinds, contains(OfferKind.transition));
    expect(
      d.offer.options
          .firstWhere((o) => o.kind == OfferKind.transition)
          .perspective,
      Perspective.resources,
    );
    expect(d.offerKinds, isNot(contains(OfferKind.possibilities)));
    expect(d.offerKinds, isNot(contains(OfferKind.insight)));
    // ABWEICHUNG vom Beispiel (zur Klärung vorgelegt): Die Antwort „Mehr
    // Zeit mit nahestehenden Menschen“ trägt das Querschnittsthema Energie.
    // Nach NF §9.5 Nr. 3 erscheint deshalb zusätzlich „Wo wirkt sich das
    // noch aus?“; das Beispiel zeigt nur zwei Optionen.
    expect(d.offerKinds, contains(OfferKind.crossCutting));
    d.send(const Control(ControlKind.close));
    expect(d.reaction, isA<SessionClosed>());
    expect((d.reaction as SessionClosed).kind, CloseKind.withOptionalKeep);
  });

  test('16.3 direkter Einstieg Gesundheit', () {
    final d = Driver(catalog);
    d.send(const StartSession.direct(LifeArea.health));
    expect(d.questionId, 'q.health.situation.1');
    d.answer(['o.health.sleep']);
    expect(d.thread.burdenLevel, 1);

    expect(d.questionId, 'q.health.needs.1');
    d.answer(['o.health.more_sleep']);
    expect(d.events, contains(Waypoint.w1));

    expect(d.offerKinds, [OfferKind.deepen, OfferKind.transition]);
    expect(d.offer.options[1].perspective, Perspective.resources);
    d.choose(OfferKind.deepen);

    expect(d.questionId, 'q.health.sleep.1');
    expect(d.thread.budgetUsed, 2);
    d.answer(['o.health.sleep.thoughts']);

    expect(d.questionId, 'q.health.sleep.2');
    expect(d.thread.budgetUsed, 3);
    d.send(const Control(ControlKind.leaveOpen));
    expect(d.events, contains(Waypoint.w2));
    expect(d.thread.field(Perspective.resources), FieldStatus.leftOpen);

    // Möglichkeiten zulässig; die inhaltsgleiche Pfadfrage „kleiner Schritt“
    // erscheint nicht zusätzlich; Übergang Wünsche & Richtung.
    expect(d.offerKinds, [OfferKind.possibilities, OfferKind.transition]);
    expect(d.offer.options[1].perspective, Perspective.direction);
    expect(d.offerKinds, isNot(contains(OfferKind.deepen)));
    d.send(const Control(ControlKind.close));
    expect(d.reaction, isA<SessionClosed>());
  });

  test('16.3 Variante Belastung (a–e)', () {
    final d = Driver(catalog);
    d.send(const StartSession.direct(LifeArea.health));
    // a: psychisch belastet → B2 + sensibel, Hilfehinweis sichtbar.
    d.answer(['o.health.psych']);
    expect(d.thread.burdenLevel, 2);
    expect(d.thread.sensitive, isTrue);
    expect(d.question.helpVisible, isTrue);
    // b: Bedürfnisse offen lassen → Ausweich Werte offen lassen.
    expect(d.questionId, 'q.health.needs.1');
    d.send(const Control(ControlKind.leaveOpen));
    expect(d.questionId, 'q.health.values.1');
    d.send(const Control(ControlKind.leaveOpen));
    expect(d.thread.kern, KernStatus.provisional);
    expect(d.events, containsAll([Waypoint.w1, Waypoint.w7]));
    expect(d.offerKinds, [
      OfferKind.transition,
      OfferKind.perspectiveChange,
      OfferKind.helpOrientation,
    ]);
    expect(d.offer.options.first.perspective, Perspective.resources);
    // c: Andere Richtung → Erleben „Überwältigt“ → B3 → W10.
    d.send(const OtherDirection.perspective(Perspective.experience));
    expect(d.questionId, 'q.health.experience.1');
    d.answer(['o.health.overwhelmed']);
    expect(d.thread.burdenLevel, 3);
    expect(d.events, contains(Waypoint.w10));
    expect(d.offerKinds, [
      OfferKind.stabilizeResources,
      OfferKind.stabilizeSelfDistance,
    ]);
    expect(d.offer.helpVisible, isTrue);
  });

  test(
    '16.3 d/e: ausdrückliche Fortsetzung bei B3, Häufigkeit ohne Signal',
    () {
      final d = Driver(catalog);
      d.send(const StartSession.direct(LifeArea.health));
      d.answer(['o.health.psych']);
      d.answer(['o.health.more_sleep']); // Bedarf → Kern vollständig
      d.send(const OtherDirection.perspective(Perspective.experience));
      d.answer(['o.health.exhausted']); // 2 × hoch → B3
      expect(d.thread.burdenLevel, 3);
      expect(d.events, contains(Waypoint.w10));
      // d: „Weiter anschauen“ ausdrücklich → Problemvertiefung erlaubt.
      expect(d.offer.continueLookingAvailable, isTrue);
      d.send(const Control(ControlKind.continueLooking));
      expect(d.questionId, 'q.health.exhaustion.1');
      expect(d.question.helpVisible, isTrue);
      // e: „Eigentlich immer“ → kein neues Signal, kein erneutes W10.
      d.answer(['o.health.always']);
      expect(d.thread.burdenLevel, 3);
      expect(d.events, isNot(contains(Waypoint.w10)));
    },
  );

  test('16.5 Lebenssituation Ruhestand', () {
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.answer(['o.entry.concern.a3']);
    expect(d.questionId, 'q.entry.a3');
    d.answer(['o.entry.situation.retirement']);
    expect(d.offerKinds, everyElement(OfferKind.areaSuggestion));
    expect(d.offer.options.first.area, LifeArea.work);
    d.choose(OfferKind.areaSuggestion);

    // 4 Bezug bestätigt → Lage; A3 → Werte, Formulierung Ruhestand.
    expect(d.questionId, 'q.work.values.1');
    expect(d.question.variant, LifeSituationType.retirement);
    d.answer(['o.work.meaning']);
    expect(d.events, contains(Waypoint.w1));

    // 5 Übergang Spannungen und Bereichsvorschlag Sinn; keine Möglichkeiten.
    expect(d.offerKinds, [OfferKind.transition, OfferKind.areaSuggestion]);
    expect(d.offer.options[0].perspective, Perspective.tensions);
    expect(d.offer.options[1].area, LifeArea.meaning);
    d.choose(OfferKind.transition);

    // 6 Spannungsoption selbst gewählt.
    expect(d.questionId, 'q.work.tensions.1');
    expect(d.thread.budgetUsed, 1);
    d.answer(['o.work.retire_tension']);
    // 7, 8 Spannungspfad (im Beispiel zwei Fragen).
    expect(d.questionId, 'q.work.retire.1');
    d.answer([], text: 'Vormittags');
    expect(d.questionId, 'q.work.retire.2');
    d.answer([], text: 'Feste Vormittage für etwas Sinnvolles');
    expect(d.events, contains(Waypoint.w2));

    // 9 Erkenntnis Typ C, Möglichkeiten zulässig, Bereichsvorschlag Sinn.
    expect(d.offerKinds, [
      OfferKind.insight,
      OfferKind.possibilities,
      OfferKind.areaSuggestion,
    ]);
    expect(d.offer.options[0].insightKey, 'C:structure_spontaneity');
    d.choose(OfferKind.areaSuggestion);

    // 10 Werte-Übernahme als Ausgangsfrage.
    expect(d.questionId, 'q.confirm.value');
    expect(d.question.params['value'], 'o.work.meaning');
    expect(d.question.countsToBudget, isFalse);
    d.answer(['o.confirm.value.yes']);
    expect(d.thread.kern, KernStatus.complete);
    expect(d.events, contains(Waypoint.w1));

    // 11 Abschließen vorn, Spannung einmal erneut.
    expect(d.offerKinds.first, OfferKind.close);
    expect(d.offerKinds, contains(OfferKind.insight));

    // 12 Andere Richtung: Wünsche & Richtung → Frage 1 des Budgets (T25).
    d.send(const OtherDirection.perspective(Perspective.direction));
    expect(d.questionId, 'q.meaning.direction.1');
    expect(d.thread.budgetUsed, 1);
    d.answer(['o.meaning.try']);
    expect(d.events, contains(Waypoint.w8));

    // 13 W8: Möglichkeiten vorrangig, Abschließen nicht vorn.
    expect(d.offerKinds.first, OfferKind.possibilities);
    expect(d.offerKinds, isNot(contains(OfferKind.close)));
    d.choose(OfferKind.possibilities);
    d.send(const FlowFinished(FlowOutcome.completed));
    expect(d.events, contains(Waypoint.w5));
    expect(d.offerKinds.first, OfferKind.close);
  });

  test('16.5 Schritt 9 mit dem dreistufigen Spannungsmuster (RM 7.1)', () {
    // ABWEICHUNG vom Beispiel (zur Klärung vorgelegt): Hat der
    // Spannungspfad noch eine offene Frage, setzt NF §9.5 „Vertiefen“ vor
    // den Bereichsvorschlag. Das Beispiel zeigt den Bereichsvorschlag.
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.answer(['o.entry.concern.a3']);
    d.answer(['o.entry.situation.retirement']);
    d.choose(OfferKind.areaSuggestion);
    d.answer(['o.work.meaning']);
    d.choose(OfferKind.transition);
    d.answer(['o.work.other_tension']);
    expect(d.questionId, 'q.generic.tensions.1');
    d.answer([], text: 'Vormittags');
    d.answer([], text: 'Feste Vormittage');
    expect(d.events, contains(Waypoint.w2));
    expect(d.offerKinds, [
      OfferKind.insight,
      OfferKind.possibilities,
      OfferKind.deepen,
    ]);
  });

  test('16.4 Hilfeführung aus dem Einstieg, Möglichkeiten ohne Kern', () {
    final d = Driver(catalog);
    d.send(const StartSession.open());
    d.send(const Control(ControlKind.stuck));
    expect(d.reaction, isA<FlowStep>());
    d.send(
      FlowStepAnswered(freeText: FreeText.fromUser('Beim Malen im Urlaub')),
    );
    d.send(const FlowFinished(FlowOutcome.completed));
    expect(d.events, contains(Waypoint.w9));
    expect(d.offerKinds, contains(OfferKind.possibilities));
    expect(d.state.threads, isEmpty);
  });
}
