// Entscheidungslogik der Nutzerführung (NF §10, R0–R12).
//
// `step(state, input)` liefert zu jeder Eingabe genau eine Reaktion (T22).
// Der übergebene Zustand wird nicht verändert; `step` arbeitet auf einer
// Kopie. `replay` faltet ein Eingabeprotokoll zu einem Zustand (Plan §3.3).
//
// Freitext wird nur gespeichert, nie gelesen (Plan §5.6).

import '../model/catalog.dart';
import '../model/free_text.dart';
import '../model/vocabulary.dart';
import 'config.dart';
import 'derive.dart';
import 'inputs.dart';
import 'offers.dart';
import 'question_selection.dart';
import 'reactions.dart';
import 'state.dart';

/// Ergebnis eines Schritts.
final class ReflectionStep {
  const ReflectionStep(this.state, this.reaction, this.events);

  final SessionState state;
  final Reaction reaction;

  /// Wegpunkte, die diese Eingabe ausgelöst hat (für Tests und Protokoll).
  final Set<Waypoint> events;
}

/// Ungültige Eingabe (Programmierfehler der Oberfläche).
final class ReflectionInputError extends StateError {
  ReflectionInputError(super.message);
}

final class ReflectionEngine {
  ReflectionEngine(this.catalog, {this.config = const EngineConfig()});

  final Catalog catalog;
  final EngineConfig config;

  /// Faltet ein Eingabeprotokoll (Plan §3.3).
  ReflectionStep replay(
    List<ReflectionInput> log, {
    PriorKnowledge prior = PriorKnowledge.empty,
  }) {
    if (log.isEmpty) throw ArgumentError('Leeres Protokoll');
    var state = SessionState(prior: prior);
    late ReflectionStep last;
    for (final input in log) {
      last = step(state, input);
      state = last.state;
    }
    return last;
  }

  ReflectionStep step(SessionState state, ReflectionInput input) {
    final run = _Run(this, state.copy());
    final reaction = run.apply(input);
    return ReflectionStep(run.s, reaction, Set.unmodifiable(run.events));
  }
}

/// Ein einzelner Schritt mit seinem Arbeitszustand.
final class _Run {
  _Run(this.engine, this.s);

  final ReflectionEngine engine;
  final SessionState s;
  final Set<Waypoint> events = {};

  Catalog get catalog => engine.catalog;
  EngineConfig get config => engine.config;

  Reaction apply(ReflectionInput input) {
    if (s.closed) throw ReflectionInputError('Die Sitzung ist beendet.');

    // R0 Schutzmodus: nur feste Inhalte, Beenden oder Pause.
    if (s.protectionMode) {
      if (input case Control(kind: ControlKind.close || ControlKind.tooMuch)) {
        s.closed = true;
        return const SessionClosed(CloseKind.calm);
      }
      if (input case Control(kind: ControlKind.pause)) {
        s.paused = true;
        return const SessionPaused();
      }
      return ProtectionMode(_helpResourceIds());
    }

    if (s.paused) {
      s.paused = false;
      s.pending = s.beforePause;
      s.beforePause = null;
      if (input is ResumeSession) return _reemit();
    }

    return switch (input) {
      StartSession() => _start(input),
      ResumeSession() => _reemit(),
      Control() => _control(input.kind),
      AnswerGiven() => _answer(input),
      AnswerRevised() => _revise(input),
      OtherDirection() => _otherDirection(input),
      ChooseOffer() => _choose(input.optionKey),
      RejectOffer() => _reject(input),
      FlowStepAnswered() => _flowStep(),
      FlowFinished() => _finishFlow(input),
    };
  }

  // -------------------------------------------------------------------------
  // Einstieg (NF §5)
  // -------------------------------------------------------------------------

