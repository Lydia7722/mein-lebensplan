import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/local_state_repository.dart';

/// Eine einzelne festgehaltene Beobachtung — ersetzt das frühere einzelne,
/// bei jeder Änderung überschriebene Reflexionsfeld durch eine echte
/// Historie einzelner Einträge (Voraussetzung für einen Rückblick, siehe
/// [DevelopmentScreen]). Keine KI, keine erzeugte Erkenntnis — der Inhalt
/// stammt entweder direkt vom Nutzer (freier Text) oder von einer
/// abgehakten Möglichkeit/Frage aus „Meine Wege" (MASTER_SPEC.md
/// Abschnitt 29 bleibt der KI-Insight-Engine vorbehalten).
class Observation {
  const Observation({
    required this.id,
    required this.text,
    required this.createdAt,
    this.sourceId,
    this.sourceLabel,
  });

  final String id;
  final String text;
  final DateTime createdAt;

  /// Stabile Referenz auf die abgehakte Möglichkeit/Frage (z. B.
  /// `entschleunigung.experiment.0`) — ermöglicht, den Haken beim erneuten
  /// Antippen wieder zu lösen (siehe [ObservationsNotifier.toggleFromSource]).
  /// `null` bei frei eingegebenen Beobachtungen.
  final String? sourceId;

  /// Titel des Wegs, aus dem diese Beobachtung stammt (z. B.
  /// „Entschleunigung") — nur zur Einordnung beim späteren Lesen, keine
  /// zusätzliche Funktion. `null` bei frei eingegebenen Beobachtungen.
  final String? sourceLabel;
}

final initialObservationsProvider = Provider<List<Observation>>((ref) {
  return const [];
});

/// Hält die Liste bisheriger Beobachtungen und persistiert jede Änderung
/// geräteintern über [LocalStateRepository]. Neue Beobachtungen werden
/// angehängt, nicht überschrieben — das ist der zentrale Unterschied zum
/// vorherigen `ReflectionNotifier`.
class ObservationsNotifier extends Notifier<List<Observation>> {
  @override
  List<Observation> build() => ref.watch(initialObservationsProvider);

  void add(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final entry = Observation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: trimmed,
      createdAt: DateTime.now(),
    );
    state = [...state, entry];
    _persist();
  }

  /// Hakt eine Möglichkeit/Frage aus „Meine Wege" ab oder löst den Haken
  /// wieder — abgehakt bedeutet: es entsteht eine Beobachtung (Frucht am
  /// Baum in „Entwicklung"); ein zweites Antippen entfernt sie wieder.
  /// [sourceId] identifiziert die Möglichkeit/Frage eindeutig und stabil,
  /// unabhängig vom Zeitpunkt.
  ///
  /// Gibt `true` zurück, wenn dadurch eine Beobachtung entstanden ist,
  /// `false`, wenn sie entfernt wurde — die aufrufende Stelle nutzt das für
  /// eine kurze Rückmeldung (Nutzerfeedback: es muss sichtbar werden, was
  /// das Abhaken bewirkt).
  bool toggleFromSource({
    required String sourceId,
    required String sourceLabel,
    required String text,
  }) {
    final existingIndex = state.indexWhere((o) => o.sourceId == sourceId);
    final added = existingIndex == -1;
    if (existingIndex != -1) {
      state = [...state]..removeAt(existingIndex);
    } else {
      state = [
        ...state,
        Observation(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
          createdAt: DateTime.now(),
          sourceId: sourceId,
          sourceLabel: sourceLabel,
        ),
      ];
    }
    _persist();
    return added;
  }

  /// Entfernt alle Beobachtungen (Profil-Slice: "Löschen von Daten").
  void clear() {
    state = const [];
    _persist();
  }

  void _persist() {
    unawaited(ref.read(localStateRepositoryProvider).saveObservations(state));
  }
}

final observationsProvider =
    NotifierProvider<ObservationsNotifier, List<Observation>>(
      ObservationsNotifier.new,
    );
