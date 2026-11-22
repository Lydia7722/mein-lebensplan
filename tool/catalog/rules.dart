// Regelbasierte Erstvergabe der Antwort-Metadaten (RM §6).
//
// Die Regeln erzeugen einen nachvollziehbaren ENTWURF. Er wird für die
// Bereiche 1–3 redaktionell überarbeitet (editorial.dart) und ist für alle
// Bereiche `provisional`. Schutz- und Belastungsmerkmale sind fachlich zu
// prüfen (FP1). Im Zweifel wird konservativ `sensitive` gesetzt.
//
// Grundsätze aus der Methodik, die die Regeln einhalten:
// - Aus einer Situation wird nie auf ein Erleben geschlossen (RM §3.1):
//   Situationsoptionen tragen nur dann Belastung, wenn sie Belastung selbst
//   aussagen.
// - Ein Gefühl löst nie ein Schutzsignal aus (P3): `signal` nur bei
//   ausdrücklichen Aussagen über Gefährdung, nie in der Perspektive Erleben.
// - Präzisierungen in Pfaden tragen keine Belastung (RM §6.2).

import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

/// Wortanfang-Treffer: `key` beginnt am Wortanfang von `text`.
bool hasWord(String text, String key) =>
    RegExp('(^|[^a-zäöüß])${RegExp.escape(key)}').hasMatch(text);

bool any(String text, List<String> keys) => keys.any((k) => hasWord(text, k));

const _needRules = <(NeedCategory, List<String>)>[
  (
    NeedCategory.rest,
    [
      'zeit und entlastung',
      'entlastung',
      'ruhe',
      'erholung',
      'schlaf',
      'pause',
      'regeneration',
      'abstand',
      'weniger reize',
    ],
  ),
  (
    NeedCategory.recognition,
    ['anerkennung', 'wertschätzung', 'respekt', 'verständnis'],
  ),
  (
    NeedCategory.support,
    [
      'unterstützung',
      'hilfe',
      'beratung',
      'behandlung',
      'zugang',
      'verlässlich',
      'praktische',
    ],
  ),
  (
    NeedCategory.autonomy,
    [
      'einfluss',
      'entscheidungsspielraum',
      'selbstbestimm',
      'grenzen',
      'klare grenzen',
      'eigenen raum',
      'autonomie',
      'unabhängig',
    ],
  ),
  (
    NeedCategory.competence,
    [
      'entwicklung',
      'entwicklungsmöglichkeiten',
      'lernen',
      'kompetenz',
      'fähigkeit',
      'weiterbild',
    ],
  ),
  (
    NeedCategory.connectedness,
    [
      'verbindung',
      'austausch',
      'nähe',
      'gemeinschaft',
      'zugehörig',
      'kontakt',
      'freundschaft',
      'nahestehend',
      'zärtlich',
      'intimität',
      'soziale',
    ],
  ),
  (
    NeedCategory.security,
    [
      'sicherheit',
      'stabilität',
      'planbarkeit',
      'vorhersehbar',
      'rücklage',
      'finanzielle rücklagen',
      'absicher',
      'einkommen',
      'bezahlbar',
    ],
  ),
  (NeedCategory.meaning, ['sinn', 'bedeutung', 'beitrag']),
  (
    NeedCategory.freedom,
    [
      'freiheit',
      'spielraum',
      'handlungsspielraum',
      'abwechslung',
      'herausforderung',
      'neue herausforderungen',
      'spontan',
    ],
  ),
  (
    NeedCategory.health,
    [
      'gesundheit',
      'bewegung',
      'ernährung',
      'körper',
      'energie',
      'vital',
      'medizinische',
    ],
  ),
  (
    NeedCategory.structure,
    [
      'klarheit',
      'struktur',
      'übersicht',
      'rhythmus',
      'ordnung',
      'orientierung',
      'planung',
      'wissen',
    ],
  ),
  (
    NeedCategory.joy,
    ['freude', 'genuss', 'spaß', 'neugier', 'leichtigkeit', 'spiel', 'kreativ'],
  ),
];

