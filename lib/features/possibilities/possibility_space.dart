// Möglichkeitenraum (MOEGLICHKEITEN.md §2.3, §3). Reine Funktionen über
// Katalog und Gesprächsstand; Freitext wird nicht gelesen.

import '../../reflection/engine/state.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/vocabulary.dart';

/// Eine angebotene Möglichkeit.
final class PossibilityOption {
  const PossibilityOption({
    required this.text,
    required this.direction,
    this.ideaId,
    this.relation,
  });

  final String text;
  final PossibilityDirection direction;
  final String? ideaId;

  /// Sichtbarer Bezug aus dem Gesprächsstand (MÖ §3.2), z. B.
  /// „Das könnte zu „Mehr Zeit und Entlastung“ passen.“
  final String? relation;
}

/// Eine Einstiegsfrage je Gesprächsstand (MÖ §2.3, Tabelle). Die Frage zur
/// Ressourcen-Lage ist ohne Fachbegriff formuliert (Sprachregel PO-Auftrag
/// 2026-11-29).
String possibilityEntryQuestion(Catalog catalog, SessionState s) {
  final t = s.thread;
  if (t == null) return 'Was wäre ein kleiner, unverbindlicher Versuch?';
  if (s.concern == Concern.a3TurningPoint) {
    return 'Welche Veränderung wäre denkbar, ohne sofort eine große '
        'Entscheidung treffen zu müssen?';
  }
  if (t.lastDirection == DirectionTag.change) {
    return 'Was wäre ein kleiner, unverbindlicher Versuch?';
  }
  if (t.field(Perspective.resources) != FieldStatus.named) {
    return 'Was steht dir schon zur Verfügung, das dabei helfen könnte?';
  }
  if (t.field(Perspective.needs) == FieldStatus.named) {
    return 'Welche Lebensgestaltung würde besser zu dem passen, was du '
        'brauchst?';
  }
  return 'Welche Alternativen gibt es, die du bisher nicht betrachtet hast?';
}

/// Allgemeine Möglichkeit „beibehalten / beobachten“, falls der Bereich
/// keine M7-Idee hat (M7 ist immer verfügbar, MÖ §3.1).
const keepObservingText =
    'Erst einmal beobachten und bewusst so lassen, wie es ist';

/// 2–4 Möglichkeiten aus mindestens zwei Richtungen, M7 immer dabei, bei B2
/// entlastende Richtungen (M3, M4, M7) zuerst (MÖ §3.2).
List<PossibilityOption> possibilitySpace(
  Catalog catalog,
  SessionState s, {
  int max = 4,
}) {
  final t = s.thread;
  if (t == null) return const [];
  final relation = _relation(catalog, s);
  // Aktive Lebenssituationen plus ausdrücklich gewählte Situations-Optionen
  // dieses Fadens (RM §4 Nr. 1); nur für die Auswahl der Ideen.
  final situations = {
    ...s.lifeSituations,
    for (final a in s.answers)
      if (a.threadIndex == s.current && a.isCurrent && a.isNamed)
        for (final id in a.optionIds) ?catalog.option(id)?.lifeSituation,
  };
  final ideas = catalog.ideas
      .where(
        (i) =>
            i.area == t.area &&
            !i.meta.deprecated &&
            i.direction != null &&
            // Passend zur aktiven Lebenssituation (2026-12-01).
            i.fits(situations),
      )
      .toList();

  final relief = t.burdenLevel >= 2;
  const reliefOrder = [
    PossibilityDirection.m3Reduce,
    PossibilityDirection.m4Support,
    PossibilityDirection.m7Keep,
  ];
  int rank(Idea i) {
    final d = i.direction!;
    final base = relief && reliefOrder.contains(d)
        ? reliefOrder.indexOf(d)
        : 10 + d.index;
    // Ideen für die aktive Lebenssituation zuerst innerhalb der Richtung.
    return base * 2 - (i.situations.isEmpty ? 0 : 1);
  }

  ideas.sort((a, b) => rank(a).compareTo(rank(b)));
  final result = <PossibilityOption>[];
  final used = <PossibilityDirection>{};
  // Eine Idee je Richtung, bis zur Höchstzahl (ohne M7, das kommt sicher
  // dazu).
  for (final i in ideas) {
    if (result.length >= max - 1) break;
    if (i.direction == PossibilityDirection.m7Keep) continue;
    if (!used.add(i.direction!)) continue;
    result.add(
      PossibilityOption(
        text: i.text,
        direction: i.direction!,
        ideaId: i.id,
        relation: relation,
      ),
    );
  }
  final keep = ideas
      .where((i) => i.direction == PossibilityDirection.m7Keep)
      .firstOrNull;
  final keepOption = PossibilityOption(
    text: keep?.text ?? keepObservingText,
    direction: PossibilityDirection.m7Keep,
    ideaId: keep?.id,
  );
  if (relief) {
    final index = result.indexWhere((o) => !reliefOrder.contains(o.direction));
    result.insert(index < 0 ? result.length : index, keepOption);
  } else {
    result.add(keepOption);
  }
  return result.take(max).toList();
}

/// Bezug aus dem Gesprächsstand: das zuletzt genannte Bedürfnis, sonst der
/// zuletzt genannte Wert des Fadens.
String? _relation(Catalog catalog, SessionState s) {
  final index = s.current;
  if (index == null) return null;
  String? need, value;
  for (final a in s.answers) {
    if (a.threadIndex != index || !a.isNamed) continue;
    for (final id in a.optionIds) {
      final o = catalog.option(id);
      if (o == null || o.isOther) continue;
      if (a.perspective == Perspective.needs && o.needs.isNotEmpty) {
        need = o.label;
      }
      if (a.perspective == Perspective.valuesMotives && o.values.isNotEmpty) {
        value = o.label;
      }
    }
  }
  final label = need ?? value;
  return label == null ? null : 'Das könnte zu „$label“ passen.';
}

/// „Was ich mitbringe“ als Anregung (MÖ §3.3): genannte Stärken und
/// Unterstützung des Fadens.
List<String> resourceHints(Catalog catalog, SessionState s) {
  final index = s.current;
  if (index == null) return const [];
  return [
    for (final a in s.answers)
      if (a.threadIndex == index && a.isNamed)
        for (final id in a.optionIds)
          if (catalog.option(id) case final o? when o.resource) o.label,
  ];
}
