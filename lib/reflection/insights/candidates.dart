// Erkenntniskandidaten in Free (ERKENNTNISLOGIK.md §3, §4). Reine
// Funktionen über gewählte Optionen und deren Metadaten; Freitext wird nie
// gelesen (Plan §5.6).

import '../engine/derive.dart';
import '../engine/state.dart';
import '../model/catalog.dart';
import '../model/vocabulary.dart';

/// Erkenntnistyp (EL §3). Typ F entsteht nur im Erkenntnisablauf.
enum InsightType { a, b, c, d, e }

/// Ein reifer Kandidat.
final class InsightCandidate {
  const InsightCandidate({
    required this.key,
    required this.type,
    required this.answerIds,
    required this.threadIndices,
    required this.categories,
  });

  /// Stabiler Schlüssel, z. B. `D:o.work.tensions.01` oder `B:need:rest`.
  final String key;
  final InsightType type;
  final List<String> answerIds;
  final Set<int> threadIndices;

  /// Kategorien für „abgelehnt bis neue Angabe derselben Kategorie“.
  final Set<String> categories;

  /// Typ B–E sind Musterbehauptungen (EL §4).
  bool get isPattern => type != InsightType.a;
}

/// Alle reifen Kandidaten der Sitzung (EL §3.3, Ausschlüsse §3.1, §3.4).
List<InsightCandidate> insightCandidates(Catalog catalog, SessionState s) {
  final result = <InsightCandidate>[];
  final named = [
    for (final a in s.answers)
      if (a.isNamed && a.threadIndex != null) a,
  ];
  bool sensitive(AnswerRecord a) =>
      protectionOf(catalog, a) != ProtectionTag.none;

  // Typ A: Ressource (keine Musterbehauptung; auch bei sensiblen Bereichen).
  for (final a in named) {
    for (final o in optionsOf(catalog, a)) {
      if (o.resource) {
        result.add(
          InsightCandidate(
            key: 'A:${o.id}',
            type: InsightType.a,
            answerIds: [a.id],
            threadIndices: {a.threadIndex!},
            categories: {'option:${o.id}'},
          ),
        );
      }
    }
  }

  final patternBasis = named.where((a) => !sensitive(a)).toList();

  // Typ B: dieselbe Kategorie in ≥ 2 Bereichen oder ≥ 2 Sitzungen.
  final byCategory = <String, List<AnswerRecord>>{};
  for (final a in patternBasis) {
    for (final o in optionsOf(catalog, a)) {
      for (final c in [
        for (final n in o.needs) 'need:${n.code}',
        for (final v in o.values) 'value:${v.code}',
      ]) {
        (byCategory[c] ??= []).add(a);
      }
    }
  }
  for (final entry in byCategory.entries) {
    final areas = {for (final a in entry.value) a.area};
    final priorAreas = <LifeArea>{};
    final priorSessions = <String>{};
    for (final occ in s.prior.categoryOccurrences) {
      if (occ.category == entry.key) {
        priorAreas.add(occ.area);
        priorSessions.add(occ.sessionId);
      }
    }
    final allAreas = {...areas, ...priorAreas};
    final sessions = priorSessions.length + 1;
    if (allAreas.length >= 2 || sessions >= 2) {
      result.add(
        InsightCandidate(
          key: 'B:${entry.key}',
          type: InsightType.b,
          answerIds: [for (final a in entry.value) a.id],
          threadIndices: {for (final a in entry.value) a.threadIndex!},
          categories: {entry.key},
        ),
      );
    }
  }

  // Typ C: beide Pole oder eine Spannungsoption (nie unterstellt).
  final poles = <TensionPair, Map<TensionPole, List<AnswerRecord>>>{};
  for (final a in patternBasis) {
    for (final o in optionsOf(catalog, a)) {
      for (final t in o.tensions) {
        ((poles[t.pair] ??= {})[t.pole] ??= []).add(a);
      }
    }
  }
  for (final entry in poles.entries) {
    final byPole = entry.value;
    final both = byPole[TensionPole.both];
    final hasAB =
        byPole[TensionPole.a] != null && byPole[TensionPole.b] != null;
    if (both == null && !hasAB) continue;
    final answers = [
      ...?both,
      if (hasAB) ...[...byPole[TensionPole.a]!, ...byPole[TensionPole.b]!],
    ];
    result.add(
      InsightCandidate(
        key: 'C:${entry.key.code}',
        type: InsightType.c,
        answerIds: {for (final a in answers) a.id}.toList(),
        threadIndices: {for (final a in answers) a.threadIndex!},
        categories: {'pair:${entry.key.code}'},
      ),
    );
  }

  // Typ D: selbst gewählte Querverbindung oder angenommene Verknüpfung,
  // jeweils mit mindestens einer weiteren Angabe im Faden.
  for (var i = 0; i < s.threads.length; i++) {
    final inThread = patternBasis.where((a) => a.threadIndex == i).toList();
    for (final a in inThread) {
      for (final o in optionsOf(catalog, a)) {
        if (o.crossLinks.isEmpty) continue;
        if (inThread.where((x) => x.id != a.id).isEmpty) continue;
        result.add(
          InsightCandidate(
            key: 'D:${o.id}',
            type: InsightType.d,
            answerIds: [for (final x in inThread) x.id],
            threadIndices: {i},
            categories: {
              for (final area in o.crossLinks) 'area:${area.code}',
              'option:${o.id}',
            },
          ),
        );
      }
    }
    final t = s.threads[i];
    final bridge = t.bridgeAnswerId == null
        ? null
        : s.answer(t.bridgeAnswerId!);
    if (bridge != null &&
        bridge.isNamed &&
        !sensitive(bridge) &&
        inThread.isNotEmpty) {
      result.add(
        InsightCandidate(
          key: 'D:link:${bridge.id}',
          type: InsightType.d,
          answerIds: [bridge.id, for (final x in inThread) x.id],
          threadIndices: {bridge.threadIndex!, i},
          categories: {'area:${t.area.code}'},
        ),
      );
    }
  }

  // Typ E: Richtung außer „beobachten“.
  for (final a in patternBasis) {
    for (final o in optionsOf(catalog, a)) {
      if (o.direction != null && o.direction != DirectionTag.observe) {
        result.add(
          InsightCandidate(
            key: 'E:${o.id}',
            type: InsightType.e,
            answerIds: [a.id],
            threadIndices: {a.threadIndex!},
            categories: {'option:${o.id}'},
          ),
        );
      }
    }
  }
  return result;
}

