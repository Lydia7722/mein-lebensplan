# Bestandsaufnahme: Reflexionsmodell des Lebenskompasses

**Stand:** 2026-11-22 · **Art:** Analyse (Arbeitsergebnis, keine Entscheidung)
**Gegenstand:** [`lebenskompass_methodik_recherche.txt`](./lebenskompass_methodik_recherche.txt) (im Folgenden „TXT“; unverändertes Original: [`lebenskompass_methodik_recherche_original.txt`](./lebenskompass_methodik_recherche_original.txt)) im Abgleich mit [`MASTER_SPEC.md`](../../MASTER_SPEC.md) v1.1, [`PSYCHOLOGICAL_FOUNDATION.md`](../../PSYCHOLOGICAL_FOUNDATION.md) v0.2 und [`DECISIONS.md`](../../DECISIONS.md).

Bewertungsmaßstab: Es zählt nicht nur, *ob* ein Inhalt vorhanden ist, sondern ob er **konkret genug für eine spätere Umsetzung** ist. Das heißt: Ist eindeutig, wann er gezeigt wird, was der Nutzer tun kann und was danach passiert?

---

## 1. Gesamtbild

Die TXT ist ein **sehr umfangreicher, inhaltlich hochwertiger Inhaltskatalog.** Sie deckt alle 10 Lebensbereiche × 7 Perspektiven mit Kernfragen und Antwortoptionen ab, ordnet die wissenschaftlichen Grundlagen ehrlich ein und enthält bereits Erkenntnis-, UX- und Schutzprinzipien.

Was ihr fehlt, ist die **Steuerung**: Die TXT beschreibt, *welche* Fragen es gibt, aber kaum, *wann welche* Frage für *wen* sinnvoll ist. Die vorhandenen Pfade (TXT §13) sind feste Abfolgen; der „Standardpfad“ (§13.2) ist eine starre Fünf-Schritt-Reihenfolge. Das widerspricht der Projektfestlegung, dass die Perspektiven keine Checkliste und keine feste Reihenfolge sind.

---

## 2. Reifegrad je Baustein

Legende: **●** vollständig und umsetzungsreif · **◐** vorhanden, aber unvollständig oder nicht konkret genug · **○** fehlt

