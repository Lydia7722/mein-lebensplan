# Entscheidungsvorlage P8: Gerätesicherung und Schutz der Reflexionsdaten

**Stand:** 2026-11-22 · **Status:** entschieden (2026-11-22), siehe §0 und `DECISIONS.md` ADR-019 · **Betrifft:** S3 (lokale Speicherung, ADR-018), ADR-011 (Local-first), ADR-017 (Schutzlogik)
**Entscheidung durch:** Product Owner · **Vorbereitet von:** technische Umsetzung


## 0. Entscheidung (2026-11-22)

| # | Festlegung |
|---|---|
| P8a | **Grundsatz:** Reflexionsdaten verlassen das Gerät nur Ende-zu-Ende verschlüsselt oder nach ausdrücklicher Entscheidung des Nutzers. Keine unbemerkte, intransparente Cloud-Sicherung. |
| P8b | **Android: B.** Cloud-Sicherung nur, wenn die Ende-zu-Ende-Verschlüsselung technisch zuverlässig gewährleistet ist. Nachweis durch Tests auf geeigneten Android-Versionen und Geräten. Ohne zuverlässigen Nachweis gilt **C.** Der direkte Gerätewechsel soll nach Möglichkeit funktionieren. |
| P8c | **iOS: C.** Ausschluss von der Cloud-Sicherung. Die Einschränkungen bei Gerätewechsel und Geräteverlust werden transparent gemacht. |
| P8d | **Export und Import vorziehen,** spätestens vor der ersten öffentlichen iOS-Veröffentlichung. S3 berücksichtigt das in der Architektur: vollständig, zuverlässig, versionsfähig, mit Integritätsprüfung. |
| P8e | **Transparenz:** verständliche Hinweise, wo die Daten liegen, welche Sicherungen stattfinden und was bei Geräteverlust oder Gerätewechsel passiert. Rechtliche Prüfung der Datenschutzhinweise vor Veröffentlichung. |
| – | **Lokale Verschlüsselung:** separate Empfehlung vor der Datenbankimplementierung (`EMPFEHLUNG_LOKALE_VERSCHLUESSELUNG.md`). |

Die folgenden Abschnitte sind die Vorlage, auf der die Entscheidung beruht.

---

## 1. Worum es geht

Die Reflexionsdaten sind persönlich und teils sensibel: Belastung, psychisches Befinden, Beziehungen, Finanzen (Art. 9 DSGVO). Free verspricht: **lokal, ohne Konto, ohne Cloud des Anbieters** (ADR-011).

Android und iOS sichern App-Daten jedoch standardmäßig **im Konto des Nutzers bei Google bzw. Apple**, ohne dass die App etwas tun muss. Damit verlassen die Daten das Gerät. Das geschieht nicht über unsere Infrastruktur, aber auf Wegen, die wir steuern können und für die wir eine bewusste Entscheidung brauchen.

**Zu entscheiden:** ob und auf welchen Wegen Reflexionsdaten das Gerät verlassen dürfen, und wie der Nutzer seine Daten bei Gerätewechsel oder -verlust behält.

## 2. Heutiger Stand

| | Android | iOS |
|---|---|---|
| Konfiguration im Projekt | `AndroidManifest.xml` setzt weder `allowBackup` noch Sicherungsregeln, damit gilt der Standard | keine Ausnahmen gesetzt, damit gilt der Standard |
| Was gesichert wird | Auto Backup sichert die App-Daten, also heute die SharedPreferences (Onboarding-Antworten, Wege, **Beobachtungen**), künftig auch die SQLite-Datenbank (ADR-018) | iCloud- und Computer-Sicherungen enthalten die App-Daten; die Datenbank liegt im gesicherten Bereich |
| Wohin | Google-Konto des Nutzers (Cloud) und Gerät-zu-Gerät-Übertragung beim Umzug | iCloud-Konto des Nutzers, Sicherung auf dem Computer (Finder) und Umzug auf ein neues iPhone |
| Verschlüsselung der Sicherung | ab Android 9 bei gesetzter Displaysperre Ende-zu-Ende verschlüsselt (Schlüssel aus der Displaysperre); sonst nur von Google verschlüsselt | iCloud-Backup standardmäßig verschlüsselt, **Apple hält die Schlüssel.** Ende-zu-Ende nur, wenn der Nutzer „Erweiterter Datenschutz“ (Advanced Data Protection) einschaltet. Die App kann das nicht steuern |

