import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'onboarding_state.dart';

/// Zeigt die drei Onboarding-Fragen nacheinander (eine je Bildschirm-Inhalt,
/// Schritt wird lokal im [onboardingProvider] gehalten statt als eigene
/// Route je Frage — damit bleibt die Router-Struktur klein).
class OnboardingQuestionsScreen extends ConsumerWidget {
  const OnboardingQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final question = onboardingQuestions[state.step];
    final selected = switch (state.step) {
      0 => state.value,
      1 => state.need,
      _ => state.wish,
    };
    final isLastQuestion = state.step == onboardingQuestions.length - 1;

    void goBack() {
      if (state.step == 0) {
        context.pop();
      } else {
        notifier.previousStep();
      }
    }

    return PopScope(
      canPop: state.step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) notifier.previousStep();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: goBack,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (state.step + 1) / onboardingQuestions.length,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Frage ${state.step + 1} von ${onboardingQuestions.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 32),
                Text(
                  question.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 32),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final option in question.options)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _OptionButton(
                                label: option.label,
                                selected: selected == option,
                                onTap: () =>
                                    notifier.selectAnswer(state.step, option),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    TextButton(onPressed: goBack, child: const Text('Zurück')),
                    const Spacer(),
                    FilledButton(
                      onPressed: selected == null
                          ? null
                          : () {
                              if (isLastQuestion) {
                                context.push('/onboarding/result');
                              } else {
                                notifier.nextStep();
                              }
                            },
                      child: Text(
                        isLastQuestion ? 'Zu deiner Auswertung' : 'Weiter',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          alignment: Alignment.centerLeft,
          backgroundColor: selected ? colorScheme.primaryContainer : null,
          side: BorderSide(
            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }
}
