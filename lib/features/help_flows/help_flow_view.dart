// Hilfeführung im Reflexions-Screen (S7, NUTZERFUEHRUNG.md §13).
//
// Höchstens 4 Fragen, jede überspringbar, jederzeit abbrechbar. Antworten
// bleiben in diesem Widget und werden nicht gespeichert; festgehalten wird
// nur, was der Nutzer am Endpunkt ausdrücklich wählt. Keine Kette: am Ende
// geht es zurück zum Angebot (W9), nie in eine weitere Hilfeführung.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/reflection/stored_models.dart';
import '../../reflection/engine/inputs.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/vocabulary.dart';
import '../possibilities/possibilities_flow_view.dart';
import '../reflection/reflection_controller.dart';
import '../reflection/reflection_texts.dart';
import 'help_flow_definitions.dart';

/// Texte der Bedienung (VORLÄUFIG [A]).
abstract final class HelpFlowTexts {
  static const chooseTitle = 'Was trifft gerade am ehesten zu?';
  static const next = 'Weiter';
  static const skip = 'Überspringen';
  static const cancel = 'Abbrechen';
  static const yourAnswer = 'Deine Antwort (optional)';
  static const noArea = 'Lieber nicht festlegen';
  static const keepWords = 'Deine Worte festhalten';
  static const tryLittle = 'Etwas Kleines ausprobieren';
  static const tryLittleHint = 'um mehr herauszufinden';
  static const withoutKeeping = 'Ohne Festhalten weiter';
  // NF 16.4, RM §5
  static const addInterest = 'Als Interesse zu „Was ich mitbringe“ hinzufügen';
  static const interestAdded = 'Zu „Was ich mitbringe“ hinzugefügt.';
  static const experimentSaved = 'Dein Versuch ist festgehalten.';
  static const help = 'Hilfe und Unterstützung';
}

/// Welche Fassung von 13.5 gilt (NF §13.5 Nr. 2).
HelpFlow resolveHelpFlow(String id, SessionState session) {
  final t = session.thread;
  if (id == '13.5' && t != null && (t.burdenLevel >= 3 || t.sensitive)) {
    return helpFlow135Protected;
  }
  return helpFlows[id]!;
}

class HelpFlowView extends ConsumerStatefulWidget {
  const HelpFlowView({
    super.key,
    required this.helpFlowId,
    required this.catalog,
    required this.session,
  });

  /// `null` = „Ich komme nicht weiter“: freie Auswahl.
  final String? helpFlowId;
  final Catalog catalog;
  final SessionState session;

  @override
  ConsumerState<HelpFlowView> createState() => _HelpFlowViewState();
}

enum _Phase { steps, closing, endpoint, experiment }

class _HelpFlowViewState extends ConsumerState<HelpFlowView> {
  HelpFlow? _flow;
  final List<HelpStep> _queue = [];

  /// Antworten je gestellter Frage (`null` = übersprungen).
  final _answers = <String?>[];
  final _input = TextEditingController();
  late final _keep = TextEditingController();
  _Phase _phase = _Phase.steps;
  bool _interestAdded = false;
  bool _experimentSaved = false;

  ReflectionController get _controller =>
      ref.read(reflectionControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    final id = widget.helpFlowId;
    if (id != null && helpFlows.containsKey(id)) _select(id);
  }

  @override
  void dispose() {
    _input.dispose();
    _keep.dispose();
    super.dispose();
  }

  void _select(String id) {
    _flow = resolveHelpFlow(id, widget.session);
    _queue
      ..clear()
      ..addAll(_flow!.steps);
  }

  void _advance({String? answer}) {
    final text = answer?.trim();
    if (_queue.first is HelpQuestion) {
      _answers.add(text == null || text.isEmpty ? null : text);
    }
    _input.clear();
    setState(() {
      _queue.removeAt(0);
      if (_queue.isEmpty) _reachEnd();
    });
  }

