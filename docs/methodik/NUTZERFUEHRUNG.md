# Dynamische Nutzerführung des Lebenskompasses

**Stand:** 2026-11-22 · **Status:** Entwurf, **Vorschlag [V]** zur Freigabe. Festlegungen des Product Owners sind mit **[F]** markiert, offene Punkte mit **[O]**, fachlich zu prüfende Inhalte mit **[FP]**.
**Grundlagen:** [`REFLEXIONSMODELL.md`](./REFLEXIONSMODELL.md) (Struktur, Metadaten, Vertiefungspfade, Schutzlogik), [`lebenskompass_methodik_recherche.txt`](./lebenskompass_methodik_recherche.txt) (Inhaltskatalog, TXT), [`MASTER_SPEC.md`](../../MASTER_SPEC.md) §5–6, [`PSYCHOLOGICAL_FOUNDATION.md`](../../PSYCHOLOGICAL_FOUNDATION.md).
**Anschlussdokumente:** [`ERKENNTNISLOGIK.md`](./ERKENNTNISLOGIK.md), [`MOEGLICHKEITEN.md`](./MOEGLICHKEITEN.md).

---

## 1. Grundidee

Die drei Ebenen des Reflexionsmodells beschreiben, **was** verfügbar ist. Die Nutzerführung entscheidet, **was für diesen Menschen in diesem Moment der sinnvollste nächste Schritt ist.**

Dazu führt die App einen **Gesprächsstand** (§2): Was wurde bereits gesagt, was fehlt noch, welche Signale gibt es? Aus diesem Stand wählt sie eine von **sechs Bewegungen** (§3) nach einer festen, nachvollziehbaren **Entscheidungsreihenfolge** (§5).

Ziel ist, dass sich der Nutzer **verstanden** fühlt. Das gelingt, wenn die App
- nicht nach etwas fragt, das schon gesagt wurde,
- aufgreift, was der Nutzer gesagt hat (in seinen Worten oder den gewählten Optionen),
- erkennt, wann genug gefragt ist,
- ihm die Richtung überlässt, wenn mehrere Wege sinnvoll sind.

**Leitsätze:**
1. **Eine gute Erkenntnis ist wichtiger als viele Fragen** [F].
2. **Die Perspektiven sind Zugänge, keine Checkliste** [F]. Das Ziel ist der Verständniskern (`REFLEXIONSMODELL.md` §3.2), nicht Vollständigkeit.
3. **Der Nutzer hat immer Vorrang:** Überspringen, Pausieren, Richtung wechseln, Beenden sind jederzeit möglich [F].
4. **Schutz vor Tiefe:** Bei Belastung wird nicht tiefer ins Problem gefragt, sondern geöffnet, gestärkt oder abgeschlossen.
5. **Dieselbe Logik für Free und Plus.** In Free entsteht der Gesprächsstand aus gewählten Optionen und deren Metadaten. In Plus kann die KI zusätzlich Freitexte in denselben Stand übersetzen, aber die Regeln nicht aushebeln (§9).

---

## 2. Der Gesprächsstand

Der Gesprächsstand ist das „Gedächtnis“ einer Reflexion. Er wird lokal geführt (Free) und enthält **nur ausdrücklich gegebene Informationen.**

| Element | Inhalt | Dauer |
|---|---|---|
| **Anliegen** | eines der Anliegen aus §4.3 oder „unbekannt“ | Sitzung |
| **Faden** | das aktuelle Thema: Lebensbereich, Ausgangsfrage, aktuelle Perspektive, Anzahl Vertiefungen, letzte Bewegung | Sitzung |
| **Wissensstand** | pro Bereich × Perspektive: `leer` / `offen gelassen` („weiß ich noch nicht“) / `benannt` / `vertieft`, mit den gewählten Antworten und deren Metadaten | dauerhaft (lokal), datiert |
| **Signale** | Belastungsfolge (aufeinanderfolgende Antworten mit `belastung`), Unklarheitsfolge (`unklar`, „weiß nicht“), Überspringfolge, Schutzstufe, zuletzt gewählte Richtung, aktive Lebenssituationen | Sitzung (Lebenssituationen dauerhaft) |
| **Verlauf** | bereits gestellte Fragen, angebotene und abgelehnte Verknüpfungen, angebotene Erkenntnisse | Sitzung; abgelehnte Angebote dauerhaft |
| **Erkenntniskandidaten** | mögliche Muster, Spannungen, Zusammenhänge (`ERKENNTNISLOGIK.md`) | bis angeboten oder verworfen |
| **Sitzungsbilanz** | abgeschlossene Fäden in dieser Sitzung | Sitzung |

Grundsätze:
- **Nicht doppelt fragen:** Ist ein Feld `benannt`, wird es nicht erneut erfragt, sondern aufgegriffen („Du hattest *Zeit für Familie* genannt …“). Ausnahme: Der Nutzer will es ändern, oder die Angabe ist älter als die Aktualitätsgrenze [O] und wird als Frage „Gilt das noch?“ geprüft.
- **„Offen gelassen“ ist ein gültiger Zustand,** kein Mangel. Ein offen gelassenes Feld wird in derselben Sitzung nicht erneut erfragt.
- **Situation ist nicht Erleben:** Felder werden nur aus der passenden Perspektive befüllt (`REFLEXIONSMODELL.md` §3.1).

---

## 3. Die sechs Reflexionsbewegungen

