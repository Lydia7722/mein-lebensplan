import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../help/help_screen.dart';
import 'compass_map.dart';
import '../onboarding/onboarding_state.dart';

const _levelLabels = [
  'Was dir wichtig ist',
  'Was du brauchst',
  'Was du dir wünschst',
];

/// Zeigt den aktuellen Lebenskompass — hier zunächst die drei Ebenen, die
/// bereits im Onboarding erfasst wurden (Werte, Bedürfnisse, Wünsche;
/// MASTER_SPEC.md Abschnitt 6, Ebenen 2–4).
///
/// Zentrale Interaktion: jede Antwort darf jederzeit geändert werden
/// (Abschnitt 11 "Der Lebenskompass ist dynamisch", Abschnitt 34 "keine
/// statische Personalisierung"). Verwendet dafür ausschließlich den
/// bestehenden `onboardingProvider` — kein neuer Provider, kein neues
/// Datenmodell, keine Persistenz.
class LifeCompassScreen extends ConsumerStatefulWidget {
  const LifeCompassScreen({super.key});

  @override
  ConsumerState<LifeCompassScreen> createState() => _LifeCompassScreenState();
}

class _LifeCompassScreenState extends ConsumerState<LifeCompassScreen> {
  int? _expandedStep;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final current = [state.value, state.need, state.wish];

    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dein Lebenskompass', style: textTheme.displaySmall),
              const SizedBox(height: 16),
              Text(
                'Das hier ist dein Stand heute — kein festes Etikett. Du '
                'darfst jede Antwort jederzeit ändern.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              // Direkter Einstieg in die Reflexion (NF §5.1).
              OutlinedButton(
                onPressed: () async {
                  await context.push('/reflection?entry=direct');
                  ref.invalidate(compassDataProvider);
                },
                child: const Text('Einen Bereich näher betrachten'),
              ),
              const SizedBox(height: 32),
              const CompassMap(),
              const SizedBox(height: 32),
              if (current.any((c) => c != null)) ...[
                Text('Dein erster Kompass', style: textTheme.titleMedium),
                const SizedBox(height: 16),
              ],
              for (var i = 0; i < onboardingQuestions.length; i++) ...[
                _CompassLevel(
                  label: _levelLabels[i],
                  current: current[i],
                  options: onboardingQuestions[i].options,
                  expanded: _expandedStep == i,
                  onTapCurrent: () {
                    setState(() {
                      _expandedStep = _expandedStep == i ? null : i;
                    });
                  },
                  onSelectOption: (option) {
                    notifier.selectAnswer(i, option);
                    setState(() => _expandedStep = null);
                  },
                ),
                if (i < onboardingQuestions.length - 1)
                  const SizedBox(height: 32),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 1),
    );
  }
}

class _CompassLevel extends StatelessWidget {
  const _CompassLevel({
    required this.label,
    required this.current,
    required this.options,
    required this.expanded,
    required this.onTapCurrent,
    required this.onSelectOption,
  });

  final String label;
  final OnboardingOption? current;
  final List<OnboardingOption> options;
  final bool expanded;
  final VoidCallback onTapCurrent;
  final ValueChanged<OnboardingOption> onSelectOption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTapCurrent,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  current?.label ?? 'Noch offen',
                  style: textTheme.headlineSmall,
                ),
              ),
              Icon(
                expanded ? Icons.expand_less : Icons.edit_outlined,
                color: colorScheme.primary,
              ),
            ],
          ),
        ),
        if (expanded) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option.label),
                  selected: option == current,
                  onSelected: (_) => onSelectOption(option),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
