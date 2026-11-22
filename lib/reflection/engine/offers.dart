// Angebotsbildung (NF §9.2–§9.6, Pseudocode `angebot_bilden`). Reine
// Funktionen; die Buchführung über gezeigte Angebote übernimmt die Engine.

import '../insights/candidates.dart';
import '../model/catalog.dart';
import '../model/vocabulary.dart';
import 'config.dart';
import 'derive.dart';
import 'question_selection.dart';
import 'reactions.dart';
import 'state.dart';

/// Ist eine Option nach dem Verlauf verfügbar? (NF §9.6)
bool offerAvailable(SessionState s, String key, EngineConfig config) {
  if (s.rejected.containsKey(key)) return false;
  if (s.prior.rejectedOffers.containsKey(key) &&
      !s.liftedPriorRejections.contains(key)) {
    return false;
  }
  return (s.notChosen[key] ?? 0) <= config.maxNotChosenRepeats;
}

/// Schlüssel der Ablehnung „Die Erkenntnis reicht mir“ je Bereich (NF §9.6).
String possibilitiesRejectionKey(LifeArea? area) =>
    'possibilities:${area?.code ?? 'free'}';

/// Sättigungssignal (NF §9.3).
bool saturation(
  Catalog catalog,
  SessionState s,
  Set<Waypoint> events,
  EngineConfig config,
) {
  final t = s.thread;
  if (t == null) return false;
  if (events.contains(Waypoint.w2) ||
      events.contains(Waypoint.w3) ||
      events.contains(Waypoint.w4)) {
    return true;
  }
  if (events.contains(Waypoint.w7) && t.kern != KernStatus.incomplete) {
    return true;
  }
  if (_lastAnswerRepeatsCategory(catalog, s)) return true;
  final copy = s.copy();
  return chooseQuestion(catalog, copy, config, explicit: false).question ==
      null;
}

bool _lastAnswerRepeatsCategory(Catalog catalog, SessionState s) {
  final t = s.thread;
  final last = t?.lastAnswerId == null ? null : s.answer(t!.lastAnswerId!);
  if (last == null || !last.isNamed) return false;
  final mine = {
    for (final c in categoriesOf(catalog, last))
      if (c.startsWith('need:') || c.startsWith('value:')) c,
  };
  if (mine.isEmpty) return false;
  final earlier = <String>{};
  for (final a in s.answers) {
    if (a.id == last.id || !a.isNamed) continue;
    earlier.addAll(categoriesOf(catalog, a));
  }
  return mine.every(earlier.contains);
}

/// Bereitschaft für Möglichkeiten (NF §9.3).
({bool allowed, bool preferred}) possibilitiesReadiness(
  Catalog catalog,
  SessionState s,
  Set<Waypoint> events,
  EngineConfig config,
) {
  final t = s.thread;
  if (s.protectionMode) return (allowed: false, preferred: false);
  // Ausnahme: Endpunkt einer Hilfeführung (NF §9.3, §13); gilt auch ohne
  // Faden und ohne Kern.
  if (events.contains(Waypoint.w9)) return (allowed: true, preferred: false);
  if (t == null) return (allowed: false, preferred: false);

  final base =
      t.kern == KernStatus.complete &&
      t.burdenLevel < 3 &&
      !s.lifeSituations.contains(LifeSituationType.grief) &&
      t.lastDirection != DirectionTag.observe &&
      t.lastDirection != DirectionTag.stabilize &&
      (s.concern != Concern.a3TurningPoint ||
          t.field(Perspective.valuesMotives) == FieldStatus.named ||
          t.valueTakeoverConfirmed);
  if (!base) return (allowed: false, preferred: false);

  const understanding = {
    Concern.a1Orientation,
    Concern.a4SelfKnowledge,
    Concern.a5Connections,
  };
  final preferred =
      !understanding.contains(s.concern) &&
      (events.contains(Waypoint.w8) || s.concern == Concern.a6Change);
  if (preferred) return (allowed: true, preferred: true);
  return (allowed: saturation(catalog, s, events, config), preferred: false);
}

