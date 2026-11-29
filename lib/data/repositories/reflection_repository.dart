// Repository für die Reflexionsdaten (ADR-018, ADR-019, Plan §3.3, §6.4).
//
// Features greifen nur über dieses Interface zu. Die Schlüsselverwaltung
// liegt getrennt in `lib/data/local/database_key.dart`.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reflection/engine/inputs.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/model/vocabulary.dart';
import '../reflection/session_condenser.dart';
import '../reflection/stored_models.dart';

/// Ergebnis einer Korrektur über Sitzungen hinweg (Plan §6.4).
final class AnswerRevisionResult {
  const AnswerRevisionResult(this.newAnswerId, this.outdatedInsightIds);

  final String newAnswerId;

  /// Bestätigte oder veränderte Erkenntnisse, deren Grundlage sich geändert
  /// hat. Sie sind jetzt `basis = outdated` und werden zur erneuten
  /// Bestätigung angeboten.
  final List<String> outdatedInsightIds;
}

abstract interface class ReflectionRepository {
  // Sitzungen und Eingabeprotokoll ------------------------------------------
  Future<String> startSession();
  Future<void> appendInput(String sessionId, ReflectionInput input);
  Future<List<ReflectionInput>> loadInputs(String sessionId);
  Future<void> setSessionStatus(String sessionId, SessionStatus status);

  /// Jüngste nicht abgeschlossene Sitzung (für „Dort weitermachen?“).
  Future<StoredSession?> latestOpenSession();

  /// Abgeschlossene Sitzungen, neueste zuerst (Zusammenfassungen im Kompass,
  /// U2).
  Future<List<StoredSession>> closedSessions();

  /// Verdichtet eine beendete Sitzung in einer Transaktion: Antworten,
  /// Ablehnungen und Lebenssituationen bleiben, das Protokoll wird gelöscht.
  /// [keepAnswers] `false`: nach einem Schutzsignal ohne Zustimmung
  /// (Plan §5.5) werden die Antworten verworfen.
  Future<void> condenseSession(
    String sessionId,
    CondensedSession condensed, {
    required bool keepAnswers,
    required SessionStatus finalStatus,
  });

  // Wissensstand --------------------------------------------------------------
  Future<List<StoredAnswer>> answers({bool currentOnly = true});

  /// Speichert Antworten direkt (z. B. Übernahme des ersten Kompasses, P4).
  Future<void> saveAnswers(List<StoredAnswer> answers);
  Future<PriorKnowledge> loadPriorKnowledge();

  /// Korrigiert eine gespeicherte Antwort. Alles Abhängige wird in einer
  /// Transaktion neu bewertet (Plan §6.4).
  Future<AnswerRevisionResult> reviseAnswer(
    String answerId, {
    required List<String> optionIds,
    required List<String> categories,
    String? freeText,
    StoredAnswerStatus status = StoredAnswerStatus.named,
  });

  // Erkenntnisse ----------------------------------------------------------------
  Future<void> saveInsight(StoredInsight insight);
  Future<void> setInsightStatus(
    String id,
    InsightStatus status, {
    String? text,
  });
  Future<void> reconfirmInsight(String id);
  Future<void> deleteInsight(String id);
  Future<List<StoredInsight>> insights();
  Future<List<InsightRevision>> insightRevisions(String id);

  // Weitere Daten -------------------------------------------------------------
  Future<void> setLifeSituation(LifeSituationType type, {required bool active});
  Future<List<LifeSituationEntry>> lifeSituations();
  Future<void> addBringAlong(BringAlongItem item);
  Future<void> removeBringAlong(String id);
  Future<List<BringAlongItem>> bringAlong();
  Future<void> saveExperiment(StoredExperiment experiment);
  Future<void> deleteExperiment(String id);
  Future<List<StoredExperiment>> experiments();

  // Bisherige Daten (P4) -----------------------------------------------------
  /// Gleicht die bisherigen SharedPreferences-Daten ab (idempotent).
  Future<void> syncLegacy(LegacySnapshot snapshot);
  Future<LegacySnapshot> legacy();

