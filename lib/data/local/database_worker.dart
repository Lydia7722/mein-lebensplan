// Führt alle Datenbankzugriffe in einem eigenen Isolate aus, damit sie die
// Oberfläche nicht blockieren (L2: „ohne die Benutzeroberfläche zu
// blockieren“). Das `Database`-Objekt verlässt diesen Isolate nie.
//
// Aufträge sind Funktionen `R Function(Database, A)`. Sie müssen statisch
// oder top-level sein und dürfen nur sendbare Werte erfassen (Dart-Regel für
// Nachrichten zwischen Isolates).

import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

import 'database_key.dart';
import 'reflection_schema.dart';

/// Fehler bei der Ausführung eines Datenbankauftrags.
final class DatabaseOperationException implements Exception {
  const DatabaseOperationException(this.message, this.type);

  final String message;
  final String type;

  @override
  String toString() => 'DatabaseOperationException($type): $message';
}

final class DatabaseWorker {
  DatabaseWorker._(this._isolate, this._commands, this.report);

  final Isolate _isolate;
  final SendPort _commands;
  final DatabaseOpenReport report;
  bool _closed = false;

  /// Öffnet die Datenbank im Hintergrund. [path] `null` = im Speicher.
  static Future<DatabaseWorker> open({String? path, DatabaseKey? key}) async {
    final ready = ReceivePort();
    final keyBytes = key?.bytes;
    final isolate = await Isolate.spawn(
      _workerMain,
      (ready.sendPort, path, keyBytes),
      debugName: 'reflection-db',
      errorsAreFatal: false,
    );
    final first = await ready.first;
    ready.close();
    if (first case (SendPort commands, DatabaseOpenReport report)) {
      return DatabaseWorker._(isolate, commands, report);
    }
    isolate.kill(priority: Isolate.immediate);
    final (String message, String type) = first as (String, String);
    if (type == 'EncryptionUnavailableException') {
      throw const EncryptionUnavailableException();
    }
    throw DatabaseOperationException(message, type);
  }

  /// Führt [action] im Datenbank-Isolate aus.
  Future<R> run<A, R>(R Function(Database db, A arg) action, A arg) async {
    if (_closed) {
      throw const DatabaseOperationException('Datenbank geschlossen', 'Closed');
    }
    final reply = ReceivePort();
    _commands.send((action, arg, reply.sendPort));
    final result = await reply.first;
    reply.close();
    return switch (result) {
      (true, final Object? value) => value as R,
      (false, (final String message, final String type)) =>
        throw DatabaseOperationException(message, type),
      _ => throw StateError('Unerwartete Antwort: $result'),
    };
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    final reply = ReceivePort();
    _commands.send(('close', reply.sendPort));
    await reply.first;
    reply.close();
    _isolate.kill();
  }
}

void _workerMain((SendPort, String?, List<int>?) args) {
  final (ready, path, keyBytes) = args;
  final Database db;
  final DatabaseOpenReport report;
  try {
    final key = keyBytes == null
        ? null
        : DatabaseKey(Uint8List.fromList(keyBytes));
    (db, report) = openReflectionDatabase(path: path, key: key);
  } catch (e) {
    ready.send((e.toString(), e.runtimeType.toString()));
    return;
  }
  final commands = ReceivePort();
  ready.send((commands.sendPort, report));
  commands.listen((message) {
    if (message case ('close', SendPort reply)) {
      db.close();
      commands.close();
      reply.send(true);
      return;
    }
    final (Function action, Object? arg, SendPort reply) =
        message as (Function, Object?, SendPort);
    try {
      // ignore: avoid_dynamic_calls
      reply.send((true, action(db, arg)));
    } catch (e) {
      reply.send((false, (e.toString(), e.runtimeType.toString())));
    }
  });
}