| Baustein | TXT | Reifegrad | Befund |
|---|---|---|---|
| Wissenschaftliche Einordnung (OECD, WHOQOL, Ryff, SDT, Schwartz) | §1 | ● | Gute Trennung nach Evidenzarten. Abweichung zur Ryff-Einordnung siehe 4.3. |
| Definition der 7 Perspektiven (Zweck, Fragen, Ton, Antwortlogik) | §2.2 | ● | Umsetzungsreif als Inhaltsrichtlinie. |
| Antwortlogik (drei Zugänge, Mehrfachauswahl, Überspringen) | §2.3, §15.2 | ● | Deckt sich mit `MASTER_SPEC.md` §6.6. |
| Unterthemen je Bereich | §3.1–12.1 | ● | Alle 10 Bereiche, je ca. 10 Unterthemen. |
| Kernfragen je Bereich × Perspektive | §3–12 | ● | Alle 70 Felder, je 3–4 Fragen. |
| Antwortoptionen je Bereich × Perspektive | §3–12 | ● | Alle 70 Felder, je 9–14 Optionen inkl. „Etwas anderes“. **Aber:** Optionen tragen keine Metadaten (welche Bedürfnis-/Wertekategorie, Belastung, Querverbindung). Ohne diese ist keine regelbasierte Steuerung in Free möglich. |
| Vertiefungspfade | §3–12 | ◐ | **Nur 12 Pfade in 3 von 10 Bereichen** (Arbeit 5, Finanzen 5, Gesundheit 2). Bereiche 4–10 haben keine. Für „Spannungen“ und „Wünsche & Richtung“ gibt es nirgends Vertiefungen. |
| Querverbindungen je Bereich | §3.7–12.7 | ◐ | In allen 10 Bereichen als Liste vorhanden (sehr wertvoll). Es fehlen Regeln, **wann** eine Verbindung angesprochen wird und wie die Rückfrage lautet. |
| Mögliche nächste Schritte je Bereich | §3.8–12.8 | ◐ | In allen 10 Bereichen vorhanden. Es fehlen Übergangslogik, Alternativenbildung, Experiment-Format und Auswertung. |
| Sicherheitslogik je Bereich | §5.2, §6.2, §16.2 | ◐ | Explizit nur in Gesundheit und Partnerschaft. Es fehlen u. a. finanzielle Notlage (nur indirekt), Gewalt oder Überlastung in Familie/Pflege, Wohnungsnot/Unsicherheit im Wohnumfeld, Trauer/Verlust (Sinn), starke Selbstabwertung (Entwicklung). |
| Orientierungspfade (Anliegen) | §13 | ◐ | Sieben Anliegen sind gut gewählt. Sie sind aber linear und ohne Verzweigung, ohne Abbruch- und Übergangsregeln. |
| Dynamische Nutzerführung | – | ○ | Fehlt vollständig (Kernauftrag dieser Ausarbeitung). |
| Erkenntnisarten und Formulierungsregeln | §14.1–14.2 | ● | Gut und konsistent mit `MASTER_SPEC.md` §6.3. |
| Erkenntnisbildung (wann, auf welcher Grundlage, wie viele) | – | ○ | Kriterien für Evidenz, Zeitpunkt, Zusammenführung und Wiederaufgreifen fehlen. |
| Nutzerkontrolle über Erkenntnisse | §14.3 | ◐ | Reicher als die Spec (u. a. „als privat markieren“, „später erneut prüfen“, „Kontext hinzufügen“). Abgleich mit dem Statusmodell der Spec nötig (siehe 4.5). |
| Möglichkeitenentwicklung | §13.5, §13.8, §x.8 | ◐ | Bausteine vorhanden (reversibler Schritt, „Erfolg unabhängig vom Ergebnis“), aber kein Gesamtablauf. |
| Bereichsübergreifende Lebenssituationen (Elternschaft, Pflege, Trennung, Trauer, Ruhestand, Neuorientierung) | verstreut | ◐ | Tauchen als einzelne Optionen auf (z. B. Pflege in 3.2, Trennung in 6.2, Ruhestand in 3.2, Verlust in 11.x). Trauer fehlt weitgehend. Es gibt keine übergreifende Behandlung. |
| Übergreifende persönliche Merkmale (Interessen, Stärken, Fähigkeiten, Selbstbild) | verstreut | ◐ | Verteilt auf die Ressourcen-Listen der Bereiche und Bereich 8. Es gibt keinen bereichsübergreifenden Ort. |
| Gemeinschaft und Engagement | verstreut | ● | Als Optionen in Familie (7.x), Freizeit (9.x), Sinn (11.x) vorhanden; passt zur Festlegung „übergreifend statt eigener Bereich“. Fehlt nur eine Kennzeichnung als Querschnittsthema. |
| UX-, Sprach- und Datenschutzprinzipien | §15–16 | ● | Konsistent mit Spec und Architektur. |
| Prototyp-Kernfragen | §17 | ● | Gute Kurzfassung; als Fallback für Free nutzbar. |
| Offene Validierungsfragen | §18 | ● | Gute Liste. Teilweise inzwischen entschieden (siehe 5). |

---

## 3. Was bereits gut ausgearbeitet ist

- **Inhaltliche Breite und Tiefe** des Fragen- und Optionskatalogs (ca. 280 Kernfragen, ca. 800 Antwortoptionen).
- **Saubere sprachliche Trennung von Bedürfnissen und Werten** in den Optionen: Bedürfnisse sind fast durchgängig als Mangel/Wunsch formuliert („Mehr Ruhe und klare Grenzen“), Werte als Prinzip („Ruhe und Ausgeglichenheit“). Das erfüllt die Regel aus `PSYCHOLOGICAL_FOUNDATION.md` §3.4, dass gleiche Begriffe in verschiedenen Perspektiven etwas anderes bedeuten müssen.
- **„Erst einmal beobachten“** als gültige Richtung in jedem Bereich. Das setzt das Prinzip „nicht jede Reflexion muss in Handlung münden“ bereits um.
- **Ressourcenorientierung** in jedem Bereich und Formulierungen gegen Scham (z. B. Finanzen 4.3).
- **Querverbindungen** in jedem Bereich, die ideale Grundlage für die Verknüpfungslogik.
- **Ehrliche Einordnung** am Ende (§19): Die Quellen validieren nicht das Modell selbst.

