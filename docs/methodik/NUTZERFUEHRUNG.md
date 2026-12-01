# Dynamische Nutzerführung des Lebenskompasses

**Stand:** 2026-11-22 · **Version:** v0.2 (überarbeitet nach Prüfbericht; v0.1 vom selben Tag)
**Status:** Methodik v0.2 inhaltlich freigegeben (2026-11-22). Die offenen Produktentscheidungen und fachlichen Prüfpunkte (§19) bestehen weiter. Startwerte [A] sind vorläufig.
**Grundlagen:** [`REFLEXIONSMODELL.md`](./REFLEXIONSMODELL.md) (Struktur, Verständniskern, Metadaten, Vertiefungspfade, Schutzlogik, Spannungspaare), [`lebenskompass_methodik_recherche.txt`](./lebenskompass_methodik_recherche.txt) (Inhaltskatalog, „TXT“), [`MASTER_SPEC.md`](../../MASTER_SPEC.md) §5–6, [`PSYCHOLOGICAL_FOUNDATION.md`](../../PSYCHOLOGICAL_FOUNDATION.md).
**Anschlussdokumente:** [`ERKENNTNISLOGIK.md`](./ERKENNTNISLOGIK.md) (wann eine Erkenntnis reif ist), [`MOEGLICHKEITEN.md`](./MOEGLICHKEITEN.md) (wie Möglichkeiten entwickelt werden).

**Kennzeichnung:**

| Marke | Bedeutung |
|---|---|
| **[F]** | Produktentscheidung (getroffen, u. a. Freigaben zum Prüfbericht vom 2026-11-22) |
| **[A]** | vorläufige Produktannahme: nachvollziehbar gesetzt, später zu validieren oder zu ändern |
| **[T]** | theoretische Grundlage (`PSYCHOLOGICAL_FOUNDATION.md`) |
| **[O]** | offene Entscheidung |
| **[FP]** | fachlich zu prüfen |

Alle Zahlenwerte (Budgets, Schwellen, Anzahl Optionen) sind **konfigurierbare Startwerte [A]** ohne wissenschaftliche Absicherung. Sie werden mit Nutzern validiert.

---

## 1. Grundidee

Das Reflexionsmodell beschreibt, **was** verfügbar ist. Die Nutzerführung entscheidet, **was für diesen Menschen jetzt der sinnvollste nächste Schritt ist.**

Sie unterscheidet zwei Arten von Schritten [F]:

| | **Frage** | **Angebot** |
|---|---|---|
| Was | eine Reflexionsfrage aus dem Katalog | eine Auswahl von bis zu drei Richtungen |
| Bewegungen | Vertiefen, Erweitern | Erkenntnis, Verknüpfen, Möglichkeiten, Perspektivwechsel, Weiterverstehen, Abschließen |
| Wann | zwischen Wegpunkten, automatisch nach Regeln | an einem **Wegpunkt** (§9) |
| Budget | verbraucht das Fragenbudget (§6) | verbraucht kein Budget |

Ein **Wegpunkt** ist ein **Prüfmoment, keine Pflichtstation** [F]. Die App hält dort an, statt still weiterzufragen, und überlässt dem Nutzer die Richtung.

**Leitsätze:**
1. Eine gute Erkenntnis ist wichtiger als viele Fragen [F].
2. Die Perspektiven sind Zugänge, keine Checkliste [F].
3. Schutz und Nutzerwunsch haben Vorrang vor jeder anderen Regel [F].
4. Bei Belastung wird nicht ungefragt tiefer ins Problem gefragt. Belastung verändert Ansprache, Reihenfolge und Art der Angebote, schränkt aber die Selbstbestimmung nicht ein [F].
5. Free interpretiert keine Freitexte. Plus darf Zuordnungen vorschlagen, nur mit Bestätigung [F].
6. Nach einem Angebot wird nur weitergefragt, wenn der Nutzer das wählt [F].

---

## 2. Begriffe

| Begriff | Bedeutung |
|---|---|
| **Sitzung** | eine zusammenhängende Nutzung der Reflexion, bis zu Abschluss oder Pause |
| **Faden** | die Reflexion zu einem Lebensbereich innerhalb einer Sitzung |
| **Ausgangsfrage** | die **erste Frage innerhalb eines Bereichs.** Einstiegsfragen vor der Bereichswahl (z. B. „Was beschäftigt dich?“) gehören zum Einstieg und zählen nicht zum Budget. Ist die erste Frage eines Fadens eine **Bestätigungsfrage zur Werte-Übernahme** (§7), **gilt sie als Ausgangsfrage dieses Fadens.** Sie zählt wie jede Ausgangsfrage nicht zum Budget, und die nächste Frage ist Frage 1 des Budgets. |
| **Frage** | eine Reflexionsfrage (Vertiefen oder Erweitern) |
| **Angebot** | bis zu 3 Optionen und die ständigen Bedienelemente (§2.1) |
| **Ablauf** | ein abgeschlossener Unterprozess mit eigenem Ende: **Erkenntnisablauf** (`ERKENNTNISLOGIK.md`, Ende W4), **Möglichkeitenablauf** einschließlich Experiment-Auswertung (`MOEGLICHKEITEN.md` §2–§6, Ende W5), **Hilfeführung** (§13, Ende W9) |
| **Problemvertiefung** | Vertiefen einer Antwort, die ein Belastungssignal trägt (§8.1) |

### 2.1 Ständige Bedienelemente [F]

Sie sind bei jeder Frage und jedem Angebot verfügbar:

| Element | Wirkung |
|---|---|
| **Ich weiß es noch nicht** (bei jeder Frage) | Auswahl: *offen lassen* (Feld wird „offen gelassen“) oder *Hilfe zur Orientierung* (passende Hilfeführung, §13) |
| **Überspringen** | Frage bleibt unbeantwortet, kein Eintrag |
| **Andere Richtung wählen** | Nutzer wählt selbst eine Perspektive oder einen anderen Bereich |
| **Weiter anschauen** (bei Angeboten, wenn eine weitere Frage möglich ist) | bewusste Fortsetzung (§6) |
| **Ich komme nicht weiter** | Auswahl der Hilfeführungen §13.1–13.6 |
| **Das ist mir gerade zu viel** | sofortiger ruhiger Abschluss (R1) |
| **Pause** | Gesprächsstand wird gespeichert |
| **Für heute abschließen** | Abschluss (§14) |
| **Hilfe und Unterstützung** | Hilfehinweise, immer erreichbar, offline |

---

## 3. Der Gesprächsstand

Der Gesprächsstand enthält **nur ausdrücklich gegebene Informationen** und wird in Free lokal geführt.

| Element | Inhalt | Dauer |
|---|---|---|
| **Wissensstand** | pro Bereich × Perspektive: `leer` / `offen gelassen` / `benannt` / `vertieft`, mit Antworten und Metadaten (`REFLEXIONSMODELL.md` §6) | dauerhaft (lokal), datiert |
| **Anliegen** | A1–A8 oder „unbekannt“ (§5.4) | Sitzung |
| **Faden** | Bereich, Kernstatus, gestellte Fragen, Budget, aktiver Vertiefungspfad | Sitzung |
| **Kernstatus** | `unvollständig` / `vorläufig` / `vollständig` (`REFLEXIONSMODELL.md` §3.2) | pro Faden |
| **Belastungsstufe** | B0–B3 (§8) | pro Faden; B3 auch sitzungsweit |
| **Schutzstatus** | normal / `sensibel` / Schutzmodus (§8.4) | Sitzung |
| **Lebenssituationen** | ausdrücklich angegebene Situationen (`REFLEXIONSMODELL.md` §4) | dauerhaft, bis „nicht mehr aktuell“ |
| **Verlauf** | gestellte Fragen (IDs), Angebote mit Status *nicht gewählt* / *abgelehnt* (§9.6) | Sitzung; Ablehnungen dauerhaft |
| **Sitzungsorientierung** | Anzahl der Fäden und Hilfeführungen in der Sitzung | Sitzung |

**Grundsätze:**
- **Nicht doppelt fragen:** Ein Feld, das `benannt` oder `offen gelassen` ist, wird in der Sitzung nicht erneut erfragt. Benanntes wird aufgegriffen („Du hattest … genannt“). Ältere Angaben werden ggf. als „Gilt das noch?“ geprüft; die Aktualitätsgrenze ist offen [O].
- **Situation ist nicht Erleben:** Ein Feld wird nur durch eine Frage seiner Perspektive befüllt (`REFLEXIONSMODELL.md` §3.1).
- **Freitext:**
  - **Free:** Ein Freitext zählt für die Perspektive der Frage, auf die er antwortet. Er wird wörtlich gespeichert und **nicht interpretiert.** Free leitet daraus keine Bedürfnisse, Werte, Lebensbereiche oder Belastungssignale ab [F]. Der Nutzer kann einen Freitext selbst einem Bereich oder Anliegen zuordnen (Selbstzuordnung, §5.2).
  - **Plus:** Die KI darf Zuordnungen vorschlagen. Sie wirken erst nach Bestätigung (§15) [F].

---

## 4. Die sechs Reflexionsbewegungen

| Bewegung | Art | Was sie tut | Nicht, wenn … |
|---|---|---|---|
| **Vertiefen** | Frage | eine ergiebige Aussage genauer verstehen | Problemvertiefung über die Grenze der Belastungsstufe (§8.3) hinaus; Budget erschöpft |
| **Erweitern** | Frage | eine andere Perspektive auf dieselbe Situation öffnen | Perspektive schon benannt oder offen gelassen |
| **Verknüpfen** | Angebot | einen Zusammenhang mit einem anderen Bereich anschauen | ohne Auslöser (§9.4); abgelehnt; B3 |
| **Perspektivwechsel** | Angebot (oder Frage nach Wahl) | eine andere Sichtweise öffnen (Selbstdistanz, Ausnahmen, Zeitperspektive) | der Nutzer vertieft gerade produktiv |
| **Möglichkeiten öffnen** | Angebot | Möglichkeiten sichtbar machen; das schließt Beibehalten, Loslassen, Erkunden, Unterstützung und eine neue Sichtweise ein (`MOEGLICHKEITEN.md` §3) | Bereitschaft fehlt (§9.3) |
| **Abschließen / Pausieren** | immer verfügbar | Erkanntes würdigen und Raum lassen | – |

