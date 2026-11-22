import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'onboarding_state.dart';

/// Regelbasierte Zusammenfassung der drei Antworten — bewusst vorsichtig
/// formuliert (kein Urteil, keine Typisierung), passend zu MASTER_SPEC.md
/// Abschnitt 2 ("Alles ist möglich") und Abschnitt 34 (keine statische
/// Personalisierung). Noch keine KI, kein Backend, keine Persistenz.
class OnboardingResultScreen extends ConsumerWidget {
  const OnboardingResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final textTheme = Theme.of(context).textTheme;

    final valuePhrase = state.value?.phrase ?? 'dir wichtige Dinge';
    final needPhrase = state.need?.phrase ?? 'das, was dir gerade fehlt';
    final wishPhrase = state.wish?.phrase ?? 'ein neuer Anfang';

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Deine ersten Anhaltspunkte',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              Text(
                'Nach deinen Antworten ist dir gerade $valuePhrase '
                'besonders wichtig. Du brauchst im Moment vor allem '
                '$needPhrase. Und dein Wunsch ist gerade, $wishPhrase.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Text(
                'Das ist kein Urteil über dich — nur ein erster '
                'Anhaltspunkt. Dein Lebenskompass darf sich mit dir '
                'weiterentwickeln.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),
              Text('So geht es weiter', style: textTheme.labelLarge),
              const SizedBox(height: 12),
              const _NextStepItem(
                icon: Icons.explore_outlined,
                title: 'Kompass',
                description:
                    'Deinen Lebenskompass jederzeit anschauen '
                    'und weiterentwickeln.',
              ),
              const _NextStepItem(
                icon: Icons.alt_route_outlined,
                title: 'Wege',
                description:
                    'Erste Möglichkeiten entdecken, die zu dem '
                    'passen, was dir gerade wichtig ist.',
              ),
              const _NextStepItem(
                icon: Icons.self_improvement_outlined,
                title: 'Entwicklung',
                description:
                    'Festhalten, was dir auffällt, und '
                    'zurückschauen, wenn du magst.',
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.go('/today'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Weiter zu Mein Lebensplan'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kurzer Wegweiser direkt nach dem Onboarding: Ohne diese Orientierung
/// landet der Nutzer bei "Heute", ohne zu wissen, was es sonst noch zu
/// entdecken gibt (Nutzerfeedback: "es muss klar sein, wie es weitergeht").
class _NextStepItem extends StatelessWidget {
  const _NextStepItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(description, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