  Reaction _start(StartSession input) {
    if (s.started) throw ReflectionInputError('Sitzung läuft bereits.');
    s.started = true;
    s.prior.activeLifeSituations.forEach(s.lifeSituations.add);
    if (!input.direct) {
      s.entry = EntryStage.open;
      return _askEntry('q.entry.open');
    }
    if (input.area != null) {
      return _startThread(input.area!, ThreadOrigin.direct);
    }
    s.entry = EntryStage.areaChoice;
    return _askEntry('q.entry.area');
  }

  Reaction _askEntry(String questionId) => _ask(
    PendingQuestion(
      questionId: questionId,
      role: QuestionRole.entry,
      countsToBudget: false,
    ),
  );

  Reaction _entryAnswer(AnswerRecord rec) {
    final options = optionsOf(catalog, rec);
    switch (rec.questionId) {
      case 'q.entry.open':
        final concern = options
            .map((o) => o.selectsConcern)
            .nonNulls
            .firstOrNull;
        if (concern != null) return _setConcern(concern);
        if (options.any((o) => o.id == 'o.entry.open.life_situation')) {
          return _askEntry('q.entry.life_situation');
        }
        s.entry = EntryStage.selfAssign;
        return _askEntry('q.entry.self_assign');
      case 'q.entry.self_assign':
        final area = options.map((o) => o.selectsArea).nonNulls.firstOrNull;
        if (area != null) return _startThread(area, ThreadOrigin.entry);
        final concern = options
            .map((o) => o.selectsConcern)
            .nonNulls
            .firstOrNull;
        if (concern != null) return _setConcern(concern);
        return _askEntry('q.entry.area');
      case 'q.entry.area' || 'q.entry.a1':
        final areas = options.map((o) => o.selectsArea).nonNulls.toList();
        if (areas.isEmpty) return _entryOrientationOffer();
        s.pendingAreas
          ..clear()
          ..addAll(areas.skip(1));
        return _startThread(areas.first, ThreadOrigin.entry);
      case 'q.entry.a2':
        return _askEntry('q.entry.area');
      case 'q.entry.a3' || 'q.entry.life_situation':
        final situations = options
            .map((o) => o.lifeSituation)
            .nonNulls
            .toList();
        if (situations.isEmpty) return _askEntry('q.entry.area');
        s.lifeSituations.addAll(situations);
        return _lifeSituationOffer(situations);
    }
    throw ReflectionInputError('Unbekannte Einstiegsfrage ${rec.questionId}');
  }

  Reaction _setConcern(Concern concern) {
    s.concern = concern;
    s.entry = EntryStage.concernFollowUp;
    return switch (concern) {
      Concern.a1Orientation => _askEntry('q.entry.a1'),
      Concern.a2Overwhelmed => _askEntry('q.entry.a2'),
      Concern.a3TurningPoint => _askEntry('q.entry.a3'),
      Concern.a6Change => _startFlow(FlowKind.help, helpFlowId: '13.6'),
      _ => _askEntry('q.entry.area'),
    };
  }

  /// Bereichsvorschläge mit Bezug zur Lebenssituation (NF §5.5).
  Reaction _lifeSituationOffer(List<LifeSituationType> situations) {
    final options = <OfferOption>[];
    final seen = <LifeArea>{};
    for (final situation in situations) {
      for (final area in lifeSituationAreas[situation] ?? const <LifeArea>[]) {
        if (options.length == config.maxOfferOptions) break;
        if (!seen.add(area)) continue;
        options.add(
          OfferOption(
            kind: OfferKind.areaSuggestion,
            key: 'area:${area.code}',
            contentKey: 'area:${area.code}',
            area: area,
            lifeSituation: situation,
          ),
        );
      }
    }
    s.pending = PendingOffer(options, isEntry: true);
    return ShowOffer(
      options: options,
      continueLookingAvailable: false,
      helpVisible: false,
    );
  }

