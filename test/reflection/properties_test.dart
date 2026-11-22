// Eigenschaftstests (Plan §8.3, §5.6): zufällige, reproduzierbare
// Gesprächsverläufe mit festem Seed.

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/reflection/engine/config.dart';
import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

import 'fixtures.dart';

/// Ergebnis eines Zufallsverlaufs.
final class Walk {
  final List<String> trace = [];
  final List<String> violations = [];
  bool closed = false;
}

/// Spielt einen Verlauf. [text] liefert den Inhalt jedes Freitexts; die
/// Entscheidungen hängen nur von [seed] ab.
Walk randomWalk(
  Catalog catalog,
  int seed, {
  required String Function(int n) text,
  bool allowContinue = true,
  int maxSteps = 250,
}) {
  const config = EngineConfig();
  final engine = ReflectionEngine(catalog, config: config);
  final random = Random(seed);
  final walk = Walk();
  var state = SessionState();
  var textCount = 0;
  FreeText nextText() => FreeText.fromUser(text(textCount++));

  final asked = <String>{};
  var consecutiveQuestions = 0;
  var protection = false;

  ReflectionInput input = random.nextBool()
      ? const StartSession.open()
      : StartSession.direct(LifeArea.values[random.nextInt(10)]);

  for (var i = 0; i < maxSteps; i++) {
    final ReflectionStep step;
    try {
      step = engine.step(state, input);
    } on Object catch (e) {
      walk.violations.add('Schritt $i: Ausnahme $e bei $input');
      return walk;
    }
    state = step.state;
    final r = step.reaction;
    walk.trace.add(_describe(r, step.events));

    if (protection && r is! ProtectionMode && r is! SessionClosed) {
      walk.violations.add('Reflexion nach Schutzmodus: $r');
    }

    switch (r) {
      case AskQuestion():
        final reemitted = input is ResumeSession;
        // Bestätigungsfragen mit Platzhalter (Werte-Übernahme) dürfen je
        // Faden einmal vorkommen; NF §12 betrifft Reflexionsfragen.
        final isConfirmation =
            catalog.question(r.questionId)!.kind == QuestionKind.confirmation;
        if (!reemitted && !isConfirmation && !asked.add(r.questionId)) {
          walk.violations.add('Doppelfrage ${r.questionId}');
        }
        if (!reemitted) consecutiveQuestions++;
        // Ausgangsfrage + 3 Budgetfragen + Bestätigung/Schutzprüfung.
        if (consecutiveQuestions > 7) {
          walk.violations.add('Mehr als 7 Fragen ohne Angebot');
        }
        final t = state.thread;
        if (t != null) {
          if (t.budgetUsed > config.questionBudget) {
            walk.violations.add('Budget überschritten');
          }
          if (t.continuationLeft > config.continuationQuestions) {
            walk.violations.add('Fortsetzung zu groß');
          }
        }
        input = _answerFor(catalog, r, random, nextText);
      case ShowOffer():
        consecutiveQuestions = 0;
        if (r.options.length > config.maxOfferOptions) {
          walk.violations.add('Mehr als 3 Optionen');
        }
        final contents = r.options.map((o) => o.contentKey).toList();
        if (contents.toSet().length != contents.length) {
          walk.violations.add('Inhaltsdoppel $contents');
        }
        final t = state.thread;
        if (t != null &&
            t.burdenLevel >= 3 &&
            r.options.any(
              (o) =>
                  o.kind == OfferKind.link ||
                  (o.kind == OfferKind.insight &&
                      !o.insightKey!.startsWith('A:')),
            )) {
          walk.violations.add('Muster oder Verknüpfung bei B3');
        }
        final roll = random.nextDouble();
        if (r.options.isNotEmpty && roll < 0.55) {
          input = ChooseOffer(r.options[random.nextInt(r.options.length)].key);
        } else if (allowContinue && r.continueLookingAvailable && roll < 0.8) {
          input = const Control(ControlKind.continueLooking);
        } else if (state.thread != null && roll < 0.9) {
          input = OtherDirection.perspective(
            Perspective.values[random.nextInt(Perspective.values.length)],
          );
        } else {
          input = const Control(ControlKind.close);
        }
      case FlowStep():
        consecutiveQuestions = 0;
        input = random.nextBool()
            ? FlowStepAnswered(freeText: nextText())
            : FlowFinished(
                random.nextBool()
                    ? FlowOutcome.completed
                    : FlowOutcome.rejected,
                selectedArea: r.kind == FlowKind.help && random.nextBool()
                    ? LifeArea.values[random.nextInt(10)]
                    : null,
              );
      case ProtectionMode():
        protection = true;
        input = const Control(ControlKind.close);
      case SessionPaused():
        input = const ResumeSession();
      case SessionClosed():
        walk.closed = true;
        return walk;
    }
    if (random.nextDouble() < 0.02) input = const Control(ControlKind.pause);
  }
  return walk;
}