| Bewegung | Was sie tut | Sinnvoll, wenn … | Nicht, wenn … | Formulierungsbeispiele |
|---|---|---|---|---|
| **1 Vertiefen** | eine relevante Aussage genauer verstehen | die letzte Antwort ergiebig ist (Vertiefungspfad vorhanden, Ambivalenz, Spannung, konkrete Richtung) und das Fadenbudget nicht erschöpft ist | Belastungsfolge, Grübelgefahr, Budget erschöpft, Thema sensibel und bereits eine Stufe vertieft | „Was genau erschöpft dich am meisten?“ (TXT 3.3) |
| **2 Erweitern** | eine andere Perspektive auf dieselbe Situation öffnen | der Verständniskern unvollständig ist oder eine Perspektive fehlt, die zum Anliegen passt | die Perspektive schon benannt oder offen gelassen wurde | „Und wie geht es dir damit?“ · „Was würdest du hier brauchen?“ |
| **3 Verknüpfen** | einen möglichen Zusammenhang mit einem anderen Bereich ansprechen | eine Antwort eine Querverbindung trägt oder dasselbe Bedürfnis/derselbe Wert in einem anderen Bereich bereits genannt wurde | die Verknüpfung in dieser Sitzung abgelehnt wurde; bereits eine Verknüpfung im Faden | „Du hast *Zeit für Familie* genannt. Möchtest du kurz schauen, wie das mit deiner Arbeit zusammenhängt?“ |
| **4 Perspektivwechsel** | eine andere Sichtweise oder Deutung ermöglichen | der Nutzer feststeckt (Unklarheit, Wiederholung), negativ kreist oder eine Spannung festgefahren wirkt | der Nutzer gerade produktiv vertieft | „Was würde eine Freundin, die dich gut kennt, dazu sagen?“ · „Wie wirst du in einem Jahr darauf schauen?“ · „Gibt es Momente, in denen es anders ist?“ |
| **5 Möglichkeiten öffnen** | Alternativen, Wege und kleine Versuche sichtbar machen | Bereitschaft vorliegt (§5.4) | Belastungsfolge, Schutzmodus, Trauer (außer auf Wunsch), Kern unvollständig | „Möchtest du schauen, welche Möglichkeiten es gäbe, ganz ohne dich festzulegen?“ |
| **6 Abschließen / Pausieren** | Erkanntes zusammenfassen und Raum lassen | Budget erreicht, Erkenntnis entstanden, Müdigkeitssignale, Nutzerwunsch | – (immer erlaubt) | „Für heute hast du schon einiges sichtbar gemacht. Möchtest du etwas davon festhalten?“ |

Die Bewegungen können in jeder Reihenfolge auftreten und sich wiederholen. Ein typischer Faden sieht z. B. so aus:

> Ausgangsfrage → Vertiefen → Erweitern → (Erkenntnis anbieten) → Möglichkeiten öffnen *oder* Abschließen.

Es ist aber auch möglich:

> Ausgangsfrage → Erweitern → Verknüpfen → Perspektivwechsel → Abschließen.

---

## 4. Einstieg und Anliegenserkennung

### 4.1 Zwei gleichwertige Einstiege [F]

**Offener Einstieg:** „Was beschäftigt dich gerade?“
**Direkter Einstieg:** „Welchen Bereich deines Lebens möchtest du näher betrachten?“

Beide Einstiege führen in **denselben Gesprächsstand** und gehen ineinander über:
- Aus dem offenen Einstieg entsteht ein Bereich (§4.2).
- Aus dem direkten Einstieg kann ein Anliegen entstehen („Worum geht es dir in diesem Bereich gerade am ehesten?“, §4.3).

### 4.2 Offener Einstieg in Free (ohne KI) [V]

Free interpretiert keine Freitexte. Der offene Einstieg arbeitet deshalb mit **drei gleichwertigen Zugängen** (`MASTER_SPEC.md` §6.6):

1. **Anliegen wählen** (§4.3), z. B. „Ich bin überfordert“, „Ich stehe an einem Wendepunkt“, „Ich möchte mich besser kennenlernen“.
2. **Frei beschreiben** – anschließend eine **Selbstzuordnung** in einem Schritt, freiwillig: „Wozu passt das am ehesten?“ mit Lebensbereichen und Anliegen als Auswahl, plus „Weiß ich nicht“. Der Freitext bleibt in den eigenen Worten gespeichert und wird später wörtlich aufgegriffen, aber **nicht ausgewertet.**
3. **„Ich weiß es noch nicht“** → Hilfefluss §8.1.

Optional davor (TXT §17, Frage 1): „Wie geht es dir derzeit insgesamt?“ als Auswahl von Gefühlswörtern, **ohne** Skalenwert (`BESTANDSAUFNAHME.md` §4.4).

### 4.3 Anliegen

Die Anliegen bauen auf den Orientierungspfaden der TXT (§13) auf. Sie bestimmen **Präferenzen**, keine feste Abfolge.

| Anliegen | TXT | Bevorzugte Startperspektive | Bevorzugte Bewegungen | Ziel der Reflexion |
|---|---|---|---|---|
| **A1 Orientierung** („Ich weiß nicht, was mich beschäftigt“) | 13.3 | Erleben oder Bereichsauswahl „Was fühlt sich am unruhigsten an?“ | Erweitern, Perspektivwechsel | ein Thema finden; oft schon genug |
| **A2 Belastung** („Ich bin überfordert“) | 13.4 | Situation („Was belastet am meisten?“) | Erweitern zu Bedürfnissen und Ressourcen; **kaum Vertiefen ins Problem** | Entlastung, kleinster Schritt oder Abschluss |
| **A3 Wendepunkt / Entscheidung** | 13.5 | Situation („Was verändert sich oder steht an?“) | Werte, Spannungen, Möglichkeiten | Klarheit über Kriterien, reversibler Schritt |
| **A4 Selbstkenntnis** („Ich möchte mich besser kennenlernen“) | 13.6 | Erleben (Energiequellen/-räuber) | Werte, Bedürfnisse, Verknüpfen | Erkenntnis über Bedürfnisse und Werte |
| **A5 Zusammenhänge verstehen** | 13.7 | Spannungen & Zusammenhänge (zwei Bereiche) | Verknüpfen, Perspektivwechsel | ein bestätigter Zusammenhang |
| **A6 Veränderung** („Ich möchte handeln, aber weiß nicht wie“) | 13.8 | Wünsche & Richtung | kurz Bedürfnisse/Ressourcen, dann Möglichkeiten | Experiment |
| **A7 Möglichkeiten entdecken** („Ich möchte sehen, was möglich ist“) | – [V] | Wünsche & Richtung oder Ressourcen | Möglichkeiten öffnen, Erweitern | Möglichkeitsraum |
| **A8 Rückblick** („Ich möchte auf etwas zurückschauen“) | – [V] | Erkenntnisse, Experimente | Integrieren (Auswertung) | Erkenntnis aktualisieren |
| **unbekannt** | – | Bereichsauswahl oder Hilfefluss §8.1 | – | – |

