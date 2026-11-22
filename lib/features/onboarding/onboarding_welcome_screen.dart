import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Erster Bildschirm, den ein neuer Nutzer sieht. Ruhiger Einstieg, keine
/// Fragen, keine Formulare — nur eine kurze Einordnung, worum es geht.
class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mein Lebensplan', style: textTheme.displaySmall),
                const SizedBox(height: 24),
                Text(
                  'Dein persönlicher Lebenskompass. Er hilft dir zu '
                  'verstehen, was dir wichtig ist, welche Möglichkeiten '
                  'es gibt – und welche Wege du gehen könntest.',
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 48),
                Text(
                  'Bevor es um Wege und Möglichkeiten geht, lohnt sich ein '
                  'kurzer Moment für dich selbst: Drei Fragen, um dich ein '
                  'Stück besser kennenzulernen.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.push('/onboarding/questions'),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text("Los geht's"),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
