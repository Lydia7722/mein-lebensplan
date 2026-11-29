// Erkenntnisablauf (S5, ERKENNTNISLOGIK §3, §6), eigene Erkenntnis beim
// Abschluss (Typ F, NF §14) und Spiegelung an Wegpunkten (U1).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/reflection/stored_models.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/insights/candidates.dart';
import '../../reflection/model/catalog.dart';
import 'insight_presentation.dart';
import 'reflection_controller.dart';
import 'reflection_texts.dart';

class InsightFlowView extends ConsumerStatefulWidget {
  const InsightFlowView({
    super.key,
    required this.insightKey,
    required this.catalog,
    required this.session,
  });

  final String insightKey;
  final Catalog catalog;
  final SessionState session;

  @override
  ConsumerState<InsightFlowView> createState() => _InsightFlowViewState();
}

class _InsightFlowViewState extends ConsumerState<InsightFlowView> {
  final _text = TextEditingController();
  bool _rephrasing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final controller = ref.read(reflectionControllerProvider.notifier);
    final p = presentInsight(widget.catalog, widget.session, widget.insightKey);
    if (p == null) {
      // Grundlage nicht mehr vorhanden (z. B. nach einer Korrektur): Der
      // Ablauf endet ohne Speichern.
      return Center(
        child: FilledButton(
          onPressed: controller.abandonInsight,
          child: const Text(ReflectionTexts.next),
        ),
      );
    }
    final ownWords = [
      for (final b in p.basis)
        if (b.ownWords) b.text,
    ];
    final writing = p.userFormulates || _rephrasing;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Text(p.prompt, style: textTheme.headlineSmall),
        if (ownWords.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(InsightTexts.ownWords, style: textTheme.titleSmall),
          for (final w in ownWords) Text('„$w“', style: textTheme.bodyLarge),
        ],
        const SizedBox(height: 24),
        if (writing) ...[
          TextField(
            controller: _text,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: InsightTexts.ownFormulation,
              hintText: InsightTexts.userPromptHint,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _text.text.trim().isEmpty
                ? null
                : () => controller.finishInsight(
                    p,
                    status: p.userFormulates
                        ? InsightStatus.confirmed
                        : InsightStatus.changed,
                    text: _text.text.trim(),
                  ),
            child: const Text(InsightTexts.keep),
          ),
          TextButton(
            onPressed: () => controller.finishInsight(p),
            child: const Text(InsightTexts.notNow),
          ),
        ] else if (p.type == InsightType.a) ...[
          FilledButton(
            onPressed: () =>
                controller.finishInsight(p, status: InsightStatus.confirmed),
            child: const Text(InsightTexts.add),
          ),
          TextButton(
            onPressed: () => controller.finishInsight(p),
            child: const Text(InsightTexts.notNow),
          ),
        ] else ...[
          FilledButton(
            onPressed: () =>
                controller.finishInsight(p, status: InsightStatus.confirmed),
            child: const Text(InsightTexts.fits),
          ),
          OutlinedButton(
            onPressed: () => setState(() => _rephrasing = true),
            child: const Text(InsightTexts.rephrase),
          ),
          TextButton(
            onPressed: () => controller.finishInsight(p),
            child: const Text(InsightTexts.doesNotFit),
          ),
        ],
      ],
    );
  }
}

/// „Möchtest du etwas festhalten?“ beim Abschluss (Typ F, NF §14).
class OwnInsightField extends ConsumerStatefulWidget {
  const OwnInsightField({super.key});

  @override
  ConsumerState<OwnInsightField> createState() => _OwnInsightFieldState();
}

class _OwnInsightFieldState extends ConsumerState<OwnInsightField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        InsightTexts.keepQuestion,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _text,
        minLines: 2,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: InsightTexts.userPromptHint,
          border: OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        onPressed: _text.text.trim().isEmpty
            ? null
            : () => ref
                  .read(reflectionControllerProvider.notifier)
                  .keepOwnInsight(_text.text.trim()),
        child: const Text(InsightTexts.keep),
      ),
    ],
  );
}

/// Spiegelung an Wegpunkten: das bisher Gesagte im aktuellen Faden, eigene
/// Worte wörtlich (U1, EL §2 „Spiegelung“). Keine Auswertung.
class SaidSoFar extends StatelessWidget {
  const SaidSoFar({super.key, required this.catalog, required this.session});

  final Catalog catalog;
  final SessionState session;

  @override
  Widget build(BuildContext context) {
    final index = session.current;
    if (index == null) return const SizedBox.shrink();
    final labels = <String>[];
    final own = <String>[];
    for (final a in session.answers) {
      if (a.threadIndex != index || !a.isNamed) continue;
      for (final id in a.optionIds) {
        final o = catalog.option(id);
        if (o != null && !o.isOther && !labels.contains(o.label)) {
          labels.add(o.label);
        }
      }
      final t = a.freeText?.reveal().trim();
      if (t != null && t.isNotEmpty) own.add(t);
    }
    if (labels.isEmpty && own.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(InsightTexts.saidSoFar, style: textTheme.titleSmall),
            const SizedBox(height: 4),
            for (final l in labels) Text('· $l', style: textTheme.bodyMedium),
            if (own.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(InsightTexts.ownWords, style: textTheme.titleSmall),
              for (final w in own) Text('„$w“', style: textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