---

## 5. Einstieg

### 5.1 Zwei gleichwertige Einstiege [F]

- **Offener Einstieg:** „Was beschäftigt dich gerade?“
- **Direkter Einstieg:** „Welchen Bereich deines Lebens möchtest du näher betrachten?“

Beide führen in denselben Gesprächsstand.

### 5.2 Offener Einstieg [F]

Drei gleichwertige Zugänge (`MASTER_SPEC.md` §6.6):
1. **Anliegen wählen** (§5.4).
2. **Frei beschreiben,** danach freiwillig **Selbstzuordnung:** „Wozu passt das am ehesten?“ (Lebensbereiche, Anliegen, „Weiß ich nicht“). Der Freitext wird in Free nicht ausgewertet.
3. **Ich weiß es noch nicht** → *offen lassen* oder *Hilfe zur Orientierung* (Hilfeführung §13.1).

Optional davor: „Wie geht es dir derzeit insgesamt?“ (TXT §17). Ob diese Frage Teil des Einstiegs wird, ist offen [O].

### 5.3 Direkter Einstieg [F]

Die **Ausgangsfrage** ist die **Situations-Frage des Bereichs** (TXT x.2). Ausnahme: Das Anliegen legt eine andere Startperspektive fest (§5.4).

### 5.4 Anliegen

Anliegen bestimmen **Präferenzen,** keine feste Abfolge. Grundlage sind die Orientierungspfade der TXT (§13).

| Anliegen | TXT | Startperspektive | Bevorzugt | Hinweis |
|---|---|---|---|---|
| **A1 Orientierung** | 13.3 | Bereichswahl „Was fühlt sich am unruhigsten an?“ oder Hilfeführung §13.1 | Erweitern, Perspektivwechsel | verstehensorientiert |
| **A2 Überforderung** („Ich bin überfordert“) | 13.4 | Situation („Was belastet am meisten?“) | Bedürfnisse, Ressourcen | setzt den Faden auf mindestens **B2** [A][FP]: Es ist eine Selbstaussage des Nutzers, **keine** Diagnose |
| **A3 Wendepunkt / Entscheidung** | 13.5 | Situation („Was verändert sich oder steht an?“) | Werte, Spannungen | Möglichkeiten erst nach geklärten Kriterien (nicht vorrangig) |
| **A4 Selbstkenntnis** | 13.6 | Erleben (Energiequellen und -räuber) | Werte, Bedürfnisse | verstehensorientiert |
| **A5 Zusammenhänge verstehen** | 13.7 | Spannungen & Zusammenhänge | Verknüpfen | verstehensorientiert |
| **A6 Veränderung** („Ich will etwas ändern, weiß aber nicht wie“) | 13.8 | Hilfeführung §13.6 | Möglichkeiten | Möglichkeiten vorrangig |
| **A7 Möglichkeiten entdecken** | – | Wünsche & Richtung | Möglichkeiten | **[O]** (nicht in der TXT) |
| **A8 Rückblick** | – | Erkenntnisse, Experimente | Auswertung | **[O]** (nicht in der TXT) |

Bei A1, A3 und A2 sind die Einstiegsfragen („Was verändert sich …?“) Teil des Einstiegs. Die Ausgangsfrage folgt nach der Bereichswahl.

### 5.5 Bereichswahl und Lebenssituationen [F]

- Der Nutzer wählt den Bereich. Bei mehreren beginnt die App mit dem ersten. Die übrigen erscheinen später als Bereichsvorschläge.
- Eine **Lebenssituation** (`REFLEXIONSMODELL.md` §4) **schlägt** mögliche Bereiche vor. Sie wählt keinen aus und löst **keine Verknüpfung** aus.
- Wählt der Nutzer einen Bereich, der ihm **ausdrücklich im Zusammenhang mit der Lebenssituation** angeboten wurde (z. B. „*Arbeit & Beruf* – im Zusammenhang mit deinem Übergang in den Ruhestand“), gilt der Bezug als bestätigt. Die Lebenssituation zählt dann als **Lage** dieses Bereichs (`REFLEXIONSMODELL.md` §3.2).

---

## 6. Fragenbudget und Tiefe

**Leitplanke [F]:** eine Ausgangsfrage, danach etwa zwei bis drei gezielte Fragen, sofern sie Erkenntnisgewinn versprechen. Danach prüfen, ob Perspektive, Zusammenhang, Möglichkeit oder Abschluss hilfreicher ist. Das ist eine Orientierung, kein Erkenntnismaß.

| Regel | Startwert / Festlegung |
|---|---|
| **Fragenbudget pro Faden** | **3 Fragen nach der Ausgangsfrage** [F][A] |
| zählt | jede von der App gestellte Vertiefungs- oder Erweiterungsfrage, auch wenn sie mit „offen lassen“ beantwortet wird |
| zählt nicht | Einstieg, Bereichswahl, Ausgangsfrage selbst (auch wenn sie eine Werte-Übernahme ist, §2), Angebote, weitere Bestätigungsfragen (Werte-Übernahme, Plus-Zuordnungen), Fragen in Abläufen (eigene Grenzen) |
| **Bewusste Fortsetzung** | nur auf ausdrückliche Wahl („Weiter anschauen“ oder eine Weiterverstehen-Option bei erschöpftem Budget): **2 weitere Fragen** bis zum nächsten Wegpunkt [F][A]. Beliebig oft möglich, aber **jedes Mal nur durch Nutzerwahl.** |
| **Vertiefungspfad vor dem Kern** | Vor vollständigem oder vorläufigem Kern wird von einem Vertiefungspfad **nur die erste Frage** gestellt [A]. |
| **Warum-Fragen** | höchstens 2 in Folge, danach ein Wechsel ins Konkrete [A] [T: Grübeln, `PSYCHOLOGICAL_FOUNDATION.md` §2.6] |
| **Sitzungsorientierung** | Ab dem **2. Faden** (oder einer abgeschlossenen Hilfeführung und einem Faden) steht „Für heute abschließen“ an erster Stelle jedes Angebots [F][A]. Es gibt **keine** automatische Beendigung. |
| **Angebote** | höchstens **3 Optionen** als Richtwert; weniger, wenn weniger sinnvoll sind [F] |

So entstehen typischerweise 2–4 Fragen bis zum ersten Wegpunkt.

---

## 7. Der Verständniskern in der Führung

Definition und Status: `REFLEXIONSMODELL.md` §3.2. In der Führung gilt:

1. **Kernlücke schließen (R11):** Fehlt *Lage oder Resonanz*, fragt die App **Situation** (bei A4 Erleben). Fehlt *Bedarf oder Bedeutung*, fragt sie **Bedürfnisse** (bei A3, A4 oder im Bereich Sinn: Werte & Motive).
2. **Werte-Übernahme [F]:** Wurde in dieser Sitzung in einem anderen Bereich bereits ein Wert genannt und wird jetzt *Bedeutung* gesucht, fragt die App zuerst: „Du hast *{Wert}* genannt. Gilt das auch hier?“ (*ja* / *anders* / *weiß nicht*). Nur bei *ja* zählt der Wert für diesen Bereich. Bei *anders* folgt die normale Werte-Frage.
3. **Ausweichperspektive:** Ist die Hauptperspektive `offen gelassen`, fragt die App einmal die andere Perspektive derselben Hälfte (Situation ↔ Erleben; Bedürfnisse ↔ Werte).
4. Sind beide `offen gelassen`, wird der Kern **vorläufig.** Das ist ein **legitimer Reflexionsstand,** kein schlechteres Ergebnis. Er führt zu W1.
5. Der Kern ist eine **interne Orientierung für passende Angebote,** kein Qualitätsurteil und keine Voraussetzung für jede hilfreiche Erfahrung. Hilfeführungen und Nutzerwünsche funktionieren ohne Kern.

---

## 8. Belastung und Schutz

Das folgende Modell ist ein **vorläufiges Produktmodell [A]**, **keine diagnostische oder wissenschaftlich validierte Einteilung.** Schwellen und Zuordnungen sind fachlich zu prüfen [FP].

### 8.1 Was als Belastungssignal zählt [F]

| Eingabe | Belastungssignal? |
|---|---|
| Option mit redaktionell vergebenem `belastung: spuerbar` oder `hoch` (z. B. „berufstätig, aber stark belastet“, „Erschöpft“, „Überwältigt“; Zuordnung aller Optionen [FP]) | **ja** |
| **Häufigkeits- oder Dauerangabe** („eigentlich immer“, „seit Wochen“), Feld `haeufigkeit` | **nein** – erzeugt und erhöht keine Belastung |
| **Präzisierung** einer Belastung (z. B. „Zeitdruck“ auf „Was belastet dich am stärksten?“) | **nein** – eigene Metadaten, in der Regel keine Belastung |
| Freitext in Free | **nein** (wird nicht ausgewertet) |
| Anliegen **A2** | setzt den Faden auf mindestens B2 [A][FP] |
| Bedienelement **„Das ist mir gerade zu viel“** | kein Stufensignal, sondern **sofortiger Abschluss** (R1) |

### 8.2 Belastungsstufen [A][FP]

Die App zählt die Signale **im Faden** (nicht nur unmittelbar aufeinanderfolgend). Die Stufe sinkt innerhalb einer Sitzung nicht.

| Stufe | Bedingung (Startwerte) |
|---|---|
| **B0** | keine Signale |
| **B1** | ≥ 1 × `spuerbar` |
| **B2** | ≥ 1 × `hoch` **oder** ≥ 2 × `spuerbar` **oder** Anliegen A2 |
| **B3** | ≥ 2 × `hoch` im Faden **oder** `hoch` in ≥ 2 Fäden derselben Sitzung **oder** A2 und ≥ 1 × `hoch` |

