// Kleines Experiment (MOEGLICHKEITEN.md §5) als typisierte Sicht auf
// `StoredExperiment.data`.

import '../../data/reflection/stored_models.dart';
import '../../reflection/model/vocabulary.dart';

/// Ergebnis der Auswertung (MÖ §6, Frage 1).
enum ExperimentTried { asPlanned, differently, notDone }

final class Experiment {
  const Experiment({
    required this.id,
    required this.what,
    required this.start,
    required this.end,
    this.status = 'planned',
    this.area,
    this.direction,
    this.ifThen,
    this.watchFor,
    this.success,
    this.obstaclePlan,
    this.sessionId,
    this.ideaId,
    this.tried,
    this.noticed,
    this.surprised,
    this.createdAt,
  });

  final String id;

  /// Was: eine konkrete, kleine Handlung (Pflicht).
  final String what;
  final DateTime start;
  final DateTime end;

  /// `planned`, `evaluated`, `dropped`.
  final String status;
  final LifeArea? area;
  final PossibilityDirection? direction;
  final String? ifThen;
  final String? watchFor;
  final String? success;
  final String? obstaclePlan;
  final String? sessionId;
  final String? ideaId;
  final ExperimentTried? tried;
  final String? noticed;
  final String? surprised;
  final DateTime? createdAt;

  bool isDue(DateTime now) => status == 'planned' && !now.isBefore(end);

  Map<String, Object?> toData() => {
    'what': what,
    'start': start.millisecondsSinceEpoch,
    'end': end.millisecondsSinceEpoch,
    if (area != null) 'area': area!.code,
    if (direction != null) 'direction': direction!.code,
    if (ifThen != null) 'ifThen': ifThen,
    if (watchFor != null) 'watchFor': watchFor,
    if (success != null) 'success': success,
    if (obstaclePlan != null) 'obstaclePlan': obstaclePlan,
    if (sessionId != null) 'sessionId': sessionId,
    if (ideaId != null) 'ideaId': ideaId,
    if (tried != null) 'tried': tried!.name,
    if (noticed != null) 'noticed': noticed,
    if (surprised != null) 'surprised': surprised,
  };

  StoredExperiment toStored(DateTime now) => StoredExperiment(
    id: id,
    status: status,
    data: toData(),
    createdAt: createdAt ?? now,
    updatedAt: now,
  );

  factory Experiment.fromStored(StoredExperiment e) {
    final d = e.data;
    DateTime date(Object? v) =>
        DateTime.fromMillisecondsSinceEpoch((v as num?)?.toInt() ?? 0);
    return Experiment(
      id: e.id,
      what: d['what'] as String? ?? '',
      start: date(d['start']),
      end: date(d['end']),
      status: e.status,
      area: d['area'] == null ? null : LifeArea.fromCode(d['area']! as String),
      direction: d['direction'] == null
          ? null
          : PossibilityDirection.fromCode(d['direction']! as String),
      ifThen: d['ifThen'] as String?,
      watchFor: d['watchFor'] as String?,
      success: d['success'] as String?,
      obstaclePlan: d['obstaclePlan'] as String?,
      sessionId: d['sessionId'] as String?,
      ideaId: d['ideaId'] as String?,
      tried: d['tried'] == null
          ? null
          : ExperimentTried.values.byName(d['tried']! as String),
      noticed: d['noticed'] as String?,
      surprised: d['surprised'] as String?,
      createdAt: e.createdAt,
    );
  }

  Experiment copyWith({
    String? status,
    DateTime? start,
    DateTime? end,
    ExperimentTried? tried,
    String? noticed,
    String? surprised,
    LifeArea? area,
    String? sessionId,
  }) => Experiment(
    id: id,
    what: what,
    start: start ?? this.start,
    end: end ?? this.end,
    status: status ?? this.status,
    area: area ?? this.area,
    direction: direction,
    ifThen: ifThen,
    watchFor: watchFor,
    success: success,
    obstaclePlan: obstaclePlan,
    sessionId: sessionId ?? this.sessionId,
    ideaId: ideaId,
    tried: tried ?? this.tried,
    noticed: noticed ?? this.noticed,
    surprised: surprised ?? this.surprised,
    createdAt: createdAt,
  );
}