const _valueRules = <(ValueCategory, List<String>)>[
  (
    ValueCategory.security,
    [
      'sicherheit',
      'stabilität',
      'absicherung',
      'geborgen',
      'vorsorge',
      'sparsamkeit',
    ],
  ),
  (
    ValueCategory.freedom,
    ['freiheit', 'selbstbestimm', 'unabhäng', 'autonomie'],
  ),
  (
    ValueCategory.stimulation,
    ['abwechslung', 'neues', 'abenteuer', 'stimulation'],
  ),
  (
    ValueCategory.enjoyment,
    ['genuss', 'freude', 'leichtigkeit', 'spaß', 'lebensqualität'],
  ),
  (ValueCategory.achievement, ['leistung', 'erfolg', 'können', 'stärke']),
  (ValueCategory.influence, ['einfluss', 'status', 'anerkennung']),
  (
    ValueCategory.care,
    [
      'fürsorge',
      'verbund',
      'verbindung',
      'treue',
      'team',
      'solidarität',
      'verantwortung für familie',
      'verantwortung für andere',
    ],
  ),
  (
    ValueCategory.reliability,
    ['verlässlich', 'pflicht', 'verbindlich', 'verantwortung'],
  ),
  (
    ValueCategory.tradition,
    [
      'tradition',
      'zugehörigkeit',
      'kontinuität',
      'bescheidenheit',
      'einfachheit',
    ],
  ),
  (
    ValueCategory.fairness,
    ['fair', 'gerecht', 'natur', 'nachhaltig', 'mitgefühl'],
  ),
  (ValueCategory.meaning, ['sinn', 'bedeutung', 'beitrag', 'spiritualität']),
  (ValueCategory.growth, ['wachstum', 'lernen', 'entwicklung']),
  (ValueCategory.calm, ['ruhe', 'ausgeglichen', 'gelassen', 'akzeptanz']),
  (
    ValueCategory.authenticity,
    ['authent', 'integrität', 'wahrhaft', 'ehrlich', 'würde'],
  ),
  (
    ValueCategory.beauty,
    ['schönheit', 'ästhetik', 'kreativ', 'selbstausdruck', 'selbstbild'],
  ),
];

List<T> _match<T>(String l, List<(T, List<String>)> table, {int max = 2}) {
  final result = <T>[];
  for (final (category, keys) in table) {
    if (any(l, keys) && !result.contains(category)) result.add(category);
    if (result.length == max) break;
  }
  return result;
}

const _areaKeywords = <(LifeArea, List<String>)>[
  (LifeArea.work, ['arbeit', 'beruf', 'job']),
  (LifeArea.finances, ['finanz', 'geld', 'einkommen', 'wohnkosten', 'kosten']),
  (LifeArea.health, ['gesundheit', 'schlaf', 'körper', 'erschöpfung']),
  (LifeArea.love, ['partner', 'beziehung', 'liebe']),
  (
    LifeArea.family,
    ['familie', 'freundschaft', 'freund', 'soziale kontakte', 'kinder'],
  ),
  (LifeArea.home, ['wohn', 'umfeld', 'nachbarschaft']),
  (LifeArea.leisure, ['freizeit', 'erholung', 'hobby']),
  (LifeArea.growth, ['entwickl', 'lernen', 'selbstvertrauen']),
  (LifeArea.meaning, ['sinn', 'werten', 'pläne oder ziele']),
  (LifeArea.everyday, ['alltag', 'routine']),
];

const _sensitiveKeys = [
  'psychisch',
  'schulden',
  'kosten zu decken',
  'belastende',
  'belastenden',
  'gewalt',
  'trennung',
  'sexual',
  'bruch',
  'einsam',
  'wohnungsnot',
  'wohnungslos',
  'verlust',
  'krise',
  'leer',
  'trauer',
  'scham',
  'schuld',
  'selbstkritisch',
  'schmerz',
  'chronisch',
  'erkrankung',
  'körperbild',
  'sucht',
  'niedergeschlagen',
  'hilflos',
  'hoffnungslos',
  'angewiesen',
  'überwältigt',
  'ängstlich',
  'konflikte in der familie',
  'nichts wert',
];

