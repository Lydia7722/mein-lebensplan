// Katalog-Anreicherung K1–K5 (PO-Auftrag 2026-11-29). Alle Einträge
// `provisional`, Quelle „PO-Auftrag 2026-11-29“, fachlich zu prüfen (FP1).
//
// K1  weitere Kernfragen mit 4–8 Optionen plus „Etwas anderes …“. „Ich weiß
//     es noch nicht“ ist bei jeder Frage als ständiges Bedienelement
//     vorhanden (NF R1) und wird deshalb nicht als Option doppelt angelegt.
// K2  Grundbedürfnisse Selbstbestimmung, Wirksamkeit/Können, Verbundenheit
//     in jeder Bedürfnisfrage mit Optionen.
// K3  je Bereich mindestens 4 Optionen mit Querverbindung.
// K4  Bereiche 4–10: mindestens 2 Spannungspaare, beide Pole wählbar.
// K5  je Bereich mindestens 12 Ideen über M1–M7, mindestens ein Drittel
//     kostenlos oder niedrigschwellig; Beibehalten und Loslassen gleich
//     gewichtet; keine Imperative.
//
// IDs: neue Optionen einer Frage q.<a>.<p>.<r> heißen o.<a>.<p>.q<r>.<nn>;
// Ergänzungen der ersten Kernfrage werden an deren Optionsliste angehängt.

import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

const source = 'NEU (PO-Auftrag 2026-11-29)';
const other = 'Etwas anderes …';

/// Eine ergänzte Option. Nicht gesetzte Merkmale ergeben sich aus den
/// Regeln (rules.annotate) der Perspektive.
final class O {
  const O(
    this.label, {
    this.needs,
    this.values,
    this.tensions,
    this.cross,
    this.direction,
    this.k = 'K1',
  });

  final String label;
  final List<NeedCategory>? needs;
  final List<ValueCategory>? values;
  final List<TensionRef>? tensions;
  final List<LifeArea>? cross;
  final DirectionTag? direction;

  /// Anforderung des PO-Auftrags, aus der die Option stammt.
  final String k;
}

// Kurzformen ---------------------------------------------------------------

O n(String l, List<NeedCategory> needs, {String k = 'K1'}) =>
    O(l, needs: needs, k: k);
O v(String l, List<ValueCategory> values) => O(l, values: values);
O d(String l, DirectionTag dir) => O(l, direction: dir);
O x(String l, List<LifeArea> cross) => O(l, cross: cross, k: 'K3');
O pa(String l, TensionPair p, {List<LifeArea>? cross}) =>
    O(l, tensions: [TensionRef(p, TensionPole.a)], cross: cross, k: 'K4');
O pb(String l, TensionPair p, {List<LifeArea>? cross}) =>
    O(l, tensions: [TensionRef(p, TensionPole.b)], cross: cross, k: 'K4');
O p(String l) => O(l);

const _aut = NeedCategory.autonomy;
const _com = NeedCategory.competence;
const _con = NeedCategory.connectedness;
const _sec = NeedCategory.security;
const _rest = NeedCategory.rest;
const _rec = NeedCategory.recognition;
const _mea = NeedCategory.meaning;
const _fre = NeedCategory.freedom;
const _sup = NeedCategory.support;
const _hea = NeedCategory.health;
const _str = NeedCategory.structure;
const _joy = NeedCategory.joy;

const _change = DirectionTag.change;
const _stab = DirectionTag.stabilize;
const _obs = DirectionTag.observe;
const _open = DirectionTag.open;

const _ca = TensionPair.closenessAutonomy;
const _rs = TensionPair.responsibilitySelfCare;
const _sf = TensionPair.securityFreedom;
const _se = TensionPair.securityEnjoyment;
const _ar = TensionPair.achievementRest;
const _ss = TensionPair.structureSpontaneity;
const _gt = TensionPair.growthTime;
const _vd = TensionPair.valuesDemands;
const _is = TensionPair.independenceSupport;

const _work = LifeArea.work;
const _fin = LifeArea.finances;
const _health = LifeArea.health;
const _love = LifeArea.love;
const _family = LifeArea.family;
const _home = LifeArea.home;
const _leisure = LifeArea.leisure;
const _growth = LifeArea.growth;
const _meaning = LifeArea.meaning;
const _every = LifeArea.everyday;

// Wiederkehrende Listen -----------------------------------------------------

/// „Welche Unterstützung fehlt dir?“ – je Bereich mit passendem Wortlaut.
List<O> missingSupport(String practical, String exchange) => [
  n('Jemand, der einfach zuhört', [_con, _sup], k: 'K2'),
  n(practical, [_sup]),
  n(exchange, [_con], k: 'K2'),
  n('Mehr Mitsprache bei dem, was mich betrifft', [_aut], k: 'K2'),
  n('Wissen oder Übung, um es selbst zu können', [_com], k: 'K2'),
  n('Verlässliche Absprachen', [_sec, _str]),
  n('Gerade fehlt mir nichts Bestimmtes', const []),
];

/// „Was wäre ein kleiner, realistischer nächster Schritt?“
List<O> smallStep(String concrete) => [
  d(concrete, _change),
  d('Mit jemandem darüber sprechen', _change),
  d('Mir etwas Zeit zum Nachdenken nehmen', _open),
  d('Eine Information einholen', _open),
  d('Etwas weglassen, das mich Kraft kostet', _change),
  d('Erst einmal beobachten, wie es weitergeht', _obs),
];

/// „Was soll erhalten bleiben?“
List<O> keep(List<String> specific) => [
  for (final s in specific) d(s, _stab),
  d('Das, was mir gerade Halt gibt', _stab),
  d('Meine bisherigen Gewohnheiten, die mir guttun', _stab),
];

// K1: zweite und weitere Kernfragen je Zelle -------------------------------