  Reaction _entryOrientationOffer() {
    const options = [
      OfferOption(
        kind: OfferKind.helpOrientation,
        key: 'help:13.1',
        contentKey: 'help:13.1',
        helpFlowId: '13.1',
      ),
    ];
    s.pending = const PendingOffer(options, isEntry: true);
    return const ShowOffer(
      options: options,
      continueLookingAvailable: false,
      helpVisible: false,
    );
  }

  // -------------------------------------------------------------------------
  // Fäden
  // -------------------------------------------------------------------------

  Reaction _startThread(
    LifeArea area,
    ThreadOrigin origin, {
    String? bridgeAnswerId,
    LifeSituationType? lifeSituation,
  }) {
    final t = ThreadState(area: area, origin: origin)
      ..bridgeAnswerId = bridgeAnswerId
      ..lifeSituationLage = lifeSituation;
    s.threads.add(t);
    s.current = s.threads.length - 1;
    s.entry = EntryStage.done;
    s.pendingAreas.remove(area);
    recomputeThread(s, s.current!, catalog, config);

    // A5: Startperspektive Spannungen & Zusammenhänge (NF §5.4).
    if (s.concern == Concern.a5Connections) {
      final q = selectCoreQuestion(
        catalog,
        s,
        area,
        Perspective.tensions,
        isStart: true,
      );
      if (q != null) {
        return _ask(
          PendingQuestion(
            questionId: q.id,
            role: QuestionRole.core,
            countsToBudget: false,
            perspective: Perspective.tensions,
          ),
        );
      }
    }
    return _nextQuestionOrOffer(explicit: false);
  }

  // -------------------------------------------------------------------------
  // Fragen stellen
  // -------------------------------------------------------------------------

  Reaction _ask(PendingQuestion pq) {
    final t = pq.role == QuestionRole.entry ? null : s.thread;
    final question = catalog.question(pq.questionId)!;
    s.askedQuestionIds.add(pq.questionId);
    if (t != null) {
      t.askedQuestionIds.add(pq.questionId);
      if (pq.role == QuestionRole.core && pq.perspective != null) {
        t.attempted.add(pq.perspective!);
      }
      if (pq.role == QuestionRole.valueTakeover) t.valueTakeoverAsked = true;
      if (!t.startQuestionAsked) {
        // Ausgangsfrage: zählt nicht zum Budget (NF §2, §6, T25).
        t.startQuestionAsked = true;
      } else if (pq.countsToBudget) {
        if (t.budgetUsed < config.questionBudget) {
          t.budgetUsed++;
        } else if (t.continuationLeft > 0) {
          t.continuationLeft--;
        }
      }
      final pathId = pq.pathId;
      if (pathId != null) {
        final path = catalog.path(pathId)!;
        if (t.activePathId != pathId) {
          t.activePathId = pathId;
          t.activePathOrigin = t.lastAnswerId;
          t.activePathProblem = pq.problemDeepening;
          if (t.usedPathIds.add(pathId)) t.deepenings++;
        }
        t.pathCursor = path.questionIds.indexOf(pq.questionId) + 1;
        if (pq.problemDeepening) t.problemDeepenings++;
        if (pq.tensionKey != null) s.deepenedTensionKeys.add(pq.tensionKey!);
      }
      t.whyStreak = question.isWhyQuestion ? t.whyStreak + 1 : 0;
    }
    s.pending = pq;
    return _questionReaction(pq);
  }

  AskQuestion _questionReaction(PendingQuestion pq) => AskQuestion(
    questionId: pq.questionId,
    area: pq.role == QuestionRole.entry ? null : s.thread?.area,
    variant: pq.variant,
    params: pq.params,
    countsToBudget: pq.countsToBudget,
    helpVisible: helpVisible(s),
  );

  /// R10–R12 mit Rückfall auf ein Angebot.
  Reaction _nextQuestionOrOffer({required bool explicit}) {
    final choice = chooseQuestion(catalog, s, config, explicit: explicit);
    if (choice.question != null) return _ask(choice.question!);
    final t = s.thread;
    if (choice.kernBecameProvisional && t != null) {
      t.kern = KernStatus.provisional;
      if (!t.w1Fired) {
        t.w1Fired = true;
        events.add(Waypoint.w1);
      }
    }
    return _offer();
  }

