// Inhaltskatalog des Reflexionsmodells (statisch, aus
// assets/content/catalog.v1.json).
//
// Reines Dart. Plan: docs/technik/UMSETZUNGSPLAN_LEBENSKOMPASS.md §3.2, §4.
//
// IDs sind stabil und werden nie wiederverwendet. Entfallene Einträge
// bleiben mit `deprecated: true` erhalten, damit gespeicherte Antworten
// lesbar bleiben.

import 'vocabulary.dart';

/// Art einer Frage.
enum QuestionKind implements Coded {
  /// Einstiegsfragen (NF §5).
  entry('entry'),

  /// Kernfragen einer Zelle Bereich × Perspektive (Plan §4.5).
  core('core'),

  /// Schritt eines Vertiefungspfads.
  deepening('deepening'),

  /// Bestätigungsfragen (Werte-Übernahme, Verknüpfung).
  confirmation('confirmation'),

  /// Perspektivwechsel und Selbstdistanz (NF §4, §8.3).
  perspectiveChange('perspective_change'),

  /// Schutzprüfung vor einer Vertiefung (RM §7.2, §8) [FP].
  safety('safety');

  const QuestionKind(this.code);

  @override
  final String code;

  static QuestionKind fromCode(String code) => QuestionKind.values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw FormatException('Unbekannte QuestionKind: $code'),
  );
}

/// Antworttyp einer Frage.
enum AnswerType implements Coded {
  single('single'),
  multi('multi'),
  freeText('free_text'),

  /// Auswahl oder eigene Formulierung.
  choiceOrFreeText('choice_or_free_text');

  const AnswerType(this.code);

  @override
  final String code;

  static AnswerType fromCode(String code) => AnswerType.values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw FormatException('Unbekannter AnswerType: $code'),
  );
}

/// Fachlicher Prüfstand (FP).
enum ReviewStatus implements Coded {
  provisional('provisional'),
  reviewed('reviewed');

  const ReviewStatus(this.code);

  @override
  final String code;

  static ReviewStatus fromCode(String code) => ReviewStatus.values.firstWhere(
    (v) => v.code == code,
    orElse: () => throw FormatException('Unbekannter ReviewStatus: $code'),
  );
}

/// Redaktioneller Stand der Überführung aus der Recherche.
enum EditorialStatus implements Coded {
  /// Regelbasierter Entwurf, noch nicht redaktionell durchgesehen.
  draft('draft'),

  /// Redaktionell durchgesehen (fachliche Prüfung steht ggf. noch aus).
  edited('edited');

  const EditorialStatus(this.code);

  @override
  final String code;

  static EditorialStatus fromCode(String code) =>
      EditorialStatus.values.firstWhere(
        (v) => v.code == code,
        orElse: () =>
            throw FormatException('Unbekannter EditorialStatus: $code'),
      );
}

/// Gemeinsame Herkunfts- und Prüfangaben aller Katalogeinträge.
final class EntryMeta {
  const EntryMeta({
    required this.source,
    this.reviewStatus = ReviewStatus.provisional,
    this.editorial = EditorialStatus.draft,
    this.deprecated = false,
  });

  /// Herkunft, z. B. „TXT 3.2“, „RM 7.2“, „NEU“.
  final String source;
  final ReviewStatus reviewStatus;
  final EditorialStatus editorial;
  final bool deprecated;

  /// Neu formulierter Inhalt (nicht wörtlich aus der Recherche) [A].
  bool get isNew => source.startsWith('NEU');

  factory EntryMeta.fromJson(Map<String, dynamic> json) => EntryMeta(
    source: json['source'] as String,
    reviewStatus: ReviewStatus.fromCode(
      json['review'] as String? ?? 'provisional',
    ),
    editorial: EditorialStatus.fromCode(
      json['editorial'] as String? ?? 'draft',
    ),
    deprecated: json['deprecated'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'source': source,
    'review': reviewStatus.code,
    'editorial': editorial.code,
    if (deprecated) 'deprecated': true,
  };
}

/// Verweis auf einen Pol eines Spannungspaars.
final class TensionRef {
  const TensionRef(this.pair, this.pole);

  final TensionPair pair;
  final TensionPole pole;

  factory TensionRef.fromJson(String encoded) {
    final parts = encoded.split('/');
    if (parts.length != 2) {
      throw FormatException('Ungültiger Spannungsverweis: $encoded');
    }
    return TensionRef(
      TensionPair.fromCode(parts[0]),
      TensionPole.fromCode(parts[1]),
    );
  }