---

## 4. Widersprüche und Abweichungen

### 4.1 Bezeichnungen (behoben in der Arbeitsfassung)

| Stelle | TXT | Festlegung | Status |
|---|---|---|---|
| §1.2, §5, §13.3 | „Gesundheit & Körper“ | „Gesundheit & Wohlbefinden“ (2026-11-22) | in der Arbeitsfassung angepasst |
| §2.2, §5.3, §9.8, §12.2 | Schreibfehler | – | in der Arbeitsfassung korrigiert |

### 4.2 Feste Reihenfolge

- TXT §13.2 „Standardpfad: Situation → Erleben → Bedürfnis/Wert → Ressource → nächster Schritt“ ist eine feste Abfolge. Festlegung: Die Perspektiven haben **keine starre Reihenfolge** (`MASTER_SPEC.md` §6.2).
- **Auflösung (Vorschlag):** Der Standardpfad bleibt als **Rückfallreihenfolge** erhalten. Sie greift nur, wenn keine andere Regel der Nutzerführung einen besseren nächsten Schritt ergibt (`NUTZERFUEHRUNG.md` §10, Regel R12).

### 4.3 Evidenzeinstufung Ryff

- TXT §1.3 stuft Ryffs sechs Dimensionen als „empirisch gut gestützt … in Forschung und Skalen etabliert“ ein.
- `PSYCHOLOGICAL_FOUNDATION.md` §2.2 hält fest: Das Modell ist breit genutzt, die **Trennbarkeit der sechs Dimensionen ist jedoch umstritten** (Springer & Hauser, 2006).
- **Auflösung:** Es gilt die vorsichtigere Einstufung der Foundation (ranghöher). Für die Produktnutzung (Ryff als Prüfraster, nicht als Messung) ergibt sich kein Unterschied.

### 4.4 Skalen und Häufigkeitsfragen im Erleben

- TXT §2.2 sieht für „Erleben“ auch eine **Skala** vor („Wie belastend ist dieser Bereich?“). TXT §3.2 fragt: „Wie oft fühlst du dich in den letzten zwei Wochen von der Arbeit erschöpft?“
- Spannung zu: kein Score, keine Diagnose (`MASTER_SPEC.md` §4, §37). Häufigkeitsfragen über „die letzten zwei Wochen“ ähneln klinischen Screening-Instrumenten.
- **Offene Entscheidung:** ob Selbsteinschätzungsskalen als Eingabe zulässig sind (z. B. nur als Hilfe beim Benennen, nie als Wert, Verlauf oder Vergleich). Bis dahin gilt: keine Skalenwerte speichern oder anzeigen; Häufigkeitsformulierungen nach Screening-Muster fachlich prüfen lassen.

### 4.5 Erkenntnis-Status

- Spec: vorgeschlagen / bestätigt / verändert / verworfen.
- TXT §14.3: bestätigen, präzisieren, umformulieren, verwerfen, als privat markieren, später erneut prüfen, Kontext hinzufügen, löschen.
- **Auflösung (Vorschlag):** Präzisieren und Umformulieren sind Formen von „verändert“. „Später erneut prüfen“ wird zum zusätzlichen Status **„zurückgestellt“**. Kontext hinzufügen und Löschen sind Aktionen, kein Status. **Offen:** was „als privat markieren“ bedeutet (in Free ist ohnehin alles lokal; in Plus z. B. „nie an die KI übergeben, nie synchronisieren“?). Siehe `ERKENNTNISLOGIK.md` §6.

### 4.6 Überschneidung Persönliche Entwicklung / Sinn

