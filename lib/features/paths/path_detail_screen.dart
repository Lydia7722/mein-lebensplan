import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../development/development_state.dart';
import '../help/test_version_note.dart';
import '../onboarding/onboarding_state.dart';
import 'paths_state.dart';

/// Detailansicht eines Weg-Archetyps — Einordnung, mehrere Facetten,
/// mindestens drei konkrete Erkundungsmöglichkeiten, Reflexionsfragen und
/// eine transparente Herleitung aus den drei eigenen Lebenskompass-
/// Antworten (MASTER_SPEC.md Abschnitt 9/62: Chancen, offene Fragen,
/// kleiner Test — hier bewusst über den spezifizierten Mindeststandard
/// hinaus mit mehreren Experimenten statt einem).
///
/// Möglichkeiten und Fragen lassen sich abhaken — ein abgehaktes Element
/// wird zu einer Beobachtung (Frucht am Baum in „Entwicklung", siehe
/// [ObservationsNotifier.toggleFromSource]). Das ist bewusst kein
/// Fortschritts-Tracking: kein Zähler, keine Quote, kein „X von Y erledigt"
/// — nur eine Brücke zwischen einer Möglichkeit, die etwas ausgelöst hat,
/// und dem Rückblick in „Entwicklung".
///
/// Der Nutzer kann den Weg zusätzlich als interessant markieren; das ist
/// eine Notiz für sich selbst, keine Entscheidung und kein Commitment
/// (MASTER_SPEC.md Abschnitt 10: die App entscheidet nicht für den Nutzer).
class PathDetailScreen extends ConsumerStatefulWidget {
  const PathDetailScreen({super.key, required this.pathId});

  final String pathId;

  @override
  ConsumerState<PathDetailScreen> createState() => _PathDetailScreenState();
}

class _PathDetailScreenState extends ConsumerState<PathDetailScreen> {
  bool _showMoreExperiments = false;
  bool _showMoreQuestions = false;

  /// Macht sichtbar, was das Abhaken bewirkt: Ohne diese Rückmeldung bleibt
  /// unklar, dass gerade eine Frucht in "Entwicklung" entsteht oder wieder
  /// verschwindet (Nutzerfeedback).
  void _toggle({
    required String sourceId,
    required String sourceLabel,
    required String text,
  }) {
    final added = ref
        .read(observationsProvider.notifier)
        .toggleFromSource(
          sourceId: sourceId,
          sourceLabel: sourceLabel,
          text: text,
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            added
                ? 'Zu deiner Entwicklung hinzugefügt'
                : 'Aus deiner Entwicklung entfernt',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final paths = ref.watch(pathsProvider);
    final onboarding = ref.watch(onboardingProvider);
    final observations = ref.watch(observationsProvider);
    final textTheme = Theme.of(context).textTheme;

    PathArchetype? path;
    for (final candidate in paths) {
      if (candidate.id == widget.pathId) {
        path = candidate;
        break;
      }
    }

    if (path == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Text('Dieser Weg ist gerade nicht verfügbar.'),
          ),
        ),
      );
    }
    final resolvedPath = path;

    final interested = ref
        .watch(interestedPathsProvider)
        .contains(widget.pathId);
    final checkedSourceIds = observations
        .where((o) => o.sourceId != null)
        .map((o) => o.sourceId!)
        .toSet();

    final visibleExperiments = [
      ...resolvedPath.experiments,
      if (_showMoreExperiments) ...resolvedPath.moreExperiments,
    ];
    final visibleQuestions = [
      ...resolvedPath.questions,
      if (_showMoreQuestions) ...resolvedPath.moreQuestions,
    ];

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(resolvedPath.title, style: textTheme.displaySmall),
              const SizedBox(height: 24),
              Text(resolvedPath.einordnung, style: textTheme.bodyLarge),
              const SizedBox(height: 32),
              Text('Was das bedeuten könnte', style: textTheme.labelLarge),
              const SizedBox(height: 12),
              for (final facet in resolvedPath.facets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('—  ', style: textTheme.bodyLarge),
                      Expanded(child: Text(facet, style: textTheme.bodyLarge)),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Möglichkeiten, den Weg zu erkunden',
                style: textTheme.labelLarge,
              ),
              for (var i = 0; i < visibleExperiments.length; i++)
                _CheckableItem(
                  label: visibleExperiments[i].text,
                  caption: visibleExperiments[i].mode,
                  checked: checkedSourceIds.contains(
                    '${resolvedPath.id}.experiment.$i',
                  ),
                  onChanged: () => _toggle(
                    sourceId: '${resolvedPath.id}.experiment.$i',
                    sourceLabel: resolvedPath.title,
                    text: visibleExperiments[i].text,
                  ),
                ),
              if (!_showMoreExperiments &&
                  resolvedPath.moreExperiments.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextButton(
                    onPressed: () =>
                        setState(() => _showMoreExperiments = true),
                    child: const Text('Weitere Möglichkeiten zeigen'),
                  ),
                ),
              const SizedBox(height: 16),
              Text('Fragen zum Weiterdenken', style: textTheme.labelLarge),
              for (var i = 0; i < visibleQuestions.length; i++)
                _CheckableItem(
                  label: visibleQuestions[i],
                  checked: checkedSourceIds.contains(
                    '${resolvedPath.id}.question.$i',
                  ),
                  onChanged: () => _toggle(
                    sourceId: '${resolvedPath.id}.question.$i',
                    sourceLabel: resolvedPath.title,
                    text: visibleQuestions[i],
                  ),
                ),
              if (!_showMoreQuestions && resolvedPath.moreQuestions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextButton(
                    onPressed: () => setState(() => _showMoreQuestions = true),
                    child: const Text('Weitere Fragen zeigen'),
                  ),
                ),
              // Herleitung nur aus vorhandenen früheren Antworten (P4);
              // ohne sie entstünden Platzhaltersätze.
              if (onboarding.value != null &&
                  onboarding.need != null &&
                  onboarding.wish != null) ...[
                const SizedBox(height: 24),
                Text(
                  resolvedPath.connection(onboarding),
                  style: textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 32),
              OutlinedButton.icon(
                onPressed: () => ref
                    .read(interestedPathsProvider.notifier)
                    .toggle(widget.pathId),
                icon: Icon(interested ? Icons.star : Icons.star_border),
                label: Text(
                  interested
                      ? 'Interessant markiert'
                      : 'Als interessant markieren',
                ),
              ),
              const SizedBox(height: 24),
              const TestVersionNote(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ein abhakbares Experiment oder eine abhakbare Frage. Bewusst als
/// Checkbox statt als Button: Der Haken bleibt sichtbar bestehen (kein
/// Auslöse-Button, der nach dem Tippen wieder verschwindet) und lässt sich
/// durch erneutes Antippen wieder lösen.
class _CheckableItem extends StatelessWidget {
  const _CheckableItem({
    required this.label,
    required this.checked,
    required this.onChanged,
    this.caption,
  });

  final String label;
  final String? caption;
  final bool checked;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onChanged,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Checkbox(value: checked, onChanged: (_) => onChanged()),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (caption != null)
                      Text(
                        caption!,
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        label,
                        style: textTheme.bodyLarge?.copyWith(
                          decoration: checked
                              ? TextDecoration.lineThrough
                              : null,
                          color: checked
                              ? textTheme.bodyLarge?.color?.withValues(
                                  alpha: 0.6,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
