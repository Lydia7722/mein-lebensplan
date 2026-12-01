# Nutzertest „Lebenskompass“ – Leitfaden

Stand: 2026-11-30 · Test-APK Version 1.0.0+4 · PO-Auftrag 2026-11-29

Ziel: Mit 5–8 Personen prüfen, ob die Reflexion verständlich, entlastend und hilfreich erlebt wird. Gemessen wird das Erleben, nicht die Leistung der Testperson.

---

## 1. Auswahl der Testpersonen

- **Erwachsen** (ab 18 Jahren).
- **Nicht in einer akuten Krise.** Wer gerade eine schwere Belastung erlebt (z. B. frischer Verlust, akute psychische Krise, Gewalt), wird nicht eingeladen. Im Zweifel nicht einladen.
- **Freiwillig.** Teilnahme, Abbruch und Pausen sind jederzeit ohne Begründung möglich. Keine Abhängigkeit zur Testleitung (z. B. keine direkten Mitarbeitenden).
- Möglichst gemischt: Alter, Lebenslage (berufstätig, Ruhestand, Familie, allein lebend), Erfahrung mit Apps.
- Vorab mündlich und schriftlich erklären:
  - Die Inhalte sind **vorläufig** und **keine psychologische Beratung**.
  - Die App speichert alles **nur auf dem Testgerät**. Sie sendet keine Daten, es gibt kein Tracking.
  - Was die Person in die App schreibt, muss sie niemandem zeigen. Beobachtet wird die Bedienung, nicht der Inhalt.
  - Am Ende werden die Daten auf dem Gerät gelöscht (Profil → „Alle Daten löschen“), oder die Person nutzt ihr eigenes Gerät.
- Hilfekontakte (Telefonseelsorge 0800 111 0 111 / 0800 111 0 222 / 116 123; Notruf 112) liegen zusätzlich **auf Papier** bereit.

## 2. Installation der Test-APK (Android)

1. APK-Datei `mein-lebensplan_1.0.0+4_Nutzertest_<Datum>_<Commit>.apk` und die `.sha256`-Datei auf das Gerät übertragen (USB oder sicherer Dateiaustausch).
2. Optional: Prüfsumme vergleichen (`sha256sum`).
3. Auf dem Gerät die Datei antippen. Beim ersten Mal „Installation aus dieser Quelle zulassen“ bestätigen.
4. Ist eine frühere Test-Version installiert, wird sie aktualisiert; die bisherigen Angaben bleiben erhalten.
5. Mindestens Android 7 (API 24). Kein Konto, keine Internetverbindung nötig.

Per Kabel: `adb install -r <Datei>.apk`

## 3. Ablauf je Sitzung (ca. 45 Minuten)

| Zeit | Inhalt |
|---|---|
| 5 min | Begrüßung, Einwilligung, Hinweise aus §1; laut denken erklären |
| 25 min | Aufgaben 1–5 (§4); die Testleitung hilft nur, wenn die Person ausdrücklich fragt oder festsitzt |
| 10 min | Nachfragen (§6) |
| 5 min | Daten löschen oder Gerät übergeben, Dank |

Bricht eine Person ab oder wirkt belastet: Aufgabe sofort beenden, nachfragen, wie es ihr geht, Hilfekontakte anbieten. Kein Weitermachen „für die Daten“.

## 4. Aufgaben

Die Aufgaben werden **vorgelesen**, nicht ausgedruckt gezeigt. Die Person wählt ihre Inhalte selbst.

1. **Erster Start.** „Öffne die App zum ersten Mal und beginne so, wie es dir passt.“
   *Beobachten:* Willkommen verstanden? Wird „Los geht's“ oder „Erst einmal umschauen“ gewählt?
2. **Etwas anschauen, das dich beschäftigt.** „Schau dir etwas an, das dich gerade beschäftigt. Du kannst jederzeit aufhören.“
   *Beobachten:* Antwortvorschläge vs. eigene Worte, Nutzung von „Ich weiß es noch nicht“ / „Überspringen“, Verständnis der Angebote („Wie möchtest du weitermachen?“).