### 8.3 Wirkung der Stufen

Belastung verändert **Ansprache, Reihenfolge und Art der Angebote.** Sie verbietet dem Nutzer nichts, was er ausdrücklich wählt (Ausnahme: Schutzmodus, §8.4).

| Stufe | Ungefragt (automatisch) | Angebote | Auf ausdrückliche Wahl |
|---|---|---|---|
| **B0** | normal | normal | alles |
| **B1** | behutsamere Ansprache [FP] | Ressourcen vor Spannungen | alles |
| **B2** | höchstens **1 Problemvertiefung** pro Faden | Ressourcen vor Spannungen; bei Möglichkeiten werden entlastende zuerst gezeigt (Weglassen, Unterstützung, Beibehalten; `MOEGLICHKEITEN.md` §3) | alles |
| **B3** | **keine Problemvertiefung;** keine Spannungsfrage; keine Muster-Erkenntnis (Typ B–E) und keine Verknüpfung | **Stabilisierungsangebot:** Ressourcen, Selbstdistanz; Hilfehinweis **sichtbar**; Abschließen | Fortsetzung bleibt möglich („Weiter anschauen“, „Andere Richtung“). Der Hilfehinweis bleibt sichtbar. Jedes weitere `hoch`-Signal löst erneut das Stabilisierungsangebot aus (W10). |

### 8.4 Schutz (eigene Achse, unabhängig von der Belastungsstufe)

Grundlage: `REFLEXIONSMODELL.md` §8 [FP].

| Status | Auslöser | Wirkung |
|---|---|---|
| **sensibel** | Option mit `schutz: sensibel` | wie B2 für die Problemvertiefung (höchstens 1 ungefragt); Ressourcen zuerst; Hilfehinweis sichtbar; **keine automatischen Free-Muster** mit diesen Angaben (`ERKENNTNISLOGIK.md` §3.4) |
| **Schutzmodus** | Option mit `schutz: schutzsignal` (in Plus zusätzlich Safety-Pipeline) | **R0:** Die Reflexion pausiert. Es gibt keine Reflexionsfragen und keine Reflexionsangebote, nur feste, geprüfte Texte, Hilfeangebote und die Möglichkeit, zu beenden oder später fortzusetzen. Nichts wird ohne Zustimmung gespeichert. Die Einzelheiten sind offen [O][FP]. |

**Belastung löst nie automatisch den Schutzmodus aus.** Aus Belastung werden keine diagnostischen Schlüsse gezogen [F].

---

## 9. Wegpunkte und Angebote

### 9.1 Wegpunkt-Auslöser [F]

Ein Wegpunkt entsteht durch ein **Ereignis** in der letzten Eingabe. Mehrere gleichzeitige Ereignisse ergeben **ein** gemeinsames Angebot.

| ID | Ereignis |
|---|---|
| **W1** | Kern wird vollständig oder vorläufig (einmal pro Faden) |
| **W2** | Fragenbudget erschöpft |
| **W3** | Vertiefungspfad regulär beendet (letzte Pfadfrage beantwortet) |
| **W4** | Erkenntnisablauf beendet (bestätigt, verändert oder verworfen) |
| **W5** | Möglichkeitenablauf beendet (mit oder ohne geplantes Experiment) |
| **W6** | Verknüpfungsangebot ausdrücklich mit *nein* oder *später* beantwortet |
| **W7** | festgefahren: zweimal in Folge *offen lassen* oder *überspringen* |
| **W8** | Richtung `veraendern` gewählt |
| **W9** | Hilfeführung beendet |
| **W10** | Belastungsstufe erreicht B3, oder weiteres `hoch`-Signal in B3 |

Bricht ein Vertiefungspfad wegen einer Belastungsregel vorzeitig ab, ist das **kein** Wegpunkt. Die Führung geht dann normal weiter (R11/R12).

### 9.2 Angebotsbildung

Ein Angebot besteht aus **höchstens 3 Optionen** und den ständigen Bedienelementen (§2.1). Die Optionen werden in dieser **Reihenfolge** ermittelt und nach der dritten abgeschnitten [A]:

| Rang | Baustein | Bedingung |
|---|---|---|
| 0 | **Stabilisierung** (Ressourcen, Selbstdistanz) | bei B3. Dann nur diese Bausteine (§8.3). |
| 1 | **Abschließen hervorheben** | Sitzungsorientierung erreicht (§6), außer der Wegpunkt ist W8 |
| 2 | **Möglichkeiten (vorrangig)** | §9.3 |
| 3 | **Erkenntnis** | Kandidat reif nach `ERKENNTNISLOGIK.md` §4 |
| 4 | **Verknüpfung** | §9.4 |
| 5 | **Möglichkeiten (zulässig)** | §9.3, falls nicht schon auf Rang 2 |
| 6 | **Perspektivwechsel / Hilfe zur Orientierung** | bei W7 |
| 7 | **Weiterverstehen** (füllt die verbleibenden Plätze) | Richtungen nach §9.5. Bei erschöpftem Budget gilt die Wahl als bewusste Fortsetzung (§6); ein Bereichsvorschlag startet stattdessen einen neuen Faden. |

„Für heute abschließen“ und „Weiter anschauen“ sind immer als ständige Bedienelemente vorhanden und zählen nicht zu den 3 Optionen.

**Keine doppelten Inhalte [F]:** Haben zwei Optionen einer Reaktion denselben Inhalt (z. B. die Möglichkeiten-Option „Einen sehr kleinen Schritt überlegen“ und die noch offene Pfadfrage „Was wäre ein sehr kleiner nächster Schritt?“), erscheint nur die **höherrangige** nach der Tabelle oben. Der frei gewordene Platz wird nach derselben Reihenfolge nachbesetzt.

### 9.3 Bereitschaft für Möglichkeiten [F]

| Stufe | Bedingungen |
|---|---|
| **zulässig** (eine Option unter mehreren) | Kern **vollständig** · nicht B3 · kein Schutzmodus · keine aktive Lebenssituation Trauer [FP] · zuletzt gewählte Richtung nicht `beobachten`/`stabilisieren` · **Sättigungssignal:** W2, W3, W4, W7 nach Kern, **oder** die letzte Antwort wiederholt nur eine bereits benannte Kategorie, **oder** es gibt im Faden keine weitere passende Frage |
| **vorrangig** (an erster Stelle) | alle Bedingungen von „zulässig“ **außer dem Sättigungssignal**, **plus** ausdrücklicher Veränderungswunsch: W8, Anliegen A6 (A7 [O]) |

Bei verstehensorientierten Anliegen (A1, A4, A5) sind Möglichkeiten nie vorrangig. Bei A3 erst nach geklärten Werten [A].

**Ausnahme:** Am Ende einer Hilfeführung (W9) dürfen die in der Hilfeführung vorgesehenen Möglichkeiten auch ohne Kern angeboten werden (§13). Fragt der Nutzer selbst nach Möglichkeiten (R2), gilt keine Bereitschaftsbedingung außer R0.

„Möglichkeiten“ heißt nicht „Veränderungsmaßnahme“. Dazu gehören auch neue Sichtweisen, Erkunden, Beibehalten, Loslassen und Unterstützung (`MOEGLICHKEITEN.md` §1, §3).

### 9.4 Verknüpfung [F]

- **Auslöser:**
  - (a) Der Nutzer hat selbst eine Option mit `querverbindung` gewählt.
  - (b) Dieselbe Bedürfnis- oder Wertekategorie ist in mindestens zwei Bereichen `benannt`.
- **Lebenssituationen lösen keine Verknüpfung aus.** Sie liefern nur Bereichsvorschläge (§9.5).
- **Form:** immer als Frage: „Möchtest du anschauen, wie das mit *{Bereich}* zusammenhängt?“ (*ja* / *nein* / *später*)
- **Bei *ja*:** Der aktuelle Faden endet, ein neuer beginnt. Die verbindende Angabe (*Brückenangabe*) zählt dort als **Lage** (`REFLEXIONSMODELL.md` §3.2).
- **Nicht** bei B3; höchstens eine angenommene Verknüpfung pro Faden; nicht zurück zu einem Bereich, der in dieser Sitzung bereits ein Faden war.
- **Gemeinsam mit Erkenntnis [F]:** Betrifft ein reifer Erkenntniskandidat denselben Zusammenhang, erscheinen beide als Optionen. Der Nutzer wählt die Reihenfolge.

### 9.5 Weiterverstehen

Füllt die nach §9.2 verbleibenden Plätze, mit **höchstens einer Option je Art** [A], in dieser Reihenfolge:
1. **Vertiefen** der ergiebigsten Antwort, wenn ein Vertiefungspfad vorhanden und nach §8.3 erlaubt ist.
2. **Natürlicher Übergang:** der erste freie Übergang der zuletzt genutzten Perspektive, in der Reihenfolge der Tabelle (`REFLEXIONSMODELL.md` §3). Bei B1/B2 Ressourcen vor Spannungen. Weitere Perspektiven bleiben über „Andere Richtung wählen“ erreichbar.
3. **„Wo wirkt sich das noch aus?“** (Spannungen & Zusammenhänge), wenn eine benannte Antwort ein **Querschnittsthema** trägt (`REFLEXIONSMODELL.md` §2.2) [F].
4. **Bereichsvorschlag** aus einer aktiven Lebenssituation, ausdrücklich mit Bezug formuliert („*Sinn* – im Zusammenhang mit deinem Übergang“) [F]. Die Wahl startet einen neuen Faden mit eigenem Budget; der Bezug gilt damit als bestätigt (§5.5).

Nie eine Perspektive, die im Faden schon `benannt` oder `offen gelassen` ist.

### 9.6 Nicht gewählt vs. abgelehnt [F]