**Das betrifft schon den jetzigen Stand der App**, nicht erst S3.

## 3. Drei Wege, auf denen Daten das Gerät verlassen

1. **Cloud-Sicherung** (Google-Konto, iCloud): regelmäßig, automatisch, beim Anbieter des Betriebssystems gespeichert.
2. **Umzug auf ein neues Gerät** (Android: Gerät-zu-Gerät; iOS: Schnellstart bzw. direkte Übertragung): einmalig, meist direkt zwischen zwei Geräten des Nutzers.
3. **Sicherung auf dem eigenen Computer** (nur iOS): lokal beim Nutzer, optional verschlüsselt.

Die Plattformen erlauben, diese Wege **getrennt** zu steuern (Android ab 12 über `dataExtractionRules` mit `<cloud-backup>` und `<device-transfer>`). Wichtig dabei: Bei Apps für Android 12 und höher **verhindert `allowBackup="false"` den Gerät-zu-Gerät-Umzug nicht.** Wer ihn ausschließen will, braucht ausdrückliche Regeln.

## 4. Lösungsmöglichkeiten

### A – Status quo (alles wird gesichert)

- **Vorteile:** kein Aufwand. Kein Datenverlust bei Gerätewechsel oder -verlust. Entspricht dem, was Nutzer von anderen Apps erwarten.
- **Nachteile:**
  - Sensible Daten liegen ohne bewusste Entscheidung in der Cloud von Google bzw. Apple, auf iOS mit Schlüsseln bei Apple.
  - Das widerspricht dem Free-Versprechen „lokal“, mindestens in der Wahrnehmung.
  - Es muss in der Datenschutzerklärung erklärt werden.

### B – Cloud-Sicherung nur Ende-zu-Ende verschlüsselt, Umzug erlaubt

- **Android:** Die Reflexionsdaten werden nur in Cloud-Sicherungen aufgenommen, die mit der Displaysperre des Nutzers Ende-zu-Ende verschlüsselt sind. Ohne Displaysperre werden sie nicht gesichert. Der Umzug auf ein neues Gerät bleibt erlaubt.
- **iOS:** Gleichwertig nicht umsetzbar, weil die App nicht erkennen oder verlangen kann, dass „Erweiterter Datenschutz“ aktiv ist. Für iOS muss deshalb zusätzlich A oder C gewählt werden.
- **Vorteile:**
  - Google kann die Daten nicht lesen.
  - Der Nutzer behält seine Daten beim Gerätewechsel und nach einem Geräteverlust.
  - Wenig Aufwand (Konfiguration, keine Code-Änderung).
- **Nachteile:**
  - Nur für Android.
  - Wer keine Displaysperre hat, hat keine Sicherung (und erfährt das ohne Hinweis nicht).
  - Plattformdetails müssen vor der Umsetzung auf Geräten geprüft werden (§6).

### C – Von der Cloud-Sicherung ausschließen, Umzug erlauben

- **Android:** Reflexionsdaten in `<cloud-backup>` ausschließen, in `<device-transfer>` erlauben (ab Android 12). Für Android 9–11 gelten eigene Regeln (`fullBackupContent`).
- **iOS:** Datenbank als „nicht sichern“ markieren (`isExcludedFromBackup`). Das schließt iCloud- **und** Computer-Sicherung aus. Ob der direkte Umzug auf ein neues iPhone solche Dateien überträgt, ist nicht eindeutig dokumentiert und muss getestet werden.
- **Vorteile:**
  - Die Daten liegen nie in der Cloud eines Dritten.
  - Klar zu erklären: „Deine Reflexion bleibt auf deinem Gerät.“
  - Stärkste Übereinstimmung mit ADR-011.
