// App-Start ohne Oberfläche: lädt die lokalen Daten, öffnet die
// Reflexionsdatenbank, schließt ein unterbrochenes Zurücksetzen ab und
// gleicht die bisherigen Daten ab (P4). Ausgelagert aus `main.dart`, damit
// Neustarts in Tests nachgestellt werden können.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import 'data/full_reset.dart';
import 'data/local/database_location.dart';
import 'data/reflection/stored_models.dart';
import 'data/repositories/local_state_repository.dart';
import 'data/repositories/reflection_repository.dart';
import 'data/repositories/shared_preferences_local_state_repository.dart';
import 'data/repositories/sqlite_reflection_repository.dart';
import 'features/development/development_state.dart';
import 'features/onboarding/onboarding_state.dart';
import 'features/paths/paths_state.dart';

final class AppBootstrap {
  const AppBootstrap({
    required this.localState,
    required this.reflection,
    required this.overrides,
  });

  final LocalStateRepository localState;
  final ReflectionRepository reflection;
  final List<Override> overrides;
}

/// [databasePath] liefert den Pfad der Reflexionsdatenbank; Standard ist das
/// private App-Verzeichnis (`reflectionDatabasePath`).
Future<AppBootstrap> bootstrapApp({
  required SharedPreferences prefs,
  Future<String> Function() databasePath = reflectionDatabasePath,
}) async {
  final local = SharedPreferencesLocalStateRepository(prefs);
  final reflection = await openReflectionRepository(databasePath);

  // Ein unterbrochenes Zurücksetzen zuerst abschließen.
  await FullReset(local, reflection).completeIfPending();

  final onboarding = await local.loadOnboarding();
  final interestedPaths = await local.loadInterestedPaths();
  final observations = await local.loadObservations();
  final flags = {
    for (final flag in LocalFlag.values)
      if (await local.loadFlag(flag)) flag,
  };

  // Die bisherigen Funktionen schreiben bis zu ihrer Umstellung weiter in
  // SharedPreferences; die Datenbank spiegelt diesen Stand (P4).
  try {
    await reflection.syncLegacy(
      LegacySnapshot(
        valueLabel: onboarding.value?.label,
        needLabel: onboarding.need?.label,
        wishLabel: onboarding.wish?.label,
        interestedPaths: interestedPaths,
        observations: [
          for (final o in observations)
            LegacyObservation(
              id: o.id,
              text: o.text,
              createdAt: o.createdAt,
              sourceId: o.sourceId,
              sourceLabel: o.sourceLabel,
            ),
        ],
      ),
    );
  } catch (e) {
    debugPrint(
      'Abgleich der bisherigen Daten fehlgeschlagen: ${e.runtimeType}',
    );
  }

  return AppBootstrap(
    localState: local,
    reflection: reflection,
    overrides: [
      localStateRepositoryProvider.overrideWithValue(local),
      reflectionRepositoryProvider.overrideWithValue(reflection),
      initialOnboardingStateProvider.overrideWithValue(onboarding),
      initialInterestedPathsProvider.overrideWithValue(interestedPaths),
      initialObservationsProvider.overrideWithValue(observations),
      initialLocalFlagsProvider.overrideWithValue(flags),
    ],
  );
}

/// Öffnet die Reflexionsdatenbank (ADR-018). Schlägt das fehl, startet die
/// App trotzdem: Die bisherigen Funktionen hängen in S3 noch nicht von der
/// Datenbank ab. Es werden keine Inhalte protokolliert.
Future<ReflectionRepository> openReflectionRepository(
  Future<String> Function() databasePath,
) async {
  try {
    final path = await databasePath();
    final repository = await SqliteReflectionRepository.open(path: path);
    await excludeReflectionDataFromBackup(path);
    if (repository.openReport.recoveredFromCorruption) {
      debugPrint(
        'Reflexionsdatenbank war beschädigt und wurde beiseitegelegt.',
      );
    }
    return repository;
  } catch (e) {
    debugPrint('Reflexionsdatenbank nicht verfügbar: ${e.runtimeType}');
    return const UnavailableReflectionRepository();
  }
}
