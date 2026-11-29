// Entwicklung (S6): festgehaltene Erkenntnisse und Experimente im
// Rückblick (MÖ §6, MASTER_SPEC §63). Keine Zahlen, keine Bewertung.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/reflection/stored_models.dart';
import '../life_compass/compass_map.dart';
import '../possibilities/experiment.dart';
import '../possibilities/experiment_evaluation_screen.dart';

class ReflectionDevelopmentSection extends ConsumerWidget {
  const ReflectionDevelopmentSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final insights =
        (ref.watch(compassDataProvider).value?.insights ?? const [])
            .where(
              (i) =>
                  i.status == InsightStatus.confirmed ||
                  i.status == InsightStatus.changed,
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final experiments = ref.watch(experimentsProvider).value ?? const [];
    if (insights.isEmpty && experiments.isEmpty) return const SizedBox.shrink();

    String date(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.';
    String status(Experiment e) => switch (e.status) {
      'evaluated' => 'ausgewertet',
      'dropped' => 'losgelassen',
      _ =>
        e.isDue(DateTime.now())
            ? 'bereit zum Zurückschauen'
            : 'läuft bis ${date(e.end)}',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (insights.isNotEmpty) ...[
          Text('Was du festgehalten hast', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final i in insights.take(10))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lightbulb_outline),
              title: Text(i.text),
              subtitle: Text(date(i.createdAt)),
            ),
          const SizedBox(height: 16),
        ],
        if (experiments.isNotEmpty) ...[
          Text('Deine kleinen Versuche', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final e in experiments.take(10))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.science_outlined),
              title: Text(e.what),
              subtitle: Text(
                [
                  status(e),
                  if (e.noticed != null) '„${e.noticed}“',
                ].join(' · '),
              ),
              onTap: e.status == 'planned'
                  ? () async {
                      await context.push('/experiment/${e.id}');
                      ref.invalidate(experimentsProvider);
                    }
                  : null,
            ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
