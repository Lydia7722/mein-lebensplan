import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/reflection/stored_models.dart';
import '../../data/repositories/local_state_repository.dart';
import '../../data/repositories/reflection_repository.dart';
import '../../reflection/model/vocabulary.dart';
import '../onboarding/onboarding_state.dart';

/// Eine konkrete Erkundungsmöglichkeit innerhalb eines Wegs — bewusst mit
/// benanntem Erkundungsmodus (beobachten, sprechen, weglassen, verändern,
/// ausprobieren, aufschreiben, einladen, Raum schaffen …), damit sich die
/// drei Experimente pro Weg spürbar unterscheiden statt dieselbe Geste in
/// neuen Worten zu wiederholen.
class PathExperiment {
  const PathExperiment({required this.mode, required this.text});

  final String mode;
  final String text;
}

/// Ein "Weg" ist kein 1:1-Spiegel einer einzelnen Lebenskompass-Antwort
/// mehr, sondern ein Muster ("Archetyp"), das aus der Kombination aus
/// Wert, Bedürfnis und Wunsch erkannt wird (siehe [pathsProvider]). Das
/// löst die Redundanz, die entsteht, wenn dieselbe Antwort (z. B. "Ruhe")
/// unabhängig vom Kontext immer denselben Weg erzeugt — derselbe Wert
/// kann je nach Kombination zu ganz unterschiedlichen Archetypen führen.
///
/// Weiterhin regelbasiert und transparent: keine KI, keine Bewertung, nur
/// eine nachvollziehbare Zuordnungsregel (siehe `_matchScore`).
class PathArchetype {
  const PathArchetype({
    required this.id,
    required this.title,
    required this.teaser,
    required this.einordnung,
    required this.facets,
    required this.experiments,
    this.moreExperiments = const [],
    required this.questions,
    this.moreQuestions = const [],
    required this.connection,
    required this.werte,
    required this.beduerfnisse,
    required this.wuensche,
  });

  final String id;
  final String title;
  final String teaser;
  final String einordnung;
  final List<String> facets;
  final List<PathExperiment> experiments;

  /// Zweite Reihe an Möglichkeiten, erst auf Wunsch sichtbar ("Weitere
  /// Möglichkeiten zeigen") — hält die Erstansicht bewusst schlank
  /// (MASTER_SPEC.md „nicht mehr Text"), ohne bei mehrfachem Besuch
  /// erschöpft zu wirken.
  final List<PathExperiment> moreExperiments;
  final List<String> questions;

  /// Zweite Reihe an Reflexionsfragen, analog zu [moreExperiments].
  final List<String> moreQuestions;

  /// Erklärt transparent, aus welchen der drei konkreten Antworten sich
  /// dieser Archetyp herleitet — pro Archetyp vorformuliert, aber mit den
  /// tatsächlichen Antwort-Phrasen des Nutzers interpoliert. Das ersetzt
  /// eine vollständige 180-Kombinationen-Matrix durch zehn durchdachte
  /// Herleitungssätze.
  final String Function(OnboardingState state) connection;

  /// Labels der Onboarding-Optionen, die für diesen Archetyp sprechen —
  /// siehe [pathsProvider] für die Zuordnungslogik.
  final Set<String> werte;
  final Set<String> beduerfnisse;
  final Set<String> wuensche;
}

String _connection(String value, String need, String wish, String closing) {
  return 'Du hast gesagt: Dir ist gerade $value wichtig. Du brauchst vor '
      'allem $need. Und du wünschst dir, $wish. $closing';
}