3. **Wenn du nicht weiterkommst.** „Stell dir vor, du weißt nicht, was du eigentlich möchtest. Finde in der App Unterstützung dafür.“
   *Beobachten:* Wird „Ich komme nicht weiter“ (Menü oben rechts) oder „Ich weiß es noch nicht → Hilfe zur Orientierung“ gefunden? Endpunkt verstanden?
4. **Was die App über dich weiß.** „Finde heraus, was die App von dir behalten hat, und ändere eine Angabe.“
   *Beobachten:* Kompass-Landkarte „Was ich über mich weiß“, „Antwort ändern“, Zusammenfassung der letzten Reflexion. Wird „Was ich mitbringe“ gefunden und genutzt (ergänzen, löschen)?
5. **Hilfe und Löschen.** „Finde heraus, wo du Hilfe bekommst, wenn es dir nicht gut geht. Und wie du alles wieder löschen könntest.“
   *Beobachten:* Hilfe-Symbol oben rechts, Profil → „Alle Daten löschen“ (nur zeigen lassen, nicht zwingend ausführen).

## 5. Beobachtungsbogen

Eine Kopie je Person. Keine Namen, nur Kürzel (P1–P8). Inhalte, die die Person eingibt, werden **nicht** notiert.

| Feld | Notiz |
|---|---|
| Kürzel, Datum, Gerät | |
| Altersgruppe (18–29 / 30–49 / 50–64 / 65+) | |
| Lebenslage (frei, grob) | |

| Aufgabe | geschafft (ja / mit Hilfe / nein) | Zeit (ca.) | Zögern, Fragen, Umwege | Zitate zum Erleben | Auffälligkeiten (Sprache, Druck, Überforderung) |
|---|---|---|---|---|---|
| 1 Erster Start | | | | | |
| 2 Etwas anschauen | | | | | |
| 3 Nicht weiterkommen | | | | | |
| 4 Was die App weiß | | | | | |
| 5 Hilfe und Löschen | | | | | |

Zusätzlich ankreuzen, wenn beobachtet:

- [ ] Frage nicht verstanden (welche?)
- [ ] Antwortvorschläge passten nicht, eigene Worte nötig
- [ ] „Ich weiß es noch nicht“ / „Überspringen“ genutzt
- [ ] Erkenntnis angeboten – als passend / unpassend / banal erlebt
- [ ] Spannung („Diese Spannung festhalten“) angeboten
- [ ] Möglichkeiten angeschaut, Versuch festgehalten
- [ ] Gefühl von Druck, Bewertung oder Bevormundung geäußert
- [ ] Belastung sichtbar → Test unterbrochen?

## 6. Nachfragen (nach den Aufgaben)

1. Wie hast du dich während der Reflexion gefühlt?
2. Gab es eine Frage oder einen Text, der dich gestört oder unter Druck gesetzt hat?
3. Haben die Antwortvorschläge zu dir gepasst, oder hast du etwas vermisst?
4. War dir an einer Stelle unklar, was als Nächstes passiert oder was du tun sollst?
5. Hat dir die Zusammenfassung am Ende etwas gesagt, das du mitnimmst?
6. Wie hast du die Vorschläge unter „Möglichkeiten“ erlebt – hilfreich, beliebig, zu viel?
7. Würdest du die App in einer ruhigen Minute wieder öffnen? Was müsste anders sein?
8. Hast du dich mit deinen Angaben auf dem Gerät sicher gefühlt?

## 7. Auswertung

- Je Aufgabe: Anteil „geschafft ohne Hilfe“, typische Umwege, wiederkehrende Zitate.
- Belastungs- und Druckhinweise vollständig auflisten, auch Einzelfälle.
- Bezug zu offenen Annahmen: Free-Muster hilfreich oder banal (EL Nr. 8, Annahme A3), Experimente ohne Druck (MÖ Nr. 6, Annahme A5), ein Musterkandidat je Sitzung (EL Nr. 4).
- Ergebnisse in `docs/test/` ablegen, ohne personenbezogene Daten.

## 8. Datenschutz

- Die App sendet keine Daten und enthält kein Tracking. Es gibt keine Auswertung aus der App heraus.
- Der Beobachtungsbogen enthält keine Namen und keine eingegebenen Inhalte.
- Nach dem Test: Profil → „Alle Daten löschen“ auf dem Testgerät, oder die App deinstallieren.
