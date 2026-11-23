// Export- und Importformat der Reflexionsdaten (ADR-019, P8d).
//
// - unabhängig von der Speichertechnik und einer späteren Verschlüsselung
//   der Datenbank (die Exportdatei enthält Klartext; eine optionale
//   Passwort-Verschlüsselung der Datei folgt mit der Export-Funktion)
// - vollständig: alle Tabellen einschließlich Historie und laufender
//   Sitzungsprotokolle
// - versioniert: `formatVersion` (dieses Format) und `schemaVersion`
//   (Datenbankschema zum Zeitpunkt des Exports)
// - Integrität: CRC-32 über den kanonischen JSON-Text der Daten. Das
//   erkennt Beschädigung, ist aber kein Schutz gegen absichtliche
//   Veränderung.

import 'dart:convert';

const String exportFormatId = 'mein-lebensplan.reflection-export';
const int exportFormatVersion = 1;

/// Tabellen in fester Reihenfolge (Eltern vor Kindern) mit Sortierspalte.
const List<(String table, String orderBy)> exportTables = [
  ('sessions', 'id'),
  ('session_inputs', 'session_id, seq'),
  ('answers', 'id'),
  ('insights', 'id'),
  ('insight_revisions', 'id'),
  ('offer_rejections', 'key'),
  ('life_situations', 'type'),
  ('bring_along', 'id'),
  ('experiments', 'id'),
  ('legacy_onboarding', 'id'),
  ('legacy_observations', 'id'),
  ('legacy_interested_paths', 'path_id'),
];

final class ExportFormatException implements Exception {
  const ExportFormatException(this.message);

  final String message;

  @override
  String toString() => 'ExportFormatException: $message';
}

/// Baut die Exportdatei aus Tabellenzeilen.
String buildExport({
  required Map<String, List<Map<String, Object?>>> tables,
  required int schemaVersion,
  required DateTime createdAt,
}) {
  final data = {
    for (final (table, _) in exportTables) table: tables[table] ?? const [],
  };
  final canonical = jsonEncode(data);
  return const JsonEncoder.withIndent(' ').convert({
    'format': exportFormatId,
    'formatVersion': exportFormatVersion,
    'schemaVersion': schemaVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'checksum': crc32Hex(utf8.encode(canonical)),
    'data': data,
  });
}

/// Prüft eine Exportdatei vollständig und liefert die Tabellenzeilen.
/// Wirft [ExportFormatException], bevor irgendetwas geschrieben wird.
({int schemaVersion, Map<String, List<Map<String, Object?>>> tables})
parseExport(String source, {required int maxSchemaVersion}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    throw const ExportFormatException('Keine gültige Exportdatei (JSON).');
  }
  if (decoded is! Map<String, Object?> || decoded['format'] != exportFormatId) {
    throw const ExportFormatException('Unbekanntes Dateiformat.');
  }
  final formatVersion = decoded['formatVersion'];
  if (formatVersion is! int || formatVersion > exportFormatVersion) {
    throw ExportFormatException(
      'Formatversion $formatVersion wird nicht '
      'unterstützt.',
    );
  }
  final schemaVersion = decoded['schemaVersion'];
  if (schemaVersion is! int || schemaVersion > maxSchemaVersion) {
    throw ExportFormatException(
      'Die Datei stammt aus einer neueren '
      'App-Version (Schema $schemaVersion).',
    );
  }
  final data = decoded['data'];
  if (data is! Map<String, Object?>) {
    throw const ExportFormatException('Daten fehlen.');
  }
  if (crc32Hex(utf8.encode(jsonEncode(data))) != decoded['checksum']) {
    throw const ExportFormatException(
      'Prüfsumme stimmt nicht: Die Datei ist '
      'beschädigt oder unvollständig.',
    );
  }
  final tables = <String, List<Map<String, Object?>>>{};
  for (final (table, _) in exportTables) {
    final rows = data[table];
    if (rows is! List) {
      throw ExportFormatException('Tabelle $table fehlt.');
    }
    tables[table] = [for (final r in rows) Map<String, Object?>.from(r as Map)];
  }
  return (schemaVersion: schemaVersion, tables: tables);
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
  }
  return c;
});

/// CRC-32 (IEEE 802.3) als achtstellige Hexzahl.
String crc32Hex(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >>> 8);
  }
  return ((crc ^ 0xFFFFFFFF) & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
}