  // -------------------------------------------------------------------------
  // Antworten
  // -------------------------------------------------------------------------

  PendingQuestion _pendingQuestion(String? questionId) {
    final pending = s.pending;
    if (pending is! PendingQuestion ||
        (questionId != null && pending.questionId != questionId)) {
      throw ReflectionInputError('Antwort passt nicht zur gestellten Frage.');
    }
    return pending;
  }

  Reaction _answer(AnswerGiven input) {
    final pq = _pendingQuestion(input.questionId);
    final question = catalog.question(pq.questionId)!;
    for (final id in input.optionIds) {
      if (!question.optionIds.contains(id)) {
        throw ReflectionInputError(
          'Option $id gehört nicht zu ${question.id}.',
        );
      }
    }
    if (input.freeText != null && !question.allowsFreeText) {
      throw ReflectionInputError('${question.id} erlaubt keinen Freitext.');
    }
    final named = input.optionIds.isNotEmpty || input.freeText != null;
    final rec = _record(
      pq,
      named ? AnswerStatus.named : AnswerStatus.skipped,
      optionIds: input.optionIds,
      freeText: input.freeText,
    );

    // R0 Schutz.
    if (optionsOf(
      catalog,
      rec,
    ).any((o) => o.protection == ProtectionTag.signal)) {
      return _enterProtectionMode();
    }
    if (pq.role == QuestionRole.entry) return _entryAnswer(rec);
    return _threadAnswer(rec, pq);
  }

  AnswerRecord _record(
    PendingQuestion pq,
    AnswerStatus status, {
    List<String> optionIds = const [],
    FreeText? freeText,
  }) {
    final t = pq.role == QuestionRole.entry ? null : s.thread;
    final rec = AnswerRecord(
      id: 'a${++s.answerCounter}',
      questionId: pq.questionId,
      status: status,
      threadIndex: t == null ? null : s.current,
      area: t?.area,
      // Die Werte-Übernahme befüllt kein Feld; sie wirkt über die
      // Bestätigung (NF §7).
      perspective:
          pq.role == QuestionRole.valueTakeover ||
              pq.role == QuestionRole.perspectiveChange
          ? null
          : pq.perspective,
      optionIds: optionIds,
      freeText: freeText,
      pathId: pq.pathId,
    );
    s.answers.add(rec);
    t?.answerIds.add(rec.id);
    _liftRejections(rec);
    return rec;
  }

  Reaction _threadAnswer(AnswerRecord rec, PendingQuestion pq) {
    final t = s.thread!;
    final index = s.current!;
    final previousLevel = t.burdenLevel;

    if (pq.role == QuestionRole.valueTakeover &&
        rec.optionIds.contains('o.confirm.value.yes')) {
      t.valueTakeoverConfirmed = true;
    }
    recomputeThread(s, index, catalog, config);

    if (rec.status == AnswerStatus.named) {
      t.openSkipStreak = 0;
    } else {
      t.openSkipStreak++;
    }
    if (pq.perspective != null && pq.role != QuestionRole.valueTakeover) {
      t.lastPerspective = pq.perspective;
    }
    t.lastAnswerId = rec.id;
    final options = optionsOf(catalog, rec);
    for (final o in options) {
      if (o.direction != null) t.lastDirection = o.direction;
    }

    // Wegpunkte (NF §9.1).
    if (!t.w1Fired && t.kern != KernStatus.incomplete) {
      t.w1Fired = true;
      events.add(Waypoint.w1);
    }
    if (pq.countsToBudget &&
        baseBudgetExhausted(t, config) &&
        t.continuationLeft == 0) {
      events.add(Waypoint.w2);
    }
    if (pq.pathId != null && pq.pathId == t.activePathId) {
      final path = catalog.path(pq.pathId!)!;
      if (t.pathCursor >= path.questionIds.length) {
        t.activePathId = null;
        events.add(Waypoint.w3);
      }
    }
    if (t.openSkipStreak >= 2) {
      t.openSkipStreak = 0;
      events.add(Waypoint.w7);
    }
    if (options.any((o) => o.direction == DirectionTag.change)) {
      events.add(Waypoint.w8);
    }
    if (t.burdenLevel >= 3 &&
        (previousLevel < 3 || burdenOf(catalog, rec) == BurdenTag.high)) {
      events.add(Waypoint.w10);
    }

    if (events.isNotEmpty) {
      // Eine bewusste Fortsetzung gilt bis zum nächsten Wegpunkt (NF §6).
      t.continuationLeft = 0;
      return _offer();
    }
    return _nextQuestionOrOffer(explicit: false);
  }