const _signalKeys = [
  'gewalt',
  'bedroh',
  'nicht sicher',
  'lebensmüde',
  'suizid',
  'gefährd',
  'wohnungslos',
];

const _experienceHigh = [
  'erschöpft',
  'überfordert',
  'überwältigt',
  'hilflos',
  'niedergeschlagen',
  'hoffnungslos',
  'verzweifelt',
];

const _experienceNoticeable = [
  'gestresst',
  'frustriert',
  'ängstlich',
  'unruhig',
  'einsam',
  'schamhaft',
  'schuldig',
  'wütend',
  'traurig',
  'unsicher',
  'schmerzhaft',
  'leer',
  'enttäuscht',
  'verletzt',
  'angespannt',
  'eifersüchtig',
  'unzufrieden',
  'verunsichert',
  'ohnmächtig',
  'zerrissen',
  'gereizt',
  'isoliert',
  'allein',
  'selbstkritisch',
  'unter druck',
  'verloren',
  'orientierungslos',
];

const _situationHigh = [
  'stark belastet',
  'kosten zu decken',
  'psychisch belastet',
];
const _situationNoticeable = [
  'belastet',
  'erschöpft',
  'anhaltende beschwerden',
  'schmerz',
  'erholungsbedürftig',
  'überfordert',
  'schwierigen oder belastenden',
];

const _uncertainKeys = [
  'unsicher, was',
  'unsicher, wie',
  'unsicher, ob',
  'weiß nicht, was',
  'weiß nicht, ob',
  'weiß nicht, wie',
  'weiß nicht, wo',
  'unklar',
];

