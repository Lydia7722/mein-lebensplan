// Möglichkeitenablauf (S6, MOEGLICHKEITEN.md §2–§5).
//
// Grenzen (MÖ §2.2): eine Einstiegsfrage, ein Möglichkeitsraum, eine kurze
// freiwillige Prüfung, ein Experiment-Format. Jeder Schritt ist
// überspringbar. Texte VORLÄUFIG [A], soweit nicht aus MÖ übernommen.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../reflection/engine/inputs.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/free_text.dart';
import '../../reflection/model/vocabulary.dart';
import '../reflection/reflection_controller.dart';
import '../reflection/reflection_texts.dart';
import 'experiment.dart';
import 'possibility_space.dart';

abstract final class PossibilityTexts {
  // MÖ §2.2
  static const intro =
      'Möglichkeiten heißt nicht, dass du etwas ändern musst. Dazu gehört '
      'auch, etwas beizubehalten oder anders darauf zu schauen.';
  static const look = 'Anschauen';
  static const enough = 'Die Erkenntnis reicht mir erst einmal';
  static const later = 'Später';
  static const enoughAck = 'Das ist ein guter Ort, um innezuhalten.';
  static const spaceTitle = 'Ein paar Möglichkeiten';
  static const own = 'Eigene Möglichkeit';
  static const resourceHint = 'Du hast genannt:';
  static const resourceQuestion = 'Könnte dir das hier helfen?';
  // MÖ §4
  static const checkTitle = 'Kurz prüfen, ohne zu entscheiden';
  static const obstacle =
      'Was könnte dir dabei in den Weg kommen, auch in '
      'dir selbst?';
  static const effort = 'Wie aufwendig wäre ein erster Versuch?';
  static const reversible = 'Ließe sich das wieder rückgängig machen?';
  // MÖ §5
  static const experimentTitle = 'Ein kleiner Versuch';
  static const what = 'Was möchtest du ausprobieren?';
  static const ifThen = 'Wenn … dann … (optional)';
  static const period = 'Wie lange?';
  static const watchFor = 'Worauf möchtest du achten? (optional)';
  static const success =
      'Was würdest du als Erfolg werten, unabhängig vom Ergebnis? (optional)';
  static const obstaclePlan = 'Wenn etwas dazwischenkommt, dann … (optional)';
  static const save = 'Versuch festhalten';
  static const withoutExperiment = 'Ohne Versuch abschließen';
}

enum _Step { intro, entry, space, check, experiment, enough }

class PossibilitiesFlowView extends ConsumerStatefulWidget {
  const PossibilitiesFlowView({
    super.key,
    required this.catalog,
    required this.session,
    this.startWithExperiment = false,
    this.suggestedWhat,
    this.onExperimentDone,
  });

  final Catalog catalog;
  final SessionState session;

  /// Hilfeführungen 13.3/13.6: direkt ins Experiment-Format (NF §13.6).
  final bool startWithExperiment;

  /// Vorbelegung „Was möchtest du ausprobieren?“ mit eigenen Worten.
  final String? suggestedWhat;

  /// Innerhalb einer Hilfeführung: Der Versuch wird gespeichert, ohne den
  /// Ablauf zu beenden; `true` = Versuch festgehalten (NF 16.4 Schritt 6).
  final void Function(bool saved)? onExperimentDone;

  @override
  ConsumerState<PossibilitiesFlowView> createState() =>
      _PossibilitiesFlowViewState();
}

class _PossibilitiesFlowViewState extends ConsumerState<PossibilitiesFlowView> {
  late _Step _step = widget.startWithExperiment
      ? _Step.experiment
      : _Step.intro;
  final _entry = TextEditingController();
  final _own = TextEditingController();
  late final _what = TextEditingController(text: widget.suggestedWhat);
  final _ifThen = TextEditingController();
  final _watch = TextEditingController();
  final _success = TextEditingController();
  final _obstacle = TextEditingController();
  final _obstaclePlan = TextEditingController();
  PossibilityOption? _chosen;
  String? _effort;
  String? _reversible;
  int _days = 7;

  ReflectionController get _controller =>
      ref.read(reflectionControllerProvider.notifier);

  @override
  void dispose() {
    for (final c in [
      _entry,
      _own,
      _what,
      _ifThen,
      _watch,
      _success,
      _obstacle,
      _obstaclePlan,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: switch (_step) {
        _Step.intro => _intro(textTheme),
        _Step.enough => _enoughView(textTheme),
        _Step.entry => _entryView(textTheme),
        _Step.space => _spaceView(textTheme),
        _Step.check => _checkView(textTheme),
        _Step.experiment => _experimentView(textTheme),
      },
    );
  }

  List<Widget> _intro(TextTheme t) => [
    Text(PossibilityTexts.intro, style: t.headlineSmall),
    const SizedBox(height: 24),
    FilledButton(
      onPressed: () => setState(
        () => _step = widget.session.thread == null
            ? _Step.experiment
            : _Step.entry,
      ),
      child: const Text(PossibilityTexts.look),
    ),
    TextButton(
      onPressed: () => setState(() => _step = _Step.enough),
      child: const Text(PossibilityTexts.enough),
    ),
    TextButton(
      onPressed: () => _controller.finishPossibilities(),
      child: const Text(PossibilityTexts.later),
    ),
  ];

  List<Widget> _enoughView(TextTheme t) => [
    Text(PossibilityTexts.enoughAck, style: t.headlineSmall),
    const SizedBox(height: 24),
    FilledButton(
      onPressed: () => _controller.finishPossibilities(enough: true),
      child: const Text(ReflectionTexts.next),
    ),
  ];

  List<Widget> _entryView(TextTheme t) => [
    Text(
      possibilityEntryQuestion(widget.catalog, widget.session),
      style: t.headlineSmall,
    ),
    const SizedBox(height: 16),
    TextField(
      controller: _entry,
      minLines: 1,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: ReflectionTexts.ownWords,
        border: OutlineInputBorder(),
      ),
    ),
    const SizedBox(height: 16),
    FilledButton(
      onPressed: () async {
        final text = _entry.text.trim();
        if (text.isNotEmpty) {
          await _controller.send(
            FlowStepAnswered(freeText: FreeText.fromUser(text)),
          );
        }
        setState(() => _step = _Step.space);
      },
      child: const Text(ReflectionTexts.next),
    ),
    TextButton(
      onPressed: () => setState(() => _step = _Step.space),
      child: const Text(ReflectionTexts.skip),
    ),
  ];