### 4.4 Auswahl des Lebensbereichs

- **Direkter Einstieg:** Der Nutzer wählt. Bei mehreren Bereichen beginnt die App mit dem zuerst gewählten und merkt sich die anderen als mögliche Verknüpfung.
- **Offener Einstieg:** aus der Selbstzuordnung (Free) oder vorgeschlagen und bestätigt (Plus, §9).
- **Lebenssituation angegeben:** Die betroffenen Bereiche (`REFLEXIONSMODELL.md` §4) werden vorgeschlagen, nicht vorausgewählt.
- **Bereich unklar:** „Welcher Bereich fühlt sich am unruhigsten an?“ (TXT 13.3) – mit „Ich weiß es noch nicht“ → Einstieg über ein Gefühl, ein Ereignis oder eine Alltagsbeobachtung (TXT 13.3).

---

## 5. Entscheidungslogik für den nächsten Schritt

### 5.1 Entscheidungsreihenfolge

Nach jeder Antwort prüft die App die folgenden Regeln **in dieser Reihenfolge.** Die erste zutreffende Regel bestimmt die Bewegung. Liegen zwei Bewegungen nahezu gleichauf, **bietet die App die Wahl an** (§5.6).

| Regel | Prüfung | Ergebnis |
|---|---|---|
| **R0 Schutz** | Schutzstufe `schutzsignal`? | **Schutzmodus** (`REFLEXIONSMODELL.md` §8): Reflexion pausiert, Hilfehinweise, Angebot zu beenden. Bei `sensibel`: behutsamer Modus (Vertiefung max. eine Stufe, Ressourcen zuerst, Hilfehinweis sichtbar). |
| **R1 Nutzerwunsch** | hat der Nutzer ausdrücklich gewählt (überspringen, andere Perspektive, anderer Bereich, Möglichkeiten, Pause, Ende)? | Wunsch ausführen |
| **R2 Abschluss angezeigt** | eine der Bedingungen aus §5.3 erfüllt? | **Abschließen anbieten** (der Nutzer kann weitermachen) |
| **R3 Grübelschutz** | Belastungsfolge ≥ 2, dieselbe Spannung schon vertieft, Unklarheitsfolge ≥ 2? | **kein Vertiefen ins Problem;** stattdessen Perspektivwechsel (Selbstdistanz, Ausnahmen, Ressourcen) oder Abschluss |
| **R4 Erste Vertiefung** | letzte Antwort ergiebig, Kern noch unvollständig, noch keine Vertiefung im Faden? | **Vertiefen** (genau eine Stufe) |
| **R5 Kernlücke** | Verständniskern (Lage/Resonanz + Bedarf/Bedeutung) unvollständig? | **Erweitern** zur fehlenden Hälfte (§5.2) |
| **R6 Vertiefen** | letzte Antwort ergiebig, Fadenbudget nicht erschöpft (§6)? | **Vertiefen** |
| **R7 Verknüpfen** | Querverbindung in einer Antwort des Fadens oder gleiches Bedürfnis/gleicher Wert in einem anderen Bereich bekannt; nicht abgelehnt; noch keine Verknüpfung in diesem Faden? | **Verknüpfen anbieten** (als Frage) |
| **R8 Erkenntnis anbieten** | Erkenntniskandidat erfüllt die Kriterien (`ERKENNTNISLOGIK.md` §4) und ein natürlicher Endpunkt ist erreicht? | **Erkenntnis anbieten,** danach weiter mit R9/R2 |
| **R9 Möglichkeiten** | Bereitschaft (§5.4)? | **Möglichkeiten öffnen anbieten** |
| **R10 Perspektivwechsel** | letzte Antwort „weiß nicht“, Wiederholung oder festgefahrene Spannung? | **Perspektivwechsel** |
| **R11 Erweitern (Standard)** | noch eine passende, unbenannte Perspektive vorhanden? | **Erweitern** zur nächsten Perspektive nach §5.2 |
| **R12 Wahl anbieten** | sonst | 2–3 Richtungen zur Wahl, immer inklusive „Für heute abschließen“ |

### 5.2 Auswahl der nächsten Perspektive beim Erweitern

1. **Kernlücke zuerst:**
   - Fehlt *Lage/Resonanz*: zuerst Situation. Bei Anliegen A1/A4 oder wenn die Situation schon klar ist: Erleben.
   - Fehlt *Bedarf/Bedeutung*: Bedürfnisse (Standard). Bei A3, A4 oder Bereich Sinn: Werte & Motive.
2. **Dann natürliche Übergänge** der zuletzt genutzten Perspektive (`REFLEXIONSMODELL.md` §3), gefiltert nach Anliegen (§4.3).
3. **Belastung vorhanden:** Ressourcen vor Spannungen.
4. **Nie** eine Perspektive, die im Faden schon `benannt` oder `offen gelassen` ist.
5. **Rückfallreihenfolge**, wenn nichts davon greift: Situation → Erleben → Bedürfnisse/Werte → Ressourcen → Wünsche & Richtung (TXT §13.2, `BESTANDSAUFNAHME.md` §4.2).

### 5.3 Wann Abschließen angeboten wird

Abschließen wird angeboten (nicht erzwungen), wenn mindestens eins zutrifft:
- Das **Fadenbudget** ist erreicht (§6), und keine Regel R7–R9 liefert einen klaren Mehrwert.
- Eine **Erkenntnis** wurde gerade festgehalten.
- Ein **Experiment** wurde gerade geplant.
- **Müdigkeitssignale:** zwei Mal hintereinander „weiß ich nicht“ oder überspringen.
- **Belastungsfolge** ≥ 3 trotz Perspektivwechsel.
- **Zwei Fäden** wurden in dieser Sitzung abgeschlossen [V].
- Der Nutzer sagt, dass es genug ist (§8.7).