AnswerOption annotate({
  required String id,
  required LifeArea area,
  required Perspective perspective,
  required String label,
  required EntryMeta meta,
}) {
  final l = label.toLowerCase();
  final isOther = l.startsWith('etwas anderes');
  if (isOther) {
    return AnswerOption(id: id, label: label, meta: meta, isOther: true);
  }

  final contentUncertain =
      (perspective == Perspective.situation ||
          perspective == Perspective.direction ||
          perspective == Perspective.resources) &&
      any(l, _uncertainKeys);

  // Belastung.
  var burden = BurdenTag.none;
  switch (perspective) {
    case Perspective.experience:
      if (any(l, _experienceHigh)) {
        burden = BurdenTag.high;
      } else if (any(l, _experienceNoticeable)) {
        burden = BurdenTag.noticeable;
      }
    case Perspective.situation:
      if (any(l, _situationHigh)) {
        burden = BurdenTag.high;
      } else if (any(l, _situationNoticeable)) {
        burden = BurdenTag.noticeable;
      }
    case Perspective.tensions:
      if (any(l, [
        'belastet',
        'belasten',
        'erschöpfung',
        'stress',
        'arbeitsstress',
        'begrenzen',
        'schränkt',
      ])) {
        burden = BurdenTag.noticeable;
      }
    default:
      burden = BurdenTag.none;
  }

  // Schutz.
  var protection = ProtectionTag.none;
  if (perspective != Perspective.experience && any(l, _signalKeys)) {
    protection = ProtectionTag.signal;
  } else if (any(l, _sensitiveKeys)) {
    protection = ProtectionTag.sensitive;
  }

  // Bedürfnisse, Werte, Spannungen.
  final needs = perspective == Perspective.needs
      ? _match(l, _needRules)
      : const <NeedCategory>[];
  final values = perspective == Perspective.valuesMotives
      ? _match(l, _valueRules)
      : const <ValueCategory>[];
  final tensions = <TensionRef>[];
  // Pole nur bei Werten (RM §9: Quellen sind Werte- und Spannungsabschnitte).
  if (perspective == Perspective.valuesMotives) {
    if (values.contains(ValueCategory.security)) {
      tensions.add(
        const TensionRef(TensionPair.securityFreedom, TensionPole.a),
      );
    }
    if (values.contains(ValueCategory.freedom)) {
      tensions.add(
        const TensionRef(TensionPair.securityFreedom, TensionPole.b),
      );
    }
    if (values.contains(ValueCategory.achievement)) {
      tensions.add(
        const TensionRef(TensionPair.achievementRest, TensionPole.a),
      );
    }
    if (values.contains(ValueCategory.calm)) {
      tensions.add(
        const TensionRef(TensionPair.achievementRest, TensionPole.b),
      );
    }
    if (area == LifeArea.finances) {
      if (any(l, [
        'sparsamkeit',
        'vorsorge',
        'absicherung',
        'sicherheit',
        'rücklagen',
      ])) {
        tensions.add(
          const TensionRef(TensionPair.securityEnjoyment, TensionPole.a),
        );
      }
      if (any(l, ['genuss', 'lebensqualität'])) {
        tensions.add(
          const TensionRef(TensionPair.securityEnjoyment, TensionPole.b),
        );
      }
    }
    if (any(l, ['verantwortung für andere', 'verantwortung für familie'])) {
      tensions.add(
        const TensionRef(TensionPair.responsibilitySelfCare, TensionPole.a),
      );
    }
    if (any(l, ['verantwortung für mich', 'selbstfürsorge'])) {
      tensions.add(
        const TensionRef(TensionPair.responsibilitySelfCare, TensionPole.b),
      );
    }
  }
  final crossLinks = <LifeArea>[];
  if (perspective == Perspective.tensions) {
    final pair = tensionPairOf(l, area);
    if (pair != null) tensions.add(TensionRef(pair, TensionPole.both));
    for (final (target, keys) in _areaKeywords) {
      if (target != area && any(l, keys)) crossLinks.add(target);
    }
  }

  // Richtung.
  DirectionTag? direction;
  if (perspective == Perspective.direction) {
    if (any(l, ['beobacht', 'nichts verändern'])) {
      direction = DirectionTag.observe;
    } else if (any(l, [
      'stabilis',
      'gleich',
      'beibehalten',
      'bewahren',
      'respektieren',
      'akzeptieren',
      'annehmen',
    ])) {
      direction = DirectionTag.stabilize;
    } else if (contentUncertain || any(l, ['klarheit über', 'herausfinden'])) {
      direction = DirectionTag.open;
    } else {
      direction = DirectionTag.change;
    }
  }

  final resource =
      perspective == Perspective.resources &&
      !contentUncertain &&
      !any(l, ['wenig', 'keine', 'kaum']);

  final crossCutting = <CrossCutting>[
    if (any(l, ['zeit', 'energie'])) CrossCutting.energy,
    if (any(l, [
      'gemeinschaft',
      'engagement',
      'community',
      'verein',
      'ehrenamt',
      'nachbarschaft',
    ]))
      CrossCutting.community,
  ];

  LifeSituationType? lifeSituation;
  if (perspective == Perspective.situation) {
    if (any(l, ['pflegend', 'pflege von', 'pflegeaufgaben'])) {
      lifeSituation = LifeSituationType.care;
    } else if (any(l, ['ruhestand'])) {
      lifeSituation = LifeSituationType.retirement;
    } else if (any(l, ['trennung', 'scheidung'])) {
      lifeSituation = LifeSituationType.separation;
    } else if (any(l, ['trauer', 'verlust'])) {
      lifeSituation = LifeSituationType.grief;
    } else if (any(l, ['elternschaft', 'eltern geworden', 'schwanger'])) {
      lifeSituation = LifeSituationType.parenthood;
    } else if (any(l, ['neuorientierung', 'berufswechsel'])) {
      lifeSituation = LifeSituationType.careerChange;
    }
  }

  return AnswerOption(
    id: id,
    label: label,
    meta: meta,
    needs: needs,
    values: values,
    tensions: tensions,
    crossLinks: crossLinks,
    burden: burden,
    protection: protection,
    direction: direction,
    resource: resource,
    lifeSituation: lifeSituation,
    crossCutting: crossCutting,
    contentUncertain: contentUncertain,
  );
}

