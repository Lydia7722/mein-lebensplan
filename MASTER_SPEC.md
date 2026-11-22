# MASTER SPECIFICATION

# MEIN LEBENSPLAN

## Produkt, Methodik und UX

### Version 1.1 (Stand 2026-11-22)

> **Änderungshistorie**
> - **v1.0** (2026-08-08): Ausgangsfassung „Product, UX, AI & Technical Architecture“.
> - **v1.1** (2026-11-21/22): Strategische Neuausrichtung. Lebenskompass als Reflexionsmodell, primärer JTBD, Free (ohne KI, lokal) und Plus (KI-Begleitung), „Heute“ als ruhiger Einstiegspunkt, ethische Designprinzipien statt Neuromarketing, Limbic® Map entfernt. Technische Details wurden nach [`ARCHITECTURE.md`](./ARCHITECTURE.md) verschoben; die betroffenen Abschnitte bleiben als Verweis erhalten, damit die Nummerierung stabil bleibt.
>
> **Dokumentstruktur:** Diese Spezifikation beschreibt die **Produktlogik** und ist die fachliche Source of Truth. Ergänzend gelten [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md) (wissenschaftliche Grundlage und Methodik), [`docs/methodik/`](./docs/methodik/README.md) (Reflexionsmodell, Inhaltskatalog, Nutzerführung, Erkenntnislogik, Möglichkeitenentwicklung), [`ARCHITECTURE.md`](./ARCHITECTURE.md) (technische Umsetzung), [`DECISIONS.md`](./DECISIONS.md) (Entscheidungshistorie) und [`CLAUDE.md`](./CLAUDE.md) (Arbeitsanweisung).

---

# 0. GRUNDREGELN

Die operative Arbeitsanweisung für Claude Code steht in [`CLAUDE.md`](./CLAUDE.md). Die folgenden Regeln gelten für alle Produktentscheidungen:

1. Grundlegende Produktentscheidungen werden nicht eigenständig verändert.
2. Bei technischen Entscheidungen wird die einfachste robuste Lösung gewählt.
3. Das Produkt ist modular und später erweiterbar.
4. Es gibt keinen separaten „KI-Bereich“ im UI.
5. **Free ist ein vollständiges, eigenständig wertvolles Produkt ohne KI.** KI ist in Plus eine Begleitung *innerhalb* der bestehenden Produktlogik.
6. Der Lebenskompass ist das methodische Zentrum der Anwendung.
7. Jede Funktion zahlt auf mindestens einen definierten JTBD ein.
8. Niemand wird statisch klassifiziert.
9. „Alles ist möglich“ ist ein zentrales Produktprinzip.
10. Die App eröffnet Möglichkeiten und trifft keine Lebensentscheidungen für den Nutzer.
11. Datenschutz und Nutzerkontrolle sind Architekturprinzipien, keine nachträglichen Features.
12. Keine API-Keys, Secrets oder personenbezogenen Daten im Code.
13. Bei unklaren Details zuerst die bestehende Architektur prüfen und eine möglichst reversible Entscheidung treffen.
14. Vor größeren Änderungen die Auswirkungen auf bestehende Module prüfen.
15. Psychologische Inhalte folgen der Methodik und den Qualitätskriterien aus `PSYCHOLOGICAL_FOUNDATION.md`.

---

# 1. PRODUKTIDENTITÄT

## Produktname

**Mein Lebensplan**

## Positionierung

**Eine App, die Menschen dabei hilft, sich selbst immer besser zu verstehen, die Zusammenhänge zwischen ihren Wünschen, Bedürfnissen und Lebensentscheidungen sichtbar macht und ihnen dadurch neue Möglichkeiten eröffnet.**

Mein Lebensplan ist ein **persönlicher Orientierungsraum.**

## Produkthierarchie

| Ebene | Inhalt |
|---|---|
| **Ziel der App** | Menschen dabei unterstützen, ihr Leben bewusster zu gestalten. |
| **Kernleistung** | Klarheit über persönliche Möglichkeiten schaffen und neue Perspektiven eröffnen. |
| **Erster Schritt** | Sich selbst, die eigenen Bedürfnisse, Werte und Motive und die aktuelle Lebenssituation besser verstehen. |

Selbstverständnis ist **kein Selbstzweck,** sondern die Grundlage für neue Perspektiven und eine bewusstere Lebensgestaltung.

## Für wen

Die Zielgruppe wird **nicht primär über Alter, Geschlecht oder Beruf** definiert, sondern über Lebenssituation und Orientierungsbedürfnis (Details: Abschnitt 14). Die App richtet sich an Menschen, die sich neu orientieren möchten oder das Gefühl haben, dass etwas nicht ganz passt.

## Was die App nicht ist

* keine Therapie und kein Ersatz für Therapie; keine Diagnosen
* kein Fitness- oder Produktivitätstracker
* keine klassische To-do-App
* kein gewöhnlicher KI-Chatbot

Sie soll Menschen **nicht optimieren,** sondern ihnen helfen, ihr Leben bewusster und selbstbestimmter zu gestalten.

---

# 2. ZENTRALE PRODUKTPHILOSOPHIE

## „Alles ist möglich.“

Der Nutzer darf sich verändern.

Die App darf niemals vermitteln:

* „So bist du.“
* „Das passt nicht zu dir.“
* „Du musst dieses Ziel verfolgen.“
* „Das ist dein richtiger Lebensweg.“

Stattdessen:

* „Das könnte eine Möglichkeit sein.“
* „Welche Variante spricht dich an?“
* „Was wäre, wenn …?“
* „Welche anderen Wege gibt es?“
* „Was möchtest du ausprobieren?“

Der Lebenskompass beschreibt den aktuellen Menschen, nicht dessen endgültige Identität.

Die App bietet **Hypothesen und Perspektiven an, keine endgültigen Wahrheiten.** Sie behauptet nicht, den Nutzer besser zu kennen als dieser sich selbst.

---

# 3. DAS ZENTRALE PRODUKTVERSPRECHEN

Der Nutzer soll nach längerer Nutzung sagen können:

> „Ich verstehe besser, was mir wichtig ist und was ich brauche, sehe Möglichkeiten, die ich vorher nicht gesehen habe, und weiß, was ich als Nächstes ausprobieren möchte, um mein Leben bewusster zu gestalten.“

Die App liefert nicht die eine richtige Antwort.

Sie soll:

> **Klarheit schaffen, Perspektiven und Möglichkeiten eröffnen und Selbstwirksamkeit stärken.**

**Ehrliches Wirkversprechen:** Die App verspricht eine Methode zur Orientierung und Selbstklärung, **keine** Steigerung von Glück oder Wohlbefinden. Die Forschung zeigt für selbstgesteuerte Wohlbefindensinterventionen im Mittel kleine Effekte (`PSYCHOLOGICAL_FOUNDATION.md` §2.10).

---

# 4. DEFINITION EINES GELUNGENEN LEBENS

Für Mein Lebensplan bedeutet ein gutes Leben nicht ausschließlich Zielerreichung.

Vier Elemente bilden einen wichtigen philosophischen Hintergrund:

### Präsenz

Im Hier und Jetzt sein können.

### Selbstakzeptanz

Zufriedenheit mit sich selbst empfinden.

### Genussfähigkeit

Freude an kleinen Dingen wahrnehmen und genießen können.

### Selbstwirksamkeit

Das Gefühl haben, das eigene Leben gestalten und beeinflussen zu können.

Diese Punkte sind kein Score, den die App ständig bewertet.

Sie sind ein **Gestaltungsprinzip** für Produkt, UX und (in Plus) die KI-Begleitung.

Wissenschaftliche Einordnung: Selbstakzeptanz und Selbstwirksamkeit sind an etablierte Modelle anschließbar; für Präsenz und Genussfähigkeit ist die Forschungsgrundlage noch nicht aufgearbeitet (`PSYCHOLOGICAL_FOUNDATION.md` §2.2, §9).

---

# 5. DER LEBENSKOMPASS

Der Lebenskompass ist das methodische Zentrum der App.

Er ist kein statisches Persönlichkeitsprofil und kein Fragebogen.

Er ist ein **dynamisches Erkenntnisinstrument**: Er hilft Menschen, ihre aktuelle Lebenssituation differenziert zu erfassen, besser zu verstehen und daraus eigene Möglichkeiten für die Zukunft abzuleiten.

> Methodische und wissenschaftliche Begründung: [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md). Das Reflexionsmodell ist eine **eigene konzeptionelle Synthese** auf Basis etablierter Forschung. Es ist **nicht wissenschaftlich validiert** und wird auch nicht als validiert dargestellt.

## Kernfunktion

Der Lebenskompass hilft dem Nutzer zu verstehen:

* Wie sieht mein Leben in den Bereichen aus, die mich gerade beschäftigen?
* Wie geht es mir damit?
* Was brauche ich?
* Was ist mir wichtig – und warum?
* Was steht mir zur Verfügung?
* Was passt zusammen, was widerspricht sich?
* Wie möchte ich meine Situation gestalten – und wie nicht?
* Welche Möglichkeiten ergeben sich daraus – auch ganz konkret im Alltag (Abschnitt 9a)?
* Was lerne ich durch meine Erfahrungen?

## Die Erkenntnis-Schleife

Das Produkt ermöglicht einen kontinuierlichen Erkenntnisprozess. Diese Schleife ist der Kern des Produkts:

```text
1. Wahrnehmen              Was beschäftigt mich gerade? Was fühlt sich stimmig oder unstimmig an?
        ↓
2. Verstehen               Welche Werte, Bedürfnisse, Wünsche und Motive könnten dahinterliegen?
        ↓
3. Zusammenhänge erkennen  Wo passen Wünsche und Lebensrealität zusammen? Wo entstehen Spannungen?
        ↓
4. Möglichkeiten entdecken Welche unterschiedlichen Wege könnte ich einschlagen?
        ↓
5. Erproben                Was kann ich im Kleinen ausprobieren?
        ↓
6. Integrieren             Was habe ich über mich gelernt? Was verändert sich dadurch?
        ↓
   (zurück zu 1)
```

Zuordnung der Schritte zu Reflexionsperspektiven, Bereichen der App und JTBD: Abschnitt 6.2, 12 und 21.

---

# 6. LEBENSKOMPASS – REFLEXIONSMODELL

**Status:** vorläufige Struktur, Stand 2026-11-22. Dieses Modell **ersetzt** die bisherigen „sieben Ebenen“ (Überführung siehe 6.7).

