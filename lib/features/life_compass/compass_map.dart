// Kompass-Landkarte „Was ich über mich weiß“ (S5, U3).
//
// Zeigt über Sitzungen hinweg die genannten Bedürfnisse und Werte je
// Bereich, bestätigte wiederkehrende Themen (Typ B), festgehaltene
// Erkenntnisse und die letzten Sitzungen (U2). Keine Punktwerte, keine
// Fortschrittsbalken, keine Bewertung. Erkenntnisse mit geänderter
// Grundlage erscheinen getrennt und können erneut bestätigt werden
// (Plan §6.4). Antworten lassen sich ändern (Plan S5).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/reflection/session_condenser.dart';
import '../../data/reflection/stored_models.dart';
import '../../data/repositories/reflection_repository.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/vocabulary.dart';
import '../reflection/reflection_providers.dart';
import 'bring_along_section.dart';
import '../reflection/session_summary.dart';

final class CompassData {
  const CompassData({
    required this.catalog,
    required this.answers,
    required this.insights,
    required this.sessions,
    this.experiments = const [],
    this.lifeSituations = const [],
  });

  final Catalog catalog;
  final List<StoredAnswer> answers;
  final List<StoredInsight> insights;
  final List<StoredSession> sessions;
  final List<StoredExperiment> experiments;

  /// Aktive Lebenssituationen (RM §4 Nr. 3: jederzeit „nicht mehr aktuell“).
  final List<LifeSituationEntry> lifeSituations;

  bool get isEmpty => answers.isEmpty && insights.isEmpty;
}

final compassDataProvider = FutureProvider<CompassData>((ref) async {
  final catalog = await ref.watch(catalogProvider.future);
  final repo = ref.watch(reflectionRepositoryProvider);
  try {
    return CompassData(
      catalog: catalog,
      answers: await repo.answers(),
      insights: await repo.insights(),
      sessions: await repo.closedSessions(),
      experiments: await repo.experiments(),
      lifeSituations: await _activeSituations(repo),
    );
  } catch (_) {
    return CompassData(
      catalog: catalog,
      answers: const [],
      insights: const [],
      sessions: const [],
    );
  }
});

abstract final class CompassTexts {
  static const title = 'Was ich über mich weiß';
  static const intro =
      'Das hast du in deinen Reflexionen genannt. Es ist dein Stand heute – '
      'du kannst jede Angabe ändern.';
  static const empty =
      'Hier sammelt sich, was du in deinen Reflexionen nennst und festhältst.';
  static const needs = 'Was du brauchst';
  static const values = 'Was dir wichtig ist';
  static const themes = 'Wiederkehrende Themen';
  static const insights = 'Was du festgehalten hast';
  static const outdated = 'Grundlage geändert';
  static const outdatedHint =
      'Eine Angabe dazu hast du geändert. Gilt das für dich weiterhin?';
  static const stillValid = 'Gilt weiterhin';
  static const discard = 'Verwerfen';
  static const sessions = 'Deine letzten Reflexionen';
  static const change = 'Antwort ändern';
  static const situations = 'Deine Lebenssituation';
  static const situationsHint =
      'Du hast das genannt. Fragen dazu passen sich daran an.';
  static const notCurrent = 'Nicht mehr aktuell';
}

class CompassMap extends ConsumerWidget {
  const CompassMap({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(compassDataProvider).value;
    final textTheme = Theme.of(context).textTheme;
    if (data == null) return const SizedBox.shrink();

    final current = data.insights
        .where(
          (i) =>
              i.basis == InsightBasis.current &&
              (i.status == InsightStatus.confirmed ||
                  i.status == InsightStatus.changed),
        )
        .toList();
    final themes = current.where((i) => i.type == 'B').toList();
    final others = current.where((i) => i.type != 'B').toList();
    final outdated = data.insights
        .where(
          (i) =>
              i.basis == InsightBasis.outdated &&
              i.status != InsightStatus.rejected,
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(CompassTexts.title, style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          data.isEmpty ? CompassTexts.empty : CompassTexts.intro,
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (data.lifeSituations.isNotEmpty)
          _LifeSituations(entries: data.lifeSituations),
        for (final area in LifeArea.values) _AreaCard(area: area, data: data),
        const BringAlongSection(),
        if (themes.isNotEmpty)
          _InsightList(title: CompassTexts.themes, insights: themes),
        if (others.isNotEmpty)
          _InsightList(title: CompassTexts.insights, insights: others),
        if (outdated.isNotEmpty) _OutdatedList(insights: outdated),
        if (data.sessions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(CompassTexts.sessions, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final s in data.sessions.take(5))
            _SessionCard(session: s, data: data),
        ],
      ],
    );
  }
}

/// Nur aktive Lebenssituationen; ohne Datenbank keine.
Future<List<LifeSituationEntry>> _activeSituations(
  ReflectionRepository repo,
) async {
  try {
    return [
      for (final s in await repo.lifeSituations())
        if (s.active) s,
    ];
  } catch (_) {
    return const [];
  }
}

/// Lebenssituationen mit „Nicht mehr aktuell“ (RM §4 Nr. 3).
class _LifeSituations extends ConsumerWidget {
  const _LifeSituations({required this.entries});

