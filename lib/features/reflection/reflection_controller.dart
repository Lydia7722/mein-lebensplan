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
import '../../reflection/model/catalog.dart';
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
  });

  final bool loading;
  final String? sessionId;
  final SessionState? session;
  final Reaction? reaction;

  /// `false`, wenn die Datenbank nicht verfügbar ist (die Reflexion läuft
  /// dann ohne Speicherung weiter).
  final bool persistenceAvailable;
  final String? errorMessage;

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
  }) => ReflectionViewState(
    loading: loading ?? this.loading,
    sessionId: sessionId ?? this.sessionId,
    session: session ?? this.session,
    reaction: reaction ?? this.reaction,
    persistenceAvailable: persistenceAvailable ?? this.persistenceAvailable,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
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