// Texte der Wege: VORLÄUFIG [A], fachlich zu prüfen. Überarbeitet am
// 2026-12-01 (PO-Entscheidung): Du-Form, keine Imperative, Sätze möglichst
// unter 20 Wörtern, Inhalt und Bedeutung unverändert.
final List<PathArchetype> _archetypes = [
  PathArchetype(
    id: 'entschleunigung',
    title: 'Entschleunigung',
    teaser: 'Weniger, nicht mehr.',
    einordnung:
        'Manchmal fehlt nichts, sondern es ist zu viel gleichzeitig da. '
        'Entschleunigung ist kein Rückzug aus dem Leben. Sie ist der '
        'Versuch, wieder Abstand zwischen die Dinge zu bekommen.',
    facets: const [
      'Weniger Termine, mehr Lücken dazwischen',
      'Ein Kopf, der nicht ständig vorausdenkt',
      'Zeit, die niemandem gehört als dir selbst',
    ],
    experiments: const [
      PathExperiment(
        mode: 'weglassen',
        text:
            'Diese Woche einen einzigen Termin streichen, der nicht '
            'zwingend nötig ist.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Einen Tag lang bemerken, wann sich etwas in dir entspannt. '
            'Ohne dafür etwas zu verändern.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'An einem Tag eine kleine Lücke zwischen zwei Terminen '
            'lassen, in der nichts geplant ist.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemandem, der viel von dir erwartet, sagen: Diese Woche '
            'übernimmst du eine Sache weniger.',
      ),
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Aufschreiben, was passieren würde, wenn du eine Woche lang '
            'niemandem sofort antwortest.',
      ),
    ],
    questions: const [
      'Was genau hat sich in letzter Zeit angesammelt?',
      'Wonach würdest du zuerst greifen, wenn ein freier Nachmittag '
          'entstünde?',
    ],
    moreQuestions: const [
      'Wem fällt es am meisten auf, wenn du dir weniger vornimmst?',
      'Was würde bleiben, wenn du eine Woche lang nur das Nötigste tätest?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Vielleicht zeigt das in eine Richtung: weniger, '
      'nicht mehr.',
    ),
    werte: const {'Ruhe'},
    beduerfnisse: const {'Ruhe', 'Freiraum'},
    wuensche: const {'Mehr Zeit', 'Mehr Freiheit'},
  ),
  PathArchetype(
    id: 'aufbruch',
    title: 'Aufbruch',
    teaser: 'Energie, die einen Anfang sucht.',
    einordnung:
        'Aufbruchsstimmung entsteht oft nicht aus einem einzelnen Wunsch. '
        'Mehrere Kräfte treffen zusammen: der Wunsch, dich zu entwickeln, '
        'und Lust auf echten Einsatz.',
    facets: const [
      'Ein Anfang, der noch offen ist',
      'Energie, die gerade nach einem Ziel sucht',
      'Der Reiz von Neuland statt von Wiederholung',
    ],
    experiments: const [
      PathExperiment(
        mode: 'ausprobieren',
        text:
            'Diese Woche etwas ganz Kleines beginnen, das mit deinem '
            'Anfangsgedanken zu tun hat. Es muss nicht fertig werden.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemandem von der Idee erzählen, solange sie noch unfertig '
            'ist. Und schauen, welche Fragen zurückkommen.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Einer bestehenden Aufgabe mehr Anspruch geben, statt eine '
            'ganz neue zu beginnen.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Die ersten drei Schritte deines Vorhabens aufschreiben, '
            'ohne sie schon zu gehen.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Ein festes Zeitfenster für den Anfang reservieren, bevor '
            'der Alltag es sich zurückholt.',
      ),
    ],
    questions: const [
      'Ist es der Anfang selbst, der dich reizt, oder das, was am Ende '
          'dabei herauskommt?',
      'Was würdest du tun, wenn du sicher wüsstest, dass es gelingt?',
    ],
    moreQuestions: const [
      'Was hält dich bisher vom Anfangen ab: Zeit, Klarheit oder etwas '
          'anderes?',
      'Wer könnte dir beim Anfangen helfen, ohne dir die Sache '
          'abzunehmen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Das könnte heißen, dass gerade Bewegung ansteht.',
    ),
    werte: const {'Wachstum'},
    beduerfnisse: const {'Herausforderung'},
    wuensche: const {'Etwas erschaffen', 'Beruflich etwas anderes'},
  ),
  PathArchetype(
    id: 'stimmiger-wechsel',
    title: 'Stimmiger Wechsel',
    teaser: 'Veränderung, die nicht alles aufs Spiel setzt.',
    einordnung:
        'Veränderung und Sicherheit scheinen sich zunächst auszuschließen. '
        'Sie können aber beide Platz haben. Oft geht es weniger um einen '
        'radikalen Schnitt als um einen Wechsel, der trägt.',
    facets: const [
      'Ein neuer Inhalt, kein neues Risiko',
      'Sinn, der im aktuellen Rahmen fehlt',
      'Ein Übergang statt eines Sprungs',
    ],
    experiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Mit jemandem sprechen, der einen Wechsel behutsam '
            'angegangen ist, statt alles auf einmal umzustellen.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Eine Woche lang festhalten, in welchen Momenten deiner '
            'Arbeit sich Sinn zeigt und in welchen nicht.',
      ),
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Aufschreiben, was an deiner jetzigen Situation bleiben '
            'dürfte, auch wenn sich vieles ändert.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'verändern',
        text:
            'Eine kleine Sache in die Richtung verändern, die dir '
            'vorschwebt. Als Test, nicht als Entscheidung.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Unverbindlich mit jemandem aus dem Bereich sprechen, der '
            'dich reizt. Daraus muss nichts werden.',
      ),
    ],
    questions: const [
      'Was genau müsste bestehen bleiben, damit sich eine Veränderung '
          'sicher anfühlt?',
      'Ist es die Tätigkeit, die keinen Sinn mehr ergibt, oder der '
          'Rahmen drumherum?',
    ],
    moreQuestions: const [
      'Was wäre der kleinste Schritt, der sich schon jetzt sicher '
          'anfühlt?',
      'Wovor genau hast du am meisten Respekt, wenn du an die '
          'Veränderung denkst?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Vielleicht suchst du kein Risiko, sondern eine Veränderung, die '
      'zu dem passt, was dir wichtig ist.',
    ),
    werte: const {'Sicherheit'},
    beduerfnisse: const {'Sinn'},
    wuensche: const {'Beruflich etwas anderes'},
  ),
  PathArchetype(
    id: 'verwurzelung',
    title: 'Verwurzelung',
    teaser: 'Ein Fundament, das trägt.',
    einordnung:
        'Hier geht es nicht um Stillstand. Es geht um einen verlässlichen '
        'Boden, von dem aus sich der Rest des Lebens leichter gestalten '
        'lässt.',
    facets: const [
      'Klarheit über das, worauf du dich verlassen kannst',
      'Weniger offene Baustellen im Hintergrund',
      'Ein Alltag mit stabilem Grundgerüst',
    ],
    experiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Aufschreiben, was in deinem Leben gerade trägt. Nicht, was '
            'fehlt.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Eine offene Frage, die dir im Kopf herumgeht, mit einem '
            'kleinen konkreten Schritt klären.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Drei Tage lang bemerken, wann sich dein Alltag stabil '
            'anfühlt und wann nicht.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Mit einem verlässlichen Menschen darüber sprechen, was '
            'Verlässlichkeit für diese Person bedeutet.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Einen kleinen Puffer anlegen, finanziell oder '
            'organisatorisch, für die Sache, die dir am meisten Sorge '
            'macht.',
      ),
    ],
    questions: const [
      'Welcher eine Punkt würde am meisten Ruhe bringen, wenn er geklärt '
          'wäre?',
      'Was bedeutet ein stabiler Boden für dich ganz konkret?',
    ],
    moreQuestions: const [
      'Was würdest du als Erstes absichern, wenn du nur eine Sache '
          'könntest?',
      'Woran erkennst du, dass etwas wirklich stabil ist und nicht nur '
          'ruhig wirkt?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Vielleicht ist es derselbe Wunsch aus drei Richtungen: ein '
      'Fundament, das hält.',
    ),
    werte: const {'Sicherheit'},
    beduerfnisse: const {'Sicherheit', 'Freiraum'},
    wuensche: const {'Mehr Zeit', 'Gesund älter werden'},
  ),
  PathArchetype(
    id: 'verbindung',
    title: 'Verbindung',
    teaser: 'Beziehungen als das, was trägt.',
    einordnung:
        'Nähe taucht hier zweimal auf: als das, was dir wichtig ist, und '
        'als das, was dir gerade fehlt. Das überliest man leicht, weil es '
        'so naheliegend klingt.',
    facets: const [
      'Tiefe statt Häufigkeit an Kontakt',
      'Jemand, der wirklich zuhört',
      'Beziehungen, die auch später noch tragen',
    ],
    experiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemanden anrufen statt zu schreiben. Nur um zu hören, wie '
            'es wirklich klingt.',
      ),
      PathExperiment(
        mode: 'einladen',
        text:
            'Sich zu etwas ohne festes Programm verabreden. Einfach, um '
            'Zeit miteinander zu haben.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Eine Woche lang festhalten, nach welchem Kontakt du dich '
            'weniger allein fühlst.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Aufschreiben, wer dir in den letzten Monaten gefehlt hat, '
            'ohne dass du dich gemeldet hast.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Eine Gewohnheit ändern, die dich von anderen trennt. Zum '
            'Beispiel eine Mahlzeit diese Woche nicht allein essen.',
      ),
    ],
    questions: const [
      'Bei wem hast du zuletzt das Gefühl gehabt, wirklich gesehen zu '
          'werden?',
      'Fehlt dir eher Kontakt allgemein oder eine bestimmte Person?',
    ],
    moreQuestions: const [
      'Mit wem hast du am längsten keinen echten Kontakt mehr gehabt?',
      'Was hält dich manchmal davon ab, dich zu melden, obwohl du es '
          'möchtest?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Beziehungen tauchen dabei mehrfach als das auf, was zählt.',
    ),
    werte: const {'Nähe zu anderen'},
    beduerfnisse: const {'Nähe'},
    wuensche: const {'Gesund älter werden'},
  ),
  PathArchetype(
    id: 'eigene-handschrift',
    title: 'Eigene Handschrift',
    teaser: 'Selbst bestimmen, was entsteht.',
    einordnung:
        'Freiheit, Spielraum und der Wunsch, etwas Eigenes zu erschaffen, '
        'haben einen gemeinsamen Kern. Du bestimmst selbst, was entsteht. '
        'Du reagierst nicht nur auf Vorgaben.',
    facets: const [
      'Etwas, das ganz nach deinen eigenen Regeln entsteht',
      'Kontrolle über den Anfang, nicht nur über das Ergebnis',
      'Freude am Entstehen selbst, unabhängig vom Urteil anderer',
    ],
    experiments: const [
      PathExperiment(
        mode: 'ausprobieren',
        text: 'Etwas ganz Kleines beginnen, das nie fertig werden muss.',
      ),
      PathExperiment(
        mode: 'weglassen',
        text:
            'Für eine Weile den Anspruch weglassen, dass etwas '
            'Nützliches herauskommen muss.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Ein festes kleines Zeitfenster nur für das reservieren, '
            'was entstehen will.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemandem etwas Unfertiges zeigen, ohne es vorher zu '
            'erklären oder zu entschuldigen.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Bemerken, wann du eher fremde Bestätigung suchst als deine '
            'eigene Einschätzung.',
      ),
    ],
    questions: const [
      'Was würdest du erschaffen, wenn niemand es je bewerten würde?',
      'Brauchst du dafür mehr Zeit oder eher mehr Erlaubnis, es '
          'unperfekt zu lassen?',
    ],
    moreQuestions: const [
      'Wessen Meinung würde dich am meisten zurückhalten, wenn du es '
          'wüsstest?',
      'Was würdest du anders machen, wenn es garantiert niemand sehen '
          'würde?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Vielleicht ist es derselbe Impuls aus drei Blickwinkeln: selbst '
      'gestalten, statt nur zu verwalten.',
    ),
    werte: const {'Freiheit'},
    beduerfnisse: const {'Freiraum'},
    wuensche: const {'Etwas erschaffen'},
  ),
  PathArchetype(
    id: 'wirksamkeit',
    title: 'Wirksamkeit',
    teaser: 'Einen spürbaren Unterschied machen.',
    einordnung:
        'Wirkung bleibt oft abstrakt, bis sie auf ein konkretes '
        'Bedürfnis trifft. Hier ist es der Wunsch nach Sinn oder echtem '
        'Einsatz. Zusammen ergibt das mehr als jedes einzeln.',
    facets: const [
      'Wirkung, die sich bei einer konkreten Person zeigt',
      'Einsatz, der sich lohnt, nicht nur beschäftigt',
      'Ein Beitrag, der über den Moment hinausreicht',
    ],
    experiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemanden direkt fragen, wobei eine kleine Unterstützung von '
            'dir gerade helfen würde.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Bei etwas, an dem du schon beteiligt bist, für eine Weile '
            'etwas mehr Verantwortung übernehmen.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Ein paar Tage festhalten, wann eine eigene Handlung eine '
            'Reaktion von außen bewirkt.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Drei Momente aus dem letzten Monat aufschreiben, die sich '
            'wie ein echter Unterschied angefühlt haben.',
      ),
      PathExperiment(
        mode: 'ausprobieren',
        text:
            'Jemandem eine ganz konkrete kleine Hilfe anbieten, statt '
            'allgemein zu fragen, ob du helfen kannst.',
      ),
    ],
    questions: const [
      'Bei wem oder wobei würdest du gerne einen Unterschied spüren?',
      'Braucht es dafür etwas Neues, oder reicht es, etwas Bestehendes '
          'zu vertiefen?',
    ],
    moreQuestions: const [
      'Ist dir wichtiger, gesehen zu werden, oder wirklich etwas zu '
          'bewegen?',
      'Bei welcher Aufgabe hattest du zuletzt das Gefühl, wirklich '
          'gebraucht zu werden?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Zusammen könnte das heißen: Dir geht es um einen Unterschied, der '
      'sich wirklich zeigt.',
    ),
    werte: const {'Wirkung'},
    beduerfnisse: const {'Sinn', 'Herausforderung'},
    wuensche: const {'Beruflich etwas anderes', 'Etwas erschaffen'},
  ),
  PathArchetype(
    id: 'leichtigkeit',
    title: 'Leichtigkeit',
    teaser: 'Weniger, worauf du reagieren musst.',
    einordnung:
        'Leichtigkeit entsteht selten durch mehr Planung, eher durch '
        'weniger, das feststeht. Vielleicht wünschst du dir, spontaner zu '
        'entscheiden, statt alles im Voraus zu klären.',
    facets: const [
      'Weniger feste Verpflichtungen im Kalender',
      'Spontane Entscheidungen, die noch möglich sind',
      'Ein Alltag, der sich nicht ständig steuern lässt, sondern trägt',
    ],
    experiments: const [
      PathExperiment(
        mode: 'verändern',
        text:
            'Einen Tag dieser Woche nur zur Hälfte planen. Der Rest '
            'bleibt offen.',
      ),
      PathExperiment(
        mode: 'weglassen',
        text:
            'Eine feste Verpflichtung absagen, die du schon länger '
            'loswerden wolltest.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'An ein paar Tagen bemerken, zu welcher Tageszeit sich dein '
            'Alltag am wenigsten frei anfühlt.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemandem offen sagen, dass du diese Woche weniger fest '
            'planbar sein möchtest.',
      ),
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Alle festen Termine der Woche auflisten und markieren, '
            'welche wirklich von dir kommen.',
      ),
    ],
    questions: const [
      'Was würdest du als Erstes streichen, wenn dein Kalender halb so '
          'voll wäre?',
      'Wie viel von dem, was gerade feststeht, hast du wirklich selbst '
          'so entschieden?',
    ],
    moreQuestions: const [
      'Wessen Zeitplan bestimmt deinen Alltag gerade am meisten: deiner '
          'oder der von anderen?',
      'Wann hast du zuletzt spontan etwas entschieden, ohne es vorher '
          'abzuwägen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Vielleicht läuft es auf dasselbe hinaus: weniger reagieren, mehr '
      'frei entscheiden.',
    ),
    werte: const {'Freiheit', 'Ruhe'},
    beduerfnisse: const {'Freiraum'},
    wuensche: const {'Mehr Freiheit'},
  ),
  PathArchetype(
    id: 'neuausrichtung',
    title: 'Neuausrichtung',
    teaser: 'Eine Richtung, die sich erst noch zeigt.',
    einordnung:
        'Hier geht es eher um eine Suchbewegung als um einen klaren '
        'Aufbruch. Du ahnst, dass sich etwas verschieben sollte. Die neue '
        'Richtung steht noch nicht fest. Das ist kein Mangel an Klarheit, '
        'sondern ein eigener Zustand.',
    facets: const [
      'Eine Frage, die noch offen ist, statt einer fertigen Antwort',
      'Das Gefühl, dass die aktuelle Richtung nicht mehr ganz passt',
      'Wachstum, das erst noch eine Form finden muss',
    ],
    experiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Drei Dinge aufschreiben, die sich gerade nicht mehr stimmig '
            'anfühlen. Ohne schon eine Lösung zu suchen.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Jemanden, der dich gut kennt, fragen, wo er oder sie eine '
            'Veränderung bei dir bemerkt hat.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Auf das letzte Jahr zurückschauen und eine Stelle suchen, '
            'an der sich leise etwas verändert hat.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'weglassen',
        text:
            'Für eine Weile die Frage weglassen, wohin es gehen soll. '
            'Und bei der Frage bleiben, was nicht mehr passt.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Probeweise eine kleine Sache im Alltag verändern, ohne zu '
            'wissen, ob sie zur neuen Richtung gehört.',
      ),
    ],
    questions: const [
      'Was fühlt sich gerade nicht mehr stimmig an, auch wenn du noch '
          'nicht weißt, warum?',
      'Wonach suchst du gerade eher: nach einer Antwort oder nach der '
          'richtigen Frage?',
    ],
    moreQuestions: const [
      'Wenn du niemandem Rechenschaft schuldig wärst: Was würdest du '
          'zuerst infrage stellen?',
      'Was hast du in letzter Zeit öfter gedacht, ohne es laut '
          'auszusprechen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Das könnte zu einer Zeit des Suchens passen, nicht des Wissens.',
    ),
    werte: const {'Wachstum'},
    beduerfnisse: const {'Sinn'},
    wuensche: const {'Beruflich etwas anderes'},
  ),
  PathArchetype(
    id: 'bilanz',
    title: 'Bilanz',
    teaser: 'Ein Blick auf das große Ganze.',
    einordnung:
        'Manchmal steht keine akute Veränderung an. Eher der Wunsch, '
        'innezuhalten und den bisherigen Weg im Ganzen anzuschauen. Nicht '
        'rückwärtsgewandt, sondern als Standortbestimmung.',
    facets: const [
      'Zufriedenheit mit dem, was schon erreicht wurde',
      'Ein Gefühl für das, was langfristig trägt',
      'Weniger die Frage nach dem Nächsten, mehr die nach dem Passenden',
    ],
    experiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Drei Dinge aufschreiben, auf die du stimmig zurückblickst. '
            'Egal, wie groß sie sind.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Eine Person, die dich lange kennt, fragen, was sich bei dir '
            'am meisten gefestigt hat.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Eine Woche lang bemerken, welche bestehenden Dinge sich '
            'noch richtig anfühlen.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'verändern',
        text:
            'Anders über eine vergangene Entscheidung sprechen: statt '
            '„das war ein Fehler“ lieber „das war eine Erfahrung“.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Am Ende dieser Woche zehn Minuten zurückschauen, ohne etwas '
            'planen zu müssen.',
      ),
    ],
    questions: const [
      'Worauf bist du zurückblickend am ruhigsten stolz?',
      'Was würdest du gern in zehn Jahren über die jetzige Zeit sagen '
          'können?',
    ],
    moreQuestions: const [
      'Welche Entscheidung hat sich im Rückblick als richtiger '
          'erwiesen, als sie sich damals anfühlte?',
      'Was würdest du einer jüngeren Version von dir heute sagen '
          'wollen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Vielleicht ist gerade eher ein Moment des Innehaltens als des '
      'Aufbruchs.',
    ),
    werte: const {'Sicherheit', 'Nähe zu anderen'},
    beduerfnisse: const {'Sinn', 'Ruhe'},
    wuensche: const {'Gesund älter werden'},
  ),
];

