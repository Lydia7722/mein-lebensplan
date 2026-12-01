// Steuerung einer Reflexionssitzung (Plan §2.2, S4).
//
// Ablauf je Eingabe:
// 1. `ReflectionEngine.step` (reine Funktion, R0–R12)
// 2. Eingabe im Protokoll speichern (Plan §3.3)
// 3. neuen Zustand veröffentlichen
//
// Keine Geschäftslogik in Widgets: Der Screen ruft nur diese Methoden auf.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/reflection/session_condenser.dart';
import '../../data/reflection/stored_models.dart';
import '../../data/repositories/reflection_repository.dart';
import '../../reflection/engine/engine.dart';
import '../../reflection/engine/inputs.dart';
import '../../reflection/engine/reactions.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/insights/candidates.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/free_text.dart';
import '../../reflection/model/vocabulary.dart';
import '../possibilities/experiment.dart';
import 'insight_presentation.dart';
import 'reflection_providers.dart';

@immutable
final class ReflectionViewState {
  const ReflectionViewState({
    this.loading = false,
    this.sessionId,
    this.session,
    this.reaction,
    this.persistenceAvailable = true,
    this.errorMessage,
    this.ownInsightSaved = false,
    this.savedInsights = const [],
    this.nextStep,
    this.experimentThreads = const {},
  });

  final bool loading;
  final String? sessionId;
  final SessionState? session;
  final Reaction? reaction;

  /// `false`, wenn die Datenbank nicht verfügbar ist (die Reflexion läuft
  /// dann ohne Speicherung weiter).
  final bool persistenceAvailable;
  final String? errorMessage;

  /// Typ F beim Abschluss gespeichert.
  final bool ownInsightSaved;

  /// In dieser Sitzung festgehaltene Erkenntnisse (für die Zusammenfassung).
  final List<String> savedInsights;

  /// In dieser Sitzung geplantes Experiment (kleiner nächster Schritt, U2).
  final String? nextStep;

  /// Fäden (Index, -1 ohne Faden), in denen ein Versuch festgehalten wurde:
  /// Dort wird „Möglichkeiten anschauen“ nicht erneut angeboten
  /// (PO-Entscheidung 2026-12-01).
  final Set<int> experimentThreads;

  bool get isIdle => session == null && !loading;

  /// Schutzmodus aktiv; der Nutzer entscheidet über das Speichern.
  bool get awaitingProtectionDecision =>
      session?.protectionMode == true && reaction is ProtectionMode;

  ReflectionViewState copyWith({
    bool? loading,
    String? sessionId,
    SessionState? session,
    Reaction? reaction,
    bool? persistenceAvailable,
    String? errorMessage,
    bool clearError = false,
    bool? ownInsightSaved,
    List<String>? savedInsights,
    String? nextStep,
    Set<int>? experimentThreads,
  }) => ReflectionViewState(
    loading: loading ?? this.loading,
    sessionId: sessionId ?? this.sessionId,
    session: session ?? this.session,
    reaction: reaction ?? this.reaction,
    persistenceAvailable: persistenceAvailable ?? this.persistenceAvailable,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    ownInsightSaved: ownInsightSaved ?? this.ownInsightSaved,
    savedInsights: savedInsights ?? this.savedInsights,
    nextStep: nextStep ?? this.nextStep,
    experimentThreads: experimentThreads ?? this.experimentThreads,
  );
}

final class ReflectionController extends Notifier<ReflectionViewState> {
  @override
  ReflectionViewState build() => const ReflectionViewState();

  ReflectionRepository get _repo => ref.read(reflectionRepositoryProvider);

  Future<(ReflectionEngine, Catalog)> _engine() async {
    final engine = await ref.read(reflectionEngineProvider.future);
    return (engine, engine.catalog);
  }

