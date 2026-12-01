// Eingaben in die Entscheidungslogik (Plan §5.1).
//
// Jede Nutzerhandlung ist genau eine Eingabe. Das Protokoll dieser
// Eingaben ist die einzige Quelle des Gesprächsstands: Der Zustand wird
// daraus gefaltet (`ReflectionEngine.replay`).

import '../model/free_text.dart';
import '../model/vocabulary.dart';

sealed class ReflectionInput {
  const ReflectionInput();
}

/// Beginn einer Sitzung (NF §5.1).
final class StartSession extends ReflectionInput {
  /// Offener Einstieg („Was beschäftigt dich gerade?“).
  const StartSession.open() : area = null, direct = false;

  /// Direkter Einstieg; ohne Bereich fragt die App nach dem Bereich.
  const StartSession.direct([this.area]) : direct = true;

  final bool direct;
  final LifeArea? area;
}

/// Antwort auf die gerade gestellte Frage.
final class AnswerGiven extends ReflectionInput {
  const AnswerGiven(
    this.questionId, {
    this.optionIds = const [],
    this.freeText,
  });

  final String questionId;
  final List<String> optionIds;

  /// Wird gespeichert, aber nie ausgewertet (Plan §5.6).
  final FreeText? freeText;
}

/// Korrektur einer früheren Antwort derselben Sitzung (Plan §6.4).
final class AnswerRevised extends ReflectionInput {
  const AnswerRevised(
    this.answerId, {
    this.optionIds = const [],
    this.freeText,
  });

  final String answerId;
  final List<String> optionIds;
  final FreeText? freeText;
}

/// Ständige Bedienelemente (NF §2.1).
enum ControlKind {
  /// „Ich weiß es noch nicht“ → offen lassen.
  leaveOpen,

  /// „Ich weiß es noch nicht“ → Hilfe zur Orientierung.
  helpOrientation,

  skip,

  /// „Weiter anschauen“ (bewusste Fortsetzung).
  continueLooking,

  /// „Ich komme nicht weiter“.
  stuck,

  /// „Das ist mir gerade zu viel“.
  tooMuch,

  /// „Für heute abschließen“.
  close,

  pause,
}

final class Control extends ReflectionInput {
  const Control(this.kind);

  final ControlKind kind;
}

/// „Andere Richtung wählen“: eine Perspektive im Faden oder ein anderer
/// Bereich (NF §2.1).
final class OtherDirection extends ReflectionInput {
  const OtherDirection.perspective(Perspective this.perspective) : area = null;
  const OtherDirection.area(LifeArea this.area) : perspective = null;

  final Perspective? perspective;
  final LifeArea? area;
}

/// Wahl einer Option des aktuellen Angebots.
final class ChooseOffer extends ReflectionInput {
  const ChooseOffer(this.optionKey);

  /// `OfferOption.key` der gewählten Option.
  final String optionKey;
}

/// Ausdrückliche Ablehnung einer Option (Verknüpfung *nein*, NF §9.6) oder
/// Aufschub (*später*).
final class RejectOffer extends ReflectionInput {
  const RejectOffer(this.optionKey, {this.later = false});

  final String optionKey;
  final bool later;
}

/// Art eines Ablaufs (NF §2).
enum FlowKind { insight, possibilities, help }

/// Ergebnis eines Ablaufs.
enum FlowOutcome {
  /// Erkenntnis bestätigt oder verändert; Möglichkeiten- oder Hilfeablauf
  /// regulär beendet.
  completed,

  /// Erkenntnis verworfen bzw. „Die Erkenntnis reicht mir“ (abgelehnt).
  rejected,
}

/// Ein Schritt innerhalb eines laufenden Ablaufs. Die Inhalte der Abläufe
/// folgen in S5–S7; die Entscheidungslogik kennt nur ihre Grenzen.
final class FlowStepAnswered extends ReflectionInput {
  const FlowStepAnswered({this.freeText});

  final FreeText? freeText;
}

/// Ende des laufenden Ablaufs (→ W4, W5, W9).
final class FlowFinished extends ReflectionInput {
  const FlowFinished(this.outcome, {this.selectedArea, this.answerText});

  final FlowOutcome outcome;

  /// Hilfeführung 13.2: Antwort für die ursprüngliche Frage.
  final FreeText? answerText;

  /// Hilfeführung 13.1: Ein Bereich wurde gewählt.
  final LifeArea? selectedArea;
}

/// Fortsetzen nach einer Pause (NF §14: „Dort weitermachen“).
final class ResumeSession extends ReflectionInput {
  const ResumeSession();
}
