// Schlüsselverwaltung für die lokale Datenbank – getrennt vom Repository
// (L1, docs/technik/EMPFEHLUNG_LOKALE_VERSCHLUESSELUNG.md §4.1).
//
// WICHTIG: Das in S3 eingebundene Paket `sqlite3` verwendet das normale
// SQLite und ist NICHT verschlüsselt. Ein `PRAGMA key` würde dort
// stillschweigend ignoriert. Deshalb prüft die Datenbank beim Öffnen, ob
// Verschlüsselung tatsächlich verfügbar ist, sobald ein Schlüssel geliefert
// wird, und bricht sonst ab (`EncryptionUnavailableException`).
//
// Eine spätere Verschlüsselung braucht:
// 1. die Variante SQLite3MultipleCiphers (`hooks: user_defines: sqlite3:
//    source: sqlite3mc` in pubspec.yaml),
// 2. eine echte Schlüsselverwaltung (z. B. Android Keystore / iOS Keychain)
//    als Implementierung von [DatabaseKeyProvider],
// 3. eine geprüfte, einmalige Migration bestehender Klartext-Datenbanken
//    (`PRAGMA rekey`), mit Sicherung und Test vor dem Ausrollen.

import 'dart:typed_data';

/// Rohschlüssel für die Datenbank (wird nur an den Datenbank-Isolate
/// übergeben und nie protokolliert).
final class DatabaseKey {
  DatabaseKey(Uint8List bytes) : bytes = Uint8List.fromList(bytes);

  final Uint8List bytes;

  /// Darstellung für `PRAGMA key = "x'…'"`.
  String toHexLiteral() =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  @override
  String toString() => 'DatabaseKey(…)';
}

/// Liefert den Schlüssel der Datenbank oder `null` für „unverschlüsselt“.
abstract interface class DatabaseKeyProvider {
  Future<DatabaseKey?> obtainKey();
}

/// Stand S3 (L1): keine App-Verschlüsselung. Schutz durch die
/// Verschlüsselung des Betriebssystems und die Sicherungsregeln (ADR-019).
final class NoDatabaseKeyProvider implements DatabaseKeyProvider {
  const NoDatabaseKeyProvider();

  @override
  Future<DatabaseKey?> obtainKey() async => null;
}

/// Ein Schlüssel wurde geliefert, aber die eingebundene SQLite-Variante kann
/// nicht verschlüsseln.
final class EncryptionUnavailableException implements Exception {
  const EncryptionUnavailableException();

  @override
  String toString() =>
      'EncryptionUnavailableException: Das eingebundene SQLite verschlüsselt '
      'nicht (SQLite3MultipleCiphers fehlt). Die Datenbank wird nicht geöffnet.';
}
