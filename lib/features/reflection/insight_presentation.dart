// Darstellung eines Erkenntniskandidaten (ERKENNTNISLOGIK §3, §10).
//
// Formulierungsvorlagen aus EL §3 (Tabelle) und §10.1 (sprachliche Stufen).
// Freitext wird nur wörtlich gezeigt („Du hast geschrieben: …“), nie
// ausgewertet (U1, EL §3). Gespeicherte Formulierungen sind VORLÄUFIG [A].

import '../../reflection/engine/state.dart';
import '../../reflection/insights/candidates.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/vocabulary.dart';

/// Eine Grundlage: gewählte Option oder eigene Worte.
final class InsightBasisItem {
  const InsightBasisItem(this.text, {this.ownWords = false});

  final String text;
  final bool ownWords;
}

final class InsightPresentation {
  const InsightPresentation({
    required this.candidate,
    required this.prompt,
    required this.basis,
    required this.statement,
    required this.userFormulates,
  });

  final InsightCandidate candidate;

  /// Frage an den Nutzer (EL §3, Formulierungsvorlage).
  final String prompt;
  final List<InsightBasisItem> basis;

  /// Satz, der bei „Passt“ gespeichert wird (in den Worten der Angaben).
  final String statement;

  /// Typ D: Der Nutzer formuliert selbst (NF 16.1 Schritt 10).
  final bool userFormulates;

  InsightType get type => candidate.type;
}

InsightPresentation? presentInsight(
  Catalog catalog,
  SessionState state,
  String key,
) {
  InsightCandidate? candidate;
  for (final c in insightCandidates(catalog, state)) {
    if (c.key == key) candidate = c;
  }
  if (candidate == null) return null;

  final basis = <InsightBasisItem>[];
  for (final id in candidate.answerIds) {
    final a = state.answer(id);
    if (a == null) continue;
    for (final optionId in a.optionIds) {
      final o = catalog.option(optionId);
      if (o != null && !o.isOther) basis.add(InsightBasisItem(o.label));
    }
    final text = a.freeText?.reveal();
    if (text != null && text.trim().isNotEmpty) {
      basis.add(InsightBasisItem(text.trim(), ownWords: true));
    }
  }
  final labels = [
    for (final b in basis)
      if (!b.ownWords) b.text,
  ];
  String quoted(String s) => '„$s“';

  switch (candidate.type) {
    case InsightType.a:
      final label = labels.isEmpty ? '' : labels.first;
      return InsightPresentation(
        candidate: candidate,
        prompt:
            'Du hast ${quoted(label)} genannt. Möchtest du das zu '
            '„Was ich mitbringe“ hinzufügen?',
        basis: basis,
        statement: label,
        userFormulates: false,
      );
    case InsightType.b:
      final category = _categoryLabel(candidate.key.substring(2));
      final areas = {
        for (final id in candidate.answerIds) state.answer(id)?.area?.label,
      }.nonNulls.toList();
      return InsightPresentation(
        candidate: candidate,
        prompt:
            '${quoted(category)} hast du in ${areas.length} '
            'Bereichen genannt: ${areas.join(', ')}. Möglicherweise ist dir '
            'das gerade allgemein wichtig. Passt das?',
        basis: basis,
        statement:
            '$category ist mir gerade in mehreren Bereichen wichtig: '
            '${areas.join(', ')}.',
        userFormulates: false,
      );
    case InsightType.c:
      final pair = TensionPair.fromCode(candidate.key.substring(2));
      return InsightPresentation(
        candidate: candidate,
        prompt:
            'Du hast sowohl ${quoted(pair.poleA)} als auch '
            '${quoted(pair.poleB)} berührt. Beides kann wichtig sein. '
            'Möchtest du diese Spannung festhalten?',
        basis: basis,
        statement: 'Mir ist beides wichtig: ${pair.poleA} und ${pair.poleB}.',
        userFormulates: false,
      );
    case InsightType.d:
      return InsightPresentation(
        candidate: candidate,
        prompt:
            'Du hast genannt: ${labels.map(quoted).join(', ')}. '
            'Möglicherweise hängen diese Dinge für dich zusammen. Was ist dir '
            'daran klar geworden?',
        basis: basis,
        statement: '',
        userFormulates: true,
      );
    case InsightType.e:
      final label = labels.isEmpty ? '' : labels.last;
      return InsightPresentation(
        candidate: candidate,
        prompt:
            'Eine mögliche Richtung für dich: ${quoted(label)}. '
            'Möchtest du sie festhalten?',
        basis: basis,
        statement: 'Eine Richtung für mich: $label.',
        userFormulates: false,
      );
  }
}

String _categoryLabel(String code) {
  final parts = code.split(':');
  if (parts.length != 2) return code;
  return switch (parts.first) {
    'need' => NeedCategory.fromCode(parts.last).label,
    'value' => ValueCategory.fromCode(parts.last).label,
    _ => code,
  };
}