  // -------------------------------------------------------------------------
  // Bedienelemente und Nutzerwahl (R1, R2)
  // -------------------------------------------------------------------------

  Reaction _control(ControlKind kind) {
    switch (kind) {
      case ControlKind.tooMuch:
        s.closed = true;
        return const SessionClosed(CloseKind.calm);
      case ControlKind.close:
        _markNotChosen();
        s.closed = true;
        return SessionClosed(
          CloseKind.withOptionalKeep,
          summaryAnswerIds: [
            for (final a in s.answers)
              if (a.isNamed && a.threadIndex != null) a.id,
          ],
        );
      case ControlKind.pause:
        s.paused = true;
        s.beforePause = s.pending;
        return const SessionPaused();
      case ControlKind.leaveOpen || ControlKind.skip:
        final pq = _pendingQuestion(null);
        final status = kind == ControlKind.leaveOpen
            ? AnswerStatus.leftOpen
            : AnswerStatus.skipped;
        if (pq.role == QuestionRole.entry) {
          _record(pq, status);
          if (kind == ControlKind.leaveOpen ||
              pq.questionId == 'q.entry.area') {
            return _entryOrientationOffer();
          }
          return _askEntry('q.entry.area');
        }
        final rec = _record(pq, status);
        return _threadAnswer(rec, pq);
      case ControlKind.helpOrientation:
        final pending = s.pending;
        final flow =
            pending is PendingQuestion && pending.role != QuestionRole.entry
            ? helpFlowFor(pending.perspective)
            : '13.1';
        final reaction = _startFlow(FlowKind.help, helpFlowId: flow);
        s.helpOrigin = pending is PendingQuestion ? pending : null;
        return reaction;
      case ControlKind.stuck:
        _markNotChosen();
        return _startFlow(FlowKind.help);
      case ControlKind.continueLooking:
        final t = s.thread;
        if (t == null || s.pending is! PendingOffer) return _reemit();
        _markNotChosen();
        _grantContinuation(t);
        return _nextQuestionOrOffer(explicit: true);
    }
  }

  /// Bei erschöpftem Budget gilt eine fragende Wahl als bewusste
  /// Fortsetzung (NF §6, §9.2 Rang 7).
  void _grantContinuation(ThreadState t) {
    if (baseBudgetExhausted(t, config) && t.continuationLeft == 0) {
      t.continuationLeft = config.continuationQuestions;
    }
  }

  void _markNotChosen({String? except}) {
    final pending = s.pending;
    if (pending is! PendingOffer || pending.isEntry) return;
    for (final o in pending.options) {
      if (o.key == except || o.kind == OfferKind.close) continue;
      s.notChosen[o.key] = (s.notChosen[o.key] ?? 0) + 1;
    }
  }

  OfferOption _pendingOption(String key) {
    final pending = s.pending;
    if (pending is PendingOffer) {
      for (final o in pending.options) {
        if (o.key == key) return o;
      }
    }
    throw ReflectionInputError('Option $key wird gerade nicht angeboten.');
  }

