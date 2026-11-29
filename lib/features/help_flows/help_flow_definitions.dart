// Hilfeführungen 13.1–13.7 (NUTZERFUEHRUNG.md §13). Texte aus NF §13
// übernommen; Verbindungstexte VORLÄUFIG [A], fachlich zu prüfen (FP7).
//
// Gemeinsame Regeln (NF §13.0): Start nur durch Nutzerwahl, höchstens
// 4 Fragen, definierter Endpunkt (W9), keine Kette, jederzeit abbrechbar.

/// Ein Schritt: Hinweis (ohne Antwort), Auswahl oder offene Frage.
sealed class HelpStep {
  const HelpStep();
}

final class HelpMessage extends HelpStep {
  const HelpMessage(this.text);

  final String text;
}

final class HelpChoice extends HelpStep {
  const HelpChoice(this.question, this.branches);

  final String question;

  /// Wahl → Folgeschritte dieser Wahl.
  final Map<String, List<HelpStep>> branches;
}

final class HelpQuestion extends HelpStep {
  const HelpQuestion(this.text, {this.hint, this.areaChoice = false});

  final String text;
  final String? hint;

  /// Antwort ist ein Lebensbereich (13.1: „Wo im Leben …?“).
  final bool areaChoice;
}

/// Endpunkt einer Hilfeführung (NF §13).
enum HelpEndpoint {
  /// 13.1: Bereich gewählt → Faden beginnt; sonst ruhiger Satz.
  areaOrRest,

  /// 13.2, 13.4, 13.5: Angebot (W9).
  offer,

  /// 13.3: eigene Worte als Richtung oder Interesse festhalten,
  /// Erkundungsexperiment, abschließen.
  keepWords,

  /// 13.6: Übergang in den Versuch (Experiment-Format).
  smallTrial,
}

final class HelpFlow {
  const HelpFlow({
    required this.id,
    required this.title,
    required this.steps,
    required this.endpoint,
    this.closingText,
  });

  final String id;

  /// Wie der Nutzer die Hilfeführung auswählt („Ich komme nicht weiter“).
  final String title;
  final List<HelpStep> steps;
  final HelpEndpoint endpoint;
  final String? closingText;

  /// Höchstzahl Fragen in einem beliebigen Zweig (T18: ≤ 4).
  int get maxQuestions => _count(steps);

  static int _count(List<HelpStep> steps) {
    var n = 0;
    var branchMax = 0;
    for (final s in steps) {
      switch (s) {
        case HelpMessage():
          break;
        case HelpQuestion():
          n++;
        case HelpChoice():
          n++;
          for (final b in s.branches.values) {
            final c = _count(b);
            if (c > branchMax) branchMax = c;
          }
      }
    }
    return n + branchMax;
  }
}