/// Zielbereich einer möglichen Verknüpfung (NF §9.4), sonst `null`.
({LifeArea area, String answerId})? linkCandidate(
  Catalog catalog,
  SessionState s,
) {
  final t = s.thread;
  final index = s.current;
  if (t == null || index == null) return null;
  if (t.burdenLevel >= 3 || t.linkAccepted) return null;
  final visited = {for (final th in s.threads) th.area};

  // (a) selbst gewählte Querverbindung im Faden.
  for (final a in threadAnswers(s, index).reversed) {
    if (a.status != AnswerStatus.named) continue;
    for (final o in optionsOf(catalog, a)) {
      for (final target in o.crossLinks) {
        if (!visited.contains(target)) return (area: target, answerId: a.id);
      }
    }
  }
  // (b) dieselbe Kategorie in mindestens zwei Bereichen benannt.
  for (final a in threadAnswers(s, index).reversed) {
    if (a.status != AnswerStatus.named) continue;
    final mine = {
      for (final c in categoriesOf(catalog, a))
        if (c.startsWith('need:') || c.startsWith('value:')) c,
    };
    if (mine.isEmpty) continue;
    for (final other in s.answers) {
      if (!other.isNamed || other.area == null || other.area == t.area) {
        continue;
      }
      if (visited.contains(other.area)) continue;
      if (categoriesOf(catalog, other).any(mine.contains)) {
        return (area: other.area!, answerId: a.id);
      }
    }
    for (final occ in s.prior.categoryOccurrences) {
      if (occ.area != t.area &&
          !visited.contains(occ.area) &&
          mine.contains(occ.category)) {
        return (area: occ.area, answerId: a.id);
      }
    }
  }
  return null;
}

/// Hilfeführung für „Hilfe zur Orientierung“ nach der zuletzt gestellten
/// Frage (NF §13.0).
String helpFlowFor(Perspective? perspective) => switch (perspective) {
  Perspective.situation || Perspective.experience => '13.2',
  Perspective.direction => '13.3',
  Perspective.resources => '13.5',
  _ => '13.1',
};