  Reaction _choose(String key) {
    final option = _pendingOption(key);
    _markNotChosen(except: key);
    final t = s.thread;
    switch (option.kind) {
      case OfferKind.close:
        return _control(ControlKind.close);
      case OfferKind.stabilizeResources ||
          OfferKind.transition ||
          OfferKind.crossCutting:
        _grantContinuation(t!);
        final p = option.perspective!;
        final q = selectCoreQuestion(catalog, s, t.area, p);
        if (q == null) return _offer();
        return _ask(
          PendingQuestion(
            questionId: q.id,
            role: QuestionRole.core,
            countsToBudget: true,
            perspective: p,
          ),
        );
      case OfferKind.stabilizeSelfDistance || OfferKind.perspectiveChange:
        if (t != null) _grantContinuation(t);
        final q = nextPerspectiveChangeQuestion(catalog, s);
        if (q == null) return _offer();
        return _ask(
          PendingQuestion(
            questionId: q.id,
            role: QuestionRole.perspectiveChange,
            countsToBudget: t != null,
          ),
        );
      case OfferKind.deepen:
        _grantContinuation(t!);
        final path = catalog.path(option.pathId!)!;
        final cursor = t.activePathId == path.id ? t.pathCursor : 0;
        final origin = option.answerId == null
            ? null
            : s.answer(option.answerId!);
        final problem =
            origin != null &&
            optionsOf(catalog, origin).any(
              (o) => o.deepeningPathId == path.id && o.burden != BurdenTag.none,
            );
        final q = catalog.question(path.questionIds[cursor])!;
        if (origin != null) t.lastAnswerId = origin.id;
        return _ask(
          PendingQuestion(
            questionId: q.id,
            role: q.kind == QuestionKind.safety
                ? QuestionRole.safety
                : QuestionRole.path,
            countsToBudget: q.kind != QuestionKind.safety,
            perspective: q.perspective,
            pathId: path.id,
            problemDeepening: problem,
          ),
        );
      case OfferKind.possibilities:
        return _startFlow(FlowKind.possibilities);
      case OfferKind.insight:
        if (option.insightKey != null) s.activeInsightKey = option.insightKey;
        return _startFlow(FlowKind.insight, insightKey: option.insightKey);
      case OfferKind.link:
        t!.linkAccepted = true;
        return _startThread(
          option.area!,
          ThreadOrigin.link,
          bridgeAnswerId: option.answerId,
        );
      case OfferKind.areaSuggestion:
        return _startThread(
          option.area!,
          ThreadOrigin.areaSuggestion,
          lifeSituation: option.lifeSituation,
        );
      case OfferKind.helpOrientation:
        return _startFlow(FlowKind.help, helpFlowId: option.helpFlowId);
    }
  }

  Reaction _reject(RejectOffer input) {
    final option = _pendingOption(input.optionKey);
    if (input.later) {
      s.notChosen[option.key] = (s.notChosen[option.key] ?? 0) + 1;
    } else if (option.kind == OfferKind.possibilities) {
      s.rejected[possibilitiesRejectionKey(option.area)] = _categoriesOfOffer(
        option,
      );
    } else {
      s.rejected[option.key] = _categoriesOfOffer(option);
    }
    if (option.kind == OfferKind.link) events.add(Waypoint.w6);
    return _offer();
  }

  Set<String> _categoriesOfOffer(OfferOption option) {
    final answer = option.answerId == null ? null : s.answer(option.answerId!);
    return {
      if (option.area != null) 'area:${option.area!.code}',
      if (option.kind == OfferKind.possibilities && option.area != null)
        'direction:${option.area!.code}',
      if (answer != null) ...categoriesOf(catalog, answer),
    };
  }