- **Nachteile:**
  - Bei Verlust oder Defekt des Geräts sind die Daten weg.
  - Auf iOS möglicherweise auch beim Umzug.
  - Nutzer erwarten oft, dass eine Neuinstallation alles wiederherstellt.

### D – Gar nicht sichern und nicht übertragen

- Wie C, zusätzlich auch der Umzug ausgeschlossen.
- **Vorteile:** maximale Datensparsamkeit.
- **Nachteile:** Datenverlust bei jedem Gerätewechsel. Das ist für ein langfristiges Reflexionsprotokoll kaum zumutbar und entspricht nicht dem Gedanken eines wachsenden „Lebenskompasses“.

### Ergänzende Bausteine (kombinierbar)

- **E – App-eigene Verschlüsselung** (SQLCipher, Schlüssel im Android Keystore bzw. iOS Keychain, nicht mitgesichert): schützt auch vor Auslesen eines entsperrten oder gerooteten Geräts. Eine gesicherte Datenbank wäre ohne den Schlüssel unbrauchbar, wirkt also beim Wiederherstellen wie C. Das ist die noch offene Entscheidung „Lokale Verschlüsselung“ (ADR-011, ADR-018). Sie ist **nicht** Teil von P8, wird aber davon berührt.
- **F – Eigener Export und Import:** Der Nutzer erstellt selbst eine Datei, auf Wunsch mit Passwort, und spielt sie auf dem neuen Gerät ein. Das gibt dem Nutzer die Kontrolle und gleicht den Nachteil von C und D aus. Das Exportformat ist bisher für Phase 5 vorgesehen (ADR-011, „bewusst nicht getroffen“).
- **G – Transparenz:** Ein kurzer Hinweis in der App („Wo sind meine Daten?“) und in der Datenschutzerklärung, je nach gewählter Lösung. Bei jeder Lösung nötig.

## 5. Bewertung

| Kriterium | A | B (Android) | C | D |
|---|---|---|---|---|
| Daten verlassen das Gerät in die Cloud eines Dritten | ja | nur Ende-zu-Ende verschlüsselt | nein | nein |
| Lesbar für Google/Apple | Android: nur ohne Displaysperre; iOS: ja (ohne ADP) | nein | – | – |
| Datenverlust bei Geräteverlust | nein | nein (mit Displaysperre) | **ja** | **ja** |
| Datenverlust bei Gerätewechsel | nein | nein | Android nein, iOS offen | **ja** |
| Übereinstimmung mit „Free ist lokal“ | schwach | gut | sehr gut | sehr gut |
| Aufwand | keiner | gering | gering (+ iOS-Test) | gering |
| Braucht Export (F) als Ausgleich | nein | nein | **ja** | **ja** |

## 6. Empfehlung

**Grundsatz (zur Freigabe):** *Reflexionsdaten verlassen das Gerät nur Ende-zu-Ende verschlüsselt oder auf ausdrückliche Wahl des Nutzers.*

Daraus folgt:

| Plattform | Empfehlung | Begründung |
|---|---|---|
| **Android** | **B:** Cloud-Sicherung nur Ende-zu-Ende verschlüsselt; Umzug auf ein neues Gerät erlaubt | erfüllt den Grundsatz und schützt vor Datenverlust |
| **iOS** | **C:** von iCloud- und Computer-Sicherung ausschließen | Ende-zu-Ende lässt sich nicht sicherstellen; der Grundsatz verlangt dann den Ausschluss |
| **beide** | **F (Export/Import) vorziehen,** spätestens vor der ersten Veröffentlichung auf iOS | gleicht den Datenverlust bei C aus und gibt dem Nutzer Kontrolle |
| **beide** | **G (Transparenz)** | Nutzer müssen wissen, wo ihre Daten liegen und was bei Gerätewechsel passiert |
| **beide** | Regeln gelten für die Datenbank **und** die SharedPreferences (Altdaten bis zur Migration) | sonst bliebe ein Teil der sensiblen Daten in der Cloud |

**Alternative, falls Datenverlust auf iOS vor dem Export nicht tragbar ist:** iOS vorerst nach A (Sicherung erlaubt), mit deutlichem Hinweis (G), bis F verfügbar ist. Danach Wechsel zu C. Das weicht vom Grundsatz ab und sollte deshalb nur befristet gelten.