final Map<String, List<O>> coreQuestionOptions = {
  // ---------------------------------------------------------------- Arbeit
  'q.work.situation.2': [
    p('Zu viele Aufgaben in zu wenig Zeit'),
    p('Unklare Erwartungen'),
    p('Das Miteinander im Team'),
    p('Die Frage, ob die Arbeit noch zu mir passt'),
    p('Geld und Absicherung durch die Arbeit'),
    p('Eine anstehende Veränderung'),
    p('Fehlende Tagesstruktur'),
  ],
  'q.work.experience.2': [
    p('Motiviert'),
    p('Gelassen'),
    p('Gestresst'),
    p('Gelangweilt'),
    p('Unter Druck'),
    p('Stolz'),
    p('Unsicher'),
  ],
  'q.work.needs.2': [
    n('Mehr Einfluss darauf, wie ich arbeite', [_aut], k: 'K2'),
    n('Aufgaben, die ich gut kann und bei denen ich wachse', [_com], k: 'K2'),
    n('Kolleginnen und Kollegen, mit denen ich mich verbunden fühle', [
      _con,
    ], k: 'K2'),
    n('Planbare Arbeitszeiten', [_str, _sec]),
    n('Echte Pausen', [_rest]),
    n('Anerkennung für das, was ich leiste', [_rec]),
    n('Das Gefühl, dass meine Arbeit sinnvoll ist', [_mea]),
  ],
  'q.work.needs.3': missingSupport(
    'Hilfe bei der Verteilung von Aufgaben',
    'Austausch mit Menschen in ähnlicher Lage',
  ),
  'q.work.values.3': [
    v('Etwas können und besser werden', [ValueCategory.growth]),
    v('Für mich und andere sorgen', [ValueCategory.care]),
    v('Etwas bewegen', [ValueCategory.influence]),
    v('Sicherheit für mich und meine Familie', [ValueCategory.security]),
    v('Etwas Sinnvolles beitragen', [ValueCategory.meaning]),
    v('Unabhängig sein', [ValueCategory.freedom]),
    v('Freude an der Sache selbst', [ValueCategory.enjoyment]),
  ],
  'q.work.resources.2': [
    p('Ich bin zuverlässig'),
    p('Ich arbeite mich gut in Neues ein'),
    p('Ich komme gut mit Menschen aus'),
    p('Ich behalte den Überblick'),
    p('Ich habe Fachwissen, auf das andere zählen'),
    p('Ich finde Lösungen, wenn es schwierig wird'),
  ],
  'q.work.tensions.2': [
    pa('Ich will viel schaffen', _ar),
    pb('Ich brauche dringend Erholung', _ar),
    pa('Was mir wichtig ist, kommt zu kurz', _vd),
    pb('Die Anforderungen geben den Takt vor', _vd),
    x('Die Arbeit nimmt mir Zeit für Familie oder Freunde', [_family]),
    x('Die Arbeit wirkt sich auf meine Gesundheit aus', [_health]),
  ],
  'q.work.direction.2': smallStep('Eine Aufgabe abgeben oder verschieben'),
  'q.work.direction.4': keep([
    'Die Menschen, mit denen ich gern arbeite',
    'Aufgaben, die mir Freude machen',
  ]),

  // -------------------------------------------------------------- Finanzen
  'q.finances.situation.2': [
    p('Laufende Ausgaben im Blick behalten'),
    p('Vorsorge für später'),
    p('Größere Anschaffungen'),
    p('Abhängigkeit von anderen beim Geld'),
    p('Gespräche über Geld in der Familie oder Partnerschaft'),
    p('Wie viel Genuss ich mir erlauben kann'),
  ],
  'q.finances.experience.2': [
    p('Gelassen'),
    p('Angespannt'),
    p('Unsicher'),
    p('Zufrieden'),
    p('Gereizt'),
    p('Ich denke lieber nicht darüber nach'),
  ],
  'q.finances.needs.2': [
    n('Selbst über mein Geld entscheiden können', [_aut], k: 'K2'),
    n('Mich mit Geldfragen besser auskennen', [_com], k: 'K2'),
    n('Offen mit nahestehenden Menschen über Geld reden können', [
      _con,
    ], k: 'K2'),
    n('Eine Rücklage für Unvorhergesehenes', [_sec]),
    n('Mehr Übersicht', [_str]),
    n('Etwas Spielraum für Schönes', [_joy, _fre]),
  ],
  'q.finances.needs.3': missingSupport(
    'Jemand, der mit mir die Unterlagen durchgeht',
    'Menschen, mit denen ich ohne Scheu über Geld sprechen kann',
  ),
  'q.finances.values.2': [
    v('Sicherheit für mich und andere', [ValueCategory.security]),
    v('Unabhängigkeit', [ValueCategory.freedom]),
    v('Schöne Erlebnisse', [ValueCategory.enjoyment]),
    v('Anderen etwas geben können', [ValueCategory.care]),
    v('Lernen und mich weiterentwickeln', [ValueCategory.growth]),
    v('Ein ruhiges, sorgenfreies Leben', [ValueCategory.calm]),
  ],
  'q.finances.resources.2': [
    p('Ich habe meine Ausgaben eingeschränkt'),
    p('Ich habe mir Hilfe geholt'),
    p('Ich habe einen Überblick erstellt'),
    p('Menschen in meinem Umfeld haben mich unterstützt'),
    p('Ich habe eine Beratungsstelle genutzt'),
    p('Ich hatte so eine Lage noch nicht'),
  ],
  'q.finances.tensions.2': [
    pa('Ich möchte vor allem absichern und sparen', _se),
    pb('Ich möchte das Leben auch genießen', _se),
    pa('Mir ist eine feste, sichere Grundlage wichtig', _sf),
    pb('Ich möchte flexibel und frei entscheiden', _sf),
    x('Geldsorgen belasten meine Beziehung', [_love]),
    x('Geld begrenzt, was ich in der Freizeit machen kann', [_leisure]),
  ],
  'q.finances.direction.2': smallStep('Eine Woche lang Ausgaben notieren'),
  'q.finances.direction.4': keep([
    'Meine Art, sparsam zu sein',
    'Kleine Dinge, die ich mir gönne',
  ]),

  // ------------------------------------------------------------ Gesundheit
  'q.health.situation.2': [
    p('Zu wenig Schlaf'),
    p('Wenig Bewegung'),
    p('Wie ich mich ernähre'),
    p('Beschwerden, die nicht weggehen'),
    p('Mein seelisches Befinden'),
    p('Zu wenig Zeit für mich'),
  ],
  'q.health.experience.2': [
    p('Müde'),
    p('Angespannt'),
    p('Kraftvoll'),
    p('Unruhig'),
    p('Ausgeglichen'),
    p('Gereizt'),
  ],
  'q.health.needs.2': [
    n('Selbst bestimmen, was meinem Körper guttut', [_aut], k: 'K2'),
    n('Spüren, dass ich etwas für mich bewirken kann', [_com], k: 'K2'),
    n('Menschen, mit denen ich mich gemeinsam bewege oder erhole', [
      _con,
    ], k: 'K2'),
    n('Mehr Schlaf und Ruhe', [_rest]),
    n('Einen verlässlichen Tagesrhythmus', [_str]),
    n('Mehr Bewegung, die Freude macht', [_hea, _joy]),
  ],
  'q.health.needs.3': missingSupport(
    'Ärztliche oder therapeutische Begleitung',
    'Menschen, die verstehen, wie es mir geht',
  ),
  'q.health.values.3': [
    v('Achtsam mit mir umgehen', [ValueCategory.care]),
    v('Leistungsfähig bleiben', [ValueCategory.achievement]),
    v('Mich frei bewegen können', [ValueCategory.freedom]),
    v('Ruhe und Ausgeglichenheit', [ValueCategory.calm]),
    v('Genuss ohne schlechtes Gewissen', [ValueCategory.enjoyment]),
    v('Ehrlich zu mir sein, wie es mir geht', [ValueCategory.authenticity]),
  ],
  'q.health.resources.2': [
    p('Ich gehe regelmäßig nach draußen'),
    p('Ich kenne meine Warnsignale'),
    p('Ich habe eine gute ärztliche Begleitung'),
    p('Ich habe feste Schlafzeiten'),
    p('Menschen achten mit mir auf meine Gesundheit'),
    p('Ich kann mich entspannen'),
  ],
  'q.health.tensions.2': [
    p('Zu viel auf einmal'),
    p('Schlechter Schlaf'),
    p('Sorgen, die mich nicht loslassen'),
    p('Bewegung und frische Luft'),
    p('Feste Abläufe'),
    p('Gespräche mit vertrauten Menschen'),
  ],
  'q.health.direction.2': smallStep('Eine kleine Pause am Tag einplanen'),
  'q.health.direction.4': keep([
    'Was mir jetzt schon guttut',
    'Meine Art, mit Beschwerden umzugehen',
  ]),

  // ------------------------------------------------- Liebe & Partnerschaft
  'q.love.situation.2': [
    p('Zu wenig gemeinsame Zeit'),
    p('Wiederkehrende Missverständnisse'),
    p('Der Wunsch nach einer Partnerschaft'),
    p('Wie wir Aufgaben verteilen'),
    p('Nähe und Zärtlichkeit'),
    p('Gemeinsame Pläne für die Zukunft'),
  ],
  'q.love.experience.2': [
    p('Geborgen'),
    p('Verunsichert'),
    p('Dankbar'),
    p('Enttäuscht'),
    p('Verliebt'),
    p('Allein'),
  ],
  'q.love.needs.2': [
    n('Raum für eigene Entscheidungen', [_aut], k: 'K2'),
    n('Merken, dass ich etwas zum Gelingen beitragen kann', [_com], k: 'K2'),
    n('Mich gesehen und verbunden fühlen', [_con], k: 'K2'),
    n('Verlässlichkeit', [_sec]),
    n('Zeit für mich allein', [_fre, _rest]),
    n('Mehr Leichtigkeit miteinander', [_joy]),
  ],
  'q.love.needs.3': missingSupport(
    'Begleitung durch eine Paarberatung',
    'Freunde, mit denen ich offen reden kann',
  ),
  'q.love.values.3': [
    v('Ehrlichkeit', [ValueCategory.authenticity]),
    v('Treue und Fürsorge', [ValueCategory.care]),
    v('Respekt vor Unterschieden', [ValueCategory.fairness]),
    v('Freiraum füreinander', [ValueCategory.freedom]),
    v('Gemeinsam wachsen', [ValueCategory.growth]),
    v('Verlässlichkeit', [ValueCategory.reliability]),
  ],
  'q.love.resources.2': [
    p('Ich kann gut zuhören'),
    p('Ich kann sagen, was ich brauche'),
    p('Ich habe schon schwere Zeiten gemeinsam überstanden'),
    p('Ich kann verzeihen'),
    p('Ich kann gut allein sein'),
    p('Ich bringe Humor mit'),
  ],
  'q.love.tensions.2': [
    x('Die Arbeit lässt wenig Zeit für uns', [_work]),
    x('Geld ist ein Streitpunkt', [_fin]),
    x('Familie oder Kinder brauchen viel Raum', [_family]),
    x('Mein Befinden wirkt sich auf die Beziehung aus', [_health]),
    x('Der Alltag lässt kaum Platz für Zweisamkeit', [_every]),
  ],
  'q.love.direction.2': smallStep('Ein offenes Gespräch anbieten'),
  'q.love.direction.4': keep([
    'Unsere gemeinsamen Rituale',
    'Mein eigener Freiraum',
  ]),

  // ------------------------------------------ Familie & Freundschaften
  'q.family.situation.2': [
    p('Partnerin oder Partner'),
    p('Kinder'),
    p('Eltern oder Geschwister'),
    p('Enge Freundinnen und Freunde'),
    p('Menschen in der Nachbarschaft'),
    p('Gerade niemand Bestimmtes'),
  ],
  'q.family.experience.2': [
    p('Verbunden'),
    p('Erschöpft'),
    p('Dankbar'),
    p('Allein'),
    p('Zerrissen'),
    p('Froh'),
  ],
  'q.family.needs.2': [
    n('Selbst entscheiden, wie viel ich gebe', [_aut], k: 'K2'),
    n('Spüren, dass ich anderen helfen kann', [_com], k: 'K2'),
    n('Menschen, zu denen ich wirklich dazugehöre', [_con], k: 'K2'),
    n('Entlastung bei Pflichten', [_sup, _rest]),
    n('Mehr gemeinsame schöne Zeit', [_joy]),
    n('Klare Absprachen', [_str]),
  ],
  'q.family.needs.3': missingSupport(
    'Hilfe bei Betreuung oder Pflege',
    'Kontakt zu Menschen in ähnlicher Lage',
  ),
  'q.family.values.3': [
    v('Füreinander da sein', [ValueCategory.care]),
    v('Familie und Traditionen pflegen', [ValueCategory.tradition]),
    v('Ehrlich miteinander sein', [ValueCategory.authenticity]),
    v('Fair verteilen, wer was trägt', [ValueCategory.fairness]),
    v('Freiraum für alle', [ValueCategory.freedom]),
    v('Verlässlich sein', [ValueCategory.reliability]),
  ],
  'q.family.resources.2': [
    p('Ich halte Kontakt, auch über Distanz'),
    p('Ich kann um Hilfe bitten'),
    p('Ich kann gut vermitteln'),
    p('Ich bin für andere da'),
    p('Ich kann Grenzen setzen'),
    p('Ich habe schon schwierige Zeiten mit anderen gemeistert'),
  ],
  'q.family.tensions.2': [
    x('Die Arbeit lässt wenig Zeit für Familie und Freunde', [_work]),
    x('Die Wohnsituation macht Treffen schwer', [_home]),
    x('Geld begrenzt gemeinsame Unternehmungen', [_fin]),
    x('Pflegeaufgaben gehen auf meine Gesundheit', [_health]),
    x('Der Alltag frisst die Zeit für Freundschaften', [_every]),
  ],
  'q.family.direction.2': smallStep('Eine Person anrufen, an die ich denke'),
  'q.family.direction.4': keep([
    'Die Menschen, die mir nahestehen',
    'Gemeinsame Gewohnheiten und Feste',
  ]),

  // ------------------------------------------------ Wohnen & Umfeld
  'q.home.situation.2': [
    p('Zu wenig Platz'),
    p('Lärm oder Unruhe'),
    p('Die Wohnkosten'),
    p('Der Weg zur Arbeit oder zu Menschen'),
    p('Die Nachbarschaft'),
    p('Ein möglicher Umzug'),
  ],
  'q.home.experience.2': [
    p('Geborgen'),
    p('Eingeengt'),
    p('Zufrieden'),
    p('Unruhig'),
    p('Fremd'),
    p('Wohl'),
  ],
  'q.home.needs.2': [
    n('Mein Zuhause nach meinen Vorstellungen gestalten', [_aut], k: 'K2'),
    n('Selbst Dinge reparieren oder verbessern können', [_com], k: 'K2'),
    n('Gute Kontakte in der Nachbarschaft', [_con], k: 'K2'),
    n('Einen ruhigen Rückzugsort', [_rest]),
    n('Eine sichere, bezahlbare Wohnung', [_sec]),
    n('Mehr Ordnung', [_str]),
  ],
  'q.home.needs.3': missingSupport(
    'Hilfe beim Ausmisten, Renovieren oder Umziehen',
    'Menschen in der Nähe, die ich kenne',
  ),
  'q.home.values.3': [
    v('Geborgenheit', [ValueCategory.security]),
    v('Schönheit und Gemütlichkeit', [ValueCategory.beauty]),
    v('Ruhe', [ValueCategory.calm]),
    v('Verwurzelung an einem Ort', [ValueCategory.tradition]),
    v('Nachhaltig leben', [ValueCategory.fairness]),
    v('Offenheit für Gäste', [ValueCategory.care]),
  ],
  'q.home.resources.2': [
    p('Hilfsbereite Nachbarn'),
    p('Ein Ort in der Nähe, an dem ich mich erhole'),
    p('Familie oder Freunde, die anpacken'),
    p('Eine Beratung zu Wohnfragen'),
    p('Handwerkliches Geschick'),
    p('Ein Platz, den ich mir schön gemacht habe'),
  ],
  'q.home.tensions.2': [
    pa('Ich brauche einen geschützten Ort für mich', _ca),
    pb('Ich möchte mehr Kontakt und Leben um mich', _ca),
    pa('Ich möchte bleiben, wo ich mich auskenne', _sf),
    pb('Ich möchte offen sein für einen neuen Ort', _sf),
    pa('Ich möchte bei den Wohnkosten sparen', _se),
    pb('Ich möchte mich zu Hause rundum wohlfühlen', _se),
  ],
  'q.home.direction.2': smallStep('Eine Ecke der Wohnung neu ordnen'),
  'q.home.direction.4': keep([
    'Mein vertrautes Umfeld',
    'Die Dinge, an denen ich hänge',
  ]),

  // ------------------------------------------------ Freizeit & Erleben
  'q.leisure.situation.2': [
    p('Zu wenig freie Zeit'),
    p('Keine Idee, was mir Freude macht'),
    p('Freizeit fühlt sich wie eine Pflicht an'),
    p('Zu viel Zeit am Bildschirm'),
    p('Niemand, mit dem ich etwas unternehme'),
    p('Kosten von Freizeitangeboten'),
  ],
  'q.leisure.experience.2': [
    p('Entspannt'),
    p('Rastlos'),
    p('Neugierig'),
    p('Gelangweilt'),
    p('Lebendig'),
    p('Schuldig, wenn ich nichts tue'),
  ],
  'q.leisure.needs.2': [
    n('Freie Zeit, über die ich selbst bestimme', [_aut, _fre], k: 'K2'),
    n('Etwas, in dem ich besser werde', [_com], k: 'K2'),
    n('Gemeinsame Erlebnisse mit anderen', [_con], k: 'K2'),
    n('Zeit zum Nichtstun', [_rest]),
    n('Neues entdecken', [_joy]),
    n('Etwas Sinnvolles in meiner freien Zeit', [_mea]),
  ],
  'q.leisure.needs.3': missingSupport(
    'Jemand, der mir Aufgaben abnimmt, damit Zeit frei wird',
    'Menschen, mit denen ich etwas unternehmen kann',
  ),
  'q.leisure.values.3': [
    v('Freude und Leichtigkeit', [ValueCategory.enjoyment]),
    v('Abenteuer und Neues', [ValueCategory.stimulation]),
    v('Kreativ sein', [ValueCategory.beauty]),
    v('Ruhe und Erholung', [ValueCategory.calm]),
    v('Gemeinschaft', [ValueCategory.care]),
    v('Lernen', [ValueCategory.growth]),
  ],
  'q.leisure.resources.2': [
    p('Ein Hobby, das ich gern mache'),
    p('Orte in der Nähe, die ich mag'),
    p('Menschen, mit denen ich gern Zeit verbringe'),
    p('Kostenlose Angebote in meiner Umgebung'),
    p('Ich kann mich gut selbst beschäftigen'),
    p('Ich bin neugierig'),
  ],
  'q.leisure.tensions.2': [
    pa('Ich möchte meine Zeit sinnvoll nutzen', _ar),
    pb('Ich möchte einfach mal nichts leisten', _ar),
    pa('Ich mag feste Termine für meine Hobbys', _ss),
    pb('Ich möchte spontan entscheiden', _ss),
    pa('Freizeit mit anderen ist mir wichtig', _ca),
    pb('Ich brauche freie Zeit für mich allein', _ca),
  ],
  'q.leisure.direction.2': smallStep(
    'Etwas Kleines für mich in den Kalender eintragen',
  ),
  'q.leisure.direction.4': keep([
    'Meine liebsten Freizeitbeschäftigungen',
    'Zeiten, in denen ich nichts muss',
  ]),

  // --------------------------------------------- Persönliche Entwicklung
  'q.growth.situation.2': [
    p('Wie ich mit mir selbst umgehe'),
    p('Ob ich meine Fähigkeiten nutze'),
    p('Wohin mein Weg führen soll'),
    p('Alte Muster, die ich ablegen möchte'),
    p('Mein Selbstvertrauen'),
    p('Etwas Neues zu lernen'),
  ],
  'q.growth.experience.2': [
    p('Zuversichtlich'),
    p('Ungeduldig'),
    p('Neugierig'),
    p('Verunsichert'),
    p('Stolz'),
    p('Festgefahren'),
  ],
  'q.growth.needs.2': [
    n('Meinen eigenen Weg wählen können', [_aut], k: 'K2'),
    n('Erfahren, dass ich Fortschritte mache', [_com], k: 'K2'),
    n('Menschen, die mich ermutigen', [_con, _sup], k: 'K2'),
    n('Klarheit, was ich will', [_str, _mea]),
    n('Zeit zum Lernen', [_fre]),
    n('Rückmeldung von anderen', [_rec]),
  ],
  'q.growth.needs.3': missingSupport(
    'Ein Kurs, ein Buch oder eine Begleitung',
    'Menschen, die Ähnliches vorhaben',
  ),
  'q.growth.values.3': [
    v('Wachsen und lernen', [ValueCategory.growth]),
    v('Ich selbst sein', [ValueCategory.authenticity]),
    v('Etwas erreichen', [ValueCategory.achievement]),
    v('Freiheit', [ValueCategory.freedom]),
    v('Gelassenheit', [ValueCategory.calm]),
    v('Für andere da sein', [ValueCategory.care]),
  ],
  'q.growth.resources.2': [
    p('Kleine Schritte statt großer Vorsätze'),
    p('Menschen, die an mich geglaubt haben'),
    p('Durchhaltevermögen'),
    p('Neugier'),
    p('Fehler als Teil des Lernens sehen'),
    p('Bücher, Kurse oder Vorbilder'),
  ],
  'q.growth.tensions.2': [
    x('Die Arbeit lässt wenig Raum für Entwicklung', [_work]),
    x('Familie und Pflichten gehen vor', [_family]),
    x('Geld begrenzt Kurse oder Weiterbildung', [_fin]),
    x('Meine Energie reicht gerade nicht', [_health]),
    x('Sinnfragen treiben mich an', [_meaning]),
  ],
  'q.growth.direction.2': smallStep('Eine Sache für eine Woche ausprobieren'),
  'q.growth.direction.4': keep([
    'Was ich schon an mir mag',
    'Mein eigenes Tempo',
  ]),

  // ------------------------------------------------ Sinn & Orientierung
  'q.meaning.situation.2': [
    p('Wofür ich morgens aufstehe'),
    p('Was nach dem Beruf kommt'),
    p('Ob mein Leben zu meinen Werten passt'),
    p('Glaube oder Spiritualität'),
    p('Die Sorge um die Welt'),
    p('Was ich weitergeben möchte'),
  ],
  'q.meaning.experience.2': [
    p('Zuversichtlich'),
    p('Orientierungslos'),
    p('Dankbar'),
    p('Nachdenklich'),
    p('Erfüllt'),
    p('Unruhig'),
  ],
  'q.meaning.needs.2': [
    n('Selbst festlegen, was für mich zählt', [_aut], k: 'K2'),
    n('Spüren, dass mein Handeln etwas bewirkt', [_com], k: 'K2'),
    n('Teil von etwas Größerem sein', [_con, _mea], k: 'K2'),
    n('Ruhe zum Nachdenken', [_rest]),
    n('Orientierung für die nächsten Jahre', [_str]),
    n('Gespräche über Sinnfragen', [_con]),
  ],
  'q.meaning.needs.3': missingSupport(
    'Begleitung durch eine Seelsorge oder Beratung',
    'Eine Gemeinschaft, die ähnliche Fragen hat',
  ),
  'q.meaning.values.3': [
    v('Gerechtigkeit', [ValueCategory.fairness]),
    v('Mitgefühl', [ValueCategory.care]),
    v('Ehrlichkeit', [ValueCategory.authenticity]),
    v('Verantwortung übernehmen', [ValueCategory.influence]),
    v('Bescheidenheit und Maß', [ValueCategory.calm]),
    v('Etwas Bleibendes schaffen', [ValueCategory.meaning]),
  ],
  'q.meaning.resources.2': [
    p('Menschen, die mir wichtig sind'),
    p('Zeit in der Natur'),
    p('Glaube oder Spiritualität'),
    p('Stille, Meditation oder Gebet'),
    p('Ehrenamt oder Engagement'),
    p('Musik, Kunst oder Lesen'),
  ],
  'q.meaning.tensions.2': [
    x('Die Arbeit fühlt sich sinnlos an', [_work]),
    x('Beziehungen geben mir Sinn', [_family]),
    x('Persönliche Entwicklung bringt mich zu Sinnfragen', [_growth]),
    x('Gesundheit lässt mich neu fragen, was zählt', [_health]),
    x('In der Freizeit finde ich, was mir wichtig ist', [_leisure]),
  ],
  'q.meaning.direction.2': smallStep(
    'Eine Frage aufschreiben, die mich bewegt',
  ),
  'q.meaning.direction.4': keep(['Was mir Halt gibt', 'Meine Überzeugungen']),

  // ------------------------------------------- Alltag & Selbstorganisation
  'q.everyday.situation.2': [
    p('Zu viele Termine'),
    p('Unerledigtes, das sich staut'),
    p('Wenig Zeit für mich'),
    p('Kein fester Rhythmus'),
    p('Haushalt und Organisation'),
    p('Ständige Unterbrechungen'),
  ],
  'q.everyday.experience.2': [
    p('Gehetzt'),
    p('Ruhig'),
    p('Unter Druck'),
    p('Zufrieden'),
    p('Erschöpft'),
    p('Im Fluss'),
  ],
  'q.everyday.needs.2': [
    n('Selbst bestimmen, was heute wichtig ist', [_aut], k: 'K2'),
    n('Merken, dass ich Dinge geschafft bekomme', [_com], k: 'K2'),
    n('Menschen, mit denen ich mir Aufgaben teile', [_con, _sup], k: 'K2'),
    n('Einen verlässlichen Rhythmus', [_str]),
    n('Mehr Puffer zwischen Terminen', [_rest]),
    n('Weniger auf einmal', [_rest, _str]),
  ],
  'q.everyday.needs.3': missingSupport(
    'Hilfe im Haushalt oder bei Erledigungen',
    'Menschen, mit denen ich mich abstimmen kann',
  ),
  'q.everyday.values.3': [
    v('Ordnung und Verlässlichkeit', [ValueCategory.reliability]),
    v('Gelassenheit', [ValueCategory.calm]),
    v('Freiheit im Tagesablauf', [ValueCategory.freedom]),
    v('Zeit für die Menschen, die mir wichtig sind', [ValueCategory.care]),
    v('Genuss im Kleinen', [ValueCategory.enjoyment]),
    v('Etwas schaffen', [ValueCategory.achievement]),
  ],
  'q.everyday.resources.2': [
    p('Ich plane gern'),
    p('Ich kann Prioritäten setzen'),
    p('Ich kann Nein sagen'),
    p('Menschen helfen mir im Alltag'),
    p('Kleine Routinen tragen mich'),
    p('Ich lasse auch mal etwas liegen'),
  ],
  'q.everyday.tensions.2': [
    pa('Ich brauche feste Abläufe', _ss),
    pb('Ich möchte spontan bleiben', _ss),
    pa('Ich kümmere mich um vieles für andere', _rs),
    pb('Ich komme selbst zu kurz', _rs),
    pa('Ich will alles erledigt haben', _ar),
    pb('Ich brauche mehr Pausen', _ar),
  ],
  'q.everyday.direction.2': smallStep('Eine Aufgabe von der Liste streichen'),
  'q.everyday.direction.4': keep([
    'Meine Routinen, die tragen',
    'Freie Momente im Tag',
  ]),
};

