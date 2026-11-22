// Fragenauswahl: R10–R12 (NF §10) und Auswahl unter den Kernfragen einer
// Zelle (Plan §4.5). Reine Funktionen; sie verändern den Zustand nicht.

import '../model/catalog.dart';
import '../model/vocabulary.dart';
import 'config.dart';
import 'derive.dart';
import 'state.dart';

/// Natürliche Übergänge je Perspektive (RM §3, Tabellenreihenfolge).
const Map<Perspective, List<Perspective>> naturalTransitions = {
  Perspective.situation: [Perspective.experience, Perspective.needs],
  Perspective.experience: [Perspective.needs, Perspective.resources],
  Perspective.needs: [Perspective.resources, Perspective.direction],
  Perspective.valuesMotives: [Perspective.tensions, Perspective.direction],
  Perspective.resources: [Perspective.direction],
  Perspective.tensions: [Perspective.valuesMotives],
  Perspective.direction: [],
};

/// Rückfallreihenfolge: TXT-Standardpfad 13.2.
const List<Perspective> standardPath = [
  Perspective.situation,
  Perspective.experience,
  Perspective.needs,
  Perspective.valuesMotives,
  Perspective.resources,
  Perspective.direction,
];

/// Wählt eine Kernfrage der Zelle (Plan §4.5).
///
/// [isStart]: Ausgangsfrage des Fadens. Beim ersten Besuch einer Zelle ist
/// sie die Kernfrage mit `rank 0` (NF §5.3); Ausnahme A4: Energiequellen
/// (NF §5.4).
Question? selectCoreQuestion(
  Catalog catalog,
  SessionState s,
  LifeArea area,
  Perspective perspective, {
  bool isStart = false,
}) {
  var pool = catalog
      .coreQuestions(area, perspective)
      .where((q) => !q.followUp && !s.askedQuestionIds.contains(q.id))
      .toList();
  if (pool.isEmpty) return null;

  final cell = cellKey(area, perspective);

  // Rückkehr: eine früher nie beantwortete Kernfrage, sonst die am längsten
  // zurückliegende.
  if (s.prior.namedCells.contains(cell)) {
    final answered = s.prior.answeredQuestionIds[cell] ?? const <String>[];
    final fresh = pool.where((q) => !answered.contains(q.id)).toList();
    if (fresh.isNotEmpty) {
      pool = fresh;
    } else {
      pool.sort(
        (a, b) => answered.indexOf(a.id).compareTo(answered.indexOf(b.id)),
      );
      return pool.first;
    }
  }
  // Nach „offen lassen“ in einer früheren Sitzung: andere Formulierung.
  if (s.prior.leftOpenCells.contains(cell)) {
    final other = pool
        .where((q) => !s.prior.leftOpenQuestionIds.contains(q.id))
        .toList();
    if (other.isNotEmpty) pool = other;
  }

  // Kontext aus der Methodik: A4 beginnt mit Energiequellen und -räubern
  // (NF §5.4). Sonst hat beim ersten Besuch die Kernfrage mit Optionen
  // Vorrang: Weitere Kernfragen sind Freitextfragen ohne Metadaten, und
  // Free wertet Freitext nicht aus (Plan §4.5, Präzisierung 6).
  final preferences = <QuestionFocus>[
    if (isStart && s.concern == Concern.a4SelfKnowledge) QuestionFocus.energy,
  ];
  for (final focus in preferences) {
    final matching = pool.where((q) => q.focus.contains(focus)).toList();
    if (matching.isNotEmpty) {
      pool = matching;
      break;
    }
  }
  pool.sort((a, b) => (a.rank ?? 0).compareTo(b.rank ?? 0));
  return pool.first;
}

/// Ein Vertiefungskandidat.
final class DeepeningChoice {
  const DeepeningChoice({
    required this.pathId,
    required this.questionId,
    required this.cursor,
    required this.problem,
    required this.answerId,
    this.tensionKey,
  });

  final String pathId;
  final String questionId;

  /// Index der Frage im Pfad.
  final int cursor;

  /// Problemvertiefung: die auslösende Antwort trägt ein Belastungssignal.
  final bool problem;
  final String answerId;
  final String? tensionKey;
}

