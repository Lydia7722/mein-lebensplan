// Reaktionen der Entscheidungslogik (NF §10: Frage, Angebot,
// Ablaufschritt, Abschluss, Pause oder Schutzmodus).
//
// Reaktionen enthalten keine Oberflächentexte für Angebote; sie nennen
// Art und Gegenstand. Die Formulierung übernimmt die Oberfläche (S4).

import '../model/vocabulary.dart';
import 'inputs.dart';

sealed class Reaction {
  const Reaction();
}

/// Eine Frage aus dem Katalog.
final class AskQuestion extends Reaction {
  const AskQuestion({
    required this.questionId,
    this.area,
    this.variant,
    this.params = const {},
    required this.countsToBudget,
    required this.helpVisible,
  });

  final String questionId;
  final LifeArea? area;

  /// Formulierungsvariante (z. B. Ruhestand, RM §4).
  final LifeSituationType? variant;

  /// Platzhalter im Fragetext, z. B. `{value}` bei der Werte-Übernahme.
  final Map<String, String> params;
  final bool countsToBudget;

  /// Hilfehinweis sichtbar (B3 oder `sensibel`, NF §8.3/§8.4).
  final bool helpVisible;
}

/// Art einer Angebotsoption (NF §9.2, §9.5).
enum OfferKind {
  /// „Für heute abschließen“ hervorgehoben (Rang 1).
  close,

  /// B3: Ressourcen (Rang 0).
  stabilizeResources,

  /// B3: Selbstdistanz (Rang 0).
  stabilizeSelfDistance,
  possibilities,
  insight,
  link,
  perspectiveChange,
  helpOrientation,

  /// Weiterverstehen: Vertiefen.
  deepen,

  /// Weiterverstehen: natürlicher Übergang.
  transition,

  /// Weiterverstehen: „Wo wirkt sich das noch aus?“.
  crossCutting,

  /// Weiterverstehen: Bereichsvorschlag (Lebenssituation oder weitere
  /// gewählte Bereiche).
  areaSuggestion,
}

/// Eine Option eines Angebots.
final class OfferOption {
  const OfferOption({
    required this.kind,
    required this.key,
    required this.contentKey,
    this.area,
    this.perspective,
    this.pathId,
    this.answerId,
    this.lifeSituation,
    this.insightKey,
    this.helpFlowId,
  });

  final OfferKind kind;

  /// Eindeutiger Schlüssel (Verlauf „nicht gewählt“ / „abgelehnt“).
  final String key;

  /// Inhaltsschlüssel für „keine doppelten Inhalte“ (NF §9.2).
  final String contentKey;
  final LifeArea? area;
  final Perspective? perspective;
  final String? pathId;
  final String? answerId;
  final LifeSituationType? lifeSituation;
  final String? insightKey;
  final String? helpFlowId;

  @override
  String toString() => 'OfferOption($key)';
}

/// Ein Angebot: höchstens drei Optionen plus ständige Bedienelemente.
final class ShowOffer extends Reaction {
  const ShowOffer({
    required this.options,
    required this.continueLookingAvailable,
    required this.helpVisible,
  });

  final List<OfferOption> options;

  /// „Weiter anschauen“ nur, wenn eine weitere Frage möglich ist (NF §2.1).
  final bool continueLookingAvailable;
  final bool helpVisible;
}

/// Ein Ablauf beginnt (R2) oder geht weiter (R3).
final class FlowStep extends Reaction {
  const FlowStep(
    this.kind, {
    this.helpFlowId,
    this.insightKey,
    this.started = false,
  });

  final FlowKind kind;

  /// Hilfeführung 13.1–13.6; `null` bei „Ich komme nicht weiter“ (Auswahl).
  final String? helpFlowId;
  final String? insightKey;
  final bool started;
}

enum CloseKind {
  /// „Das ist mir gerade zu viel“: ruhig, ohne Frage (NF §14).
  calm,

  /// „Für heute abschließen“: Zusammenfassung, eine optionale Frage.
  withOptionalKeep,
}

final class SessionClosed extends Reaction {
  const SessionClosed(this.kind, {this.summaryAnswerIds = const []});

  final CloseKind kind;

  /// Antworten für die Zusammenfassung aus den eigenen Angaben.
  final List<String> summaryAnswerIds;
}

final class SessionPaused extends Reaction {
  const SessionPaused();
}

/// Schutzmodus (R0): keine Reflexionsreaktion, nur feste Inhalte.
final class ProtectionMode extends Reaction {
  const ProtectionMode(this.helpResourceIds);

  final List<String> helpResourceIds;
}
