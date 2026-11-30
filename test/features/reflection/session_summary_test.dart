// Emulator-Befund (2026-11-30): Präzisierungen aus Pfadfragen der
// Bedürfnis-Zelle (z. B. „Gedanken“) sind keine Bedürfnisse.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/features/possibilities/possibility_space.dart';
import 'package:mein_lebensplan/features/reflection/session_summary.dart';
import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

void main() {
  final catalog = parseCatalog(File(catalogAssetPath).readAsStringSync());

  test('Pfad-Präzisierung erscheint unter „Du hast genannt“, nicht unter '
      '„Was du brauchst“; der Möglichkeitsbezug nennt das Bedürfnis', () {
    final engine = ReflectionEngine(catalog);
    String id(String questionId, String label) => catalog
        .question(questionId)!
        .optionIds
        .firstWhere((o) => catalog.option(o)!.label == label);

    var step = engine.step(
      SessionState(),
      const StartSession.direct(LifeArea.health),
    );
    step = engine.step(
      step.state,
      AnswerGiven(
        'q.health.situation.1',
        optionIds: [
          id(
            'q.health.situation.1',
            'Ich schlafe schlecht oder bin häufig erschöpft.',
          ),
        ],
      ),
    );
    final needsQ = (step.reaction as AskQuestion).questionId;
    step = engine.step(
      step.state,
      AnswerGiven(needsQ, optionIds: [id(needsQ, 'Mehr Schlaf und Erholung')]),
    );
    final offer = step.reaction as ShowOffer;
    step = engine.step(
      step.state,
      ChooseOffer(
        offer.options.firstWhere((o) => o.kind == OfferKind.deepen).key,
      ),
    );
    final pathQ = (step.reaction as AskQuestion).questionId;
    expect(pathQ, 'q.health.needs.dp1.1');
    step = engine.step(
      step.state,
      AnswerGiven(pathQ, optionIds: [id(pathQ, 'Gedanken')]),
    );

    final summary = SessionSummary.fromState(catalog, step.state);
    expect(summary.needs, ['Mehr Schlaf und Erholung']);
    expect(summary.named, contains('Gedanken'));
    final space = possibilitySpace(catalog, step.state);
    expect(
      space.first.relation,
      'Das könnte zu „Mehr Schlaf und Erholung“ passen.',
    );
  });
}
