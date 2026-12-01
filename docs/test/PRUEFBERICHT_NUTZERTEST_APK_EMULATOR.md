# Prüfbericht: Emulator-Durchlauf vor der Nutzertest-APK

Stand: 2026-11-30 · PO-Auftrag „Nutzertest-APK ‚Lebenskompass‘“ (2026-11-29), Abschnitt 5

## Umgebung

| Punkt | Wert |
|---|---|
| Gerät | Android-Emulator „Pixel_9“ (Android 17, API 37), 1080 × 2424 |
| Geprüfte APK | `mein-lebensplan_1.0.0+3_Nutzertest_2026-11-30_909bcca.apk` (Release, Debug-Schlüssel dieses Rechners) |
| Vorversion für den Update-Test | `mein-lebensplan_1.0.0+2_S3_2026-11-23_bfec661.apk` |
| Bedienung | `adb` mit `uiautomator` (Tippen auf Beschriftungen), Bildschirmfotos mit `screencap` |

Alle Durchläufe liefen nacheinander auf **demselben Gerätestand**. Spätere Beispiele sehen deshalb die Angaben früherer Sitzungen (Vorwissen). Das erklärt einzelne Abweichungen von den Beispielen in `NUTZERFUEHRUNG.md` §16, die einen frischen Start annehmen.

## 1. Update über die Vorversion

| Schritt | Ergebnis |
|---|---|
| Build 2 installiert, altes Onboarding (Freiheit / Ruhe / Mehr Zeit) ausgefüllt, eine Beobachtung festgehalten | ok |
| Build 3 mit `adb install -r` darübergespielt | **ok**: gleicher Schlüssel und gleiche Paket-ID, `versionCode` 2 → 3 |
| Start nach dem Update | direkt „Heute“, alte Angaben und Beobachtung erhalten, Test-Hinweis sichtbar (`00_update_heute.png`) |
| Kompass | einmaliger Hinweis „Diese Antworten stammen aus der früheren Einführung …“ mit *Übernehmen* / *Löschen* (P4, `01_update_kompass_p4.png`); nach *Übernehmen* verschwindet er |

## 1a. Endgültige APK und Neuinstallation

Endgültige APK: `mein-lebensplan_1.0.0+3_Nutzertest_2026-11-30_2689eb7.apk` (enthält die Korrektur aus §3). Erneut als Update installiert: Kompass-Landkarte ohne „Gedanken“ unter den Bedürfnissen, Lebenssituation mit „Nicht mehr aktuell“ (`U3_kompass_landkarte*.png`). Danach deinstalliert und neu installiert:

| Schritt | Ergebnis |
|---|---|
| Erster Start | Willkommen mit Hilfe-Symbol und Test-Hinweis (`02_neuinstallation_willkommen.png`) |
| „Los geht's“ | offener Einstieg „Was beschäftigt dich gerade?“, kein Fortschrittsbalken (`03_neuinstallation_einstieg.png`) |
| Zurück | Sitzung pausiert; „Heute“ fragt „Dort weitermachen oder neu beginnen?“ (`04_heute_wiederaufnahme.png`) |
| App neu gestartet | kein Willkommen mehr, direkt „Heute“ mit Wiederaufnahme |

## 2. Beispiele NF §16 und Hilfeführung 13.3

Screenshots: `docs/test/screenshots/`, Präfix je Beispiel.

| Beispiel | Ergebnis | Abweichung vom Beispiel |
|---|---|---|
| **16.1** Offener Einstieg, berufliche Unzufriedenheit | Schritte 1–11 wie beschrieben: Selbstzuordnung, Belastungspfad, W1 mit Weiterverstehen, Spannung → W2 mit Erkenntnis, Verknüpfung und Möglichkeiten, Faden 2 Familie, Erkenntnis Typ D in eigenen Worten (U1), Zusammenfassung (U2) | Schritt 11 zeigt zusätzlich „Wo wirkt sich das noch aus?“ (bekannt, E1). Die Erkenntnis listet alle Angaben des Fadens 1 auf |
| **16.2** Plus | nicht geprüft (kein Plus-Code im Auftrag) | – |
| **16.3** Direkter Einstieg Gesundheit | Schlafpfad, offen gelassen, W2 mit Möglichkeiten, Möglichkeitenraum mit neuen K5-Ideen (M1, M2, M3, M7), Experiment gespeichert, „Dein kleiner nächster Schritt“ in der Zusammenfassung | Schritt 3 bietet zusätzlich Erkenntnis und Verknüpfung zu Arbeit an (Vorwissen aus 16.1). **Fehler gefunden und behoben**, siehe §3 |
| **16.4** „Ich weiß nicht, was ich möchte“ / **13.3** | „Ich komme nicht weiter“ → Auswahl → 13.3 → „über Energie“ → eigene Worte → Endpunkt (W9) mit „Deine Worte festhalten“, Erkundungsexperiment, Abschließen; Experiment „30 Minuten zeichnen am Wochenende“ gespeichert | „Zu ‚Was ich mitbringe‘ hinzufügen“ fehlt, weil „Was ich mitbringe“ noch keinen sichtbaren Ort hat (RM §10 Nr. 3) |
| **16.5** Lebenssituation Ruhestand | A3 → Ruhestand → Bereichsvorschläge mit Bezug → Werte-Frage in der Variante „Tätigkeit und Tagesstruktur“ → W1 mit Spannungen und Bereichsvorschlag Sinn | Weil die erste Spannungsfrage aus 16.1 schon beantwortet war, kam die neue Spannungsfrage 2 („… leisten sollst …“), die für den Ruhestand schlecht passt. Beide Pole gewählt; angeboten wurde Erkenntnis Typ D statt C, nach „Nicht jetzt“ kein C mehr (EL §4: ein neuer Musterkandidat je Sitzung). Möglichkeitenraum zeigt Arbeitsideen („Gespräch über Arbeitszeiten“), die zum Ruhestand nicht passen |