### 5.4 Bereitschaft für Möglichkeiten

Möglichkeiten werden **angeboten,** wenn alle Bedingungen erfüllt sind:
- Der Verständniskern des Fadens ist vollständig, **oder** der Nutzer kam mit Anliegen A6/A7.
- Es gibt ein Veränderungssignal: Richtung `veraendern` gewählt, Anliegen A3/A6/A7, oder eine Erkenntnis wurde bestätigt und der Nutzer wählt „Was könnte ich damit tun?“.
- Kein Schutzmodus, keine aktuelle Belastungsfolge ≥ 2.
- Keine aktive Lebenssituation Trauer – außer der Nutzer wünscht es ausdrücklich.

**Nicht bereit** ist, wer Richtung `beobachten` oder `stabilisieren` wählt. Dann wird das gewürdigt: „Erst einmal beobachten ist ein guter Schritt.“ Die App bietet Abschluss oder ein **Beobachtungsexperiment** an (z. B. TXT 3.8 „Eine Woche lang Energiequellen notieren“), keine Veränderungsschritte.

Wie Möglichkeiten entwickelt werden: `MOEGLICHKEITEN.md`.

### 5.5 Wann eine Verknüpfung angesprochen wird

- **Auslöser:** Eine Option mit `querverbindung` wurde gewählt (z. B. TXT 3.7 „Arbeit nimmt zu viel Zeit für Familie“), **oder** dasselbe Bedürfnis bzw. derselbe Wert ist in mindestens zwei Bereichen `benannt`.
- **Form:** immer als **Frage,** nie als Feststellung: „Siehst du hier einen Zusammenhang?“ Antworten: *ja, anschauen* / *vielleicht* / *nein* / *später*.
- **Bei „nein“:** Die Verknüpfung wird dauerhaft als abgelehnt markiert und nicht erneut vorgeschlagen, solange keine neuen Antworten dazukommen.
- **Bei „ja“:** Ein neuer Faden im verknüpften Bereich beginnt, mit Verweis auf den Ausgangsfaden. Die Spannungsperspektive ist dann oft der natürliche Einstieg.
- **Begrenzung:** höchstens eine Verknüpfung pro Faden; weitere Bereiche **nur bei plausiblem Zusammenhang** [F].

### 5.6 Wahl anbieten statt entscheiden

Die App entscheidet nicht heimlich zwischen gleichwertigen Wegen. Sie zeigt sie:

> „Wir könnten genauer hinschauen, was dich erschöpft, oder schauen, was dir in solchen Phasen schon geholfen hat. Was ist dir gerade lieber?“

In Free gibt es an jeder Stelle eine sichtbare Möglichkeit, die Richtung selbst zu wählen (andere Perspektive, anderer Bereich, Pause).

### 5.7 Entscheidungsablauf als Pseudocode

```text
nach_jeder_antwort(stand, antwort):
  stand.aktualisieren(antwort)                       # Wissensstand, Signale, Kandidaten
  wenn stand.schutz == SCHUTZSIGNAL:  return SCHUTZMODUS
  wenn antwort.ist_nutzerwunsch:      return ausführen(antwort.wunsch)
  wenn abschluss_angezeigt(stand):    return ANGEBOT(ABSCHLIESSEN, weiter=optional)
  wenn grübelschutz(stand):           return wähle(PERSPEKTIVWECHSEL, RESSOURCEN, ABSCHLIESSEN)
  wenn ergiebig(antwort) und not kern(stand.faden) und stand.faden.vertiefungen == 0:
                                      return VERTIEFEN
  wenn not kern(stand.faden):         return ERWEITERN(fehlende_kernhälfte)
  wenn ergiebig(antwort) und budget_frei(stand.faden):
                                      return VERTIEFEN
  wenn verknüpfung_möglich(stand):    return ANGEBOT(VERKNÜPFEN)
  wenn erkenntnis_reif(stand):        return ANGEBOT(ERKENNTNIS)
  wenn bereit_für_möglichkeiten(stand): return ANGEBOT(MÖGLICHKEITEN)
  wenn festgefahren(stand):           return PERSPEKTIVWECHSEL
  wenn nächste_perspektive(stand):    return ERWEITERN(nächste_perspektive)
  return WAHL([2–3 Richtungen], inklusive ABSCHLIESSEN)
```

`ergiebig(antwort)` ist wahr, wenn die gewählte Option einen Vertiefungspfad (`vertiefung`), einen Spannungspol, Ambivalenz oder Richtung `veraendern` trägt, **und** der Pfad im Faden noch nicht genutzt wurde.

---

## 6. Die richtige Tiefe

**Leitplanke [F]:** eine Ausgangsfrage, danach etwa zwei bis drei gezielte Vertiefungen, sofern sie Erkenntnisgewinn versprechen. Danach wird geprüft, ob Perspektive, Zusammenhang, Möglichkeit oder Abschluss hilfreicher ist. Das ist eine **Orientierung, keine starre technische Grenze.**

Operationalisierung [V]:

| Begriff | Regel |
|---|---|
| **Faden** | beginnt mit einer Ausgangsfrage in einem Bereich; endet mit Abschluss, Wechsel des Bereichs oder Verknüpfung |
| **Fadenbudget** | **bis zu 3 Folgeschritte** nach der Ausgangsfrage, egal welcher Art (Vertiefen oder Erweitern). Danach greift R2: Abschluss *anbieten*; der Nutzer kann bewusst fortsetzen, dann beginnt ein neues Budget |
| **Vertiefungen** | innerhalb eines Budgets höchstens **2 aufeinanderfolgende Vertiefungen** derselben Aussage; Warum-Ketten höchstens **2 Stufen** |
| **sensible Themen** | höchstens **1 Vertiefung** ins Problem (R0) |
| **„Weiß ich nicht“** | zählt als Schritt; nach zwei in Folge greift R2/R3 |
| **Überspringen** | zählt nicht als Schritt; zwei in Folge sind ein Müdigkeitssignal |

