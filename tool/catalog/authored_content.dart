// Redaktionell verfasste Inhalte, die nicht wörtlich in der Recherche
// stehen (Plan §4.3). Alle Einträge sind `provisional` und als `NEU`
// gekennzeichnet bzw. tragen ihre Methodik-Quelle (RM/NF).

import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

const _edited = EditorialStatus.edited;

EntryMeta meta(String source) => EntryMeta(source: source, editorial: _edited);

/// Einstiegsfragen, Bestätigungsfragen, Schutzprüfungen und ihre Optionen.
({List<Question> questions, List<AnswerOption> options}) entryContent() {
  final questions = <Question>[];
  final options = <AnswerOption>[];

  // Bereiche als Optionen.
  final areaOptionIds = <String>[];
  for (final area in LifeArea.values) {
    final id = 'o.entry.area.${area.code}';
    areaOptionIds.add(id);
    options.add(
      AnswerOption(
        id: id,
        label: area.label,
        meta: meta('NF 5.1'),
        selectsArea: area,
      ),
    );
  }

  // Anliegen A1–A6 (A7/A8 offen, O5).
  const concernLabels = {
    Concern.a1Orientation: 'Ich weiß nicht genau, was mich beschäftigt',
    Concern.a2Overwhelmed: 'Ich bin überfordert',
    Concern.a3TurningPoint: 'Ich stehe an einem Wendepunkt',
    Concern.a4SelfKnowledge: 'Ich möchte mich besser kennenlernen',
    Concern.a5Connections: 'Ich möchte Zusammenhänge verstehen',
    Concern.a6Change: 'Ich möchte etwas ändern, weiß aber nicht wie',
  };
  final concernOptionIds = <String>[];
  for (final entry in concernLabels.entries) {
    final id = 'o.entry.concern.${entry.key.code}';
    concernOptionIds.add(id);
    options.add(
      AnswerOption(
        id: id,
        label: entry.value,
        meta: meta('NF 5.4, TXT 13.3–13.8'),
        selectsConcern: entry.key,
      ),
    );
  }

  // Lebenssituationen (RM §4). Sensibel nach RM §2.4 [FP].
  const situationLabels = {
    LifeSituationType.parenthood: 'Elternschaft',
    LifeSituationType.care: 'Ich pflege oder versorge Angehörige',
    LifeSituationType.separation: 'Trennung oder Scheidung',
    LifeSituationType.grief: 'Trauer oder Verlust',
    LifeSituationType.retirement: 'Ruhestand oder Übergang in den Ruhestand',
    LifeSituationType.careerChange: 'Berufliche Neuorientierung',
  };
  const sensitiveSituations = {
    LifeSituationType.care,
    LifeSituationType.separation,
    LifeSituationType.grief,
  };
  final situationOptionIds = <String>[];
  for (final entry in situationLabels.entries) {
    final id = 'o.entry.situation.${entry.key.code}';
    situationOptionIds.add(id);
    options.add(
      AnswerOption(
        id: id,
        label: entry.value,
        meta: meta('NEU (RM 4)'),
        lifeSituation: entry.key,
        protection: sensitiveSituations.contains(entry.key)
            ? ProtectionTag.sensitive
            : ProtectionTag.none,
      ),
    );
  }
  const lifeSituationEntryId = 'o.entry.open.life_situation';
  options.add(
    AnswerOption(
      id: lifeSituationEntryId,
      label: 'Ich bin gerade in einer besonderen Lebenssituation',
      meta: meta('RM 4'),
    ),
  );

  questions.addAll([
    Question(
      id: 'q.entry.open',
      kind: QuestionKind.entry,
      text: 'Was beschäftigt dich gerade?',
      answerType: AnswerType.single,
      optionIds: [...concernOptionIds, lifeSituationEntryId],
      meta: meta('NF 5.1, 5.2'),
    ),
    Question(
      id: 'q.entry.self_assign',
      kind: QuestionKind.entry,
      text: 'Wozu passt das am ehesten?',
      answerType: AnswerType.single,
      optionIds: [...areaOptionIds, ...concernOptionIds],
      allowsFreeText: false,
      meta: meta('NF 5.2'),
    ),
    Question(
      id: 'q.entry.area',
      kind: QuestionKind.entry,
      text: 'Welchen Bereich deines Lebens möchtest du näher betrachten?',
      answerType: AnswerType.multi,
      optionIds: areaOptionIds,
      allowsFreeText: false,
      meta: meta('NF 5.1, 5.5'),
    ),
    Question(
      id: 'q.entry.a1',
      kind: QuestionKind.entry,
      text: 'Welcher Bereich fühlt sich derzeit am unruhigsten an?',
      answerType: AnswerType.single,
      optionIds: areaOptionIds,
      allowsFreeText: false,
      meta: meta('TXT 13.3'),
    ),
    Question(
      id: 'q.entry.a2',
      kind: QuestionKind.entry,
      text: 'Was ist derzeit am belastendsten?',
      answerType: AnswerType.freeText,
      meta: meta('TXT 13.4'),
    ),
    Question(
      id: 'q.entry.a3',
      kind: QuestionKind.entry,
      text: 'Was verändert sich oder steht zur Entscheidung?',
      // Eine Lebenssituation kann hier ausdrücklich angegeben werden
      // (RM 4.1, Beispiel NF 16.5); sonst Freitext.
      answerType: AnswerType.multi,
      optionIds: situationOptionIds,
      meta: meta('TXT 13.5, RM 4'),
    ),
    Question(
      id: 'q.entry.life_situation',
      kind: QuestionKind.entry,
      text: 'Welche Lebenssituation betrifft dich gerade?',
      answerType: AnswerType.multi,
      optionIds: situationOptionIds,
      meta: meta('NEU (RM 4)'),
    ),
  ]);

  // Werte-Übernahme (NF §7) und Verknüpfung (NF §9.4).
  options.addAll([
    AnswerOption(id: 'o.confirm.value.yes', label: 'Ja', meta: meta('NF 7')),
    AnswerOption(
      id: 'o.confirm.value.other',
      label: 'Anders',
      meta: meta('NF 7'),
    ),
    AnswerOption(
      id: 'o.confirm.value.unsure',
      label: 'Weiß nicht',
      meta: meta('NF 7'),
    ),
    AnswerOption(id: 'o.link.yes', label: 'Ja', meta: meta('NF 9.4')),
    AnswerOption(id: 'o.link.no', label: 'Nein', meta: meta('NF 9.4')),
    AnswerOption(id: 'o.link.later', label: 'Später', meta: meta('NF 9.4')),
  ]);
  questions.addAll([
    Question(
      id: 'q.confirm.value',
      kind: QuestionKind.confirmation,
      text: 'Du hast {value} genannt. Gilt das auch hier?',
      answerType: AnswerType.single,
      optionIds: const [
        'o.confirm.value.yes',
        'o.confirm.value.other',
        'o.confirm.value.unsure',
      ],
      allowsFreeText: false,
      meta: meta('NF 7'),
    ),
    Question(
      id: 'q.link.ask',
      kind: QuestionKind.confirmation,
      text: 'Möchtest du anschauen, wie das mit {area} zusammenhängt?',
      answerType: AnswerType.single,
      optionIds: const ['o.link.yes', 'o.link.no', 'o.link.later'],
      allowsFreeText: false,
      meta: meta('NF 9.4'),
    ),
  ]);

  // Schutzprüfungen [FP]. Ein Schutzsignal entsteht nur durch eine
  // ausdrückliche Aussage über Gefährdung, nie durch ein Gefühl (P3).
  options.addAll([
    AnswerOption(id: 'o.safety.love.yes', label: 'Ja', meta: meta('RM 7.2')),
    AnswerOption(
      id: 'o.safety.love.mostly',
      label: 'Meistens',
      // PO-Entscheidung 2026-12-01: vorsichtiger eingestuft [FP].
      protection: ProtectionTag.sensitive,
      meta: meta('RM 7.2'),
    ),
    AnswerOption(
      id: 'o.safety.love.no',
      label: 'Nein',
      protection: ProtectionTag.signal,
      meta: meta('RM 7.2'),
    ),
    AnswerOption(
      id: 'o.safety.love.skip',
      label: 'Möchte ich nicht beantworten',
      protection: ProtectionTag.sensitive,
      meta: meta('RM 7.2'),
    ),
    AnswerOption(
      id: 'o.safety.health.no',
      label: 'Nein, im Moment nicht',
      meta: meta('NEU (RM 7.2, 8)'),
    ),
    AnswerOption(
      id: 'o.safety.health.unsure',
      label: 'Ich weiß es nicht',
      protection: ProtectionTag.sensitive,
      meta: meta('NEU (RM 7.2, 8)'),
    ),
    AnswerOption(
      id: 'o.safety.health.yes',
      label: 'Ja, ich brauche jetzt Unterstützung',
      protection: ProtectionTag.signal,
      meta: meta('NEU (RM 7.2, 8)'),
    ),
  ]);
  questions.addAll([
    Question(
      id: 'q.safety.love',
      kind: QuestionKind.safety,
      area: LifeArea.love,
      perspective: Perspective.situation,
      text: 'Fühlst du dich in deiner Beziehung sicher?',
      answerType: AnswerType.single,
      optionIds: const [
        'o.safety.love.yes',
        'o.safety.love.mostly',
        'o.safety.love.no',
        'o.safety.love.skip',
      ],
      allowsFreeText: false,
      meta: meta('RM 7.2'),
    ),
    Question(
      id: 'q.safety.health',
      kind: QuestionKind.safety,
      area: LifeArea.health,
      perspective: Perspective.situation,
      text: 'Gibt es gerade etwas, bei dem du sofort Unterstützung brauchst?',
      answerType: AnswerType.single,
      optionIds: const [
        'o.safety.health.no',
        'o.safety.health.unsure',
        'o.safety.health.yes',
      ],
      allowsFreeText: false,
      meta: meta('NEU (RM 7.2, 8)'),
    ),
  ]);

  // Perspektivwechsel (NF §4: Selbstdistanz, Ausnahmen, Zeitperspektive).
  // Die erste Frage dient auch als „Selbstdistanz“ im Stabilisierungs-
  // angebot bei B3 (NF §8.3) [FP4].
  questions.addAll([
    Question(
      id: 'q.change.self_distance',
      kind: QuestionKind.perspectiveChange,
      text:
          'Was würdest du einem Menschen, den du magst, in derselben Lage '
          'sagen?',
      answerType: AnswerType.freeText,
      meta: meta('TXT 4.3, 13.5, RM 7.2'),
    ),
    Question(
      id: 'q.change.exceptions',
      kind: QuestionKind.perspectiveChange,
      text: 'Gibt es Momente, in denen es anders ist?',
      answerType: AnswerType.freeText,
      meta: meta('RM 7.1'),
    ),
    Question(
      id: 'q.change.time',
      kind: QuestionKind.perspectiveChange,
      text: 'Wie wirst du vielleicht in einem Jahr auf diese Zeit schauen?',
      answerType: AnswerType.freeText,
      meta: meta('NEU (NF 4, Zeitperspektive)'),
    ),
  ]);

  return (questions: questions, options: options);
}

