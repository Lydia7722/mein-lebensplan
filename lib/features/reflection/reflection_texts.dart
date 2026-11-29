// Oberflächentexte der Reflexion (S4).
//
// VORLÄUFIG [A]: Wo die Nutzerführung Formulierungen vorgibt, sind sie
// übernommen (Quelle im Kommentar). Die übrigen Texte sind zurückhaltend neu
// formuliert und vor einer Veröffentlichung redaktionell und – bei sensiblen
// Stellen – fachlich zu prüfen (CLAUDE.md §5, FP7).

import '../../reflection/engine/reactions.dart';
import '../../reflection/model/vocabulary.dart';

abstract final class ReflectionTexts {
  // Ständige Bedienelemente (NF §2.1)
  static const dontKnow = 'Ich weiß es noch nicht';
  static const leaveOpen = 'Offen lassen';
  static const helpOrientation = 'Hilfe zur Orientierung';
  static const skip = 'Überspringen';
  static const otherDirection = 'Andere Richtung wählen';
  static const continueLooking = 'Weiter anschauen';
  static const stuck = 'Ich komme nicht weiter';
  static const tooMuch = 'Das ist mir gerade zu viel';
  static const pause = 'Pause';
  static const close = 'Für heute abschließen';
  static const help = 'Hilfe und Unterstützung';

  /// Hinweis für Teile, die mit S5–S7 folgen (NEU).
  static const comingLater = 'folgt in einer späteren Version';

  // Eingabe (NEU)
  static const ownWords = 'Eigene Worte (optional)';
  static const next = 'Weiter';
  static const otherArea = 'Einen anderen Bereich anschauen';
  static const otherPerspective = 'Aus einem anderen Blickwinkel';

  // Wiederaufnahme (NF §14)
  static const resumeQuestion = 'Dort weitermachen oder neu beginnen?';
  static const resume = 'Dort weitermachen';
  static const startNew = 'Neu beginnen';

  // Einstiege (NF §5.1)
  static const openEntry = 'Was beschäftigt dich gerade?';
  static const directEntry =
      'Welchen Bereich deines Lebens möchtest du näher betrachten?';

  // Abschluss (NF §14)
  static const closedCalm =
      'Gut, dass du auf dich achtest. Du kannst jederzeit wiederkommen.';
  static const closedAcknowledgement =
      'Du hast einen ersten Überblick erstellt.';
  static const closedSummaryIntro = 'Heute hast du dir angeschaut:';
  static const closedNamedIntro = 'Du hast genannt:';
  static const backToToday = 'Zurück zu Heute';

  // Schutzmodus (Plan §5.5, vorläufig, FP7)
  static const protectionTitle = 'Hier geht es gerade um etwas Wichtigeres.';
  static const protectionText =
      'Wir unterbrechen die Reflexion an dieser Stelle. Bitte wende dich an '
      'Menschen, die dir jetzt direkt helfen können.';
  static const protectionKeepQuestion =
      'Möchtest du das bisher Gesagte speichern?';
  static const protectionDiscard = 'Nicht speichern und beenden';
  static const protectionKeep = 'Speichern und beenden';

  static const helpProvisional =
      'Vorläufige Hinweise: Inhalte und Kontaktangaben werden vor einer '
      'Veröffentlichung fachlich geprüft.';

  /// Beschriftung einer Angebotsoption (NF §9.2, §9.5, Beispiele §16).
  static String offer(
    OfferOption o, {
    String? questionText,
  }) => switch (o.kind) {
    OfferKind.close => close,
    // NF 16.3 Variante b
    OfferKind.stabilizeResources =>
      'Was dir in schwierigen Phasen geholfen hat',
    // NF 16.3 Variante b
    OfferKind.stabilizeSelfDistance ||
    OfferKind.perspectiveChange => 'Mal von außen draufschauen',
    // R8
    OfferKind.possibilities =>
      'Möglichkeiten anschauen – ohne dich festzulegen',
    // R6; NF 16.5: „Diese Spannung festhalten“
    OfferKind.insight =>
      (o.insightKey?.startsWith('C:') ?? false)
          ? 'Diese Spannung festhalten'
          : (o.insightKey?.startsWith('A:') ?? false)
          ? 'Zu „Was ich mitbringe“ hinzufügen'
          : 'Festhalten, was dir klar geworden ist',
    // R7
    OfferKind.link =>
      'Zusammenhang mit ${o.area?.label ?? 'einem anderen Bereich'} anschauen',
    OfferKind.helpOrientation => helpOrientation,
    OfferKind.deepen => 'Genauer anschauen',
    OfferKind.transition => transition(o.perspective),
    // NF §9.5 Nr. 3
    OfferKind.crossCutting => 'Wo wirkt sich das noch aus?',
    // NF §9.5 Nr. 4
    OfferKind.areaSuggestion =>
      o.lifeSituation == null
          ? o.area?.label ?? ''
          : '${o.area?.label} – im Zusammenhang mit '
                '${o.lifeSituation!.label}',
  };

  /// Natürlicher Übergang (Formulierungen aus NF §16, sonst NEU).
  static String transition(Perspective? p) => switch (p) {
    Perspective.situation => 'Wie es gerade aussieht',
    Perspective.experience => 'Wie es dir damit geht',
    Perspective.needs => 'Was du gerade brauchst',
    Perspective.valuesMotives => 'Was dir dabei wichtig ist',
    Perspective.resources => 'Was dir schon geholfen hat', // NF 16.3
    Perspective.tensions => 'Was passt zusammen, was reibt sich?', // 16.5
    Perspective.direction => 'Wie es sich verändern soll', // NF 16.3
    null => '',
  };

  /// Angebote, deren Ablauf noch nicht umgesetzt ist (S6, S7).
  static bool isAvailable(OfferOption o) => switch (o.kind) {
    OfferKind.possibilities || OfferKind.helpOrientation => false,
    _ => true,
  };
}

/// Texte des Erkenntnisablaufs und der Zusammenfassung (S5, VORLÄUFIG [A]).
abstract final class InsightTexts {
  static const basisIntro = 'Grundlage:';
  static const ownWords = 'Du hast geschrieben:';
  static const fits = 'Passt';
  static const rephrase = 'Anders formulieren';
  static const doesNotFit = 'Passt nicht';
  static const add = 'Hinzufügen';
  static const notNow = 'Nicht jetzt';
  static const keep = 'Festhalten';
  static const ownFormulation = 'In deinen Worten';
  static const userPromptHint = 'Mir ist klar geworden, dass …';
  static const saidSoFar = 'Das hast du bisher gesagt:';
  static const summaryNeeds = 'Was du brauchst:';
  static const summaryValues = 'Was dir wichtig ist:';
  static const summaryInsights = 'Was du festgehalten hast:';
  static const keepQuestion = 'Möchtest du etwas festhalten?';
  static const kept = 'Festgehalten.';
  static const nextStep = 'Dein kleiner nächster Schritt:';
}