So entstehen in der Regel **3–5 Interaktionen pro Faden.** Das entspricht dem „Schnellstart“ der TXT (§13.1: zwei bis vier Fragen und ein möglicher nächster Schritt).

---

## 7. Schutz vor Wiederholungen und Schleifen

| Regel | Beschreibung |
|---|---|
| **Keine Doppelfrage** | Eine Frage (Frage-ID) wird in einer Sitzung nicht zweimal gestellt; ein benanntes Feld wird aufgegriffen statt erfragt. |
| **Keine Warum-Spirale** | Höchstens zwei Warum-/Motivfragen in Folge, danach ein Wechsel ins Konkrete (Moment, Beispiel, Ressource, kleiner Schritt) (`PSYCHOLOGICAL_FOUNDATION.md` §2.6). |
| **Belastungsfolge** | Ab zwei aufeinanderfolgenden Antworten mit `belastung:hoch` (oder drei mit `spuerbar`) wird nicht weiter ins Problem vertieft (R3). |
| **Spannung nur einmal vertiefen** | Dieselbe Spannung wird pro Sitzung höchstens einmal vertieft; danach öffnen oder stehen lassen. |
| **Abgelehnte Angebote** | Abgelehnte Verknüpfungen, Erkenntnisse und Möglichkeiten werden nicht erneut angeboten, solange keine neuen Antworten dazukommen. |
| **Offen gelassen bleibt offen** | „Weiß ich noch nicht“ wird in derselben Sitzung nicht erneut erfragt; frühestens in einer späteren Sitzung als freundliche Einladung. |
| **Kein künstliches Verlängern** | Keine Frage nur, um die Sitzung fortzusetzen. Wenn keine Regel einen klaren Mehrwert ergibt, wird Abschluss angeboten (R12). |
| **Keine Sitzungsketten** | Das Ende einer Sitzung löst keine Erinnerung und keine Aufforderung aus, außer der Nutzer hat selbst eine Erinnerung aktiviert (`MASTER_SPEC.md` §36). |

---

## 8. Wenn der Nutzer nicht weiterweiß

Für jede Situation: **Ziel, Vorgehen in Free, Ergänzung in Plus, was die App nicht tut.** Alle Führungen bieten jederzeit „Für heute genug“ an.

### 8.1 „Ich weiß gar nicht, was mich beschäftigt.“

- **Ziel:** ein Thema finden – oder erkennen, dass gerade nichts drängt.
- **Free:**
  1. „Das ist völlig in Ordnung. Wir können uns langsam annähern.“
  2. Drei Zugänge zur Wahl (TXT 13.3): *mit einem Gefühl beginnen* / *mit einem aktuellen Ereignis* / *mit einer kleinen Alltagsbeobachtung*.
     - Gefühl: Auswahl von Gefühlswörtern → „Wo im Leben spürst du das gerade am meisten?“ (Bereichsauswahl)
     - Ereignis: „Was ist in letzter Zeit passiert, das dir nachgeht?“ (Freitext oder Bereichsauswahl)
     - Alltag: „Was hat dir diese Woche Kraft gegeben, was hat Kraft gekostet?“ (Energie-Scan, TXT 13.6)
  3. Ergibt sich ein Bereich, beginnt ein Faden. Sonst: „Vielleicht ist gerade einfach nichts dringend. Auch das ist eine gute Nachricht.“ → Abschluss.
- **Plus:** Die KI kann aus Freitext behutsam ein Thema vorschlagen („Klingt, als ginge es um … Stimmt das?“).
- **Nicht:** Bereiche der Reihe nach abfragen; ein Thema unterstellen.

### 8.2 „Ich kann meine Situation nicht richtig beschreiben.“

- **Ziel:** Beschreiben erleichtern, nicht Präzision erzwingen.
- **Free:**
  1. „Du musst das nicht genau beschreiben können.“
  2. Konkrete Annäherung: „Denk an einen typischen Moment in diesem Bereich. Was passiert da?“ (`PSYCHOLOGICAL_FOUNDATION.md` §2.6: konkret statt abstrakt)
  3. Satzanfänge als Hilfe: „Am meisten beschäftigt mich …“, „Es fühlt sich an, als ob …“, „Ich wünschte, …“
  4. Alternativ: die Situations-Optionen des Bereichs (TXT x.2) als Orientierung, ausdrücklich „wähle, was am nächsten kommt“.
  5. Oder Wechsel ins Erleben: „Vielleicht ist es leichter zu sagen, wie es sich anfühlt?“
- **Plus:** Die KI kann eine Umschreibung anbieten („Meinst du so etwas wie …?“), immer zur Bestätigung.
- **Nicht:** nachhaken, bis es „richtig“ beschrieben ist.

### 8.3 „Ich weiß nicht, was ich eigentlich möchte.“

- **Ziel:** sich Wünschen annähern, ohne sie erzwingen zu müssen.
- **Free:**
  1. Entlastung: „Viele Menschen wissen das nicht genau. Man findet es oft eher beim Ausprobieren als durch Nachdenken.“ (`PSYCHOLOGICAL_FOUNDATION.md` §2.9, affektive Vorhersagen)
  2. Drei Annäherungen zur Wahl:
     - **über Abgrenzung:** „Was möchtest du auf keinen Fall (mehr)?“ → „Was wäre stattdessen da?“ (`REFLEXIONSMODELL.md` §7.1)
     - **über Energie:** „Wann hast du dich zuletzt lebendig oder ganz bei dir gefühlt?“
     - **über Vorbilder:** „Gibt es jemanden, bei dem du denkst: So ähnlich hätte ich es auch gern? Was genau daran?“ (mögliche Selbste)
  3. Statt eines Wunsches kann ein **Erkundungsexperiment** entstehen: „Möchtest du in den nächsten Tagen etwas Kleines ausprobieren, um mehr darüber herauszufinden?“ (`MOEGLICHKEITEN.md` §5)