**Ausarbeitung** (Entwurf, mit Festlegungen, Vorschlägen und offenen Punkten gekennzeichnet) in [`docs/methodik/`](./docs/methodik/README.md):
- Inhaltskatalog (Unterthemen, Fragen, Antwortoptionen, Vertiefungspfade, Querverbindungen, nächste Schritte): `lebenskompass_methodik_recherche.txt`
- Struktur, Lebenssituationen, Antwort-Metadaten, ergänzte Vertiefungspfade und Schutzlogik: `REFLEXIONSMODELL.md`
- wie die App den nächsten Schritt wählt (zu 6.4–6.6): `NUTZERFUEHRUNG.md`
- wann und wie Erkenntnisse entstehen (zu 6.3): `ERKENNTNISLOGIK.md`
- wie aus Erkenntnissen Möglichkeiten werden (zu §9, §62): `MOEGLICHKEITEN.md`

Das Modell verbindet **äußere Lebensrealität** mit **innerem Erleben** in drei Ebenen:

```text
EBENE 1 – LEBENSWELT    ×    EBENE 2 – PERSPEKTIVEN    →    EBENE 3 – ERKENNTNISSE
(10 Lebensbereiche)          (7 Reflexionsperspektiven)      (Hypothesen, vom Nutzer
                                                              bestätigt, verändert
                                                              oder verworfen)
```

Das Modell ist eine **Landkarte, kein Pensum.** Nutzer betrachten die Bereiche, die sie gerade beschäftigen, und vertiefen dort so weit, wie es für sie sinnvoll ist. Nicht jeder Nutzer durchläuft alle Ebenen.

## 6.1 Ebene 1 – Lebenswelt

Zehn Lebensbereiche (vorerst festgelegt, 2026-11-22):

| # | Lebensbereich | Umfasst (Arbeitsbeschreibung) |
|---|---|---|
| 1 | Arbeit & Beruf | – |
| 2 | Finanzen & Sicherheit | – |
| 3 | **Gesundheit & Wohlbefinden** | körperliche Gesundheit, psychisches Wohlbefinden, Energie, Vitalität, Schlaf, Regeneration, Bewegung, Ernährung, Selbstfürsorge |
| 4 | Liebe & Partnerschaft | – |
| 5 | Familie & Freundschaften | – |
| 6 | Wohnen & Lebensumfeld | – |
| 7 | Freizeit & Erleben | – |
| 8 | **Persönliche Entwicklung** | Lernen, Wachstum, Entfaltung, Kompetenzen und Fähigkeiten, Selbstbild und Identität, persönliche Veränderung |
| 9 | **Sinn & innere Ausrichtung** | Bedeutung, persönliche Orientierung, Werte, Beitrag, die Frage, wofür ich meine Zeit und Energie einsetzen möchte |
| 10 | Alltag & Lebensgestaltung | – |

„–“ = Arbeitsbeschreibung noch nicht festgelegt. Ein Vorschlag auf Grundlage der Unterthemen der Recherche steht in `docs/methodik/REFLEXIONSMODELL.md` §2.1.

Festlegungen:

* Die Bereiche sind ein konzeptioneller Vorschlag und **nicht validiert.** Sie sollen viele Lebenssituationen abbilden, ohne Menschen in starre Kategorien einzuteilen.
* **Gemeinschaft und Engagement** erhalten vorerst **keinen eigenen Bereich.** Sie werden als übergreifende Themen in passenden Bereichen berücksichtigt (konkrete Zuordnung: bei der inhaltlichen Ausarbeitung).
* **Werte und Bedürfnisse sind keine Lebensbereiche,** sondern übergreifende Reflexionsperspektiven (6.2). Das gilt auch für den Bereich „Sinn & innere Ausrichtung“: Er betrachtet, wofür jemand Zeit und Energie einsetzen möchte; Werte selbst werden über die Perspektive „Werte & Motive“ in allen Bereichen erkundet.
* **Lebenssituationen** wie Elternschaft, Pflege, Trennung, Trauer, Ruhestand oder berufliche Neuorientierung werden **bereichsübergreifend** berücksichtigt, nicht als eigene Bereiche (Ausgestaltung als Vorschlag: `docs/methodik/REFLEXIONSMODELL.md` §4).
* Interessen, Stärken, Fähigkeiten und Selbstverständnis werden ohne Persönlichkeitstypologie und ohne eigenen Bereich berücksichtigt (Vorschlag „Was ich mitbringe“: `docs/methodik/REFLEXIONSMODELL.md` §5).
* Jeder Bereich ist optional. „Trifft gerade nicht zu“ ist eine gültige Antwort.
* Bereich 3 umfasst ausdrücklich **psychisches Wohlbefinden** und ist damit ein **sensibler Bereich** (Abschnitt 39, `PSYCHOLOGICAL_FOUNDATION.md` §6).
* Neue oder anders zugeschnittene Bereiche müssen ohne Architekturänderung möglich sein (Abschnitt 70).
* Abgleich mit OECD, WHOQOL und Cummins: `PSYCHOLOGICAL_FOUNDATION.md` §3.2.

## 6.2 Ebene 2 – Reflexionsperspektiven

Jeder Lebensbereich kann aus sieben Perspektiven betrachtet werden:

| # | Perspektive | Leitfrage | Schritt der Erkenntnis-Schleife |
|---|---|---|---|
| 1 | **Situation** | Wie sieht meine aktuelle Situation aus? | Wahrnehmen |
| 2 | **Erleben** | Wie geht es mir damit? | Wahrnehmen |
| 3 | **Bedürfnisse** | Was brauche ich? | Verstehen |
| 4 | **Werte & Motive** | Was ist mir wirklich wichtig – und warum? | Verstehen |
| 5 | **Ressourcen & Möglichkeiten** | Was steht mir zur Verfügung? | Möglichkeiten entdecken |
| 6 | **Spannungen & Zusammenhänge** | Was passt zusammen, was widerspricht sich? | Zusammenhänge erkennen |
| 7 | **Wünsche & Richtung** | Wie möchte ich meine Situation gestalten? | Möglichkeiten entdecken |

Erproben und Integrieren geschehen über Wege, Experimente und Erkenntnisse (Abschnitte 6.3, 62, 63).

Die Reihenfolge ist eine sinnvolle Standardreihenfolge (beschreiben → verstehen → gestalten), **keine Pflicht.**

**Begriffe:** Die Abgrenzung zwischen Situation, Erleben, Bedürfnis, Wert, Motiv, Wunsch, Richtung, Ziel, Ressource und Möglichkeit ist für alle Inhalte **verbindlich** (`PSYCHOLOGICAL_FOUNDATION.md` §3.4). Wünsche sind nicht automatisch Ziele (Abschnitt 7).

**Bedürfnisse und Werte:** Die Selbstbestimmungstheorie (SDT) und die Wertetheorie nach Schwartz dienen als **theoretische Grundlage.** Die Oberfläche verwendet **verständliche Alltagssprache.** Bedürfnisse und Werte werden methodisch sauber unterschieden. Eine von uns zusammengestellte Begriffsliste darf **nicht** als wissenschaftlich einheitliche Bedürfnis- oder Werteliste bezeichnet werden.

## 6.3 Ebene 3 – Erkenntnisse

Aus der Reflexion entstehen persönliche Erkenntnisse, insbesondere:

* erkannte Bedürfnisse und Werte
* Zusammenhänge zwischen verschiedenen Lebensbereichen
* wiederkehrende Themen und Spannungen
* vorhandene Ressourcen
* Wünsche und persönliche Prioritäten
* mögliche Entwicklungsrichtungen

Grundregeln (Free und Plus):

* Erkenntnisse werden **nicht** als Tatsachen oder stabile Persönlichkeitsmerkmale behandelt.
* Jede vorgeschlagene Erkenntnis ist eine **Hypothese,** die der Nutzer **bestätigen, verändern oder verwerfen** kann. Auch bestätigte Erkenntnisse beschreiben den aktuellen Stand.
* Die **Grundlage** jeder vorgeschlagenen Erkenntnis ist nachvollziehbar („Du hast bei Arbeit und Partnerschaft ‚Zeit‘ genannt“).

### Erkenntnisse in Free

Free bietet selbst formulierte Erkenntnisse und **einfache, transparente Muster und Verknüpfungen.** Dafür gilt (Festlegung 2026-11-22):

1. Nur **ausdrücklich angegebene** Informationen werden verknüpft.
2. **Keine** Persönlichkeitsmerkmale oder psychologischen Hintergründe aus wenigen Antworten ableiten.
3. Hypothesen werden ausdrücklich als **Möglichkeiten** gekennzeichnet.
4. Die **Grundlage** jeder Verknüpfung ist nachvollziehbar.
5. **Keine Scheinerkenntnisse.**
6. Komplexe psychologische Interpretationen werden **nicht** als automatische Free-Erkenntnisse ausgegeben.

### Erkenntnisse in Plus

Zusätzlich KI-gestützte Hypothesen (Abschnitt 29), nach denselben Grundregeln.

## 6.4 Einstieg

Es gibt **zwei gleichwertige Einstiege:**

1. **Offener Einstieg:** „Was beschäftigt dich gerade?“
2. **Bereichsbezogener Einstieg:** „Welchen Bereich deines Lebens möchtest du näher betrachten?“

Der Nutzer muss nicht bereits wissen, worum es ihm geht.

## 6.5 Reflexionstiefe

Die Reflexion erfolgt flexibel und freiwillig. UX-Leitplanke:

* **eine Ausgangsfrage,**
* anschließend **höchstens zwei bis drei gezielte Vertiefungen,** sofern diese sinnvoll sind,
* weitere Lebensbereiche **nur bei plausiblen Zusammenhängen** einbeziehen,
* jederzeit **überspringen, pausieren und beenden,**
* **keine endlosen Warum-Fragen** oder künstlichen Frageketten.

> **Eine gute Erkenntnis ist wichtiger als eine große Anzahl von Fragen.**

## 6.6 UX-Prinzip: Offenheit mit Orientierung

Die Reflexion muss leicht, intuitiv und unbeschwert funktionieren.

Jede relevante Frage ermöglicht möglichst drei Zugänge:

* Auswahl aus passenden Vorschlägen
* eigene Formulierung per Freitext
* „Ich weiß es noch nicht“ bzw. Unterstützung bei der Orientierung

Regeln:

* Die App setzt **niemals** voraus, dass ein Nutzer bereits weiß, was ihn beschäftigt oder was er braucht.
* Antwortvorschläge passen zur jeweiligen Frage und Perspektive, schließen sich nicht gegenseitig aus und erlauben Mehrfachauswahl, wo das inhaltlich sinnvoll ist.
* „Ich weiß es noch nicht“ und „für heute genug“ sind gültige Zustände, kein Scheitern.
* Keine Vollständigkeitsanzeige über alle Bereiche und Perspektiven.

