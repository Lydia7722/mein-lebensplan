import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mein_lebensplan/data/repositories/shared_preferences_local_state_repository.dart';
import 'package:mein_lebensplan/features/development/development_state.dart';
import 'package:mein_lebensplan/features/onboarding/onboarding_state.dart';

void main() {
  late SharedPreferencesLocalStateRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = SharedPreferencesLocalStateRepository(
      await SharedPreferences.getInstance(),
    );
  });

  group('Lebenskompass', () {
    test('liefert leeren Zustand, wenn noch nichts gespeichert wurde', () async {
      final state = await repository.loadOnboarding();

      expect(state.value, isNull);
      expect(state.need, isNull);
      expect(state.wish, isNull);
    });

    test('speichert und lädt Wert/Bedürfnis/Wunsch korrekt zurück', () async {
      final saved = OnboardingState(
        value: onboardingQuestions[0].options[3], // Wachstum
        need: onboardingQuestions[1].options[5], // Sinn
        wish: onboardingQuestions[2].options[3], // Etwas erschaffen
      );

      await repository.saveOnboarding(saved);
      final loaded = await repository.loadOnboarding();

      expect(loaded.value?.label, 'Wachstum');
      expect(loaded.need?.label, 'Sinn');
      expect(loaded.wish?.label, 'Etwas erschaffen');
    });

    test('ein zurückgesetzter Lebenskompass bleibt nach dem Laden leer', () async {
      await repository.saveOnboarding(
        OnboardingState(value: onboardingQuestions[0].options.first),
      );
      await repository.saveOnboarding(const OnboardingState());

      final loaded = await repository.loadOnboarding();

      expect(loaded.value, isNull);
      expect(loaded.need, isNull);
      expect(loaded.wish, isNull);
    });
  });

  group('Interessante Wege', () {
    test('liefert leere Menge, wenn noch nichts markiert wurde', () async {
      expect(await repository.loadInterestedPaths(), isEmpty);
    });

    test('speichert und lädt markierte Wege', () async {
      await repository.saveInterestedPaths({'value', 'wish'});

      expect(await repository.loadInterestedPaths(), {'value', 'wish'});
    });
  });

  group('Beobachtungen', () {
    test('liefert leere Liste, wenn noch nichts festgehalten wurde', () async {
      expect(await repository.loadObservations(), isEmpty);
    });

    test('speichert und lädt eine Beobachtung samt Zeitstempel', () async {
      final observation = Observation(
        id: '1',
        text: 'Mir ist aufgefallen, dass ich mehr Pausen brauche.',
        createdAt: DateTime.utc(2026, 3, 5, 12, 30),
      );

      await repository.saveObservations([observation]);
      final loaded = await repository.loadObservations();

      expect(loaded, hasLength(1));
      expect(loaded.single.id, '1');
      expect(
        loaded.single.text,
        'Mir ist aufgefallen, dass ich mehr Pausen brauche.',
      );
      expect(loaded.single.createdAt, DateTime.utc(2026, 3, 5, 12, 30));
    });

    test('bewahrt die Reihenfolge mehrerer Beobachtungen', () async {
      await repository.saveObservations([
        Observation(id: '1', text: 'Erste', createdAt: DateTime.utc(2026, 1)),
        Observation(id: '2', text: 'Zweite', createdAt: DateTime.utc(2026, 2)),
      ]);

      final loaded = await repository.loadObservations();

      expect(loaded.map((o) => o.text), ['Erste', 'Zweite']);
    });

    test('ein zurückgesetzter Verlauf bleibt nach dem Laden leer', () async {
      await repository.saveObservations([
        Observation(id: '1', text: 'Erste', createdAt: DateTime.utc(2026, 1)),
      ]);
      await repository.saveObservations(const []);

      expect(await repository.loadObservations(), isEmpty);
    });

    test('speichert und lädt sourceId/sourceLabel einer abgehakten '
        'Möglichkeit', () async {
      final observation = Observation(
        id: '1',
        text: 'Streich diese Woche einen einzigen Termin.',
        createdAt: DateTime.utc(2026, 1),
        sourceId: 'entschleunigung.experiment.0',
        sourceLabel: 'Entschleunigung',
      );

      await repository.saveObservations([observation]);
      final loaded = await repository.loadObservations();

      expect(loaded.single.sourceId, 'entschleunigung.experiment.0');
      expect(loaded.single.sourceLabel, 'Entschleunigung');
    });

    test('frei eingegebene Beobachtungen haben keine sourceId', () async {
      await repository.saveObservations([
        Observation(id: '1', text: 'Frei', createdAt: DateTime.utc(2026, 1)),
      ]);

      final loaded = await repository.loadObservations();

      expect(loaded.single.sourceId, isNull);
      expect(loaded.single.sourceLabel, isNull);
    });
  });
}
