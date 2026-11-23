# Empfehlung: Lokale Verschlüsselung der Reflexionsdaten

**Stand:** 2026-11-23 · **Status:** L1–L3 freigegeben (2026-11-23), siehe §0 · **Betrifft:** S3, ADR-011, ADR-018, ADR-019 (P8)

## 0. Entscheidung (2026-11-23)

- **L1:** In S3 keine App-Verschlüsselung; die Architektur ist von Anfang an verschlüsselungsfähig. Gilt für die interne Entwicklungsphase. Vor einer öffentlichen Veröffentlichung wird der Schutz neu bewertet, bei früherer Nutzung mit echten Nutzerdaten auch früher.
- **L2:** `sqlite3` statt `sqflite`, nach erfolgreichem Durchstich (Ergebnis: `DECISIONS.md` ADR-018, Status-Update 2026-11-23). **Das normale `sqlite3` ist nicht verschlüsselt.** Eine spätere Verschlüsselung braucht SQLite3MultipleCiphers, eine Schlüsselverwaltung und eine geprüfte Migration bestehender Daten.
- **L3:** Verbindliche Entscheidung spätestens vor der ersten öffentlichen Veröffentlichung (festgehalten in ADR-019).

## 1. Die Frage

Sollen die Reflexionsdaten zusätzlich zur Verschlüsselung des Betriebssystems **in der App** verschlüsselt werden? Und wie bauen wir S3 so, dass wir uns nicht auf eine Lösung festlegen, die später teuer umzubauen ist?

## 2. Was ohne App-Verschlüsselung schon geschützt ist

| Schutz | Android | iOS |
|---|---|---|
| Gerätespeicher verschlüsselt | in der Regel ja; bei Geräten ab Android 10 verpflichtend dateibasiert, gebunden an die Displaysperre | ja (Data Protection), gebunden an den Gerätecode |
| Andere Apps | Sandbox: kein Zugriff | Sandbox: kein Zugriff |
| Sicherungen | geregelt durch P8 (nur Ende-zu-Ende verschlüsselt) | geregelt durch P8 (ausgeschlossen) |

**Was eine App-Verschlüsselung zusätzlich schützen würde:**
- Zugriff auf ein **entsperrtes** Gerät mit Forensik-Werkzeugen
- **gerootete oder gejailbreakte** Geräte, auf denen die Sandbox nicht greift
- versehentlich erzeugte Kopien der Datenbankdatei

Sie schützt **nicht**, wenn jemand die entsperrte App selbst bedient. Dafür wäre eine App-Sperre (PIN oder Biometrie) zuständig; das ist eine eigene Produktfrage.

## 3. Varianten

| | V0 – nur Betriebssystem | V1 – Datenbank verschlüsselt, Schlüssel ans Gerät gebunden | V2 – Datenbank verschlüsselt, Schlüssel aus Nutzer-Passwort | V3 – nur einzelne Felder verschlüsselt |
|---|---|---|---|---|
| Zusätzlicher Schutz | – | mittel (gerootete Geräte, Dateikopien) | hoch, auch bei Root | gering bis mittel; Metadaten bleiben lesbar |
| Schlüsselverwaltung | keine | Zufallsschlüssel im Android Keystore / iOS Keychain, nur auf diesem Gerät | aus Passwort abgeleitet; Passwort vergessen = Daten weg | wie V1, plus Logik je Feld |
| **Cloud-Sicherung (P8, Android)** | funktioniert | **wertlos:** Die Sicherung enthält eine Datenbank ohne Schlüssel | wiederherstellbar nur mit Passwort | teilweise |
| **Gerätewechsel** | funktioniert (Android); iOS über Export | **nur über Export,** weil der Schlüssel das Gerät nicht verlässt | mit Passwort | nur über Export |
| Risiko Datenverlust | gering | **erhöht:** Neuinstallation oder Schlüsselverlust im Keystore (z. B. bei Änderung der Displaysperre auf einzelnen Geräten) machen die Daten unlesbar | **hoch** (vergessenes Passwort) | erhöht |
| Wartbarkeit, Aufwand | einfach | mittel: native Verschlüsselungsbibliothek, Schlüssel-Lebenszyklus, Fehlerfälle | hoch: zusätzliche Oberfläche, Passwort-Wiederherstellung | hoch: Abfragen auf verschlüsselten Feldern unmöglich |
| Passt zu Free (niedrige Schwelle) | ja | ja | eher nein | ja |

**Kernkonflikt:** Eine gerätegebundene Verschlüsselung (V1) hebt die gerade beschlossene Wiederherstellung über die verschlüsselte Android-Sicherung und den direkten Gerätewechsel auf (P8b). Beides ginge dann nur noch über den Export.

## 4. Empfehlung

### 4.1 Jetzt (S3): V0, aber verschlüsselungsfähig gebaut

