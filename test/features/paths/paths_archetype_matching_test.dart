import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/features/onboarding/onboarding_state.dart';
import 'package:mein_lebensplan/features/paths/paths_state.dart';

OnboardingOption _option(int step, String label) {
  return onboardingQuestions[step].options.firstWhere(
    (o) => o.label == label,
  );
}

void main() {
  test('Freiheit + Sicherheit + Mehr Zeit ergibt Verwurzelung als Top-Weg', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(onboardingProvider.notifier)
      ..selectAnswer(0, _option(0, 'Freiheit'))
      ..selectAnswer(1, _option(1, 'Sicherheit'))
      ..selectAnswer(2, _option(2, 'Mehr Zeit'));

    final paths = container.read(pathsProvider);

    expect(paths, hasLength(3));
    expect(paths.first.id, 'verwurzelung');
  });

  test('Freiheit + Ruhe + Mehr Zeit ergibt Entschleunigung als Top-Weg', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(onboardingProvider.notifier)
      ..selectAnswer(0, _option(0, 'Freiheit'))
      ..selectAnswer(1, _option(1, 'Ruhe'))
      ..selectAnswer(2, _option(2, 'Mehr Zeit'));

    final paths = container.read(pathsProvider);

    expect(paths, hasLength(3));
    expect(paths.first.id, 'entschleunigung');
  });

  test('leere Antworten liefern keine Wege', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(pathsProvider), isEmpty);
  });

  test('dieselbe Wert-Antwort führt je nach Kombination zu anderen Wegen', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(onboardingProvider.notifier)
      ..selectAnswer(0, _option(0, 'Ruhe'))
      ..selectAnswer(1, _option(1, 'Sinn'))
      ..selectAnswer(2, _option(2, 'Gesund älter werden'));
    final bilanzTop = container.read(pathsProvider).first.id;

    container.read(onboardingProvider.notifier)
      ..selectAnswer(1, _option(1, 'Freiraum'))
      ..selectAnswer(2, _option(2, 'Mehr Zeit'));
    final entschleunigungTop = container.read(pathsProvider).first.id;

    expect(bilanzTop, 'bilanz');
    expect(entschleunigungTop, 'entschleunigung');
    expect(bilanzTop, isNot(entschleunigungTop));
  });
}