int _matchScore(PathArchetype archetype, OnboardingState state) {
  var score = 0;
  if (state.value != null && archetype.werte.contains(state.value!.label)) {
    score++;
  }
  if (state.need != null &&
      archetype.beduerfnisse.contains(state.need!.label)) {
    score++;
  }
  if (state.wish != null && archetype.wuensche.contains(state.wish!.label)) {
    score++;
  }
  return score;
}

/// Ermittelt die drei am besten zur Kombination aus Wert, Bedürfnis und
/// Wunsch passenden Archetypen (siehe [_matchScore]) — bei Punktgleichstand
/// entscheidet die feste Reihenfolge in [_archetypes], nicht Zufall. Das
/// ist bewusst weiterhin "2–4 plausible Möglichkeiten" (MASTER_SPEC.md
/// Abschnitt 9), nur nicht mehr 1:1 aus einer einzelnen Antwort abgeleitet.
final pathsProvider = Provider<List<PathArchetype>>((ref) {
  final state = ref.watch(onboardingProvider);
  final categories = ref.watch(reflectionCategoriesProvider).value ?? const {};
  if (state.value == null &&
      state.need == null &&
      state.wish == null &&
      categories.isEmpty) {
    return const [];
  }

  int score(PathArchetype a) =>
      _matchScore(a, state) + pathCategoryMatches(a, categories).length;
  final ranked = List<int>.generate(_archetypes.length, (i) => i)
    ..sort((a, b) {
      final scoreDiff = score(_archetypes[b]) - score(_archetypes[a]);
      return scoreDiff != 0 ? scoreDiff : a.compareTo(b);
    });

  return ranked.take(3).map((i) => _archetypes[i]).toList();
});

