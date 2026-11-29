// Schema und Öffnen der Reflexionsdatenbank (ADR-018, Plan §3.3).
//
// Läuft ausschließlich im Datenbank-Isolate (`DatabaseWorker`).

import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'database_key.dart';

/// Aktuelle Schema-Version (`PRAGMA user_version`).
const int reflectionSchemaVersion = 2;

/// Migrationen: Index i hebt das Schema von Version i auf i + 1.
/// Bestehende Einträge werden nie geändert, nur neue angehängt.
const List<String> reflectionMigrations = [
  // 0 → 1
  '''
  CREATE TABLE sessions (
    id TEXT PRIMARY KEY,
    started_at INTEGER NOT NULL,
    status TEXT NOT NULL,
    closed_at INTEGER
  );
  CREATE TABLE session_inputs (
    session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    seq INTEGER NOT NULL,
    payload TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    PRIMARY KEY (session_id, seq)
  );
  CREATE TABLE answers (
    id TEXT PRIMARY KEY,
    session_id TEXT NOT NULL,
    question_id TEXT NOT NULL,
    question_kind TEXT,
    area TEXT,
    perspective TEXT,
    option_ids TEXT NOT NULL,
    free_text TEXT,
    status TEXT NOT NULL,
    path_id TEXT,
    categories TEXT NOT NULL,
    superseded_by TEXT,
    created_at INTEGER NOT NULL
  );
  CREATE INDEX answers_cell ON answers(area, perspective);
  CREATE INDEX answers_session ON answers(session_id);
  CREATE TABLE insights (
    id TEXT PRIMARY KEY,
    type TEXT NOT NULL,
    status TEXT NOT NULL,
    text TEXT NOT NULL,
    basis_answer_ids TEXT NOT NULL,
    areas TEXT NOT NULL,
    origin TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    confirmed_at INTEGER,
    basis TEXT NOT NULL DEFAULT 'current',
    basis_changed_at INTEGER
  );
  CREATE TABLE insight_revisions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    insight_id TEXT NOT NULL REFERENCES insights(id) ON DELETE CASCADE,
    at INTEGER NOT NULL,
    event TEXT NOT NULL,
    text TEXT,
    basis_answer_ids TEXT
  );
  CREATE TABLE offer_rejections (
    key TEXT PRIMARY KEY,
    categories TEXT NOT NULL,
    rejected_at INTEGER NOT NULL
  );
  CREATE TABLE life_situations (
    type TEXT PRIMARY KEY,
    since INTEGER NOT NULL,
    active INTEGER NOT NULL
  );
  CREATE TABLE bring_along (
    id TEXT PRIMARY KEY,
    text TEXT NOT NULL,
    grp TEXT NOT NULL,
    source_answer_id TEXT,
    created_at INTEGER NOT NULL
  );
  CREATE TABLE experiments (
    id TEXT PRIMARY KEY,
    data TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  );
  CREATE TABLE legacy_onboarding (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    value_label TEXT,
    need_label TEXT,
    wish_label TEXT,
    synced_at INTEGER NOT NULL
  );
  CREATE TABLE legacy_observations (
    id TEXT PRIMARY KEY,
    text TEXT NOT NULL,
    created_at TEXT NOT NULL,
    source_id TEXT,
    source_label TEXT
  );
  CREATE TABLE legacy_interested_paths (
    path_id TEXT PRIMARY KEY
  );
  ''',
  // 1 → 2 (S5): Sitzung einer Erkenntnis, für die Abschluss-Zusammenfassung
  // im Kompass (U2).
  '''
  ALTER TABLE insights ADD COLUMN session_id TEXT;
  ''',
];

/// Ergebnis des Öffnens.
final class DatabaseOpenReport {
  const DatabaseOpenReport({
    required this.schemaVersion,
    this.recoveredFromCorruption = false,
    this.quarantinedPath,
  });

  final int schemaVersion;