## 3. Gefundener und behobener Fehler

**Präzisierungen aus Pfadfragen galten als Bedürfnisse** (16.3): Die Antwort „Gedanken“ auf die Schlafpfad-Frage erschien unter „Was du brauchst“, in der Kompass-Landkarte und als Bezug „Das könnte zu ‚Gedanken‘ passen“. Behoben in `ad37896`: Als Bedürfnis oder Wert zählen nur Optionen mit entsprechender Kategorie. Test: `test/features/reflection/session_summary_test.dart`. Die endgültige APK enthält die Korrektur.

## 4. Weitere Beobachtungen (nicht behoben, zur Entscheidung)

1. „Zurück zu Heute“ am Ende einer Sitzung führt zum Ausgangsscreen (z. B. Kompass), nicht immer zu „Heute“.
2. Nach einem gespeicherten Versuch wird „Möglichkeiten anschauen“ sofort wieder angeboten.
3. Der Text der Erkenntnis Typ D wird bei vielen Angaben lang und endet mit „….“.“ (Zeichenfolge aus Zitat und Punkt).
4. Nach einer Sitzung nur mit Hilfeführung steht „Du hast einen ersten Überblick erstellt.“, obwohl kein Bereich betrachtet wurde.
5. Ideen werden nicht nach Lebenssituation gefiltert (16.5).
6. Neue Spannungs-Pole erhalten über die Schlüsselwort-Regeln teils automatisch Querverbindungen (z. B. „Erholung“ → Freizeit), die eine Erkenntnis D vor C stellen.

## 5. Sprache und Kennzeichnung

- Du-Form durchgehend; keine Fachbegriffe „Ressource“ oder „Perspektive“ in Oberflächentexten. Im Katalog kommt nur das Alltagswort „Zukunftsperspektive“ (Recherche) vor.
- Alle neu geschriebenen Oberflächentexte haben Sätze unter 20 Wörtern. Längere Sätze stehen noch in den bisherigen Wege-Texten (`lib/features/paths/paths_state.dart`, 16 Sätze, teils im Imperativ). Sie wurden nicht umgeschrieben, weil es psychologisch relevante Inhalte sind (offener Punkt).
- Test-Hinweis „Test-Version: Inhalte vorläufig, keine psychologische Beratung.“ steht auf Willkommen, Heute und Profil. Der Hilfezugang ist auf allen Hauptscreens, im Willkommen und in jeder Reflexion erreichbar.

---

## Nachtrag 2026-12-01: Build 1.0.0+4

APK: `mein-lebensplan_1.0.0+4_Nutzertest_2026-12-01_30a907d.apk`. Screenshots unter `docs/test/screenshots/build4/`.

| Prüfung | Ergebnis |
|---|---|
| Update über Build 3 (gleiche Paket-ID, gleicher Schlüssel) | ok, `versionCode` 3 → 4, Sitzung und Lebenssituation erhalten |
| „Was ich mitbringe“ im Kompass | sichtbar; Ergänzen mit Gruppe und Löschen funktionieren |
| Beispiel 16.4 / Hilfeführung 13.3 | Endpunkt mit „Als Interesse zu ‚Was ich mitbringe‘ hinzufügen“; Versuch festgehalten, danach zurück am Endpunkt; Eintrag erscheint im Kompass |
| „Zurück zu Heute“ | führt auch nach einem Start im Kompass zu „Heute“ |
| Ruhestand | Möglichkeitenraum zeigt die Ruhestand-Ideen zuerst, keine Jobwechsel-Ideen |
| Nach festgehaltenem Versuch | im selben Faden keine erneute Option „Möglichkeiten anschauen“ |
| Hilfeführung 13.2 | Antwort erscheint als Antwort auf die Situationsfrage („Du hast geschrieben: …“) |
| Neu gefunden und behoben | „Andere Richtung wählen“ zeigte Perspektivnamen wie „Ressourcen & Möglichkeiten“; jetzt Alltagsformulierungen („Was dir schon geholfen hat“) |