// K2: Grundbedürfnisse in der ersten Bedürfnisfrage, nur wo sie fehlen ------

String _autLabel(LifeArea area) => switch (area) {
  _work => 'Mehr Selbstbestimmung bei der Arbeit',
  _fin => 'Selbst über mein Geld entscheiden',
  _health => 'Selbst bestimmen, was mir guttut',
  _love => 'Raum für eigene Entscheidungen',
  _family => 'Selbst entscheiden, wie viel ich gebe',
  _home => 'Mein Zuhause selbst gestalten',
  _leisure => 'Selbstbestimmte freie Zeit',
  _growth => 'Meinen eigenen Weg wählen',
  _meaning => 'Selbst festlegen, was für mich zählt',
  _every => 'Meinen Tag selbst einteilen',
};

String _comLabel(LifeArea area) => switch (area) {
  _work => 'Erleben, dass ich etwas gut kann',
  _fin => 'Mich mit Geldfragen sicherer fühlen',
  _health => 'Spüren, dass ich etwas für mich tun kann',
  _love => 'Merken, dass ich zum Gelingen beitrage',
  _family => 'Spüren, dass ich anderen helfen kann',
  _home => 'Dinge selbst verbessern können',
  _leisure => 'Etwas, in dem ich besser werde',
  _growth => 'Fortschritte bemerken',
  _meaning => 'Spüren, dass mein Handeln etwas bewirkt',
  _every => 'Merken, dass ich Dinge geschafft bekomme',
};