  // Export, Import, Löschen (ADR-019) ---------------------------------------
  Future<String> exportAll();

  /// Ersetzt alle Daten durch den Inhalt der Exportdatei. Prüft vollständig,
  /// bevor geschrieben wird; schreibt in einer Transaktion.
  Future<void> importAll(String exportFile);

  /// Löscht alle Reflexionsdaten vollständig, einschließlich Journal und
  /// beiseitegelegter beschädigter Dateien.
  Future<void> deleteAll();

  Future<void> close();
}

/// Platzhalter für Kontexte ohne Datenbank (bestehende Widget-Tests, oder
/// wenn die Datenbank beim Start nicht geöffnet werden konnte). Speichert
/// nichts und wirft keine Fehler bei Löschungen.
final class UnavailableReflectionRepository implements ReflectionRepository {
  const UnavailableReflectionRepository();

  Never _unavailable() =>
      throw StateError('Die Reflexionsdatenbank ist nicht verfügbar.');

  @override
  Future<void> deleteAll() async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> syncLegacy(LegacySnapshot snapshot) async {}

  @override
  Future<String> startSession() async => _unavailable();
  @override
  Future<void> appendInput(String sessionId, ReflectionInput input) async =>
      _unavailable();
  @override
  Future<List<ReflectionInput>> loadInputs(String sessionId) async =>
      _unavailable();
  @override
  Future<void> setSessionStatus(String sessionId, SessionStatus status) async =>
      _unavailable();
  @override
  Future<StoredSession?> latestOpenSession() async => null;
  @override
  Future<List<StoredSession>> closedSessions() async => const [];
  @override
  Future<void> saveAnswers(List<StoredAnswer> answers) async => _unavailable();
  @override
  Future<void> condenseSession(
    String sessionId,
    CondensedSession condensed, {
    required bool keepAnswers,
    required SessionStatus finalStatus,
  }) async => _unavailable();
  @override
  Future<List<StoredAnswer>> answers({bool currentOnly = true}) async =>
      const [];
  @override
  Future<PriorKnowledge> loadPriorKnowledge() async => PriorKnowledge.empty;
  @override
  Future<AnswerRevisionResult> reviseAnswer(
    String answerId, {
    required List<String> optionIds,
    required List<String> categories,
    String? freeText,
    StoredAnswerStatus status = StoredAnswerStatus.named,
  }) async => _unavailable();
  @override
  Future<void> saveInsight(StoredInsight insight) async => _unavailable();
  @override
  Future<void> setInsightStatus(
    String id,
    InsightStatus status, {
    String? text,
  }) async => _unavailable();
  @override
  Future<void> reconfirmInsight(String id) async => _unavailable();
  @override
  Future<void> deleteInsight(String id) async => _unavailable();
  @override
  Future<List<StoredInsight>> insights() async => const [];
  @override
  Future<List<InsightRevision>> insightRevisions(String id) async => const [];
  @override
  Future<void> setLifeSituation(
    LifeSituationType type, {
    required bool active,
  }) async => _unavailable();
  @override
  Future<List<LifeSituationEntry>> lifeSituations() async => const [];
  @override
  Future<void> addBringAlong(BringAlongItem item) async => _unavailable();
  @override
  Future<void> removeBringAlong(String id) async => _unavailable();
  @override
  Future<List<BringAlongItem>> bringAlong() async => const [];
  @override
  Future<void> saveExperiment(StoredExperiment experiment) async =>
      _unavailable();
  @override
  Future<void> deleteExperiment(String id) async => _unavailable();
  @override
  Future<List<StoredExperiment>> experiments() async => const [];
  @override
  Future<LegacySnapshot> legacy() async => const LegacySnapshot();
  @override
  Future<String> exportAll() async => _unavailable();
  @override
  Future<void> importAll(String exportFile) async => _unavailable();
}

final reflectionRepositoryProvider = Provider<ReflectionRepository>(
  (ref) => const UnavailableReflectionRepository(),
);