/// Spannungspaar einer Option der Perspektive Spannungen, falls die Option
/// die Spannung selbst formuliert (RM §9).
TensionPair? tensionPairOf(String l, LifeArea area) {
  if (any(l, ['gibt mir', 'stärkt']) && !l.contains('aber')) return null;
  if (any(l, ['werten', 'werte'])) return TensionPair.valuesDemands;
  if (any(l, ['sparen']) && any(l, ['erholung', 'freude', 'genuss'])) {
    return TensionPair.securityEnjoyment;
  }
  if (any(l, ['unabhängig']) && any(l, ['angewiesen'])) {
    return TensionPair.independenceSupport;
  }
  if (any(l, ['entwickeln', 'entwicklung']) && any(l, ['zeit'])) {
    return TensionPair.growthTime;
  }
  if (any(l, ['nähe']) && any(l, ['autonomie', 'raum', 'freiraum'])) {
    return TensionPair.closenessAutonomy;
  }
  if (any(l, ['produktiv', 'leistung'])) return TensionPair.achievementRest;
  if (any(l, ['struktur']) && any(l, ['spontan'])) {
    return TensionPair.structureSpontaneity;
  }
  if (any(l, ['sicherheit']) && any(l, ['freiheit'])) {
    return TensionPair.securityFreedom;
  }
  if (any(l, ['verantwortung']) && any(l, ['für andere'])) {
    return TensionPair.responsibilitySelfCare;
  }
  if (area == LifeArea.work &&
      any(l, ['familie', 'freundschaften', 'freizeit', 'erholung'])) {
    return TensionPair.workPrivate;
  }
  return null;
}

/// Allgemeines Vertiefungsmuster (RM 7.1) für eine Option, wenn ihre
/// Merkmale den Auslöser erfüllen. Bewusst sparsam: nur eindeutige
/// Auslöser (Plan §4.1).
String? genericPathFor(AnswerOption o, Perspective perspective) {
  if (o.isOther) return null;
  final l = o.label.toLowerCase();
  switch (perspective) {
    case Perspective.situation:
      return o.contentUncertain ? 'dp.generic.situation_change' : null;
    case Perspective.experience:
      return l == 'ambivalent' ? 'dp.generic.experience_ambivalent' : null;
    case Perspective.tensions:
      final isTension =
          o.tensions.isNotEmpty ||
          (o.burden != BurdenTag.none) ||
          l.contains('aber') ||
          any(l, [
            'begrenz',
            'schränkt',
            'einschränkt',
            'vernachlässig',
            'verändert meine',
            'kollidier',
            'wirkt sich',
          ]);
      return isTension ? 'dp.generic.tensions' : null;
    case Perspective.direction:
      return o.direction == DirectionTag.change
          ? 'dp.generic.direction_change'
          : null;
    default:
      return null;
  }
}

AnswerOption withPath(AnswerOption o, String pathId) =>
    AnswerOption.fromJson({...o.toJson(), 'deepening_path': pathId});