String _conLabel(LifeArea area) => switch (area) {
  _work => 'Mich im Team verbunden fühlen',
  _fin => 'Offen über Geld reden können',
  _health => 'Menschen, die mich dabei begleiten',
  _love => 'Mich gesehen und verbunden fühlen',
  _family => 'Wirklich dazugehören',
  _home => 'Kontakt in der Nachbarschaft',
  _leisure => 'Gemeinsame Erlebnisse',
  _growth => 'Menschen, die mich ermutigen',
  _meaning => 'Teil von etwas Größerem sein',
  _every => 'Aufgaben mit anderen teilen',
};

/// Grundbedürfnis → Optionstext je Bereich (K2).
Map<NeedCategory, String> baseNeedLabels(LifeArea area) => {
  _aut: _autLabel(area),
  _com: _comLabel(area),
  _con: _conLabel(area),
};

// K3/K4: Ergänzungen der ersten Spannungsfrage -------------------------------

final Map<String, List<O>> appendToFirstQuestion = {
  'q.health.tensions.1': [
    x('Arbeit und Gesundheit hängen eng zusammen', [_work]),
    x('Mein Zuhause hilft mir beim Erholen – oder nicht', [_home]),
  ],
  'q.love.tensions.1': [
    pa('Ich wünsche mir mehr Nähe', _ca),
    pb('Ich brauche mehr Raum für mich', _ca),
    pa('Ich kümmere mich viel um die Beziehung', _rs),
    pb('Ich möchte auch an mich denken', _rs),
  ],
  'q.family.tensions.1': [
    pa('Ich trage viel Verantwortung für andere', _rs),
    pb('Ich brauche mehr Zeit für mich', _rs),
    pa('Ich möchte mehr gemeinsame Zeit', _ca),
    pb('Ich brauche mehr Abstand', _ca),
  ],
  'q.home.tensions.1': [
    x('Die Wohnkosten engen mich ein', [_fin]),
    x('Der Weg zur Arbeit kostet viel Zeit', [_work]),
    x('Zu Hause kann ich mich kaum erholen', [_health]),
  ],
  'q.leisure.tensions.1': [
    x('Nach der Arbeit fehlt mir die Energie', [_work]),
    x('Freizeit kostet Geld, das knapp ist', [_fin]),
    x('Familienpflichten lassen wenig freie Zeit', [_family]),
    x('Freizeit hilft meiner Gesundheit', [_health]),
  ],
  'q.growth.tensions.1': [
    pa('Ich möchte mich weiterentwickeln', _gt),
    pb('Der Alltag lässt kaum Zeit dafür', _gt),
    pa('Ich möchte auf Nummer sicher gehen', _sf),
    pb('Ich möchte etwas wagen', _sf),
  ],
  'q.meaning.tensions.1': [
    pa('Ich möchte nach meinen Werten leben', _vd),
    pb('Äußere Anforderungen bestimmen viel', _vd),
    pa('Ich möchte unabhängig bleiben', _is),
    pb('Ich bin gerade auf Unterstützung angewiesen', _is),
  ],
  'q.everyday.tensions.1': [
    x('Die Arbeit bestimmt meinen Tagesablauf', [_work]),
    x('Familie und Alltag lassen sich schwer vereinbaren', [_family]),
    x('Der Alltag lässt wenig Zeit für Erholung', [_health]),
    x('Freizeit geht im Alltag unter', [_leisure]),
  ],
};