**Vor der Umsetzung zu prüfen (technisch, nicht zu entscheiden):**
- **Android Ende-zu-Ende:** Die Bedingung „nur Ende-zu-Ende verschlüsselt“ wird ab Android 12 über ein Attribut im `<cloud-backup>`-Abschnitt gesetzt (`disableIfNoEncryptionCapabilities`), für Android 9–11 über `requireFlags="clientSideEncryption"`. Für das neuere Attribut habe ich nur einen Beleg im Android-Quellcode gefunden, keine offizielle Doku. Es wird vor dem Einsatz auf Geräten mit `adb shell bmgr` getestet. Bestätigt es sich nicht, schlage ich für Android C vor.
- **iOS-Umzug:** ob vom Backup ausgeschlossene Dateien beim direkten Umzug übertragen werden (Gerätetest).
- **Datenschutz:** Die Datenschutzerklärung (G) braucht eine rechtliche Prüfung. Dafür bin ich nicht qualifiziert.

## 7. Zu entscheiden

| # | Frage | Vorschlag |
|---|---|---|
| P8a | Grundsatz „nur Ende-zu-Ende verschlüsselt oder auf ausdrückliche Wahl“ | annehmen |
| P8b | Android | B (Rückfall C, falls B auf Geräten nicht nachweisbar funktioniert) |
| P8c | iOS | C, oder befristet A bis zum Export |
| P8d | Export/Import vorziehen (bisher Phase 5) | ja, vor der ersten iOS-Veröffentlichung |
| P8e | Hinweis in App und Datenschutzerklärung | ja, Text nach Entscheidung, rechtlich geprüft |

Nicht Teil dieser Entscheidung: lokale Verschlüsselung der Datenbank (E), weiterhin offen nach ADR-011/ADR-018.

## 8. Umsetzung nach Freigabe (Teil von S3)

- **Android:**
  - `res/xml/data_extraction_rules.xml` (Android 12+) und `res/xml/backup_rules.xml` (Android 9–11), im Manifest eingetragen
  - Regeln für die Datenbankdatei samt Journal und für die SharedPreferences-Datei
- **iOS:** „nicht sichern“-Markierung für die Datenbank beim Anlegen und nach jedem Öffnen setzen (sie kann bei Dateioperationen zurückgesetzt werden). Das braucht eine kleine plattformspezifische Brücke oder ein Paket; die Wahl lege ich mit S3 vor.
- **Tests:**
  - Unit-Test: Die Regeldateien nennen die richtigen Pfade.
  - Manuelle Gerätetests: `bmgr` (Android) und Sicherung/Wiederherstellung (iOS); Ergebnis dokumentiert in `docs/technik/`.

## Quellen

- Android: [Back up user data with Auto Backup](https://developer.android.com/identity/data/autobackup), [Behavior changes: Apps targeting Android 12 – Backup and restore](https://developer.android.com/about/versions/12/behavior-changes-12#backup-restore), [Security recommendations for backups](https://developer.android.com/privacy-and-security/risks/backup-best-practices), [`<application>` element](https://developer.android.com/guide/topics/manifest/application-element), [Compatibility framework changes (Android 12)](https://developer.android.com/about/versions/12/reference/compat-framework-changes)
- Android-Quellcode zu `disableIfNoEncryptionCapabilities` (Spiegel eines Framework-Commits): [gitlab.e.foundation](https://gitlab.e.foundation/e/os/android_frameworks_base/-/commit/2fd65e2d0ece4175b57762ce19a6ec096a0c2e42)
- Apple: [iCloud data security overview](https://support.apple.com/en-us/102651), [Advanced Data Protection for iCloud](https://support.apple.com/guide/security/advanced-data-protection-for-icloud-sec973254c5f/web), [isExcludedFromBackupKey](https://developer.apple.com/tutorials/data/documentation/foundation/urlresourcekey/isexcludedfrombackupkey.md), [Forum: isExcludedFromBackup und Gerätemigration](https://developer.apple.com/forums/thread/749467)
