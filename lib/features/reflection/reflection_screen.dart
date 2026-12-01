// Reflexions-Screen (S4): stellt die jeweilige Reaktion der
// Entscheidungslogik dar – Frage, Angebot, Ablaufschritt, Abschluss, Pause
// oder Schutzmodus. Keine Geschäftslogik: Eingaben gehen an den
// [ReflectionController]. Kein Fortschrittsbalken (NF §6).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../reflection/engine/inputs.dart';
import '../../reflection/engine/reactions.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/model/catalog.dart';
import '../../reflection/model/free_text.dart';
import '../../reflection/model/vocabulary.dart';
import '../help/help_screen.dart';
import '../help_flows/help_flow_view.dart';
import '../possibilities/possibilities_flow_view.dart';
import 'insight_flow_view.dart';
import 'reflection_controller.dart';
import 'reflection_providers.dart';
import 'reflection_texts.dart';
import 'session_summary.dart';

/// Wie der Screen geöffnet wurde.
enum ReflectionEntry { open, direct, resume, restart }

class ReflectionScreen extends ConsumerStatefulWidget {
  const ReflectionScreen({super.key, required this.entry, this.sessionId});

  final ReflectionEntry entry;

  /// Offene Sitzung bei [ReflectionEntry.resume] und
  /// [ReflectionEntry.restart].
  final String? sessionId;

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  Future<void> _begin() async {
    final controller = ref.read(reflectionControllerProvider.notifier);
    final current = ref.read(reflectionControllerProvider);
    // Eine laufende Sitzung im Speicher wird weitergeführt.
    final running =
        current.reaction is AskQuestion ||
        current.reaction is ShowOffer ||
        current.reaction is FlowStep;
    if (running && widget.entry != ReflectionEntry.restart) return;
    controller.reset();
    switch (widget.entry) {
      case ReflectionEntry.open:
        await controller.start(const StartSession.open());
      case ReflectionEntry.direct:
        await controller.start(const StartSession.direct());
      case ReflectionEntry.resume:
        await controller.resume(widget.sessionId!);
      case ReflectionEntry.restart:
        await controller.closeOpenAndStartNew(
          widget.sessionId!,
          const StartSession.open(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(reflectionControllerProvider);
    final catalog = ref.watch(catalogProvider).value;
    final reaction = view.reaction;
    final controller = ref.read(reflectionControllerProvider.notifier);
    final inSession =
        reaction is AskQuestion ||
        reaction is ShowOffer ||
        reaction is FlowStep;

    return PopScope(
      // Verlassen während einer Reflexion gilt als Pause (NF §14).
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop && inSession) {
          await controller.send(const Control(ControlKind.pause));
          controller.reset();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(view.session?.thread?.area.label ?? ''),
          actions: [
            const HelpAccessButton(),
            if (inSession)
              PopupMenuButton<ControlKind>(
                tooltip: 'Weitere Möglichkeiten',
                onSelected: (kind) => controller.send(Control(kind)),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: ControlKind.stuck,
                    child: Text(ReflectionTexts.stuck),
                  ),
                  PopupMenuItem(
                    value: ControlKind.pause,
                    child: Text(ReflectionTexts.pause),
                  ),
                  PopupMenuItem(
                    value: ControlKind.close,
                    child: Text(ReflectionTexts.close),
                  ),
                  PopupMenuItem(
                    value: ControlKind.tooMuch,
                    child: Text(ReflectionTexts.tooMuch),
                  ),
                ],
              ),
          ],
        ),
        body: SafeArea(
          child: catalog == null || view.loading || reaction == null
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: switch (reaction) {
                    AskQuestion() => _QuestionView(
                      key: ValueKey(
                        '${reaction.questionId}-${view.session?.answerCounter}',
                      ),
                      reaction: reaction,
                      catalog: catalog,
                      session: view.session!,
                    ),
                    ShowOffer() => _OfferView(
                      reaction: reaction,
                      catalog: catalog,
                      session: view.session!,
                    ),
                    FlowStep(kind: FlowKind.insight, :final insightKey?) =>
                      InsightFlowView(
                        key: ValueKey(insightKey),
                        insightKey: insightKey,
                        catalog: catalog,
                        session: view.session!,
                      ),
                    FlowStep(kind: FlowKind.possibilities) =>
                      PossibilitiesFlowView(
                        catalog: catalog,
                        session: view.session!,
                      ),
                    FlowStep(kind: FlowKind.help, :final helpFlowId) =>
                      HelpFlowView(
                        key: ValueKey(
                          'help-$helpFlowId-${view.session?.helpFlowsCompleted}',
                        ),
                        helpFlowId: helpFlowId,
                        catalog: catalog,
                        session: view.session!,
                      ),
                    FlowStep() => const _FlowPlaceholder(),
                    SessionClosed() => _ClosedView(
                      reaction: reaction,
                      catalog: catalog,
                      session: view.session!,
                    ),
                    SessionPaused() => const _PausedView(),
                    ProtectionMode() => _ProtectionView(
                      reaction: reaction,
                      catalog: catalog,
                      awaitingDecision: view.awaitingProtectionDecision,
                    ),
                  },
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Frage
// ---------------------------------------------------------------------------

class _QuestionView extends ConsumerStatefulWidget {
  const _QuestionView({
    super.key,
    required this.reaction,
    required this.catalog,
    required this.session,
  });

  final AskQuestion reaction;
  final Catalog catalog;
  final SessionState session;

  @override
  ConsumerState<_QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends ConsumerState<_QuestionView> {
  final Set<String> _selected = {};
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Question get _question =>
      widget.catalog.question(widget.reaction.questionId)!;

  String _questionText() {
    var text = _question.textFor(widget.reaction.variant);
    widget.reaction.params.forEach((k, v) => text = text.replaceAll('{$k}', v));
    final area = widget.reaction.area;
    if (area != null) text = text.replaceAll('{area}', area.label);
    return text;
  }

  /// Optionen, deren Ablauf erst später kommt.
  bool _availableInS4(AnswerOption o) => o.selectsConcern?.enabled ?? true;

  void _toggle(AnswerOption option) {
    setState(() {
      final single = _question.answerType == AnswerType.single;
      if (_selected.contains(option.id)) {
        _selected.remove(option.id);
      } else {
        if (single) _selected.clear();
        _selected.add(option.id);
      }
    });
  }

  bool get _hasAnswer => _selected.isNotEmpty || _text.text.trim().isNotEmpty;

  void _submit() {
    final text = _text.text.trim();
    ref
        .read(reflectionControllerProvider.notifier)
        .send(
          AnswerGiven(
            _question.id,
            optionIds: _selected.toList(),
            freeText: text.isEmpty ? null : FreeText.fromUser(text),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final controller = ref.read(reflectionControllerProvider.notifier);
    final options = [
      for (final id in _question.optionIds) ?widget.catalog.option(id),
    ];
    final showText = _question.allowsFreeText;
    final hasThread = widget.session.thread != null;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        if (widget.reaction.helpVisible) const _HelpHint(),
        Text(_questionText(), style: textTheme.headlineSmall),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options)
              _availableInS4(o)
                  ? FilterChip(
                      label: Text(o.label),
                      selected: _selected.contains(o.id),
                      onSelected: (_) => _toggle(o),
                    )
                  : Tooltip(
                      message: ReflectionTexts.comingLater,
                      child: FilterChip(
                        label: Text(
                          '${o.label} (${ReflectionTexts.comingLater})',
                        ),
                        selected: false,
                        onSelected: null,
                      ),
                    ),
          ],
        ),
        if (showText) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            minLines: 1,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: ReflectionTexts.ownWords,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _hasAnswer ? _submit : null,
          child: const Text(ReflectionTexts.next),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => _showDontKnow(context, controller),
              child: const Text(ReflectionTexts.dontKnow),
            ),
            TextButton(
              onPressed: () => controller.send(const Control(ControlKind.skip)),
              child: const Text(ReflectionTexts.skip),
            ),
            if (hasThread)
              TextButton(
                onPressed: () => showOtherDirection(context, controller),
                child: const Text(ReflectionTexts.otherDirection),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _showDontKnow(
    BuildContext context,
    ReflectionController controller,
  ) async {
    final choice = await showModalBottomSheet<ControlKind>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text(ReflectionTexts.leaveOpen),
              onTap: () => Navigator.pop(context, ControlKind.leaveOpen),
            ),
            ListTile(
              title: const Text(ReflectionTexts.helpOrientation),
              onTap: () => Navigator.pop(context, ControlKind.helpOrientation),
            ),
          ],
        ),
      ),
    );
    if (choice != null) await controller.send(Control(choice));
  }
}