  String toJson() => '${pair.code}/${pole.code}';

  @override
  bool operator ==(Object other) =>
      other is TensionRef && other.pair == pair && other.pole == pole;

  @override
  int get hashCode => Object.hash(pair, pole);
}

List<T> _codes<T>(Object? raw, T Function(String) parse) =>
    (raw as List<dynamic>? ?? const []).map((e) => parse(e as String)).toList();

/// Eine Antwortoption mit redaktionellen Metadaten (RM §6).
final class AnswerOption {
  const AnswerOption({
    required this.id,
    required this.label,
    required this.meta,
    this.needs = const [],
    this.values = const [],
    this.tensions = const [],
    this.crossLinks = const [],
    this.burden = BurdenTag.none,
    this.protection = ProtectionTag.none,
    this.direction,
    this.frequency,
    this.resource = false,
    this.lifeSituation,
    this.crossCutting = const [],
    this.deepeningPathId,
    this.contentUncertain = false,
    this.isOther = false,
    this.selectsArea,
    this.selectsConcern,
  });

  final String id;
  final String label;
  final EntryMeta meta;
  final List<NeedCategory> needs;
  final List<ValueCategory> values;
  final List<TensionRef> tensions;

  /// Zielbereiche für den Vorschlag „Verknüpfen“.
  final List<LifeArea> crossLinks;
  final BurdenTag burden;
  final ProtectionTag protection;
  final DirectionTag? direction;
  final FrequencyTag? frequency;

  /// Kandidat für „Was ich mitbringe“ (nur auf Nachfrage).
  final bool resource;
  final LifeSituationType? lifeSituation;
  final List<CrossCutting> crossCutting;
  final String? deepeningPathId;
  final bool contentUncertain;

  /// „Etwas anderes“: öffnet eine eigene Formulierung.
  final bool isOther;

  /// Einstieg: Die Option wählt einen Lebensbereich.
  final LifeArea? selectsArea;

  /// Einstieg: Die Option wählt ein Anliegen (NF §5.4).
  final Concern? selectsConcern;