/// Erlaubnis für eine Vertiefung (Belastung, Spannung einmal, B3-Spannung).
bool deepeningAllowed(
  Catalog catalog,
  SessionState s,
  ThreadState t,
  DeepeningChoice c, {
  required bool explicit,
}) {
  final question = catalog.question(c.questionId);
  if (question == null || s.askedQuestionIds.contains(c.questionId)) {
    return false;
  }
  if (c.tensionKey != null &&
      c.cursor == 0 &&
      s.deepenedTensionKeys.contains(c.tensionKey)) {
    return false;
  }
  if (explicit) return true;
  // B3: keine Problemvertiefung, keine Spannungsfrage, keine Schutzprüfung
  // ohne Wahl (NF §8.3, T6).
  if (t.burdenLevel >= 3 &&
      (c.problem || question.perspective == Perspective.tensions)) {
    return false;
  }
  if (c.problem && question.kind != QuestionKind.safety) {
    return problemDeepeningAllowed(t);
  }
  if (question.isWhyQuestion && t.whyStreak >= 2) return false;
  return true;
}

/// Erste Frage eines noch ungenutzten Pfads der Antwort [answer].
/// „Ergiebigste“ Option: zuerst ein ausgelöstes Spannungspaar, dann die
/// Optionen in der gewählten Reihenfolge.
List<DeepeningChoice> deepeningCandidates(
  Catalog catalog,
  SessionState s,
  ThreadState t,
  AnswerRecord answer,
) {
  if (answer.status != AnswerStatus.named || !answer.isCurrent) return const [];
  final result = <DeepeningChoice>[];
  final options = optionsOf(catalog, answer);

  // Spannungspaar mit beiden Polen im Faden (TXT 3.5, 4.5).
  if (answer.perspective == Perspective.valuesMotives) {
    for (final pair in _pairsWithBothPoles(catalog, s)) {
      for (final path in catalog.paths) {
        if (path.triggerTensionPair == pair &&
            path.area == t.area &&
            !t.usedPathIds.contains(path.id)) {
          result.add(
            DeepeningChoice(
              pathId: path.id,
              questionId: path.questionIds.first,
              cursor: 0,
              problem: false,
              answerId: answer.id,
              tensionKey: 'pair:${pair.code}',
            ),
          );
        }
      }
    }
  }
  for (final o in options) {
    final pathId = o.deepeningPathId;
    if (pathId == null || t.usedPathIds.contains(pathId)) continue;
    final path = catalog.path(pathId);
    if (path == null || path.questionIds.isEmpty) continue;
    final tension = o.tensions.isNotEmpty
        ? 'pair:${o.tensions.first.pair.code}'
        : (answer.perspective == Perspective.tensions
              ? 'option:${o.id}'
              : null);
    result.add(
      DeepeningChoice(
        pathId: pathId,
        questionId: path.questionIds.first,
        cursor: 0,
        problem: o.burden != BurdenTag.none,
        answerId: answer.id,
        tensionKey: answer.perspective == Perspective.tensions ? tension : null,
      ),
    );
  }
  return result;
}

Set<TensionPair> _pairsWithBothPoles(Catalog catalog, SessionState s) {
  final index = s.current;
  if (index == null) return const {};
  final a = <TensionPair>{};
  final b = <TensionPair>{};
  for (final answer in threadAnswers(s, index)) {
    if (answer.status != AnswerStatus.named) continue;
    for (final o in optionsOf(catalog, answer)) {
      for (final t in o.tensions) {
        if (t.pole == TensionPole.a) a.add(t.pair);
        if (t.pole == TensionPole.b) b.add(t.pair);
      }
    }
  }
  return a.intersection(b);
}

/// Nächste Frage des aktiven Pfads.
DeepeningChoice? activePathNext(
  Catalog catalog,
  SessionState s,
  ThreadState t,
) {
  final pathId = t.activePathId;
  if (pathId == null) return null;
  final path = catalog.path(pathId);
  if (path == null || t.pathCursor >= path.questionIds.length) return null;
  return DeepeningChoice(
    pathId: pathId,
    questionId: path.questionIds[t.pathCursor],
    cursor: t.pathCursor,
    problem: t.activePathProblem,
    answerId: t.activePathOrigin ?? '',
  );
}