Details, auch zur Orientierung ohne KI: `PSYCHOLOGICAL_FOUNDATION.md` §4.

## 6.7 Überführung der bisherigen sieben Ebenen (überholt)

Die bisherige Struktur „Ebene 1–7“ (v1.0) ist durch das Reflexionsmodell ersetzt:

| Bisherige Ebene | Geht auf in | Anmerkung |
|---|---|---|
| 1 – Was macht mich aus? (Eigenschaften, Interessen, Stärken, Erfahrungen, Muster, Energiegeber/-räuber) | Ressourcen & Möglichkeiten; Erleben; Erkenntnisse (wiederkehrende Muster); teilweise Bereich „Persönliche Entwicklung“ (Selbstbild) | Vorschlag: bereichsübergreifende Sammlung „Was ich mitbringe“ ohne Typologie (`docs/methodik/REFLEXIONSMODELL.md` §5); **offen:** ob sie als eigener Ort in der App sichtbar wird |
| 2 – Was ist mir wichtig? | Werte & Motive | pro Bereich erfragt, auf Ebene 3 bereichsübergreifend zusammengeführt |
| 3 – Was brauche ich? | Bedürfnisse | bisherige Beispiellisten überschneiden sich mit Werten; werden nach Begriffsabgrenzung neu sortiert |
| 4 – Was wünsche ich mir? | Wünsche & Richtung | Abschnitt 7 gilt unverändert |
| 5 – Wie möchte ich leben? | Wünsche & Richtung; Ebene 3 | – |
| 6 – Wie möchte ich nicht leben? | Wünsche & Richtung (Einstieg über Abgrenzung) | bleibt als Zugang erhalten; Umformulierung in eine Annäherungsrichtung wird angeboten, nicht erzwungen |
| 7 – Was möchte ich bewirken? | Bereich „Sinn & innere Ausrichtung“ (Beitrag); Werte & Motive | Der Nutzer muss keinen Zweck definieren. Der frühere Begriff „ZDE“ ist **ausschließlich interne historische Inspiration** – kein Produktbegriff, keine wissenschaftliche Theorie, nicht im UI. |

Die bisherigen Beispiellisten bleiben **Rohmaterial für Antwortvorschläge** und werden nach den Qualitätskriterien (`PSYCHOLOGICAL_FOUNDATION.md` §7) geprüft.

---

# 7. WÜNSCHE SIND NICHT AUTOMATISCH ZIELE

Hinter einem Wunsch steht oft ein tieferliegendes Bedürfnis oder Motiv.

Beispiel:

> Wunsch: „Ich möchte reich sein.“
> Frage: „Was würde sich in deinem Leben verändern, wenn du reich wärst?“
> Antwort: „Ich müsste nicht mehr in meinem Job arbeiten.“
> Frage: „Was fehlt dir in deinem Job?“
> Antwort: „Zeit für meine Familie.“

Der ursprüngliche Wunsch „reich werden“ ist damit möglicherweise nur ein Mittel.

* **Free:** als geführte Fragefolge („Warum-Leiter“) innerhalb der Leitplanke aus 6.5 (höchstens zwei bis drei Vertiefungen); der Zusammenhang wird vom Nutzer selbst formuliert oder als transparente Verknüpfung seiner Antworten angeboten.
* **Plus:** zusätzlich dialogisch durch die KI-Begleitung, die den Zusammenhang vorsichtig als Hypothese sichtbar machen darf.

Wünsche werden nicht bewertet, sondern erkundet.

---

# 8. ZIELORIENTIERUNG VS. LEBENSORIENTIERUNG

## Zielorientierter Nutzer

Beispiel:

> „Ich möchte Geschäftsführer werden.“

Die App unterstützt bei:

* Wegen
* Voraussetzungen
* nächsten Schritten
* Entscheidungen
* Umsetzung

## Lebensorientierter Nutzer

Beispiel:

> „Ich möchte freier leben.“

Die App hilft zunächst herauszufinden:

* Was bedeutet Freiheit?
* Warum ist Freiheit wichtig?
* Was fehlt heute?
* Was soll sich verändern?
* Welche Möglichkeiten gibt es?

Erst danach entstehen konkrete Wege.

---

# 9. MÖGLICHKEITEN STATT EINER EINZIGEN ANTWORT

Das ist ein zentrales Produktprinzip.

Bei größeren Entscheidungen soll die App zunächst **2–4 plausible Möglichkeiten** darstellen.

Für jeden Weg:

* Beschreibung
* Chancen
* mögliche Herausforderungen
* welche Bedürfnisse/Werte angesprochen werden
* welche offenen Fragen bestehen
* welcher kleine Test möglich wäre

Die App entscheidet nicht für den Nutzer.

---

# 9a. MÖGLICHKEITEN IM ALLTAG (geplante Ausbaustufe)

**Status:** Produktanforderung für eine spätere Ausbaustufe, Stand 2026-11-21. Noch nicht terminiert, **keine Implementierung.** Technische Vorprüfung: `DECISIONS.md`, Abschnitt „Vorprüfung: Möglichkeiten im Alltag“.

Leitprinzip:

> **Der Lebenskompass hilft Menschen nicht nur zu verstehen, was sie möchten, sondern zeigt ihnen auch, welche Möglichkeiten sie im echten Leben haben.**

## Grundidee

Wenn ein Nutzer im Rahmen seiner Reflexion einen Wunsch, ein Bedürfnis oder eine Entwicklungsrichtung erkennt (Abschnitt 6.3), kann die App passende **Ideen, Aktivitäten und Angebote** vorschlagen. Optional kann der Nutzer anschließend **in seiner Umgebung** danach suchen.

Beispiel: Ein Nutzer möchte sein körperliches Wohlbefinden verbessern. Die App schlägt u. a. Spaziergänge, Lauftreffs, Schwimmen, Yoga, Sportvereine oder kostenlose Bewegungsangebote vor. Auf Wunsch öffnet sie eine Suche nach „Yoga in der Nähe“ in einer Karten-App.

## Zwei klar getrennte Quellen

| | **Redaktionelle Ideen** | **Lokale Angebote** |
|---|---|---|
| Was | Arten von Aktivitäten und Möglichkeiten (z. B. „Schwimmen“, „Ehrenamt“), keine konkreten Anbieter | Konkrete Orte und Anbieter in der Umgebung |
| Quelle | Mein Lebensplan, Teil der Methodik | Externer Dienst (zunächst Google Maps per Absprung) |
| Geprüft | Ja, nach den Qualitätskriterien (`PSYCHOLOGICAL_FOUNDATION.md` §7) | **Nein,** nicht von Mein Lebensplan geprüft |
| Verfügbar | Free und Plus, offline | Nur auf ausdrücklichen Wunsch, mit Internet |

Die Trennung ist im UI **sprachlich und visuell** erkennbar. Lokale Ergebnisse werden **nie** als geprüft, empfohlen oder bewertet dargestellt.

## Ablauf (Zielbild)

```text
Erkenntnis / Richtung (z. B. „mehr Bewegung, ohne Leistungsdruck“)
   ↓
Redaktionelle Ideen – immer inklusive kostenloser, niedrigschwelliger Möglichkeiten
   ↓
optional: „In meiner Nähe suchen“
   ↓
Ort: „in der Nähe“ (Standortermittlung durch die Karten-App) ODER manuell eingegebener Ort
   ↓
Hinweis: „Du verlässt Mein Lebensplan. Die Ergebnisse stammen von [Dienst] und wurden nicht von uns geprüft.“
   ↓
externe Karten-App / Browser öffnet die Suche
   ↓
optional zurück in der App: Idee als kleines Experiment übernehmen (Abschnitt 62)
```

## Produktprinzipien

* **Standortzugriff nur freiwillig und situationsbezogen.** In der ersten Ausbaustufe fragt Mein Lebensplan **selbst keine Standortberechtigung** an. „In der Nähe“ wird von der Karten-App mit deren eigener Berechtigung aufgelöst.
* **Manuelle Ortseingabe ist immer möglich.** Ob ein eingegebener Ort gespeichert wird, ist offen (siehe unten). Ohne ausdrücklichen Wunsch wird er nicht gespeichert.
* **Kein Kaufzwang:** Die App setzt nicht voraus, dass Nutzer Geld ausgeben möchten. Kostenlose und niedrigschwellige Möglichkeiten sind gleichwertiger Teil jeder Ideenliste.
* **Thematische Passung:** Vorschläge ergeben sich aus Lebensbereich und erkannter Richtung, nicht aus kommerziellen Interessen.
* **Keine Scheinprüfung:** Kein Anbieter wird als geprüft, empfohlen oder „passend für dich“ bezeichnet, wenn keine entsprechende Prüfung erfolgt ist.
* **Keine bezahlten Platzierungen oder Affiliate-Links** ohne gesonderte Produktentscheidung. Das ist eine Monetarisierungsfrage und erfordert Freigabe (`CLAUDE.md` §5).
* **Sensible Suchen:** Bei Suchbegriffen mit Bezug zu Gesundheit, psychischer Belastung, Finanzen in Notlagen o. Ä. weist die App darauf hin, dass der Suchbegriff an den externen Dienst übertragen wird. **Krisen- und Hilfeangebote** bleiben feste, deterministische Hinweise der Schutzlogik (Abschnitt 39) und werden nicht über eine Kartensuche vermittelt.
* **Free und Plus (Vorschlag):** Free enthält die redaktionellen Ideen und den Absprung zur Kartensuche (keine KI, keine API-Kosten, kein Backend). Plus kann Ideen zusätzlich per KI auf die persönliche Situation zuschneiden. Die Ortssuche bleibt gleich.

## Beispielhafte Zuordnung zu Lebensbereichen

Nur zur Illustration, keine finalen Inhalte:

| Lebensbereich | Beispiele | Kostenlose / niedrigschwellige Beispiele |
|---|---|---|
| Gesundheit & Wohlbefinden | Yoga, Fitness, Schwimmen | Spaziergänge, Lauftreffs, Outdoor-Fitnessgeräte im Park |
| Persönliche Entwicklung | Workshops, Kurse, Weiterbildung | Bibliotheken, offene Vorträge, Online-Kurse |
| Freizeit & Erleben | Veranstaltungen, Kultur, Naturangebote | Wanderwege, kostenlose Museumstage, Parks |
| Familie & Freundschaften | Familienangebote, Vereine, Freizeitaktivitäten | Spielplätze, Familienzentren, Nachbarschaftstreffs |
| Sinn & innere Ausrichtung | Meditation, Achtsamkeit, Gemeinschaften | Offene Meditationsgruppen, Ehrenamt |
| Arbeit & Beruf | Netzwerktreffen, Coworking, Gründungsangebote | Gründungsberatung öffentlicher Stellen, Meetups |

