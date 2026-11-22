// Startwerte der Nutzerführung (NF §6, §8.2, §9.2, ERKENNTNISLOGIK §4).
//
// Alle Werte sind vorläufige, konfigurierbare Startwerte [A] und an dieser
// einen Stelle gebündelt (offene Punkte O1, O12).

final class EngineConfig {
  const EngineConfig({
    this.questionBudget = 3,
    this.continuationQuestions = 2,
    this.threadsForOrientation = 2,
    this.maxOfferOptions = 3,
    this.maxWhyStreak = 2,
    this.maxNewPatternsPerSession = 1,
    this.b1Noticeable = 1,
    this.b2High = 1,
    this.b2Noticeable = 2,
    this.b3High = 2,
    this.maxNotChosenRepeats = 1,
  });

  /// Fragen pro Faden nach der Ausgangsfrage (NF §6).
  final int questionBudget;

  /// Zusätzliche Fragen je bewusster Fortsetzung (NF §6).
  final int continuationQuestions;

  /// Ab so vielen Fäden steht „Für heute abschließen“ vorn (NF §6).
  final int threadsForOrientation;

  /// Höchstzahl Optionen je Angebot (NF §9.2).
  final int maxOfferOptions;

  /// Höchstens so viele Warum-Fragen in Folge (NF §6).
  final int maxWhyStreak;

  /// Neue Musterkandidaten (Typ B–E) je Sitzung (EL §4).
  final int maxNewPatternsPerSession;

  /// Belastungsstufen (NF §8.2): B1 ab so vielen `spürbar`.
  final int b1Noticeable;

  /// B2 ab so vielen `hoch` …
  final int b2High;

  /// … oder so vielen `spürbar`.
  final int b2Noticeable;

  /// B3 ab so vielen `hoch` im Faden.
  final int b3High;

  /// „nicht gewählt“ darf so oft erneut erscheinen (NF §9.6).
  final int maxNotChosenRepeats;
}
