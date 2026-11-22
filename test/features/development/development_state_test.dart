import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/features/development/development_state.dart';

void main() {
  test('toggleFromSource fügt beim ersten Aufruf eine Beobachtung hinzu', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(observationsProvider.notifier).toggleFromSource(
      sourceId: 'entschleunigung.experiment.0',
      sourceLabel: 'Entschleunigung',
      text: 'Streich diese Woche einen einzigen Termin.',
    );

    final observations = container.read(observationsProvider);
    expect(observations, hasLength(1));
    expect(observations.single.sourceId, 'entschleunigung.experiment.0');
    expect(observations.single.sourceLabel, 'Entschleunigung');
    expect(observations.single.text, 'Streich diese Woche einen einzigen Termin.');
  });

  test(
    'toggleFromSource entfernt beim zweiten Aufruf mit derselben sourceId '
    'dieselbe Beobachtung wieder',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(observationsProvider.notifier);

      notifier.toggleFromSource(
        sourceId: 'entschleunigung.experiment.0',
        sourceLabel: 'Entschleunigung',
        text: 'Streich diese Woche einen einzigen Termin.',
      );
      notifier.toggleFromSource(
        sourceId: 'entschleunigung.experiment.0',
        sourceLabel: 'Entschleunigung',
        text: 'Streich diese Woche einen einzigen Termin.',
      );

      expect(container.read(observationsProvider), isEmpty);
    },
  );

  test(
    'toggleFromSource für unterschiedliche sourceIds erzeugt unabhängige '
    'Beobachtungen',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(observationsProvider.notifier);

      notifier.toggleFromSource(
        sourceId: 'entschleunigung.experiment.0',
        sourceLabel: 'Entschleunigung',
        text: 'Erste Möglichkeit',
      );
      notifier.toggleFromSource(
        sourceId: 'entschleunigung.question.0',
        sourceLabel: 'Entschleunigung',
        text: 'Erste Frage',
      );

      expect(container.read(observationsProvider), hasLength(2));

      notifier.toggleFromSource(
        sourceId: 'entschleunigung.experiment.0',
        sourceLabel: 'Entschleunigung',
        text: 'Erste Möglichkeit',
      );

      final remaining = container.read(observationsProvider);
      expect(remaining, hasLength(1));
      expect(remaining.single.sourceId, 'entschleunigung.question.0');
    },
  );

  test('frei eingegebene Beobachtungen bleiben von toggleFromSource unberührt', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(observationsProvider.notifier);

    notifier.add('Ein freier Gedanke.');
    notifier.toggleFromSource(
      sourceId: 'entschleunigung.experiment.0',
      sourceLabel: 'Entschleunigung',
      text: 'Erste Möglichkeit',
    );

    expect(container.read(observationsProvider), hasLength(2));

    notifier.toggleFromSource(
      sourceId: 'entschleunigung.experiment.0',
      sourceLabel: 'Entschleunigung',
      text: 'Erste Möglichkeit',
    );

    final remaining = container.read(observationsProvider);
    expect(remaining, hasLength(1));
    expect(remaining.single.text, 'Ein freier Gedanke.');
  });
}
