// SQLite-Implementierung des ReflectionRepository (ADR-018).
//
// Alle Zugriffe laufen über den `DatabaseWorker` (Hintergrund-Isolate).
// Die Auftragsfunktionen unten sind top-level und erhalten nur sendbare
// Argumente. Zusammengehörige Änderungen laufen in einer Transaktion.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:sqlite3/sqlite3.dart';

import '../../reflection/engine/inputs.dart';
import '../../reflection/engine/state.dart';
import '../../reflection/model/vocabulary.dart';
import '../local/database_key.dart';
import '../local/database_worker.dart';
import '../local/reflection_schema.dart';
import '../reflection/export_format.dart';
import '../reflection/input_codec.dart';
import '../reflection/session_condenser.dart';
import '../reflection/stored_models.dart';
import 'reflection_repository.dart';

final class SqliteReflectionRepository implements ReflectionRepository {
  SqliteReflectionRepository._(
    this._worker,
    this._path,
    this._key,
    this._clock,
  );

  /// Öffnet (oder legt an) die Datenbank unter [path]; `null` = im Speicher
  /// (Tests). Den Schlüssel liefert [keyProvider] (S3: keiner).
  static Future<SqliteReflectionRepository> open({
    String? path,
    DatabaseKeyProvider keyProvider = const NoDatabaseKeyProvider(),
    DateTime Function() clock = DateTime.now,
  }) async {
    final key = await keyProvider.obtainKey();
    final worker = await DatabaseWorker.open(path: path, key: key);
    return SqliteReflectionRepository._(worker, path, key, clock);
  }

  DatabaseWorker _worker;
  final String? _path;
  final DatabaseKey? _key;
  final DateTime Function() _clock;
  final Random _random = Random.secure();

  /// Bericht des letzten Öffnens (z. B. beschädigte Datei beiseitegelegt).
  DatabaseOpenReport get openReport => _worker.report;

  int _now() => _clock().millisecondsSinceEpoch;