## Zuordnung (Entwicklungsregel, Abschnitt 76)

* **JTBD:** primärer JTBD; Teil-JTBD 3 – Möglichkeiten entdecken; 5 – Gestaltung
* **Lebenskompass:** Perspektiven „Ressourcen & Möglichkeiten“ und „Wünsche & Richtung“; Ebene 3 (Entwicklungsrichtungen)
* **Emotion:** „Ich sehe, dass ich konkret etwas tun kann.“ (Zuversicht, Selbstwirksamkeit)
* **KI:** in Free nicht nötig; in Plus optional zur Personalisierung der Ideen

## Offene Entscheidungen

* Zeitpunkt der Ausbaustufe im Phasenplan (Abschnitt 75)
* Nur Google Maps oder plattformabhängig (z. B. Apple Maps auf iOS) bzw. Wahl durch den Nutzer
* Ob lokale Angebote später **innerhalb** der App dargestellt werden (Google Places API, OpenStreetMap o. a.). Dafür wären Kosten, EWR-Nutzungsbedingungen und Datenschutz zu prüfen, Details in `DECISIONS.md`.
* Speicherung eines manuell eingegebenen Orts (ja/nein, lokal)
* Umgang mit sensiblen Suchkategorien im Detail
* Neue Paketabhängigkeit zum Öffnen externer Links (Freigabe nach `CLAUDE.md` §5)

---

# 10. ENTSCHEIDUNGSLOGIK

## Stufe 1 – Möglichkeiten öffnen

Die App zeigt mehrere plausible Wege.

## Stufe 2 – Nutzer entscheidet selbst

Wenn der Nutzer einen Weg wählt:

→ nächster konkreter Schritt (kleines Experiment, optional mit Wenn-dann-Plan).

## Stufe 3 – Nutzer bittet um Orientierung

Wenn der Nutzer sagt:

> „Ich kann mich nicht entscheiden.“

* **Free:** Die App hilft beim Abwägen, ohne selbst einzuordnen: Gegenüberstellung der Wege anhand der eigenen Antworten (welche Bedürfnisse und Werte jeder Weg anspricht, welche Spannungen bestehen, welcher kleine Test möglich wäre).
* **Plus:** Die KI-Begleitung darf auf ausdrücklichen Wunsch stärker einordnen.

Beispiel (Plus):

> „Wenn ich das zusammennehme, was du bisher über deine Bedürfnisse, Werte und Erfahrungen erzählt hast, erscheint mir Weg B momentan am stimmigsten, vor allem weil …“

Danach:

> „Das ist keine objektiv richtige Entscheidung. Weg A würde stärker auf Sicherheit einzahlen, Weg C stärker auf Freiheit.“

Die App unterstützt die Entscheidung, übernimmt sie aber nicht.

---

# 11. DER LEBENSKOMPASS IST DYNAMISCH

Erfahrungen verändern den Nutzer.

Deshalb:

```text
Erfahrung
→ Reflexion
→ Erkenntnis
→ Veränderung
→ neuer Lebenskompass
→ neue Möglichkeiten
→ neue Wege
```

Informationen müssen daher zeitlich veränderbar sein.

Keine zentrale Information darf als unveränderliche Identität behandelt werden.

Erkenntnisse sind datiert und dürfen später erneut geprüft, verändert oder verworfen werden (Abschnitt 6.3).

---

# 12. JOBS TO BE DONE

## Primärer JTBD

> **„Wenn ich mein Leben bewusster gestalten oder etwas verändern möchte, hilft mir der Lebenskompass, mich selbst und meine Lebenssituation besser zu verstehen, neue Möglichkeiten zu erkennen und herauszufinden, wie ich mein Leben nach meinen Vorstellungen gestalten kann.“**

(Festlegung 2026-11-22)

## Teil-JTBD

Die bisherigen sieben JTBD bleiben als **Teil-Jobs** erhalten. Sie konkretisieren den primären JTBD entlang der Erkenntnis-Schleife:

| Teil-JTBD | Formulierung | Schritt der Schleife |
|---|---|---|
| 1 – Orientierung | „Ich möchte verstehen, wo ich gerade im Leben stehe.“ | Wahrnehmen |
| 2 – Selbstverständnis | „Ich möchte verstehen, was mir wirklich wichtig ist und warum.“ | Verstehen, Zusammenhänge erkennen |
| 3 – Möglichkeiten entdecken | „Ich möchte Möglichkeiten sehen, auf die ich allein vielleicht nicht gekommen wäre.“ | Möglichkeiten entdecken |
| 4 – Entscheidung | „Ich möchte verschiedene Wege abwägen und bewusst entscheiden.“ | Möglichkeiten entdecken |
| 5 – Gestaltung | „Ich möchte mein Leben aktiv gestalten und konkrete Schritte gehen.“ | Erproben |
| 6 – Entwicklung | „Ich möchte aus meinen Erfahrungen lernen und mich weiterentwickeln.“ | Integrieren |
| 7 – Begleitung | „Ich möchte über längere Zeit einen verlässlichen Ort haben, an dem ich meine Entwicklung reflektieren kann.“ | gesamte Schleife; in Plus zusätzlich individuelle Begleitung |

Die Hierarchie aus Abschnitt 1 gilt auch hier: Selbstverständnis (Teil-JTBD 1–2) ist die Grundlage, nicht das Endziel.

---

# 13. FUNKTIONSREGEL

Jede Produktfunktion muss mindestens auf einen JTBD einzahlen.

Keine Funktion nur für:

* Engagement
* Gamification
* Feature-Vollständigkeit
* künstliche Nutzungshäufigkeit

---

# 14. ZIELGRUPPENMODELL

Die Zielgruppe wird **über Lebenssituation und Orientierungsbedürfnis** definiert, nicht primär über Alter, Geschlecht oder Beruf.

## Typische Ausgangssituationen

* berufliche Neuorientierung
* Suche nach Sinn und persönlicher Erfüllung
* Wunsch nach Veränderung
* Unzufriedenheit trotz eigentlich guter Lebensumstände
* viele Wünsche und Ideen, aber keine klare Richtung
* wichtige Lebensentscheidungen
* Wunsch, sich selbst besser kennenzulernen
* das Gefühl, dass im eigenen Leben noch mehr möglich ist

## Ergänzende Dimensionen

Zur Beschreibung von Nutzungssituationen (z. B. für Personas, Abschnitt 17) können zusätzlich kombiniert werden:

* **Lebenssituation** (v1.0-Dimension A), z. B. berufliche Veränderung, Beziehung, Familienphase, Neuorientierung, Überforderung, Aufbruch, persönliches Wachstum, finanzielle Veränderung, Ruhestand, Neustart
* **Wunsch / Bedürfnis** (v1.0-Dimension B), z. B. glücklich werden, sich selbst finden, reich werden / finanzielle Freiheit, Freiheit, Sicherheit, berufliche Erfüllung, Beziehungen, Wirkung, Entwicklung
* **Begleitbedarf** (v1.0-Dimension C), z. B. Orientierung, Inspiration, Struktur, Reflexion, Herausforderung, emotionale Unterstützung, konkrete Handlungsschritte, Möglichkeiten

Hinweis: Bei „emotionaler Unterstützung“ und „Überforderung“ gelten die Grenzen aus Abschnitt 37–39 (keine Therapie, Verweis auf Hilfe).

Zielgruppen entstehen aus Kombinationen, nicht aus festen Segmenten.

**Abgrenzung:** Menschen in akuten psychischen Krisen sind **nicht** Zielgruppe der Methodik. Für sie gelten die Schutz- und Verweisregeln aus Abschnitt 39.

---

# 15. PSYCHOLOGIE

Psychologie ist ein zentrales Produktfundament.

Die App verwendet psychologische Erkenntnisse für:

* bessere Selbstreflexion
* Motivation
* UX
* Verständlichkeit
* Selbstwirksamkeit
* positive Gewohnheiten
* relevante Empfehlungen

Nicht für Manipulation.

Die wissenschaftliche Grundlage, die abgeleitete Methodik, Übungstypen, Grenzen und Risiken sowie die Qualitätskriterien für Inhalte sind in [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md) beschrieben. Das Dokument ergänzt diese Spezifikation und unterscheidet ausdrücklich zwischen gut belegten Erkenntnissen, theoretischen Modellen, eigener Synthese und ungeprüften Produktannahmen.

---

# 16. MOTIVATION OHNE TYPISIERUNG

*(ersetzt „Limbic® Map und Motivation“ aus v1.0)*

**Festlegung 2026-11-22:** Die Limbic® Map wird **nicht** als wissenschaftliche Grundlage, Klassifikationsmodell oder Instrument der Nutzerprofilierung verwendet.

Motivation wird auf Grundlage der in `PSYCHOLOGICAL_FOUNDATION.md` §2.3 und §2.5 beschriebenen Forschung betrachtet (Grundbedürfnisse, intrinsische/extrinsische Ziele, Selbstkonkordanz, Annäherung/Vermeidung) – **situativ, nicht als Eigenschaft.**

Nicht:

> „Du bist Typ X.“

Sondern:

> „In dieser Situation scheint Sicherheit für dich gerade eine hohe Bedeutung zu haben.“

Menschen dürfen mehrere und wechselnde Motive haben. Situative Anpassungen von Sprache und Impulsen folgen den Regeln aus Abschnitt 33/34.

---

# 17. PERSONAS

Personas werden später als UX-Testfälle erstellt.

Eine Persona enthält:

* Lebenssituation
* JTBD
* Bedürfnisse
* Wünsche
* Werte
* Motive
* Barrieren
* UX-Bedürfnisse
* typische Fragen
* typische Lebenskompass-Ausgangslage
* gewünschte Emotion
* mögliche Wege

Personas sind keine statischen Zielgruppen.

---

# 18. UX-GRUNDSÄTZE

## Die App soll sein:

* ruhig
* inspirierend
* persönlich
* hochwertig
* vertrauenswürdig
* modern
* klar
* warm
* intelligent
* nicht überfordernd

## Die App soll nicht sein:

* hektisch
* belehrend
* esoterisch
* kalt
* technisch
* überladen
* manipulierend
* gamifiziert um der Gamification willen