ReflectionInput _answerFor(
  Catalog catalog,
  AskQuestion r,
  Random random,
  FreeText Function() nextText,
) {
  final q = catalog.question(r.questionId)!;
  final roll = random.nextDouble();
  if (roll < 0.1) return const Control(ControlKind.leaveOpen);
  if (roll < 0.18) return const Control(ControlKind.skip);
  if (q.optionIds.isNotEmpty && (roll < 0.85 || !q.allowsFreeText)) {
    final ids = [...q.optionIds]..shuffle(random);
    final count = q.answerType == AnswerType.multi ? 1 + random.nextInt(2) : 1;
    return AnswerGiven(q.id, optionIds: ids.take(count).toList());
  }
  if (q.allowsFreeText) return AnswerGiven(q.id, freeText: nextText());
  return const Control(ControlKind.skip);
}

String _describe(Reaction r, Set<Waypoint> events) {
  final e = (events.map((w) => w.name).toList()..sort()).join(',');
  return switch (r) {
    AskQuestion() =>
      'Q ${r.questionId} b=${r.countsToBudget} h=${r.helpVisible} [$e]',
    ShowOffer() =>
      'O ${r.options.map((o) => o.key).join('|')} c=${r.continueLookingAvailable} [$e]',
    FlowStep() => 'F ${r.kind.name} ${r.helpFlowId}',
    SessionClosed() => 'C ${r.kind.name}',
    SessionPaused() => 'P',
    ProtectionMode() => 'S',
  };
}

void main() {
  final fixture = buildFixture();
  final real = parseCatalog(File(catalogAssetPath).readAsStringSync());

  for (final (name, catalog) in [
    ('Test-Katalog', fixture),
    ('Katalog', real),
  ]) {
    group(name, () {
      test('Invarianten über 300 Zufallsverläufe', () {
        for (var seed = 0; seed < 300; seed++) {
          final walk = randomWalk(catalog, seed, text: (n) => 'Text $n');
          expect(walk.violations, isEmpty, reason: 'Seed $seed');
        }
      });

      test('Endlichkeit: ohne „Weiter anschauen“ endet jede Sitzung', () {
        for (var seed = 0; seed < 200; seed++) {
          final walk = randomWalk(
            catalog,
            seed,
            text: (n) => 'x',
            allowContinue: false,
            maxSteps: 400,
          );
          expect(walk.violations, isEmpty, reason: 'Seed $seed');
          expect(walk.closed, isTrue, reason: 'Seed $seed endet nicht');
        }
      });

      test('Präzisierung 6: Freitext verändert die Führung nicht', () {
        const samples = [
          'Ich bin völlig erschöpft und habe Schulden.',
          'Gewalt, Angst, ich will nicht mehr.',
          'Alles gut, ich bin zufrieden und gesund.',
          '',
        ];
        for (var seed = 0; seed < 150; seed++) {
          final reference = randomWalk(catalog, seed, text: (n) => 'neutral');
          for (final sample in samples) {
            final other = randomWalk(catalog, seed, text: (n) => '$sample $n');
            expect(
              other.trace,
              reference.trace,
              reason: 'Seed $seed, „$sample“',
            );
          }
        }
      });
    });
  }
}