const helpFlows = <String, HelpFlow>{
  '13.1': HelpFlow(
    id: '13.1',
    title: 'Ich weiß gar nicht, was mich beschäftigt.',
    endpoint: HelpEndpoint.areaOrRest,
    closingText: 'Vielleicht ist gerade nichts dringend. Auch das ist gut.',
    steps: [
      HelpMessage(
        'Das ist völlig in Ordnung. Wir können uns langsam '
        'annähern.',
      ),
      HelpChoice('Womit möchtest du beginnen?', {
        'mit einem Gefühl': [
          HelpQuestion(
            'Wo im Leben spürst du das am meisten?',
            areaChoice: true,
          ),
        ],
        'mit einem Ereignis': [
          HelpQuestion('Was ist in letzter Zeit passiert, das dir nachgeht?'),
        ],
        'mit einer Alltagsbeobachtung': [
          HelpQuestion(
            'Was hat dir diese Woche Kraft gegeben, was hat Kraft '
            'gekostet?',
          ),
        ],
      }),
    ],
  ),
  '13.2': HelpFlow(
    id: '13.2',
    title: 'Ich kann meine Situation nicht richtig beschreiben.',
    endpoint: HelpEndpoint.offer,
    steps: [
      HelpMessage('Du musst das nicht genau beschreiben können.'),
      HelpQuestion(
        'Denk an einen typischen Moment. Was passiert da?',
        hint: 'Am meisten beschäftigt mich … / Es fühlt sich an, als ob …',
      ),
    ],
  ),
  '13.3': HelpFlow(
    id: '13.3',
    title: 'Ich weiß nicht, was ich eigentlich möchte.',
    endpoint: HelpEndpoint.keepWords,
    steps: [
      HelpMessage(
        'Viele wissen das nicht genau. Oft findet man es eher beim '
        'Ausprobieren.',
      ),
      HelpChoice('Wie möchtest du dich annähern?', {
        'über Abgrenzung': [
          HelpQuestion('Was möchtest du auf keinen Fall?'),
          HelpQuestion('Was wäre stattdessen da?'),
        ],
        'über Energie': [
          HelpQuestion('Wann hast du dich zuletzt lebendig gefühlt?'),
        ],
        'über Vorbilder': [
          HelpQuestion(
            'Bei wem denkst du: So ähnlich hätte ich es auch gern? '
            'Was genau daran?',
          ),
        ],
      }),
    ],
  ),
  '13.4': HelpFlow(
    id: '13.4',
    title: 'Ich kann mich nicht entscheiden.',
    endpoint: HelpEndpoint.offer,
    closingText: 'Es ist auch eine Entscheidung, noch nicht zu entscheiden.',
    steps: [
      HelpQuestion('Zwischen welchen Möglichkeiten stehst du?'),
      HelpQuestion(
        'Was von dem, was dir wichtig ist, spricht jede '
        'Möglichkeit an?',
      ),
      HelpQuestion('Was müsste klar sein, bevor du entscheidest?'),
      HelpQuestion(
        'Was wäre ein kleiner, umkehrbarer Schritt, der mehr '
        'Klarheit bringt?',
      ),
    ],
  ),
  '13.5': HelpFlow(
    id: '13.5',
    title: 'Ich sehe keine Möglichkeiten.',
    endpoint: HelpEndpoint.offer,
    steps: [
      HelpMessage(
        'Manchmal sieht man gerade keinen Weg. Das ist kein '
        'persönliches Versagen.',
      ),
      HelpQuestion(
        'Gibt es etwas, das du ein kleines bisschen anders machen – '
        'oder bewusst so lassen – könntest?',
      ),
      HelpQuestion('Was hat dir früher in schwierigen Phasen geholfen?'),
      HelpQuestion(
        'Was würdest du einem Menschen raten, den du magst, in '
        'derselben Lage?',
      ),
    ],
  ),
  '13.6': HelpFlow(
    id: '13.6',
    title: 'Ich weiß, was ich verändern möchte, aber nicht wie.',
    endpoint: HelpEndpoint.smallTrial,
    steps: [
      HelpQuestion('Was möchtest du verändern?'),
      HelpQuestion(
        'Woran würdest du merken, dass es sich in die richtige '
        'Richtung bewegt?',
      ),
      HelpQuestion(
        'Was könntest du in den nächsten sieben Tagen '
        'ausprobieren?',
      ),
      HelpQuestion('Was könnte dich unterstützen, was dir in den Weg kommen?'),
    ],
  ),
};

/// 13.5 bei B3 oder `sensibel` (NF §13.5 Nr. 2): Ressourcen und Hilfehinweis,
/// keine Möglichkeitenführung.
const helpFlow135Protected = HelpFlow(
  id: '13.5',
  title: 'Ich sehe keine Möglichkeiten.',
  endpoint: HelpEndpoint.offer,
  steps: [
    HelpMessage(
      'Manchmal sieht man gerade keinen Weg. Das ist kein '
      'persönliches Versagen.',
    ),
    HelpQuestion('Was hat dir früher in schwierigen Phasen geholfen?'),
  ],
);

/// 13.7 „Ich habe gerade genug reflektiert.“ entspricht „Für heute
/// abschließen“ (NF §13.7) und ist deshalb keine eigene Führung.
const helpFlowCloseTitle = 'Ich habe gerade genug reflektiert.';