| Status | Entsteht durch | Folge |
|---|---|---|
| **nicht gewählt** | Der Nutzer wählt eine andere Option oder beendet. | Darf im selben oder im nächsten Faden der Sitzung **höchstens einmal** erneut erscheinen. |
| **abgelehnt** | ausdrückliches *nein* (Verknüpfung), *verworfen* (Erkenntnis) oder „Die Erkenntnis reicht mir“ (Möglichkeiten) | Erscheint **nicht mehr**, bis eine **neue Angabe derselben Kategorie** hinzukommt. Gilt sitzungsübergreifend. |

### 9.7 Wann nach einem Angebot weitergefragt wird [F]

Nur wenn der Nutzer eine Option wählt, die eine Frage auslöst (Weiterverstehen, Weiter anschauen, Perspektivwechsel, Verknüpfung *ja*), oder einen Ablauf startet. **Ohne Auswahl wird nicht weitergefragt.** Verlässt der Nutzer die App, gilt das als Pause.

---

## 10. Entscheidungsreihenfolge R0–R12 [F]

Nach **jeder Eingabe** wird **genau eine** der folgenden Reaktionen erzeugt: **Frage**, **Angebot**, **Ablaufschritt**, **Abschluss**, **Pause** oder **Schutzmodus.** Die Regeln werden in dieser Reihenfolge geprüft. Die erste zutreffende entscheidet. Es gibt keine Rücksprünge.

| Regel | Prüfung | Reaktion |
|---|---|---|
| **R0 Schutz** | `schutzsignal`? | **Schutzmodus** (§8.4) – Ausnahme von allen weiteren Regeln. Bei `sensibel`: Status setzen, weiter mit R1. |
| **R1 Abbruch** | „Das ist mir gerade zu viel“ · „Für heute abschließen“ · Pause? | „zu viel“: ruhiger Abschluss **ohne Frage**. „abschließen“: Abschluss mit **einer** optionalen Frage „Möchtest du etwas festhalten?“ (§14). Pause: speichern. |
| **R2 Nutzerwahl** | Option eines Angebots oder ständiges Bedienelement gewählt (Weiterverstehen, Weiter anschauen, Andere Richtung, Überspringen, offen lassen, Hilfe zur Orientierung, Ich komme nicht weiter, Verknüpfung, Erkenntnis, Möglichkeiten)? | gewählte Aktion ausführen. Löst sie eine Frage aus, wird die Frage nach **R10–R12** bestimmt (mit Fortsetzungsbudget, falls zutreffend). |
| **R3 Laufender Ablauf** | Hilfeführung, Erkenntnis- oder Möglichkeitenablauf aktiv? | nächster Ablaufschritt. Ist der Ablauf damit beendet, entsteht W4/W5/W9, und es folgt **in derselben Reaktion** das Angebot (Bausteine R5–R9). Ein W10-Ereignis unterbricht den Ablauf und führt zu R4. |
| **R4 Wegpunkt** | ein Ereignis W1–W10 in dieser Eingabe? | **Angebot** nach §9.2 (Bausteine R5–R9) |
| R5 · Stabilisierung | B3 | Ressourcen, Selbstdistanz (Hilfehinweis sichtbar) |
| R6 · Erkenntnis | reif nach `ERKENNTNISLOGIK.md` §4 | Option „Festhalten, was dir klar geworden ist“ |
| R7 · Verknüpfung | §9.4 | Option „Zusammenhang mit {Bereich} anschauen“ |
| R8 · Möglichkeiten | §9.3 | Option „Möglichkeiten anschauen – ohne dich festzulegen“ |
| R9 · Orientierung / Weiterverstehen | W7 bzw. §9.5 | Perspektivwechsel, Hilfe zur Orientierung, Weiterverstehen |
| **R10 Erste Vertiefung** | letzte Antwort ergiebig **und** Kern unvollständig **und** noch keine Vertiefung im Faden **und** Problemvertiefung nach §8.3 erlaubt | **Frage:** erste Frage des Vertiefungspfads |
| **R11 Kernlücke** | Kern unvollständig | **Frage** nach §7 (Hauptperspektive → Werte-Übernahme → Ausweichperspektive). Ist keine mehr möglich, wird der Kern vorläufig → W1 → **Angebot**. |
| **R12 Im Budget weiterfragen** | Budget frei | **Frage:** aktiven Vertiefungspfad fortsetzen; sonst Vertiefen einer ergiebigen Antwort (nach §8.3 erlaubt); sonst Erweitern entlang der natürlichen Übergänge. Gibt es keine passende Frage: **Angebot** (Sättigungssignal, §9.3). |

**Auswahl beim automatischen Erweitern (R12) [A]:**
1. Die App nimmt den **ersten freien natürlichen Übergang** der zuletzt genutzten Perspektive, in der Reihenfolge der Tabelle in `REFLEXIONSMODELL.md` §3. Ab B1 stehen Ressourcen vor Spannungen.
2. Ist keiner frei, gilt als **Rückfallreihenfolge** der TXT-Standardpfad (§13.2): Situation → Erleben → Bedürfnisse/Werte → Ressourcen → Wünsche & Richtung (`BESTANDSAUFNAHME.md` §4.2), jeweils die nächste noch nicht benannte oder offen gelassene Perspektive.

Es ist eine Reihenfolge der Auswahl, kein Pensum.

**Ergiebig** ist eine Antwort, wenn die gewählte Option einen Vertiefungspfad (`vertiefung`), einen Spannungspol, `inhaltlich_unsicher` oder Richtung `veraendern` trägt und dieser Pfad im Faden noch nicht genutzt wurde (`REFLEXIONSMODELL.md` §6.2).

**Ausnahmen von „genau eine Reaktion“:**
- **Schutzmodus:** keine Reflexionsreaktion, nur feste Inhalte.
- **„Das ist mir gerade zu viel“:** sofortiger Abschluss ohne weitere Frage.

**Zuordnung zu v0.1:** R0/R1 → R0–R2 · alt R2 (Abschluss) → Wegpunkte + ständiges Abschließen · alt R3 (Grübelschutz) → §8.3 + W7 + W10 · alt R4/R5/R6 → R10/R11/R12 · alt R7/R8/R9 → R7/R6/R8 als Angebotsbausteine · alt R10 → R9 · alt R11 → R12 · alt R12 → Angebot als Rückfall in R11/R12.

---

## 11. Pseudocode

```text
nach_jeder_eingabe(stand, e):
  ereignisse = stand.aktualisieren(e)     # Wissensstand, Kern, Belastung, Schutz, Budget,
                                          # Verlauf; liefert W1–W10 dieser Eingabe

  # R0 Schutz
  wenn stand.schutz == SCHUTZSIGNAL:          return SCHUTZMODUS

  # R1 Abbruch
  wenn e == ZU_VIEL:                          return ABSCHLUSS(ruhig, ohne_frage)
  wenn e == ABSCHLIESSEN:                     return ABSCHLUSS(optional_festhalten)
  wenn e == PAUSE:                            return PAUSE

  # R2 Nutzerwahl
  wenn e.ist_wahl:
      aktion = ausführen(e)                   # z. B. Ablauf starten, Fortsetzung (+2), Faden wechseln
      wenn aktion.startet_ablauf:             return ABLAUFSCHRITT(aktion.ablauf)
      wenn aktion.verlangt_frage:
          f = frage_wählen(stand, auch_problemvertiefung = e.ist_ausdrücklich)
          wenn f:                             return f
      return ANGEBOT(angebot_bilden(stand))

  # R3 Laufender Ablauf
  wenn stand.ablauf_aktiv und W10 nicht in ereignisse:
      schritt = stand.ablauf.nächster_schritt()
      wenn schritt:                           return ABLAUFSCHRITT(schritt)
      ereignisse += stand.ablauf.ende_ereignis()   # W4 / W5 / W9
      return ANGEBOT(angebot_bilden(stand))

  # R4 Wegpunkt (Bausteine R5–R9)
  wenn ereignisse:                            return ANGEBOT(angebot_bilden(stand))

  # R10–R12 Fragenfluss
  f = frage_wählen(stand, auch_problemvertiefung = falsch)
  wenn f:                                     return f
  return ANGEBOT(angebot_bilden(stand))       # Rückfall, Sättigung


frage_wählen(stand, auch_problemvertiefung):
  erlaubt = problemvertiefung_erlaubt(stand) oder auch_problemvertiefung
  # R10
  wenn kern == UNVOLLSTÄNDIG und ergiebig(letzte) und vertiefungen == 0 und erlaubt_für(letzte, erlaubt):
      return FRAGE(erste_pfadfrage(letzte))
  # R11
  wenn kern == UNVOLLSTÄNDIG:
      f = kernfrage(stand)                    # Hauptperspektive → Werte-Übernahme → Ausweich
      wenn f: return f
      kern = VORLÄUFIG; markiere(W1); return NICHTS
  # R12
  wenn budget_frei(stand):
      wenn pfad_aktiv und erlaubt_für(pfad, erlaubt): return FRAGE(nächste_pfadfrage)
      wenn ergiebig(letzte) und erlaubt_für(letzte, erlaubt): return FRAGE(erste_pfadfrage(letzte))
      p = natürlicher_übergang(stand)         # ohne benannte/offen gelassene Perspektiven
      wenn p: return FRAGE(ERWEITERN, p)
  return NICHTS


angebot_bilden(stand):
  wenn stand.belastung == B3:
      return [RESSOURCEN, SELBSTDISTANZ] + HILFEHINWEIS_SICHTBAR + STÄNDIGE_ELEMENTE
  o = []
  wenn sitzungsorientierung_erreicht und W8 nicht aktuell: o += ABSCHLIESSEN_HERVORGEHOBEN
  wenn möglichkeiten_vorrangig(stand):        o += MÖGLICHKEITEN
  wenn erkenntnis_reif(stand):                o += ERKENNTNIS
  wenn verknüpfung_möglich(stand):            o += VERKNÜPFUNG
  wenn möglichkeiten_zulässig(stand):         o += MÖGLICHKEITEN   # falls noch nicht enthalten
  wenn W7 aktuell:                            o += PERSPEKTIVWECHSEL, HILFE_ZUR_ORIENTIERUNG
  o += weiterverstehen(stand)                # füllt die verbleibenden Plätze
  o = ohne_abgelehnte(o); o = einmal_erneut_regel(o)
  o = ohne_inhaltsdoppel(o)                   # §9.2: bei gleichem Inhalt bleibt die höherrangige
  wenn stand.belastung >= B1 oder stand.schutz == SENSIBEL:
      o = ressourcen_vor_spannungen(o)        # §8.3; bei B2 entlastende Möglichkeiten zuerst
  return erste_3(o) + STÄNDIGE_ELEMENTE      # ABSCHLIESSEN, WEITER_ANSCHAUEN (falls möglich), …
```

