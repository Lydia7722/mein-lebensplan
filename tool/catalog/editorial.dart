// Redaktionelle Überarbeitung des regelbasierten Entwurfs.
//
// S1: Bereiche 1–3 (Arbeit, Finanzen, Gesundheit) sind durchgesehen.
// S8 (K8, 2026-11-30): Bereiche 4–10 sind durchgesehen. Alle Inhalte bleiben `provisional`, bis sie
// fachlich geprüft sind (P7, FP1, FP7, FP8).

import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

/// Bereiche, deren Inhalte redaktionell durchgesehen sind.
const Set<LifeArea> editedAreas = {...LifeArea.values};

/// Zurückgezogene Recherche-Optionen (ID → Grund). Sie werden nicht mehr
/// angeboten, ihre ID wird nie neu vergeben, gespeicherte Antworten bleiben
/// über den `deprecated`-Eintrag lesbar.
const Map<String, String> retiredOptions = {
  'o.love.situation.05':
      'PO-Entscheidung 2026-12-01: aufgeteilt in „Ich erlebe eine Trennung.“ '
      'und „Ich trauere um einen Menschen.“',
};

/// Ergänzte Optionen je Abschnitt (am Ende angehängt, damit die IDs der
/// Recherche-Optionen stabil bleiben).
const Map<String, List<({String label, String source})>> addedOptions = {
  // Auslöser des TXT-Pfads 3.6, der in der Recherche keine Option hat.
  '3.6': [(label: 'Ich weiß nicht, was ich kann', source: 'TXT 3.6, RM 7.1')],
  // PO-Entscheidung 2026-12-01: Aufteilung von o.love.situation.05
  // („Ich erlebe eine Trennung oder einen Verlust.“) [FP].
  '6.2': [
    (
      label: 'Ich erlebe eine Trennung.',
      source: 'PO-Entscheidung 2026-12-01, Aufteilung o.love.situation.05',
    ),
    (
      label: 'Ich trauere um einen Menschen.',
      source: 'PO-Entscheidung 2026-12-01, Aufteilung o.love.situation.05',
    ),
  ],
  // Auslöser des TXT-Pfads 4.6, der in der Recherche keine Option hat.
  '4.6': [
    (label: 'Ich weiß nicht, wo ich Unterstützung finde', source: 'TXT 4.6'),
  ],
};

/// Auslöser der Vertiefungspfade aus der Recherche, als Options-Labels
/// oder Spannungspaar („beide Pole benannt“).
const Map<String, ({List<String>? optionLabels, TensionPair? tensionPair})>
pathTriggers = {
  // 3.2 „Wenn Belastung gewählt wird“
  'dp.work.situation.1': (
    optionLabels: ['Ich bin berufstätig, aber stark belastet.'],
    tensionPair: null,
  ),
  // 3.3 „Wenn ‚Erschöpft‘ oder ‚Überfordert‘ gewählt wird“
  'dp.work.experience.1': (
    optionLabels: ['Erschöpft', 'Überfordert'],
    tensionPair: null,
  ),
  // 3.4 „Wenn ‚Mehr Zeit und Entlastung‘ gewählt wird“
  'dp.work.needs.1': (
    optionLabels: ['Mehr Zeit und Entlastung'],
    tensionPair: null,
  ),
  // 3.5 „Wenn mehrere widersprüchliche Werte gewählt werden“ – das Beispiel
  // der Recherche ist Sicherheit und Freiheit.
  'dp.work.values.1': (
    optionLabels: null,
    tensionPair: TensionPair.securityFreedom,
  ),
  // 3.6 „Wenn ‚Ich weiß nicht, was ich kann‘ gewählt wird“
  'dp.work.resources.1': (
    optionLabels: ['Ich weiß nicht, was ich kann'],
    tensionPair: null,
  ),
  // 4.2 „Wenn finanzielle Not gewählt wird“
  'dp.finances.situation.1': (
    optionLabels: [
      'Ich habe Schwierigkeiten, laufende Kosten zu decken.',
      'Ich habe Schulden oder finanzielle Verpflichtungen.',
    ],
    tensionPair: null,
  ),
  // 4.3 „Wenn Scham oder Schuld gewählt wird“
  'dp.finances.experience.1': (
    optionLabels: ['Schamhaft', 'Schuldig'],
    tensionPair: null,
  ),
  // 4.4 „Wenn ‚Mehr Übersicht‘ gewählt wird“
  'dp.finances.needs.1': (
    optionLabels: ['Mehr Übersicht über Einnahmen und Ausgaben'],
    tensionPair: null,
  ),
  // 4.5 „Wenn ‚Sicherheit‘ und ‚Genuss‘ gleichzeitig wichtig sind“
  'dp.finances.values.1': (
    optionLabels: null,
    tensionPair: TensionPair.securityEnjoyment,
  ),
  // 4.6 „Wenn ‚Ich weiß nicht, wo ich Unterstützung finde‘ gewählt wird“
  'dp.finances.resources.1': (
    optionLabels: ['Ich weiß nicht, wo ich Unterstützung finde'],
    tensionPair: null,
  ),
  // 5.3 „Wenn ‚Erschöpft‘ gewählt wird“
  'dp.health.experience.1': (optionLabels: ['Erschöpft'], tensionPair: null),
  // 5.4 „Wenn ‚Mehr Schlaf‘ gewählt wird“
  'dp.health.needs.1': (
    optionLabels: ['Mehr Schlaf und Erholung'],
    tensionPair: null,
  ),
};