---

# 19. „HEUTE“ – RUHIGER EINSTIEGSPUNKT

*(ersetzt „Daily Anchor“ aus v1.0)*

„Heute“ ist ein **ruhiger, jederzeit nutzbarer Einstiegspunkt** (Festlegung 2026-11-22):

* **kein** täglicher Anker
* **keine** tägliche Nutzungspflicht
* **kein** Druck durch Streaks, Zähler oder ähnliche Mechanismen

Der Nutzer soll nie das Gefühl haben:

> „Ich muss heute eine Aufgabe erledigen.“

Mögliche Zustände:

### „Heute ist etwas für dich da.“

### „Du kannst einfach ankommen.“

### „Du musst nichts tun.“

Auch keine Interaktion – und auch eine längere Pause – ist ein gültiger Zustand. Wer nach Wochen zurückkommt, wird nicht mit Versäumtem konfrontiert.

Gründe, wiederzukommen, entstehen aus dem eigenen Prozess (z. B. ein selbst gewähltes Experiment, eine offene Frage), nicht aus Nutzungsdruck.

---

# 20. KEIN KI-TAB

Es gibt keinen Menüpunkt:

> „KI“

und keinen separaten:

> „ChatGPT“

Free enthält keine KI. In Plus ist die KI-Begleitung **kontextbezogen** in die bestehenden Bereiche eingebettet und keine eigenständige Chat-Oberfläche im Mittelpunkt.

Der Nutzer erlebt:

> **Mein Lebensplan**

nicht:

> ein KI-System.

---

# 21. HAUPTNAVIGATION

Die Navigation bleibt übersichtlich. Kernbereiche und ihre Rolle in der Erkenntnis-Schleife:

| Bereich | Rolle | Schritt der Schleife |
|---|---|---|
| **Heute** | ruhiger Einstieg; offenen Einstieg („Was beschäftigt dich?“) anbieten; laufendes Experiment oder offene Frage aufgreifen | Wahrnehmen |
| **Lebenskompass** | Landkarte aus Lebensbereichen, Perspektiven und Erkenntnissen; bereichsbezogener Einstieg | Verstehen, Zusammenhänge erkennen |
| **Wege** | Möglichkeiten, Vergleich, kleine Experimente | Möglichkeiten entdecken, Erproben |
| **Entwicklung** | Experimente auswerten, Erkenntnisse und Veränderungen über Zeit | Integrieren |
| **Profil** | eigene Daten, Kontrolle, Einstellungen, Hilfe, Plus | – |

Die Bezeichnung „Meine Wege“ (v1.0) und „Wege“ (aktuelle App) sind gleichbedeutend; die finale Benennung ist eine UI-Detailentscheidung.

Die KI-Begleitung (Plus) erscheint kontextbezogen und ist kein eigener Tab.

---

# 22. SCREEN-DOKUMENTATIONSSTANDARD

Jeder Screen wird nach diesem Schema beschrieben:

### Ziel des Screens

Warum existiert er?

### Leitfrage

Welche Frage steht im Mittelpunkt?

### Inhalte

Welche Informationen sieht der Nutzer?

### Interaktionen

Was kann er tun?

### Free-Verhalten

Was leistet der Screen ohne KI, ohne Konto und offline?

### Plus-Ergänzung (KI im Hintergrund)

Welche KI-Funktionen kommen in Plus hinzu, falls überhaupt?

### Emotion

Welche Emotion soll der Nutzer mitnehmen?

### JTBD

Welcher Job wird erfüllt?

### Lebenskompass-Bezug

Welche Lebensbereiche, Perspektiven oder Erkenntnisse werden genutzt?

### Schutz und Datenschutz

Welche sensiblen Inhalte können entstehen? Welche Hinweise sind nötig?

### Success Criteria

Woran erkennen wir, dass der Screen funktioniert?

---

# 23. KI-BEGLEITUNG IN PLUS – ÜBERBLICK

Die KI ist **ausschließlich Teil von Plus** (Abschnitt 69). Free enthält keine KI-Aufrufe.

Grundsatz:

> **Free gibt dem Nutzer eine gute Methode an die Hand. Plus begleitet ihn individuell durch diese Methode.**

Die KI ist keine ChatGPT-Kopie, sondern eine Unterstützung innerhalb der bestehenden Produktlogik. Sie folgt derselben Methodik (Abschnitt 6, `PSYCHOLOGICAL_FOUNDATION.md`), denselben Erkenntnisregeln (6.3) und denselben Schutzregeln (Abschnitt 37–39).

Produktseitig beschrieben sind:

* Coach-Verhalten (Abschnitt 30, 31, 65, 66)
* Memory-Prinzipien (Abschnitt 26–28)
* KI-gestützte Erkenntnisse (Abschnitt 29)
* Empfehlungen und Personalisierung (Abschnitt 32–35)
* Safety (Abschnitt 37–39)

Die **technische Umsetzung** (Pipeline, Module, Provider-Abstraktion, Nutzungslimits) steht in `ARCHITECTURE.md` §7. Die bisher geplanten neun Engines (G1–G9) werden **nicht automatisch alle umgesetzt;** der erste Plus-Prototyp nutzt eine reduzierte Pipeline (`ARCHITECTURE.md` §7.3).

---

# 24. G1 – JTBD ENGINE

→ **Verschoben** nach `ARCHITECTURE.md` §7.4 (spätere Ausbaustufe, nicht Teil des ersten Plus-Prototyps).

---

# 25. G2 – CONTEXT ENGINE

→ **Verschoben** nach `ARCHITECTURE.md` §7.3 (Kontextzusammenstellung) und §7.6 (Context Budget). Produktregel bleibt: Kontext wird nicht automatisch als dauerhafte Memory gespeichert.

---

# 26. MEMORY (PLUS)

Grundprinzip:

> Nicht alles speichern. Das Wesentliche bewahren.

Persönliche Memory ist eine **Plus-Funktion.** In Free gibt es keine KI-Memory; der Nutzer verwaltet seine Einträge und Erkenntnisse selbst, lokal auf dem Gerät.

Es gibt mehrere Ebenen:

### Conversation Memory

Kurzfristiger Gesprächskontext.

### Personal Memory

Relevante langfristige Informationen.

### Insight Memory

Vom Nutzer bestätigte Erkenntnisse.

### Development Snapshot

Verdichteter Entwicklungsstand.

Umfang im ersten Plus-Prototyp: `ARCHITECTURE.md` §8.

---

# 27. DEVELOPMENT SNAPSHOT

Details einzelner Gespräche werden nicht dauerhaft gespeichert.

Stattdessen kann periodisch – z. B. jährlich oder bei wesentlichen Entwicklungsphasen – ein verdichteter Entwicklungsstand erzeugt werden.

Er enthält beispielsweise:

* wichtigste Wünsche
* wichtige Werte
* zentrale Bedürfnisse
* relevante Lebensbereiche
* aktuelle Ziele
* wichtige Entscheidungen
* wesentliche Erkenntnisse
* wiederkehrende Muster
* aktuelle Entwicklungsrichtung
* offene Themen

Nicht relevante Gesprächsdetails werden nicht dauerhaft übernommen.

Automatisch erzeugte Snapshots sind eine Plus-Funktion (spätere Ausbaustufe). In Free kann der Nutzer selbst zurückblicken (Abschnitt 63).

---

# 28. MEMORY-PRINZIP

Die KI muss unterscheiden zwischen:

### Fakt

„Der Nutzer arbeitet aktuell in Bereich X.“

### Präferenz

„Der Nutzer bevorzugt morgens kurze Reflexionen.“

### Hypothese

„Der Nutzer scheint Sicherheit aktuell stark zu gewichten.“

### Insight

„Der Nutzer hat erkannt, dass zeitliche Freiheit wichtiger ist als Status.“

Hypothesen dürfen nicht als Fakten behandelt werden.

Der Nutzer kann jede gespeicherte Information einsehen, korrigieren und löschen.

---

# 29. KI-GESTÜTZTE ERKENNTNISSE (PLUS)

*(v1.0: „G4 – Insight Engine“)*

In Plus kann die KI mögliche Erkenntnisse vorschlagen, die über die transparenten Free-Muster hinausgehen.

Beispiel:

Der Nutzer sagt mehrfach:

* Geld ist wichtig.
* Eigentlich möchte ich mehr Zeit.
* Ich möchte weniger arbeiten.
* Familie ist mir wichtig.

Möglicher Vorschlag:

> „Es scheint, dass hinter deinem Wunsch nach finanzieller Freiheit vor allem der Wunsch nach zeitlicher Freiheit steckt.“

Regeln (zusätzlich zu Abschnitt 6.3):

* Formulierung als Hypothese („Es scheint …“), nie „Der wahre Grund ist …“.
* Die Herleitung ist sichtbar.
* Der Nutzer kann bestätigen, verändern oder verwerfen.
* Keine Diagnosen, keine klinischen Deutungen.

Technische Umsetzung: `ARCHITECTURE.md` §7.

---

# 30. KI-COACH (PLUS)

*(v1.0: „G5 – Coach Engine“)*

Der Coach ist die zentrale KI-Erfahrung der Plus-Version – eingebettet in die Methode, nicht an ihrer Stelle.

Der Coach soll:

* zuhören
* spiegeln
* Fragen stellen
* Zusammenhänge sichtbar machen
* Möglichkeiten eröffnen
* herausfordern
* strukturieren
* nächste Schritte entwickeln
* Entscheidungen begleiten

Der Coach darf nicht:

* diagnostizieren
* das Leben des Nutzers bestimmen
* künstliche Abhängigkeit fördern
* professionelle Therapie ersetzen
* unbegründete Gewissheiten behaupten

Auch für den Coach gilt die Leitplanke zur Reflexionstiefe (Abschnitt 6.5): gezielte Rückfragen statt endloser Frageketten.

---

# 31. COACH-PRINZIP

Der Coach fragt nicht immer:

> „Was möchtest du tun?“

Er erkennt, ob zunächst nötig ist:

* verstehen
* reflektieren
* öffnen
* konkretisieren
* entscheiden
* handeln

---

# 32. EMPFEHLUNGEN UND IMPULSE

Frage:

> „Was könnte diesem Menschen jetzt helfen?“

Mögliche Empfehlungen:

* Impuls
* Lebensfrage
* Reflexion
* nächster Schritt
* Coach-Gespräch (Plus)
* nichts