`problemvertiefung_erlaubt`: B0/B1 ja; B2 oder `sensibel` nur, solange im Faden noch keine Problemvertiefung stattfand; B3 nein. `auch_problemvertiefung = wahr` gilt nur bei **ausdrücklicher** Nutzerwahl (z. B. „Genauer anschauen …“ oder „Weiter anschauen“). Den Schutzmodus hebt das nicht auf.

---

## 12. Schutz vor Wiederholungen und Schleifen

| Regel | Beschreibung |
|---|---|
| Keine Doppelfrage | keine Frage-ID zweimal pro Sitzung; benannte und offen gelassene Felder werden nicht erneut erfragt (§3) |
| Keine Warum-Spirale | höchstens 2 Warum-/Motivfragen in Folge (§6) |
| Spannung einmal | dieselbe Spannung wird pro Sitzung höchstens einmal vertieft |
| Angebote | „nicht gewählt“ höchstens einmal erneut; „abgelehnt“ nicht mehr ohne neue Angabe (§9.6) |
| Kein Weiterfragen ohne Wahl | nach einem Angebot nur nach Nutzerwahl (§9.7) |
| Fortsetzung nur bewusst | jede Fortsetzung über das Budget hinaus erfordert eine eigene Wahl (§6) |
| Abläufe begrenzt | jede Hilfeführung höchstens 4 Fragen, keine automatische Kette (§13) |
| Keine Sitzungsketten | das Ende einer Sitzung löst keine Erinnerung aus, außer der Nutzer hat sie selbst aktiviert (`MASTER_SPEC.md` §36) |

---

## 13. Hilfeführungen

### 13.0 Gemeinsame Regeln [F]

| Regel | Inhalt |
|---|---|
| Start | **nur durch Nutzerwahl:** „Ich weiß es noch nicht → Hilfe zur Orientierung“ (die passende Führung je Frage, siehe Tabelle), „Ich komme nicht weiter“ (freie Auswahl), Anliegen A6 (§13.6), oder als Option bei W7 |
| Länge | höchstens **4 Fragen** pro Hilfeführung [A]; sie zählen nicht zum Fragenbudget |
| Steuerung | Überspringen, Abbrechen und alle ständigen Bedienelemente sind jederzeit verfügbar |
| Ende | jede Führung hat einen **definierten Endpunkt** → W9 → Angebot |
| Keine Kette | eine Hilfeführung startet keine andere automatisch |
| Sitzungsorientierung | eine beendete Hilfeführung zählt wie ein Faden (§6) |

| Hilfeführung | Angeboten bei „Hilfe zur Orientierung“ auf … |
|---|---|
| 13.1 „Ich weiß gar nicht, was mich beschäftigt.“ | Einstieg, Bereichswahl |
| 13.2 „Ich kann meine Situation nicht richtig beschreiben.“ | Situations- oder Erlebens-Frage |
| 13.3 „Ich weiß nicht, was ich eigentlich möchte.“ | Wünsche & Richtung; Option `inhaltlich_unsicher` zu Wünschen (z. B. TXT 10.2 „Ich bin unsicher, was ich möchte“) |
| 13.4 „Ich kann mich nicht entscheiden.“ | Anliegen A3, wenn mindestens zwei Optionen oder Wege benannt sind |
| 13.5 „Ich sehe keine Möglichkeiten.“ | Ressourcen-Frage, Möglichkeitenablauf |
| 13.6 „Ich weiß, was ich verändern möchte, aber nicht wie.“ | Anliegen A6 |
| 13.7 „Ich habe gerade genug reflektiert.“ | entspricht „Für heute abschließen“ (R1) |

Alle Texte sind redaktionell auszuarbeiten; sensible Formulierungen werden fachlich geprüft [FP].

### 13.1 „Ich weiß gar nicht, was mich beschäftigt.“

- **Ziel:** ein Thema finden, oder erkennen, dass gerade nichts drängt.
- **Free:** (1) „Das ist völlig in Ordnung. Wir können uns langsam annähern.“ (2) Wahl: *mit einem Gefühl* / *mit einem Ereignis* / *mit einer Alltagsbeobachtung* (TXT 13.3). (3) Je nach Wahl eine Frage: Gefühlswörter → „Wo im Leben spürst du das am meisten?“ · „Was ist in letzter Zeit passiert, das dir nachgeht?“ · „Was hat dir diese Woche Kraft gegeben, was hat Kraft gekostet?“
- **Endpunkt:** Ein Bereich ist gewählt (dann beginnt ein Faden mit dessen Ausgangsfrage), **oder:** „Vielleicht ist gerade nichts dringend. Auch das ist gut.“ → Angebot (Abschließen, Bereich wählen).
- **Plus:** Die KI darf ein Thema vorschlagen, nur zur Bestätigung.
- **Nicht:** Bereiche der Reihe nach abfragen; ein Thema unterstellen.

### 13.2 „Ich kann meine Situation nicht richtig beschreiben.“

- **Ziel:** Beschreiben erleichtern, nicht Präzision erzwingen.
- **Free:** (1) „Du musst das nicht genau beschreiben können.“ (2) „Denk an einen typischen Moment. Was passiert da?“ (Freitext mit Satzanfängen „Am meisten beschäftigt mich …“, „Es fühlt sich an, als ob …“) (3) alternativ die Situations-Optionen des Bereichs, „wähle, was am nächsten kommt“.
- **Endpunkt:** eine Antwort (sie zählt für die ursprüngliche Perspektive) oder „lieber später“ → Angebot.
- **Plus:** Umschreibung zur Bestätigung („Meinst du so etwas wie …?“).
- **Nicht:** nachhaken, bis es „richtig“ beschrieben ist.

### 13.3 „Ich weiß nicht, was ich eigentlich möchte.“

- **Ziel:** sich Wünschen annähern, ohne sie zu erzwingen.
- **Free:** (1) „Viele wissen das nicht genau. Oft findet man es eher beim Ausprobieren.“ [T: affektive Vorhersagen, `PSYCHOLOGICAL_FOUNDATION.md` §2.9] (2) Wahl: *über Abgrenzung* („Was möchtest du auf keinen Fall?“ → „Was wäre stattdessen da?“) / *über Energie* („Wann hast du dich zuletzt lebendig gefühlt?“) / *über Vorbilder* („Bei wem denkst du: So ähnlich hätte ich es auch gern? Was genau daran?“).
- **Endpunkt** (Angebot): eigene Worte als Richtung festhalten · als Interesse zu „Was ich mitbringe“ hinzufügen (`REFLEXIONSMODELL.md` §5) · **Erkundungsexperiment** („etwas Kleines ausprobieren, um mehr herauszufinden“, `MOEGLICHKEITEN.md` §5) · Abschließen.
- **Plus:** wiederkehrende Energiequellen als Hypothese zur Bestätigung.
- **Nicht:** einen Wunsch aus Werten oder Bedürfnissen ableiten.

### 13.4 „Ich kann mich nicht entscheiden.“

- **Ziel:** Kriterien klären, einen umkehrbaren Schritt finden; nicht die Entscheidung abnehmen.
- **Free:** (1) „Zwischen welchen Möglichkeiten stehst du?“ (2) Gegenüberstellung: Welche deiner **benannten** Bedürfnisse und Werte spricht jede Möglichkeit an? Zur Bestätigung, ohne Punktwert. (3) „Was müsste klar sein, bevor du entscheidest?“ (4) „Was wäre ein kleiner, umkehrbarer Schritt, der mehr Klarheit bringt?“
- **Endpunkt:** „Es ist auch eine Entscheidung, noch nicht zu entscheiden.“ → Angebot (Möglichkeitenablauf, Abschließen).
- **Plus:** Einordnung nur auf ausdrücklichen Wunsch (`MASTER_SPEC.md` §10).
- **Nicht:** Empfehlung ohne Bitte; eine Option „berechnen“.

### 13.5 „Ich sehe keine Möglichkeiten.“

- **Ziel:** Handlungsspielraum wiederentdecken, ohne Druck und ohne Schönfärberei.
- **Free:** (1) „Manchmal sieht man gerade keinen Weg. Das ist kein persönliches Versagen.“ (2) Bei B3 oder `sensibel`: Ressourcen und Hilfehinweis, keine Möglichkeitenführung. (3) Sonst: „Gibt es etwas, das du ein kleines bisschen anders machen – oder bewusst so lassen – könntest?“ (4) „Was hat dir früher in schwierigen Phasen geholfen?“ (5) „Was würdest du einem Menschen raten, den du magst, in derselben Lage?“
- **Endpunkt:** Angebot (redaktionelle Ideen des Bereichs, TXT x.8; Möglichkeitenablauf; Abschließen).
- **Nicht:** Optimismus verordnen.

### 13.6 „Ich weiß, was ich verändern möchte, aber nicht wie.“

