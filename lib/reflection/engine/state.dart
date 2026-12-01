// Gesprächsstand (NF §3) als Ergebnis der Faltung über das
// Eingabeprotokoll (Plan §3.3, §6).
//
// Der Zustand ist intern veränderlich, wird aber von `ReflectionEngine.step`
// vor jeder Änderung kopiert. Von außen verhält sich `step` dadurch wie
// eine reine Funktion.

import '../model/free_text.dart';
import '../model/vocabulary.dart';
import 'inputs.dart';
import 'reactions.dart';

/// Status eines Feldes Bereich × Perspektive (NF §3).
enum FieldStatus { empty, leftOpen, named }

/// Kernstatus (RM §3.2).
enum KernStatus { incomplete, provisional, complete }

/// Ergebnis einer Antwort.
enum AnswerStatus { named, leftOpen, skipped }

/// Herkunft eines Fadens.
enum ThreadOrigin {
  entry,
  direct,
  link,
  areaSuggestion,
  otherDirection,
  helpFlow,
}

/// Wegpunkte (NF §9.1).
enum Waypoint { w1, w2, w3, w4, w5, w6, w7, w8, w9, w10 }

/// Eine Antwort der Sitzung.
final class AnswerRecord {
  AnswerRecord({
    required this.id,
    required this.questionId,
    required this.status,
    this.threadIndex,
    this.area,
    this.perspective,
    this.optionIds = const [],
    this.freeText,
    this.pathId,
    this.supersededBy,
  });

  final String id;
  final String questionId;
  final AnswerStatus status;
  final int? threadIndex;
  final LifeArea? area;
  final Perspective? perspective;
  final List<String> optionIds;
  final FreeText? freeText;

  /// Antwort auf eine Pfadfrage.
  final String? pathId;

  /// Durch eine Korrektur ersetzt (Plan §6.4).
  String? supersededBy;

  bool get isCurrent => supersededBy == null;
  bool get isNamed => status == AnswerStatus.named && isCurrent;

  AnswerRecord copy() => AnswerRecord(
    id: id,
    questionId: questionId,
    status: status,
    threadIndex: threadIndex,
    area: area,
    perspective: perspective,
    optionIds: optionIds,
    freeText: freeText,
    pathId: pathId,
    supersededBy: supersededBy,
  );
}

/// Was gerade angezeigt wird.
sealed class Pending {
  const Pending();
}

/// Rolle einer gestellten Frage.
enum QuestionRole {
  entry,

  /// Kernfrage (Ausgangsfrage oder Erweitern).
  core,

  /// Schritt eines Vertiefungspfads.
  path,

  /// Werte-Übernahme (NF §7).
  valueTakeover,

  /// Schutzprüfung (RM §7.2).
  safety,

  /// Perspektivwechsel / Selbstdistanz.
  perspectiveChange,
}

final class PendingQuestion extends Pending {
  const PendingQuestion({
    required this.questionId,
    required this.role,
    required this.countsToBudget,
    this.perspective,
    this.pathId,
    this.problemDeepening = false,
    this.params = const {},
    this.variant,
    this.tensionKey,
  });

  final String questionId;
  final QuestionRole role;

  /// Spannung, die mit dieser Pfadfrage vertieft wird (NF §12: einmal pro
  /// Sitzung).
  final String? tensionKey;
  final bool countsToBudget;
  final Perspective? perspective;
  final String? pathId;
  final bool problemDeepening;
  final Map<String, String> params;
  final LifeSituationType? variant;
}

final class PendingOffer extends Pending {
  const PendingOffer(this.options, {this.isEntry = false});

  final List<OfferOption> options;

  /// Auswahl im Einstieg (Bereichswahl, NF §5.5). Sie ist kein Angebot nach
  /// NF §9.2 und zählt nicht für „nicht gewählt“.
  final bool isEntry;
}

final class PendingFlow extends Pending {
  const PendingFlow();
}

/// Ein Faden: ein Bereich in einer Sitzung (NF §2).
final class ThreadState {
  ThreadState({required this.area, required this.origin});

  final LifeArea area;
  final ThreadOrigin origin;

  /// Brückenangabe einer angenommenen Verknüpfung (zählt als Lage).
  String? bridgeAnswerId;

  /// Bestätigter Bezug einer Lebenssituation (zählt als Lage).
  LifeSituationType? lifeSituationLage;

  final Map<Perspective, FieldStatus> fields = {};

  /// Perspektiven, zu denen im Faden schon eine Kernfrage gestellt wurde.
  final Set<Perspective> attempted = {};
  final List<String> askedQuestionIds = [];
  final List<String> answerIds = [];

  bool startQuestionAsked = false;
  int budgetUsed = 0;
  int continuationLeft = 0;
  int deepenings = 0;
  int problemDeepenings = 0;
  final Set<String> usedPathIds = {};
  String? activePathId;
  int pathCursor = 0;

  /// Auslösende Antwort des aktiven Pfads und ob er eine Problemvertiefung
  /// ist (NF §8.1).
  String? activePathOrigin;
  bool activePathProblem = false;
  int noticeableSignals = 0;
  int highSignals = 0;
  int burdenLevel = 0;
  bool sensitive = false;
  bool linkAccepted = false;
  bool valueTakeoverAsked = false;
  bool valueTakeoverConfirmed = false;
  KernStatus kern = KernStatus.incomplete;
  bool w1Fired = false;
  Perspective? lastPerspective;
  String? lastAnswerId;
  int openSkipStreak = 0;
  int whyStreak = 0;
  DirectionTag? lastDirection;

  FieldStatus field(Perspective p) => fields[p] ?? FieldStatus.empty;