/// Weiterverstehen (NF §9.5), höchstens eine Option je Art.
List<OfferOption> understandFurther(Catalog catalog, SessionState s) {
  final t = s.thread;
  final index = s.current;
  if (t == null || index == null) return const [];
  final result = <OfferOption>[];

  // 1. Vertiefen.
  DeepeningChoice? deepen = activePathNext(catalog, s, t);
  if (deepen != null &&
      !deepeningAllowed(catalog, s, t, deepen, explicit: false)) {
    deepen = null;
  }
  if (deepen == null) {
    for (final a in threadAnswers(s, index).reversed) {
      for (final c in deepeningCandidates(catalog, s, t, a)) {
        if (deepeningAllowed(catalog, s, t, c, explicit: false)) {
          deepen = c;
          break;
        }
      }
      if (deepen != null) break;
    }
  }
  if (deepen != null) {
    final q = catalog.question(deepen.questionId)!;
    result.add(
      OfferOption(
        kind: OfferKind.deepen,
        key: 'deepen:${deepen.pathId}:${deepen.cursor}',
        contentKey: q.focus.contains(QuestionFocus.smallStep)
            ? 'possibilities'
            : 'question:${q.id}',
        pathId: deepen.pathId,
        answerId: deepen.answerId,
      ),
    );
  }

  // 2. Natürlicher Übergang (ohne Rückfall auf den Standardpfad).
  final p = nextTransition(catalog, s, t, fallback: false);
  if (p != null) {
    result.add(
      OfferOption(
        kind: OfferKind.transition,
        key: 'transition:${t.area.code}.${p.code}',
        contentKey: 'perspective:${p.code}',
        perspective: p,
        area: t.area,
      ),
    );
  }

  // 3. „Wo wirkt sich das noch aus?“ bei einem Querschnittsthema.
  final tensionsFree =
      t.field(Perspective.tensions) == FieldStatus.empty &&
      !t.attempted.contains(Perspective.tensions) &&
      selectCoreQuestion(catalog, s, t.area, Perspective.tensions) != null;
  final hasCrossCutting = threadAnswers(s, index).any(
    (a) =>
        a.status == AnswerStatus.named &&
        optionsOf(catalog, a).any((o) => o.crossCutting.isNotEmpty),
  );
  if (tensionsFree && hasCrossCutting) {
    result.add(
      OfferOption(
        kind: OfferKind.crossCutting,
        key: 'crosscutting:${t.area.code}',
        contentKey: 'perspective:${Perspective.tensions.code}',
        perspective: Perspective.tensions,
        area: t.area,
      ),
    );
  }

  // 4. Bereichsvorschlag: weitere gewählte Bereiche, sonst Lebenssituation.
  final visited = {for (final th in s.threads) th.area};
  OfferOption? suggestion;
  for (final area in s.pendingAreas) {
    if (!visited.contains(area)) {
      suggestion = OfferOption(
        kind: OfferKind.areaSuggestion,
        key: 'area:${area.code}',
        contentKey: 'area:${area.code}',
        area: area,
      );
      break;
    }
  }
  if (suggestion == null) {
    outer:
    for (final situation in s.lifeSituations) {
      for (final area in lifeSituationAreas[situation] ?? const <LifeArea>[]) {
        if (!visited.contains(area)) {
          suggestion = OfferOption(
            kind: OfferKind.areaSuggestion,
            key: 'area:${area.code}',
            contentKey: 'area:${area.code}',
            area: area,
            lifeSituation: situation,
          );
          break outer;
        }
      }
    }
  }
  if (suggestion != null) result.add(suggestion);
  return result;
}