  List<Widget> _spaceView(TextTheme t) {
    final options = possibilitySpace(widget.catalog, widget.session);
    final hints = resourceHints(widget.catalog, widget.session);
    return [
      Text(PossibilityTexts.spaceTitle, style: t.headlineSmall),
      const SizedBox(height: 16),
      for (final o in options)
        Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            selected: _chosen == o,
            leading: Icon(
              _chosen == o
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            onTap: () => setState(() {
              _chosen = o;
              _own.clear();
            }),
            title: Text('Eine Möglichkeit wäre: ${o.text}'),
            subtitle: Text([o.direction.label, ?o.relation].join(' · ')),
          ),
        ),
      if (hints.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(
          '${PossibilityTexts.resourceHint} ${hints.map((h) => '„$h“').join(', ')}. '
          '${PossibilityTexts.resourceQuestion}',
          style: t.bodyMedium,
        ),
      ],
      const SizedBox(height: 16),
      TextField(
        controller: _own,
        decoration: const InputDecoration(
          labelText: PossibilityTexts.own,
          border: OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() => _chosen = null),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _chosen == null && _own.text.trim().isEmpty
            ? null
            : () => setState(() {
                _what.text = _chosen?.text ?? _own.text.trim();
                _step = _Step.check;
              }),
        child: const Text(ReflectionTexts.next),
      ),
      TextButton(
        onPressed: widget.onExperimentDone != null
            ? () => widget.onExperimentDone!(false)
            : () => _controller.finishPossibilities(),
        child: const Text(PossibilityTexts.withoutExperiment),
      ),
    ];
  }

  List<Widget> _checkView(TextTheme t) {
    Widget choice(
      String label,
      List<String> values,
      String? current,
      ValueChanged<String> onChanged,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.titleSmall),
        Wrap(
          spacing: 8,
          children: [
            for (final v in values)
              ChoiceChip(
                label: Text(v),
                selected: current == v,
                onSelected: (_) => setState(() => onChanged(v)),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
    return [
      Text(PossibilityTexts.checkTitle, style: t.headlineSmall),
      const SizedBox(height: 8),
      Text(_what.text, style: t.bodyLarge),
      const SizedBox(height: 16),
      TextField(
        controller: _obstacle,
        decoration: const InputDecoration(
          labelText: PossibilityTexts.obstacle,
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      choice(
        PossibilityTexts.effort,
        const ['klein', 'mittel', 'groß'],
        _effort,
        (v) => _effort = v,
      ),
      choice(
        PossibilityTexts.reversible,
        const ['ja', 'eher nicht', 'weiß nicht'],
        _reversible,
        (v) => _reversible = v,
      ),
      FilledButton(
        onPressed: () => setState(() => _step = _Step.experiment),
        child: const Text(ReflectionTexts.next),
      ),
      TextButton(
        onPressed: () => setState(() => _step = _Step.experiment),
        child: const Text(ReflectionTexts.skip),
      ),
    ];
  }

  List<Widget> _experimentView(TextTheme t) {
    Widget field(TextEditingController c, String label) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
    return [
      Text(PossibilityTexts.experimentTitle, style: t.headlineSmall),
      const SizedBox(height: 16),
      field(_what, PossibilityTexts.what),
      field(_ifThen, PossibilityTexts.ifThen),
      Text(PossibilityTexts.period, style: t.titleSmall),
      Wrap(
        spacing: 8,
        children: [
          for (final d in const [3, 7, 14])
            ChoiceChip(
              label: Text('$d Tage'),
              selected: _days == d,
              onSelected: (_) => setState(() => _days = d),
            ),
        ],
      ),
      const SizedBox(height: 12),
      field(_watch, PossibilityTexts.watchFor),
      field(_success, PossibilityTexts.success),
      field(_obstaclePlan, PossibilityTexts.obstaclePlan),
      FilledButton(
        onPressed: _what.text.trim().isEmpty ? null : _save,
        child: const Text(PossibilityTexts.save),
      ),
      TextButton(
        onPressed: () => _controller.finishPossibilities(),
        child: const Text(PossibilityTexts.withoutExperiment),
      ),
    ];
  }

  Future<void> _save() async {
    String? opt(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final now = DateTime.now();
    final experiment = Experiment(
      id: 'x${now.microsecondsSinceEpoch}',
      what: _what.text.trim(),
      start: now,
      end: now.add(Duration(days: _days)),
      direction: _chosen?.direction ?? PossibilityDirection.m5Explore,
      ideaId: _chosen?.ideaId,
      ifThen: opt(_ifThen),
      watchFor: opt(_watch),
      success: opt(_success),
      obstaclePlan: opt(_obstaclePlan),
    );
    final done = widget.onExperimentDone;
    if (done != null) {
      await _controller.saveExperiment(experiment);
      done(true);
    } else {
      await _controller.finishPossibilities(experiment: experiment);
    }
  }
}