1. **Keine App-Verschlüsselung in S3.** Der Schutz kommt aus der Verschlüsselung des Betriebssystems und den P8-Regeln. Damit bleiben die Wiederherstellung über die Sicherung und der Gerätewechsel auf Android erhalten, wie in P8b gewünscht.
2. **Datenbankpaket so wählen, dass Verschlüsselung später eine Einstellung ist und kein Umbau.** Ich empfehle, statt `sqflite` (ADR-018) das Paket **`sqlite3` (Version 3.x)** zu verwenden:
   - Es wird vom Autor von `drift` gepflegt und ist im Ökosystem die Grundlage für verschlüsseltes SQLite.
   - Verschlüsselung wird per Einstellung in `pubspec.yaml` zugeschaltet (`source: sqlite3mc`, SQLite3MultipleCiphers). Die Programmierschnittstelle bleibt identisch.
   - Eine bestehende unverschlüsselte Datenbank lässt sich an Ort und Stelle verschlüsseln (`PRAGMA rekey`). Ein späterer Wechsel zu V1 ist dann ein Update mit einmaliger Umstellung, kein Neubau der Speicherschicht.
   - Tests laufen auf dem Entwicklungsrechner mit demselben Paket; `sqflite_common_ffi` entfällt.
   - Der bisherige Weg für Verschlüsselung (`sqlcipher_flutter_libs`) ist eingestellt. `sqflite_sqlcipher` ist ein Fork mit nicht verifiziertem Herausgeber. Für `sqflite` gäbe es damit keinen guten Verschlüsselungsweg mehr.
   - Die Technologie SQLite und alle Gründe aus ADR-018 bleiben gleich; es ändert sich nur das Paket.
3. **Eine Nahtstelle für den Schlüssel einbauen** (`DatabaseKeyProvider`, liefert in S3 „kein Schlüssel“). Alle Zugriffe laufen über das Repository-Interface; kein Feature öffnet die Datenbank selbst.
4. **Das Exportformat unabhängig von der Speicherung gestalten** (P8d): versioniertes, dokumentiertes JSON mit Schema-Version, App-Version, Prüfsumme und optionaler Passwort-Verschlüsselung der Exportdatei. Es enthält alle Daten einschließlich Historie (Antworten mit Korrekturen, Erkenntnisse mit Verlauf). Ein Import prüft Version und Prüfsumme vollständig, bevor er etwas schreibt, und schreibt in einer einzigen Transaktion. Damit ist der Gerätewechsel immer möglich, egal ob und wie die Datenbank verschlüsselt ist.
5. **Kleine Härtungen ohne Nebenwirkung:**
   - keine Reflexionsinhalte in Logs oder Fehlermeldungen
   - Datenbank nur im privaten App-Verzeichnis
   - temporäre Dateien beim Export sofort löschen

### 4.2 Wann neu entscheiden

Die Frage V0 oder V1 wird **vor der ersten öffentlichen Veröffentlichung** erneut vorgelegt, spätestens:
- wenn die fachliche oder rechtliche Prüfung eine App-Verschlüsselung verlangt,
- vor Plus mit Synchronisierung,
- oder wenn eine App-Sperre (PIN oder Biometrie) eingeführt wird. Dann ließe sich V1 sinnvoll mit dieser Sperre verbinden.

Durch 4.1 kostet ein späteres V1 nur die Schlüsselverwaltung und eine einmalige Umstellung.

### 4.3 Alternative, falls du Verschlüsselung sofort willst

V1 ab S3 ist technisch mit demselben Paket möglich (zugeschaltet ab dem ersten Start). Folgen:
- Auf Android ist die Cloud-Sicherung dann praktisch wirkungslos (wie C), und der Gerätewechsel funktioniert nur noch über den Export.
- Der Export müsste deshalb **vor der nächsten Test-APK** fertig sein, nicht erst vor der iOS-Veröffentlichung.
- Zusätzliche Abhängigkeit für die Schlüsselablage (z. B. `flutter_secure_storage`).
- Ein Ablauf für den Fall „Schlüssel verloren“ ist nötig: klare Meldung, Neubeginn, Hinweis auf den Export.

## 5. Zu entscheiden

| # | Frage | Empfehlung |
|---|---|---|
| L1 | Lokale Verschlüsselung in S3 | **V0**, verschlüsselungsfähig gebaut (4.1) |
| L2 | Datenbankpaket | **`sqlite3` 3.x statt `sqflite`** (ADR-018 bekommt ein Status-Update) |
| L3 | Prüfpunkt | Neue Vorlage V0/V1 vor der ersten öffentlichen Veröffentlichung (4.2) |

**Vorbehalt:** `sqlite3` 3.x bindet SQLite über die „Build Hooks“ des Dart-SDK ein. Als ersten Schritt von S3 prüfe ich in einem kleinen technischen Durchstich, ob das mit unserer Flutter-Version (3.44) für Android und iOS sauber baut, auch als APK. Scheitert das, melde ich mich, bevor ich etwas anderes festlege.

## Quellen

- [sqlite3: Build-Hook-Optionen (SQLite3MultipleCiphers)](https://pub.dev/documentation/sqlite3/3.3.1/topics/hook-topic.html), [sqlite3 Dokumentation](https://pub.dev/documentation/sqlite3)
- [drift: Encryption](https://drift.simonbinder.eu/platforms/encryption)
- [sqlcipher_flutter_libs: Changelog (eingestellt)](https://pub.dev/packages/sqlcipher_flutter_libs/changelog)
- [sqflite_sqlcipher](https://pub.dev/packages/sqflite_sqlcipher)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