/// Ergebnis der Fragenwahl.
final class QuestionChoice {
  const QuestionChoice.question(PendingQuestion this.question)
    : kernBecameProvisional = false;
  const QuestionChoice.none({this.kernBecameProvisional = false})
    : question = null;

  final PendingQuestion? question;

  /// R11 fand keine Kernfrage mehr: Kern wird vorläufig (→ W1).
  final bool kernBecameProvisional;
}

/// R10–R12 (NF §10, §11 `frage_wählen`).
QuestionChoice chooseQuestion(
  Catalog catalog,
  SessionState s,
  EngineConfig config, {
  required bool explicit,
}) {
  final t = s.thread;
  if (t == null) return const QuestionChoice.none();
  final isStart = !t.startQuestionAsked;
  final hasBudget = isStart || budgetFree(t, config);

  // R10 Erste Vertiefung.
  if (t.kern == KernStatus.incomplete && t.deepenings == 0 && hasBudget) {
    final last = t.lastAnswerId == null ? null : s.answer(t.lastAnswerId!);
    if (last != null) {
      for (final c in deepeningCandidates(catalog, s, t, last)) {
        if (deepeningAllowed(catalog, s, t, c, explicit: explicit)) {
          return QuestionChoice.question(_pathQuestion(catalog, c, isStart));
        }
      }
    }
  }

  // R11 Kernlücke.
  if (t.kern == KernStatus.incomplete) {
    if (!hasBudget) return const QuestionChoice.none();
    final q = kernQuestion(catalog, s, t, isStart: isStart);
    if (q != null) return QuestionChoice.question(q);
    return const QuestionChoice.none(kernBecameProvisional: true);
  }

  // R12 Im Budget weiterfragen.
  if (!hasBudget) return const QuestionChoice.none();
  final next = activePathNext(catalog, s, t);
  if (next != null &&
      deepeningAllowed(catalog, s, t, next, explicit: explicit)) {
    return QuestionChoice.question(_pathQuestion(catalog, next, isStart));
  }
  final last = t.lastAnswerId == null ? null : s.answer(t.lastAnswerId!);
  if (last != null) {
    for (final c in deepeningCandidates(catalog, s, t, last)) {
      if (deepeningAllowed(catalog, s, t, c, explicit: explicit)) {
        return QuestionChoice.question(_pathQuestion(catalog, c, isStart));
      }
    }
  }
  final p = nextTransition(
    catalog,
    s,
    t,
    includeTensions: explicit || t.burdenLevel < 3,
  );
  if (p != null) {
    final q = selectCoreQuestion(catalog, s, t.area, p);
    if (q != null) {
      return QuestionChoice.question(
        PendingQuestion(
          questionId: q.id,
          role: QuestionRole.core,
          countsToBudget: !isStart,
          perspective: p,
          variant: _variantFor(s, q),
        ),
      );
    }
  }
  return const QuestionChoice.none();
}

PendingQuestion _pathQuestion(
  Catalog catalog,
  DeepeningChoice c,
  bool isStart,
) {
  final q = catalog.question(c.questionId)!;
  final safety = q.kind == QuestionKind.safety;
  return PendingQuestion(
    questionId: q.id,
    role: safety ? QuestionRole.safety : QuestionRole.path,
    countsToBudget: !isStart && !safety,
    perspective: q.perspective,
    pathId: c.pathId,
    problemDeepening: c.problem && !safety,
    tensionKey: c.cursor == 0 ? c.tensionKey : null,
  );
}

