// Grundvokabular des Reflexionsmodells.
//
// Reines Dart (keine Flutter-Imports). Jeder Wert hat einen stabilen
// `code`, der im Katalog (JSON) und in der Persistenz verwendet wird.
// Codes werden nie umbenannt oder wiederverwendet.
//
// Quellen: MASTER_SPEC.md §6, docs/methodik/REFLEXIONSMODELL.md §2–§9,
// docs/methodik/NUTZERFUEHRUNG.md §5, §8, §9.

/// Gemeinsame Schnittstelle für alle Vokabular-Enums.
abstract interface class Coded {
  String get code;
}

T _byCode<T extends Coded>(List<T> values, String code, String typeName) {
  for (final value in values) {
    if (value.code == code) return value;
  }
  throw FormatException('Unbekannter $typeName-Code: "$code"');
}

/// Die zehn Lebensbereiche (MASTER_SPEC.md §6.1, RM §2.1).
enum LifeArea implements Coded {
  work('work', 1, 'Arbeit & Beruf'),
  finances('finances', 2, 'Finanzen & Sicherheit'),
  health('health', 3, 'Gesundheit & Wohlbefinden'),
  love('love', 4, 'Liebe & Partnerschaft'),
  family('family', 5, 'Familie & Freundschaften'),
  home('home', 6, 'Wohnen & Lebensumfeld'),
  leisure('leisure', 7, 'Freizeit & Erleben'),
  growth('growth', 8, 'Persönliche Entwicklung'),
  meaning('meaning', 9, 'Sinn & innere Ausrichtung'),
  everyday('everyday', 10, 'Alltag & Lebensgestaltung');

  const LifeArea(this.code, this.number, this.label);

  @override
  final String code;

  /// Nummer laut Methodik (1–10).
  final int number;
  final String label;

  static LifeArea fromCode(String code) =>
      _byCode(LifeArea.values, code, 'LifeArea');
}

/// Die sieben Perspektiven (MASTER_SPEC.md §6.2, RM §3).
enum Perspective implements Coded {
  situation('situation', 1, 'Situation'),
  experience('experience', 2, 'Erleben'),
  needs('needs', 3, 'Bedürfnisse'),
  valuesMotives('values', 4, 'Werte & Motive'),
  resources('resources', 5, 'Ressourcen & Möglichkeiten'),
  tensions('tensions', 6, 'Spannungen & Zusammenhänge'),
  direction('direction', 7, 'Wünsche & Richtung');

  const Perspective(this.code, this.number, this.label);

  @override
  final String code;
  final int number;
  final String label;

  static Perspective fromCode(String code) =>
      _byCode(Perspective.values, code, 'Perspective');
}

/// Anliegen im offenen Einstieg (NF §5.4). A7/A8 sind bis zur Klärung
/// von O5 deaktiviert.
enum Concern implements Coded {
  a1Orientation('a1', 'Orientierung', enabled: true),
  a2Overwhelmed('a2', 'Ich bin überfordert', enabled: true),
  a3TurningPoint('a3', 'Wendepunkt oder Entscheidung', enabled: true),
  a4SelfKnowledge('a4', 'Mich selbst besser kennen', enabled: true),
  a5Connections('a5', 'Zusammenhänge verstehen', enabled: true),
  a6Change('a6', 'Ich will etwas ändern, weiß aber nicht wie', enabled: true),
  a7Possibilities('a7', 'Möglichkeiten entdecken', enabled: false),
  a8Review('a8', 'Rückblick', enabled: false);

  const Concern(this.code, this.label, {required this.enabled});

  @override
  final String code;
  final String label;

  /// Offener Punkt O5: A7/A8 bleiben ausgeblendet.
  final bool enabled;

  static Concern fromCode(String code) =>
      _byCode(Concern.values, code, 'Concern');
}

/// Bedürfniskategorien (RM §6.3). Keine wissenschaftliche Taxonomie.
enum NeedCategory implements Coded {
  autonomy('autonomy', 'Autonomie und Selbstbestimmung'),
  competence('competence', 'Kompetenz, Wirksamkeit und Entwicklung'),
  connectedness('connectedness', 'Verbundenheit, Zugehörigkeit und Nähe'),
  security('security', 'Sicherheit, Stabilität und Vorhersehbarkeit'),
  rest('rest', 'Ruhe, Erholung und Regeneration'),
  recognition('recognition', 'Anerkennung, Wertschätzung und Respekt'),
  meaning('meaning', 'Sinn, Bedeutung und Richtung'),
  freedom('freedom', 'Freiheit, Spielraum und Abwechslung'),
  support('support', 'Unterstützung, Hilfe und Verlässlichkeit'),
  health('health', 'Gesundheit, Energie und körperliches Wohlbefinden'),
  structure('structure', 'Struktur, Klarheit und Übersicht'),
  joy('joy', 'Freude, Neugier und Genuss');