final initialInterestedPathsProvider = Provider<Set<String>>((ref) {
  return const {};
});

/// Hält, welche Wege der Nutzer als interessant markiert hat, und
/// persistiert jede Änderung geräteintern über [LocalStateRepository].
/// Derselbe schlanke Notifier-Aufbau wie bereits bei `onboardingProvider`,
/// keine zusätzliche Abstraktion.
class InterestedPathsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(initialInterestedPathsProvider);

  void toggle(String id) {
    final updated = Set<String>.from(state);
    if (!updated.remove(id)) updated.add(id);
    state = updated;
    _persist();
  }

  /// Entfernt alle Markierungen (Profil-Slice: "Löschen von Daten").
  void clear() {
    state = {};
    _persist();
  }

  void _persist() {
    unawaited(
      ref.read(localStateRepositoryProvider).saveInterestedPaths(state),
    );
  }
}

final interestedPathsProvider =
    NotifierProvider<InterestedPathsNotifier, Set<String>>(
      InterestedPathsNotifier.new,
    );

/// Bedürfnis- und Wertekategorien aus den gespeicherten Reflexionsantworten
/// (S6, MÖ §7). Nur ausdrücklich gewählte Optionen, kein Freitext.
final reflectionCategoriesProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final answers = await ref.watch(reflectionRepositoryProvider).answers();
    return {
      for (final a in answers)
        if (a.status == StoredAnswerStatus.named) ...a.categories,
    };
  } catch (_) {
    return const {};
  }
});

