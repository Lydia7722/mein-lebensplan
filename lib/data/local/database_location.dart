// Speicherort der Reflexionsdatenbank und Ausschluss von Sicherungen
// (ADR-019).
//
// Die Datenbank liegt im privaten App-Verzeichnis im Unterordner
// [reflectionDirectoryName]. Auf diesen Ordner beziehen sich die
// Sicherungsregeln:
// - Android: `android/app/src/main/res/xml/data_extraction_rules.xml` und
//   `backup_rules.xml` (Pfad `reflection/` in der Domäne `file`)
// - iOS: Markierung „nicht sichern“ über einen Methodenkanal (AppDelegate)

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const String reflectionDirectoryName = 'reflection';
const String reflectionDatabaseFileName = 'reflection.db';

const MethodChannel _backupChannel = MethodChannel(
  'de.mahnke.meinlebensplan/backup',
);

/// Pfad der Datenbankdatei; legt den Ordner bei Bedarf an.
Future<String> reflectionDatabasePath() async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory(
    '${support.path}${Platform.pathSeparator}$reflectionDirectoryName',
  );
  dir.createSync(recursive: true);
  return '${dir.path}${Platform.pathSeparator}$reflectionDatabaseFileName';
}

/// iOS: schließt den Ordner und alle enthaltenen Dateien von iCloud- und
/// Computer-Sicherungen aus. Muss nach jedem Öffnen erneut gesetzt werden,
/// weil Dateioperationen die Markierung zurücksetzen können.
/// Android: ohne Wirkung (Regeldateien im Manifest).
///
/// Liefert `false`, wenn die Markierung nicht gesetzt werden konnte.
Future<bool> excludeReflectionDataFromBackup(String databasePath) async {
  if (!Platform.isIOS) return true;
  try {
    final dir = File(databasePath).parent.path;
    final ok = await _backupChannel.invokeMethod<bool>('excludeFromBackup', {
      'path': dir,
    });
    return ok ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