* **Free:** redaktionell entwickelte, kontextbezogene Impulse (z. B. passend zum gewählten Lebensbereich oder laufenden Experiment), regelbasiert und ohne KI.
* **Plus:** zusätzlich durch KI personalisierte Impulse (spätere Ausbaustufe, nicht Teil des ersten Plus-Prototyps).

Empfehlungen sind nicht engagement-optimiert.

Grundregel:

> Recommend only when there is a meaningful reason to recommend.

---

# 33. PERSONALISIERUNG

Personalisierung erfolgt auf drei Ebenen:

## WHAT

Was braucht der Nutzer?

## HOW

Wie möchte er begleitet werden?

## WHEN

Wann ist der passende Zeitpunkt?

Personalisierbar:

* Inhalte
* Tiefe
* Sprache
* Kommunikationsstil
* Coach-Verhalten (Plus)
* Interaktionsform
* Timing
* Themen

Explizite Präferenzen haben immer Vorrang vor implizit gelernten Präferenzen.

* **Free:** nur explizit vom Nutzer gesetzte Einstellungen, lokal gespeichert.
* **Plus:** zusätzlich implizit gelernte Präferenzen (spätere Ausbaustufe).

---

# 34. PERSONALISIERUNG DARF NICHT STATISCH SEIN

Keine Aussage:

> „Der Nutzer ist Typ X.“

Stattdessen:

> „In dieser Situation bevorzugt der Nutzer aktuell X.“

Präferenzen haben:

* Confidence
* LastObserved
* ggf. Expiration

Alte Muster verlieren Gewicht.

---

# 35. SERENDIPITY

Die App darf bewusst gelegentlich neue Perspektiven eröffnen.

Wenn der Nutzer nur über Karriere spricht:

> „Gibt es einen Lebensbereich, den du dabei vielleicht gerade aus dem Blick verlierst?“

Ziel:

**Horizonterweiterung statt Filterblase.**

Die Leitplanke aus 6.5 gilt: weitere Lebensbereiche nur bei plausiblen Zusammenhängen.

---

# 36. ERINNERUNGEN UND EINLADUNGEN

*(v1.0: „G8 – Push Engine“)*

Erinnerungen sind persönliche Einladungen, keine Engagement-Tricks.

## Free

* **Nur lokal gespeicherte, vom Nutzer selbst aktivierte Erinnerungen** (Festlegung 2026-11-22), z. B. an ein selbst gewähltes Experiment.
* **Keine Server-Push-Nachrichten,** keine verpflichtende Kontoerstellung.
* Standardmäßig ist keine Erinnerung aktiv.

## Plus

* Ob und in welcher Form Plus serverseitige Push-Einladungen erhält, ist **offen.**
* Mögliche Anlässe aus v1.0 (nur relevant, falls Server-Push entschieden wird): offene Frage, persönlicher Gesprächsfaden, vereinbarter nächster Schritt, Ziel/Meilenstein, relevante Erkenntnis, Wochenreflexion, Coach-Impuls. Der v1.0-Anlass „Tagesfokus“ entfällt (Abschnitt 19).

## Für alle Erinnerungen

Beispiele:

> „Du wolltest diese Woche etwas ausprobieren. Magst du kurz draufschauen?“

> „Hast du Lust, dir eine Frage anzuschauen?“

Keine:

> „Du warst schon 7 Tage nicht hier!“

Keine Schuldkommunikation. Keine sensiblen Inhalte im Benachrichtigungstext.

Technik: `ARCHITECTURE.md` §10.

---

# 37. SAFETY & BOUNDARIES

Priorität:

```text
Safety
↓
User Autonomy
↓
Trust
↓
User Benefit
↓
Engagement
```

Die App darf nicht:

* diagnostizieren
* manipulieren
* emotional abhängig machen
* Therapie simulieren
* medizinische Diagnosen geben
* ohne entsprechende Grundlage individuelle Finanzberatung geben
* Nutzer isolieren

Diese Regeln gelten für **Free und Plus** – für redaktionelle Inhalte ebenso wie für KI-Antworten.

---

# 38. EMOTIONALE AUTONOMIE

Die App darf niemals suggerieren:

> „Nur ich verstehe dich.“

Stattdessen soll sie menschliche Beziehungen und professionelle Hilfe unterstützen.

Ziel:

> Der Nutzer soll durch die App autonomer werden, nicht abhängiger.

---

# 39. PSYCHOLOGISCHE SICHERHEIT: SCHUTZ- UND VERWEISREGELN

## In Free und Plus

* **Hilfehinweise sind jederzeit erreichbar** – unabhängig von KI, Konto und Internetverbindung. Inhalte (z. B. Kontaktangaben von Hilfsangeboten) sind fest, redaktionell gepflegt und geprüft.
* **Sensible Inhalte benötigen klare Schutz- und Verweisregeln** (Festlegung 2026-11-22). Das betrifft insbesondere Bereich 3 „Gesundheit & Wohlbefinden“ (psychisches Wohlbefinden), Perspektiven „Erleben“ und „Spannungen“, Partnerschaft, Finanzen in Notlagen.
* **Sensible Inhalte und Grenzfälle werden vor Veröffentlichung durch qualifizierte psychologische Fachpersonen geprüft.** Ohne diese Prüfung werden sie nicht veröffentlicht.
* Fragen laden nicht zur Exploration akuter Krisen ein. Belastende Reflexion endet mit Öffnung, Ressource oder Abschluss, nicht mit einer weiteren Problemfrage (`PSYCHOLOGICAL_FOUNDATION.md` §4.4).
* **Offen:** ob und wie Freitexte in Free lokal auf Signalwörter geprüft werden, um Hilfehinweise kontextbezogen anzuzeigen; konkrete Verweisregeln und Grenzfälle (Ausarbeitung mit Fachpersonen).

## Zusätzlich in Plus (KI)

Interne Safety States:

```text
SAFE
CAUTION
SENSITIVE
HIGH_RISK
CRISIS
```

Bei höheren Stufen gelten restriktivere Antwortregeln.

Bei Krise:

* normale Coaching-Logik verlassen
* Sicherheit priorisieren
* empathisch bleiben
* menschliche/professionelle Hilfe empfehlen
* keine tiefen explorativen Fragen

Safety ist niemals allein KI-basiert; deterministische Regeln sind zusätzlich verankert (`ARCHITECTURE.md` §7.5, §9).

---

# 40.–51. DATENMODELLE

→ **Verschoben** nach `ARCHITECTURE.md` Anhang A (Stand v1.0, Überarbeitung für das Reflexionsmodell und Local-first ausstehend).

| Abschnitt (v1.0) | Modell |
|---|---|
| 40 | User |
| 41 | LifeCompass |
| 42 | LifeArea |
| 43 | Goal |
| 44 | Path |
| 45 | Insight |
| 46 | Memory |
| 47 | DevelopmentSnapshot |
| 48 | Recommendation |
| 49 | PersonalizationProfile |
| 50 | NotificationPreferences |
| 51 | Conversation |

Fachliche Vorgaben, die für die Datenmodelle gelten:

* Lebensbereiche: die zehn Bereiche aus Abschnitt 6.1; neue Bereiche ohne Architekturänderung.
* Erkenntnisse haben einen Status (vorgeschlagen / bestätigt / verändert / verworfen) und ein Datum (Abschnitt 6.3).
* Ein Nutzer kann mehrere Wege gleichzeitig betrachten.
* Datenminimierung: nur speichern, was für die Methode nötig ist (Abschnitt 81).

---

# 52.–57. TECHNISCHE ARCHITEKTUR, BACKEND, KI-API, CONTEXT

→ **Verschoben** nach `ARCHITECTURE.md`:

| Abschnitt (v1.0) | Thema | Neu |
|---|---|---|
| 52 | Technische Architektur / Frontend | ARCHITECTURE §4, §5 |
| 53 | Flutter-Struktur | ARCHITECTURE §5.1 |
| 54 | Backend | ARCHITECTURE §6 |
| 55 | KI-API | ARCHITECTURE §7.1, §7.2 |
| 56 | KI-Context-Pipeline | ARCHITECTURE §7.3, §7.4 |
| 57 | Context Budget | ARCHITECTURE §7.6 |

Produktregeln, die bestehen bleiben: KI wird nur serverseitig angesprochen; keine geheimen Schlüssel im Client; die KI tritt gegenüber dem Nutzer nicht als „ChatGPT“ auf; nur minimal notwendiger Kontext wird an ein Modell übermittelt.

---

# 58. ONBOARDING

Das Onboarding wirkt nicht wie ein Fragebogen. Es ist bereits der erste Lebenskompass-Prozess.

Ziel:

* Vertrauen schaffen (keine Kontopflicht, Daten bleiben auf dem Gerät)
* einen der beiden Einstiege anbieten (Abschnitt 6.4)
* eine erste Reflexion innerhalb der Leitplanke aus 6.5 ermöglichen
* ein **erstes nachvollziehbares Aha-Erlebnis** ermöglichen – eine erste Erkenntnis oder Verknüpfung, nicht bloß eine Spiegelung der Antworten
* erste Möglichkeiten eröffnen

Fragen sind adaptiv: Nicht jeder Nutzer bekommt dieselben Fragen. Jede Frage bietet die drei Zugänge aus 6.6.

Wie das Aha-Erlebnis in Free konkret entsteht, wird bei der inhaltlichen Ausarbeitung festgelegt (`PSYCHOLOGICAL_FOUNDATION.md` §9, Annahme A2).

---

# 59. ONBOARDING-PRINZIP

Nicht:

> „Fülle dein Profil aus.“

Sondern:

> „Lass uns herausfinden, was dich gerade bewegt.“

In Plus darf die KI-Begleitung nachfragen.

---

# 60. SCREEN „HEUTE“

Ziel: ruhiger, jederzeit nutzbarer Einstiegspunkt (Abschnitt 19).

Mögliche Inhalte:

* Begrüßung
* offener Einstieg: „Was beschäftigt dich gerade?“
* laufendes Experiment oder offene Frage aufgreifen
* nächster selbst gewählter Schritt
* redaktioneller Impuls oder Lebensfrage (Plus: ggf. personalisiert)
* Plus: offener Gesprächsfaden, Einladung zur KI-Begleitung
* ruhiger Zustand ohne Aufgabe

Der v1.0-Inhalt „Tagesfokus“ entfällt (kein täglicher Anker, Abschnitt 19).

Keine Überladung. Keine Streaks, keine Zähler, kein „Du hast X verpasst“.

---

# 61. SCREEN „LEBENSKOMPASS“

Zeigt die **Landkarte** aus Abschnitt 6:

