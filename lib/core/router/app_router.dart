import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../authentication/sign_in_screen.dart';
import '../../features/development/development_screen.dart';
import '../../features/help/help_screen.dart';
import '../../features/life_compass/life_compass_screen.dart';
import '../../features/onboarding/onboarding_questions_screen.dart';
import '../../features/onboarding/onboarding_result_screen.dart';
import '../../features/onboarding/onboarding_state.dart';
import '../../features/onboarding/onboarding_welcome_screen.dart';
import '../../features/possibilities/experiment_evaluation_screen.dart';
import '../../features/paths/path_detail_screen.dart';
import '../../features/paths/paths_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reflection/reflection_screen.dart';
import '../../features/today/today_screen.dart';

/// Route-Struktur des Free-MVP: Onboarding-Flow + "Heute" + "Lebenskompass"
/// + "Meine Wege" + "Entwicklung" + "Profil" — vollständig ohne Auth-Gate.
///
/// Der Free-Nutzerfluss ist bewusst komplett lokal/offline: Kein Pfad
/// erfordert einen angemeldeten Zustand, und dieser Provider liest weder
/// `authStateProvider` noch `authRepositoryProvider` — dadurch wird beim
/// normalen Start nie ein Supabase-Client benötigt (siehe `main.dart`).
/// `/sign-in` bleibt als Route/Screen im Projekt (Grundlage für die
/// spätere Pro-Version), ist aber von nirgends im Free-Fluss aus verlinkt
/// und damit im Normalbetrieb unerreichbar.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Bewusst `read` statt `watch`: Dies bestimmt nur, wohin der Nutzer beim
  // (Neu-)Start dieses Provider-Baums geleitet wird. Würde hier `watch`
  // verwendet, würde jede Antwortauswahl während eines laufenden
  // Onboardings (onboardingProvider ändert sich bei jedem Tap) den
  // kompletten GoRouter neu erzeugen und damit den Navigations-/Push-Stack
  // der gerade offenen Fragen-Route zurücksetzen.
  final onboarding = ref.read(onboardingProvider);
  final hasCompass =
      onboarding.value != null ||
      onboarding.need != null ||
      onboarding.wish != null;

  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) {
      // Wiederhergestellter Lebenskompass (z. B. nach App-Neustart): direkt
      // zu "Heute" statt erneut den Einstiegs-Screen zu zeigen, der für
      // Erstnutzer ohne bisherigen Stand gedacht ist.
      if (hasCompass && state.matchedLocation == '/onboarding') {
        return '/today';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const TodayScreen()),
      GoRoute(path: '/today', builder: (context, state) => const TodayScreen()),
      GoRoute(
        path: '/life-compass',
        builder: (context, state) => const LifeCompassScreen(),
      ),
      GoRoute(path: '/paths', builder: (context, state) => const PathsScreen()),
      GoRoute(
        path: '/paths/:id',
        builder: (context, state) =>
            PathDetailScreen(pathId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/development',
        builder: (context, state) => const DevelopmentScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/reflection',
        builder: (context, state) {
          final params = state.uri.queryParameters;
          final entry =
              ReflectionEntry.values.asNameMap()[params['entry']] ??
              ReflectionEntry.open;
          return ReflectionScreen(entry: entry, sessionId: params['session']);
        },
      ),
      GoRoute(path: '/help', builder: (context, state) => const HelpScreen()),
      GoRoute(
        path: '/experiment/:id',
        builder: (context, state) => ExperimentEvaluationScreen(
          experimentId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingWelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding/questions',
        builder: (context, state) => const OnboardingQuestionsScreen(),
      ),
      GoRoute(
        path: '/onboarding/result',
        builder: (context, state) => const OnboardingResultScreen(),
      ),
    ],
  );
});