  String _newId() {
    final r = List.generate(
      6,
      (_) => _random.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${_now().toRadixString(36)}-$r';
  }

  // Sitzungen ----------------------------------------------------------------

  @override
  Future<String> startSession() async {
    final id = _newId();
    await _worker.run(_insertSession, (id, _now()));
    return id;
  }

  @override
  Future<void> appendInput(String sessionId, ReflectionInput input) => _worker
      .run(_appendInput, (sessionId, jsonEncode(encodeInput(input)), _now()));

  @override
  Future<List<ReflectionInput>> loadInputs(String sessionId) async {
    final payloads = await _worker.run(_loadInputs, sessionId);
    return [
      for (final p in payloads)
        decodeInput(jsonDecode(p) as Map<String, Object?>),
    ];
  }

  @override
  Future<void> setSessionStatus(String sessionId, SessionStatus status) =>
      _worker.run(_setSessionStatus, (sessionId, status.name, _now()));

  @override
  Future<StoredSession?> latestOpenSession() async {
    final row = await _worker.run(_latestOpenSession, null);
    return row == null ? null : _session(row);
  }

  @override
  Future<void> condenseSession(
    String sessionId,
    CondensedSession condensed, {
    required bool keepAnswers,
    required SessionStatus finalStatus,
  }) => _worker.run(_condense, (
    sessionId,
    keepAnswers
        ? condensed.answers.map(_answerRow).toList()
        : <Map<String, Object?>>[],
    {
      for (final e in condensed.rejections.entries)
        e.key: jsonEncode(e.value.toList()..sort()),
    },
    [for (final s in condensed.lifeSituations) s.code],
    finalStatus.name,
    _now(),
  ));

  @override
  Future<List<StoredSession>> closedSessions() async {
    final rows = await _worker.run(
      _selectAll,
      "SELECT * FROM sessions WHERE status IN ('closed', 'protection') "
      'ORDER BY closed_at DESC, started_at DESC',
    );
    return rows.map(_session).toList();
  }

  // Wissensstand ------------------------------------------------------------
  @override
  Future<void> saveAnswers(List<StoredAnswer> answers) =>
      _worker.run(_insertAnswers, answers.map(_answerRow).toList());

  @override
  Future<List<StoredAnswer>> answers({bool currentOnly = true}) async {
    final rows = await _worker.run(_selectAnswers, currentOnly);
    return rows.map(_answer).toList();
  }

  @override
  Future<PriorKnowledge> loadPriorKnowledge() async {
    final rows = await _worker.run(_selectPriorRows, null);
    return buildPriorKnowledge(
      answers: rows.answers.map(_answer).toList(),
      rejections: {
        for (final r in rows.rejections)
          r['key'] as String: {
            ...(jsonDecode(r['categories'] as String) as List).cast<String>(),
          },
      },
      lifeSituations: rows.situations.map(_lifeSituation),
    );
  }

  @override
  Future<AnswerRevisionResult> reviseAnswer(
    String answerId, {
    required List<String> optionIds,
    required List<String> categories,
    String? freeText,
    StoredAnswerStatus status = StoredAnswerStatus.named,
  }) async {
    final newId = '$answerId~${_newId()}';
    final outdated = await _worker.run(_reviseAnswer, (
      answerId,
      newId,
      jsonEncode(optionIds),
      jsonEncode(categories),
      freeText,
      status.name,
      _now(),
    ));
    return AnswerRevisionResult(newId, outdated);
  }

  // Erkenntnisse ------------------------------------------------------------

  @override
  Future<void> saveInsight(StoredInsight insight) =>
      _worker.run(_saveInsight, (_insightRow(insight), _now()));

  @override
  Future<void> setInsightStatus(
    String id,
    InsightStatus status, {
    String? text,
  }) => _worker.run(_setInsightStatus, (id, status.name, text, _now()));

  @override
  Future<void> reconfirmInsight(String id) =>
      _worker.run(_reconfirmInsight, (id, _now()));

  @override
  Future<void> deleteInsight(String id) => _worker.run(_deleteInsight, id);

  @override
  Future<List<StoredInsight>> insights() async {
    final rows = await _worker.run(
      _selectAll,
      'SELECT * FROM insights ORDER BY created_at, id',
    );
    return rows.map(_insight).toList();
  }

  @override
  Future<List<InsightRevision>> insightRevisions(String id) async {
    final rows = await _worker.run(_selectInsightRevisions, id);
    return [
      for (final r in rows)
        InsightRevision(
          insightId: r['insight_id'] as String,
          at: _date(r['at'])!,
          event: r['event'] as String,
          text: r['text'] as String?,
          basisAnswerIds: _strings(r['basis_answer_ids']),
        ),
    ];
  }

  // Weitere Daten -----------------------------------------------------------

  @override
  Future<void> setLifeSituation(
    LifeSituationType type, {
    required bool active,
  }) => _worker.run(_setLifeSituation, (type.code, active, _now()));

  @override
  Future<List<LifeSituationEntry>> lifeSituations() async {
    final rows = await _worker.run(
      _selectAll,
      'SELECT * FROM life_situations ORDER BY type',
    );
    return rows.map(_lifeSituation).toList();
  }

  @override
  Future<void> addBringAlong(BringAlongItem item) => _worker.run(_upsert, (
    'bring_along',
    <String, Object?>{
      'id': item.id,
      'text': item.text,
      'grp': item.group,
      'source_answer_id': item.sourceAnswerId,
      'created_at': item.createdAt.millisecondsSinceEpoch,
    },
  ));

  @override
  Future<void> removeBringAlong(String id) =>
      _worker.run(_deleteById, ('bring_along', id));

  @override
  Future<List<BringAlongItem>> bringAlong() async {
    final rows = await _worker.run(
      _selectAll,
      'SELECT * FROM bring_along ORDER BY created_at, id',
    );
    return [
      for (final r in rows)
        BringAlongItem(
          id: r['id'] as String,
          text: r['text'] as String,
          group: r['grp'] as String,
          sourceAnswerId: r['source_answer_id'] as String?,
          createdAt: _date(r['created_at'])!,
        ),
    ];
  }

  @override
  Future<void> saveExperiment(StoredExperiment experiment) =>
      _worker.run(_upsert, (
        'experiments',
        <String, Object?>{
          'id': experiment.id,
          'data': jsonEncode(experiment.data),
          'status': experiment.status,
          'created_at': experiment.createdAt.millisecondsSinceEpoch,
          'updated_at': experiment.updatedAt.millisecondsSinceEpoch,
        },
      ));

  @override
  Future<void> deleteExperiment(String id) =>
      _worker.run(_deleteById, ('experiments', id));

  @override
  Future<List<StoredExperiment>> experiments() async {
    final rows = await _worker.run(
      _selectAll,
      'SELECT * FROM experiments ORDER BY created_at, id',
    );
    return [
      for (final r in rows)
        StoredExperiment(
          id: r['id'] as String,
          status: r['status'] as String,
          data: jsonDecode(r['data'] as String) as Map<String, Object?>,
          createdAt: _date(r['created_at'])!,
          updatedAt: _date(r['updated_at'])!,
        ),
    ];
  }

  // Bisherige Daten -------------------------------------------------------

  @override
  Future<void> syncLegacy(LegacySnapshot snapshot) => _worker.run(_syncLegacy, (
    snapshot.valueLabel,
    snapshot.needLabel,
    snapshot.wishLabel,
    [
      for (final o in snapshot.observations)
        <String, Object?>{
          'id': o.id,
          'text': o.text,
          'created_at': o.createdAt.toIso8601String(),
          'source_id': o.sourceId,
          'source_label': o.sourceLabel,
        },
    ],
    snapshot.interestedPaths.toList()..sort(),
    _now(),
  ));

  @override
  Future<LegacySnapshot> legacy() async {
    final rows = await _worker.run(_selectLegacy, null);
    final onboarding = rows.onboarding;
    return LegacySnapshot(
      valueLabel: onboarding?['value_label'] as String?,
      needLabel: onboarding?['need_label'] as String?,
      wishLabel: onboarding?['wish_label'] as String?,
      observations: [
        for (final r in rows.observations)
          LegacyObservation(
            id: r['id'] as String,
            text: r['text'] as String,
            createdAt: DateTime.parse(r['created_at'] as String),
            sourceId: r['source_id'] as String?,
            sourceLabel: r['source_label'] as String?,
          ),
      ],
      interestedPaths: {for (final p in rows.paths) p},
    );
  }

  // Export, Import, Löschen -----------------------------------------------

  @override
  Future<String> exportAll() async {
    final tables = await _worker.run(_dumpTables, null);
    return buildExport(
      tables: tables,
      schemaVersion: reflectionSchemaVersion,
      createdAt: _clock(),
    );
  }

  @override
  Future<void> importAll(String exportFile) async {
    // Vollständige Prüfung vor dem ersten Schreibzugriff.
    final parsed = parseExport(
      exportFile,
      maxSchemaVersion: reflectionSchemaVersion,
    );
    await _worker.run(_replaceAll, parsed.tables);
  }

  @override
  Future<void> deleteAll() async {
    final path = _path;
    if (path == null) {
      await _worker.run(_clearAll, null);
      return;
    }
    await _worker.close();
    final dir = File(path).parent;
    final base = File(path).uri.pathSegments.last;
    if (dir.existsSync()) {
      for (final f in dir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        // Datenbank, Journal (-wal, -shm) und beiseitegelegte Kopien.
        if (name == base ||
            name.startsWith('$base-') ||
            name.startsWith('$base.')) {
          f.deleteSync();
        }
      }
    }
    _worker = await DatabaseWorker.open(path: path, key: _key);
  }

  @override
  Future<void> close() => _worker.close();
}

// ---------------------------------------------------------------------------
// Umwandlung (Hauptisolate)
// ---------------------------------------------------------------------------

DateTime? _date(Object? millis) =>
    millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis as int);