/// Brücke von den Merkmalen der bisherigen Wege (Onboarding-Begriffe) zu den
/// Kategorien des Reflexionsmodells [TE]. Ableitung der Wege aus dem Modell
/// bleibt offen (O13).
const Map<String, List<String>> _wertCategories = {
  'Freiheit': ['value:freedom'],
  'Sicherheit': ['value:security'],
  'Nähe zu anderen': ['value:care'],
  'Wachstum': ['value:growth'],
  'Ruhe': ['value:calm'],
  'Wirkung': ['value:meaning', 'value:influence'],
};

const Map<String, List<String>> _beduerfnisCategories = {
  'Sicherheit': ['need:security'],
  'Freiraum': ['need:autonomy', 'need:freedom'],
  'Ruhe': ['need:rest'],
  'Nähe': ['need:connectedness'],
  'Herausforderung': ['need:competence', 'need:freedom'],
  'Sinn': ['need:meaning'],
};

/// Kategorien, über die ein Weg zu den genannten Angaben passt.
Set<String> pathCategoryMatches(PathArchetype a, Set<String> categories) => {
  for (final w in a.werte)
    for (final c in _wertCategories[w] ?? const <String>[])
      if (categories.contains(c)) c,
  for (final b in a.beduerfnisse)
    for (final c in _beduerfnisCategories[b] ?? const <String>[])
      if (categories.contains(c)) c,
};

/// Sichtbarer Bezug je Weg („passt zu: …“, MÖ §7).
final pathRelationsProvider = Provider<Map<String, List<String>>>((ref) {
  final categories = ref.watch(reflectionCategoriesProvider).value ?? const {};
  String label(String c) {
    final code = c.substring(c.indexOf(':') + 1);
    return c.startsWith('need:')
        ? NeedCategory.fromCode(code).label
        : ValueCategory.fromCode(code).label;
  }

  return {
    for (final a in _archetypes)
      a.id: [for (final c in pathCategoryMatches(a, categories)) label(c)],
  };
});
