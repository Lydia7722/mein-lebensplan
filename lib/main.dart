import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_bootstrap.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Der Free-Startpfad ist bewusst vollständig lokal und offline-fähig: kein
/// `dotenv.load()`, kein `Supabase.initialize()`. Beides bleibt als
/// Grundlage für die spätere Pro-Version im Projekt (`EnvConfig`,
/// `SupabaseAuthRepository`, `SignInScreen`), wird hier aber nicht mehr
/// aufgerufen — weder `authRepositoryProvider` noch `authStateProvider`
/// werden vom aktiven Free-Provider-Baum (Router, Screens) gelesen, siehe
/// `app_router.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Vor `runApp()` laden, damit die Provider beim ersten Build bereits den
  // zuletzt gespeicherten Stand kennen (geräteinterne Persistenz, kein
  // Backend). Details: `bootstrapApp`.
  final boot = await bootstrapApp(prefs: await SharedPreferences.getInstance());

  runApp(
    ProviderScope(overrides: boot.overrides, child: const MeinLebensplanApp()),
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