/// Ergänzter bereichsspezifischer Pfad (RM 7.2).
final class ExtraPath {
  const ExtraPath({
    required this.number,
    required this.optionLabels,
    required this.texts,
    required this.source,
    required this.note,
    this.safetyQuestionId,
  });

  /// Laufende Nummer in der Zelle (nach den Pfaden der Recherche).
  final int number;
  final List<String> optionLabels;
  final List<String> texts;
  final String source;
  final String note;

  /// Schutzprüfung als erster Schritt (RM 7.2, §8).
  final String? safetyQuestionId;
}

const Map<String, List<ExtraPath>> extraPaths = {
  '3.7': [
    ExtraPath(
      number: 1,
      optionLabels: ['Meine Arbeit entspricht nicht meinen Werten.'],
      texts: [
        'Welcher Wert kommt in deiner Arbeit zu kurz?',
        'Gibt es Teile deiner Arbeit, in denen er doch vorkommt?',
      ],
      source: 'RM 7.2',
      note: 'Arbeit, Spannungen: „Meine Arbeit entspricht nicht meinen Werten“',
    ),
  ],
  '5.2': [
    ExtraPath(
      number: 1,
      optionLabels: ['Ich bin psychisch belastet.'],
      texts: [],
      safetyQuestionId: 'q.safety.health',
      source: 'RM 7.2, 8',
      note:
          'Gesundheit, Situation „Ich bin psychisch belastet“: Schutzprüfung '
          'vor jeder Vertiefung',
    ),
  ],
};

/// Formulierungsvarianten je Lebenssituation (RM §4).
const Map<String, Map<LifeSituationType, String>> variants = {
  'q.work.situation.1': {
    LifeSituationType.retirement:
        'Wie sieht deine Tätigkeit und Tagesstruktur derzeit aus?',
  },
  'q.work.values.1': {
    LifeSituationType.retirement:
        'Was ist dir in deiner Tätigkeit und Tagesstruktur wichtig?',
  },
  'q.work.needs.1': {
    LifeSituationType.retirement:
        'Was brauchst du in deiner Tagesstruktur derzeit am meisten?',
  },
};