// K5: Ideen ------------------------------------------------------------------

final class IdeaSpec {
  const IdeaSpec(this.text, this.direction, {this.lowThreshold = false});

  final String text;
  final PossibilityDirection direction;

  /// kostenlos oder niedrigschwellig (K5)
  final bool lowThreshold;
}

const _m1 = PossibilityDirection.m1Adjust;
const _m2 = PossibilityDirection.m2Frame;
const _m3 = PossibilityDirection.m3Reduce;
const _m4 = PossibilityDirection.m4Support;
const _m5 = PossibilityDirection.m5Explore;
const _m6 = PossibilityDirection.m6Prepare;
const _m7 = PossibilityDirection.m7Keep;

IdeaSpec low(String t, PossibilityDirection d) =>
    IdeaSpec(t, d, lowThreshold: true);

final Map<LifeArea, List<IdeaSpec>> addedIdeas = {
  _work: [
    low('Eine feste Pause am Tag ausprobieren', _m1),
    const IdeaSpec('Ein Gespräch über Arbeitszeiten vorbereiten', _m2),
    low('Eine Aufgabe bewusst nicht übernehmen', _m3),
    low('Notieren, was an der Arbeit bleiben soll', _m7),
    low('Eine Erwartung an mich selbst zurückschrauben', _m3),
    const IdeaSpec('Einen Tag in einem anderen Berufsfeld begleiten', _m5),
    const IdeaSpec('Einen Plan für einen möglichen Wechsel skizzieren', _m6),
  ],
  _fin: [
    low('Einen Kassensturz an einem ruhigen Abend machen', _m1),
    const IdeaSpec('Ein Konto für Rücklagen einrichten', _m2),
    low('Ein Abo oder eine Ausgabe kündigen, die nicht mehr passt', _m3),
    low('Bewusst festhalten, was gut läuft', _m7),
    low('Kostenlose Angebote in der Nähe entdecken', _m5),
    const IdeaSpec('Einen Termin bei einer Verbraucherzentrale prüfen', _m4),
    const IdeaSpec('Eine größere Veränderung durchrechnen', _m6),
  ],
  _health: [
    low('Zehn Minuten am Tag nach draußen gehen', _m1),
    low('Eine feste Schlafenszeit für eine Woche ausprobieren', _m2),
    low('Eine Verpflichtung absagen, um Kraft zu sparen', _m3),
    low('Beibehalten, was jetzt schon guttut', _m7),
    const IdeaSpec('Einen Bewegungskurs zur Probe besuchen', _m5),
    const IdeaSpec('Einen Vorsorgetermin vereinbaren', _m6),
    low('Beschwerden eine Woche lang notieren', _m7),
    low('Einen Termin streichen, der mehr kostet als er bringt', _m3),
  ],
  _love: [
    low('Jeden Tag kurz fragen, wie es dem anderen geht', _m1),
    low('Einen festen gemeinsamen Abend vereinbaren', _m2),
    low('Ein altes Streitthema bewusst ruhen lassen', _m3),
    low('Ein Ritual pflegen, das euch verbindet', _m7),
    low('Eine Erwartung an den anderen prüfen und vielleicht loslassen', _m3),
    low('Etwas zusammen ausprobieren, das beide nicht kennen', _m5),
    const IdeaSpec('Eine Paarberatung unverbindlich anfragen', _m4),
    const IdeaSpec('Über einen gemeinsamen Plan für die Zukunft sprechen', _m6),
  ],
  _family: [
    low('Eine kurze Nachricht an jemanden schicken', _m1),
    low('Einen festen Termin für Freunde einrichten', _m2),
    low('Eine Verpflichtung abgeben oder teilen', _m3),
    low('Eine schöne Gewohnheit beibehalten', _m7),
    low('Ein Treffen in der Nachbarschaft besuchen', _m5),
    const IdeaSpec('Entlastungsangebote für Pflegende recherchieren', _m4),
    const IdeaSpec('Ein Familiengespräch über Aufgaben vorbereiten', _m6),
  ],
  _home: [
    low('Eine Ecke der Wohnung umräumen', _m1),
    low('Eine ruhige Zeit zu Hause festlegen', _m2),
    low('Zehn Dinge aussortieren', _m3),
    low('Bewusst wahrnehmen, was zu Hause guttut', _m7),
    low('Den eigenen Stadtteil zu Fuß erkunden', _m5),
    const IdeaSpec('Die Möglichkeiten eines Umzugs in Ruhe prüfen', _m6),
    const IdeaSpec('Um Hilfe beim Renovieren bitten', _m4),
  ],
  _leisure: [
    low('Eine halbe Stunde nur für mich einplanen', _m1),
    low('Einen freien Abend ohne Termine freihalten', _m2),
    low('Eine Freizeitpflicht loslassen, die keine Freude macht', _m3),
    low('Ein liebstes Hobby beibehalten', _m7),
    low('Weniger Zeit am Bildschirm verbringen', _m3),
    low('Ein kostenloses Angebot in der Nähe ausprobieren', _m5),
    const IdeaSpec('Jemanden zu einer gemeinsamen Unternehmung fragen', _m4),
    const IdeaSpec('Eine größere Reise oder ein Projekt planen', _m6),
  ],
  _growth: [
    low('Jeden Abend eine Sache notieren, die gelungen ist', _m1),
    low('Einen festen Lernmoment in der Woche einrichten', _m2),
    low('Einen hohen Anspruch an mich lockern', _m3),
    low('Anerkennen, was schon da ist', _m7),
    low('Ein Thema aus Neugier anlesen', _m5),
    const IdeaSpec('Eine Begleitung oder Mentorin suchen', _m4),
    const IdeaSpec('Eine Weiterbildung in Ruhe vorbereiten', _m6),
  ],
  _meaning: [
    low('Kurz notieren, wofür ich heute dankbar bin', _m1),
    low('Eine feste Zeit für Stille einrichten', _m2),
    low('Etwas loslassen, das nicht mehr zu mir passt', _m3),
    low('Eine Überzeugung bewusst beibehalten', _m7),
    low('Eine Verpflichtung beenden, die nicht mehr stimmig ist', _m3),
    low('Mit jemandem über eine Sinnfrage sprechen', _m4),
    const IdeaSpec('Ein Ehrenamt zur Probe ausprobieren', _m5),
    const IdeaSpec('Eine größere Lebensentscheidung in Ruhe vorbereiten', _m6),
  ],
  _every: [
    low('Den Tag mit drei wichtigsten Dingen beginnen', _m1),
    low('Feste Zeiten für Erledigungen bündeln', _m2),
    low('Eine Aufgabe ersatzlos streichen', _m3),
    low('Eine Routine beibehalten, die trägt', _m7),
    low('Eine neue Art der Planung ausprobieren', _m5),
    const IdeaSpec('Aufgaben im Haushalt neu verteilen', _m4),
    const IdeaSpec('Einen größeren Umbau des Alltags vorbereiten', _m6),
  ],
};

