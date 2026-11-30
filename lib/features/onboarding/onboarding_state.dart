import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/local_state_repository.dart';

/// Eine Antwortmöglichkeit innerhalb einer Onboarding-Frage.
///
/// [phrase] ist die Formulierung, die in die regelbasierte Zusammenfassung
/// am Ende eingesetzt wird; [label] steht auf der Auswahl-Schaltfläche.
class OnboardingOption {
  const OnboardingOption(this.label, this.phrase);

  final String label;
  final String phrase;
}

class OnboardingQuestion {
  const OnboardingQuestion({required this.title, required this.options});

  final String title;
  final List<OnboardingOption> options;
}

/// Die ersten drei Onboarding-Fragen, orientiert an den Lebenskompass-Ebenen
/// "Was ist mir wichtig?" (Werte), "Was brauche ich?" (Bedürfnisse) und
/// "Was wünsche ich mir?" (Wünsche) aus MASTER_SPEC.md Abschnitt 6.
const onboardingQuestions = [
  OnboardingQuestion(
    title: 'Was ist dir in deinem Leben gerade besonders wichtig?',
    options: [
      OnboardingOption('Freiheit', 'Freiheit'),
      OnboardingOption('Sicherheit', 'Sicherheit'),
      OnboardingOption('Nähe zu anderen', 'Nähe zu anderen Menschen'),
      OnboardingOption('Wachstum', 'persönliches Wachstum'),
      OnboardingOption('Ruhe', 'Ruhe'),
      OnboardingOption('Wirkung', 'etwas zu bewirken'),
    ],
  ),
  OnboardingQuestion(
    title: 'Was brauchst du gerade am meisten?',
    options: [
      OnboardingOption('Sicherheit', 'Sicherheit'),
      OnboardingOption('Freiraum', 'Freiraum für eigene Entscheidungen'),
      OnboardingOption('Ruhe', 'Ruhe'),
      OnboardingOption('Nähe', 'Nähe zu anderen Menschen'),
      OnboardingOption('Herausforderung', 'eine echte Herausforderung'),
      OnboardingOption('Sinn', 'das Gefühl von Sinn'),
    ],
  ),
  OnboardingQuestion(
    title: 'Was wünschst du dir gerade am meisten?',
    options: [
      OnboardingOption('Mehr Zeit', 'mehr Zeit für dich zu haben'),
      OnboardingOption(
        'Beruflich etwas anderes',
        'beruflich noch einmal etwas anderes zu machen',
      ),
      OnboardingOption('Mehr Freiheit', 'mehr Freiheit in deinem Alltag'),
      OnboardingOption('Etwas erschaffen', 'etwas Eigenes zu erschaffen'),
      OnboardingOption(
        'Gesund älter werden',
        'gesund und zufrieden älter zu werden',
      ),
    ],
  ),
];

class OnboardingState {
  const OnboardingState({this.step = 0, this.value, this.need, this.wish});

  final int step;
  final OnboardingOption? value;
  final OnboardingOption? need;
  final OnboardingOption? wish;

  OnboardingState copyWith({
    int? step,
    OnboardingOption? value,
    OnboardingOption? need,
    OnboardingOption? wish,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      value: value ?? this.value,
      need: need ?? this.need,
      wish: wish ?? this.wish,
    );
  }
}

/// Ausgangszustand beim App-Start, geladen aus [LocalStateRepository] bevor
/// `runApp()` läuft (siehe `main.dart`). Eigener Provider statt fest in
/// [OnboardingNotifier.build], damit bestehende Tests ohne Override
/// weiterhin mit leerem Zustand starten.
final initialOnboardingStateProvider = Provider<OnboardingState>((ref) {
  return const OnboardingState();
});

/// Hält die Antworten während des Onboarding-Flows im Speicher und
/// persistiert jede Änderung geräteintern über [LocalStateRepository]
/// (`step` bleibt bewusst ungespeichert — nur das Ergebnis zählt über einen
/// Neustart hinweg, nicht die Position im Fragebogen).
class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => ref.watch(initialOnboardingStateProvider);

  void selectAnswer(int step, OnboardingOption option) {
    if (step == 0) {
      state = state.copyWith(value: option);
    } else if (step == 1) {
      state = state.copyWith(need: option);
    } else {
      state = state.copyWith(wish: option);
    }
    _persist();
  }

  void nextStep() {
    if (state.step < onboardingQuestions.length - 1) {
      state = state.copyWith(step: state.step + 1);
    }
  }

  void previousStep() {
    if (state.step > 0) {
      state = state.copyWith(step: state.step - 1);
    }
  }

  /// Setzt den Lebenskompass auf den Ausgangszustand zurück (Profil-Slice:
  /// "Löschen von Daten" / Nutzerkontrolle, `ARCHITECTURE.md` Prinzip 10).
  void reset() {
    state = const OnboardingState();
    _persist();
  }

  void _persist() {
    unawaited(ref.read(localStateRepositoryProvider).saveOnboarding(state));
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );

/// Gesetzte Markierungen beim App-Start (aus `bootstrapApp`).
final initialLocalFlagsProvider = Provider<Set<LocalFlag>>((ref) => const {});

/// Einmalige Markierungen der Oberfläche (S9): Willkommen gesehen (P6),
/// erster Kompass übernommen oder gelöscht (P4).
class LocalFlagsNotifier extends Notifier<Set<LocalFlag>> {
  @override
  Set<LocalFlag> build() => ref.watch(initialLocalFlagsProvider);

  Future<void> set(LocalFlag flag) async {
    state = {...state, flag};
    await ref.read(localStateRepositoryProvider).setFlag(flag, true);
  }

  /// Nach dem Zurücksetzen (Profil).
  void clear() => state = const {};
}

final localFlagsProvider = NotifierProvider<LocalFlagsNotifier, Set<LocalFlag>>(
  LocalFlagsNotifier.new,
);
