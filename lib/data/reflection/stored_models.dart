// Gespeicherte Reflexionsdaten (Plan §3.3). Reine Datenklassen der
// Datenschicht; Freitext liegt hier als gespeicherter Text vor.

import '../../reflection/model/vocabulary.dart';

enum SessionStatus { active, paused, closed, protection }

final class StoredSession {
  const StoredSession({
    required this.id,
    required this.startedAt,
    required this.status,
    this.closedAt,
  });

  final String id;
  final DateTime startedAt;
  final SessionStatus status;
  final DateTime? closedAt;
}

/// Ergebnis einer Antwort (wie im Gesprächsstand).
enum StoredAnswerStatus { named, leftOpen }

final class StoredAnswer {
  const StoredAnswer({
    required this.id,
    required this.sessionId,
    required this.questionId,
    required this.status,
    required this.createdAt,
    this.questionKind,
    this.area,
    this.perspective,
    this.optionIds = const [],
    this.freeText,
    this.pathId,
    this.categories = const [],
    this.supersededBy,
  });

  /// Global eindeutig: `<sessionId>/<Antwort-ID der Sitzung>`.
  final String id;
  final String sessionId;
  final String questionId;

  /// `core`, `deepening`, `entry`, … (aus dem Katalog zum Zeitpunkt der
  /// Antwort).
  final String? questionKind;
  final LifeArea? area;
  final Perspective? perspective;
  final List<String> optionIds;
  final String? freeText;
  final StoredAnswerStatus status;
  final String? pathId;

  /// Bedürfnis- und Wertekategorien der gewählten Optionen (`need:…`,
  /// `value:…`) für Muster über Sitzungen hinweg (EL §3, Typ B).
  final List<String> categories;
  final String? supersededBy;
  final DateTime createdAt;

  bool get isCurrent => supersededBy == null;
}

enum InsightStatus { proposed, confirmed, changed, rejected }

/// Aktualität der Grundlage (Plan §6.4). Kein fünfter Status.
enum InsightBasis { current, outdated }

final class StoredInsight {
  const StoredInsight({
    required this.id,
    required this.type,
    required this.status,
    required this.text,
    required this.basisAnswerIds,
    required this.createdAt,
    this.areas = const [],
    this.origin = 'free',
    this.confirmedAt,
    this.basis = InsightBasis.current,
    this.basisChangedAt,
    this.sessionId,
  });

  final String id;

  /// `A`–`F` oder `plus`.
  final String type;
  final InsightStatus status;
  final String text;
  final List<String> basisAnswerIds;
  final List<LifeArea> areas;
  final String origin;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final InsightBasis basis;
  final DateTime? basisChangedAt;

  /// Sitzung, in der die Erkenntnis entstand (U2); `null` bei Erkenntnissen
  /// außerhalb einer Sitzung.
  final String? sessionId;
}

final class InsightRevision {
  const InsightRevision({
    required this.insightId,
    required this.at,
    required this.event,
    this.text,
    this.basisAnswerIds = const [],
  });

  final String insightId;
  final DateTime at;

  /// `proposed`, `confirmed`, `changed`, `rejected`, `basisOutdated`,
  /// `reconfirmed`.
  final String event;
  final String? text;
  final List<String> basisAnswerIds;
}

final class LifeSituationEntry {
  const LifeSituationEntry({
    required this.type,
    required this.since,
    required this.active,
  });

  final LifeSituationType type;
  final DateTime since;
  final bool active;
}

/// „Was ich mitbringe“ (RM §5, P5).
final class BringAlongItem {
  const BringAlongItem({
    required this.id,
    required this.text,
    required this.group,
    required this.createdAt,
    this.sourceAnswerId,
  });

  final String id;
  final String text;

  /// `interests`, `strengths`, `experiences`, `support`.
  final String group;
  final String? sourceAnswerId;
  final DateTime createdAt;
}

/// Gruppen von „Was ich mitbringe“ (RM §5).
enum BringAlongGroup {
  interests('interests', 'Interessen'),
  strengths('strengths', 'Fähigkeiten und Stärken'),
  experiences('experiences', 'Erfahrungen'),
  support('support', 'Unterstützung durch andere');

  const BringAlongGroup(this.code, this.label);

  final String code;
  final String label;

  static BringAlongGroup fromCode(String code) => values.firstWhere(
    (g) => g.code == code,
    orElse: () => BringAlongGroup.strengths,
  );
}

/// Experiment (MOEGLICHKEITEN §5). Der Inhalt wird mit S6 festgelegt und
/// bis dahin als strukturierte Daten gespeichert.
final class StoredExperiment {
  const StoredExperiment({
    required this.id,
    required this.status,
    required this.data,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// `planned`, `evaluated`, `dropped`.
  final String status;
  final Map<String, Object?> data;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Bisherige Daten aus SharedPreferences (P4).
final class LegacySnapshot {
  const LegacySnapshot({
    this.valueLabel,
    this.needLabel,
    this.wishLabel,
    this.observations = const [],
    this.interestedPaths = const {},
  });

  final String? valueLabel;
  final String? needLabel;
  final String? wishLabel;
  final List<LegacyObservation> observations;
  final Set<String> interestedPaths;
}

final class LegacyObservation {
  const LegacyObservation({
    required this.id,
    required this.text,
    required this.createdAt,
    this.sourceId,
    this.sourceLabel,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final String? sourceId;
  final String? sourceLabel;
}