  /// Neue Sitzung (offener oder direkter Einstieg).
  Future<void> start(StartSession input) async {
    state = const ReflectionViewState(loading: true);
    final (engine, _) = await _engine();
    var persistence = true;
    String? sessionId;
    PriorKnowledge prior = PriorKnowledge.empty;
    try {
      prior = await _repo.loadPriorKnowledge();
      sessionId = await _repo.startSession();
    } catch (_) {
      persistence = false;
    }
    final step = engine.step(SessionState(prior: prior), input);
    state = ReflectionViewState(
      sessionId: sessionId,
      session: step.state,
      reaction: step.reaction,
      persistenceAvailable: persistence,
    );
    await _persist(input);
  }

  /// Setzt eine pausierte oder unterbrochene Sitzung fort (NF §14).
  Future<void> resume(String sessionId) async {
    state = const ReflectionViewState(loading: true);
    final (engine, _) = await _engine();
    final log = await _repo.loadInputs(sessionId);
    if (log.isEmpty) {
      state = const ReflectionViewState();
      return;
    }
    // Der frühere Wissensstand wird beim Fortsetzen neu geladen; eine
    // in der Zwischenzeit beendete andere Sitzung fließt dadurch ein.
    final prior = await _repo.loadPriorKnowledge();
    final replayed = engine.replay(log, prior: prior);
    state = ReflectionViewState(
      sessionId: sessionId,
      session: replayed.state,
      reaction: replayed.reaction,
    );
    await _repo.setSessionStatus(sessionId, SessionStatus.active);
    if (replayed.reaction is SessionPaused || replayed.state.paused) {
      await send(const ResumeSession());
    }
  }

  /// Verwirft die offene Sitzung nicht, sondern schließt sie ab (die
  /// Antworten bleiben) und beginnt neu (NF §14 „neu beginnen“).
  Future<void> closeOpenAndStartNew(
    String sessionId,
    StartSession input,
  ) async {
    final (engine, catalog) = await _engine();
    final log = await _repo.loadInputs(sessionId);
    if (log.isNotEmpty) {
      final replayed = engine.replay(
        log,
        prior: await _repo.loadPriorKnowledge(),
      );
      await _repo.condenseSession(
        sessionId,
        condenseSession(
          catalog,
          replayed.state,
          sessionId: sessionId,
          now: DateTime.now(),
        ),
        keepAnswers: !replayed.state.protectionMode,
        finalStatus: SessionStatus.closed,
      );
    } else {
      await _repo.setSessionStatus(sessionId, SessionStatus.closed);
    }
    await start(input);
  }

  /// Wendet eine Eingabe an.
  Future<void> send(ReflectionInput input) async {
    final session = state.session;
    if (session == null) return;
    final (engine, catalog) = await _engine();
    final ReflectionStep step;
    try {
      step = engine.step(session, input);
    } on ReflectionInputError catch (e) {
      state = state.copyWith(errorMessage: e.message.toString());
      return;
    }
    state = state.copyWith(
      session: step.state,
      reaction: step.reaction,
      clearError: true,
    );
    await _persist(input);

    final id = state.sessionId;
    if (id == null || !state.persistenceAvailable) return;
    try {
      switch (step.reaction) {
        case SessionPaused():
          await _repo.setSessionStatus(id, SessionStatus.paused);
        case SessionClosed() when !step.state.protectionMode:
          await _repo.condenseSession(
            id,
            condenseSession(
              catalog,
              step.state,
              sessionId: id,
              now: DateTime.now(),
            ),
            keepAnswers: true,
            finalStatus: SessionStatus.closed,
          );
        case ProtectionMode():
          await _repo.setSessionStatus(id, SessionStatus.protection);
        default:
          break;
      }
    } catch (_) {
      state = state.copyWith(persistenceAvailable: false);
    }
  }