const _typeOrder = [
  InsightType.d,
  InsightType.c,
  InsightType.b,
  InsightType.e,
  InsightType.a,
];

/// Kandidat, der an einem Wegpunkt angeboten wird (EL §4), oder `null`.
///
/// [isAvailable] prüft Verlauf („nicht gewählt“, „abgelehnt“).
InsightCandidate? insightToOffer(
  Catalog catalog,
  SessionState s, {
  required int maxNewPatterns,
  required bool Function(String offerKey) isAvailable,
}) {
  final t = s.thread;
  final b3 = t != null && t.burdenLevel >= 3;
  final candidates = insightCandidates(catalog, s).where((c) {
    if (s.settledInsightKeys.contains(c.key)) return false;
    if (b3 && c.isPattern) return false;
    if (!isAvailable('insight:${c.key}')) return false;
    if (c.isPattern &&
        !s.offeredPatternKeys.contains(c.key) &&
        s.offeredPatternKeys.length >= maxNewPatterns) {
      return false;
    }
    return true;
  }).toList();
  if (candidates.isEmpty) return null;
  final current = s.current;
  candidates.sort((x, y) {
    final xc = current != null && x.threadIndices.contains(current) ? 0 : 1;
    final yc = current != null && y.threadIndices.contains(current) ? 0 : 1;
    if (xc != yc) return xc.compareTo(yc);
    return _typeOrder.indexOf(x.type).compareTo(_typeOrder.indexOf(y.type));
  });
  return candidates.first;
}
