// Diagnose: Woraus entstehen Erkenntnisangebote je Bereich? (PO-Auftrag
// 2026-12-01, Punkt 5). Gleiches simuliertes Verhalten wie idle_rate.dart;
// zählt je Bereich, welche Kandidatentypen (A–E) an Angeboten reif sind,
// welche angeboten werden, welche Perspektiven bis zum ersten Angebot
// gefragt werden, und die Merkmale der Optionen des Bereichs.
//
// Aufruf: dart run tool/measure/insight_diagnosis.dart [catalog.json]

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/insights/candidates.dart';
import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

const runs = 300;

void main(List<String> args) {
  final path = args.isEmpty ? 'assets/content/catalog.v1.json' : args.first;
  final catalog = Catalog.fromJson(
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
  );
  final engine = ReflectionEngine(catalog);
  for (final area in LifeArea.values) {
    final ripe = <InsightType, int>{};
    final offered = <InsightType, int>{};
    final perspectives = <Perspective, int>{};
    var sensitiveRuns = 0, b3Runs = 0;
    for (var seed = 0; seed < runs; seed++) {
      final rnd = Random(area.number * 10000 + seed);
      var state = SessionState();
      ReflectionInput input = StartSession.direct(area);
      var offers = 0;
      final seenRipe = <InsightType>{}, seenOffered = <InsightType>{};
      var sens = false, b3 = false;
      for (var step = 0; step < 60; step++) {
        final s = engine.step(state, input);
        state = s.state;
        final r = s.reaction;
        if (r is AskQuestion) {
          final p = catalog.question(r.questionId)!.perspective;
          if (offers == 0 && p != null) {
            perspectives[p] = (perspectives[p] ?? 0) + 1;
          }
          input = _answer(catalog.question(r.questionId)!, catalog, rnd);
        } else if (r is ShowOffer) {
          offers++;
          final t = state.thread;
          if (t != null && t.sensitive) sens = true;
          if (t != null && t.burdenLevel >= 3) b3 = true;
          for (final c in insightCandidates(catalog, state)) {
            seenRipe.add(c.type);
          }
          for (final o in r.options) {
            if (o.kind == OfferKind.insight) {
              seenOffered.add(switch (o.insightKey!.substring(0, 1)) {
                'A' => InsightType.a,
                'B' => InsightType.b,
                'C' => InsightType.c,
                'D' => InsightType.d,
                _ => InsightType.e,
              });
            }
          }
          if (offers >= 3) break;
          final choices = [
            for (final o in r.options)
              if (o.kind != OfferKind.close)
                ChooseOffer(o.key) as ReflectionInput,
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
      for (final t in seenRipe) {
        ripe[t] = (ripe[t] ?? 0) + 1;
      }
      for (final t in seenOffered) {
        offered[t] = (offered[t] ?? 0) + 1;
      }
      if (sens) sensitiveRuns++;
      if (b3) b3Runs++;
    }
    String fmt(Map<InsightType, int> m) => [
      for (final t in InsightType.values)
        '${t.name.toUpperCase()} ${(100 * (m[t] ?? 0) / runs).round()}',
    ].join(' ');
    // Optionsmerkmale des Bereichs (Kern- und Pfadfragen).
    final options = {
      for (final q in catalog.questions)
        if (q.area == area && !q.meta.deprecated)
          for (final id in q.optionIds) ?catalog.option(id),
    }.where((o) => !o.isOther && !o.meta.deprecated);
    int count(bool Function(AnswerOption) f) => options.where(f).length;
    stdout.writeln(
      '${area.number} ${area.label}\n'
      '  reif (% Läufe): ${fmt(ripe)}\n'
      '  angeboten:      ${fmt(offered)}\n'
      '  sensibel: ${(100 * sensitiveRuns / runs).round()} %, '
      'B3: ${(100 * b3Runs / runs).round()} %\n'
      '  Perspektiven bis 1. Angebot: '
      '${perspectives.entries.map((e) => '${e.key.code} ${e.value}').join(', ')}\n'
      '  Optionen ${options.length}: Ressource ${count((o) => o.resource)}, '
      'Bedürfnis ${count((o) => o.needs.isNotEmpty)}, '
      'Wert ${count((o) => o.values.isNotEmpty)}, '
      'Pol ${count((o) => o.tensions.isNotEmpty)}, '
      'Querverb. ${count((o) => o.crossLinks.isNotEmpty)}, '
      'Richtung≠beob. ${count((o) => o.direction != null && o.direction != DirectionTag.observe)}, '
      'sensibel ${count((o) => o.protection != ProtectionTag.none)}',
    );
  }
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
