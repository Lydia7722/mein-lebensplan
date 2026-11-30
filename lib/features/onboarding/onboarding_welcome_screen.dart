import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/local_state_repository.dart';
import '../help/help_screen.dart';
import '../help/test_version_note.dart';
import 'onboarding_state.dart';

/// Willkommen (P6): kurze Einordnung, dann der offene Einstieg der
/// Reflexion (NF §5). Kein Fragebogen, kein Fortschrittsbalken.
class OnboardingWelcomeScreen extends ConsumerWidget {
  const OnboardingWelcomeScreen({super.key});

  static const start = "Los geht's";
  static const lookAround = 'Erst einmal umschauen';

  Future<void> _continue(
    BuildContext context,
    WidgetRef ref, {
    required bool reflect,
  }) async {
    final router = GoRouter.of(context);
    await ref.read(localFlagsProvider.notifier).set(LocalFlag.welcomeSeen);
    router.go('/today');
    if (reflect) router.push('/reflection?entry=open');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mein Lebensplan', style: textTheme.displaySmall),
                const SizedBox(height: 24),
                Text(
                  'Dein Lebenskompass hilft dir, Schritt für Schritt zu '
                  'verstehen, was dich beschäftigt, was du brauchst und was '
                  'dir wichtig ist.',
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Text(
                  'Du entscheidest, wie weit du gehst. Jede Frage kannst du '
                  'offen lassen oder überspringen. Deine Angaben bleiben '
                  'auf diesem Gerät.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _continue(context, ref, reflect: true),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(start),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => _continue(context, ref, reflect: false),
                    child: const Text(lookAround),
                  ),
                ),
                const SizedBox(height: 24),
                const TestVersionNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