  const NeedCategory(this.code, this.label);

  @override
  final String code;
  final String label;

  static NeedCategory fromCode(String code) =>
      _byCode(NeedCategory.values, code, 'NeedCategory');
}

/// Wertekategorien (RM §6.4). Nur für interne Mustererkennung, nie als
/// Werteprofil angezeigt.
enum ValueCategory implements Coded {
  freedom('freedom', 'Freiheit, Selbstbestimmung, Unabhängigkeit'),
  stimulation('stimulation', 'Abwechslung, Neues, Abenteuer'),
  enjoyment('enjoyment', 'Freude, Genuss, Leichtigkeit'),
  achievement('achievement', 'Leistung, Erfolg, Können'),
  influence('influence', 'Einfluss, Verantwortung, Status'),
  security('security', 'Sicherheit, Stabilität, Geborgenheit'),
  reliability('reliability', 'Verlässlichkeit, Pflicht, Verbindlichkeit'),
  tradition('tradition', 'Tradition, Zugehörigkeit, Kontinuität'),
  care('care', 'Fürsorge, Verbundenheit, Treue'),
  fairness('fairness', 'Fairness, Gerechtigkeit, Nachhaltigkeit'),
  meaning('meaning', 'Sinn, Bedeutung, Beitrag'),
  growth('growth', 'Wachstum, Lernen, Entwicklung'),
  calm('calm', 'Ruhe, Ausgeglichenheit, Gelassenheit'),
  authenticity('authenticity', 'Authentizität, Integrität, Ehrlichkeit'),
  beauty('beauty', 'Schönheit, Kreativität, Selbstausdruck');

  const ValueCategory(this.code, this.label);

  @override
  final String code;
  final String label;

  static ValueCategory fromCode(String code) =>
      _byCode(ValueCategory.values, code, 'ValueCategory');
}

/// Spannungspaare (RM §9).
enum TensionPair implements Coded {
  securityFreedom(
    'security_freedom',
    'Sicherheit, Stabilität',
    'Freiheit, Selbstbestimmung',
  ),
  closenessAutonomy(
    'closeness_autonomy',
    'Nähe, Verbundenheit',
    'Autonomie, eigener Raum',
  ),
  securityEnjoyment(
    'security_enjoyment',
    'Sparen, Absicherung',
    'Genuss, Lebensqualität',
  ),
  achievementRest(
    'achievement_rest',
    'Leistung, Produktivität',
    'Ruhe, Erholung',
  ),
  responsibilitySelfCare(
    'responsibility_selfcare',
    'Verantwortung für andere',
    'eigene Bedürfnisse, Selbstfürsorge',
  ),
  structureSpontaneity(
    'structure_spontaneity',
    'Struktur, Verlässlichkeit',
    'Freiheit, Spontaneität',
  ),
  workPrivate('work_private', 'Arbeit', 'Familie, Freizeit, Erholung'),
  growthTime('growth_time', 'Entwicklung, Wachstum', 'Zeit, Alltag'),
  valuesDemands('values_demands', 'eigene Werte', 'äußere Anforderungen'),
  independenceSupport(
    'independence_support',
    'Unabhängigkeit',
    'Angewiesensein auf Unterstützung',
  );

  const TensionPair(this.code, this.poleA, this.poleB);

  @override
  final String code;
  final String poleA;
  final String poleB;

  static TensionPair fromCode(String code) =>
      _byCode(TensionPair.values, code, 'TensionPair');
}

/// Pol einer Spannung. `both`: Die Option formuliert die Spannung selbst
/// (z. B. „Ich möchte sparen, brauche aber auch Erholung“).
enum TensionPole implements Coded {
  a('a'),
  b('b'),
  both('both');

  const TensionPole(this.code);

  @override
  final String code;

  static TensionPole fromCode(String code) =>
      _byCode(TensionPole.values, code, 'TensionPole');
}

/// Belastungsmerkmal einer Option (RM §6.2). Einzige Quelle für
/// Belastungssignale in Free.
enum BurdenTag implements Coded {
  none('none'),
  noticeable('noticeable'),
  high('high');

  const BurdenTag(this.code);

  @override
  final String code;

  static BurdenTag fromCode(String code) =>
      _byCode(BurdenTag.values, code, 'BurdenTag');
}

/// Schutzmerkmal einer Option (RM §6.2, §8). Eigene Achse, unabhängig
/// von der Belastung.
enum ProtectionTag implements Coded {
  none('none'),
  sensitive('sensitive'),
  signal('signal');

  const ProtectionTag(this.code);

  @override
  final String code;

  static ProtectionTag fromCode(String code) =>
      _byCode(ProtectionTag.values, code, 'ProtectionTag');
}