/// Bestehende Ideen, die kostenlos oder niedrigschwellig sind (K5).
const lowThresholdExisting = {
  'i.work.01',
  'i.work.07',
  'i.finances.01',
  'i.finances.04',
  'i.health.05',
  'i.love.01',
  'i.love.02',
  'i.love.05',
  'i.family.01',
  'i.home.03',
  'i.leisure.01',
  'i.growth.01',
  'i.meaning.01',
  'i.meaning.05',
  'i.everyday.01',
  'i.everyday.03',
};

/// Richtungen bestehender Ideen ohne eindeutige Regel-Zuordnung (K5).
const ideaDirections = {
  'i.love.01': PossibilityDirection.m1Adjust,
  'i.love.02': PossibilityDirection.m2Frame,
  'i.family.01': PossibilityDirection.m4Support,
  'i.family.02': PossibilityDirection.m2Frame,
  'i.family.03': PossibilityDirection.m1Adjust,
  'i.home.01': PossibilityDirection.m1Adjust,
  'i.home.05': PossibilityDirection.m1Adjust,
  'i.leisure.01': PossibilityDirection.m1Adjust,
  'i.leisure.02': PossibilityDirection.m4Support,
  'i.leisure.03': PossibilityDirection.m5Explore,
  'i.growth.01': PossibilityDirection.m1Adjust,
  'i.growth.04': PossibilityDirection.m1Adjust,
  'i.growth.05': PossibilityDirection.m5Explore,
  'i.everyday.01': PossibilityDirection.m1Adjust,
  'i.everyday.03': PossibilityDirection.m2Frame,
  'i.everyday.04': PossibilityDirection.m1Adjust,
};