* Lebensbereiche, die den Nutzer beschäftigen (bereichsbezogener Einstieg)
* je Bereich die bisher betrachteten Perspektiven
* Erkenntnisse mit Status – bestätigen, verändern, verwerfen
* bereichsübergreifende Verknüpfungen (Free: transparente Muster)
* Möglichkeiten und Richtungen

Nicht als kompliziertes Dashboard. Keine Vollständigkeitsanzeige. Die Darstellung muss emotional verständlich sein.

---

# 62. SCREEN „WEGE“

Zentrale Funktion: mögliche Wege und Möglichkeiten sichtbar machen und im Kleinen erproben.

Wege leiten sich aus dem Reflexionsmodell ab (Lebensbereich, Bedürfnisse, Werte, Richtung).

Jeder Weg:

* Was ist das?
* Warum könnte er passen? (nachvollziehbar aus den eigenen Antworten)
* Was würde sich verändern?
* Chancen
* Herausforderungen
* offene Fragen
* erster kleiner Test

Der Nutzer kann Wege:

* speichern
* vergleichen
* verwerfen
* weiterentwickeln
* ausprobieren

**Experimente:** Ein kleiner Test kann optional mit einem Wenn-dann-Plan versehen und später ausgewertet werden („Was hast du bemerkt?“). Konkrete Möglichkeiten im Alltag: Abschnitt 9a.

---

# 63. SCREEN „ENTWICKLUNG“

Zeigt nicht nur Zielerreichung.

Zeigt:

* ausgewertete Experimente
* Erkenntnisse und wie sie sich verändert haben
* Veränderungen
* neue Perspektiven
* Reflexionen und Beobachtungen

Der Nutzer soll erkennen:

> „Ich habe mich verändert.“

Keine Punkte, Scores oder Fortschrittsbalken. Rückblicke vermeiden Selbstabwertung („nichts geschafft“).

* **Free:** Rückblick auf eigene Einträge.
* **Plus:** zusätzlich verdichtete, KI-gestützte Entwicklungsrückblicke (spätere Ausbaustufe).

---

# 64. PROFIL

Enthält:

* eigene Daten einsehen
* Datenexport
* Löschen von Daten
* Erinnerungen verwalten (Free: lokal)
* persönliche Einstellungen
* Hilfe und Hilfehinweise
* Datenschutz
* Plus: Nutzerkonto, Abonnement, Cloud-Synchronisierung, Memory-Verwaltung, Logout

In Free gibt es kein Konto; alle Daten liegen auf dem Gerät.

---

# 65. COACH UX (PLUS)

Der Coach kann aus verschiedenen Kontexten geöffnet werden.

Beispiele:

Heute:

> „Möchtest du darüber sprechen?“

Lebenskompass:

> „Möchtest du diesen Wunsch genauer erkunden?“

Wege:

> „Welcher Weg beschäftigt dich gerade?“

Entwicklung:

> „Was hast du daraus gelernt?“

Der Coach kennt den jeweiligen Kontext.

---

# 66. COACH-MODI (PLUS)

Intern können folgende Modi existieren:

```text
EXPLORE
REFLECT
CLARIFY
GENERATE_OPTIONS
DECIDE
PLAN
REVIEW
SUPPORT
```

Der Nutzer muss diese Modi nicht sehen.

Die KI entscheidet kontextabhängig. Welche Modi der erste Plus-Prototyp umfasst, ist offen.

---

# 67. ETHISCHE DESIGNPRINZIPIEN

*(ersetzt „Design- und Neuromarketing-Prinzipien“ aus v1.0; Festlegung 2026-11-22)*

Das Design ist psychologisch durchdacht und ethisch. Die ethischen Designprinzipien umfassen insbesondere:

* **Autonomie** – der Nutzer entscheidet, was er tut, wie tief er geht und wann er aufhört
* **Transparenz** – Herleitungen, Quellen und Grenzen sind nachvollziehbar
* **Freiwilligkeit** – keine Pflichtfelder, keine Nutzungspflicht
* **Selbstbestimmung** – Möglichkeiten statt Vorgaben
* **Verzicht auf manipulative Verhaltenssteuerung**

Daraus folgt:

* keine Dark Patterns
* keine künstliche Angst
* keine künstliche Verknappung
* keine Schuldkommunikation
* keine Streaks oder Belohnungsmechaniken zur Nutzungssteigerung

Gestalterisch erwünscht sind: Klarheit, emotionale Resonanz, Neugier, Selbstwirksamkeit, Ruhe, positive Erwartung.

---

# 68. CORPORATE-DESIGN-RICHTUNG

Die finale Gestaltung muss später separat spezifiziert werden.

Grundgefühl:

**Ruhe + Klarheit + Optimismus + Tiefe + Möglichkeiten**

Die App soll sich nicht wie:

* Fitness-App
* To-do-App
* Therapie-App
* Finanz-App
* Social Network

anfühlen.

Sondern wie:

> **ein persönlicher Orientierungsraum für das eigene Leben.**

---

# 69. PRODUKTSTUFEN: FREE UND PLUS

*(ersetzt das Drei-Stufen-Modell Free/Plus/Premium aus v1.0)*

Es gibt **zwei Produktstufen.** Eine dritte Stufe wird vorerst nicht weiterentwickelt.

> **Free gibt dem Nutzer eine gute Methode an die Hand. Plus begleitet ihn individuell durch diese Methode.**

## FREE – dauerhaft kostenfrei, ohne KI

Free ist ein **vollständiges, eigenständig wertvolles Produkt.**

* Lebenskompass (Reflexionsmodell, beide Einstiege)
* hochwertige, psychologisch fundierte Inhalte
* Reflexionsfragen und Übungen
* selbst formulierte Erkenntnisse und transparente Muster (Abschnitt 6.3)
* Wege und Perspektivwechsel
* persönliche Experimente (optional mit Wenn-dann-Plan)
* Beobachtungen und Entwicklung
* redaktionell entwickelte Impulse
* lokale, selbst aktivierte Erinnerungen
* Hilfehinweise und Schutzregeln
* lokale Datenspeicherung, Nutzung ohne Konto
* keine KI-Aufrufe, keine verpflichtende Cloudverbindung, keine laufenden KI-Kosten

**Free wird nicht künstlich eingeschränkt.** Die inhaltliche Qualität liegt nicht hinter einer Bezahlschranke. Es gibt keine Mengenbegrenzungen für Reflexionen, Wege oder Erkenntnisse.

## PLUS – kostenpflichtige KI-Begleitung

Plus baut auf derselben Methode auf und ergänzt individuelle, kontinuierliche Begleitung. Mögliche Leistungen:

* persönlicher KI-Coach im jeweiligen Kontext
* dialogische Reflexion mit gezielten Rückfragen
* individuelle Vertiefung
* Erkennen von Zusammenhängen zwischen Lebensbereichen
* persönliche Memory-Funktion
* langfristige Entwicklungsrückblicke
* individuelle Impulse
* adaptive Fragen und Empfehlungen
* personalisierte Lebenswege
* Cloud-Synchronisierung (mit Nutzerkonto)

Umfang des **ersten Plus-Prototyps:** Abschnitt 85 und `ARCHITECTURE.md` §7.3.

## Grundsätze

* Plus-Funktionen werden nicht durch Abwertung von Free attraktiv gemacht.
* Hinweise auf Plus sind ehrlich und zurückhaltend; keine Verknappungs- oder Druckmechanik (Abschnitt 67).
* Preise werden separat getestet (offen).
* Die kostenlose Version darf nicht wie eine Demo wirken.

---

# 70. ERWEITERBARKEIT

Die Architektur muss spätere Lebensbereiche und Inhalte ermöglichen.

Neue Bereiche, Perspektiven-Inhalte, Übungen und Module müssen hinzugefügt werden können, ohne das Kernsystem neu zu bauen.

---

# 71. LANGFRISTIGE PRODUKTARCHITEKTUR

```text
                      MEIN LEBENSPLAN
                 (Leben bewusster gestalten)
                            │
                      LEBENSKOMPASS
             (Reflexionsmodell + Erkenntnis-Schleife)
                            │
        ┌───────────────────┼───────────────────┐
        ↓                   ↓                   ↓
  Selbstverständnis   Möglichkeiten        Entwicklung
  (Wahrnehmen,        (Wege, Experimente,  (Integrieren,
   Verstehen)          Alltag)              Rückblick)
        │                   │                   │
        └───────────────────┼───────────────────┘
                            │
              FREE: Methode, Inhalte, lokal
                            │
         PLUS: individuelle KI-Begleitung durch die Methode
```

---

# 72. SUCCESS METRICS

## Impact Metrics (vorrangig)

* wahrgenommene Klarheit
* Selbstwirksamkeit
* Orientierung
* Entscheidungsfähigkeit
* Qualität der Erkenntnisse (aus Nutzersicht)
* wahrgenommener persönlicher Nutzen

## Produktmetriken (nachrangig)

* Aktivierung (erste Reflexion, erste Erkenntnis)
* Rückkehr aus eigenem Antrieb
* ausgewertete Experimente
* Plus-Nutzung und Conversion

Engagement allein ist kein Produktziel.

**Offen:** ob und wie in Free überhaupt Nutzungsdaten erhoben werden (Free ist ohne verpflichtende Cloudverbindung konzipiert; siehe Abschnitt 82).

---

# 73. PRODUKTERFOLG

Die App ist erfolgreich, wenn Nutzer sagen:

> „Ich verstehe mich besser.“

> „Ich sehe Möglichkeiten, die ich vorher nicht gesehen habe.“

> „Ich weiß, was mir wichtig ist.“

> „Ich kann Entscheidungen bewusster treffen.“

> „Ich weiß, welchen nächsten Schritt ich ausprobieren möchte.“

> „Ich fühle mich selbstwirksamer.“

---

# 74. WICHTIGSTE PRODUKTREGELN

Diese Regeln gelten bei jeder Entscheidung:

### 1.

**Der Lebenskompass ist das Produktzentrum.**

### 2.

**Selbstverständnis ist die Grundlage, bewusste Lebensgestaltung das Ziel.**

### 3.

**Free ist vollwertig ohne KI. Plus begleitet individuell durch dieselbe Methode.**

### 4.

**KI ist kein eigener Bereich, sondern kontextbezogene Begleitung in Plus.**

### 5.

**Alles ist möglich.**

### 6.

**Möglichkeiten vor Empfehlungen.**

### 7.

**Empfehlungen vor Entscheidungen nur auf Wunsch.**

### 8.

**Hypothesen statt Wahrheiten – keine statischen Persönlichkeitslabels.**

### 9.

