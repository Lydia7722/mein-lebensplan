// Technischer Durchstich (L2): `sqlite3` 3.x lädt, schreibt transaktional,
// übersteht ein erneutes Öffnen und läuft in einem Hintergrund-Isolate.

import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('sqlite_spike'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('Datei, Transaktion mit Rollback, erneutes Öffnen', () {
    final path = '${dir.path}/spike.db';
    var db = sqlite3.open(path);
    db.execute('CREATE TABLE t (id INTEGER PRIMARY KEY, v TEXT NOT NULL)');
    db.execute('BEGIN');
    db.execute("INSERT INTO t (v) VALUES ('a')");
    db.execute('COMMIT');
    db.execute('BEGIN');
    db.execute("INSERT INTO t (v) VALUES ('b')");
    db.execute('ROLLBACK');
    db.close();

    db = sqlite3.open(path);
    final rows = db.select('SELECT v FROM t');
    expect(rows.map((r) => r['v']), ['a']);
    expect(db.select('PRAGMA quick_check').first.values.first, 'ok');
    db.close();
  });

  test('Ausführung in einem Hintergrund-Isolate', () async {
    final path = '${dir.path}/iso.db';
    final count = await Isolate.run(() {
      final db = sqlite3.open(path);
      db.execute('CREATE TABLE t (v INTEGER)');
      final stmt = db.prepare('INSERT INTO t VALUES (?)');
      db.execute('BEGIN');
      for (var i = 0; i < 5000; i++) {
        stmt.execute([i]);
      }
      db.execute('COMMIT');
      stmt.close();
      final n = db.select('SELECT count(*) AS n FROM t').first['n'] as int;
      db.close();
      return n;
    });
    expect(count, 5000);
  });

  test('normales sqlite3 ist NICHT verschlüsselt (Dokumentation L2)', () {
    final db = sqlite3.openInMemory();
    // Ohne SQLite3MultipleCiphers gibt es kein `PRAGMA cipher`; ein
    // `PRAGMA key` würde stillschweigend ignoriert.
    expect(db.select('PRAGMA cipher'), isEmpty);
    db.close();
  });
}
