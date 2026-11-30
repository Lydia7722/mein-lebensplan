import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../help/help_screen.dart';
import 'reflection_development_section.dart';
import '../../core/widgets/pro_teaser.dart';
import '../paths/paths_state.dart';
import 'development_state.dart';
import 'observation_tree.dart';

/// "Entwicklung" — kein Fortschritts-Dashboard mit Punkten oder Scores,
/// sondern ein wachsender Baum aus den eigenen Beobachtungen
/// (MASTER_SPEC.md Abschnitt 63: "nicht nur Zielerreichung", Ziel: "Ich
/// habe mich verändert."). Jede festgehaltene Beobachtung wird zu einer
/// Frucht; der Rückblick entsteht durch das Anschauen, nicht durch eine
/// Kennzahl.
///
/// Zeigt zusätzlich weiterhin die als interessant markierten Wege — kein
/// erfundener Fortschritt, nur ehrliche, bereits vorhandene lokale Signale.
class DevelopmentScreen extends ConsumerStatefulWidget {
  const DevelopmentScreen({super.key});

  @override
  ConsumerState<DevelopmentScreen> createState() => _DevelopmentScreenState();
}

class _DevelopmentScreenState extends ConsumerState<DevelopmentScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    ref.read(observationsProvider.notifier).add(text);
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  void _openObservation(Observation observation) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatObservationDate(observation.createdAt),
                  style: textTheme.labelLarge,
                ),
                if (observation.sourceLabel != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Aus deinem Weg: ${observation.sourceLabel}',
                    style: textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 12),
                Text(observation.text, style: textTheme.bodyLarge),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final paths = ref.watch(pathsProvider);
    final interestedIds = ref.watch(interestedPathsProvider);
    final interestedPaths = paths
        .where((path) => interestedIds.contains(path.id))
        .toList();
    final observations = ref.watch(observationsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Deine Entwicklung', style: textTheme.displaySmall),
              const SizedBox(height: 16),
              Text(
                'Entwicklung zeigt sich nicht in Zahlen, sondern darin, '
                'was dir auffällt, wenn du zurückschaust.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              const ReflectionDevelopmentSection(),
              if (interestedPaths.isNotEmpty) ...[
                Text(
                  'Wege, die dich interessiert haben',
                  style: textTheme.labelLarge,
                ),
                const SizedBox(height: 12),
                for (final path in interestedPaths)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(path.title, style: textTheme.bodyLarge),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
              ],
              Text('Deine Beobachtungen', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              if (observations.isEmpty)
                Text(
                  'Noch keine Beobachtung festgehalten. Der Baum füllt '
                  'sich, sobald die erste dazukommt.',
                  style: textTheme.bodyMedium,
                )
              else
                Text(
                  'Tipp auf eine Frucht, um in eine Beobachtung '
                  'reinzulesen.',
                  style: textTheme.bodyMedium,
                ),
              const SizedBox(height: 12),
              ObservationTree(
                observations: observations,
                onSelect: _openObservation,
              ),
              if (observations.isNotEmpty) ...[
                const SizedBox(height: 16),
                const ProTeaser(
                  text:
                      'In der Plus-Version erkennt dein Coach Muster in '
                      'deinen Beobachtungen und gibt dir gezielte Impulse, '
                      'wo noch Potenzial liegt.',
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Was ist dir in letzter Zeit an dir aufgefallen?',
                style: textTheme.labelLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Hier ist Platz für deine Gedanken ...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Festhalten'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 3),
    );
  }
}
