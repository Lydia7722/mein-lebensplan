import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/development/development_state.dart';
import '../../features/onboarding/onboarding_state.dart';

/// Repository für die rein lokale, geräteinterne Persistenz des bisherigen
/// Lebenskompass-Stands, als interessant markierter Wege und der
/// festgehaltenen Beobachtungen.
///
/// Bewusst getrennt von `AuthRepository`/Supabase: Diese Daten sind aktuell
/// nicht an eine Nutzeridentität gebunden. Der passwordlose E-Mail-Login ist
/// laut DECISIONS.md ADR-009 ("Magic Link vs. OTP inkl. Recovery-Flow") noch
/// bewusst offen — echte Backend-Persistenz mit RLS würde diese Entscheidung
/// faktisch vorwegnehmen. Bis ADR-009 final entschieden ist, überlebt der
/// Zustand hier nur einen App-Neustart auf demselben Gerät, nicht einen
/// Geräte- oder Account-Wechsel.
abstract class LocalStateRepository {
  Future<OnboardingState> loadOnboarding();
  Future<void> saveOnboarding(OnboardingState state);

  Future<Set<String>> loadInterestedPaths();
  Future<void> saveInterestedPaths(Set<String> ids);

  Future<List<Observation>> loadObservations();
  Future<void> saveObservations(List<Observation> observations);

  /// Löscht alle hier gespeicherten Daten und wartet, bis das abgeschlossen
  /// ist („Alle Angaben zurücksetzen“, ADR-019).
  Future<void> clearAll();

  /// Markierung für ein begonnenes, noch nicht abgeschlossenes Zurücksetzen.
  /// Sie macht das Zurücksetzen absturzsicher (`FullReset`).
  Future<bool> isResetPending();
  Future<void> setResetPending(bool pending);

  /// Kleine Einstellungen (S9); werden mit [clearAll] gelöscht.
  Future<bool> loadFlag(LocalFlag flag);
  Future<void> setFlag(LocalFlag flag, bool value);
}

/// Einmalige Markierungen der Oberfläche.
enum LocalFlag {
  /// Willkommen gesehen; der Einstieg erscheint nicht erneut (P6).
  welcomeSeen,

  /// Hinweis „Dein erster Kompass: übernehmen oder löschen“ entschieden (P4).
  legacyCompassDecided,
}

/// Sicherer Standardwert für Kontexte ohne explizites Override (z. B.
/// bestehende Widget-Tests, die sich nicht für Persistenz interessieren):
/// hält Daten ausschließlich im Prozessspeicher, ohne Fehler zu werfen.
/// Für echte Persistenz überschreibt `main.dart` [localStateRepositoryProvider]
/// mit `SharedPreferencesLocalStateRepository`.
class _TransientLocalStateRepository implements LocalStateRepository {
  final Set<LocalFlag> _flags = {};

  @override
  Future<bool> loadFlag(LocalFlag flag) async => _flags.contains(flag);

  @override
  Future<void> setFlag(LocalFlag flag, bool value) async =>
      value ? _flags.add(flag) : _flags.remove(flag);

  OnboardingState _onboarding = const OnboardingState();
  Set<String> _interestedPaths = {};
  List<Observation> _observations = const [];

  @override
  Future<OnboardingState> loadOnboarding() async => _onboarding;

  @override
  Future<void> saveOnboarding(OnboardingState state) async {
    _onboarding = state;
  }

  @override
  Future<Set<String>> loadInterestedPaths() async => _interestedPaths;

  @override
  Future<void> saveInterestedPaths(Set<String> ids) async {
    _interestedPaths = ids;
  }

  @override
  Future<List<Observation>> loadObservations() async => _observations;

  @override
  Future<void> saveObservations(List<Observation> observations) async {
    _observations = observations;
  }

  bool _resetPending = false;

  @override
  Future<void> clearAll() async {
    _onboarding = const OnboardingState();
    _interestedPaths = {};
    _observations = const [];
    _flags.clear();
  }

  @override
  Future<bool> isResetPending() async => _resetPending;

  @override
  Future<void> setResetPending(bool pending) async {
    _resetPending = pending;
  }
}

final localStateRepositoryProvider = Provider<LocalStateRepository>((ref) {
  return _TransientLocalStateRepository();
});
