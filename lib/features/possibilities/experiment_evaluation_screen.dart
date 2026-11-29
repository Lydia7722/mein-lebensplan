// Auswertung eines Experiments (S6, MOEGLICHKEITEN.md §6).
//
// Höchstens vier freiwillige Fragen, jederzeit überspringbar. Kein
// Misserfolg, keine Bewertung. Die letzte Frage führt zu einer eigenen
// Erkenntnis (Typ F). Danach: weitermachen, loslassen oder abschließen.
// Die Auswertung läuft außerhalb einer Reflexionssitzung [TE]; sie verändert
// den Gesprächsstand nicht.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/reflection/stored_models.dart';
import '../../data/repositories/reflection_repository.dart';
import '../help/help_screen.dart';
import '../reflection/reflection_texts.dart';
import 'experiment.dart';

/// Alle Experimente, neueste zuerst.
final experimentsProvider = FutureProvider<List<Experiment>>((ref) async {
  try {
    final stored = await ref.watch(reflectionRepositoryProvider).experiments();
    return [for (final e in stored) Experiment.fromStored(e)]
      ..sort((a, b) => b.start.compareTo(a.start));
  } catch (_) {
    return const [];
  }
});

/// Ein fälliges Experiment für „Heute“ (NF §14: höchstens ein Element).
final dueExperimentProvider = FutureProvider<Experiment?>((ref) async {
  final all = await ref.watch(experimentsProvider.future);
  final now = DateTime.now();
  for (final e in all.reversed) {
    if (e.isDue(now)) return e;
  }
  return null;
});

abstract final class EvaluationTexts {
  static String title(String what) => 'Dein Versuch: „$what“';
  // MÖ §6
  static const tried = 'Was hast du ausprobiert?';
  static const asPlanned = 'wie geplant';
  static const differently = 'anders';
  static const notDone = 'bin nicht dazu gekommen';
  static const notDoneAck = 'Das passiert oft. Was ist dazwischengekommen?';
  static const noticed = 'Was hast du bemerkt?';
  static const surprised = 'Was hat dich überrascht?';
  static const meaning =
      'Was sagt das über das, was dir wichtig ist oder was du brauchst?';
  static const continueIt = 'Weitermachen';
  static const letGo = 'Loslassen';
  static const finish = 'Abschließen';
  static const thanks = 'Danke, dass du hingeschaut hast.';
}

class ExperimentEvaluationScreen extends ConsumerStatefulWidget {
  const ExperimentEvaluationScreen({super.key, required this.experimentId});

  final String experimentId;

  @override
  ConsumerState<ExperimentEvaluationScreen> createState() =>
      _ExperimentEvaluationScreenState();
}

class _ExperimentEvaluationScreenState
    extends ConsumerState<ExperimentEvaluationScreen> {
  ExperimentTried? _tried;
  final _noticed = TextEditingController();
  final _surprised = TextEditingController();
  final _meaning = TextEditingController();
  bool _done = false;

  @override
  void dispose() {
    _noticed.dispose();
    _surprised.dispose();
    _meaning.dispose();
    super.dispose();
  }

  Future<void> _complete(Experiment e, String status) async {
    final repo = ref.read(reflectionRepositoryProvider);
    final now = DateTime.now();
    String? opt(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    var updated = e.copyWith(
      status: status,
      tried: _tried,
      noticed: opt(_noticed),
      surprised: opt(_surprised),
    );
    if (status == 'planned') {
      // Weitermachen: neuer Zeitraum gleicher Länge.
      final length = e.end.difference(e.start);
      updated = updated.copyWith(start: now, end: now.add(length));
    }
    try {
      await repo.saveExperiment(updated.toStored(now));
      final meaning = opt(_meaning);
      if (meaning != null) {
        await repo.saveInsight(
          StoredInsight(
            id: '${e.id}/F',
            type: 'F',
            status: InsightStatus.confirmed,
            text: meaning,
            basisAnswerIds: const [],
            areas: [?e.area],
            createdAt: now,
            confirmedAt: now,
            sessionId: e.sessionId,
          ),
        );
      }
    } catch (_) {
      // Ohne Datenbank bleibt die Auswertung unverändert; kein Absturz.
    }
    ref.invalidate(experimentsProvider);
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final experiment = ref
        .watch(experimentsProvider)
        .value
        ?.where((e) => e.id == widget.experimentId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: experiment == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(24),
                children: _done
                    ? [
                        Text(
                          EvaluationTexts.thanks,
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go('/today'),
                          child: const Text(ReflectionTexts.backToToday),
                        ),
                      ]
                    : _questions(experiment, textTheme),
              ),
      ),
    );
  }

  List<Widget> _questions(Experiment e, TextTheme t) {
    Widget field(TextEditingController c, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        minLines: 1,
        maxLines: 4,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
    final notDone = _tried == ExperimentTried.notDone;
    return [
      Text(EvaluationTexts.title(e.what), style: t.headlineSmall),
      const SizedBox(height: 16),
      Text(EvaluationTexts.tried, style: t.titleSmall),
      Wrap(
        spacing: 8,
        children: [
          for (final (value, label) in const [
            (ExperimentTried.asPlanned, EvaluationTexts.asPlanned),
            (ExperimentTried.differently, EvaluationTexts.differently),
            (ExperimentTried.notDone, EvaluationTexts.notDone),
          ])
            ChoiceChip(
              label: Text(label),
              selected: _tried == value,
              onSelected: (_) => setState(() => _tried = value),
            ),
        ],
      ),
      const SizedBox(height: 16),
      if (notDone)
        field(_noticed, EvaluationTexts.notDoneAck)
      else ...[
        field(_noticed, EvaluationTexts.noticed),
        field(_surprised, EvaluationTexts.surprised),
      ],
      field(_meaning, EvaluationTexts.meaning),
      Wrap(
        spacing: 8,
        children: [
          FilledButton(
            onPressed: () => _complete(e, 'evaluated'),
            child: const Text(EvaluationTexts.finish),
          ),
          OutlinedButton(
            onPressed: () => _complete(e, 'planned'),
            child: const Text(EvaluationTexts.continueIt),
          ),
          TextButton(
            onPressed: () => _complete(e, 'dropped'),
            child: const Text(EvaluationTexts.letGo),
          ),
        ],
      ),
    ];
  }
}