// Ideen und Lebenssituationen (PO-Entscheidung 2026-12-01) ------------------

/// Bestehende Ideen, die bei einer aktiven Lebenssituation nicht passen
/// (z. B. Jobwechsel im Ruhestand).
const ideaExcludedSituations = <String, List<LifeSituationType>>{
  'i.work.03': [LifeSituationType.retirement],
  'i.work.04': [LifeSituationType.retirement],
  'i.work.05': [LifeSituationType.retirement],
  'i.work.06': [LifeSituationType.retirement],
  'i.work.09': [LifeSituationType.retirement],
  'i.work.11': [LifeSituationType.retirement],
  'i.work.13': [LifeSituationType.retirement],
  'i.work.14': [LifeSituationType.retirement],
};

/// Ideen nur für eine aktive Lebenssituation (am Ende des Bereichs
/// angehängt, damit bestehende IDs stabil bleiben).
final Map<LifeArea, List<({IdeaSpec spec, List<LifeSituationType> only})>>
situationIdeas = {
  _work: [
    (
      spec: low('Eine feste Aufgabe für die Vormittage ausprobieren', _m2),
      only: [LifeSituationType.retirement],
    ),
    (
      spec: const IdeaSpec(
        'Ein Ehrenamt oder eine Aufgabe auf Probe ansehen',
        _m5,
      ),
      only: [LifeSituationType.retirement],
    ),
    (
      spec: low('Erfahrung aus dem Berufsleben an jemanden weitergeben', _m1),
      only: [LifeSituationType.retirement],
    ),
    (
      spec: low('Festhalten, was aus dem Berufsleben bleiben soll', _m7),
      only: [LifeSituationType.retirement],
    ),
  ],
};
