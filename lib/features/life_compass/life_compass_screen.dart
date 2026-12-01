import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../help/help_screen.dart';
import 'bring_along_section.dart';
import 'compass_map.dart';
import '../../data/repositories/local_state_repository.dart';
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

  // Stand nach Reflexionen, die woanders begonnen wurden (z. B. Heute).
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(compassDataProvider);
      ref.invalidate(bringAlongProvider);
    });
  }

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
                  ref.invalidate(bringAlongProvider);
                },
                child: const Text('Einen Bereich näher betrachten'),
              ),
              const SizedBox(height: 32),
              const CompassMap(),
              const SizedBox(height: 32),
              // Bisherige Onboarding-Antworten nur, wenn vorhanden (P4, P6).
              if (current.any((c) => c != null)) ...[
                Text('Dein erster Kompass', style: textTheme.titleMedium),
                const SizedBox(height: 16),
                if (!ref
                    .watch(localFlagsProvider)
                    .contains(LocalFlag.legacyCompassDecided))
                  const _LegacyDecisionCard(),
              ],
              for (
                var i = 0;
                current.any((c) => c != null) && i < onboardingQuestions.length;
                i++
              ) ...[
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

abstract final class LegacyCompassTexts {
  static const hint =
      'Diese Antworten stammen aus der früheren Einführung. Möchtest du sie '
      'behalten?';
  static const keep = 'Übernehmen';
  static const delete = 'Löschen';
}

/// Einmaliger Hinweis zu den bisherigen Onboarding-Antworten (P4).
class _LegacyDecisionCard extends ConsumerWidget {
  const _LegacyDecisionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.read(localFlagsProvider.notifier);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(LegacyCompassTexts.hint),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => flags.set(LocalFlag.legacyCompassDecided),
                  child: const Text(LegacyCompassTexts.keep),
                ),
                OutlinedButton(
                  onPressed: () {
                    ref.read(onboardingProvider.notifier).reset();
                    flags.set(LocalFlag.legacyCompassDecided);
                  },
                  child: const Text(LegacyCompassTexts.delete),
                ),
              ],
            ),
          ],
        ),
      ),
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