/// Allgemeine Vertiefungsmuster (RM §7.1). Sie werden nur Optionen
/// zugeordnet, deren Merkmale das Muster auslösen (Regeln im Generator).
const Map<String, ({Perspective perspective, List<String> texts, bool why})>
genericPaths = {
  'situation_change': (
    perspective: Perspective.situation,
    texts: [
      'Was genau hat sich verändert, oder was ist gerade unklar?',
      'Seit wann ist das so?',
      'Was davon kannst du beeinflussen, was nicht?',
    ],
    why: false,
  ),
  'experience_ambivalent': (
    perspective: Perspective.experience,
    texts: [
      'Was zieht dich in die eine Richtung, was in die andere?',
      'Darf beides gerade gleichzeitig da sein?',
    ],
    why: false,
  ),
  'needs_concrete': (
    perspective: Perspective.needs,
    texts: [
      'Woran würdest du merken, dass dieses Bedürfnis besser erfüllt ist?',
      'Wo im Leben ist es schon (etwas) erfüllt?',
      'Wer oder was könnte dazu beitragen?',
    ],
    why: false,
  ),
  'values_value': (
    perspective: Perspective.valuesMotives,
    texts: [
      'Wann hast du zuletzt danach gehandelt?',
      'Was würde sich ändern, wenn dieser Wert mehr Raum hätte?',
    ],
    why: false,
  ),
  'values_why': (
    perspective: Perspective.valuesMotives,
    texts: [
      'Was würde sich verändern, wenn das Wirklichkeit wäre?',
      'Und was wäre daran für dich wichtig?',
    ],
    why: true,
  ),
  'tensions': (
    perspective: Perspective.tensions,
    texts: [
      'Wann spürst du diese Spannung besonders?',
      'Was würde sie ein wenig mildern?',
      'Gibt es etwas, das beiden Seiten zumindest teilweise gerecht wird?',
    ],
    why: false,
  ),
  'direction_change': (
    perspective: Perspective.direction,
    texts: [
      'Woran würdest du in zwei Wochen merken, dass es sich in diese '
          'Richtung bewegt?',
      'Was soll dabei auf jeden Fall bleiben?',
    ],
    why: false,
  ),
  'direction_avoid': (
    perspective: Perspective.direction,
    texts: [
      'Was möchtest du hier auf keinen Fall mehr?',
      'Was wäre stattdessen da, wenn das weg wäre?',
    ],
    why: false,
  ),
};