  final List<LifeSituationEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(CompassTexts.situations, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(CompassTexts.situationsHint, style: textTheme.bodySmall),
            for (final e in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.type.label),
                trailing: TextButton(
                  onPressed: () async {
                    try {
                      await ref
                          .read(reflectionRepositoryProvider)
                          .setLifeSituation(e.type, active: false);
                    } catch (_) {
                      // Ohne Datenbank bleibt die Angabe unverändert.
                    }
                    ref.invalidate(compassDataProvider);
                  },
                  child: const Text(CompassTexts.notCurrent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AreaCard extends ConsumerWidget {
  const _AreaCard({required this.area, required this.data});

  final LifeArea area;
  final CompassData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final needs = <(StoredAnswer, String)>[];
    final values = <(StoredAnswer, String)>[];
    for (final a in data.answers) {
      if (a.area != area || a.status != StoredAnswerStatus.named) continue;
      final target = switch (a.perspective) {
        Perspective.needs => needs,
        Perspective.valuesMotives => values,
        _ => null,
      };
      if (target == null) continue;
      for (final id in a.optionIds) {
        final o = data.catalog.option(id);
        if (o == null || o.isOther) continue;
        // Präzisierungen aus Pfadfragen tragen keine Kategorie.
        if (identical(target, needs) ? o.needs.isEmpty : o.values.isEmpty) {
          continue;
        }
        if (target.any((e) => e.$2 == o.label)) continue;
        target.add((a, o.label));
      }
      final t = a.freeText?.trim();
      if (t != null && t.isNotEmpty) target.add((a, '„$t“'));
    }
    if (needs.isEmpty && values.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    Widget chips(String title, List<(StoredAnswer, String)> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (answer, label) in items)
              ActionChip(
                label: Text(label),
                tooltip: CompassTexts.change,
                onPressed: () => _changeAnswer(context, ref, answer),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(area.label, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            if (needs.isNotEmpty) chips(CompassTexts.needs, needs),
            if (values.isNotEmpty) chips(CompassTexts.values, values),
          ],
        ),
      ),
    );
  }

  /// „Antwort ändern“: neue Auswahl zur selben Frage. Abhängige
  /// Erkenntnisse werden neu bewertet (Plan §6.4).
  Future<void> _changeAnswer(
    BuildContext context,
    WidgetRef ref,
    StoredAnswer answer,
  ) async {
    final question = data.catalog.question(answer.questionId);
    if (question == null || question.optionIds.isEmpty) return;
    final selected = {...answer.optionIds};
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                question.text,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final id in question.optionIds)
                if (data.catalog.option(id) case final o? when !o.isOther)
                  CheckboxListTile(
                    value: selected.contains(id),
                    title: Text(o.label),
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        if (question.answerType == AnswerType.single) {
                          selected.clear();
                        }
                        selected.add(id);
                      } else {
                        selected.remove(id);
                      }
                    }),
                  ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.pop(context, selected),
                child: const Text('Übernehmen'),
              ),
            ],
          ),
        ),
      ),
    );
    if (result == null || result.isEmpty) return;
    final ids = result.toList();
    await ref
        .read(reflectionRepositoryProvider)
        .reviseAnswer(
          answer.id,
          optionIds: ids,
          categories: categoriesFor(data.catalog, ids),
          freeText: answer.freeText,
        );
    ref.invalidate(compassDataProvider);
  }
}

class _InsightList extends StatelessWidget {
  const _InsightList({required this.title, required this.insights});

  final String title;
  final List<StoredInsight> insights;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final i in insights)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lightbulb_outline),
              title: Text(i.text),
              subtitle: i.confirmedAt == null
                  ? null
                  : Text(_date(i.confirmedAt!)),
            ),
        ],
      ),
    );
  }
}

class _OutdatedList extends ConsumerWidget {
  const _OutdatedList({required this.insights});

  final List<StoredInsight> insights;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final repo = ref.read(reflectionRepositoryProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(CompassTexts.outdated, style: textTheme.titleMedium),
          Text(CompassTexts.outdatedHint, style: textTheme.bodySmall),
          for (final i in insights)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.text, style: textTheme.bodyLarge),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () async {
                            await repo.reconfirmInsight(i.id);
                            ref.invalidate(compassDataProvider);
                          },
                          child: const Text(CompassTexts.stillValid),
                        ),
                        TextButton(
                          onPressed: () async {
                            await repo.setInsightStatus(
                              i.id,
                              InsightStatus.rejected,
                            );
                            ref.invalidate(compassDataProvider);
                          },
                          child: const Text(CompassTexts.discard),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.data});

  final StoredSession session;
  final CompassData data;

  @override
  Widget build(BuildContext context) {
    final summary = SessionSummary.fromStored(
      data.catalog,
      session,
      data.answers,
      data.insights,
      experiments: data.experiments,
    );
    if (summary.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _date(session.closedAt ?? session.startedAt),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SessionSummaryView(summary: summary),
          ],
        ),
      ),
    );
  }
}

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