/// Bildet die Optionen eines Angebots (NF §9.2).
List<OfferOption> buildOfferOptions(
  Catalog catalog,
  SessionState s,
  Set<Waypoint> events,
  EngineConfig config,
) {
  final t = s.thread;
  bool available(String key) => offerAvailable(s, key, config);

  // Rang 0: Stabilisierung bei B3 (nur diese Bausteine).
  if (t != null && t.burdenLevel >= 3) {
    return [
      if (selectCoreQuestion(catalog, s, t.area, Perspective.resources) !=
              null &&
          t.field(Perspective.resources) == FieldStatus.empty)
        OfferOption(
          kind: OfferKind.stabilizeResources,
          key: 'stabilize:resources:${t.area.code}',
          contentKey: 'perspective:${Perspective.resources.code}',
          perspective: Perspective.resources,
          area: t.area,
        ),
      if (_nextPerspectiveChange(catalog, s) != null)
        const OfferOption(
          kind: OfferKind.stabilizeSelfDistance,
          key: 'stabilize:self_distance',
          contentKey: 'perspective_change',
        ),
    ];
  }

  final o = <OfferOption>[];
  // Rang 1: Abschließen hervorheben.
  if (orientationReached(s, config) && !events.contains(Waypoint.w8)) {
    o.add(
      const OfferOption(
        kind: OfferKind.close,
        key: 'close',
        contentKey: 'close',
      ),
    );
  }
  final area = t?.area;
  final possibilities = OfferOption(
    kind: OfferKind.possibilities,
    // „nicht gewählt“ zählt sitzungsweit (NF §9.6, Beispiel 16.1 Schritt 11);
    // eine Ablehnung gilt je Bereich (siehe unten).
    key: 'possibilities',
    contentKey: 'possibilities',
    area: area,
  );
  final readiness = possibilitiesReadiness(catalog, s, events, config);
  final possibilitiesRejected = !available(possibilitiesRejectionKey(area));
  // Rang 2: Möglichkeiten (vorrangig).
  if (readiness.preferred && !possibilitiesRejected) o.add(possibilities);
  // Rang 3: Erkenntnis.
  final insight = insightToOffer(
    catalog,
    s,
    maxNewPatterns: config.maxNewPatternsPerSession,
    isAvailable: available,
  );
  if (insight != null) {
    o.add(
      OfferOption(
        kind: OfferKind.insight,
        key: 'insight:${insight.key}',
        contentKey: 'insight:${insight.key}',
        insightKey: insight.key,
      ),
    );
  }
  // Rang 4: Verknüpfung.
  final link = linkCandidate(catalog, s);
  if (link != null) {
    o.add(
      OfferOption(
        kind: OfferKind.link,
        key: 'link:${link.area.code}',
        contentKey: 'link:${link.area.code}',
        area: link.area,
        answerId: link.answerId,
      ),
    );
  }
  // Rang 5: Möglichkeiten (zulässig).
  if (readiness.allowed && !readiness.preferred && !possibilitiesRejected) {
    o.add(possibilities);
  }
  // Rang 6: Perspektivwechsel / Hilfe zur Orientierung bei W7.
  if (events.contains(Waypoint.w7)) {
    if (_nextPerspectiveChange(catalog, s) != null) {
      o.add(
        const OfferOption(
          kind: OfferKind.perspectiveChange,
          key: 'perspective_change',
          contentKey: 'perspective_change',
        ),
      );
    }
    final flow = helpFlowFor(t?.lastPerspective);
    o.add(
      OfferOption(
        kind: OfferKind.helpOrientation,
        key: 'help:$flow',
        contentKey: 'help:$flow',
        helpFlowId: flow,
      ),
    );
  }
  // Rang 7: Weiterverstehen.
  o.addAll(understandFurther(catalog, s));

  // Verlauf (NF §9.6) und keine doppelten Inhalte (NF §9.2).
  final seenContent = <String>{};
  var filtered = <OfferOption>[];
  for (final option in o) {
    if (option.kind != OfferKind.close && !available(option.key)) continue;
    if (!seenContent.add(option.contentKey)) continue;
    filtered.add(option);
  }
  // Ressourcen zuerst (sensibel) bzw. vor Spannungen (B1/B2) (NF §8.3, §8.4).
  if (t != null && (t.sensitive || t.burdenLevel >= 1)) {
    filtered = _resourcesFirst(filtered, all: t.sensitive);
  }
  return filtered.take(config.maxOfferOptions).toList();
}

bool _isResources(OfferOption o) =>
    o.perspective == Perspective.resources &&
    (o.kind == OfferKind.transition || o.kind == OfferKind.stabilizeResources);

bool _isTensions(OfferOption o) => o.perspective == Perspective.tensions;

List<OfferOption> _resourcesFirst(
  List<OfferOption> options, {
  required bool all,
}) {
  final resources = options.where(_isResources).toList();
  if (resources.isEmpty) return options;
  final rest = options.where((o) => !_isResources(o)).toList();
  if (all) {
    // „Abschließen“ bleibt vorn (Sitzungsorientierung, NF §6).
    final close = rest.where((o) => o.kind == OfferKind.close).toList();
    return [
      ...close,
      ...resources,
      ...rest.where((o) => o.kind != OfferKind.close),
    ];
  }
  final i = rest.indexWhere(_isTensions);
  if (i < 0) return options;
  return [...rest.take(i), ...resources, ...rest.skip(i)];
}

/// Nächste noch nicht gestellte Frage für Perspektivwechsel/Selbstdistanz.
Question? _nextPerspectiveChange(Catalog catalog, SessionState s) {
  for (final q in catalog.questions) {
    if (q.kind == QuestionKind.perspectiveChange &&
        !q.meta.deprecated &&
        !s.askedQuestionIds.contains(q.id)) {
      return q;
    }
  }
  return null;
}

Question? nextPerspectiveChangeQuestion(Catalog catalog, SessionState s) =>
    _nextPerspectiveChange(catalog, s);