  /// Schutzmodus beenden (Plan §5.5): Gespeichert wird nur mit
  /// ausdrücklicher Zustimmung.
  Future<void> endProtection({required bool keepAnswers}) async {
    final session = state.session;
    if (session == null || !session.protectionMode) return;
    final (_, catalog) = await _engine();
    await send(const Control(ControlKind.close));
    final id = state.sessionId;
    if (id == null || !state.persistenceAvailable) return;
    try {
      await _repo.condenseSession(
        id,
        condenseSession(
          catalog,
          state.session!,
          sessionId: id,
          now: DateTime.now(),
        ),
        keepAnswers: keepAnswers,
        finalStatus: SessionStatus.protection,
      );
    } catch (_) {
      state = state.copyWith(persistenceAvailable: false);
    }
  }

  /// Beendet den Erkenntnisablauf (EL §6.2). [status] `null` = verworfen.
  /// [text] ersetzt den Vorschlag (Status „verändert“) bzw. ist die eigene
  /// Formulierung (Typ D).
  Future<void> finishInsight(
    InsightPresentation p, {
    InsightStatus? status,
    String? text,
  }) async {
    final id = state.sessionId;
    if (status != null && id != null && state.persistenceAvailable) {
      try {
        if (p.type == InsightType.a) {
          await _repo.addBringAlong(
            BringAlongItem(
              id: '$id/${p.candidate.key}',
              text: text ?? p.statement,
              group: 'strengths',
              sourceAnswerId: p.candidate.answerIds.isEmpty
                  ? null
                  : storedAnswerId(id, p.candidate.answerIds.first),
              createdAt: DateTime.now(),
            ),
          );
        } else {
          await _repo.saveInsight(
            StoredInsight(
              id: '$id/${p.candidate.key}',
              type: p.type.name.toUpperCase(),
              status: status,
              text: text ?? p.statement,
              basisAnswerIds: [
                for (final a in p.candidate.answerIds) storedAnswerId(id, a),
              ],
              areas: {
                for (final a in p.candidate.answerIds)
                  ?state.session?.answer(a)?.area,
              }.toList(),
              createdAt: DateTime.now(),
              confirmedAt: DateTime.now(),
              sessionId: id,
            ),
          );
        }
      } catch (_) {
        state = state.copyWith(persistenceAvailable: false);
      }
    }
    if (status != null && p.type != InsightType.a) {
      state = state.copyWith(
        savedInsights: [...state.savedInsights, text ?? p.statement],
      );
    }
    await send(
      FlowFinished(
        status == null ? FlowOutcome.rejected : FlowOutcome.completed,
      ),
    );
  }

  /// Beendet den Möglichkeitenablauf (MÖ §2.2, §5). [experiment] wird
  /// gespeichert und erscheint als kleiner nächster Schritt in der
  /// Zusammenfassung (U2). [enough] = „Die Erkenntnis reicht mir“ (gilt als
  /// abgelehnt, NF §9.6); sonst endet der Ablauf regulär (W5).
  Future<void> finishPossibilities({
    Experiment? experiment,
    bool enough = false,
  }) async {
    if (experiment != null) await saveExperiment(experiment);
    await send(
      FlowFinished(enough ? FlowOutcome.rejected : FlowOutcome.completed),
    );
  }

  /// Beendet eine Hilfeführung (NF §13, Endpunkt → W9). Antworten aus der
  /// Führung werden nicht gespeichert; nur [keepText] („eigene Worte
  /// festhalten“, 13.3) wird auf ausdrücklichen Wunsch als eigene
  /// Erkenntnis abgelegt. [area] beginnt einen Faden (13.1). [answerText]
  /// zählt für die ursprüngliche Frage (13.2).
  Future<void> finishHelp({
    LifeArea? area,
    String? keepText,
    String? answerText,
  }) async {
    final session = state.session;
    if (keepText != null && session != null) {
      state = state.copyWith(savedInsights: [...state.savedInsights, keepText]);
      final id = state.sessionId;
      if (id != null && state.persistenceAvailable) {
        try {
          await _repo.saveInsight(
            StoredInsight(
              id: '$id/H${session.helpFlowsCompleted}',
              type: 'F',
              status: InsightStatus.confirmed,
              text: keepText,
              basisAnswerIds: const [],
              areas: [?session.thread?.area],
              createdAt: DateTime.now(),
              confirmedAt: DateTime.now(),
              sessionId: id,
            ),
          );
        } catch (_) {
          state = state.copyWith(persistenceAvailable: false);
        }
      }
    }
    await send(
      FlowFinished(
        FlowOutcome.completed,
        selectedArea: area,
        answerText: answerText == null ? null : FreeText.fromUser(answerText),
      ),
    );
  }