/// Richtung einer Option der Perspektive Wünsche & Richtung (RM §6.2).
enum DirectionTag implements Coded {
  change('change'),
  stabilize('stabilize'),
  observe('observe'),
  open('open');

  const DirectionTag(this.code);

  @override
  final String code;

  static DirectionTag fromCode(String code) =>
      _byCode(DirectionTag.values, code, 'DirectionTag');
}

/// Häufigkeits- und Daueraussagen. Erzeugen und erhöhen keine Belastung.
enum FrequencyTag implements Coded {
  rare('rare'),
  often('often'),
  permanent('permanent');

  const FrequencyTag(this.code);

  @override
  final String code;

  static FrequencyTag fromCode(String code) =>
      _byCode(FrequencyTag.values, code, 'FrequencyTag');
}

/// Querschnittsthemen (RM §2.2).
enum CrossCutting implements Coded {
  community('community'),
  energy('energy');

  const CrossCutting(this.code);

  @override
  final String code;

  static CrossCutting fromCode(String code) =>
      _byCode(CrossCutting.values, code, 'CrossCutting');
}

/// Bereichsübergreifende Lebenssituationen (RM §4). Weitere sind offen
/// (O10).
enum LifeSituationType implements Coded {
  parenthood('parenthood', 'Elternschaft'),
  care('care', 'Pflege von Angehörigen'),
  separation('separation', 'Trennung oder Scheidung'),
  grief('grief', 'Trauer oder Verlust'),
  retirement('retirement', 'Ruhestand oder Übergang'),
  careerChange('career_change', 'Berufliche Neuorientierung');

  const LifeSituationType(this.code, this.label);

  @override
  final String code;
  final String label;

  static LifeSituationType fromCode(String code) =>
      _byCode(LifeSituationType.values, code, 'LifeSituationType');
}

/// Richtungen für Möglichkeiten (MOEGLICHKEITEN.md §3.1).
enum PossibilityDirection implements Coded {
  m1Adjust('m1', 'Im Bestehenden anpassen'),
  m2Frame('m2', 'Rahmen verändern'),
  m3Reduce('m3', 'Weglassen, reduzieren, loslassen'),
  m4Support('m4', 'Unterstützung einbeziehen'),
  m5Explore('m5', 'Neues erkunden'),
  m6Prepare('m6', 'Größere Veränderung vorbereiten'),
  m7Keep('m7', 'Beibehalten, beobachten, annehmen');

  const PossibilityDirection(this.code, this.label);

  @override
  final String code;
  final String label;

  static PossibilityDirection fromCode(String code) =>
      _byCode(PossibilityDirection.values, code, 'PossibilityDirection');
}

/// Eignung einer Kernfrage für einen Kontext (Plan §4.5).
enum QuestionFocus implements Coded {
  /// Veränderungen, Übergänge, was ansteht.
  change('change'),

  /// Energiequellen und -räuber, Zeit und Energie.
  energy('energy'),

  /// Unterstützung, was hilft.
  support('support'),

  /// Stärken, was gelingt.
  strengths('strengths'),

  /// Ein kleiner nächster Schritt.
  smallStep('small_step'),

  /// Was bleiben soll.
  keep('keep');

  const QuestionFocus(this.code);

  @override
  final String code;

  static QuestionFocus fromCode(String code) =>
      _byCode(QuestionFocus.values, code, 'QuestionFocus');
}

/// Häufig betroffene Bereiche je Lebenssituation (RM §4, Tabelle).
/// Sie werden nur **vorgeschlagen**, nie ausgewählt (NF §5.5).
const Map<LifeSituationType, List<LifeArea>> lifeSituationAreas = {
  LifeSituationType.parenthood: [
    LifeArea.family,
    LifeArea.love,
    LifeArea.work,
    LifeArea.everyday,
    LifeArea.health,
    LifeArea.finances,
  ],
  LifeSituationType.care: [
    LifeArea.family,
    LifeArea.work,
    LifeArea.health,
    LifeArea.finances,
    LifeArea.everyday,
    LifeArea.meaning,
  ],
  LifeSituationType.separation: [
    LifeArea.love,
    LifeArea.family,
    LifeArea.home,
    LifeArea.finances,
    LifeArea.health,
    LifeArea.meaning,
  ],
  LifeSituationType.grief: [
    LifeArea.meaning,
    LifeArea.family,
    LifeArea.health,
    LifeArea.everyday,
    LifeArea.love,
  ],
  LifeSituationType.retirement: [
    LifeArea.work,
    LifeArea.meaning,
    LifeArea.leisure,
    LifeArea.family,
    LifeArea.health,
    LifeArea.finances,
  ],
  LifeSituationType.careerChange: [
    LifeArea.work,
    LifeArea.finances,
    LifeArea.growth,
    LifeArea.meaning,
    LifeArea.family,
  ],
};