List<String> _strings(Object? json) => json == null
    ? const []
    : (jsonDecode(json as String) as List).cast<String>();

StoredSession _session(Map<String, Object?> r) => StoredSession(
  id: r['id'] as String,
  startedAt: _date(r['started_at'])!,
  status: SessionStatus.values.byName(r['status'] as String),
  closedAt: _date(r['closed_at']),
);

Map<String, Object?> _answerRow(StoredAnswer a) => {
  'id': a.id,
  'session_id': a.sessionId,
  'question_id': a.questionId,
  'question_kind': a.questionKind,
  'area': a.area?.code,
  'perspective': a.perspective?.code,
  'option_ids': jsonEncode(a.optionIds),
  'free_text': a.freeText,
  'status': a.status.name,
  'path_id': a.pathId,
  'categories': jsonEncode(a.categories),
  'superseded_by': a.supersededBy,
  'created_at': a.createdAt.millisecondsSinceEpoch,
};

StoredAnswer _answer(Map<String, Object?> r) => StoredAnswer(
  id: r['id'] as String,
  sessionId: r['session_id'] as String,
  questionId: r['question_id'] as String,
  questionKind: r['question_kind'] as String?,
  area: r['area'] == null ? null : LifeArea.fromCode(r['area'] as String),
  perspective: r['perspective'] == null
      ? null
      : Perspective.fromCode(r['perspective'] as String),
  optionIds: _strings(r['option_ids']),
  freeText: r['free_text'] as String?,
  status: StoredAnswerStatus.values.byName(r['status'] as String),
  pathId: r['path_id'] as String?,
  categories: _strings(r['categories']),
  supersededBy: r['superseded_by'] as String?,
  createdAt: _date(r['created_at'])!,
);