  factory AnswerOption.fromJson(Map<String, dynamic> json) => AnswerOption(
    id: json['id'] as String,
    label: json['label'] as String,
    meta: EntryMeta.fromJson(json),
    needs: _codes(json['needs'], NeedCategory.fromCode),
    values: _codes(json['values'], ValueCategory.fromCode),
    tensions: _codes(json['tensions'], TensionRef.fromJson),
    crossLinks: _codes(json['cross_links'], LifeArea.fromCode),
    burden: BurdenTag.fromCode(json['burden'] as String? ?? 'none'),
    protection: ProtectionTag.fromCode(json['protection'] as String? ?? 'none'),
    direction: json['direction'] == null
        ? null
        : DirectionTag.fromCode(json['direction'] as String),
    frequency: json['frequency'] == null
        ? null
        : FrequencyTag.fromCode(json['frequency'] as String),
    resource: json['resource'] as bool? ?? false,
    lifeSituation: json['life_situation'] == null
        ? null
        : LifeSituationType.fromCode(json['life_situation'] as String),
    crossCutting: _codes(json['cross_cutting'], CrossCutting.fromCode),
    deepeningPathId: json['deepening_path'] as String?,
    contentUncertain: json['content_uncertain'] as bool? ?? false,
    isOther: json['is_other'] as bool? ?? false,
    selectsArea: json['selects_area'] == null
        ? null
        : LifeArea.fromCode(json['selects_area'] as String),
    selectsConcern: json['selects_concern'] == null
        ? null
        : Concern.fromCode(json['selects_concern'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    if (needs.isNotEmpty) 'needs': needs.map((e) => e.code).toList(),
    if (values.isNotEmpty) 'values': values.map((e) => e.code).toList(),
    if (tensions.isNotEmpty)
      'tensions': tensions.map((e) => e.toJson()).toList(),
    if (crossLinks.isNotEmpty)
      'cross_links': crossLinks.map((e) => e.code).toList(),
    'burden': burden.code,
    'protection': protection.code,
    if (direction != null) 'direction': direction!.code,
    if (frequency != null) 'frequency': frequency!.code,
    if (resource) 'resource': true,
    if (lifeSituation != null) 'life_situation': lifeSituation!.code,
    if (crossCutting.isNotEmpty)
      'cross_cutting': crossCutting.map((e) => e.code).toList(),
    if (deepeningPathId != null) 'deepening_path': deepeningPathId,
    if (contentUncertain) 'content_uncertain': true,
    if (isOther) 'is_other': true,
    if (selectsArea != null) 'selects_area': selectsArea!.code,
    if (selectsConcern != null) 'selects_concern': selectsConcern!.code,
    ...meta.toJson(),
  };
}

/// Eine Frage des Katalogs.
final class Question {
  const Question({
    required this.id,
    required this.kind,
    required this.text,
    required this.answerType,
    required this.meta,
    this.area,
    this.perspective,
    this.rank,
    this.focus = const [],
    this.followUp = false,
    this.variants = const {},
    this.optionIds = const [],
    this.allowsFreeText = true,
    this.isWhyQuestion = false,
    this.retiredOptionIds = const [],
  });

  final String id;
  final QuestionKind kind;
  final String text;
  final AnswerType answerType;
  final EntryMeta meta;

  /// `null` bei Einstiegs- und bereichsunabhängigen Fragen.
  final LifeArea? area;

  /// Bestimmt, welches Feld eine Antwort befüllt (auch bei Freitext).
  final Perspective? perspective;

  /// Nur Kernfragen: Reihenfolge in der Zelle (0 = Ausgangsfrage).
  final int? rank;
  final List<QuestionFocus> focus;

  /// Nur als Schritt eines Pfads, nicht als eigenständiger Einstieg
  /// (z. B. „Warum ist dir das wichtig?“).
  final bool followUp;

  /// Formulierungsvarianten je Lebenssituation (RM §4).
  final Map<LifeSituationType, String> variants;
  final List<String> optionIds;
  final bool allowsFreeText;

  /// Zählt für die Grenze der Warum-Fragen (NF §6).
  final bool isWhyQuestion;

  /// Zurückgezogene Optionen dieser Frage: nicht mehr angeboten, aber in
  /// gespeicherten Eingaben weiter gültig (Altdaten bleiben lesbar).
  final List<String> retiredOptionIds;

  /// Gilt [id] als Option dieser Frage (aktuell oder zurückgezogen)?
  bool acceptsOption(String id) =>
      optionIds.contains(id) || retiredOptionIds.contains(id);

  String textFor(LifeSituationType? situation) =>
      (situation == null ? null : variants[situation]) ?? text;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'] as String,
    kind: QuestionKind.fromCode(json['kind'] as String),
    text: json['text'] as String,
    answerType: AnswerType.fromCode(json['answer_type'] as String),
    meta: EntryMeta.fromJson(json),
    area: json['area'] == null
        ? null
        : LifeArea.fromCode(json['area'] as String),
    perspective: json['perspective'] == null
        ? null
        : Perspective.fromCode(json['perspective'] as String),
    rank: json['rank'] as int?,
    focus: _codes(json['focus'], QuestionFocus.fromCode),
    followUp: json['follow_up'] as bool? ?? false,
    variants: {
      for (final entry
          in (json['variants'] as Map<String, dynamic>? ?? const {}).entries)
        LifeSituationType.fromCode(entry.key): entry.value as String,
    },
    optionIds: (json['options'] as List<dynamic>? ?? const []).cast<String>(),
    allowsFreeText: json['allows_free_text'] as bool? ?? true,
    isWhyQuestion: json['why'] as bool? ?? false,
    retiredOptionIds: [
      for (final id in json['retired_options'] as List<dynamic>? ?? const [])
        id as String,
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.code,
    if (area != null) 'area': area!.code,
    if (perspective != null) 'perspective': perspective!.code,
    if (rank != null) 'rank': rank,
    if (focus.isNotEmpty) 'focus': focus.map((e) => e.code).toList(),
    if (followUp) 'follow_up': true,
    'text': text,
    if (variants.isNotEmpty)
      'variants': {for (final e in variants.entries) e.key.code: e.value},
    'answer_type': answerType.code,
    if (optionIds.isNotEmpty) 'options': optionIds,
    if (!allowsFreeText) 'allows_free_text': false,
    if (isWhyQuestion) 'why': true,
    if (retiredOptionIds.isNotEmpty) 'retired_options': retiredOptionIds,
    ...meta.toJson(),
  };
}

/// Ein Vertiefungspfad (TXT x.y „Vertiefungspfad“, RM §7).
final class DeepeningPath {
  const DeepeningPath({
    required this.id,
    required this.questionIds,
    required this.meta,
    this.area,
    this.perspective,
    this.triggerOptionIds = const [],
    this.triggerTensionPair,
    this.triggerNote,
  });

  final String id;

  /// `null` bei allgemeinen Mustern (RM §7.1).
  final LifeArea? area;
  final Perspective? perspective;

  /// Geordnete Fragen; vor einem Kern wird nur die erste gestellt.
  final List<String> questionIds;
  final List<String> triggerOptionIds;

  /// Auslöser „beide Pole benannt“ (z. B. TXT 3.5, 4.5).
  final TensionPair? triggerTensionPair;

  /// Auslöser im Wortlaut der Quelle (Dokumentation).
  final String? triggerNote;
  final EntryMeta meta;

  factory DeepeningPath.fromJson(Map<String, dynamic> json) => DeepeningPath(
    id: json['id'] as String,
    area: json['area'] == null
        ? null
        : LifeArea.fromCode(json['area'] as String),
    perspective: json['perspective'] == null
        ? null
        : Perspective.fromCode(json['perspective'] as String),
    questionIds: (json['questions'] as List<dynamic>).cast<String>(),
    triggerOptionIds: (json['trigger_options'] as List<dynamic>? ?? const [])
        .cast<String>(),
    triggerTensionPair: json['trigger_tension'] == null
        ? null
        : TensionPair.fromCode(json['trigger_tension'] as String),
    triggerNote: json['trigger_note'] as String?,
    meta: EntryMeta.fromJson(json),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    if (area != null) 'area': area!.code,
    if (perspective != null) 'perspective': perspective!.code,
    'questions': questionIds,
    if (triggerOptionIds.isNotEmpty) 'trigger_options': triggerOptionIds,
    if (triggerTensionPair != null) 'trigger_tension': triggerTensionPair!.code,
    if (triggerNote != null) 'trigger_note': triggerNote,
    ...meta.toJson(),
  };
}

/// Eine redaktionelle Idee für Möglichkeiten (TXT x.8 „Mögliche nächste
/// Schritte“, MOEGLICHKEITEN.md).
final class Idea {
  const Idea({
    required this.id,
    required this.area,
    required this.text,
    required this.meta,
    this.direction,
    this.lowThreshold = false,
    this.situations = const [],
    this.excludedSituations = const [],
  });

  final String id;
  final LifeArea area;
  final String text;
  final PossibilityDirection? direction;
  final EntryMeta meta;

  /// Kostenlos oder niedrigschwellig (PO-Auftrag 2026-11-29, K5).
  final bool lowThreshold;

  /// Nur bei aktiver Lebenssituation zeigen (dann bevorzugt), z. B.
  /// Ruhestand (PO-Entscheidung 2026-12-01).
  final List<LifeSituationType> situations;

  /// Bei aktiver Lebenssituation nicht zeigen (z. B. Jobwechsel im
  /// Ruhestand).
  final List<LifeSituationType> excludedSituations;

  /// Passt die Idee zu den aktiven Lebenssituationen?
  bool fits(Set<LifeSituationType> active) =>
      !excludedSituations.any(active.contains) &&
      (situations.isEmpty || situations.any(active.contains));

  factory Idea.fromJson(Map<String, dynamic> json) => Idea(
    id: json['id'] as String,
    area: LifeArea.fromCode(json['area'] as String),
    text: json['text'] as String,
    direction: json['direction'] == null
        ? null
        : PossibilityDirection.fromCode(json['direction'] as String),
    lowThreshold: json['low_threshold'] as bool? ?? false,
    situations: _codes(json['situations'], LifeSituationType.fromCode),
    excludedSituations: _codes(
      json['excluded_situations'],
      LifeSituationType.fromCode,
    ),
    meta: EntryMeta.fromJson(json),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'area': area.code,
    'text': text,
    if (direction != null) 'direction': direction!.code,
    if (lowThreshold) 'low_threshold': true,
    if (situations.isNotEmpty)
      'situations': situations.map((e) => e.code).toList(),
    if (excludedSituations.isNotEmpty)
      'excluded_situations': excludedSituations.map((e) => e.code).toList(),
    ...meta.toJson(),
  };
}

/// Mögliche Querverbindung zwischen zwei Bereichen (TXT x.7).
/// Nur Formulierungshilfe; löst nie selbst eine Verknüpfung aus.
final class CrossLinkHint {
  const CrossLinkHint({
    required this.from,
    required this.to,
    required this.topics,
    required this.source,
  });

  final LifeArea from;
  final LifeArea to;
  final String topics;
  final String source;

  factory CrossLinkHint.fromJson(Map<String, dynamic> json) => CrossLinkHint(
    from: LifeArea.fromCode(json['from'] as String),
    to: LifeArea.fromCode(json['to'] as String),
    topics: json['topics'] as String,
    source: json['source'] as String,
  );

  Map<String, dynamic> toJson() => {
    'from': from.code,
    'to': to.code,
    'topics': topics,
    'source': source,
  };
}

/// Fester Hilfehinweis (offline verfügbar, ADR-017). Sicherheitsrelevant:
/// Veröffentlichung nur nach fachlicher Prüfung.
final class HelpResource {
  const HelpResource({
    required this.id,
    required this.title,
    required this.text,
    required this.meta,
    this.contact,
    this.areas = const [],
  });

  final String id;
  final String title;
  final String text;
  final String? contact;

  /// Leer: allgemein gültig.
  final List<LifeArea> areas;
  final EntryMeta meta;

  factory HelpResource.fromJson(Map<String, dynamic> json) => HelpResource(
    id: json['id'] as String,
    title: json['title'] as String,
    text: json['text'] as String,
    contact: json['contact'] as String?,
    areas: _codes(json['areas'], LifeArea.fromCode),
    meta: EntryMeta.fromJson(json),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'text': text,
    if (contact != null) 'contact': contact,
    if (areas.isNotEmpty) 'areas': areas.map((e) => e.code).toList(),
    ...meta.toJson(),
  };
}

/// Der vollständige Katalog mit Nachschlagefunktionen.
final class Catalog {
  Catalog({
    required this.version,
    required List<Question> questions,
    required List<AnswerOption> options,
    required List<DeepeningPath> paths,
    required List<Idea> ideas,
    required List<CrossLinkHint> crossLinkHints,
    required List<HelpResource> helpResources,
  }) : questions = List.unmodifiable(questions),
       options = List.unmodifiable(options),
       paths = List.unmodifiable(paths),
       ideas = List.unmodifiable(ideas),
       crossLinkHints = List.unmodifiable(crossLinkHints),
       helpResources = List.unmodifiable(helpResources),
       _questionsById = {for (final q in questions) q.id: q},
       _optionsById = {for (final o in options) o.id: o},
       _pathsById = {for (final p in paths) p.id: p};

  /// Schema-Version des Katalogs.
  final int version;
  final List<Question> questions;
  final List<AnswerOption> options;
  final List<DeepeningPath> paths;
  final List<Idea> ideas;
  final List<CrossLinkHint> crossLinkHints;
  final List<HelpResource> helpResources;

  final Map<String, Question> _questionsById;
  final Map<String, AnswerOption> _optionsById;
  final Map<String, DeepeningPath> _pathsById;

  Question? question(String id) => _questionsById[id];
  AnswerOption? option(String id) => _optionsById[id];
  DeepeningPath? path(String id) => _pathsById[id];

  /// Kernfragen einer Zelle, nach `rank` sortiert, ohne entfallene.
  List<Question> coreQuestions(LifeArea area, Perspective perspective) {
    final result =
        questions
            .where(
              (q) =>
                  q.kind == QuestionKind.core &&
                  q.area == area &&
                  q.perspective == perspective &&
                  !q.meta.deprecated,
            )
            .toList()
          ..sort((a, b) => (a.rank ?? 0).compareTo(b.rank ?? 0));
    return result;
  }

  /// Alle IDs des Katalogs (Fragen, Optionen, Pfade, Ideen, Hilfehinweise).
  Set<String> get allIds => {
    ..._questionsById.keys,
    ..._optionsById.keys,
    ..._pathsById.keys,
    for (final i in ideas) i.id,
    for (final h in helpResources) h.id,
  };

  factory Catalog.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        (json[key] as List<dynamic>? ?? const [])
            .map((e) => parse(e as Map<String, dynamic>))
            .toList();
    return Catalog(
      version: json['version'] as int,
      questions: list('questions', Question.fromJson),
      options: list('options', AnswerOption.fromJson),
      paths: list('paths', DeepeningPath.fromJson),
      ideas: list('ideas', Idea.fromJson),
      crossLinkHints: list('cross_link_hints', CrossLinkHint.fromJson),
      helpResources: list('help_resources', HelpResource.fromJson),
    );
  }

  Map<String, dynamic> toJson() => {
    'version': version,
    'questions': questions.map((e) => e.toJson()).toList(),
    'options': options.map((e) => e.toJson()).toList(),
    'paths': paths.map((e) => e.toJson()).toList(),
    'ideas': ideas.map((e) => e.toJson()).toList(),
    'cross_link_hints': crossLinkHints.map((e) => e.toJson()).toList(),
    'help_resources': helpResources.map((e) => e.toJson()).toList(),
  };
}
