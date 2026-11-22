import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../development/development_state.dart';
import '../onboarding/onboarding_state.dart';
import '../paths/paths_state.dart';

/// Der tägliche Anker nach dem Onboarding (MASTER_SPEC.md Abschnitt 19/60).
///
/// Bewusst ruhig: keine Kacheln, kein Dashboard, kein künstlicher CTA.
/// Spiegelt ehrlich zurück, was an lokalem Zustand bereits existiert
/// (Lebenskompass, als interessant markierte Wege, Reflexion) — keine
/// Persistenz, kein Backend, keine KI, keine erfundenen Erkenntnisse.
/// Gibt es nichts zu zeigen, schweigt der Screen dazu (Regel 12).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  // Bewusst kein distanziertes "Guten Tag" (Nutzerfeedback: wirkt kalt) —
  // die App soll sich wie ein vertrauter Coach anfühlen, nicht wie eine
  // Behörde (MASTER_SPEC.md Abschnitt 18: "warm", "persönlich", nicht
  // "kalt"/"technisch").
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Guten Morgen';
    if (hour < 18) return 'Schön, dass du da bist';
    return 'Guten Abend';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final textTheme = Theme.of(context).textTheme;
    final hasCompass =
        onboarding.value != null ||
        onboarding.need != null ||
        onboarding.wish != null;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_greeting()}.', style: textTheme.displaySmall),
                const SizedBox(height: 24),
                if (hasCompass)
                  ..._filledState(context, ref, textTheme, onboarding)
                else
                  ..._emptyState(context, textTheme),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 0),
    );
  }

  List<Widget> _emptyState(BuildContext context, TextTheme textTheme) {
    return [
      Text(
        'Du hast deinen Lebenskompass noch nicht ausgefüllt. Wenn du '
        'magst, können wir das jetzt gemeinsam angehen.',
        style: textTheme.bodyLarge,
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () => context.go('/onboarding'),
        child: const Text('Jetzt starten'),
      ),
    ];
  }

  List<Widget> _filledState(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
    OnboardingState onboarding,
  ) {
    final valuePhrase = onboarding.value?.phrase ?? 'dir wichtige Dinge';
    final needPhrase = onboarding.need?.phrase ?? 'das, was dir gerade fehlt';
    final wishPhrase = onboarding.wish?.phrase ?? 'ein neuer Anfang';

    final interestedIds = ref.watch(interestedPathsProvider);
    final interestedTitles = ref
        .watch(pathsProvider)
        .where((path) => interestedIds.contains(path.id))
        .map((path) => path.title)
        .toList();
    final hasObservations = ref.watch(observationsProvider).isNotEmpty;

    return [
      Text(
        'Dir ist gerade $valuePhrase wichtig, du brauchst vor allem '
        '$needPhrase — und du wünschst dir, $wishPhrase.',
        style: textTheme.bodyLarge,
      ),
      const SizedBox(height: 24),
      Text(
        'Du musst heute nichts erledigen. Es reicht, wenn du für einen '
        'Moment ankommst.',
        style: textTheme.bodyMedium,
      ),
      if (interestedTitles.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text(
          interestedTitles.length == 1
              ? 'Ein Weg, der dich zuletzt beschäftigt hat: '
                    '${interestedTitles.first}.'
              : 'Wege, die dich zuletzt beschäftigt haben: '
                    '${interestedTitles.join(', ')}.',
          style: textTheme.bodyMedium,
        ),
      ],
      if (hasObservations) ...[
        const SizedBox(height: 24),
        Text(
          'Du hast zuletzt etwas für dich festgehalten.',
          style: textTheme.bodyMedium,
        ),
      ],
    ];
  }
}
