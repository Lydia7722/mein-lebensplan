import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/development/development_state.dart';
import '../../features/onboarding/onboarding_state.dart';
import 'local_state_repository.dart';

/// Persistiert den Lebenskompass, als interessant markierte Wege und die
/// Beobachtungshistorie geräteintern über `shared_preferences` — kein
/// Netzwerk, kein Nutzerkonto (siehe Begründung in [LocalStateRepository]).
class SharedPreferencesLocalStateRepository implements LocalStateRepository {
  SharedPreferencesLocalStateRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _valueKey = 'local_state.compass_value';
  static const _needKey = 'local_state.compass_need';
  static const _wishKey = 'local_state.compass_wish';
  static const _interestedPathsKey = 'local_state.interested_paths';
  static const _observationsKey = 'local_state.observations';
  static const _resetPendingKey = 'local_state.reset_pending';
  static String _flagKey(LocalFlag flag) => 'local_state.flag.${flag.name}';

  @override
  Future<bool> loadFlag(LocalFlag flag) async =>
      _prefs.getBool(_flagKey(flag)) ?? false;

  @override
  Future<void> setFlag(LocalFlag flag, bool value) async {
    if (value) {
      await _prefs.setBool(_flagKey(flag), true);
    } else {
      await _prefs.remove(_flagKey(flag));
    }
  }

  @override
  Future<OnboardingState> loadOnboarding() async {
    return OnboardingState(
      value: _findOption(0, _prefs.getString(_valueKey)),
      need: _findOption(1, _prefs.getString(_needKey)),
      wish: _findOption(2, _prefs.getString(_wishKey)),
    );
  }

  @override
  Future<void> saveOnboarding(OnboardingState state) async {
    await _writeOrRemove(_valueKey, state.value?.label);
    await _writeOrRemove(_needKey, state.need?.label);
    await _writeOrRemove(_wishKey, state.wish?.label);
  }

  @override
  Future<Set<String>> loadInterestedPaths() async {
    return (_prefs.getStringList(_interestedPathsKey) ?? const []).toSet();
  }

  @override
  Future<void> saveInterestedPaths(Set<String> ids) async {
    await _prefs.setStringList(_interestedPathsKey, ids.toList());
  }

  @override
  Future<List<Observation>> loadObservations() async {
    final raw = _prefs.getStringList(_observationsKey) ?? const [];
    return raw.map(_decodeObservation).whereType<Observation>().toList();
  }

  @override
  Future<void> saveObservations(List<Observation> observations) async {
    await _prefs.setStringList(
      _observationsKey,
      observations.map(_encodeObservation).toList(),
    );
  }

  String _encodeObservation(Observation observation) {
    return jsonEncode({
      'id': observation.id,
      'text': observation.text,
      'createdAt': observation.createdAt.toIso8601String(),
      'sourceId': observation.sourceId,
      'sourceLabel': observation.sourceLabel,
    });
  }

  /// Liefert `null` statt abzustürzen, falls ein gespeicherter Eintrag aus
  /// irgendeinem Grund nicht mehr lesbar ist — eine einzelne beschädigte
  /// Beobachtung soll nie die ganze Historie unlesbar machen.
  Observation? _decodeObservation(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Observation(
        id: json['id'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        sourceId: json['sourceId'] as String?,
        sourceLabel: json['sourceLabel'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearAll() async {
    for (final key in [
      _valueKey,
      _needKey,
      _wishKey,
      _interestedPathsKey,
      _observationsKey,
    ]) {
      await _prefs.remove(key);
    }
    for (final flag in LocalFlag.values) {
      await _prefs.remove(_flagKey(flag));
    }
  }

  @override
  Future<bool> isResetPending() async =>
      _prefs.getBool(_resetPendingKey) ?? false;

  @override
  Future<void> setResetPending(bool pending) async {
    if (pending) {
      await _prefs.setBool(_resetPendingKey, true);
    } else {
      await _prefs.remove(_resetPendingKey);
    }
  }

  Future<void> _writeOrRemove(String key, String? value) {
    if (value == null) return _prefs.remove(key);
    return _prefs.setString(key, value);
  }

  /// Ordnet ein gespeichertes Label wieder der passenden [OnboardingOption]
  /// zu. Liefert `null`, wenn nichts gespeichert war oder eine gespeicherte
  /// Antwort nicht mehr unter den aktuellen Optionen existiert — statt
  /// abzustürzen, verhält sich das dann wie "noch nichts ausgewählt".
  OnboardingOption? _findOption(int step, String? label) {
    if (label == null) return null;
    for (final option in onboardingQuestions[step].options) {
      if (option.label == label) return option;
    }
    return null;
  }
}