/// R11: Hauptperspektive → Werte-Übernahme → Ausweichperspektive (NF §7).
PendingQuestion? kernQuestion(
  Catalog catalog,
  SessionState s,
  ThreadState t, {
  required bool isStart,
}) {
  final kern = computeKern(t);
  if (kern == KernStatus.complete) return null;
  final lage =
      t.field(Perspective.situation) == FieldStatus.named ||
      t.bridgeAnswerId != null ||
      t.lifeSituationLage != null ||
      t.field(Perspective.experience) == FieldStatus.named;

  final List<Perspective> order;
  if (!lage) {
    order = s.concern == Concern.a4SelfKnowledge
        ? [Perspective.experience, Perspective.situation]
        : [Perspective.situation, Perspective.experience];
  } else {
    final valuesFirst =
        s.concern == Concern.a3TurningPoint ||
        s.concern == Concern.a4SelfKnowledge ||
        t.area == LifeArea.meaning;
    order = valuesFirst
        ? [Perspective.valuesMotives, Perspective.needs]
        : [Perspective.needs, Perspective.valuesMotives];
  }

  for (var i = 0; i < order.length; i++) {
    final p = order[i];
    if (t.attempted.contains(p)) {
      // Ausweichperspektive nur, wenn die Hauptperspektive nicht benannt
      // wurde (offen gelassen oder übersprungen).
      if (t.field(p) == FieldStatus.named) return null;
      continue;
    }
    if (p == Perspective.valuesMotives && !t.valueTakeoverAsked) {
      final value = valueFromOtherThread(catalog, s);
      if (value != null) {
        return PendingQuestion(
          questionId: 'q.confirm.value',
          role: QuestionRole.valueTakeover,
          countsToBudget: false,
          perspective: Perspective.valuesMotives,
          params: {'value': value},
        );
      }
    }
    final q = selectCoreQuestion(catalog, s, t.area, p, isStart: isStart);
    if (q == null) continue;
    return PendingQuestion(
      questionId: q.id,
      role: QuestionRole.core,
      countsToBudget: !isStart,
      perspective: p,
      variant: _variantFor(s, q),
    );
  }
  return null;
}

/// Ein in dieser Sitzung in einem anderen Bereich benannter Wert (NF §7).
String? valueFromOtherThread(Catalog catalog, SessionState s) {
  for (final a in s.answers.reversed) {
    if (!a.isNamed || a.threadIndex == null || a.threadIndex == s.current) {
      continue;
    }
    if (a.perspective != Perspective.valuesMotives) continue;
    for (final o in optionsOf(catalog, a)) {
      if (o.values.isNotEmpty &&
          !o.isOther &&
          o.protection == ProtectionTag.none) {
        return o.label;
      }
    }
  }
  return null;
}

LifeSituationType? _variantFor(SessionState s, Question q) {
  for (final situation in s.lifeSituations) {
    if (q.variants.containsKey(situation)) return situation;
  }
  return null;
}

/// Erster freier natürlicher Übergang, sonst Standardpfad (NF §10).
/// Ab B1 (oder `sensibel`) stehen Ressourcen vorn (NF §8.3, §9.5).
Perspective? nextTransition(
  Catalog catalog,
  SessionState s,
  ThreadState t, {
  bool includeTensions = true,
  bool fallback = true,
}) {
  bool free(Perspective p) =>
      t.field(p) == FieldStatus.empty &&
      !t.attempted.contains(p) &&
      (includeTensions || p != Perspective.tensions) &&
      selectCoreQuestion(catalog, s, t.area, p) != null;

  final last = t.lastPerspective;
  if (last != null) {
    var candidates = [...?naturalTransitions[last]];
    if (t.sensitive || t.burdenLevel >= 3) {
      // „Ressourcen zuerst“ (NF §8.4, §8.3 B3).
      candidates = [
        Perspective.resources,
        ...candidates.where((p) => p != Perspective.resources),
      ];
    } else if (t.burdenLevel >= 1 &&
        candidates.contains(Perspective.tensions)) {
      // „Ressourcen vor Spannungen“ (NF §8.3 B1/B2, §10).
      final i = candidates.indexOf(Perspective.tensions);
      candidates = [
        ...candidates.take(i).where((p) => p != Perspective.resources),
        Perspective.resources,
        ...candidates.skip(i).where((p) => p != Perspective.resources),
      ];
    }
    for (final p in candidates) {
      if (free(p)) return p;
    }
  }
  if (!fallback) return null;
  for (final p in standardPath) {
    if (free(p)) return p;
  }
  return null;
}
