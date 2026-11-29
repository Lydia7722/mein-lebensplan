// Leerlauf-Messung (PO-Auftrag 2026-11-29, Abschnitt 5).
//
// Je Bereich 300 Zufallsverläufe mit festem Seed auf dem echten Katalog.
// Verhalten der simulierten Person:
// - Direkter Einstieg in den Bereich.
// - Fragen mit Optionen: 80 % eine Option (bei Mehrfachauswahl 1–2),
//   10 % „offen lassen“, 5 % „überspringen“, 5 % eigene Worte.
// - Reine Freitextfragen: 85 % eigene Worte, 10 % offen lassen,
//   5 % überspringen.
// - Angebote: zufällige Wahl unter den Optionen und „Weiter anschauen“;
//   „Für heute abschließen“ wird nicht gewählt. Abläufe enden regulär.
// - Die Sitzung endet nach dem dritten Angebot oder nach 60 Schritten.
//
// Kennzahlen:
// - Kern erreicht: am Ende hat mindestens ein Faden einen vollständigen
//   oder vorläufigen Kern.
// - Leerlauf: Kern erreicht, aber kein Erkenntnis- oder
//   Möglichkeitsangebot gesehen. Angegeben als Anteil aller Sitzungen und
//   als Anteil der Sitzungen mit Kern.
// - Fragen bis zum ersten Angebot (Durchschnitt).
//
// Aufruf: dart run tool/measure/idle_rate.dart [catalog.json]

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

const runsPerArea = 300;

void main(List<String> args) {
  final path = args.isEmpty ? 'assets/content/catalog.v1.json' : args.first;
  final catalog = Catalog.fromJson(
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
  );
  final engine = ReflectionEngine(catalog);

  var totalRuns = 0, totalKern = 0, totalIdle = 0;
  var totalQuestions = 0, totalWithOffer = 0;
  var totalInsight = 0, totalPossibilities = 0;
  var totalFirst = 0, totalPattern = 0;
  stdout.writeln(
    'Bereich | Kern | Leerlauf (alle) | Leerlauf (mit Kern) | '
    'Fragen bis 1. Angebot | mit Erkenntnisangebot | mit Möglichkeiten | '
    '1. Angebot mit Erkenntnis/Möglichkeiten | Muster-Erkenntnis (B–E)',
  );
  for (final area in LifeArea.values) {
    var kern = 0, idle = 0, questions = 0, withOffer = 0;
    var insight = 0, possibilities = 0, first = 0, pattern = 0;
    for (var seed = 0; seed < runsPerArea; seed++) {
      final r = _run(engine, catalog, area, Random(area.number * 10000 + seed));
      if (r.kern) kern++;
      if (r.kern && !r.insight && !r.possibilities) idle++;
      if (r.insight) insight++;
      if (r.possibilities) possibilities++;
      if (r.firstOfferSignal) first++;
      if (r.patternInsight) pattern++;
      if (r.questionsToFirstOffer != null) {
        questions += r.questionsToFirstOffer!;
        withOffer++;
      }
    }
    totalRuns += runsPerArea;
    totalKern += kern;
    totalIdle += idle;
    totalQuestions += questions;
    totalWithOffer += withOffer;
    totalInsight += insight;
    totalPossibilities += possibilities;
    totalFirst += first;
    totalPattern += pattern;
    stdout.writeln(
      '${area.number} ${area.label} | ${_p(kern, runsPerArea)} | '
      '${_p(idle, runsPerArea)} | ${_p(idle, kern)} | '
      '${(questions / max(withOffer, 1)).toStringAsFixed(1)} | '
      '${_p(insight, runsPerArea)} | ${_p(possibilities, runsPerArea)} | '
      '${_p(first, runsPerArea)} | ${_p(pattern, runsPerArea)}',
    );
  }
  stdout.writeln(
    'GESAMT | ${_p(totalKern, totalRuns)} | ${_p(totalIdle, totalRuns)} | '
    '${_p(totalIdle, totalKern)} | '
    '${(totalQuestions / max(totalWithOffer, 1)).toStringAsFixed(1)} | '
    '${_p(totalInsight, totalRuns)} | ${_p(totalPossibilities, totalRuns)} | '
    '${_p(totalFirst, totalRuns)} | ${_p(totalPattern, totalRuns)}',
  );
}

String _p(int a, int b) =>
    b == 0 ? '–' : '${(100 * a / b).toStringAsFixed(1)} %';

final class _Result {
  bool kern = false;
  bool insight = false;
  bool possibilities = false;
  bool firstOfferSignal = false;
  bool patternInsight = false;
  int? questionsToFirstOffer;
}

_Result _run(
  ReflectionEngine engine,
  Catalog catalog,
  LifeArea area,
  Random rnd,
) {
  final result = _Result();
  var state = SessionState();
  ReflectionInput input = StartSession.direct(area);
  var offers = 0, questions = 0;
  for (var step = 0; step < 60; step++) {
    final s = engine.step(state, input);
    state = s.state;
    final r = s.reaction;
    if (r is AskQuestion) {
      questions++;
      input = _answer(catalog.question(r.questionId)!, catalog, rnd);
    } else if (r is ShowOffer) {
      result.questionsToFirstOffer ??= questions;
      offers++;
      if (offers == 1) {
        result.firstOfferSignal = r.options.any(
          (o) =>
              o.kind == OfferKind.insight || o.kind == OfferKind.possibilities,
        );
      }
      if (r.options.any(
        (o) => o.kind == OfferKind.insight && !o.insightKey!.startsWith('A:'),
      )) {
        result.patternInsight = true;
      }
      if (r.options.any((o) => o.kind == OfferKind.insight)) {
        result.insight = true;
      }
      if (r.options.any((o) => o.kind == OfferKind.possibilities)) {
        result.possibilities = true;
      }
      if (offers >= 3) break;
      final choices = [
        for (final o in r.options)
          if (o.kind != OfferKind.close) ChooseOffer(o.key) as ReflectionInput,
        if (r.continueLookingAvailable)
          const Control(ControlKind.continueLooking),
      ];
      if (choices.isEmpty) break;
      input = choices[rnd.nextInt(choices.length)];
    } else if (r is FlowStep) {
      input = const FlowFinished(FlowOutcome.completed);
    } else {
      break;
    }
  }
  result.kern = state.threads.any((t) => t.kern != KernStatus.incomplete);
  return result;
}

ReflectionInput _answer(Question q, Catalog catalog, Random rnd) {
  final options = [
    for (final id in q.optionIds)
      if (catalog.option(id) case final o? when !o.isOther) o,
  ];
  final roll = rnd.nextDouble();
  if (options.isNotEmpty) {
    if (roll < 0.80) {
      options.shuffle(rnd);
      final n = q.answerType == AnswerType.multi && rnd.nextBool() ? 2 : 1;
      return AnswerGiven(
        q.id,
        optionIds: [for (final o in options.take(n)) o.id],
      );
    }
    if (roll < 0.90) return const Control(ControlKind.leaveOpen);
    if (roll < 0.95 || !q.allowsFreeText) {
      return const Control(ControlKind.skip);
    }
    return AnswerGiven(q.id, freeText: FreeText.fromUser('eigene Worte'));
  }
  if (roll < 0.85 && q.allowsFreeText) {
    return AnswerGiven(q.id, freeText: FreeText.fromUser('eigene Worte'));
  }
  if (roll < 0.95) return const Control(ControlKind.leaveOpen);
  return const Control(ControlKind.skip);
}
