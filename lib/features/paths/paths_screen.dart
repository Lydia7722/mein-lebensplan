import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../help/help_screen.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../../core/widgets/pro_teaser.dart';
import 'paths_state.dart';

/// "Meine Wege" — zeigt eine kleine Anzahl möglicher persönlicher Wege,
/// abgeleitet aus dem Lebenskompass (MASTER_SPEC.md Abschnitt 62).
///
/// Bewusst keine Aufgabenliste: kein Fortschritt, kein Status, kein
/// Leistungsdruck — nur Möglichkeiten zum Anschauen.
class PathsScreen extends ConsumerWidget {
  const PathsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paths = ref.watch(pathsProvider);
    final relations = ref.watch(pathRelationsProvider);
    final interested = ref.watch(interestedPathsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Deine Wege', style: textTheme.displaySmall),
              const SizedBox(height: 16),
              Text(
                'Da könnte etwas für dich dabei sein — kein Plan, den du '
                'abarbeiten musst, sondern Möglichkeiten zum Anschauen.',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              for (final path in paths)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _PathListItem(
                    path: path,
                    interested: interested.contains(path.id),
                    relations: relations[path.id] ?? const [],
                    onTap: () => context.push('/paths/${path.id}'),
                  ),
                ),
              if (paths.isNotEmpty) ...[
                const SizedBox(height: 16),
                const ProTeaser(
                  text:
                      'Dein persönlicher KI-Coach (Plus) schaut sich '
                      'genauer an, wo du gerade stehst, und leitet daraus '
                      'ab, welche Wege gerade am stimmigsten für dich '
                      'sind.',
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 2),
    );
  }
}

class _PathListItem extends StatelessWidget {
  const _PathListItem({
    required this.path,
    required this.interested,
    required this.onTap,
    this.relations = const [],
  });

  final PathArchetype path;
  final bool interested;

  /// Sichtbarer Bezug zu genannten Bedürfnissen und Werten (MÖ §7).
  final List<String> relations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(path.title, style: textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(path.teaser, style: textTheme.bodyMedium),
                  if (relations.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'passt zu: ${relations.join(', ')}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              interested ? Icons.star : Icons.chevron_right,
              color: interested ? colorScheme.primary : colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
