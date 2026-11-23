// Verdichtung einer beendeten Sitzung (Plan §6.4) und Aufbau des
// früheren Wissensstands für die nächste Sitzung (`PriorKnowledge`).

import '../../reflection/engine/state.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/vocabulary.dart';
import 'stored_models.dart';

/// Was von einer Sitzung dauerhaft bleibt.
final class CondensedSession {
  const CondensedSession({
    required this.answers,
    required this.rejections,
    required this.lifeSituations,
  });

  final List<StoredAnswer> answers;

  /// Abgelehnte Angebote mit Kategorien (NF §9.6, sitzungsübergreifend).
  final Map<String, Set<String>> rejections;
  final Set<LifeSituationType> lifeSituations;
}

/// Bedürfnis- und Wertekategorien der Optionen.
List<String> categoriesFor(Catalog catalog, List<String> optionIds) => [
  for (final id in optionIds)
    if (catalog.option(id) case final o?) ...[
      for (final n in o.needs) 'need:${n.code}',
      for (final v in o.values) 'value:${v.code}',
    ],
];

String storedAnswerId(String sessionId, String localId) =>
    '$sessionId/$localId';

CondensedSession condenseSession(
  Catalog catalog,
  SessionState state, {
  required String sessionId,
  required DateTime now,
}) {
  final answers = <StoredAnswer>[];
  for (final a in state.answers) {
    // „Überspringen“ erzeugt keinen Eintrag (NF §2.1).
    if (a.status == AnswerStatus.skipped) continue;
    answers.add(
      StoredAnswer(
        id: storedAnswerId(sessionId, a.id),
        sessionId: sessionId,
        questionId: a.questionId,
        questionKind: catalog.question(a.questionId)?.kind.code,
        area: a.area,
        perspective: a.perspective,
        optionIds: a.optionIds,
        freeText: a.freeText?.reveal(),
        status: a.status == AnswerStatus.named
            ? StoredAnswerStatus.named
            : StoredAnswerStatus.leftOpen,
        pathId: a.pathId,
        categories: categoriesFor(catalog, a.optionIds),
        supersededBy: a.supersededBy == null
            ? null
            : storedAnswerId(sessionId, a.supersededBy!),
        createdAt: now,
      ),
    );
  }
  return CondensedSession(
    answers: answers,
    rejections: {
      for (final e in state.rejected.entries) e.key: {...e.value},
    },
    lifeSituations: {...state.lifeSituations},
  );
}

/// Früherer Wissensstand aus gespeicherten Daten (für `SessionState.prior`).
PriorKnowledge buildPriorKnowledge({
  required List<StoredAnswer> answers,
  required Map<String, Set<String>> rejections,
  required Iterable<LifeSituationEntry> lifeSituations,
}) {
  final answered = <String, List<String>>{};
  final leftOpenQuestions = <String>{};
  final named = <String>{};
  final leftOpen = <String>{};
  final occurrences = <({LifeArea area, String category, String sessionId})>[];

  final ordered = [...answers]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  for (final a in ordered) {
    if (!a.isCurrent || a.area == null || a.perspective == null) continue;
    final cell = '${a.area!.code}.${a.perspective!.code}';
    if (a.status == StoredAnswerStatus.named) {
      named.add(cell);
      if (a.questionKind == 'core') {
        final list = answered[cell] ??= [];
        list.remove(a.questionId);
        list.add(a.questionId);
      }
      for (final c in a.categories) {
        occurrences.add((area: a.area!, category: c, sessionId: a.sessionId));
      }
    } else {
      leftOpen.add(cell);
      leftOpenQuestions.add(a.questionId);
    }
  }
  return PriorKnowledge(
    answeredQuestionIds: answered,
    leftOpenQuestionIds: leftOpenQuestions,
    namedCells: named,
    leftOpenCells: leftOpen.difference(named),
    categoryOccurrences: occurrences,
    rejectedOffers: rejections,
    activeLifeSituations: {
      for (final s in lifeSituations)
        if (s.active) s.type,
    },
  );
}
