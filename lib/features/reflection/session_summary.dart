// Zusammenfassung einer Sitzung aus den eigenen Angaben, ohne Deutung
// (NF §14, U2). Dieselbe Darstellung im Abschluss und im Kompass.

import 'package:flutter/material.dart';

import '../../data/reflection/stored_models.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/vocabulary.dart';
import 'reflection_texts.dart';

final class SessionSummary {
  const SessionSummary({
    this.date,
    this.areas = const [],
    this.needs = const [],
    this.values = const [],
    this.named = const [],
    this.ownWords = const [],
    this.insights = const [],
    this.nextStep,
  });

  final DateTime? date;
  final List<String> areas;
  final List<String> needs;
  final List<String> values;

  /// Weitere genannte Angaben (Situation, Erleben, …).
  final List<String> named;

  /// Eigene Worte, wörtlich (U1).
  final List<String> ownWords;
  final List<String> insights;

  /// Kleiner nächster Schritt (Experiment, S6).
  final String? nextStep;

  bool get isEmpty =>
      areas.isEmpty &&
      needs.isEmpty &&
      values.isEmpty &&
      named.isEmpty &&
      ownWords.isEmpty &&
      insights.isEmpty &&
      nextStep == null;

  /// Aus dem laufenden Gesprächsstand.
  factory SessionSummary.fromState(
    Catalog catalog,
    SessionState state, {
    List<String> insights = const [],
    String? nextStep,
  }) {
    final b = _Builder(catalog);
    for (final a in state.answers) {
      if (!a.isNamed || a.threadIndex == null) continue;
      b.add(a.perspective, a.optionIds, a.freeText?.reveal());
    }
    return b.build(
      areas: [for (final t in state.threads) t.area.label],
      insights: insights,
      nextStep: nextStep,
    );
  }

  /// Aus gespeicherten Daten (Kompass).
  factory SessionSummary.fromStored(
    Catalog catalog,
    StoredSession session,
    List<StoredAnswer> answers,
    List<StoredInsight> insights, {
    List<StoredExperiment> experiments = const [],
  }) {
    final b = _Builder(catalog);
    final areas = <String>[];
    for (final a in answers) {
      if (a.sessionId != session.id || !a.isCurrent) continue;
      if (a.status != StoredAnswerStatus.named || a.area == null) continue;
      if (!areas.contains(a.area!.label)) areas.add(a.area!.label);
      b.add(a.perspective, a.optionIds, a.freeText);
    }
    return b.build(
      date: session.closedAt ?? session.startedAt,
      areas: areas,
      insights: [
        for (final i in insights)
          if (i.sessionId == session.id && i.status != InsightStatus.rejected)
            i.text,
      ],
      nextStep: experiments
          .where((e) => e.data['sessionId'] == session.id)
          .map((e) => e.data['what'] as String?)
          .nonNulls
          .firstOrNull,
    );
  }
}

final class _Builder {
  _Builder(this.catalog);

  final Catalog catalog;
  final needs = <String>[];
  final values = <String>[];
  final named = <String>[];
  final ownWords = <String>[];

  void add(Perspective? perspective, List<String> optionIds, String? text) {
    for (final id in optionIds) {
      final o = catalog.option(id);
      if (o == null || o.isOther || o.selectsArea != null) continue;
      // Nur Optionen mit Bedürfnis- bzw. Wertekategorie zählen als solche;
      // Präzisierungen aus Pfadfragen (z. B. „Gedanken“) sind Angaben.
      final target = switch (perspective) {
        Perspective.needs when o.needs.isNotEmpty => needs,
        Perspective.valuesMotives when o.values.isNotEmpty => values,
        _ => named,
      };
      if (!target.contains(o.label)) target.add(o.label);
    }
    final t = text?.trim();
    if (t != null && t.isNotEmpty) ownWords.add(t);
  }

  SessionSummary build({
    DateTime? date,
    required List<String> areas,
    required List<String> insights,
    String? nextStep,
  }) => SessionSummary(
    date: date,
    areas: areas,
    needs: needs,
    values: values,
    named: named,
    ownWords: ownWords,
    insights: insights,
    nextStep: nextStep,
  );
}

/// Darstellung der Zusammenfassung.
class SessionSummaryView extends StatelessWidget {
  const SessionSummaryView({super.key, required this.summary});

  final SessionSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget section(String title, List<String> items, {bool quote = false}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: 4),
              for (final i in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    quote ? '· „$i“' : '· $i',
                    style: textTheme.bodyLarge,
                  ),
                ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (summary.areas.isNotEmpty)
          section(ReflectionTexts.closedSummaryIntro, summary.areas),
        if (summary.needs.isNotEmpty)
          section(InsightTexts.summaryNeeds, summary.needs),
        if (summary.values.isNotEmpty)
          section(InsightTexts.summaryValues, summary.values),
        if (summary.named.isNotEmpty)
          section(ReflectionTexts.closedNamedIntro, summary.named),
        if (summary.ownWords.isNotEmpty)
          section(InsightTexts.ownWords, summary.ownWords, quote: true),
        if (summary.insights.isNotEmpty)
          section(InsightTexts.summaryInsights, summary.insights),
        if (summary.nextStep != null)
          section(InsightTexts.nextStep, [summary.nextStep!]),
      ],
    );
  }
}