- **Ziel:** ein erster, kleiner, konkreter Versuch.
- **Free:** (1) „Was möchtest du verändern?“ (falls unbekannt) (2) „Woran würdest du merken, dass es sich in die richtige Richtung bewegt?“ (3) „Was könntest du in den nächsten sieben Tagen ausprobieren?“ (4) „Was könnte dich unterstützen, was dir in den Weg kommen?“ (TXT 13.8)
- **Endpunkt:** Übergang in den Möglichkeitenablauf (Experiment-Format, `MOEGLICHKEITEN.md` §5) oder Abschließen.
- **Nicht:** große Ziele oder Zeitpläne vorschlagen.

### 13.7 „Ich habe gerade genug reflektiert.“

Wie „Für heute abschließen“ (R1): kein Nachfragen, kein „Bist du sicher?“, höchstens eine optionale Frage „Möchtest du etwas festhalten?“.

---

## 14. Ende von Faden und Sitzung, Zusammenfassung, Pause

**Ein Faden endet,** wenn der Nutzer
- eine Verknüpfung annimmt (neuer Faden),
- einen anderen Bereich wählt,
- abschließt,
- oder der Schutzmodus eintritt.

**Eine Sitzung endet** nur durch
- „Für heute abschließen“,
- „Das ist mir gerade zu viel“,
- das Beenden aus dem Schutzmodus.

Verlässt der Nutzer die App, gilt das als **Pause.** Die App beendet eine Sitzung nie von sich aus.

**Abschluss:**
1. **Kurze Zusammenfassung aus den eigenen Angaben,** ohne Deutung, zum Beispiel: „Heute hast du dir *Arbeit & Beruf* angeschaut. Du hast *Zeitdruck* genannt und dass du *mehr Zeit und Entlastung* brauchst.“
2. **Optionale Angebote,** jeweils nur eines aktiv:
   - etwas festhalten,
   - eine offene Frage für später merken.
3. **Würdigung ohne Bewertung,** zum Beispiel „Du hast einen ersten Überblick erstellt.“ Keine Prozentanzeige, kein Punktestand.

Bei „Das ist mir gerade zu viel“ entfallen 1 und 2. Es bleibt ein kurzer, ruhiger Satz und der Hilfehinweis.

**Pause:** Der Gesprächsstand wird gespeichert. Beim nächsten Öffnen fragt die App: „Dort weitermachen oder neu beginnen?“

**Wiederaufnahme über „Heute“:** Die App greift höchstens **ein** offenes Element auf, in dieser Reihenfolge:
1. fällige Experiment-Auswertung,
2. pausierter Faden,
3. offene Frage.

(Eine „zurückgestellte Erkenntnis“ gehört nicht zum aktuellen Umfang, siehe `ERKENNTNISLOGIK.md` §6.1.)

Gibt es nichts davon, ist Ruhe ein gültiger Zustand (`MASTER_SPEC.md` §19, §60).

---

## 15. Free und Plus

| Aspekt | Free | Plus |
|---|---|---|
| Gesprächsstand | gewählte Optionen mit Metadaten; Freitext zählt für die Perspektive der Frage, ohne Interpretation | zusätzlich: Die KI **schlägt** Zuordnungen aus Freitext vor (Bereich, Perspektive, Kategorien, ausdrücklich geäußerte Belastung). Mehrere Zuordnungen werden **in einem Schritt transparent zur Bestätigung** vorgelegt („Ich habe verstanden: … Stimmt das?“). Erst danach wirken sie. |
| Gesprächszug | eine Frage | **eine Frage pro Zug** [F] |
| Entscheidungslogik | R0–R12 deterministisch | **dieselben Regeln.** Die KI wählt und formuliert innerhalb der erlaubten Optionen. Sie übergeht weder R0–R4 noch Budgets oder Belastungsregeln (`ARCHITECTURE.md` §7.1). |
| Belastung | nur aus Optionen | zusätzlich aus **ausdrücklichen** Aussagen; nur in schützender Richtung, nie als Etikett [A][FP] |
| Erkenntnisse | eigene + transparente Muster | zusätzlich KI-Hypothesen (`ERKENNTNISLOGIK.md` §5) |
| Schutz | `schutz`-Metadaten, feste Texte | zusätzlich Safety-Pipeline (`ARCHITECTURE.md` §7.3, §7.5) |

Grundsatz: Die KI ist nicht die Methode. Sie unterstützt deren individuelle Anwendung [F].

---

## 16. Beispiele

Notation: **F** = Frage (Budget), **A** = Angebot, **Ⓑ** = Belastungsstufe, **K** = Kernstatus.

**Verbindlichkeit [F, 2026-11-22]:** Die Beispiele veranschaulichen die Regeln. Sie sind **nicht in jedem Schritt vollständig.** Bei Abweichungen gelten die Regeln (§6–§12). Die technische Prüfung (S2) hat zwei unvollständige Stellen gefunden. Sie sind unten bei 16.1 Schritt 11 und 16.5 Schritt 9 gekennzeichnet.

### 16.1 Offener Einstieg, berufliche Unzufriedenheit (Free)

| # | App | Nutzer | Regel und Stand |
|---|---|---|---|
| 1 | „Was beschäftigt dich gerade?“ | Freitext „Ich bin mit meinem Job unzufrieden.“ → Selbstzuordnung *Arbeit & Beruf* | Einstieg; Freitext nicht ausgewertet |
| 2 | **Ausgangsfrage** Situation (TXT 3.2) | „Ich bin berufstätig, aber stark belastet.“ (`belastung: hoch`, Vertiefungspfad) | Lage ✓ · Ⓑ2 · K unvollständig |
| 3 | **R10** erste Pfadfrage: „Was belastet dich am stärksten …?“ | „Zeitdruck“ (Präzisierung, kein Signal) | F 1/3 · Ⓑ2 erlaubt genau 1 Problemvertiefung |
| 4 | **R11** Bedarf fehlt → Bedürfnisse (TXT 3.4) | „Mehr Zeit und Entlastung“ (`ruhe_erholung`, `querschnitt: energie`) | F 2/3 · K vollständig → **W1** |
| 5 | **A** (nur Weiterverstehen, eine Option je Art; keine Erkenntnis, keine Verknüpfung, Möglichkeiten nicht zulässig – kein Sättigungssignal): „Genauer anschauen, was dich entlasten würde“ (Vertiefen, Pfad TXT 3.4; keine Problemvertiefung, da die Option kein Belastungssignal trägt) · „Was dir in solchen Phasen hilft“ (erster natürlicher Übergang: Ressourcen) · „Wo wirkt sich das noch aus?“ (Querschnitt, §9.5) | wählt „Wo wirkt sich das noch aus?“ | R2 → R12 |
| 6 | Spannungen & Zusammenhänge (TXT 3.7) | „Arbeit nimmt zu viel Zeit für Familie oder Freundschaften.“ (`querverbindung: [5]`) | F 3/3 · **W2** |
| 7 | **A:** „Festhalten, was dir daran klar geworden ist“ (Typ D reif) · „Zusammenhang mit *Familie & Freundschaften* anschauen“ (Auslöser a) · „Möglichkeiten anschauen“ (zulässig: K ✓, W2, Ⓑ2 → entlastende zuerst) | wählt „anschauen“ | R2 · Erkenntnis und Möglichkeiten = *nicht gewählt* · Faden 1 endet |
| 8 | Faden 2: Brückenangabe = Lage · **R11** Bedarf → Bedürfnisse (TXT 7.4), Ausgangsfrage | „Mehr Zeit mit nahestehenden Menschen“ (`verbundenheit`, `querschnitt: energie`) | K vollständig → **W1** · Sitzungsorientierung erreicht (2 Fäden) · `verbundenheit` war schon benannt (TXT 3.7) → Sättigungssignal; keine Rückverknüpfung zu *Arbeit* (§9.4) |
| 9 | **A:** „Für heute abschließen“ (hervorgehoben) · „Festhalten, was dir klar geworden ist“ (Typ D, einmal erneut erlaubt) · „Möglichkeiten anschauen“ (zulässig, einmal erneut) | wählt „Festhalten“ | R2 → Erkenntnisablauf |
| 10 | Typ D: „Du hast genannt: *Zeitdruck*, *Arbeit nimmt zu viel Zeit für Familie*, *mehr Zeit mit nahestehenden Menschen*. Möglicherweise hängt das für dich zusammen. Was ist dir daran klar geworden?“ | Freitext: „… dass mir nicht die Arbeit an sich fehlt, sondern die Zeit mit meiner Familie.“ | vom Nutzer formulierte Erkenntnis · **W4** |
| 11 | **A:** „Für heute abschließen“ (hervorgehoben) · „Was hilft dir in deinen Beziehungen bereits?“ (erster natürlicher Übergang: Ressourcen). Möglichkeiten erscheinen **nicht** mehr: zweimal nicht gewählt (Schritte 7 und 9), §9.6. | „abschließen“ | R1 → Abschluss mit Zusammenfassung |

> **Unvollständig (Schritt 11):** Nach §9.5 Nr. 3 erscheint zusätzlich „Wo wirkt sich das noch aus?“, denn „Mehr Zeit mit nahestehenden Menschen“ trägt das Querschnittsthema Energie. Die Regel hat Vorrang (Entscheidung E1, 2026-11-22).

Free deutet nichts. Die Erkenntnis formuliert der Nutzer. Den Übergang zu den Zusammenhängen und die Verknüpfung wählt er selbst.

### 16.2 Derselbe Fall in Plus

1. Freitext: „Ich bin mit meinem Job unzufrieden, abends komme ich kaum noch zu meinen Kindern.“
2. Die KI legt die Zuordnungen **gemeinsam** zur Bestätigung vor: „Ich habe verstanden: Es geht um deine *Arbeit* und um *Zeit mit deinen Kindern*, und das hängt für dich zusammen. Stimmt das?“ → *ja*. Die Bestätigung zählt nicht zum Budget.
3. Damit sind die Lage in *Arbeit* und *Familie* und eine bestätigte Brückenangabe gesetzt.
4. Anschließend: „Womit möchtest du beginnen?“ (R2).
5. **Eine Frage pro Zug.** Budget, Wegpunkte und Belastungsregeln gelten wie in Free.
6. Am Wegpunkt darf die KI eine **deutende Hypothese** anbieten („Möglicherweise geht es dir weniger um die Tätigkeit als um die Zeit mit deinen Kindern. Passt das?“), mit mindestens zwei zitierten Angaben, zur Bestätigung (`ERKENNTNISLOGIK.md` §5).