  void _reachEnd() {
    final flow = _flow!;
    switch (flow.endpoint) {
      case HelpEndpoint.keepWords:
        _keep.text = _answers.nonNulls.lastOrNull ?? '';
        _phase = _Phase.endpoint;
      case HelpEndpoint.smallTrial:
        _phase = _Phase.endpoint;
      case HelpEndpoint.areaOrRest || HelpEndpoint.offer:
        // NF §13.2: Die Antwort zählt für die ursprüngliche Frage.
        final answer = _answers.nonNulls.lastOrNull;
        if (flow.id == '13.2' &&
            answer != null &&
            widget.session.helpOrigin != null) {
          _controller.finishHelp(answerText: answer);
        } else if (flow.closingText != null) {
          _phase = _Phase.closing;
        } else {
          _controller.finishHelp();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final flow = _flow;
    if (flow == null) return _chooser(t);
    if (_phase == _Phase.experiment) {
      return PossibilitiesFlowView(
        catalog: widget.catalog,
        session: widget.session,
        startWithExperiment: true,
        onExperimentDone: (saved) => setState(() {
          _experimentSaved = _experimentSaved || saved;
          _phase = _Phase.endpoint;
        }),
        suggestedWhat: flow.endpoint == HelpEndpoint.smallTrial
            ? (_answers.length >= 3 ? _answers[2] : null)
            : null,
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Text(flow.title, style: t.labelLarge),
        const SizedBox(height: 12),
        ...switch (_phase) {
          _Phase.steps => _stepView(_queue.first, t),
          _Phase.closing => [
            Text(flow.closingText!, style: t.headlineSmall),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _controller.finishHelp(),
              child: const Text(HelpFlowTexts.next),
            ),
          ],
          _Phase.endpoint => _endpointView(flow, t),
          _Phase.experiment => const <Widget>[],
        },
        if (flow == helpFlow135Protected) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.support_outlined),
            label: const Text(HelpFlowTexts.help),
            onPressed: () => context.push('/help'),
          ),
        ],
        if (_phase == _Phase.steps) ...[
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => _controller.finishHelp(),
            child: const Text(HelpFlowTexts.cancel),
          ),
        ],
      ],
    );
  }

  Widget _chooser(TextTheme t) => ListView(
    padding: const EdgeInsets.symmetric(vertical: 16),
    children: [
      Text(HelpFlowTexts.chooseTitle, style: t.headlineSmall),
      const SizedBox(height: 16),
      for (final f in helpFlows.values)
        Card(
          child: ListTile(
            title: Text(f.title),
            onTap: () => setState(() => _select(f.id)),
          ),
        ),
      Card(
        child: ListTile(
          title: const Text(helpFlowCloseTitle),
          // NF §13.7: wie „Für heute abschließen“.
          onTap: () => _controller.send(const Control(ControlKind.close)),
        ),
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () => _controller.finishHelp(),
        child: const Text(HelpFlowTexts.cancel),
      ),
    ],
  );

  List<Widget> _stepView(HelpStep step, TextTheme t) => switch (step) {
    HelpMessage(:final text) => [
      Text(text, style: t.headlineSmall),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: () => _advance(),
        child: const Text(HelpFlowTexts.next),
      ),
    ],
    HelpChoice(:final question, :final branches) => [
      Text(question, style: t.headlineSmall),
      const SizedBox(height: 16),
      for (final entry in branches.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(
            onPressed: () => setState(() {
              _queue
                ..removeAt(0)
                ..insertAll(0, entry.value);
              if (_queue.isEmpty) _reachEnd();
            }),
            child: Text(entry.key),
          ),
        ),
    ],
    HelpQuestion(:final text, areaChoice: true) => [
      Text(text, style: t.headlineSmall),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final area in LifeArea.values)
            ActionChip(
              label: Text(area.label),
              onPressed: () => _controller.finishHelp(area: area),
            ),
        ],
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () => _advance(),
        child: const Text(HelpFlowTexts.noArea),
      ),
    ],
    HelpQuestion(:final text, :final hint) => [
      Text(text, style: t.headlineSmall),
      const SizedBox(height: 16),
      TextField(
        controller: _input,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: HelpFlowTexts.yourAnswer,
          helperText: hint,
          helperMaxLines: 2,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        children: [
          FilledButton(
            onPressed: () => _advance(answer: _input.text),
            child: const Text(HelpFlowTexts.next),
          ),
          TextButton(
            onPressed: () => _advance(),
            child: const Text(HelpFlowTexts.skip),
          ),
        ],
      ),
    ],
  };

  List<Widget> _endpointView(HelpFlow flow, TextTheme t) => [
    if (flow.endpoint == HelpEndpoint.keepWords) ...[
      TextField(
        controller: _keep,
        minLines: 1,
        maxLines: 4,
        decoration: const InputDecoration(
          labelText: HelpFlowTexts.keepWords,
          border: OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: _keep.text.trim().isEmpty
            ? null
            : () => _controller.finishHelp(keepText: _keep.text.trim()),
        child: const Text(HelpFlowTexts.keepWords),
      ),
      const SizedBox(height: 8),
      if (_interestAdded)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(HelpFlowTexts.interestAdded),
        )
      else
        OutlinedButton(
          onPressed: _keep.text.trim().isEmpty
              ? null
              : () async {
                  await _controller.addBringAlong(
                    _keep.text.trim(),
                    BringAlongGroup.interests,
                  );
                  setState(() => _interestAdded = true);
                },
          child: const Text(HelpFlowTexts.addInterest),
        ),
      const SizedBox(height: 8),
    ],
    if (_experimentSaved)
      const Text(HelpFlowTexts.experimentSaved)
    else
      OutlinedButton(
        onPressed: () => setState(() => _phase = _Phase.experiment),
        child: const Text(
          '${HelpFlowTexts.tryLittle} – ${HelpFlowTexts.tryLittleHint}',
        ),
      ),
    const SizedBox(height: 8),
    TextButton(
      onPressed: () => _controller.finishHelp(),
      child: const Text(HelpFlowTexts.withoutKeeping),
    ),
    TextButton(
      onPressed: () => _controller.send(const Control(ControlKind.close)),
      child: const Text(ReflectionTexts.close),
    ),
  ];
}