/// „Andere Richtung wählen“: Perspektive im Faden oder anderer Bereich.
Future<void> showOtherDirection(
  BuildContext context,
  ReflectionController controller,
) async {
  final input = await showModalBottomSheet<ReflectionInput>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const ListTile(title: Text(ReflectionTexts.otherPerspective)),
          for (final p in Perspective.values)
            ListTile(
              title: Text(ReflectionTexts.transition(p)),
              onTap: () =>
                  Navigator.pop(context, OtherDirection.perspective(p)),
            ),
          const Divider(),
          const ListTile(title: Text(ReflectionTexts.otherArea)),
          for (final a in LifeArea.values)
            ListTile(
              title: Text(a.label),
              onTap: () => Navigator.pop(context, OtherDirection.area(a)),
            ),
        ],
      ),
    ),
  );
  if (input != null) await controller.send(input);
}

// ---------------------------------------------------------------------------
// Angebot
// ---------------------------------------------------------------------------

class _OfferView extends ConsumerWidget {
  const _OfferView({
    required this.reaction,
    required this.catalog,
    required this.session,
  });

  final ShowOffer reaction;
  final Catalog catalog;
  final SessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(reflectionControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final hasClose = reaction.options.any((o) => o.kind == OfferKind.close);
    // Nach einem festgehaltenen Versuch in diesem Faden keine erneute
    // Möglichkeiten-Option (PO-Entscheidung 2026-12-01).
    final tried = ref
        .watch(reflectionControllerProvider)
        .experimentThreads
        .contains(session.current ?? -1);
    final options = [
      for (final o in reaction.options)
        if (!(tried && o.kind == OfferKind.possibilities)) o,
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        if (reaction.helpVisible) const _HelpHint(),
        SaidSoFar(catalog: catalog, session: session),
        Text('Wie möchtest du weitermachen?', style: textTheme.headlineSmall),
        const SizedBox(height: 16),
        for (final o in options) _offerTile(context, controller, o),
        if (reaction.continueLookingAvailable)
          _tile(
            context,
            title: ReflectionTexts.continueLooking,
            onTap: () =>
                controller.send(const Control(ControlKind.continueLooking)),
          ),
        if (session.thread != null)
          _tile(
            context,
            title: ReflectionTexts.otherDirection,
            onTap: () => showOtherDirection(context, controller),
          ),
        if (!hasClose)
          _tile(
            context,
            title: ReflectionTexts.close,
            onTap: () => controller.send(const Control(ControlKind.close)),
          ),
      ],
    );
  }

  Widget _offerTile(
    BuildContext context,
    ReflectionController controller,
    OfferOption o,
  ) {
    final available = ReflectionTexts.isAvailable(o);
    String? subtitle;
    if (!available) {
      subtitle = ReflectionTexts.comingLater;
    } else if (o.kind == OfferKind.deepen && o.pathId != null) {
      final path = catalog.path(o.pathId!);
      final next = path == null
          ? null
          : catalog.question(path.questionIds[_cursor(path)]);
      subtitle = next?.text;
    }
    return _tile(
      context,
      title: ReflectionTexts.offer(o),
      subtitle: subtitle,
      emphasized: o.kind == OfferKind.close,
      onTap: available ? () => controller.send(ChooseOffer(o.key)) : null,
    );
  }

  int _cursor(DeepeningPath path) {
    final t = session.thread;
    if (t != null && t.activePathId == path.id) {
      return t.pathCursor.clamp(0, path.questionIds.length - 1);
    }
    return 0;
  }

  Widget _tile(
    BuildContext context, {
    required String title,
    String? subtitle,
    bool emphasized = false,
    VoidCallback? onTap,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      title: Text(
        title,
        style: emphasized ? const TextStyle(fontWeight: FontWeight.w600) : null,
      ),
      subtitle: subtitle == null ? null : Text(subtitle),
      enabled: onTap != null,
      onTap: onTap,
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    ),
  );
}