  ThreadState copy() {
    final t = ThreadState(area: area, origin: origin)
      ..bridgeAnswerId = bridgeAnswerId
      ..lifeSituationLage = lifeSituationLage
      ..startQuestionAsked = startQuestionAsked
      ..budgetUsed = budgetUsed
      ..continuationLeft = continuationLeft
      ..deepenings = deepenings
      ..problemDeepenings = problemDeepenings
      ..activePathId = activePathId
      ..pathCursor = pathCursor
      ..activePathOrigin = activePathOrigin
      ..activePathProblem = activePathProblem
      ..noticeableSignals = noticeableSignals
      ..highSignals = highSignals
      ..burdenLevel = burdenLevel
      ..sensitive = sensitive
      ..linkAccepted = linkAccepted
      ..valueTakeoverAsked = valueTakeoverAsked
      ..valueTakeoverConfirmed = valueTakeoverConfirmed
      ..kern = kern
      ..w1Fired = w1Fired
      ..lastPerspective = lastPerspective
      ..lastAnswerId = lastAnswerId
      ..openSkipStreak = openSkipStreak
      ..whyStreak = whyStreak
      ..lastDirection = lastDirection;
    t.fields.addAll(fields);
    t.attempted.addAll(attempted);
    t.askedQuestionIds.addAll(askedQuestionIds);
    t.answerIds.addAll(answerIds);
    t.usedPathIds.addAll(usedPathIds);
    return t;
  }
}

/// Dauerhafter Wissensstand aus früheren Sitzungen (nur lesend; wird in S3
/// aus der Datenbank geladen).
final class PriorKnowledge {
  const PriorKnowledge({
    this.answeredQuestionIds = const {},
    this.leftOpenQuestionIds = const {},
    this.namedCells = const {},
    this.leftOpenCells = const {},
    this.categoryOccurrences = const [],
    this.rejectedOffers = const {},
    this.activeLifeSituations = const {},
  });

  static const empty = PriorKnowledge();

  /// Je Zelle (`area.perspective`) die je beantworteten Kernfragen, älteste
  /// zuerst.
  final Map<String, List<String>> answeredQuestionIds;
  final Set<String> leftOpenQuestionIds;
  final Set<String> namedCells;
  final Set<String> leftOpenCells;

  /// Benannte Bedürfnis- und Wertekategorien früherer Sitzungen
  /// (für Typ B und Verknüpfung (b)).
  final List<({LifeArea area, String category, String sessionId})>
  categoryOccurrences;

  /// Abgelehnte Angebote mit ihren Kategorien (NF §9.6, sitzungsübergreifend).
  final Map<String, Set<String>> rejectedOffers;
  final Set<LifeSituationType> activeLifeSituations;
}

/// Stand des Einstiegs.
enum EntryStage { none, open, selfAssign, areaChoice, concernFollowUp, done }

/// Gesprächsstand einer Sitzung.
final class SessionState {
  SessionState({this.prior = PriorKnowledge.empty});

  final PriorKnowledge prior;

  bool started = false;
  bool closed = false;
  bool paused = false;
  bool protectionMode = false;
  Concern? concern;
  EntryStage entry = EntryStage.none;
  final List<ThreadState> threads = [];
  int? current;
  Pending? pending;
  Pending? beforePause;
  FlowKind? activeFlow;
  String? activeHelpFlowId;

  /// Frage, von der aus „Hilfe zur Orientierung“ gewählt wurde (NF §13.2:
  /// die Antwort zählt für die ursprüngliche Perspektive).
  PendingQuestion? helpOrigin;
  String? activeInsightKey;
  int helpFlowsCompleted = 0;
  final List<AnswerRecord> answers = [];
  final Set<String> askedQuestionIds = {};
  final Map<String, int> notChosen = {};
  final Map<String, Set<String>> rejected = {};
  final Set<String> offeredPatternKeys = {};
  final Set<String> settledInsightKeys = {};
  final Set<LifeSituationType> lifeSituations = {};
  final List<LifeArea> pendingAreas = [];
  final Set<String> deepenedTensionKeys = {};

  /// Ablehnungen früherer Sitzungen, die durch eine neue Angabe derselben
  /// Kategorie aufgehoben sind (NF §9.6).
  final Set<String> liftedPriorRejections = {};
  int answerCounter = 0;

  ThreadState? get thread => current == null ? null : threads[current!];

  SessionState copy() {
    final s = SessionState(prior: prior)
      ..started = started
      ..closed = closed
      ..paused = paused
      ..protectionMode = protectionMode
      ..concern = concern
      ..entry = entry
      ..current = current
      ..pending = pending
      ..beforePause = beforePause
      ..activeFlow = activeFlow
      ..activeHelpFlowId = activeHelpFlowId
      ..helpOrigin = helpOrigin
      ..activeInsightKey = activeInsightKey
      ..helpFlowsCompleted = helpFlowsCompleted
      ..answerCounter = answerCounter;
    s.threads.addAll(threads.map((t) => t.copy()));
    s.answers.addAll(answers.map((a) => a.copy()));
    s.askedQuestionIds.addAll(askedQuestionIds);
    s.notChosen.addAll(notChosen);
    for (final e in rejected.entries) {
      s.rejected[e.key] = {...e.value};
    }
    s.offeredPatternKeys.addAll(offeredPatternKeys);
    s.settledInsightKeys.addAll(settledInsightKeys);
    s.lifeSituations.addAll(lifeSituations);
    s.pendingAreas.addAll(pendingAreas);
    s.deepenedTensionKeys.addAll(deepenedTensionKeys);
    s.liftedPriorRejections.addAll(liftedPriorRejections);
    return s;
  }

  AnswerRecord? answer(String id) {
    for (final a in answers) {
      if (a.id == id) return a;
    }
    return null;
  }
}