Map<String, Object?> _insightRow(StoredInsight i) => {
  'id': i.id,
  'type': i.type,
  'status': i.status.name,
  'text': i.text,
  'basis_answer_ids': jsonEncode(i.basisAnswerIds),
  'areas': jsonEncode([for (final a in i.areas) a.code]),
  'origin': i.origin,
  'created_at': i.createdAt.millisecondsSinceEpoch,
  'confirmed_at': i.confirmedAt?.millisecondsSinceEpoch,
  'basis': i.basis.name,
  'basis_changed_at': i.basisChangedAt?.millisecondsSinceEpoch,
  'session_id': i.sessionId,
};

StoredInsight _insight(Map<String, Object?> r) => StoredInsight(
  id: r['id'] as String,
  type: r['type'] as String,
  status: InsightStatus.values.byName(r['status'] as String),
  text: r['text'] as String,
  basisAnswerIds: _strings(r['basis_answer_ids']),
  areas: [for (final c in _strings(r['areas'])) LifeArea.fromCode(c)],
  origin: r['origin'] as String,
  createdAt: _date(r['created_at'])!,
  confirmedAt: _date(r['confirmed_at']),
  basis: InsightBasis.values.byName(r['basis'] as String),
  basisChangedAt: _date(r['basis_changed_at']),
  sessionId: r['session_id'] as String?,
);

LifeSituationEntry _lifeSituation(Map<String, Object?> r) => LifeSituationEntry(
  type: LifeSituationType.fromCode(r['type'] as String),
  since: _date(r['since'])!,
  active: r['active'] == 1,
);

// ---------------------------------------------------------------------------
// Aufträge (Datenbank-Isolate)
// ---------------------------------------------------------------------------

List<Map<String, Object?>> _rows(ResultSet rs) => [
  for (final r in rs) Map<String, Object?>.from(r),
];

