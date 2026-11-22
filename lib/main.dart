import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/local_state_repository.dart';
import 'data/repositories/shared_preferences_local_state_repository.dart';
import 'features/development/development_state.dart';
import 'features/onboarding/onboarding_state.dart';
import 'features/paths/paths_state.dart';

/// Der Free-Startpfad ist bewusst vollständig lokal und offline-fähig: kein
/// `dotenv.load()`, kein `Supabase.initialize()`. Beides bleibt als
/// Grundlage für die spätere Pro-Version im Projekt (`EnvConfig`,
/// `SupabaseAuthRepository`, `SignInScreen`), wird hier aber nicht mehr
/// aufgerufen — weder `authRepositoryProvider` noch `authStateProvider`
/// werden vom aktiven Free-Provider-Baum (Router, Screens) gelesen, siehe
/// `app_router.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Vor `runApp()` laden, damit Onboarding-/Wege-/Beobachtungs-Provider beim
  // ersten Build bereits den zuletzt gespeicherten Stand kennen (siehe
  // `LocalStateRepository`-Doku: geräteinterne Persistenz, kein Backend).
  final localStateRepository = SharedPreferencesLocalStateRepository(
    await SharedPreferences.getInstance(),
  );

  runApp(
    ProviderScope(
      overrides: [
        localStateRepositoryProvider.overrideWithValue(localStateRepository),
        initialOnboardingStateProvider.overrideWithValue(
          await localStateRepository.loadOnboarding(),
        ),
        initialInterestedPathsProvider.overrideWithValue(
          await localStateRepository.loadInterestedPaths(),
        ),
        initialObservationsProvider.overrideWithValue(
          await localStateRepository.loadObservations(),
        ),
      ],
      child: const MeinLebensplanApp(),
    ),
  );
}

class MeinLebensplanApp extends ConsumerWidget {
  const MeinLebensplanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Mein Lebensplan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