  /// „abgelehnt“ gilt, bis eine neue Angabe derselben Kategorie hinzukommt
  /// (NF §9.6).
  void _liftRejections(AnswerRecord rec) {
    if (rec.status != AnswerStatus.named) return;
    final categories = categoriesOf(catalog, rec);
    if (categories.isEmpty) return;
    s.rejected.removeWhere((_, cats) => cats.any(categories.contains));
    for (final entry in s.prior.rejectedOffers.entries) {
      if (entry.value.any(categories.contains)) {
        s.liftedPriorRejections.add(entry.key);
      }
    }
  }

  Reaction _otherDirection(OtherDirection input) {
    _markNotChosen();
    if (input.area != null) {
      return _startThread(input.area!, ThreadOrigin.otherDirection);
    }
    final t = s.thread;
    if (t == null) throw ReflectionInputError('Kein Faden aktiv.');
    final p = input.perspective!;
    // Benannte oder offen gelassene Felder werden nicht erneut erfragt (T13).
    if (t.field(p) != FieldStatus.empty) return _offer();
    final q = selectCoreQuestion(catalog, s, t.area, p);
    if (q == null) return _offer();
    _grantContinuation(t);
    return _ask(
      PendingQuestion(
        questionId: q.id,
        role: QuestionRole.core,
        countsToBudget: true,
        perspective: p,
        variant: q.variants.keys.where(s.lifeSituations.contains).firstOrNull,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Abläufe (R3)
  // -------------------------------------------------------------------------

  Reaction _startFlow(FlowKind kind, {String? helpFlowId, String? insightKey}) {
    s.activeFlow = kind;
    s.helpOrigin = null;
    s.activeHelpFlowId = helpFlowId;
    s.pending = const PendingFlow();
    return FlowStep(
      kind,
      helpFlowId: helpFlowId,
      insightKey: insightKey,
      started: true,
    );
  }

  Reaction _flowStep() {
    final kind = s.activeFlow;
    if (kind == null) throw ReflectionInputError('Kein Ablauf aktiv.');
    return FlowStep(
      kind,
      helpFlowId: s.activeHelpFlowId,
      insightKey: s.activeInsightKey,
    );
  }

  Reaction _finishFlow(FlowFinished input) {
    final kind = s.activeFlow;
    if (kind == null) throw ReflectionInputError('Kein Ablauf aktiv.');
    s.activeFlow = null;
    final rejected = input.outcome == FlowOutcome.rejected;
    switch (kind) {
      case FlowKind.insight:
        final key = s.activeInsightKey;
        s.activeInsightKey = null;
        if (key != null) {
          s.settledInsightKeys.add(key);
          if (rejected) s.rejected['insight:$key'] = {'insight:$key'};
        }
        events.add(Waypoint.w4);
      case FlowKind.possibilities:
        final area = s.thread?.area;
        if (rejected) {
          s.rejected['possibilities:${area?.code ?? 'free'}'] = {
            if (area != null) 'direction:${area.code}',
          };
        }
        events.add(Waypoint.w5);
      case FlowKind.help:
        s.activeHelpFlowId = null;
        s.helpFlowsCompleted++;
        events.add(Waypoint.w9);
        final origin = s.helpOrigin;
        s.helpOrigin = null;
        // NF §13.2: Die Antwort zählt für die ursprüngliche Frage.
        final text = input.answerText;
        if (text != null &&
            origin != null &&
            catalog.question(origin.questionId)!.allowsFreeText) {
          s.pending = origin;
          return _answer(AnswerGiven(origin.questionId, freeText: text));
        }
        if (input.selectedArea != null) {
          return _startThread(input.selectedArea!, ThreadOrigin.helpFlow);
        }
    }
    return _offer();
  }

  // -------------------------------------------------------------------------
  // Korrektur (Plan §6.4)
  // -------------------------------------------------------------------------

  Reaction _revise(AnswerRevised input) {
    final old = s.answer(input.answerId);
    if (old == null || !old.isCurrent || old.threadIndex == null) {
      throw ReflectionInputError(
        'Antwort ${input.answerId} kann nicht geändert werden.',
      );
    }
    final question = catalog.question(old.questionId)!;
    for (final id in input.optionIds) {
      if (!question.optionIds.contains(id)) {
        throw ReflectionInputError(
          'Option $id gehört nicht zu ${question.id}.',
        );
      }
    }
    final named = input.optionIds.isNotEmpty || input.freeText != null;
    final rec = AnswerRecord(
      id: 'a${++s.answerCounter}',
      questionId: old.questionId,
      status: named ? AnswerStatus.named : AnswerStatus.skipped,
      threadIndex: old.threadIndex,
      area: old.area,
      perspective: old.perspective,
      optionIds: input.optionIds,
      freeText: input.freeText,
      pathId: old.pathId,
    );
    old.supersededBy = rec.id;
    s.answers.add(rec);
    final t = s.threads[old.threadIndex!];
    t.answerIds.add(rec.id);
    if (t.lastAnswerId == old.id) t.lastAnswerId = rec.id;
    if (t.bridgeAnswerId == old.id) t.bridgeAnswerId = rec.id;
    _liftRejections(rec);

    if (optionsOf(
      catalog,
      rec,
    ).any((o) => o.protection == ProtectionTag.signal)) {
      return _enterProtectionMode();
    }
    // Alles Abhängige wird aus dem aktuellen Stand neu bewertet.
    recomputeThread(s, old.threadIndex!, catalog, config, fromScratch: true);
    t.lastDirection = null;
    for (final id in t.answerIds) {
      final a = s.answer(id);
      if (a == null || !a.isCurrent) continue;
      for (final o in optionsOf(catalog, a)) {
        if (o.direction != null) t.lastDirection = o.direction;
      }
    }
    return _reemit(rebuildOffer: true);
  }

  // -------------------------------------------------------------------------
  // Angebote, Schutz, Wiederanzeige
  // -------------------------------------------------------------------------

  Reaction _offer() {
    final options = buildOfferOptions(catalog, s, events, config);
    for (final o in options) {
      final key = o.insightKey;
      if (key != null && !key.startsWith('A:')) s.offeredPatternKeys.add(key);
    }
    s.pending = PendingOffer(options);
    return ShowOffer(
      options: options,
      continueLookingAvailable: _continueAvailable(),
      helpVisible: helpVisible(s),
    );
  }

  bool _continueAvailable() {
    final t = s.thread;
    if (t == null) return false;
    final probe = s.copy();
    final pt = probe.thread!;
    if (baseBudgetExhausted(pt, config) && pt.continuationLeft == 0) {
      pt.continuationLeft = config.continuationQuestions;
    }
    return chooseQuestion(catalog, probe, config, explicit: true).question !=
        null;
  }

  Reaction _reemit({bool rebuildOffer = false}) {
    final pending = s.pending;
    return switch (pending) {
      PendingQuestion() => _questionReaction(pending),
      PendingOffer() when rebuildOffer => _offer(),
      PendingOffer() => ShowOffer(
        options: pending.options,
        continueLookingAvailable: _continueAvailable(),
        helpVisible: helpVisible(s),
      ),
      PendingFlow() => FlowStep(
        s.activeFlow!,
        helpFlowId: s.activeHelpFlowId,
        insightKey: s.activeInsightKey,
      ),
      null => _offer(),
    };
  }

  Reaction _enterProtectionMode() {
    s.protectionMode = true;
    s.pending = null;
    s.activeFlow = null;
    if (s.current != null) recomputeThread(s, s.current!, catalog, config);
    return ProtectionMode(_helpResourceIds());
  }

  List<String> _helpResourceIds() {
    final area = s.thread?.area;
    return [
      for (final h in catalog.helpResources)
        if (!h.meta.deprecated &&
            (h.areas.isEmpty || (area != null && h.areas.contains(area))))
          h.id,
    ];
  }
}