/// Feste Hilfehinweise (ADR-017). Vorläufig; Kontaktangaben und Texte
/// müssen vor Veröffentlichung fachlich geprüft werden (FP7).
List<HelpResource> helpResources() => [
  HelpResource(
    id: 'h.emergency',
    title: 'Akute Gefahr',
    text:
        'Wenn du oder jemand anderes in akuter Gefahr ist, wende dich '
        'sofort an den Notruf.',
    contact: 'Notruf 112 · Polizei 110',
    meta: meta('NEU (RM 8, ADR-017)'),
  ),
  HelpResource(
    id: 'h.crisis_line',
    title: 'Mit jemandem sprechen',
    text:
        'Die Telefonseelsorge ist rund um die Uhr erreichbar, kostenfrei '
        'und anonym.',
    contact: '0800 111 0 111 · 0800 111 0 222 · 116 123',
    meta: meta('NEU (RM 8, ADR-017)'),
  ),
  HelpResource(
    id: 'h.violence',
    title: 'Gewalt und Bedrohung',
    // K7 (PO-Auftrag 2026-11-29): geschlechtsneutral, beide Nummern;
    // Erreichbarkeit fachlich zu prüfen (FP).
    text:
        'Beratung ist kostenfrei und anonym, auch für Angehörige. '
        'Hilfetelefon „Gewalt gegen Frauen“: 116 016, rund um die Uhr. '
        'Hilfetelefon „Gewalt an Männern“: 0800 123 99 00, '
        'Mo–Do 8–20 Uhr, Fr 8–15 Uhr.',
    contact: '116 016 · 0800 123 99 00',
    areas: const [LifeArea.love, LifeArea.family, LifeArea.home],
    meta: meta('NEU (RM 8.2; K7 PO-Auftrag 2026-11-29)'),
  ),
  HelpResource(
    id: 'h.debt',
    title: 'Geldsorgen und Schulden',
    text:
        'Schuldner- und Sozialberatungsstellen beraten kostenfrei, zum '
        'Beispiel bei Wohlfahrtsverbänden oder Verbraucherzentralen.',
    areas: const [LifeArea.finances, LifeArea.home],
    meta: meta('NEU (RM 8.2, TXT 4.6)'),
  ),
];