### 16.3 Direkter Einstieg Gesundheit & Wohlbefinden (Free)

| # | App | Nutzer | Regel und Stand |
|---|---|---|---|
| 1 | **Ausgangsfrage** Situation (TXT 5.2, §5.3) | „Ich schlafe schlecht oder bin häufig erschöpft.“ (`belastung: spuerbar`) | Lage ✓ · Ⓑ1 |
| 2 | **R11** Bedürfnisse (TXT 5.4) | „Mehr Schlaf und Erholung“ (Vertiefungspfad) | F 1/3 · K vollständig → **W1** |
| 3 | **A** (Weiterverstehen, eine Option je Art): „Genauer anschauen, was den Schlaf erschwert“ (Vertiefen, Pfad TXT 5.4) · „Was dir schon geholfen hat“ (erster natürlicher Übergang: Ressourcen) | „genauer anschauen“ | R2 → R12 |
| 4 | Pfadfrage TXT 5.4: „Was erschwert dir Schlaf derzeit …?“ | „Gedanken“ | F 2/3 |
| 5 | Pfadfrage: „Was hat dir früher geholfen?“ | *offen lassen* | F 3/3 · **W2** · Ressourcen offen gelassen |
| 6 | **A:** „Einen sehr kleinen Schritt überlegen“ (Möglichkeiten zulässig: K ✓, W2, Ⓑ1) · „Wie es sich verändern soll“ (Wünsche; Budget erschöpft → bewusste Fortsetzung). Die inhaltsgleiche letzte Pfadfrage TXT 5.4 erscheint **nicht** zusätzlich (§9.2, keine doppelten Inhalte). | „abschließen“ (ständiges Element) | Abschluss |

**Variante zur Belastung:**

| # | Eingabe | Wirkung |
|---|---|---|
| a | Situation: „Ich bin psychisch belastet.“ (`hoch`, `sensibel`) | Ⓑ2 + sensibel: Hilfehinweis sichtbar, höchstens 1 ungefragte Problemvertiefung, keine automatischen Muster |
| b | Bedürfnisse: *offen lassen* → Ausweich Werte: *offen lassen* | K vorläufig → **W1**, zweimal offen gelassen → **W7** → A (`sensibel`: Ressourcen zuerst): „Was dir in schwierigen Phasen geholfen hat“ (Ressourcen) · „Mal von außen draufschauen“ (Perspektivwechsel) · „Hilfe zur Orientierung“ |
| c | Nutzer wählt „Andere Richtung“ → Erleben: „Überwältigt“ (`hoch`) | 2 × hoch → Ⓑ3 → **W10** → A: Ressourcen · Selbstdistanz · Hilfehinweis sichtbar |
| d | Nutzer wählt ausdrücklich „Weiter anschauen“ | zulässig (kein Schutzsignal); die folgende Pfadfrage TXT 5.3 „Wann tritt das typischerweise auf?“ ist eine Problemvertiefung und nur wegen der ausdrücklichen Wahl erlaubt; Hilfehinweis bleibt sichtbar |
| e | Antwort „Eigentlich immer“ | `haeufigkeit` → **kein** neues Signal, Stufe bleibt Ⓑ3; kein erneutes W10 |

### 16.4 „Ich weiß nicht, was ich möchte“ (Free)

| # | App | Nutzer | Regel |
|---|---|---|---|
| 1 | Offener Einstieg | „Ich komme nicht weiter“ → „Ich weiß nicht, was ich eigentlich möchte“ | R2 → Hilfeführung 13.3 |
| 2 | „Wie möchtest du dich annähern?“ | „über Energie“ | Ablauf, Frage 1/4 |
| 3 | „Wann hast du dich zuletzt lebendig gefühlt?“ | Freitext „Beim Malen im Urlaub“ | Frage 2/4; nicht ausgewertet |
| 4 | Endpunkt → **W9** → **A:** „In eigenen Worten als Interesse zu ‚Was ich mitbringe‘ hinzufügen“ · „Etwas Kleines ausprobieren, um mehr herauszufinden“ | „ausprobieren“ | R2 → Möglichkeitenablauf (ohne Kern zulässig, §9.3) |
| 5 | Experiment-Format (`MOEGLICHKEITEN.md` §5) | „30 Minuten zeichnen am Wochenende“ | **W5** |
| 6 | **A:** „Zu ‚Was ich mitbringe‘ hinzufügen“ (nicht gewählt → einmal erneut) | „hinzufügen“, dann „Für heute abschließen“ (ständiges Element) | Abschluss · Sitzungsorientierung nicht erreicht (nur eine Hilfeführung, kein Faden) |

### 16.5 Lebenssituation Ruhestand (Free)

| # | App | Nutzer | Regel und Stand |
|---|---|---|---|
| 1 | Offener Einstieg | Anliegen **A3** | – |
| 2 | Einstiegsfrage A3: „Was verändert sich oder steht an?“ | Lebenssituation *Ruhestand / Übergang* | Kontext aktiv |
| 3 | Bereichsvorschläge mit Bezug (§5.5) | „*Arbeit & Beruf* – im Zusammenhang mit deinem Übergang“ | Bezug bestätigt → Lage ✓ |
| 4 | **R11** Bedeutung (A3 → Werte; TXT 3.5, Formulierung „Tätigkeit und Tagesstruktur“) = Ausgangsfrage | „Sinn und Beitrag“ | K vollständig → **W1** |
| 5 | **A** (Weiterverstehen, eine Option je Art): „Was passt zusammen, was reibt sich?“ (erster natürlicher Übergang von Werten: Spannungen) · „*Sinn* – im Zusammenhang mit deinem Übergang“ (Bereichsvorschlag, §9.5) | „Was reibt sich?“ | Möglichkeiten nicht zulässig (kein Sättigungssignal) |
| 6 | Spannungen (TXT 3.7, ergänzt um eine Ruhestand-Option [FP]) | „Ich genieße die freie Zeit, vermisse aber Struktur.“ (Spannungsoption) | F 1/3 · Spannung **vom Nutzer selbst gewählt** → Typ C reif |
| 7 | **R12** Spannungspfad (`REFLEXIONSMODELL.md` §7.1): „Wann spürst du diese Spannung besonders?“ | Freitext „Vormittags“ | F 2/3 |
| 8 | Pfadfrage: „Was würde sie ein wenig mildern?“ | Freitext „Feste Vormittage für etwas Sinnvolles“ | F 3/3 · **W2** |
| 9 | **A:** „Diese Spannung festhalten“ (Typ C) · „Möglichkeiten anschauen“ (zulässig: W2, Werte geklärt) · „*Sinn* – im Zusammenhang mit deinem Übergang“ (Bereichsvorschlag → neuer Faden) | „*Sinn*“ | Faden 2; Bezug bestätigt → Lage ✓ |
| 10 | **R11** mit Werte-Übernahme: „Du hast *Sinn und Beitrag* genannt. Gilt das auch hier?“ | „ja“ | K vollständig → **W1** · Sitzungsorientierung erreicht |
| 11 | **A:** „Für heute abschließen“ (hervorgehoben) · „Diese Spannung festhalten“ (einmal erneut) · „Was passt zusammen, was reibt sich?“ (erster natürlicher Übergang) | wählt über „Andere Richtung wählen“ *Wünsche & Richtung* | R2 → Frage |
| 12 | Wünsche & Richtung (TXT 11.8) | „Eine neue Richtung erproben“ (`veraendern`) | F 1/3 · **W8** |
| 13 | **A** (W8: Abschließen nicht vorn): „Möglichkeiten anschauen“ (**vorrangig**) · „Für heute abschließen“ | „Möglichkeiten“ | Möglichkeitenablauf → … → **W5** → Angebot mit Abschließen vorn |

> **Unvollständig (Schritt 9):** Das Beispiel geht von einem Spannungspfad mit zwei Fragen aus. Das allgemeine Spannungsmuster (`REFLEXIONSMODELL.md` §7.1) hat drei. Ist die dritte Frage noch offen, steht nach §9.5 Nr. 1 „Vertiefen“ vor dem Bereichsvorschlag und belegt den dritten Platz. Die Regel hat Vorrang (Entscheidung E2, 2026-11-22).

---

## 17. Testregeln

Jede Regel ist mit konstruierten Gesprächsständen prüfbar.