/// Gezielte Korrekturen einzelner Optionen nach Durchsicht (Schlüssel:
/// Options-ID). Felder werden über das JSON-Format überschrieben.
const Map<String, Map<String, Object?>> optionOverrides = {
  // Arbeit
  // Krankheit ist ein sensibles Unterthema (RM 2.4).
  'o.work.situation.08': {'protection': 'sensitive'},
  // „Pflege oder Gesundheit“ beschreibt die Lebenslage, nicht das
  // Bedürfnis nach Gesundheit.
  'o.work.needs.13': {
    'needs': ['recognition'],
  },
  // RM 6.5: Bedürfnis Verbundenheit.
  'o.work.tensions.01': {
    'needs': ['connectedness'],
  },
  // Finanzen
  // Zeit ist keine Bedürfniskategorie (RM 6.3); gemeint ist Raum, um
  // Ordnung zu schaffen.
  'o.finances.needs.08': {
    'needs': ['structure'],
  },
  // Gesundheit
  'o.health.situation.04': {'protection': 'sensitive'},
  'o.health.situation.10': {'protection': 'sensitive'},
  'o.health.needs.06': {
    'needs': ['health'],
  },
  'o.health.needs.11': {
    'needs': ['support'],
  },
  'o.health.tensions.05': {'protection': 'sensitive'},

  // K6 (PO-Auftrag 2026-11-29): Plausibilitätsprüfung der Wertezuordnung.
  // Fehlende Zuordnungen ergänzt, unpassende ersetzt; Kategorien nach RM 6.4.
  // Gesundheit zählt als Sicherheit (Schutz des Wohlergehens).
  'o.health.values.01': {
    'values': ['security'],
  },
  // Würde und Respekt meinen gleichberechtigte Behandlung, nicht Echtheit.
  'o.health.values.03': {
    'values': ['fairness'],
  },
  'o.love.values.02': {
    'values': ['care'],
  },
  'o.love.values.04': {
    'values': ['fairness'],
  },
  'o.love.values.10': {
    'values': ['care', 'tradition'],
  },
  'o.family.values.04': {
    'values': ['fairness'],
  },
  'o.home.values.05': {
    'values': ['care'],
  },
  'o.home.values.07': {
    'values': ['care'],
  },
  'o.home.values.08': {
    'values': ['freedom'],
  },
  'o.leisure.values.03': {
    'values': ['stimulation'],
  },
  'o.leisure.values.05': {
    'values': ['enjoyment'],
  },
  'o.meaning.values.09': {
    'values': ['growth'],
  },
  'o.everyday.values.04': {
    'values': ['achievement'],
  },
  'o.everyday.values.06': {
    'values': ['security'],
  },

  // Sinn-Analyse (PO-Auftrag 2026-12-01, Punkt 5): Im Bereich Sinn trugen
  // die früh gestellten Optionen kaum Merkmale für Erkenntnisse. Ergänzt
  // nach Inhalt: Ressourcen (Halt, Verbundenheit, Engagement) und
  // Querverbindungen zu den Bereichen, auf die die Angabe sich bezieht.
  // Regeln unverändert; Schutzmerkmale unverändert.
  // PO-Entscheidung 2026-12-01: „Verlust an Orientierung“ ist keine Trauer;
  // Fehlzuordnung über das Schlagwort „Verlust“. Schutz bleibt sensibel [FP].
  'o.meaning.situation.04': {'life_situation': null},
  'o.meaning.situation.05': {'resource': true},
  'o.meaning.situation.07': {
    'cross_links': ['leisure'],
  },
  'o.meaning.situation.08': {
    'resource': true,
    'cross_links': ['family'],
  },
  'o.meaning.tensions.01': {
    'cross_links': ['everyday'],
  },
  'o.meaning.tensions.02': {
    'cross_links': ['work'],
  },
  'o.meaning.tensions.04': {
    'cross_links': ['growth'],
  },
  'o.meaning.tensions.06': {'resource': true},
};

AnswerOption override(String reference, AnswerOption option) {
  final patch = optionOverrides[option.id];
  if (patch == null) return option;
  final json = {...option.toJson()};
  patch.forEach((key, value) {
    if (value == null) {
      json.remove(key);
    } else {
      json[key] = value;
    }
  });
  return AnswerOption.fromJson(json);
}

/// Richtungen der Ideen nach Durchsicht (Schlüssel: Ideen-ID).
const Map<String, PossibilityDirection> ideaDirections = {
  'i.work.01': PossibilityDirection.m1Adjust,
  // MÖ 3.1 nennt dieses Beispiel ausdrücklich unter M1.
  'i.work.04': PossibilityDirection.m1Adjust,
  'i.finances.04': PossibilityDirection.m1Adjust,
  'i.finances.05': PossibilityDirection.m1Adjust,
  'i.health.02': PossibilityDirection.m2Frame,
};

/// Ergänzte Auswahl für Pfadfragen ohne eingebettete Aufzählung
/// (Schlüssel: Fragen-ID). Häufigkeiten erzeugen keine Belastung.
const Map<String, ({List<String> labels, String source})> pathQuestionChoices =
    {
      'q.health.experience.dp1.1': (
        labels: [
          'Eigentlich immer',
          'Oft, aber nicht immer',
          'Vor allem nach der Arbeit',
          'Zu bestimmten Tageszeiten',
          'Etwas anderes',
        ],
        source: 'NEU (RM 6.5)',
      ),
    };