  /// Die bisherige Datei war beschädigt und wurde beiseitegelegt (nicht
  /// gelöscht); es wurde eine neue, leere Datenbank angelegt.
  final bool recoveredFromCorruption;
  final String? quarantinedPath;
}

/// Das gespeicherte Schema ist neuer als diese App-Version.
final class SchemaTooNewException implements Exception {
  const SchemaTooNewException(this.found);

  final int found;

  @override
  String toString() =>
      'SchemaTooNewException: Schema $found > '
      '$reflectionSchemaVersion. Die Datenbank wird nicht verändert.';
}

/// Öffnet die Datenbank, prüft Integrität und Verschlüsselung und führt
/// Migrationen in einer Transaktion aus.
(Database, DatabaseOpenReport) openReflectionDatabase({
  String? path,
  DatabaseKey? key,
  DateTime Function() clock = DateTime.now,
}) {
  // Vor jedem Dateizugriff prüfen, ob das eingebundene SQLite überhaupt
  // verschlüsseln kann. Sonst entstünde eine Klartext-Datei unter der
  // falschen Annahme, sie sei verschlüsselt.
  if (key != null) {
    final probe = sqlite3.openInMemory();
    final available = probe.select('PRAGMA cipher').isNotEmpty;
    probe.close();
    if (!available) throw const EncryptionUnavailableException();
  }
  if (path == null) {
    final db = sqlite3.openInMemory();
    _configure(db, key, inMemory: true);
    return (db, DatabaseOpenReport(schemaVersion: _migrate(db)));
  }

  File(path).parent.createSync(recursive: true);
  Database? db;
  try {
    db = sqlite3.open(path);
    _configure(db, key, inMemory: false);
    final check = db.select('PRAGMA quick_check').first.values.first;
    if (check != 'ok') throw _IntegrityFailure('$check');
    return (db, DatabaseOpenReport(schemaVersion: _migrate(db)));
  } on EncryptionUnavailableException {
    db?.close();
    rethrow;
  } on SchemaTooNewException {
    db?.close();
    rethrow;
  } on Object catch (e) {
    if (e is! SqliteException && e is! _IntegrityFailure) rethrow;
    // Beschädigt oder nicht lesbar: beiseitelegen, nie löschen.
    db?.close();
    final stamp = clock().millisecondsSinceEpoch;
    final quarantined = '$path.corrupt-$stamp';
    for (final suffix in ['', '-wal', '-shm']) {
      final f = File('$path$suffix');
      if (f.existsSync()) f.renameSync('$quarantined$suffix');
    }
    final fresh = sqlite3.open(path);
    _configure(fresh, key, inMemory: false);
    return (
      fresh,
      DatabaseOpenReport(
        schemaVersion: _migrate(fresh),
        recoveredFromCorruption: true,
        quarantinedPath: quarantined,
      ),
    );
  }
}

void _configure(Database db, DatabaseKey? key, {required bool inMemory}) {
  if (key != null) {
    // Ohne SQLite3MultipleCiphers liefert `PRAGMA cipher` nichts.
    if (db.select('PRAGMA cipher').isEmpty) {
      throw const EncryptionUnavailableException();
    }
    db.execute("PRAGMA key = \"x'${key.toHexLiteral()}'\"");
  }
  db.execute('PRAGMA foreign_keys = ON');
  if (!inMemory) {
    db.execute('PRAGMA journal_mode = WAL');
    db.execute('PRAGMA synchronous = FULL');
  }
}

int _migrate(Database db) {
  final current = db.select('PRAGMA user_version').first.values.first as int;
  if (current > reflectionSchemaVersion) throw SchemaTooNewException(current);
  if (current == reflectionSchemaVersion) return current;
  db.execute('BEGIN IMMEDIATE');
  try {
    for (var v = current; v < reflectionSchemaVersion; v++) {
      db.execute(reflectionMigrations[v]);
    }
    db.execute('PRAGMA user_version = $reflectionSchemaVersion');
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
  return reflectionSchemaVersion;
}

final class _IntegrityFailure implements Exception {
  const _IntegrityFailure(this.detail);

  final String detail;
}