- **Plus:** Die KI kann wiederkehrende Energiequellen aus früheren Antworten als Hypothese anbieten.
- **Nicht:** einen Wunsch aus Werten oder Bedürfnissen ableiten und vorschlagen („Dann willst du wohl …“).

### 8.4 „Ich kann mich nicht entscheiden.“

- **Ziel:** Kriterien klären und einen reversiblen Schritt finden, nicht die Entscheidung abnehmen.
- **Free:** Wendepunkt-Pfad (TXT 13.5) mit Entscheidungslogik (`MASTER_SPEC.md` §10):
  1. „Zwischen welchen Möglichkeiten stehst du?“ (2–4, Freitext oder aus „Wege“)
  2. Für jede Möglichkeit: Welche deiner genannten Bedürfnisse und Werte spricht sie an? (aus dem Wissensstand, zur Bestätigung) – dargestellt als **Gegenüberstellung, nicht als Punktwert.**
  3. „Was müsste klar sein, bevor du entscheidest?“ (TXT 13.5)
  4. „Was wäre ein kleiner, umkehrbarer Schritt, der dir mehr Klarheit bringt?“ → `MOEGLICHKEITEN.md`
  5. Erlaubnis: „Es ist auch eine Entscheidung, noch nicht zu entscheiden.“
- **Plus:** Auf ausdrücklichen Wunsch darf die KI einordnen (`MASTER_SPEC.md` §10, Stufe 3) – mit Begründung aus den eigenen Angaben und dem Hinweis, dass es keine objektiv richtige Entscheidung ist.
- **Nicht:** eine Empfehlung ohne Bitte; eine Option „berechnen“.

### 8.5 „Ich sehe keine Möglichkeiten.“

- **Ziel:** Handlungsspielraum wiederentdecken, ohne Druck und ohne Schönfärberei.
- **Free:**
  1. Anerkennen: „Manchmal sieht man gerade keinen Weg. Das ist kein persönliches Versagen.“
  2. Belastung prüfen: Bei Belastungsfolge oder Schutzsignalen **keine** Möglichkeitsführung, sondern Unterstützung und Hilfehinweise (R0/R3).
  3. Sonst sehr klein beginnen, mit Möglichkeitsrichtungen (`MOEGLICHKEITEN.md` §3): „Gibt es etwas, das du *ein kleines bisschen* anders machen könntest, auch ohne die ganze Situation zu ändern?“
  4. Ressourcen: „Was hat dir früher in schwierigen Phasen geholfen?“ (TXT 5.6, 3.6)
  5. Perspektivwechsel: „Was würdest du einem Menschen raten, den du magst und der in derselben Lage ist?“
  6. Redaktionelle Ideen des Bereichs (TXT x.8 „Mögliche nächste Schritte“) als Anregung, ausdrücklich ohne Erwartung.
- **Plus:** individuelle Ideen aus Ressourcen und Werten.
- **Nicht:** Optimismus verordnen („Es gibt immer einen Weg!“).

### 8.6 „Ich weiß, was ich verändern möchte, aber nicht wie.“

- **Ziel:** einen ersten, kleinen, konkreten Versuch.
- **Free:** TXT 13.8 → `MOEGLICHKEITEN.md` §5 (Experiment):
  1. „Was möchtest du verändern?“ (falls nicht bekannt)
  2. „Woran würdest du merken, dass es sich in die richtige Richtung bewegt?“
  3. „Was könntest du in den nächsten sieben Tagen ausprobieren?“ – mit Möglichkeitsrichtungen als Hilfe
  4. „Was könnte dich dabei unterstützen? Was könnte dir in den Weg kommen?“ (mentales Kontrastieren)
  5. Optional Wenn-dann-Plan; „Was würdest du als Erfolg werten, unabhängig vom Ergebnis?“ (TXT 13.8)
- **Plus:** dialogisches Konkretisieren, persönliche Ideen.
- **Nicht:** große Ziele oder Zeitpläne vorschlagen.

### 8.7 „Ich habe gerade genug reflektiert.“

- **Ziel:** sofort respektieren.
- **Free:**
  1. Kein Nachfragen, kein „Bist du sicher?“.
  2. Optional, in einem Schritt: „Möchtest du etwas von heute festhalten?“ (*ja* / *nein, einfach beenden*)
  3. Abschluss: „Danke, dass du dir die Zeit genommen hast. Du kannst jederzeit hier weitermachen.“
- **Plus:** identisch.
- **Nicht:** Erinnerungen anstoßen, Fortschritt anmahnen, „nur noch eine Frage“.

---

## 9. Free und Plus

| Aspekt | Free (ohne KI) | Plus (mit KI) |
|---|---|---|
| Gesprächsstand | aus gewählten Optionen und deren Metadaten; Freitexte werden wörtlich gespeichert, nicht ausgewertet | zusätzlich: KI übersetzt Freitext in **dasselbe Vokabular** (Bereich, Perspektive, Bedürfnis, Wert, Belastung …) – als **Vorschlag,** der dem Nutzer bei inhaltlicher Wirkung gezeigt wird („Ich habe verstanden: … Stimmt das?“) |
| Entscheidungslogik | deterministische Regeln R0–R12 | **dieselben Regeln;** die KI darf innerhalb der erlaubten Bewegungen wählen und formulieren, aber R0–R3 und die Budgets nicht übergehen (Product Logic > AI Provider, `ARCHITECTURE.md` §7.1) |
| Fragen | redaktioneller Katalog (TXT + `REFLEXIONSMODELL.md` §7) | redaktioneller Katalog als Grundlage; KI darf umformulieren und gezielt nachfragen, im Ton der Qualitätskriterien |
| Verknüpfungen | über Metadaten (Querverbindungen, gleiche Kategorien) | zusätzlich aus Freitext und über die Zeit |
| Erkenntnisse | selbst formuliert + transparente Muster | zusätzlich KI-Hypothesen (`ERKENNTNISLOGIK.md` §5) |
| Schutz | Optionen mit `schutz`-Metadaten; feste Texte | zusätzlich Safety-Pipeline (`ARCHITECTURE.md` §7.3, §7.5) |

