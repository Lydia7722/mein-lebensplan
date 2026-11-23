# Prüfbericht S3 – Emulator (2026-11-23)

**Prüfling:** Release-APK `mein-lebensplan_1.0.0+2_S3_2026-11-23_bfec661.apk`, gebaut mit `tool/release/build_test_apk.sh S3` aus Commit `bfec661`. Die APK ist ein lokales Build-Artefakt und nicht Teil des Repositorys (Ordner `dist/` ist ausgeschlossen).
SHA-256: `92a63dc2a394d091ad810a5b2f2e7e35fbf645c695cde7a75d63e27fdb278129`
Signaturzertifikat (SHA-256): `0bd2c55ac2661c562af429ba799bf04dac74d8dda82bd851353b2a25eb31a7b1` (Debug-Schlüssel des Entwicklungsrechners)
**Umgebung:** Android-Emulator „Pixel_9“, Android 17 (API 37), x86_64, Google-APIs-Play-Store-Abbild
**Hilfsmittel:** Für das Auslesen der Datenbankdateien wurde ein Debug-Build **aus demselben Commit** verwendet (gleicher Code, gleiche Paket-ID, gleicher Schlüssel, gleiche Sicherungsregeln). Die Release-APK ist zu Recht nicht debugfähig, ihre Dateien sind von außen nicht lesbar.

## Ergebnisse

| # | Prüfpunkt | Ergebnis | Nachweis |
|---|---|---|---|
| 1 | Ausgangszustand dokumentiert | **bestanden** | Installiert: 1.0.0 (Build 1), Debug-Build vom 10.09.2026, gleicher Signaturschlüssel wie der Prüfling. Daten: keine Testdaten (leere Listen). App-Daten vor jeder Änderung vollständig gesichert (lokale Sicherung auf dem Entwicklungsrechner, nicht im Repository). Danach in der alten Version Testdaten angelegt: Onboarding „Freiheit / Ruhe / Mehr Zeit“, Weg „Entschleunigung“ interessant, 1 Beobachtung. |
| 2 | Update über vorhandene Version | **bestanden** | `adb install -r`: Success. Erstinstallation 10.09.2026 bleibt erhalten (echtes Update). Alle Daten nach dem Update sichtbar (Heute, Kompass, Entwicklung). |
| 3 | Speichern, Neustart, erneutes Öffnen | **bestanden** | Neue Beobachtung angelegt → App beendet → neu geöffnet: 2 Beobachtungen und Weg vorhanden. Onboarding-Antworten überstehen Neustart (auch auf der Release-APK geprüft). |
| 4a | Migration der bisherigen Daten | **bestanden** | Datenbank `files/reflection/reflection.db`: Schema 1, `quick_check` ok, WAL. `legacy_onboarding` = Freiheit/Ruhe/Mehr Zeit, `legacy_observations` = 2 (richtige IDs und Quellen), `legacy_interested_paths` = entschleunigung. |
| 4b | Wiederholte Starts ohne Duplikate | **bestanden** | Nach 4 Starts identischer Inhalt (2 Beobachtungen, 1 Weg, 1 Onboarding-Zeile). |
| 4c | Kein Überschreiben neuer Reflexionsdaten | **im Emulator nicht prüfbar** | Es gibt noch keine Oberfläche, um Reflexionsdaten anzulegen (S4). Abgedeckt durch den automatisierten Test `migration_reset_test.dart`. |
| 5a | Zurücksetzen löscht alles | **bestanden** | Direkt danach: `FlutterSharedPreferences.xml` leer (auch keine Reset-Markierung), Datenbank gelöscht und leer neu angelegt. |
| 5b | Neustart nach Zurücksetzen ohne alte Daten | **bestanden** | Willkommensbildschirm; Datenbank: keine Beobachtungen, keine Wege, Onboarding-Zeile nur mit leeren Werten (Abgleichseintrag, keine Daten). Auf der Release-APK über die Oberfläche wiederholt: bestanden. |
| 6a | Cloud-Sicherung schließt Reflexionsdaten aus (Android 12+) | **bestanden** | Lokaler Test-Transport (`LocalTransport`, Cloud-Modus): Sicherung → App-Daten gelöscht → Wiederherstellung. Kontrolldatei `files/profileInstalled` wiederhergestellt; `files/reflection/` und `FlutterSharedPreferences.xml` **nicht** wiederhergestellt. |
| 6b | Gerätewechsel überträgt die Daten (Android 12+) | **bestanden** | `LocalTransport` im Modus `is_device_transfer=true`: Datenbank und bisherige Daten wiederhergestellt, `quick_check` ok, App startet mit den übertragenen Daten. |
| 6c | Regeln für Android 7–11 (`backup_rules.xml`) | **nicht prüfbar** | Kein Systemabbild für Android 7–11 vorhanden. |
| 6d | Echte Google-Cloud-Sicherung | **nicht geprüft** | Der Test-Transport wendet dieselben Regeln an, die echte Übertragung zu Google wurde aber nicht ausgelöst (kein Konto, Backup-Manager ausgeschaltet). |
| 6e | Lösung B (nur Ende-zu-Ende-verschlüsselte Sicherung) | **nicht geprüft** | Nicht aktiv (Stand: Lösung C). Hinweis: `LocalTransport` kennt den Testparameter `fake_encryption_flag`. Damit ließe sich Lösung B künftig im Emulator nachstellen. |
| – | iOS | **nicht prüfbar** | kein Mac |

## Befunde

- **Kein Fehler der App gefunden.**
- Zwei Auffälligkeiten lagen am Testaufbau, nicht an der App:
  1. Android sichert keine Apps im Zustand „beendet erzwungen“ („Backup is not allowed“).
  2. Der Debug-Build legt rund 67 MB Laufzeitdateien in die App-Daten und überschreitet damit das Sicherungskontingent von 25 MB. Die Release-APK ist davon nicht betroffen. Für den Test wurden diese neu erzeugbaren Dateien vor der Sicherung entfernt.

## Wiederholung des Sicherungstests (6a, 6b)

Mit einem debugfähigen Build desselben Commits, App einmal geöffnet (nicht „beendet erzwungen“):

```text
adb shell bmgr enable true
adb shell bmgr transport com.android.localtransport/.LocalTransport
adb shell settings put secure backup_local_transport_parameters "''"          # Cloud-Modus
# oder: ... backup_local_transport_parameters "is_device_transfer=true"      # Gerätewechsel
adb shell run-as de.mahnke.meinlebensplan rm -rf app_flutter                   # nur Debug-Build: Kontingent
adb shell bmgr backupnow de.mahnke.meinlebensplan
adb shell pm clear de.mahnke.meinlebensplan
adb shell bmgr restore 1 de.mahnke.meinlebensplan
adb shell run-as de.mahnke.meinlebensplan ls -la files files/reflection shared_prefs
# Danach zurückstellen:
adb shell settings delete secure backup_local_transport_parameters
adb shell bmgr transport com.google.android.gms/.backup.BackupTransportService
adb shell bmgr enable false
```

## Endzustand des Emulators

- Release-APK `1.0.0+2` installiert, mit den Testdaten aus dem Gerätewechsel-Test.
- Sicherungseinstellungen wiederhergestellt: Transport Google, Backup-Manager aus, Testparameter gelöscht.
- Emulator heruntergefahren.