- TXT §10.1 (Entwicklung) enthält „Identität, Lebensphase und Wandel“ und „Ziele, Prioritäten und persönliche Richtung“.
- TXT §11.1 (Sinn) enthält „Werte, Überzeugungen und Haltung“, „Identität, Zugehörigkeit und Weltbild“, „Zukunft, Ziele und Lebensentwurf“.
- Festlegung: Entwicklung = Lernen, Wachstum, Entfaltung, Kompetenzen, Selbstbild/Identität, persönliche Veränderung. Sinn = Bedeutung, Orientierung, Werte, Beitrag, wofür Zeit und Energie.
- **Auflösung (Vorschlag)** in `REFLEXIONSMODELL.md` §2.3. Die TXT-Inhalte bleiben unverändert und werden nur zugeordnet.

### 4.7 Weitere kleinere Abweichungen

- TXT §1.1 nennt „Sinn & innere Ausrichtung“ in einer Reihe mit Perspektiven. Es ist ein Lebensbereich, keine Perspektive. Inhaltlich unschädlich.
- TXT §17, Frage 1 „Wie geht es dir derzeit insgesamt?“ ist eine globale Lebensbewertung (OECD). Die Spec kennt sie als Einstieg nicht. **Vorschlag:** als optionale Einstiegsfrage im offenen Einstieg, ohne Skalenwert (siehe 4.4).
- TXT §13.1 „Schnellstart: zwei bis vier Fragen“ ist mit der Tiefenleitplanke (eine Ausgangsfrage + zwei bis drei Vertiefungen) vereinbar.

---

## 5. Methodische Entscheidungen: Stand

| Frage | Stand |
|---|---|
| Zehn Lebensbereiche, Gemeinschaft/Engagement übergreifend | **entschieden** (2026-11-22) |
| Bereich 3 „Gesundheit & Wohlbefinden“ | **entschieden** |
| Abgrenzung Entwicklung / Sinn | **entschieden**; Zuordnung der TXT-Unterthemen: Vorschlag in `REFLEXIONSMODELL.md` |
| Lebenssituationen bereichsübergreifend (Elternschaft, Pflege, Trennung, Trauer, Ruhestand, berufliche Neuorientierung) | **entschieden** (Auftrag 2026-11-22); Ausgestaltung: Vorschlag in `REFLEXIONSMODELL.md` §4 |
| Zwei Einstiege, Tiefenleitplanke | **entschieden** |
| Regeln für Free-Erkenntnisse | **entschieden** |
| SDT/Schwartz als Theorie, Alltagssprache im UI | **entschieden** |
| Dynamische Nutzerführung | **Vorschlag** in `NUTZERFUEHRUNG.md` (Freigabe offen) |
| Antwort-Metadaten als Grundlage regelbasierter Führung in Free | **Vorschlag** in `REFLEXIONSMODELL.md` §5 |
| Erkenntnisbildung (Schwellen, Zeitpunkt, Anzahl) | **Vorschlag** in `ERKENNTNISLOGIK.md` |
| Möglichkeitenentwicklung | **Vorschlag** in `MOEGLICHKEITEN.md` |
| Status „zurückgestellt“, Bedeutung von „privat“ | **offen** |
| Selbsteinschätzungsskalen im Erleben | **offen** |
| Weitere Bereiche/Themen aus TXT §18 (Bildung, Politik, Kultur, Digitalität, Sexualität, Migration) | **offen** (Engagement und Pflege sind entschieden) |
| Ergänzte Vertiefungspfade und Sicherheitslogik | **Vorschlag**, fachliche Prüfung erforderlich |

---

## 6. Konkretheit für die Umsetzung (vor dieser Ausarbeitung)

| Teil | Umsetzungsreif? | Fehlte |
|---|---|---|
| Fragen und Optionen | ja (Inhalte) | Metadaten pro Option, Kennung pro Frage |
| Vertiefung | nein | Pfade für 7 Bereiche; Auslöser; Abbruchregeln |
| Steuerung | nein | gesamte Entscheidungslogik |
| Erkenntnisse | teilweise | Bildungsregeln, Schwellen, Zeitpunkte |
| Möglichkeiten | teilweise | Ablauf, Experiment-Format, Auswertung |
| Schutz | teilweise | Regeln für 8 Bereiche, Lebenssituationen, Signal-Optionen |

Die folgenden Dokumente schließen diese Lücken als **Vorschlag**. Was entschieden, was vorgeschlagen und was offen ist, ist dort jeweils gekennzeichnet.