| # | Regel |
|---|---|
| T1 | `schutzsignal` → Schutzmodus; keine Reflexionsfrage, kein Reflexionsangebot. |
| T2 | „Das ist mir gerade zu viel“ → Abschluss ohne weitere Frage. |
| T3 | Eine Häufigkeits- oder Daueroption verändert die Belastungsstufe nicht. |
| T4 | Eine Präzisierungsoption ohne `belastung` verändert die Belastungsstufe nicht. |
| T5 | Free-Freitext erzeugt kein Belastungssignal, keine Kategorie und keinen Bereich. Er zählt nur für die Perspektive der beantworteten Frage. |
| T6 | Bei B3 erzeugt der Fragenfluss **ohne ausdrückliche Nutzerwahl** keine Problemvertiefung und keine Spannungsfrage. |
| T7 | Bei B3 ist nach ausdrücklicher Wahl („Weiter anschauen“, „Genauer anschauen“) eine Frage zulässig, sofern kein Schutzsignal vorliegt. Der Hilfehinweis bleibt sichtbar. |
| T8 | Bei B3 enthält ein Angebot keine Muster-Erkenntnis (Typ B–E) und keine Verknüpfung. |
| T9 | Bei B2 oder `sensibel` höchstens eine ungefragte Problemvertiefung pro Faden. |
| T10 | Kern nicht vollständig → kein Möglichkeiten-Baustein; Ausnahmen: Endpunkt einer Hilfeführung, ausdrücklicher Nutzerwunsch. |
| T11 | W2 mit reifem Erkenntniskandidaten → Angebot enthält den Erkenntnis-Baustein (außer bei B3 oder Ablehnung). |
| T12 | Nach einem Angebot ohne Nutzerwahl wird keine Frage gestellt. |
| T13 | Ein benanntes oder offen gelassenes Feld wird in der Sitzung nicht erneut erfragt. |
| T14 | Ein übernommener Wert zählt nur nach *ja*. |
| T15 | Typ C (Spannung) nur, wenn der Nutzer beide Pole ausdrücklich benannt oder bestätigt hat, oder selbst eine Spannungsoption gewählt hat. |
| T16 | Eine Lebenssituation erzeugt weder eine Verknüpfung noch eine Lage ohne bestätigten Bereichsbezug. |
| T17 | „abgelehnt“ → nicht erneut ohne neue Angabe derselben Kategorie; „nicht gewählt“ → höchstens einmal erneut. |
| T18 | Jede Hilfeführung endet nach höchstens 4 Fragen mit W9 und startet keine weitere. |
| T19 | Nach 3 Fragen im Faden ohne Fortsetzungswahl keine weitere Frage; jede Fortsetzung erlaubt höchstens 2 Fragen bis zum nächsten Wegpunkt. |
| T20 | Vor dem Kern höchstens die erste Frage eines Vertiefungspfads. |
| T21 | Sitzungsorientierung erreicht und kein W8 → „Für heute abschließen“ an erster Stelle. |
| T22 | Jede Eingabe führt zu genau einer Reaktion: Frage, Angebot, Ablaufschritt, Abschluss, Pause oder Schutzmodus. |
| T23 | Plus: genau eine Frage pro Zug; Freitext-Zuordnungen wirken erst nach Bestätigung. |
| T24 | Ein Angebot enthält keine zwei Optionen mit gleichem Inhalt. |
| T25 | Ist die erste Frage eines Fadens eine Werte-Übernahme, zählt sie als Ausgangsfrage; die folgende Frage ist Frage 1 des Budgets. |

---

## 18. Umsetzbarkeit

| Baustein | Was umgesetzt werden müsste | Voraussetzung |
|---|---|---|
| Katalog | Fragen und Optionen mit stabilen IDs aus der TXT | redaktionelle Überführung |
| Metadaten | Feldvergabe pro Option (`REFLEXIONSMODELL.md` §6) | Phase 1; `belastung`/`schutz` [FP] |
| Gesprächsstand | lokales Datenmodell nach §3 | Datenmodell-Überarbeitung (`ARCHITECTURE.md` §6.5) |
| Entscheidungslogik | R0–R12 und Angebotsbildung, isoliert testbar (T1–T23) | – |
| Abläufe | Hilfeführungen §13 als feste Flows; Erkenntnis- und Möglichkeitenablauf | redaktionelle Texte [FP] |
| Plus | strukturierte KI-Ausgabe im selben Vokabular; Regeln bleiben im Code | `ARCHITECTURE.md` §7 |

---

## 19. Offene Entscheidungen und fachliche Prüfpunkte (Methodik gesamt)

Zentrale Liste für `NUTZERFUEHRUNG.md`, `REFLEXIONSMODELL.md`, `ERKENNTNISLOGIK.md` und `MOEGLICHKEITEN.md`.

### 19.1 Offene Produktentscheidungen [O]

| # | Punkt | Fundstelle |
|---|---|---|
| O1 | Endgültige Schwellen und Wirkungen der Belastungsstufen (Startwerte §8.2/§8.3) | hier §8 |
| O2 | Schutzmodus im Detail (Pausieren, Fortsetzen am selben Tag, Speicherung) | hier §8.4; `REFLEXIONSMODELL.md` §8 |
| O3 | Umgang mit Trauer (Tempo, wann Möglichkeiten zulässig sind) | hier §9.3; `REFLEXIONSMODELL.md` §4 |
| O4 | Lokale Signalwortprüfung in Free | `REFLEXIONSMODELL.md` §8 |
| O5 | Anliegen A7 und A8 | hier §5.4 |
| O6 | Aktualitätsgrenze („Gilt das noch?“) | hier §3; `ERKENNTNISLOGIK.md` §7 |
| O7 | Gesamtbefindensfrage im Einstieg | hier §5.2 |
| O8 | Status „zurückgestellt“ (aus dem aktuellen Umfang verschoben, Wiederaufnahme für spätere Ausbaustufe zu entscheiden); Bedeutung von „privat“ | `ERKENNTNISLOGIK.md` §6 |
| O9 | „Was ich mitbringe“ als sichtbarer Ort – **entschieden 2026-12-01:** eigener Abschnitt im Kompass (DECISIONS ADR-020, Status-Update) | `REFLEXIONSMODELL.md` §5 |
| O10 | weitere Lebenssituationen und Themen (TXT §18) | `REFLEXIONSMODELL.md` §4, §10 |
| O11 | Selbsteinschätzungsskalen im Erleben | `REFLEXIONSMODELL.md` §10 |
| O12 | Startwerte (Budget 3/+2, 2 Fäden, 3 Optionen, 4 Fragen je Hilfeführung, 2 Warum-Stufen) nach Nutzertests bestätigen | hier §6, §13 |
| O13 | Ableitung der Wege aus dem Modell statt Archetyp-Zuordnung | `MOEGLICHKEITEN.md` §7 |

### 19.2 Fachlich zu prüfen [FP]

| # | Punkt |
|---|---|
| FP1 | Zuordnung von `belastung` und `schutz` zu allen Antwortoptionen |
| FP2 | Annahme, dass A2 den Faden auf B2 setzt |
| FP3 | Ob Häufigkeits- und Dauerangaben die Sichtbarkeit von Hilfehinweisen beeinflussen sollen; ob Fragen wie TXT 3.2 „in den letzten zwei Wochen“ bleiben |
| FP4 | Stabilisierungsangebot bei B3: Inhalte, Selbstdistanz bei hoher Belastung (Belege überwiegend aus dem Labor [T]) |
| FP5 | Zulässigkeit einer ausdrücklich gewählten Fortsetzung bei B3 (Autonomie vs. Schutz) |
| FP6 | Entlastende Möglichkeiten bei B2 |
| FP7 | Hilfeführungen, Hilfehinweise, alle sensiblen Formulierungen |
| FP8 | Ergänzte Vertiefungspfade und Schutzlogik (`REFLEXIONSMODELL.md` §7, §8), neue Antwortoptionen (z. B. Ruhestand-Spannung) |
| FP9 | Sensible Muster in Free (`ERKENNTNISLOGIK.md` §3.4); Sicherheitsgrenzen für Experimente (`MOEGLICHKEITEN.md` §5.2) |
| FP10 | Plus: Belastungserkennung aus ausdrücklichen Aussagen |

### 19.3 Schutzmerkmale aus Schlagwörtern – zur fachlichen Prüfung [FP] (Stand 2026-12-01)

**Grundsatz (PO-Entscheidung 2026-12-01, `DECISIONS.md` ADR-021):** Schutzmerkmale (`protection`) dürfen ohne fachliche Prüfung nur **vorsichtiger**, nie lockerer werden. Die folgenden Zuordnungen entstehen über Schlagwörter der Generator-Regeln. Sie sind möglicherweise zu vorsichtig, bleiben aber **unverändert**, bis die fachliche Prüfung entscheidet.

| Option | Zuordnung (Schlagwort) | Einschätzung |
|---|---|---|
| `o.meaning.resources.08` „Erfahrung mit Krisen“ | `sensitive` („krise“) | Beschreibt eine Ressource (bewältigte Erfahrung), keine aktuelle Belastung. Vermutlich zu vorsichtig. Folge: Der Faden gilt als sensibel, Muster-Erkenntnisse entfallen dort. |
| `o.finances.resources.05` „Schuldenberatung“, `o.finances.resources.dp1.1.02` „Schuldnerberatung“ | `sensitive` („schulden“) | Nennt ein Hilfsangebot, keine Belastung. Das Thema Schulden ist aber oft schambesetzt. Prüfen, ob ein Hilfsangebot als Ressource ohne Schutzmerkmal gelten kann. |
| `o.finances.tensions.06` „Ich möchte unabhängig sein, bin aber auf Unterstützung angewiesen.“, `o.meaning.tensions.11` „Ich bin gerade auf Unterstützung angewiesen“ | `sensitive` („angewiesen“) | Beschreibt einen Spannungspol, nicht zwingend eine Notlage. Möglicherweise zu vorsichtig. Angewiesensein kann aber auf eine belastende Abhängigkeit hinweisen. |
| `o.leisure.experience.10` „Schuldgefühl“, `o.leisure.experience.q2.06` „Schuldig, wenn ich nichts tue“ | `sensitive` („schuld“) | Alltägliches schlechtes Gewissen in der Freizeit. Vermutlich zu vorsichtig. Im Bereich Finanzen oder Familie ist dasselbe Wort enger mit Scham verbunden. |

Bereits entschieden (2026-12-01, vorläufig [FP]):
- „Ich erlebe Zweifel oder Verlust an Orientierung.“ ohne Lebenssituation *Trauer*; bleibt `sensitive`.
- Sicherheitsfrage Liebe, Option „Meistens“: `sensitive`.
- `o.love.situation.05` „Ich erlebe eine Trennung oder einen Verlust.“ ist zurückgezogen und aufgeteilt in „Ich erlebe eine Trennung.“ (*Trennung*, `sensitive`) und „Ich trauere um einen Menschen.“ (*Trauer*, `sensitive`). Die alte ID wird nicht wieder vergeben; gespeicherte Antworten bleiben lesbar.