T _transaction<T>(Database db, T Function() body) {
  db.execute('BEGIN IMMEDIATE');
  try {
    final result = body();
    db.execute('COMMIT');
    return result;
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}

void _insertSession(Database db, (String, int) a) => db.execute(
  "INSERT INTO sessions (id, started_at, status) VALUES (?, ?, 'active')",
  [a.$1, a.$2],
);

void _appendInput(Database db, (String, String, int) a) {
  _transaction(db, () {
    final next =
        db.select(
              'SELECT COALESCE(MAX(seq), 0) + 1 AS n FROM session_inputs '
              'WHERE session_id = ?',
              [a.$1],
            ).first['n']
            as int;
    db.execute(
      'INSERT INTO session_inputs (session_id, seq, payload, created_at) '
      'VALUES (?, ?, ?, ?)',
      [a.$1, next, a.$2, a.$3],
    );
  });
}

List<String> _loadInputs(Database db, String sessionId) => [
  for (final r in db.select(
    'SELECT payload FROM session_inputs WHERE session_id = ? ORDER BY seq',
    [sessionId],
  ))
    r['payload'] as String,
];

void _setSessionStatus(Database db, (String, String, int) a) => db.execute(
  'UPDATE sessions SET status = ?, closed_at = '
  "CASE WHEN ? IN ('closed', 'protection') THEN ? ELSE closed_at END "
  'WHERE id = ?',
  [a.$2, a.$2, a.$3, a.$1],
);

Map<String, Object?>? _latestOpenSession(Database db, Object? _) {
  final rs = db.select(
    "SELECT * FROM sessions WHERE status IN ('active', "
    "'paused') ORDER BY started_at DESC LIMIT 1",
  );
  return rs.isEmpty ? null : Map<String, Object?>.from(rs.first);
}

void _condense(
  Database db,
  (
    String,
    List<Map<String, Object?>>,
    Map<String, String>,
    List<String>,
    String,
    int,
  )
  a,
) {
  final (sessionId, answers, rejections, situations, status, now) = a;
  _transaction(db, () {
    for (final row in answers) {
      _insertRow(db, 'answers', row, replace: true);
    }
    for (final e in rejections.entries) {
      db.execute(
        'INSERT OR REPLACE INTO offer_rejections (key, categories, '
        'rejected_at) VALUES (?, ?, ?)',
        [e.key, e.value, now],
      );
    }
    for (final s in situations) {
      db.execute(
        'INSERT INTO life_situations (type, since, active) VALUES (?, ?, 1) '
        'ON CONFLICT(type) DO UPDATE SET active = 1',
        [s, now],
      );
    }
    db.execute('DELETE FROM session_inputs WHERE session_id = ?', [sessionId]);
    db.execute('UPDATE sessions SET status = ?, closed_at = ? WHERE id = ?', [
      status,
      now,
      sessionId,
    ]);
  });
}

void _insertRow(
  Database db,
  String table,
  Map<String, Object?> row, {
  bool replace = false,
}) {
  final columns = row.keys.toList();
  db.execute(
    '${replace ? 'INSERT OR REPLACE' : 'INSERT'} INTO $table '
    '(${columns.join(', ')}) VALUES (${List.filled(columns.length, '?').join(', ')})',
    [for (final c in columns) row[c]],
  );
}

List<Map<String, Object?>> _selectAnswers(Database db, bool currentOnly) =>
    _rows(
      db.select(
        'SELECT * FROM answers '
        '${currentOnly ? 'WHERE superseded_by IS NULL ' : ''}'
        'ORDER BY created_at, id',
      ),
    );

({
  List<Map<String, Object?>> answers,
  List<Map<String, Object?>> rejections,
  List<Map<String, Object?>> situations,
})
_selectPriorRows(Database db, Object? _) => (
  answers: _rows(db.select('SELECT * FROM answers ORDER BY created_at, id')),
  rejections: _rows(db.select('SELECT * FROM offer_rejections')),
  situations: _rows(db.select('SELECT * FROM life_situations')),
);

List<Map<String, Object?>> _selectAll(Database db, String sql) =>
    _rows(db.select(sql));

List<String> _reviseAnswer(
  Database db,
  (String, String, String, String, String?, String, int) a,
) {
  final (oldId, newId, options, categories, freeText, status, now) = a;
  return _transaction(db, () {
    final old = db.select('SELECT * FROM answers WHERE id = ?', [oldId]);
    if (old.isEmpty) throw StateError('Antwort $oldId nicht gefunden');
    final row = Map<String, Object?>.from(old.first);
    if (row['superseded_by'] != null) {
      throw StateError('Antwort $oldId wurde bereits ersetzt');
    }
    _insertRow(db, 'answers', {
      ...row,
      'id': newId,
      'option_ids': options,
      'categories': categories,
      'free_text': freeText,
      'status': status,
      'superseded_by': null,
      'created_at': now,
    });
    db.execute('UPDATE answers SET superseded_by = ? WHERE id = ?', [
      newId,
      oldId,
    ]);

    // Bestätigte oder veränderte Erkenntnisse auf dieser Grundlage:
    // Grundlage veraltet, Status und Text bleiben (Plan §6.4).
    final affected = [
      for (final r in db.select(
        "SELECT id, text, basis_answer_ids FROM insights WHERE status IN "
        "('confirmed', 'changed') AND EXISTS (SELECT 1 FROM "
        'json_each(insights.basis_answer_ids) WHERE value = ?)',
        [oldId],
      ))
        Map<String, Object?>.from(r),
    ];
    for (final r in affected) {
      db.execute(
        "UPDATE insights SET basis = 'outdated', basis_changed_at = ? "
        'WHERE id = ?',
        [now, r['id']],
      );
      db.execute(
        'INSERT INTO insight_revisions (insight_id, at, event, text, '
        "basis_answer_ids) VALUES (?, ?, 'basisOutdated', ?, ?)",
        [r['id'], now, r['text'], r['basis_answer_ids']],
      );
    }
    return [for (final r in affected) r['id'] as String];
  });
}

void _saveInsight(Database db, (Map<String, Object?>, int) a) {
  final (row, now) = a;
  _transaction(db, () {
    _insertRow(db, 'insights', row, replace: true);
    db.execute(
      'INSERT INTO insight_revisions (insight_id, at, event, text, '
      'basis_answer_ids) VALUES (?, ?, ?, ?, ?)',
      [row['id'], now, row['status'], row['text'], row['basis_answer_ids']],
    );
  });
}

void _setInsightStatus(Database db, (String, String, String?, int) a) {
  final (id, status, text, now) = a;
  _transaction(db, () {
    db.execute(
      'UPDATE insights SET status = ?, text = COALESCE(?, text), '
      "confirmed_at = CASE WHEN ? IN ('confirmed', 'changed') THEN ? "
      'ELSE confirmed_at END WHERE id = ?',
      [status, text, status, now, id],
    );
    db.execute(
      'INSERT INTO insight_revisions (insight_id, at, event, text, '
      'basis_answer_ids) SELECT id, ?, ?, text, basis_answer_ids FROM '
      'insights WHERE id = ?',
      [now, status, id],
    );
  });
}

/// Erneut bestätigt: Die Grundlage zeigt auf die aktuellen Antworten.
void _reconfirmInsight(Database db, (String, int) a) {
  final (id, now) = a;
  _transaction(db, () {
    final rs = db.select('SELECT basis_answer_ids FROM insights WHERE id = ?', [
      id,
    ]);
    if (rs.isEmpty) throw StateError('Erkenntnis $id nicht gefunden');
    final basis = (jsonDecode(rs.first['basis_answer_ids'] as String) as List)
        .cast<String>();
    final current = <String>[];
    for (var answerId in basis) {
      var guard = 0;
      while (guard++ < 100) {
        final next = db.select(
          'SELECT superseded_by FROM answers WHERE id = ?',
          [answerId],
        );
        final s = next.isEmpty ? null : next.first['superseded_by'] as String?;
        if (s == null) break;
        answerId = s;
      }
      current.add(answerId);
    }
    db.execute(
      "UPDATE insights SET basis = 'current', basis_changed_at = NULL, "
      'confirmed_at = ?, basis_answer_ids = ? WHERE id = ?',
      [now, jsonEncode(current), id],
    );
    db.execute(
      'INSERT INTO insight_revisions (insight_id, at, event, text, '
      "basis_answer_ids) SELECT id, ?, 'reconfirmed', text, "
      'basis_answer_ids FROM insights WHERE id = ?',
      [now, id],
    );
  });
}

void _deleteInsight(Database db, String id) =>
    db.execute('DELETE FROM insights WHERE id = ?', [id]);

List<Map<String, Object?>> _selectInsightRevisions(Database db, String id) =>
    _rows(
      db.select(
        'SELECT * FROM insight_revisions WHERE insight_id = ? ORDER BY id',
        [id],
      ),
    );

void _setLifeSituation(Database db, (String, bool, int) a) => db.execute(
  'INSERT INTO life_situations (type, since, active) VALUES (?, ?, ?) '
  'ON CONFLICT(type) DO UPDATE SET active = excluded.active',
  [a.$1, a.$3, a.$2 ? 1 : 0],
);

void _upsert(Database db, (String, Map<String, Object?>) a) =>
    _insertRow(db, a.$1, a.$2, replace: true);

void _deleteById(Database db, (String, String) a) =>
    db.execute('DELETE FROM ${a.$1} WHERE id = ?', [a.$2]);

void _syncLegacy(
  Database db,
  (String?, String?, String?, List<Map<String, Object?>>, List<String>, int) a,
) {
  final (value, need, wish, observations, paths, now) = a;
  _transaction(db, () {
    db.execute(
      'INSERT OR REPLACE INTO legacy_onboarding (id, value_label, '
      'need_label, wish_label, synced_at) VALUES (1, ?, ?, ?, ?)',
      [value, need, wish, now],
    );
    // Abgleich: Der aktuelle Stand der bisherigen Speicherung gilt. Was dort
    // gelöscht wurde, wird auch hier entfernt.
    db.execute('DELETE FROM legacy_observations');
    for (final o in observations) {
      _insertRow(db, 'legacy_observations', o);
    }
    db.execute('DELETE FROM legacy_interested_paths');
    for (final p in paths) {
      db.execute('INSERT INTO legacy_interested_paths (path_id) VALUES (?)', [
        p,
      ]);
    }
  });
}

({
  Map<String, Object?>? onboarding,
  List<Map<String, Object?>> observations,
  List<String> paths,
})
_selectLegacy(Database db, Object? _) {
  final o = db.select('SELECT * FROM legacy_onboarding WHERE id = 1');
  return (
    onboarding: o.isEmpty ? null : Map<String, Object?>.from(o.first),
    observations: _rows(
      db.select('SELECT * FROM legacy_observations ORDER BY created_at, id'),
    ),
    paths: [
      for (final r in db.select(
        'SELECT path_id FROM legacy_interested_paths ORDER BY path_id',
      ))
        r['path_id'] as String,
    ],
  );
}

Map<String, List<Map<String, Object?>>> _dumpTables(Database db, Object? _) => {
  for (final (table, orderBy) in exportTables)
    table: _rows(db.select('SELECT * FROM $table ORDER BY $orderBy')),
};

void _clearAll(Database db, Object? _) {
  _transaction(db, () {
    for (final (table, _) in exportTables.reversed) {
      db.execute('DELETE FROM $table');
    }
  });
}

void _replaceAll(Database db, Map<String, List<Map<String, Object?>>> tables) {
  _transaction(db, () {
    for (final (table, _) in exportTables.reversed) {
      db.execute('DELETE FROM $table');
    }
    for (final (table, _) in exportTables) {
      for (final row in tables[table]!) {
        _insertRow(db, table, row);
      }
    }
  });
}

void _insertAnswers(Database db, List<Map<String, Object?>> rows) {
  _transaction(db, () {
    for (final row in rows) {
      _insertRow(db, 'answers', row, replace: true);
    }
  });
}