**Grundsatz:** Die KI ist nicht die Methode. Sie unterstützt deren individuelle Anwendung [F].

---

## 10. Abschluss, Zusammenfassung, Pause und Wiederaufnahme

### 10.1 Abschluss einer Reflexion

1. **Zusammenfassung aus den eigenen Angaben,** kurz, ohne Deutung:
   > „Heute hast du dir *Arbeit & Beruf* angeschaut. Du hast *Erschöpfung* genannt und dass du *mehr Zeit und Entlastung* brauchst. Wichtig ist dir dabei *Ruhe und Ausgeglichenheit*.“
2. **Angebote** (alle optional):
   - eine Erkenntnis festhalten (`ERKENNTNISLOGIK.md`),
   - eine offene Frage für später merken,
   - ein Experiment planen (nur bei Bereitschaft),
   - nichts davon.
3. **Würdigung ohne Bewertung:** „Du hast einen ersten Überblick erstellt.“ (TXT 15.3) – keine Prozentanzeige, kein Punktestand.

### 10.2 Pause

„Pausieren“ speichert den Gesprächsstand lokal. Beim nächsten Öffnen: „Möchtest du dort weitermachen, wo du aufgehört hast, oder neu beginnen?“ Pausierte Fäden verfallen nicht sichtbar und erzeugen keinen Druck.

### 10.3 Wiederaufnahme über „Heute“

„Heute“ greift **höchstens ein** offenes Element auf, in dieser Priorität: laufendes Experiment mit fälliger Auswertung → pausierter Faden → als „später prüfen“ markierte Erkenntnis → offene Frage (`MASTER_SPEC.md` §19, §60). Gibt es nichts, ist Ruhe ein gültiger Zustand.

---

## 11. Beispiele

### 11.1 Offener Einstieg, berufliche Unzufriedenheit (Free)

| # | App | Nutzer | Gesprächsstand / Regel |
|---|---|---|---|
| 1 | „Was beschäftigt dich gerade?“ | Freitext: „Ich bin mit meinem Job unzufrieden.“ → Selbstzuordnung: *Arbeit & Beruf* | Bereich 1; Anliegen unbekannt; Freitext gespeichert |
| 2 | Situation (TXT 3.2): „Wie sieht deine berufliche Situation derzeit aus?“ | „Ich bin berufstätig, aber stark belastet.“ | Lage benannt; `belastung:hoch`; Vertiefungspfad vorhanden → **R4 Vertiefen** |
| 3 | „Was belastet dich am stärksten: Arbeitsmenge, Zeitdruck, Konflikte, Unsicherheit, fehlende Anerkennung oder etwas anderes?“ (TXT 3.2) | „Zeitdruck“ | Vertiefung 1; Kern fehlt noch Bedarf/Bedeutung → **R5 Erweitern** |
| 4 | Bedürfnisse (TXT 3.4): „Was brauchst du in deinem beruflichen Alltag derzeit am meisten?“ | „Mehr Zeit und Entlastung“ | Kern vollständig; Bedürfnis `zeit`/`ruhe` |
| 5 | Spannungen (Erweitern nach §5.2, Übergang von Bedürfnissen): „Welche Bereiche werden durch deine Arbeit beeinflusst?“ (TXT 3.7) | „Arbeit nimmt zu viel Zeit für Familie oder Freundschaften.“ | `querverbindung:[5]`, Spannungspol ARBEIT_PRIVAT; Budget erreicht (3 Folgeschritte) |
| 6 | **R7 Verknüpfen** (als Frage): „Du hast Zeit für Familie und Freundschaften genannt. Möchtest du kurz anschauen, wie das mit deiner Arbeit zusammenhängt – oder lieber für heute festhalten, was du gesehen hast?“ | „Anschauen“ | neuer Faden Bereich 5, Verweis auf Faden 1 |
| 7 | Werte (Familie, TXT 7.5): „Was ist dir in Familie und Freundschaften wichtig?“ | „Verbundenheit und Zugehörigkeit“ | Kern im Faden 5 (Lage aus Verknüpfung + Bedeutung) |
| 8 | **R8 Erkenntnis anbieten** (Free-Muster Typ D „Zusammenhang aus eigener Auswahl“): „Du hast genannt: *Zeitdruck* in der Arbeit, *Arbeit nimmt zu viel Zeit für Familie*, und dass dir *Verbundenheit* wichtig ist. Möglicherweise hängen diese Dinge für dich zusammen. Möchtest du in eigenen Worten festhalten, was dir daran klar geworden ist?“ – mit Satzanfang „Mir ist klar geworden, dass …“ | Freitext: „… dass mich nicht die Arbeit an sich stört, sondern dass mir die Zeit mit meiner Familie fehlt.“ | **vom Nutzer formulierte** Erkenntnis; Endpunkt |
| 9 | **R9 Bereitschaft?** Richtung noch nicht gewählt → Wahl: „Möchtest du schauen, was sich ändern könnte, oder es erst einmal dabei belassen?“ | „Erst einmal dabei belassen.“ | Abschluss (§10.1) |

Wichtig: Das Angebot in Schritt 8 verknüpft nur **ausdrücklich gewählte** Antworten, nennt ihre Grundlage und ist als Möglichkeit formuliert. Es enthält **keine Deutung:** Ob es „weniger um die Tätigkeit als um die Zeit für Menschen“ geht, formuliert der Nutzer selbst. Eine solche Deutung von sich aus anzubieten wäre eine komplexe psychologische Interpretation und ist in Free nicht zulässig (`MASTER_SPEC.md` §6.3, Regeln 1 und 6). Zulässig ist das Angebot, weil der Nutzer die Querverbindung **selbst ausgewählt** hat (`ERKENNTNISLOGIK.md` §3, Typ D).

### 11.2 Derselbe Fall in Plus