/// Auswahl, die in einer Pfadfrage eingebettet ist, z. B. „Was belastet
/// dich am stärksten: Arbeitsmenge, Zeitdruck, … oder etwas anderes?“
List<String> embeddedChoices(String question) {
  final colon = question.indexOf(': ');
  if (colon < 0 || !question.endsWith('?')) return const [];
  final list = question.substring(colon + 2, question.length - 1);
  final parts = list
      .split(RegExp(r',\s*|\s+oder\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.length < 3) return const [];
  return [
    for (final p in parts)
      p == 'etwas anderes'
          ? 'Etwas anderes'
          : '${p[0].toUpperCase()}${p.substring(1)}',
  ];
}

/// Präzisierungen in Pfaden tragen keine Belastung (RM §6.2). Schutz wird
/// trotzdem konservativ vergeben.
AnswerOption annotatePathChoice({
  required String id,
  required LifeArea area,
  required Perspective perspective,
  required String label,
  required EntryMeta meta,
}) {
  final l = label.toLowerCase();
  if (l.startsWith('etwas anderes')) {
    return AnswerOption(id: id, label: label, meta: meta, isOther: true);
  }
  return AnswerOption(
    id: id,
    label: label,
    meta: meta,
    protection: any(l, _signalKeys)
        ? ProtectionTag.signal
        : any(l, _sensitiveKeys)
        ? ProtectionTag.sensitive
        : ProtectionTag.none,
    frequency: any(l, ['oft', 'häufig'])
        ? FrequencyTag.often
        : any(l, ['immer', 'dauerhaft', 'ständig'])
        ? FrequencyTag.permanent
        : any(l, ['selten'])
        ? FrequencyTag.rare
        : null,
  );
}

List<QuestionFocus> focusFor(String question) {
  final l = question.toLowerCase();
  return [
    if (any(l, [
      'verändert',
      'verändern',
      'veränderungen',
      'steht an',
      'stehen an',
    ]))
      QuestionFocus.change,
    if (any(l, ['energie'])) QuestionFocus.energy,
    if (any(l, ['unterstützung', 'hilft', 'geholfen'])) QuestionFocus.support,
    if (any(l, ['gelingt', 'fähigkeiten', 'kannst', 'stärken']))
      QuestionFocus.strengths,
    if (any(l, ['kleiner', 'nächster schritt', 'nächste schritt']))
      QuestionFocus.smallStep,
    if (any(l, ['gleichbleiben', 'bleiben', 'unverändert'])) QuestionFocus.keep,
  ];
}

CrossLinkHint? parseCrossLink(String line, String reference) {
  final match = RegExp(r'^(.+?)\s*->\s*(.+?):\s*(.+)$').firstMatch(line);
  if (match == null) return null;
  return CrossLinkHint(
    from: areaByName(match.group(1)!),
    to: areaByName(match.group(2)!),
    topics: match.group(3)!.trim(),
    source: 'TXT $reference',
  );
}

LifeArea areaByName(String name) {
  final n = name.toLowerCase().trim();
  const names = {
    'arbeit': LifeArea.work,
    'finanzen': LifeArea.finances,
    'gesundheit': LifeArea.health,
    'liebe': LifeArea.love,
    'partnerschaft': LifeArea.love,
    'familie': LifeArea.family,
    'freundschaften': LifeArea.family,
    'wohnen': LifeArea.home,
    'freizeit': LifeArea.leisure,
    'entwicklung': LifeArea.growth,
    'persönliche entwicklung': LifeArea.growth,
    'sinn': LifeArea.meaning,
    'alltag': LifeArea.everyday,
  };
  for (final entry in names.entries) {
    if (n.startsWith(entry.key)) return entry.value;
  }
  throw FormatException('Unbekannter Bereichsname: $name');
}

PossibilityDirection? ideaDirection(String text) {
  final l = text.toLowerCase();
  if (any(l, [
    'beobacht',
    'notieren',
    'notiere',
    'dokumentieren',
    'aufschreiben',
  ])) {
    return PossibilityDirection.m7Keep;
  }
  if (any(l, [
    'streichen',
    'verschieben',
    'delegieren',
    'priorisieren',
    'weglassen',
    'reduzieren',
    'loslassen',
  ])) {
    return PossibilityDirection.m3Reduce;
  }
  if (any(l, [
    'bitten',
    'beratung',
    'beratungsstelle',
    'termin',
    'sprechen',
    'unterstützung',
    'coaching',
  ])) {
    return PossibilityDirection.m4Support;
  }
  if (any(l, ['wechsel', 'umzug', 'vorbereiten'])) {
    return PossibilityDirection.m6Prepare;
  }
  if (any(l, ['grenze', 'vereinbar', 'raum neu'])) {
    return PossibilityDirection.m2Frame;
  }
  if (any(l, [
    'information',
    'recherch',
    'ausprobieren',
    'erkunden',
    'kennenlernen',
  ])) {
    return PossibilityDirection.m5Explore;
  }
  return null;
}

/// Perspektive einer Pfadfrage: Standard ist die Perspektive der Zelle.
/// Fragen, die eindeutig nach Hilfreichem oder einem nächsten Schritt
/// fragen, gehören zu Ressourcen bzw. Wünsche & Richtung (NF 16.3:
/// „Was hat dir früher geholfen?“ → „Ressourcen offen gelassen“).
Perspective pathQuestionPerspective(String text, Perspective cell) {
  final focus = focusFor(text);
  if (focus.contains(QuestionFocus.smallStep)) return Perspective.direction;
  final l = text.toLowerCase();
  if (any(l, ['geholfen', 'hilft dir', 'hilfreich'])) {
    return Perspective.resources;
  }
  return cell;
}