  /// Ein kleiner Versuch innerhalb einer Hilfeführung (13.3, 13.6), ohne
  /// den Ablauf zu beenden (NF 16.4 Schritt 6).
  Future<void> saveExperiment(Experiment experiment) async {
    final withSession = experiment.copyWith(
      area: experiment.area ?? state.session?.thread?.area,
      sessionId: state.sessionId,
    );
    state = state.copyWith(
      nextStep: experiment.what,
      experimentThreads: {
        ...state.experimentThreads,
        state.session?.current ?? -1,
      },
    );
    if (!state.persistenceAvailable) return;
    try {
      await _repo.saveExperiment(withSession.toStored(DateTime.now()));
    } catch (_) {
      state = state.copyWith(persistenceAvailable: false);
    }
  }

  /// „Was ich mitbringe“ (RM §5): nur auf ausdrücklichen Wunsch.
  Future<void> addBringAlong(String text, BringAlongGroup group) async {
    final id = state.sessionId ?? 'x';
    try {
      await _repo.addBringAlong(
        BringAlongItem(
          id: '$id/M${DateTime.now().microsecondsSinceEpoch}',
          text: text,
          group: group.code,
          createdAt: DateTime.now(),
        ),
      );
    } catch (_) {
      state = state.copyWith(persistenceAvailable: false);
    }
  }

  /// Beendet einen Erkenntnisablauf ohne Speichern, wenn die Grundlage nicht
  /// mehr besteht (Plan §6.4). Gilt nicht als Ablehnung.
  Future<void> abandonInsight() =>
      send(const FlowFinished(FlowOutcome.completed));

  /// Eigene Erkenntnis beim Abschluss (Typ F, NF §14: „Möchtest du etwas
  /// festhalten?“).
  Future<void> keepOwnInsight(String text) async {
    final id = state.sessionId;
    final session = state.session;
    if (session == null) return;
    state = state.copyWith(
      ownInsightSaved: true,
      savedInsights: [...state.savedInsights, text],
    );
    if (id == null || !state.persistenceAvailable) return;
    try {
      await _repo.saveInsight(
        StoredInsight(
          id: '$id/F',
          type: 'F',
          status: InsightStatus.confirmed,
          text: text,
          basisAnswerIds: const [],
          areas: [for (final t in session.threads) t.area],
          createdAt: DateTime.now(),
          confirmedAt: DateTime.now(),
          sessionId: id,
        ),
      );
    } catch (_) {
      state = state.copyWith(persistenceAvailable: false);
    }
  }

  /// Zurück in den Ruhezustand (nach dem Abschluss).
  void reset() => state = const ReflectionViewState();

  Future<void> _persist(ReflectionInput input) async {
    final id = state.sessionId;
    if (id == null || !state.persistenceAvailable) return;
    try {
      await _repo.appendInput(id, input);
    } catch (_) {
      state = state.copyWith(persistenceAvailable: false);
    }
  }
}

final reflectionControllerProvider =
    NotifierProvider<ReflectionController, ReflectionViewState>(
      ReflectionController.new,
    );

/// Offene (pausierte oder unterbrochene) Sitzung für „Heute“ (NF §14).
final openReflectionSessionProvider = FutureProvider<StoredSession?>((
  ref,
) async {
  try {
    return await ref.watch(reflectionRepositoryProvider).latestOpenSession();
  } catch (_) {
    return null;
  }
});