// ---------------------------------------------------------------------------
// Abschluss, Pause, Abläufe, Schutz
// ---------------------------------------------------------------------------

class _ClosedView extends ConsumerWidget {
  const _ClosedView({
    required this.reaction,
    required this.catalog,
    required this.session,
  });

  final SessionClosed reaction;
  final Catalog catalog;
  final SessionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final calm = reaction.kind == CloseKind.calm;
    final view = ref.watch(reflectionControllerProvider);
    final summary = SessionSummary.fromState(
      catalog,
      session,
      insights: view.savedInsights,
      nextStep: view.nextStep,
    );

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: [
        if (calm) ...[
          Text(ReflectionTexts.closedCalm, style: textTheme.titleLarge),
          const SizedBox(height: 24),
          const _HelpHint(),
        ] else ...[
          SessionSummaryView(summary: summary),
          Text(
            ReflectionTexts.closedAcknowledgement,
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          if (view.ownInsightSaved)
            Text(InsightTexts.kept, style: textTheme.bodyLarge)
          else
            const OwnInsightField(),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            ref.read(reflectionControllerProvider.notifier).reset();
            _leave(context, ref);
          },
          child: const Text(ReflectionTexts.backToToday),
        ),
      ],
    );
  }
}

class _PausedView extends ConsumerWidget {
  const _PausedView();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Pausiert. Du kannst später dort weitermachen.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            ref.read(reflectionControllerProvider.notifier).reset();
            _leave(context, ref);
          },
          child: const Text(ReflectionTexts.backToToday),
        ),
      ],
    ),
  );
}

