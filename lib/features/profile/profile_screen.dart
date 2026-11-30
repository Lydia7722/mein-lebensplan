import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../help/help_screen.dart';
import '../help/test_version_note.dart';
import '../../data/full_reset.dart';
import '../development/development_state.dart';
import '../onboarding/onboarding_state.dart';
import '../paths/paths_state.dart';

/// "Profil" — eine persönliche Zusammenfassung dessen, was bisher mit
/// Mein Lebensplan entstanden ist (MASTER_SPEC.md Abschnitt 64, hier auf
/// "gespeicherte Informationen" und "Löschen von Daten" reduziert).
///
/// Bewusst keine Kontoverwaltung: kein Login/Logout, kein Abonnement,
/// keine Benachrichtigungs-Einstellungen — dafür fehlt entweder eine
/// echte Session oder es ist für dieses Slice nicht zwingend nötig.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final interestedCount = ref.watch(interestedPathsProvider).length;
    final observationCount = ref.watch(observationsProvider).length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dein Profil', style: textTheme.displaySmall),
              const SizedBox(height: 16),
              Text(
                'Hier läuft zusammen, was du bisher mit Mein Lebensplan '
                'geteilt hast.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 40),
              Text('Dein Lebenskompass', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(_compassSummary(onboarding), style: textTheme.bodyLarge),
              const SizedBox(height: 32),
              Text('Deine Wege', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(_pathsSummary(interestedCount), style: textTheme.bodyLarge),
              const SizedBox(height: 32),
              Text('Deine Beobachtungen', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(
                _observationsSummary(observationCount),
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 48),
              Text('Deine Daten', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(
                'Deine Angaben werden ausschließlich auf diesem Gerät '
                'gespeichert. Du kannst sie jederzeit vollständig '
                'löschen.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _confirmReset(context, ref),
                child: const Text('Alle Daten löschen'),
              ),
              const SizedBox(height: 24),
              const TestVersionNote(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 4),
    );
  }

  String _compassSummary(OnboardingState state) {
    final parts = <String>[];
    if (state.value != null) parts.add('Wichtig: ${state.value!.label}');
    if (state.need != null) parts.add('Brauchst: ${state.need!.label}');
    if (state.wish != null) parts.add('Wunsch: ${state.wish!.label}');
    return parts.isEmpty ? 'Noch keine Angaben.' : parts.join('\n');
  }

  String _pathsSummary(int interestedCount) {
    if (interestedCount == 0) return 'Noch kein Weg als interessant markiert.';
    if (interestedCount == 1) return 'Ein Weg als interessant markiert.';
    return '$interestedCount Wege als interessant markiert.';
  }

  String _observationsSummary(int observationCount) {
    if (observationCount == 0) return 'Noch keine Beobachtung festgehalten.';
    if (observationCount == 1) return 'Eine Beobachtung festgehalten.';
    return '$observationCount Beobachtungen festgehalten.';
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Wirklich alles löschen?'),
        content: const Text(
          'Deine Reflexionen, Erkenntnisse, Versuche, Wege und '
          'Beobachtungen werden vollständig von diesem Gerät gelöscht. '
          'Das lässt sich nicht rückgängig machen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    ref.read(onboardingProvider.notifier).reset();
    ref.read(interestedPathsProvider.notifier).clear();
    ref.read(observationsProvider.notifier).clear();
    ref.read(localFlagsProvider.notifier).clear();
    // Alle gespeicherten Bestände absturzsicher und vollständig löschen:
    // bisherige Daten und Reflexionsdatenbank (ADR-018, ADR-019).
    await ref.read(fullResetProvider).run();
  }
}