**Eine gute Erkenntnis ist wichtiger als viele Fragen.**

### 10.

**Memory bewahrt Relevantes, nicht alles.**

### 11.

**Jede Funktion zahlt auf einen JTBD ein.**

### 12.

**Psychologie dient dem Menschen, nicht der Manipulation.**

### 13.

**Engagement ist kein höheres Ziel als Nutzerwohl.**

### 14.

**Die App darf auch schweigen.**

---

# 75. PHASENPLAN

*(ersetzt den Phasenplan aus v1.0)*

Iteratives Vorgehen, keine vollständige App in einem Schritt. Nach jeder Phase: testen, dokumentieren, Status abstimmen.

| Phase | Inhalt | Stufe | Status |
|---|---|---|---|
| **0 – Free-Grundgerüst** | Flutter-Projekt, Architektur, Theme, Routing, lokale Persistenz, erste Screens (Onboarding, Heute, Lebenskompass, Wege, Entwicklung, Profil) ohne Konto und ohne KI | Free | weitgehend umgesetzt (Stand Code 2026-11-22); muss an das Reflexionsmodell angepasst werden |
| **1 – Methodik und Inhalte** | Unterthemen, Fragen, Antwortvorschläge, Vertiefungspfade, Free-Muster, Übungen; Nutzerführung, Erkenntnislogik, Möglichkeitenentwicklung; Antwort-Metadaten; Schutz- und Verweisregeln; fachliche Prüfung sensibler Inhalte | Free | **in Arbeit:** Entwürfe in `docs/methodik/` (Stand 2026-11-22), Freigaben offen; **keine Implementierung** |
| **2 – Reflexionsmodell (Free)** | lokales Datenmodell, beide Einstiege, Landkarte, Reflexion mit drei Zugängen und Tiefenleitplanke, Erkenntnisse mit Status | Free | offen |
| **3 – Wege und Experimente** | Wege aus dem Modell, Vergleich, Experimente mit optionalem Wenn-dann-Plan und Auswertung | Free | offen |
| **4 – Heute und Entwicklung** | ruhiger Einstieg, Aufgreifen offener Experimente/Fragen, Rückblick | Free | offen |
| **5 – Schutz, Datenschutz, Erinnerungen** | Hilfehinweise, Export/Löschung, Datenschutzinformationen, optionale lokale Erinnerungen | Free | offen |
| **6 – Qualität und Free-Release** | Tests, Accessibility, Nutzertests der Produktannahmen | Free | offen |
| **7 – Plus-Grundlage** | Konto, Einwilligung, Cloud-Synchronisierung, Lösch- und Exportkonzept | Plus | offen |
| **8 – Plus-KI-Prototyp** | KI-Begleitung im Kontext, Safety-Pipeline, bestätigte Erkenntnisse als Memory, Zugriffskontrolle, Nutzungslimits | Plus | offen |
| **9 – Plus-Monetarisierung** | Abonnement, Store-Anbindung | Plus | offen |
| **10 – Plus-Erweiterungen** | Entwicklungsrückblicke, personalisierte Impulse und Wege, weitere Engines nach Bedarf | Plus | offen |
| **Ausbaustufe „Möglichkeiten im Alltag“** | Abschnitt 9a | Free/Plus | Zeitpunkt offen |

Die Reihenfolge der Phasen 7–10 und die Einordnung der Ausbaustufe „Möglichkeiten im Alltag“ werden vor Beginn der jeweiligen Phase bestätigt.

---

# 76. ENTWICKLUNGSREGEL

Vor jeder neuen Funktion:

1. Welcher JTBD wird erfüllt?
2. Welcher Lebensbereich, welche Perspektive bzw. welcher Schritt der Erkenntnis-Schleife wird verwendet?
3. Welche Nutzeremotion soll entstehen?
4. Ist die Funktion wirklich notwendig?
5. Kann sie später erweitert werden?
6. Welche Daten benötigt sie?
7. Welche Daten muss sie NICHT speichern?
8. Funktioniert sie in Free ohne KI, ohne Konto und offline? Falls sie Plus-exklusiv ist: Warum?
9. Braucht sie KI? Falls ja: welche Komponente?
10. Welche Schutz- und Datenschutzregeln gelten? Entstehen sensible Inhalte?

Wenn diese Fragen nicht beantwortet werden können:

**Funktion nicht implementieren.**

---

# 77.–79. CODE-QUALITÄT, ENVIRONMENT, TESTING

→ **Verschoben** nach `ARCHITECTURE.md` §5.5 (Code-Qualität), §13 (Environment und Secrets) und §14 (Teststrategie).

---

# 80. ACCESSIBILITY

Die App muss von Anfang an barrierearm konzipiert werden.

Berücksichtigen:

* ausreichende Kontraste
* Dynamic Type
* Screen Reader
* semantische Labels
* Touch Targets
* verständliche Sprache
* keine Information ausschließlich über Farbe

---

# 81. PRIVACY BY DESIGN

Datenschutz von Anfang an.

Prinzipien:

* Datenminimierung
* Zweckbindung
* Nutzerkontrolle
* Löschbarkeit
* Exportierbarkeit
* sichere Speicherung
* sichere Übertragung
* minimale KI-Kontextübertragung
* keine unnötige Speicherung von Gesprächsdetails

Konkretisierung:

* **Free:** Alle Daten bleiben auf dem Gerät. Kein Konto, keine Übertragung an eigene Server.
* **Plus:** Reflexionsinhalte können besondere Kategorien personenbezogener Daten nach Art. 9 DSGVO berühren (z. B. Gesundheit, psychisches Wohlbefinden, Weltanschauung, Sexualleben). Cloud-Speicherung und KI-Verarbeitung erfolgen deshalb nur mit **ausdrücklicher Einwilligung,** mit Datenminimierung und vollständiger Löschbarkeit.
* Der Wechsel von Free zu Plus überträgt Daten nur nach informierter Zustimmung.

Technisches Datenschutz- und Löschkonzept: `ARCHITECTURE.md` §12.

---

# 82. ANALYTICS

Analytics darf Produktqualität messen, aber keine persönlichen Inhalte sammeln.

* Keine Inhalte aus Reflexionen, Erkenntnissen, Freitexten oder Gesprächen als Analytics-Events.
* Events beschreiben höchstens, *dass* etwas passiert ist (z. B. „Reflexion abgeschlossen“), nie *was.*
* **Offen:** ob und wie in Free Nutzungsdaten erhoben werden (z. B. gar nicht, nur mit Opt-in, nur anonym). Free ist ohne verpflichtende Cloudverbindung konzipiert.

---

# 83. MASTER USER JOURNEY

```text
DOWNLOAD
   ↓
START OHNE KONTO
   ↓
Einstieg: „Was beschäftigt dich gerade?“  ODER  „Welchen Bereich möchtest du betrachten?“
   ↓
erste Reflexion (Ausgangsfrage + höchstens 2–3 Vertiefungen)
   ↓
erste Erkenntnis (selbst formuliert oder transparente Verknüpfung)
   ↓
erste Möglichkeiten / Wege
   ↓
kleines Experiment (optional Wenn-dann-Plan, optional lokale Erinnerung)
   ↓
Rückkehr aus eigenem Antrieb („Heute“ greift das Experiment auf)
   ↓
Auswertung: „Was hast du bemerkt?“ → neue Erkenntnis
   ↓
Lebenskompass entwickelt sich → neue Perspektiven → neue Wege
   ↓
optional: Plus – individuelle KI-Begleitung durch dieselbe Methode
```

---

# 84. DAS GEHEIME HERZ DER APP

Die App soll nicht primär sagen:

> „Erreiche dein Ziel.“

Sondern:

> **„Verstehe, was dir wichtig ist. Entdecke, was möglich ist. Entscheide, was du ausprobieren möchtest. Und lerne auf dem Weg mehr über dich selbst.“**

---

# 85. DEFINITION OF DONE

## Free-MVP

Das Free-MVP ist nicht fertig, wenn alle Screens existieren. Es ist fertig, wenn ein Nutzer:

1. die App **ohne Konto** nutzen kann; alle Daten bleiben auf dem Gerät,
2. über einen der beiden Einstiege beginnen kann,
3. eine Reflexion mit den drei Zugängen und der Tiefenleitplanke durchlaufen kann,
4. mindestens eine **Erkenntnis** erhält (selbst formuliert oder transparente Verknüpfung) und sie bestätigen, verändern oder verwerfen kann,
5. seinen Lebenskompass als Landkarte sehen und verändern kann,
6. mehrere Möglichkeiten / Wege entdecken und vergleichen kann,
7. ein kleines Experiment wählen kann (optional mit Wenn-dann-Plan),
8. das Experiment auswerten kann,
9. später ohne Druck wieder einsteigen kann,
10. seine Entwicklung über Zeit nachvollziehen kann,
11. seine Daten einsehen, exportieren und löschen kann,
12. jederzeit Hilfehinweise findet,
13. die App **vollständig ohne KI, Backend und Internet** als verständliches, wertvolles Produkt erlebt.

Zusätzlich gilt: Sensible Inhalte sind vor Veröffentlichung fachlich geprüft (Abschnitt 39). Lokale Erinnerungen sind möglich, aber **ob sie Teil des Free-MVP sind, ist offen.**

## Erster Plus-Prototyp

1. Konto erstellen, ausdrückliche Einwilligung zur Cloud- und KI-Verarbeitung,
2. bestehende lokale Daten nach Zustimmung übernehmen,
3. Cloud-Synchronisierung,
4. KI-Begleitung kontextbezogen in mindestens einem Bereich der App,
5. Safety-Pipeline mit deterministischen Regeln vor und nach der KI,
6. vom Nutzer bestätigte Erkenntnisse als persönliche Memory,
7. Zugriffskontrolle und Nutzungslimits serverseitig,
8. vollständige Löschung von Konto und Cloud-Daten.

---

# 86. FINALER PRODUKTSATZ

**Mein Lebensplan ist ein persönlicher Orientierungsraum, der Menschen hilft, sich selbst und ihre Lebenssituation besser zu verstehen, Zusammenhänge zwischen Wünschen, Bedürfnissen und Lebensentscheidungen zu erkennen, neue Möglichkeiten zu entdecken und ihr Leben bewusster zu gestalten – ohne ihnen vorzuschreiben, wer sie sein oder wie sie leben sollen.**

---

# 87. ANWEISUNG AN CLAUDE CODE

→ **Verschoben** nach [`CLAUDE.md`](./CLAUDE.md).

---

# END OF MASTER SPECIFICATION

# MEIN LEBENSPLAN v1.1