Schritte 1–3 können dialogisch zusammenfallen. Die KI erkennt im Freitext „Ich bin mit meinem Job unzufrieden, komme abends kaum noch zu meinen Kindern“ zwei Bereiche und fragt: „Ich höre zwei Themen: deine Arbeit und die Zeit mit deinen Kindern. Womit möchtest du beginnen – oder hängt beides für dich zusammen?“ In Schritt 8 darf die KI – anders als Free – eine **deutende Hypothese** anbieten, z. B. „Möglicherweise geht es dir weniger um die Tätigkeit selbst als um die Zeit mit Menschen, die dir wichtig sind. Passt das, oder ist es anders?“ Sie muss dabei **die Grundlage zitieren** (welche Aussagen), darf keine psychologische Ursache behaupten und lässt bestätigen, verändern oder verwerfen (`ERKENNTNISLOGIK.md` §5). Budgets und Grübelschutz gelten unverändert.

### 11.3 Direkter Einstieg Gesundheit, Erschöpfung (Free)

| # | App | Nutzer | Regel |
|---|---|---|---|
| 1 | Erleben (TXT 5.3): „Wie fühlst du dich körperlich und seelisch in letzter Zeit?“ | „Erschöpft“ | `belastung:hoch`; Vertiefungspfad → R4 |
| 2 | „Wann tritt die Erschöpfung typischerweise auf?“ (TXT 5.3) | „Eigentlich immer“ | Belastungsfolge 2 → **R3 Grübelschutz:** kein weiteres Vertiefen |
| 3 | Perspektivwechsel/Ressourcen: „Was hat dir in den letzten Wochen kurzfristig Erleichterung gegeben?“ (TXT 5.3) | „Weiß ich nicht“ | Unklarheit 1 |
| 4 | Wahl (R12): „Möchtest du schauen, was du gerade brauchst, oder für heute abschließen? Wenn die Erschöpfung dich stark belastet, findest du hier Unterstützungsangebote.“ (Hilfehinweis sichtbar, nicht aufdrängend) | „Abschließen“ | Abschluss mit Zusammenfassung; keine Möglichkeitsführung |

### 11.4 „Ich weiß nicht, was ich möchte“ → Erkundungsexperiment

Offener Einstieg → §8.3 → Annäherung „über Energie“: „Wann hast du dich zuletzt lebendig gefühlt?“ → Freitext „Beim Malen im Urlaub“ → Selbstzuordnung *Freizeit & Erleben* → „Möchtest du das zu ‚Was ich mitbringe‘ hinzufügen?“ → „Möchtest du in den nächsten Tagen etwas Kleines ausprobieren, um mehr darüber herauszufinden?“ → Experiment „30 Minuten zeichnen am Wochenende“ (`MOEGLICHKEITEN.md` §5) → Abschluss.

### 11.5 Lebenssituation Ruhestand

Offener Einstieg → Anliegen „Wendepunkt“ → Situations-Option „Ich bin im Ruhestand oder befinde mich im Übergang“ (TXT 3.2) → Lebenssituation *Ruhestand* aktiv (`REFLEXIONSMODELL.md` §4) → Arbeit-Fragen sprechen von „Tagesstruktur“ → Werte: „Sinn und Beitrag“ → Spannung FREIHEIT ↔ STRUKTUR angeboten → Verknüpfen mit *Sinn & innere Ausrichtung* („Wofür möchtest du deine Zeit und Energie jetzt einsetzen?“) → Möglichkeiten öffnen (Bereitschaft: Richtung „Eine neue Richtung erproben“, TXT 11.8).

---

## 12. Umsetzbarkeit

Konkret genug für eine spätere technische Umsetzung sind:

| Baustein | Was umgesetzt werden müsste | Voraussetzung |
|---|---|---|
| Fragen und Optionen | Katalog mit stabilen IDs (Bereich, Perspektive, Frage, Option) aus der TXT | redaktionelle Überführung |
| Metadaten | Feldvergabe pro Option (`REFLEXIONSMODELL.md` §6) | Phase 1, fachliche Prüfung der `schutz`-Felder |
| Gesprächsstand | lokales Datenmodell nach §2 | Datenmodell-Überarbeitung (`ARCHITECTURE.md` §6.5) |
| Entscheidungslogik | deterministische Regelkette R0–R12, isoliert testbar | – |
| Budgets und Schleifenschutz | Zähler und Regeln nach §6, §7 | – |
| Hilfeführungen | Abläufe §8 als feste Flows | redaktionelle Texte |
| Plus | Übersetzung Freitext → Vokabular als strukturierte KI-Ausgabe; Regeln bleiben im Code | `ARCHITECTURE.md` §7 |

**Testbarkeit:** Jede Regel lässt sich mit konstruierten Gesprächsständen prüfen (z. B. „Belastungsfolge 2 → nie VERTIEFEN“, „abgelehnte Verknüpfung → nie erneut angeboten“, „Kern unvollständig → nie MÖGLICHKEITEN“).

---

## 13. Offene Punkte

| # | Punkt | Art |
|---|---|---|
| 1 | Freigabe der Entscheidungsreihenfolge R0–R12 | Methodikentscheidung |
| 2 | Freigabe der Budget-Operationalisierung (§6): 3 Folgeschritte, 2 Vertiefungen, 2 Warum-Stufen, 2 Fäden pro Sitzung | Methodikentscheidung |
| 3 | Anliegen A7 und A8 (nicht in der TXT) | Methodikentscheidung |
| 4 | Selbstzuordnung von Freitext in Free (§4.2) | UX-/Methodikentscheidung |
| 5 | Aktualitätsgrenze, ab der benannte Angaben als „Gilt das noch?“ geprüft werden (§2) | Methodikentscheidung |
| 6 | Schwellen der Belastungsfolge (§7) | fachliche Prüfung |
| 7 | Wortlaut aller Hilfeführungen (§8) und Schutzhinweise | redaktionell + fachliche Prüfung |
| 8 | Ob „Wie geht es dir derzeit insgesamt?“ Teil des offenen Einstiegs wird (§4.2) | UX-Entscheidung |
| 9 | Validierung mit Nutzern: Wird die Führung als hilfreich und nicht als gelenkt erlebt? | Nutzertest (Annahmen A1–A6, `PSYCHOLOGICAL_FOUNDATION.md` §9) |
