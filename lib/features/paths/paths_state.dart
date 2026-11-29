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
  return 'Diese Verbindung ergibt sich aus dem, was du uns erzählt hast: '
      'dass dir gerade $value wichtig ist, dass du vor allem $need brauchst '
      'und dass du dir wünschst, $wish. $closing';
}

final List<PathArchetype> _archetypes = [
  PathArchetype(
    id: 'entschleunigung',
    title: 'Entschleunigung',
    teaser: 'Weniger, nicht mehr.',
    einordnung:
        'Manche Phasen fühlen sich nicht danach an, dass etwas fehlt, '
        'sondern danach, dass zu viel gleichzeitig da ist. Entschleunigung '
        'ist kein Rückzug aus dem Leben, sondern der Versuch, wieder '
        'Abstand zwischen die Dinge zu bekommen.',
    facets: const [
      'Weniger Termine, mehr Lücken dazwischen',
      'Ein Kopf, der nicht ständig vorausdenkt',
      'Zeit, die niemandem gehört als dir selbst',
    ],
    experiments: const [
      PathExperiment(
        mode: 'weglassen',
        text:
            'Streich diese Woche einen einzigen Termin, der nicht '
            'zwingend nötig ist.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Bemerke einen Tag lang, wann sich etwas in dir entspannt — '
            'ohne dass du dafür etwas verändern musst.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Leg zwischen zwei festen Terminen an einem Tag eine kleine '
            'Lücke ein, in der nichts geplant ist.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Sag jemandem, der viel von dir erwartet, dass du diese '
            'Woche eine Sache weniger übernimmst.',
      ),
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib auf, was passieren würde, wenn du eine Woche '
            'lang niemandem sofort antworten würdest.',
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
      'Drei Signale, die in eine ähnliche Richtung zeigen: weniger, '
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
        'Manchmal ist es nicht ein einzelner Wunsch, sondern das '
        'Zusammentreffen mehrerer Kräfte, das eine Aufbruchsstimmung '
        'erzeugt — der Wunsch, sich zu entwickeln, gepaart mit Lust auf '
        'echten Einsatz.',
    facets: const [
      'Ein Anfang, der noch offen ist',
      'Energie, die gerade nach einem Ziel sucht',
      'Der Reiz von Neuland statt von Wiederholung',
    ],
    experiments: const [
      PathExperiment(
        mode: 'ausprobieren',
        text:
            'Beginne diese Woche etwas ganz Kleines, das mit deinem '
            'Anfangsgedanken zu tun hat — es muss nicht fertig werden.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Erzähl jemandem von der Idee, bevor sie zu ausgereift '
            'klingt — und schau, welche Fragen zurückkommen.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Räum einer bestehenden Aufgabe mehr Anspruch ein, statt '
            'eine komplett neue zu beginnen.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib die ersten drei Schritte auf, die zu deinem '
            'Vorhaben gehören würden — ohne sie schon zu gehen.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Blockier dir ein festes Zeitfenster für den Anfang, '
            'bevor der Alltag es sich wieder zurückholt.',
      ),
    ],
    questions: const [
      'Ist es der Anfang selbst, der dich reizt, oder das, was am Ende '
          'dabei herauskommt?',
      'Was würdest du tun, wenn du sicher wüsstest, dass es gelingt?',
    ],
    moreQuestions: const [
      'Was hält dich bisher vom Anfangen ab — fehlende Zeit, fehlende '
          'Klarheit, oder etwas anderes?',
      'Wer könnte dir beim Anfangen helfen, ohne dir die Sache '
          'abzunehmen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Alle drei Antworten deuten auf denselben Punkt: dass gerade '
      'Bewegung ansteht.',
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
        'Der Wunsch nach Veränderung und das Bedürfnis nach Sicherheit '
        'schließen sich nicht aus, auch wenn sie das zunächst scheinen. '
        'Oft geht es weniger um einen radikalen Schnitt als um einen '
        'Wechsel, der trägt.',
    facets: const [
      'Ein neuer Inhalt, kein neues Risiko',
      'Sinn, der im aktuellen Rahmen fehlt',
      'Ein Übergang statt eines Sprungs',
    ],
    experiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Sprich mit jemandem, der einen Wechsel behutsam angegangen '
            'ist, statt alles auf einmal umzustellen.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Halt eine Woche lang fest, in welchen Momenten deiner '
            'Arbeit sich Sinn zeigt — und in welchen nicht.',
      ),
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib auf, was an deiner jetzigen Situation bleiben '
            'dürfte, selbst wenn sich vieles andere ändert.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'verändern',
        text:
            'Verändere an deiner jetzigen Situation eine kleine Sache '
            'in die Richtung, die dir vorschwebt — als Test, nicht als '
            'Entscheidung.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Sprich unverbindlich mit jemandem aus dem Bereich, der '
            'dich reizt, ohne dass daraus etwas werden muss.',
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
      'Du suchst dabei nicht nach Risiko, sondern nach einer Veränderung, '
      'die zu dem passt, was dir ohnehin schon wichtig ist.',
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
        'Diese Kombination deutet weniger auf Stillstand hin als auf den '
        'Wunsch nach einem verlässlichen Boden — etwas, von dem aus sich '
        'der Rest des Lebens leichter gestalten lässt.',
    facets: const [
      'Klarheit über das, worauf du dich verlassen kannst',
      'Weniger offene Baustellen im Hintergrund',
      'Ein Alltag mit stabilem Grundgerüst',
    ],
    experiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib auf, was in deinem Leben aktuell tatsächlich '
            'trägt — nicht, was fehlt.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Kläre eine einzelne offene Frage, die dir im Kopf '
            'herumgeht, mit einem konkreten kleinen Schritt.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Bemerke drei Tage lang, wann sich dein Alltag stabil '
            'anfühlt — und wann nicht.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Sprich mit jemandem, der für dich verlässlich ist, '
            'darüber, was diese Verlässlichkeit für ihn oder sie '
            'bedeutet.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Leg einen kleinen finanziellen oder organisatorischen '
            'Puffer für genau die eine Sache an, die dir am meisten '
            'Sorge macht.',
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
      'Woran erkennst du, dass etwas wirklich stabil ist, statt nur '
          'gerade ruhig zu wirken?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Das ist derselbe Wunsch aus drei Richtungen: ein Fundament, das '
      'hält, bevor der Blick weitergeht.',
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
        'Wenn Nähe gleich zweimal auftaucht — als das, was dir wichtig '
        'ist, und als das, was dir gerade fehlt —, ist das ein deutliches '
        'Signal, das man leicht überliest, weil es so naheliegend klingt.',
    facets: const [
      'Tiefe statt Häufigkeit an Kontakt',
      'Jemand, der wirklich zuhört',
      'Beziehungen, die auch später noch tragen',
    ],
    experiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Ruf jemanden an, statt zu schreiben — nur um zu hören, wie '
            'es wirklich klingt.',
      ),
      PathExperiment(
        mode: 'einladen',
        text:
            'Verabrede dich zu etwas ohne festes Programm — nur um Zeit '
            'zu haben.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Halt eine Woche lang fest, nach welchem Kontakt du dich '
            'tatsächlich weniger allein fühlst.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib auf, wer dir in den letzten Monaten gefehlt hat, '
            'ohne dass du dich gemeldet hast.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Ändere eine Gewohnheit, die dich von anderen isoliert — '
            'und sei es nur eine Mahlzeit, die du diese Woche nicht '
            'allein isst.',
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
          'eigentlich möchtest?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Beziehungen tauchen bei dir gerade gleich mehrfach als das auf, '
      'was zählt.',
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
        'Freiheit, eigener Entscheidungsspielraum und der Wunsch, etwas '
        'Eigenes zu erschaffen, treffen sich an einem gemeinsamen Kern: '
        'selbst bestimmen, was entsteht, statt nur auf Vorgaben zu '
        'reagieren.',
    facets: const [
      'Etwas, das ganz nach deinen eigenen Regeln entsteht',
      'Kontrolle über den Anfang, nicht nur über das Ergebnis',
      'Freude am Entstehen selbst, unabhängig vom Urteil anderer',
    ],
    experiments: const [
      PathExperiment(
        mode: 'ausprobieren',
        text: 'Beginne etwas ganz Kleines, das nie fertig werden muss.',
      ),
      PathExperiment(
        mode: 'weglassen',
        text:
            'Lass für eine Weile den Anspruch weg, dass dabei etwas '
            'Nützliches herauskommen muss.',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Schaff dir ein festes kleines Zeitfenster, das '
            'ausschließlich für das reserviert ist, was entstehen will.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Zeig jemandem etwas Unfertiges, an dem du gerade '
            'arbeitest, ohne es vorher zu erklären oder zu entschuldigen.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Bemerke, in welchen Momenten du eher nach fremder '
            'Bestätigung suchst als nach deiner eigenen Einschätzung.',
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
      'Das ist bei dir kein Zufall, sondern derselbe Impuls aus drei '
      'Blickwinkeln: selbst gestalten, statt nur zu verwalten.',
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
        'Wirkung erzielen zu wollen, bleibt oft abstrakt, bis sie auf ein '
        'konkretes Bedürfnis trifft — hier auf den Wunsch nach Sinn oder '
        'nach echtem Einsatz. Zusammen ergibt das mehr als jedes einzeln.',
    facets: const [
      'Wirkung, die sich bei einer konkreten Person zeigt',
      'Einsatz, der sich lohnt, nicht nur beschäftigt',
      'Ein Beitrag, der über den Moment hinausreicht',
    ],
    experiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Frag jemanden direkt, wobei eine kleine Unterstützung von '
            'dir gerade wirklich helfen würde.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Übernimm bei etwas, an dem du schon beteiligt bist, für '
            'eine Weile einen Teil mehr Verantwortung.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Halt ein paar Tage fest, wann sich eine eigene Handlung '
            'tatsächlich in einer Reaktion von außen widerspiegelt.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib auf, welche drei Momente im letzten Monat sich '
            'am meisten wie ein echter Unterschied angefühlt haben.',
      ),
      PathExperiment(
        mode: 'ausprobieren',
        text:
            'Biete jemandem unaufgefordert eine ganz konkrete kleine '
            'Hilfe an, statt allgemein zu fragen, ob du helfen kannst.',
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
      'Zusammen ergibt das ein klareres Bild als jede Antwort allein: '
      'Es geht dir um einen Unterschied, der sich auch tatsächlich '
      'zeigt.',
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
        'Leichtigkeit entsteht selten durch mehr Planung, sondern eher '
        'durch weniger, das feststeht. Diese Kombination deutet auf den '
        'Wunsch hin, spontaner entscheiden zu können, statt alles im '
        'Voraus zu klären.',
    facets: const [
      'Weniger feste Verpflichtungen im Kalender',
      'Spontane Entscheidungen, die noch möglich sind',
      'Ein Alltag, der sich nicht ständig steuern lässt, sondern trägt',
    ],
    experiments: const [
      PathExperiment(
        mode: 'verändern',
        text:
            'Plane einen Tag in dieser Woche nur zur Hälfte durch — '
            'der Rest bleibt offen.',
      ),
      PathExperiment(
        mode: 'weglassen',
        text:
            'Sag eine feste Verpflichtung ab, die du schon länger '
            'loswerden wolltest.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Bemerke an ein paar Tagen, zu welcher Tageszeit sich dein '
            'Alltag am wenigsten frei anfühlt.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'sprechen',
        text:
            'Sag jemandem direkt, dass du diese Woche weniger fest '
            'planbar sein möchtest, statt es stillschweigend zu tun.',
      ),
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib eine Liste aller festen Termine der Woche und '
            'markiere, welche wirklich von dir kommen.',
      ),
    ],
    questions: const [
      'Was würdest du als Erstes streichen, wenn dein Kalender halb so '
          'voll wäre?',
      'Wie viel von dem, was gerade feststeht, hast du wirklich selbst '
          'so entschieden?',
    ],
    moreQuestions: const [
      'Wessen Zeitplan bestimmt deinen Alltag gerade am meisten — '
          'deiner oder der von anderen?',
      'Wann hast du zuletzt spontan etwas entschieden, ohne es vorher '
          'abzuwägen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Das läuft bei dir auf dasselbe hinaus: weniger, worauf du '
      'reagieren musst, mehr, worüber du frei entscheidest.',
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
        'Anders als bei einem klaren Aufbruch geht es hier eher um eine '
        'Suchbewegung — die Ahnung, dass sich etwas verschieben sollte, '
        'ohne dass die neue Richtung schon feststeht. Das ist kein '
        'Mangel an Klarheit, sondern ein eigener Zustand.',
    facets: const [
      'Eine Frage, die noch offen ist, statt einer fertigen Antwort',
      'Das Gefühl, dass die aktuelle Richtung nicht mehr ganz passt',
      'Wachstum, das erst noch eine Form finden muss',
    ],
    experiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib drei Dinge auf, die sich für dich gerade nicht '
            'mehr stimmig anfühlen — ohne schon eine Lösung zu suchen.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Frag jemanden, der dich gut kennt, wo er eine Verschiebung '
            'bei dir bemerkt hat.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Schau zurück auf das letzte Jahr und such nach einer '
            'Stelle, an der sich leise etwas verändert hat.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'weglassen',
        text:
            'Lass für eine Weile die Frage weg, wohin es gehen soll — '
            'und bleib stattdessen bei der Frage, was gerade nicht mehr '
            'passt.',
      ),
      PathExperiment(
        mode: 'verändern',
        text:
            'Verändere an deinem Alltag eine kleine Sache probeweise, '
            'ohne zu wissen, ob sie zur neuen Richtung gehört.',
      ),
    ],
    questions: const [
      'Was fühlt sich gerade nicht mehr stimmig an, auch wenn du noch '
          'nicht weißt, warum?',
      'Wonach suchst du gerade eher — nach einer Antwort oder nach der '
          'richtigen Frage?',
    ],
    moreQuestions: const [
      'Wenn du niemandem Rechenschaft ablegen müsstest — was würdest '
          'du zuerst infrage stellen?',
      'Was hast du in letzter Zeit öfter gedacht, ohne es laut '
          'auszusprechen?',
    ],
    connection: (s) => _connection(
      s.value?.phrase ?? 'dir wichtige Dinge',
      s.need?.phrase ?? 'das, was dir gerade fehlt',
      s.wish?.phrase ?? 'ein neuer Anfang',
      'Alle drei Antworten passen zu einem Zustand des Suchens, nicht '
      'des Wissens.',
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
        'Manche Antwortkombinationen deuten weniger auf eine akute '
        'Veränderung hin als auf den Wunsch, innezuhalten und den '
        'bisherigen Weg im Ganzen zu betrachten — nicht rückwärtsgewandt, '
        'sondern als Standortbestimmung.',
    facets: const [
      'Zufriedenheit mit dem, was schon erreicht wurde',
      'Ein Gefühl für das, was langfristig trägt',
      'Weniger die Frage nach dem Nächsten, mehr die nach dem Passenden',
    ],
    experiments: const [
      PathExperiment(
        mode: 'aufschreiben',
        text:
            'Schreib drei Dinge auf, auf die du zurückblicken kannst '
            'und die sich stimmig anfühlen — unabhängig von ihrer Größe.',
      ),
      PathExperiment(
        mode: 'sprechen',
        text:
            'Frag eine Person, die dich schon lange kennt, was sich '
            'aus ihrer Sicht bei dir am meisten gefestigt hat.',
      ),
      PathExperiment(
        mode: 'beobachten',
        text:
            'Bemerke eine Woche lang, welche der bestehenden Dinge in '
            'deinem Leben sich tatsächlich noch richtig anfühlen.',
      ),
    ],
    moreExperiments: const [
      PathExperiment(
        mode: 'verändern',
        text:
            'Ändere die Art, wie du über eine vergangene Entscheidung '
            'sprichst — von „das war ein Fehler" zu „das war eine '
            'Erfahrung".',
      ),
      PathExperiment(
        mode: 'Raum schaffen',
        text:
            'Nimm dir am Ende dieser Woche zehn Minuten, um '
            'zurückzuschauen, ohne dabei etwas planen zu müssen.',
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
      'Das zeigt zusammen weniger einen Aufbruch als einen Moment des '
      'Innehaltens — als würde gerade eher Bilanz gezogen als ein '
      'neuer Weg gesucht.',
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