/// Abläufe (Erkenntnis, Möglichkeiten, Hilfeführungen) folgen mit S5–S7.
/// Sie sind in S4 nicht wählbar; dieser Platzhalter greift nur, falls doch
/// ein Ablauf beginnt.
class _FlowPlaceholder extends ConsumerWidget {
  const _FlowPlaceholder();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Dieser Teil ${ReflectionTexts.comingLater}.'),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => ref
              .read(reflectionControllerProvider.notifier)
              .send(const Control(ControlKind.close)),
          child: const Text(ReflectionTexts.close),
        ),
      ],
    ),
  );
}

class _ProtectionView extends ConsumerWidget {
  const _ProtectionView({
    required this.reaction,
    required this.catalog,
    required this.awaitingDecision,
  });

  final ProtectionMode reaction;
  final Catalog catalog;
  final bool awaitingDecision;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final controller = ref.read(reflectionControllerProvider.notifier);
    final resources = [
      for (final h in catalog.helpResources)
        if (reaction.helpResourceIds.contains(h.id)) h,
    ];
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: [
        Text(ReflectionTexts.protectionTitle, style: textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(ReflectionTexts.protectionText, style: textTheme.bodyLarge),
        const SizedBox(height: 16),
        for (final h in resources) HelpResourceCard(resource: h),
        Text(ReflectionTexts.helpProvisional, style: textTheme.bodySmall),
        if (awaitingDecision) ...[
          const SizedBox(height: 24),
          Text(
            ReflectionTexts.protectionKeepQuestion,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => controller.endProtection(keepAnswers: false),
            child: const Text(ReflectionTexts.protectionDiscard),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => controller.endProtection(keepAnswers: true),
            child: const Text(ReflectionTexts.protectionKeep),
          ),
        ],
      ],
    );
  }
}

/// Sichtbarer Hilfehinweis bei B3 oder `sensibel` (NF §8.3, §8.4).
class _HelpHint extends StatelessWidget {
  const _HelpHint();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: OutlinedButton.icon(
      icon: const Icon(Icons.support_outlined),
      label: const Text(ReflectionTexts.help),
      onPressed: () => context.push('/help'),
    ),
  );
}

/// Zurück zu „Heute“, unabhängig davon, von wo aus die Reflexion begann
/// (PO-Entscheidung 2026-12-01). „Heute“ lädt die offene Sitzung neu.
void _leave(BuildContext context, WidgetRef ref) {
  ref.invalidate(openReflectionSessionProvider);
  context.go('/today');
}
