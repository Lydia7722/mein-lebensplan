# MASTER SPECIFICATION

# MEIN LEBENSPLAN

## Product, UX, AI & Technical Architecture

### Version 1.0, in Überarbeitung (Version 1.1 in Arbeit)

> **Überarbeitungsstand 2026-11-21.** Die strategische Neuausrichtung läuft. Bereits überarbeitet: Abschnitt 5/6 (Lebenskompass als Reflexionsmodell) und Abschnitt 9a (Möglichkeiten im Alltag, geplante Ausbaustufe). Neu ergänzend: [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md). Abschnitte, die noch an das Reflexionsmodell oder die Free-/Plus-Strategie angepasst werden müssen, sind mit „⚠ Anpassung ausstehend“ markiert. Weitere Abschnitte (u. a. Monetarisierung §69, MVP-Definition §85, Phasenplan §75) werden nach Klärung der offenen Entscheidungen überarbeitet.

---

# 0. SYSTEM INSTRUCTION FOR CLAUDE CODE

Du entwickelst die App **„Mein Lebensplan“** auf Grundlage dieses Dokuments.

Dieses Dokument ist die zentrale fachliche und technische **Source of Truth**.

## Absolute Regeln

1. Verändere keine grundlegenden Produktentscheidungen eigenständig.
2. Wenn technische Entscheidungen notwendig sind, wähle die einfachste robuste Lösung.
3. Architektur muss modular und später erweiterbar sein.
4. Keine KI-Funktion darf als separater „KI-Bereich“ im UI erscheinen.
5. KI ist eine unsichtbare, allgegenwärtige Intelligenzschicht.
6. Der Lebenskompass ist das methodische Zentrum der Anwendung.
7. Jede Funktion muss mindestens auf einen definierten JTBD einzahlen.
8. Personalisierung darf Nutzer niemals statisch klassifizieren.
9. „Alles ist möglich“ ist ein zentrales Produktprinzip.
10. Die App soll Möglichkeiten eröffnen, nicht Lebensentscheidungen für den Nutzer treffen.
11. Datenschutz und Nutzerkontrolle sind Architekturprinzipien, keine nachträglichen Features.
12. Keine API Keys, Secrets oder personenbezogenen Daten hardcoden.
13. Bei unklaren technischen Details zuerst die bestehende Architektur prüfen und dann eine möglichst reversible Entscheidung treffen.
14. Vor größeren Änderungen die Auswirkungen auf bestehende Module prüfen.
15. Schreibe sauberen, modularen, dokumentierten und testbaren Code.

---

# 1. PRODUKTIDENTITÄT

## Produktname

**Mein Lebensplan**

## Produktidee

Mein Lebensplan ist eine persönliche digitale Begleitung, die Menschen dabei unterstützt,

* sich selbst besser zu verstehen,
* eigene Bedürfnisse und Wünsche zu erkennen,
* Möglichkeiten zu entdecken,
* verschiedene Lebenswege sichtbar zu machen,
* Entscheidungen bewusster zu treffen,
* konkrete nächste Schritte zu entwickeln,
* und sich langfristig weiterzuentwickeln.

Die App soll kein klassischer To-do-, Ziel- oder Coaching-Tracker sein.

Sie ist ein **dynamisches persönliches Orientierungssystem**.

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

---

# 3. DAS ZENTRALE PRODUKTVERSPRECHEN

Der Nutzer soll nach längerer Nutzung sagen können:

> „Ich weiß besser, was mir wichtig ist, welche Möglichkeiten ich habe und welche 2–4 Wege ich konkret einschlagen könnte, um mich weiterzuentwickeln.“

Die App soll nicht die eine richtige Antwort liefern.

Sie soll:

> **Klarheit schaffen, Möglichkeiten eröffnen und Selbstwirksamkeit stärken.**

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

Sie sind ein **Gestaltungsprinzip** für Produkt, UX und Coach.

---

# 5. DER LEBENSKOMPASS

Der Lebenskompass ist das methodische Zentrum der App.

Er ist kein statisches Persönlichkeitsprofil und kein Fragebogen.

Er ist ein **dynamisches Erkenntnisinstrument**: Er hilft Menschen, ihre aktuelle Lebenssituation differenziert zu erfassen, besser zu verstehen und daraus eigene Möglichkeiten für die Zukunft abzuleiten.

> Methodische und wissenschaftliche Begründung: [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md). Das dort beschriebene Reflexionsmodell ist eine **eigene konzeptionelle Synthese** auf Basis etablierter Forschung. Es ist **nicht wissenschaftlich validiert** und wird auch nicht als validiert dargestellt.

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

---

# 6. LEBENSKOMPASS – REFLEXIONSMODELL

**Status:** vorläufige Struktur, Stand 2026-11-21. Konkrete Unterthemen, Fragen, Antwortvorschläge und Vertiefungspfade werden noch gemeinsam ausgearbeitet. Dieses Modell **ersetzt** die bisherigen „sieben Ebenen“ (Überführung siehe 6.5).

Das Modell verbindet **äußere Lebensrealität** mit **innerem Erleben** in drei Ebenen:

```text
EBENE 1 – LEBENSWELT    ×    EBENE 2 – PERSPEKTIVEN    →    EBENE 3 – ERKENNTNISSE
(10 Lebensbereiche)          (7 Reflexionsperspektiven)      (Hypothesen, vom Nutzer
                                                              bestätigt, verändert
                                                              oder verworfen)
```

Das Modell ist eine **Landkarte, kein Pensum.** Nutzer wählen die Bereiche, die sie gerade beschäftigen, und vertiefen dort so weit, wie es für sie sinnvoll ist. Nicht jeder Nutzer durchläuft alle Ebenen.

## 6.1 Ebene 1 – Lebenswelt

Vorläufig zehn Lebensbereiche:

1. Arbeit & Beruf
2. Finanzen & Sicherheit
3. Gesundheit & Körper
4. Liebe & Partnerschaft
5. Familie & Freundschaften
6. Wohnen & Lebensumfeld
7. Freizeit & Erleben
8. Persönliche Entwicklung
9. Sinn & innere Ausrichtung
10. Alltag & Lebensgestaltung

Die Bereiche sind ein konzeptioneller Vorschlag und **noch nicht validiert.** Sie sollen möglichst viele Lebenssituationen abbilden, ohne Menschen in starre Kategorien einzuteilen.

* Jeder Bereich ist optional. „Trifft gerade nicht zu“ ist eine gültige Antwort.
* Neue oder anders zugeschnittene Bereiche müssen ohne Architekturänderung möglich sein (Abschnitt 70).
* Abgleich mit OECD, WHOQOL und Cummins sowie bekannte Lücken und Überschneidungen: `PSYCHOLOGICAL_FOUNDATION.md` Abschnitt 3.2.

## 6.2 Ebene 2 – Reflexionsperspektiven

Jeder Lebensbereich kann aus sieben Perspektiven betrachtet werden:

1. **Situation:** Wie sieht meine aktuelle Situation aus?
2. **Erleben:** Wie geht es mir damit?
3. **Bedürfnisse:** Was brauche ich?
4. **Werte & Motive:** Was ist mir wirklich wichtig – und warum?
5. **Ressourcen & Möglichkeiten:** Was steht mir zur Verfügung?
6. **Spannungen & Zusammenhänge:** Was passt zusammen, was widerspricht sich?
7. **Wünsche & Richtung:** Wie möchte ich meine Situation gestalten?

Die Reihenfolge ist eine sinnvolle Standardreihenfolge (beschreiben → verstehen → gestalten), **keine Pflicht.** Der Einstieg ist bei jeder Perspektive möglich.

Die Abgrenzung zwischen Situation, Erleben, Bedürfnis, Wert, Motiv, Wunsch, Richtung, Ziel, Ressource und Möglichkeit ist für alle Inhalte **verbindlich** (`PSYCHOLOGICAL_FOUNDATION.md` Abschnitt 3.4). Wünsche sind nicht automatisch Ziele (Abschnitt 7).

## 6.3 Ebene 3 – Erkenntnisse

Aus der Reflexion entstehen persönliche Erkenntnisse, insbesondere:

* erkannte Bedürfnisse und Werte
* Zusammenhänge zwischen verschiedenen Lebensbereichen
* wiederkehrende Themen und Spannungen
* vorhandene Ressourcen
* Wünsche und persönliche Prioritäten
* mögliche Entwicklungsrichtungen

Regeln:

* Erkenntnisse werden **nicht** als Tatsachen oder stabile Persönlichkeitsmerkmale behandelt.
* Jede vorgeschlagene Erkenntnis ist eine **Hypothese,** die der Nutzer **bestätigen, verändern oder verwerfen** kann. Auch bestätigte Erkenntnisse beschreiben den aktuellen Stand.
* Jede vorgeschlagene Erkenntnis macht nachvollziehbar, aus welchen Antworten sie abgeleitet ist.
* **Free:** vom Nutzer selbst formulierte Erkenntnisse und einfache, regelbasierte, transparente Muster (z. B. „Freiheit taucht in drei Bereichen auf“), ohne KI.
* **Plus:** zusätzlich KI-gestützte Hypothesen, nach denselben Regeln.

## 6.4 UX-Prinzip: Offenheit mit Orientierung

Die Reflexion muss leicht, intuitiv und unbeschwert funktionieren.

Jede relevante Frage ermöglicht möglichst drei Zugänge:

* Auswahl aus passenden Vorschlägen
* eigene Formulierung per Freitext
* „Ich weiß es noch nicht“ bzw. Unterstützung bei der Orientierung

Regeln:

* Die App setzt **niemals** voraus, dass ein Nutzer bereits weiß, was ihn beschäftigt oder was er braucht.
* Antwortvorschläge passen zur jeweiligen Frage und Perspektive, schließen sich nicht gegenseitig aus und erlauben Mehrfachauswahl, wo das inhaltlich sinnvoll ist.
* Die Reflexion wird schrittweise vertieft. Die App bietet sinnvolle Vertiefung an, erzeugt aber **keine endlosen Frageketten.** Jede Vertiefung hat einen natürlichen Endpunkt.
* „Ich weiß es noch nicht“ und „für heute genug“ sind gültige Zustände, kein Scheitern.

Details, auch zur Orientierung ohne KI: `PSYCHOLOGICAL_FOUNDATION.md` Abschnitt 4.

## 6.5 Überführung der bisherigen sieben Ebenen (überholt)

Die bisherige Struktur „Ebene 1–7“ (MASTER_SPEC v1.0) ist durch das Reflexionsmodell ersetzt. Ihre Inhalte gehen wie folgt auf:

| Bisherige Ebene | Geht auf in | Anmerkung |
|---|---|---|
| 1 – Was macht mich aus? (Eigenschaften, Interessen, Stärken, Erfahrungen, Muster, Energiegeber/-räuber) | Ressourcen & Möglichkeiten (Stärken, Interessen, Erfahrungen); Erleben (was Energie gibt/nimmt); Erkenntnisse (wiederkehrende Muster) | **Offen:** Es gibt keinen eigenen, bereichsübergreifenden Ort für Eigenschaften und Interessen. |
| 2 – Was ist mir wichtig? | Werte & Motive | Werte werden pro Bereich erfragt und auf Ebene 3 bereichsübergreifend zusammengeführt. |
| 3 – Was brauche ich? | Bedürfnisse | Bisherige Beispiellisten überschneiden sich mit den Werten (Sicherheit, Ruhe, Anerkennung). Sie werden nach der Begriffsabgrenzung neu sortiert. |
| 4 – Was wünsche ich mir? | Wünsche & Richtung | Abschnitt 7 gilt unverändert. |
| 5 – Wie möchte ich leben? | Wünsche & Richtung; bereichsübergreifend auf Ebene 3 | – |
| 6 – Wie möchte ich nicht leben? | Wünsche & Richtung (Einstieg über Abgrenzung) | Bleibt als ausdrücklicher Zugang erhalten. Eine Umformulierung in eine Annäherungsrichtung wird angeboten, nicht erzwungen. |
| 7 – Was möchte ich bewirken? | Lebensbereich „Sinn & innere Ausrichtung“; Werte & Motive | Weiterhin gilt: „ZDE“ nicht im UI, kein Pflichtkonzept, der Nutzer muss keinen Zweck definieren. |

Die bisherigen Beispiellisten (Werte, Bedürfnisse, Wünsche, Negativdefinitionen) bleiben **Rohmaterial für Antwortvorschläge.** Sie werden bei der inhaltlichen Ausarbeitung nach den Qualitätskriterien (`PSYCHOLOGICAL_FOUNDATION.md` Abschnitt 7) geprüft.

---

# 7. WÜNSCHE SIND NICHT AUTOMATISCH ZIELE

Die KI muss zwischen oberflächlichem Wunsch und tieferliegendem Bedürfnis unterscheiden.

Beispiel:

USER:
„Ich möchte reich sein.“

COACH:

„Was würde sich in deinem Leben verändern, wenn du reich wärst?“

USER:
„Ich müsste nicht mehr in meinem Job arbeiten.“

COACH:

„Was fehlt dir in deinem Job?“

USER:
„Zeit für meine Familie.“

Der ursprüngliche Wunsch „reich werden“ ist damit möglicherweise nur ein Mittel.

Die KI darf diesen Zusammenhang vorsichtig sichtbar machen.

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

Beispiel:

> „Ich sehe aktuell vier mögliche Wege.“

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
* **Sensible Suchen:** Bei Suchbegriffen mit Bezug zu Gesundheit, psychischer Belastung, Finanzen in Notlagen o. Ä. weist die App darauf hin, dass der Suchbegriff an den externen Dienst übertragen wird. **Krisen- und Hilfeangebote** bleiben feste, deterministische Hinweise der Safety-Schicht und werden nicht über eine Kartensuche vermittelt.
* **Free und Plus (Vorschlag):** Free enthält die redaktionellen Ideen und den Absprung zur Kartensuche (keine KI, keine API-Kosten, kein Backend). Plus kann Ideen zusätzlich per KI auf die persönliche Situation zuschneiden. Die Ortssuche bleibt gleich.

## Beispielhafte Zuordnung zu Lebensbereichen

Nur zur Illustration, keine finalen Inhalte:

| Lebensbereich | Beispiele | Kostenlose / niedrigschwellige Beispiele |
|---|---|---|
| Gesundheit & Körper | Yoga, Fitness, Schwimmen | Spaziergänge, Lauftreffs, Outdoor-Fitnessgeräte im Park |
| Persönliche Entwicklung | Workshops, Kurse, Weiterbildung | Bibliotheken, offene Vorträge, Online-Kurse |
| Freizeit & Erleben | Veranstaltungen, Kultur, Naturangebote | Wanderwege, kostenlose Museumstage, Parks |
| Familie & Freundschaften | Familienangebote, Vereine, Freizeitaktivitäten | Spielplätze, Familienzentren, Nachbarschaftstreffs |
| Sinn & innere Ausrichtung | Meditation, Achtsamkeit, Gemeinschaften | Offene Meditationsgruppen, Ehrenamt |
| Arbeit & Beruf | Netzwerktreffen, Coworking, Gründungsangebote | Gründungsberatung öffentlicher Stellen, Meetups |

## Zuordnung (Entwicklungsregel, Abschnitt 76)

* **JTBD:** 3 – Möglichkeiten entdecken; 5 – Gestaltung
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

→ nächster konkreter Schritt.

## Stufe 3 – Nutzer bittet um Orientierung

Wenn der Nutzer sagt:

> „Ich kann mich nicht entscheiden. Was würdest du tun?“

darf die KI stärker einordnen.

Beispiel:

> „Wenn ich das zusammennehme, was du bisher über deine Bedürfnisse, Werte und Erfahrungen erzählt hast, erscheint mir Weg B momentan am stimmigsten, vor allem weil …“

Danach:

> „Das ist keine objektiv richtige Entscheidung. Weg A würde stärker auf Sicherheit einzahlen, Weg C stärker auf Freiheit.“

Die KI unterstützt die Entscheidung, übernimmt sie aber nicht.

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

---

# 12. KERN-JTBD

Die folgenden Jobs to Be Done bilden die funktionale Grundlage.

## JTBD 1 – Orientierung

„Ich möchte verstehen, wo ich gerade im Leben stehe.“

## JTBD 2 – Selbstverständnis

„Ich möchte verstehen, was mir wirklich wichtig ist und warum.“

## JTBD 3 – Möglichkeiten entdecken

„Ich möchte Möglichkeiten sehen, auf die ich allein vielleicht nicht gekommen wäre.“

## JTBD 4 – Entscheidung

„Ich möchte verschiedene Wege abwägen und bewusst entscheiden.“

## JTBD 5 – Gestaltung

„Ich möchte mein Leben aktiv gestalten und konkrete Schritte gehen.“

## JTBD 6 – Entwicklung

„Ich möchte aus meinen Erfahrungen lernen und mich weiterentwickeln.“

## JTBD 7 – Begleitung

„Ich möchte über längere Zeit einen verlässlichen Ort haben, an dem ich meine Entwicklung reflektieren kann.“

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

Die Zielgruppe wird nicht über starre Personas allein definiert.

Es werden drei Dimensionen kombiniert:

## Dimension A – Lebenssituation

Beispiele:

* berufliche Veränderung
* Beziehung
* Familienphase
* Neuorientierung
* Überforderung
* Aufbruch
* persönliches Wachstum
* finanzielle Veränderung
* Ruhestand
* Neustart

## Dimension B – Wunsch / Bedürfnis

Beispiele:

* glücklich werden
* sich selbst finden
* reich werden / finanzielle Freiheit
* Freiheit
* Sicherheit
* berufliche Erfüllung
* Beziehungen
* Wirkung
* Entwicklung

## Dimension C – UX-/Begleitbedarf

Beispiele:

* Orientierung
* Inspiration
* Struktur
* Reflexion
* Herausforderung
* emotionale Unterstützung
* konkrete Handlungsschritte
* Möglichkeiten

Zielgruppen entstehen aus Kombinationen dieser Dimensionen.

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

# 16. LIMBIC® MAP UND MOTIVATION

Die Limbic® Map und weitere Motivationsmodelle dienen als internes Design- und Personalisierungsmodell.

Sie dürfen nicht als starres Nutzeretikett verwendet werden.

Nicht:

> „Du bist Typ X.“

Sondern:

> „In dieser Situation scheint Sicherheit für dich gerade eine hohe Bedeutung zu haben.“

Motivationsdimensionen können beispielsweise beeinflussen:

* Sprache
* Bildwelt
* UX
* Impulse
* Empfehlungen
* Coach-Verhalten
* Motivation

Menschen dürfen mehrere und wechselnde Motivationsmuster haben.

---

# 17. PERSONAS

Personas werden später als UX-Testfälle erstellt.

Eine Persona enthält:

* Lebenssituation
* JTBD
* Bedürfnisse
* Wünsche
* Werte
* Motivationsmuster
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

# 19. DAILY ANCHOR

Mein Lebensplan soll ein täglicher Anker sein:

* Ruhepol
* Motivator
* Reflexionsraum
* Orientierungspunkt

Der Nutzer soll nicht das Gefühl haben:

> „Ich muss heute eine Aufgabe erledigen.“

Mögliche Zustände:

### „Heute ist etwas für dich da.“

### „Du kannst heute einfach ankommen.“

### „Heute musst du nichts tun.“

Auch keine Interaktion ist ein gültiger Zustand.

---

# 20. KEIN KI-TAB

Es gibt keinen Menüpunkt:

> „KI“

und keinen separaten:

> „ChatGPT“

Die KI ist in die gesamte Anwendung integriert.

Der Nutzer erlebt:

> **Mein Lebensplan**

nicht:

> ein KI-System.

---

# 21. HAUPTNAVIGATION

Die finale Navigation muss übersichtlich bleiben.

Empfohlene Kernbereiche:

1. **Heute**
2. **Lebenskompass**
3. **Meine Wege**
4. **Entwicklung**
5. **Profil**

Der Coach erscheint kontextbezogen und ist kein eigener KI-Tab.

---

# 22. SCREEN-DOKUMENTATIONSSTANDARD

Jeder Screen muss nach diesem Schema beschrieben werden:

### Ziel des Screens

Warum existiert er?

### Leitfrage

Welche Frage steht im Mittelpunkt?

### Inhalte

Welche Informationen sieht der Nutzer?

### Interaktionen

Was kann er tun?

### KI im Hintergrund

Welche KI-Funktionen laufen?

### Emotion

Welche Emotion soll der Nutzer mitnehmen?

Zusätzlich für die technische Spezifikation:

### JTBD

Welcher Job wird erfüllt?

### Lebenskompass-Bezug

Welche Ebene wird genutzt?

### Success Criteria

Woran erkennen wir, dass der Screen funktioniert?

---

# 23. KI-ARCHITEKTUR

Die KI ist modular aufgebaut.

```text
G1 JTBD Engine
G2 Context Engine
G3 Memory Engine
G4 Insight Engine
G5 Coach Engine
G6 Recommendation Engine
G7 Personalization Engine
G8 Push Engine
G9 Safety & Boundaries
```

Diese Module sind interne Architekturkomponenten.

Sie werden nicht als UI sichtbar.

---

# 24. G1 – JTBD ENGINE

Aufgabe:

Erkennen, welcher persönliche Job aktuell relevant ist.

Input:

* Nutzerinteraktion
* Lebenskompass
* Ziele
* aktuelle Situation
* Gesprächskontext
* gespeicherte Insights

Output:

```text
currentJTBD
confidence
reason
```

---

# 25. G2 – CONTEXT ENGINE

Ermittelt den aktuellen Kontext.

Beispiele:

* Tageszeit
* aktueller Lebensbereich
* aktive Ziele
* offene Fragen
* letzte Interaktion
* relevante Insights
* aktuelle Lebenssituation

Context darf nicht automatisch als dauerhafte Memory gespeichert werden.

---

# 26. G3 – MEMORY ENGINE

Grundprinzip:

> Nicht alles speichern. Das Wesentliche bewahren.

Es gibt mehrere Ebenen.

### Conversation Memory

Kurzfristiger Gesprächskontext.

### Personal Memory

Relevante langfristige Informationen.

### Insight Memory

Erkenntnisse über den Nutzer.

### Development Snapshot

Verdichteter Entwicklungsstand.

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

---

# 28. MEMORY-PRINZIP

Die KI muss zwischen:

### Fakt

„Der Nutzer arbeitet aktuell in Bereich X.“

### Präferenz

„Der Nutzer bevorzugt morgens kurze Reflexionen.“

### Hypothese

„Der Nutzer scheint Sicherheit aktuell stark zu gewichten.“

### Insight

„Der Nutzer hat erkannt, dass zeitliche Freiheit wichtiger ist als Status.“

unterscheiden.

Hypothesen dürfen nicht als Fakten behandelt werden.

---

# 29. G4 – INSIGHT ENGINE

Die Insight Engine erkennt mögliche persönliche Erkenntnisse.

Beispiel:

Der Nutzer sagt mehrfach:

* Geld ist wichtig.
* Eigentlich möchte ich mehr Zeit.
* Ich möchte weniger arbeiten.
* Familie ist mir wichtig.

Möglicher Insight:

> „Es scheint, dass hinter deinem Wunsch nach finanzieller Freiheit vor allem der Wunsch nach zeitlicher Freiheit steckt.“

Die KI muss dies als Hypothese formulieren:

> „Es scheint …“

nicht:

> „Der wahre Grund ist …“

Der Nutzer kann Insight bestätigen, verändern oder verwerfen.

---

# 30. G5 – COACH ENGINE

Der Coach ist die zentrale KI-Erfahrung der Plus-Version.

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

# 32. G6 – RECOMMENDATION ENGINE

Frage:

> „Was könnte diesem Menschen jetzt am meisten helfen?“

Mögliche Empfehlungen:

* Tagesfokus
* Impuls
* Lebensfrage
* Reflexion
* Coach-Gespräch
* nächster Schritt
* nichts

Empfehlungen sind nicht engagement-optimiert.

Grundregel:

> Recommend only when there is a meaningful reason to recommend.

---

# 33. G7 – PERSONALIZATION ENGINE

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
* Coach-Verhalten
* Interaktionsform
* Timing
* Themen
* Motivationsansprache

Explizite Präferenzen haben immer Vorrang vor implizit gelernten Präferenzen.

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

---

# 36. G8 – PUSH ENGINE

Push-Nachrichten sind persönliche Einladungen, keine Engagement-Tricks.

Mögliche Trigger:

* offene Frage
* persönlicher Gesprächsfaden
* vereinbarter nächster Schritt
* Ziel/Meilenstein
* relevante Erkenntnis
* Tagesfokus
* Wochenreflexion
* Coach-Impuls

Beispiele:

> „Ich habe eine Frage für dich …“

> „Möchtest du heute kurz darauf schauen?“

> „Du wolltest dich noch mit X beschäftigen. Wollen wir dort weitermachen?“

Keine:

> „Du warst schon 7 Tage nicht hier!“

Keine Schuldkommunikation.

---

# 37. G9 – SAFETY & BOUNDARIES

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

---

# 38. EMOTIONALE AUTONOMIE

Die App darf niemals suggerieren:

> „Nur ich verstehe dich.“

Stattdessen soll sie menschliche Beziehungen und professionelle Hilfe unterstützen.

Ziel:

> Der Nutzer soll durch die App autonomer werden, nicht abhängiger.

---

# 39. SAFETY STATES

Intern:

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
* keine tiefen explorativen Coaching-Fragen

---

# 40. DATENMODELL – USER

```text
User
- id
- email
- displayName
- createdAt
- updatedAt
- onboardingCompleted
- subscriptionTier
```

---

# 41. DATENMODELL – LIFE COMPASS

```text
LifeCompass
- id
- userId
- identitySignals
- values
- needs
- wishes
- desiredLife
- undesiredLife
- boundaries
- contribution
- lifeAreas
- currentPriorities
- vision
- updatedAt
- version
```

Die Struktur muss versionierbar sein.

---

# 42. DATENMODELL – LIFE AREA

```text
LifeArea
- id
- userId
- type
- title
- relevance
- status
- notes
- createdAt
- updatedAt
```

Mögliche Typen:

* Beruf
* Beziehungen
* Familie
* Finanzen
* Gesundheit
* Persönlichkeit
* Freizeit
* Sinn
* individuell

Neue Lebensbereiche müssen später ohne Architekturänderung hinzugefügt werden können.

> ⚠ **Anpassung ausstehend:** Fachlich gelten jetzt die zehn Lebensbereiche aus Abschnitt 6.1. Die Typenliste oben ist überholt. Datenmodelle (`LifeCompass` §41, `LifeArea` §42, `Insight` §45) werden bei der Umsetzung des Reflexionsmodells angepasst, u. a. für Einträge pro Lebensbereich × Perspektive und den Status „bestätigt / verändert / verworfen“. Noch keine technische Umsetzung.

---

# 43. DATENMODELL – GOAL

```text
Goal
- id
- userId
- title
- description
- lifeAreaId
- motivation
- status
- targetDate
- progress
- createdAt
- updatedAt
```

---

# 44. DATENMODELL – PATH

„Meine Wege“ beschreibt mögliche Wege.

```text
Path
- id
- userId
- title
- description
- relatedWish
- relatedNeeds
- relatedValues
- opportunities
- challenges
- openQuestions
- firstExperiment
- status
- createdAt
- updatedAt
```

Ein Nutzer kann mehrere Wege gleichzeitig betrachten.

---

# 45. DATENMODELL – INSIGHT

```text
Insight
- id
- userId
- statement
- category
- sourceContext
- confidence
- userConfirmed
- createdAt
- updatedAt
- expiresAt
```

---

# 46. DATENMODELL – MEMORY

```text
Memory
- id
- userId
- type
- content
- importance
- confidence
- source
- userConfirmed
- createdAt
- lastRelevantAt
- expiresAt
```

---

# 47. DATENMODELL – DEVELOPMENT SNAPSHOT

```text
DevelopmentSnapshot
- id
- userId
- periodStart
- periodEnd
- keyValues
- keyNeeds
- keyWishes
- majorChanges
- importantInsights
- activeLifeAreas
- currentGoals
- openQuestions
- developmentDirection
- generatedAt
- userConfirmed
```

---

# 48. DATENMODELL – RECOMMENDATION

```text
Recommendation
- id
- userId
- type
- title
- content
- relatedJTBD
- relatedLifeArea
- relatedGoal
- relatedInsight
- priority
- createdAt
- shownAt
- interactedAt
- dismissedAt
```

---

# 49. DATENMODELL – PERSONALIZATION PROFILE

```text
PersonalizationProfile
- userId
- communicationStyle
- preferredDepth
- preferredInteractionTypes
- preferredTimes
- coachChallengeLevel
- questionIntensity
- actionOrientation
- reflectionPreference
- topicPreferences
- motivationalSignals
- explicitPreferences
- inferredPreferences
- updatedAt
```

---

# 50. DATENMODELL – PUSH PREFERENCES

```text
NotificationPreferences
- userId
- pushEnabled
- preferredTimes
- preferredTypes
- frequency
- coachInvitationsEnabled
- quietHours
- updatedAt
```

---

# 51. DATENMODELL – CONVERSATION

```text
Conversation
- id
- userId
- contextType
- relatedLifeAreaId
- relatedGoalId
- relatedPathId
- startedAt
- endedAt
- summary
```

Einzelne Nachrichten können technisch kurzfristig verarbeitet werden.

Langfristig wird nur relevanter Kontext verdichtet gespeichert.

---

# 52. TECHNISCHE ARCHITEKTUR

## Frontend

**Flutter**

Ziel:

* iOS
* Android
* später optional Web

Flutter-Code muss modular aufgebaut werden.

---

# 53. EMPFOHLENE FLUTTER-STRUKTUR

```text
lib/
  core/
    config/
    constants/
    errors/
    theme/
    utils/

  features/
    onboarding/
    today/
    life_compass/
    paths/
    development/
    profile/
    coach/

  data/
    models/
    repositories/
    services/

  ai/
    context/
    memory/
    insights/
    coach/
    recommendations/
    personalization/
    safety/

  notifications/

  authentication/

  subscription/

  main.dart
```

Feature-Module dürfen nicht unnötig voneinander abhängig sein.

---

# 54. BACKEND

Die Anwendung benötigt ein Backend für:

* Nutzerkonten
* Authentifizierung
* Datenpersistenz
* sichere API-Kommunikation
* KI-Aufrufe
* Push Notifications
* Subscription Status
* Memory
* Entwicklungsstände

Eine Backend-as-a-Service-Lösung wie Supabase ist für die erste Version geeignet, sofern sie die Anforderungen an Auth, Datenbank und Datenschutz erfüllt.

Die Backend-Schicht muss abstrahiert werden, sodass sie später austauschbar bleibt.

---

# 55. KI-API

Die KI wird über eine serverseitige API angesprochen.

API Keys dürfen niemals im Flutter Client gespeichert werden.

Architektur:

```text
Flutter
 ↓
Backend
 ↓
AI Service
 ↓
Model Provider
```

Der Client kommuniziert niemals direkt mit einem geheimen Server-Key.

Die KI soll gegenüber dem Nutzer nicht als „ChatGPT“ auftreten.

Produktbezeichnung:

> **Coach**

---

# 56. KI-CONTEXT PIPELINE

Vor jeder relevanten KI-Anfrage:

```text
User Input
↓
Safety Check
↓
Current Context
↓
Relevant Memory Retrieval
↓
Life Compass Context
↓
JTBD
↓
Personalization
↓
Coach / Recommendation Logic
↓
Response Generation
↓
Safety Validation
↓
Response
```

Nicht sämtliche Nutzerdaten an jedes Modell senden.

Nur relevanten Kontext.

---

# 57. CONTEXT BUDGET

Die KI bekommt nicht:

> „Alles, was wir jemals über den Nutzer wissen.“

Sondern:

> **Minimal necessary context.**

Priorisierung:

1. aktueller Gesprächskontext
2. aktuelle Lebenssituation
3. relevanter Lebenskompass
4. relevante aktive Ziele
5. relevante Insights
6. relevante Memory
7. Personalization
8. historische Informationen nur bei Bedarf

---

# 58. ONBOARDING

Das Onboarding soll nicht wie ein langer Fragebogen wirken.

Es soll bereits der erste Lebenskompass-Prozess sein.

Ziel:

* Motivation verstehen
* aktuelle Lebenssituation verstehen
* erste Wünsche erkennen
* wichtige Werte identifizieren
* relevante Lebensbereiche erkennen
* erste Möglichkeiten eröffnen
* Vertrauen schaffen

Fragen müssen adaptiv sein.

Nicht jeder Nutzer bekommt exakt dieselben Fragen.

> ⚠ **Anpassung ausstehend:** Das Onboarding wird an das Reflexionsmodell (Abschnitt 6) angepasst: Einstieg über einen oder wenige Lebensbereiche, drei Zugänge pro Frage (6.4), ein erstes nachvollziehbares Aha-Erlebnis statt bloßer Spiegelung der Antworten. Offene Frage: Einstieg über Lebensbereich, über „Was beschäftigt dich?“ oder beides (`PSYCHOLOGICAL_FOUNDATION.md` §9).

---

# 59. ONBOARDING-PRINZIP

Nicht:

> „Fülle dein Profil aus.“

Sondern:

> „Lass uns herausfinden, was dich gerade bewegt.“

Die KI darf nachfragen.

---

# 60. HAUPTSCREEN „HEUTE“

Ziel:

Täglicher persönlicher Anker.

Mögliche Inhalte:

* Begrüßung
* Tagesfokus
* persönlicher Impuls
* Lebensfrage
* offener Gesprächsfaden
* nächster Schritt
* Coach-Einladung
* ruhiger Zustand ohne Aufgabe

Keine Überladung.

---

# 61. SCREEN „LEBENSKOMPASS“

Zeigt:

* aktuelle Orientierung
* wichtige Werte
* Bedürfnisse
* Wünsche
* Grenzen
* Lebensbereiche
* aktuelle Vision
* relevante Erkenntnisse
* Möglichkeiten

Nicht als kompliziertes Dashboard.

Die Darstellung muss emotional verständlich sein.

> ⚠ **Anpassung ausstehend:** Der Screen zeigt künftig die Landkarte aus Lebensbereichen, Perspektiven und Erkenntnissen (Abschnitt 6), ohne Vollständigkeitsanzeige. Erkenntnisse sind dort bestätigbar, veränderbar und verwerfbar.

---

# 62. SCREEN „MEINE WEGE“

Zentrale Funktion:

Mögliche Lebenswege sichtbar machen.

Jeder Weg:

* Was ist das?
* Warum könnte er passen?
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

> ⚠ **Anpassung ausstehend:** Wege leiten sich künftig aus dem Reflexionsmodell ab (Lebensbereich, Bedürfnisse, Werte, Richtung) statt aus drei Einzelantworten. Experimente erhalten einen optionalen Wenn-dann-Plan und eine Auswertung („Was hast du bemerkt?“), vgl. `PSYCHOLOGICAL_FOUNDATION.md` §2.9 und §5. Konkrete Möglichkeiten im Alltag: Abschnitt 9a.

---

# 63. SCREEN „ENTWICKLUNG“

Zeigt nicht nur Zielerreichung.

Zeigt:

* wichtige Erkenntnisse
* Veränderungen
* abgeschlossene Schritte
* neue Perspektiven
* persönliche Entwicklung
* Entwicklungsstände
* Reflexionen

Der Nutzer soll erkennen:

> „Ich habe mich verändert.“

---

# 64. PROFIL

Enthält:

* Nutzerkonto
* Abonnement
* persönliche Einstellungen
* Benachrichtigungen
* Datenschutz
* gespeicherte Informationen
* Lebenskompass-Verwaltung
* Memory-Verwaltung
* Datenexport
* Löschen von Daten
* Logout

---

# 65. COACH UX

Der Coach kann aus verschiedenen Kontexten geöffnet werden.

Beispiele:

Heute:

> „Möchtest du darüber sprechen?“

Lebenskompass:

> „Möchtest du diesen Wunsch genauer erkunden?“

Meine Wege:

> „Welcher Weg beschäftigt dich gerade?“

Entwicklung:

> „Was hast du daraus gelernt?“

Der Coach kennt den jeweiligen Kontext.

---

# 66. COACH MODI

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

Die KI entscheidet kontextabhängig.

---

# 67. DESIGN- UND NEUROMARKETING-PRINZIPIEN

Das Design soll psychologisch wirksam, aber ethisch sein.

Nutzen:

* Klarheit
* emotionale Resonanz
* Neugier
* Selbstwirksamkeit
* Fortschrittsgefühl
* Autonomie
* positive Erwartung
* Ruhe

Keine Dark Patterns.

Keine künstliche Angst.

Keine künstliche Verknappung.

Keine Schuldkommunikation.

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

> **ein persönlicher digitaler Ort für das eigene Leben.**

---

# 69. MONETARISIERUNG

Drei Stufen:

## FREE

Der Nutzer erlebt den Kernnutzen.

Beispielsweise:

* grundlegender Lebenskompass
* begrenzte Reflexion
* grundlegende Tagesimpulse
* Basis-Entwicklung
* grundlegende Personalisierung

## PLUS

Der persönliche Coach wird zentral.

Beispielsweise:

* umfangreichere KI-Begleitung
* tiefere Reflexion
* kontinuierlicher Gesprächskontext
* stärkere Personalisierung
* mehr Lebenswege
* intelligente Empfehlungen
* proaktive Coach-Einladungen

## PREMIUM

Später:

* besonders tiefe Entwicklung
* umfassendere Lebensbereiche
* langfristige Entwicklungsanalyse
* erweiterte Personalisierung
* zusätzliche Module wie Finanzen, Gesundheit etc.

Preise werden separat getestet.

Die kostenlose Version darf nicht wie eine Demo wirken.

---

# 70. ERWEITERBARKEIT

Die Architektur muss spätere Lebensbereiche ermöglichen:

```text
Beruf
Beziehungen
Familie
Finanzen
Gesundheit
Persönlichkeit
Freizeit
Sinn
...
```

Neue Module müssen hinzugefügt werden können, ohne das Kernsystem neu zu bauen.

---

# 71. LANGFRISTIGE PRODUKTARCHITEKTUR

```text
                MEIN LEBENSPLAN
                       │
                LEBENSKOMPASS
                       │
       ┌───────────────┼───────────────┐
       ↓               ↓               ↓
 Orientierung     Möglichkeiten    Entwicklung
       │               │               │
       └───────────────┼───────────────┘
                       ↓
                     COACH
                       ↓
                PERSONalisierung
                       ↓
                 Lebensbegleitung
```

---

# 72. SUCCESS METRICS

Produktmetriken:

* Aktivierung
* Retention
* Nutzung
* Coach-Nutzung
* Push-Interaktion
* Subscription Conversion

Aber zusätzlich:

## Impact Metrics

* wahrgenommene Klarheit
* Selbstwirksamkeit
* Orientierung
* Entscheidungsfähigkeit
* Reflexionsqualität
* wahrgenommener persönlicher Nutzen

Engagement allein ist kein Produktziel.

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

Claude Code muss diese Regeln bei jeder Implementierungsentscheidung berücksichtigen:

### 1.

**Der Lebenskompass ist das Produktzentrum.**

### 2.

**KI ist unsichtbare Infrastruktur und persönlicher Coach, kein eigener Bereich.**

### 3.

**Alles ist möglich.**

### 4.

**Möglichkeiten vor Empfehlungen.**

### 5.

**Empfehlungen vor Entscheidungen nur auf Wunsch.**

### 6.

**Die App unterstützt Autonomie.**

### 7.

**Keine statischen Persönlichkeitslabels.**

### 8.

**Memory bewahrt Relevantes, nicht alles.**

### 9.

**Jede Funktion zahlt auf einen JTBD ein.**

### 10.

**Psychologie dient dem Menschen, nicht der Manipulation.**

### 11.

**Engagement ist kein höheres Ziel als Nutzerwohl.**

### 12.

**Die App darf auch schweigen.**

---

# 75. ENTWICKLUNGSPRINZIP FÜR CLAUDE CODE

Nicht versuchen, die gesamte App in einem Schritt zu generieren.

Arbeite iterativ.

## Phase 1 – Foundation

* Flutter Projekt
* Architektur
* Theme
* Routing
* Auth
* Datenmodell
* Backend
* Environment Configuration

## Phase 2 – Onboarding

* Nutzerkonto
* Onboarding
* erster Lebenskompass
* Persistenz

## Phase 3 – Heute

* Daily Anchor
* Tagesfokus
* Impulse
* Lebensfragen

## Phase 4 – Lebenskompass

* Darstellung
* Bearbeitung
* Lebensbereiche
* Wünsche
* Werte
* Bedürfnisse
* Grenzen

## Phase 5 – Wege

* Möglichkeiten
* Path Model
* Vergleich
* nächste Schritte

## Phase 6 – Coach

* Backend AI Service
* Context Assembly
* Coach
* Safety
* Memory

## Phase 7 – Personalization

* Preferences
* Inferred Preferences
* Recommendation Engine

## Phase 8 – Development

* Insights
* Reflections
* Development Snapshots

## Phase 9 – Push

* Notifications
* Coach Invitations
* Timing
* Quiet Hours

## Phase 10 – Monetization

* Free
* Plus
* Premium
* Subscription Management

## Phase 11 – Qualität

* Tests
* Security
* Privacy
* Accessibility
* Performance
* Analytics

---

# 76. ENTWICKLUNGSREGEL

Vor jeder neuen Funktion:

1. Welcher JTBD wird erfüllt?
2. Welcher Lebenskompass-Bereich wird verwendet?
3. Welche Nutzeremotion soll entstehen?
4. Ist die Funktion wirklich notwendig?
5. Kann sie später erweitert werden?
6. Welche Daten benötigt sie?
7. Welche Daten muss sie NICHT speichern?
8. Braucht sie KI?
9. Falls ja: Welche KI-Komponente?
10. Welche Safety-Grenzen gelten?

Wenn diese Fragen nicht beantwortet werden können:

**Funktion nicht implementieren.**

---

# 77. CODE-QUALITÄT

Der Code muss:

* modular
* testbar
* wartbar
* dokumentiert
* type-safe
* möglichst wenig redundant
* erweiterbar

sein.

Keine unnötigen Abhängigkeiten.

Keine unnötige Komplexität.

Keine Business Logic direkt in UI Widgets.

Repository Pattern für Datenzugriff verwenden.

Services für externe Systeme verwenden.

AI-Aufrufe über klar definierte Interfaces kapseln.

---

# 78. ENVIRONMENT

Secrets ausschließlich über Environment Variables / Secret Management.

Beispielsweise:

```text
AI_API_KEY
BACKEND_URL
SUPABASE_URL
SUPABASE_ANON_KEY
```

Keine Secrets committen.

`.env` nicht in Git einchecken.

Eine `.env.example` bereitstellen.

---

# 79. TESTING

Für kritische Logik Tests erstellen:

* Life Compass transformations
* JTBD classification
* Memory filtering
* Insight creation
* Recommendation logic
* Personalization
* Safety states
* subscription permissions

Zusätzlich:

* Widget Tests
* Integration Tests
* End-to-End Tests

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

---

# 82. ANALYTICS

Analytics darf Produktqualität messen, aber keine unnötig persönlichen Inhalte sammeln.

Beispiele:

```text
onboarding_completed
life_compass_created
path_created
coach_started
reflection_completed
recommendation_opened
push_opened
subscription_started
```

Keine unnötigen Inhalte aus persönlichen Gesprächen als Analytics Events speichern.

---

# 83. MASTER USER JOURNEY

```text
DOWNLOAD
   ↓
ONBOARDING
   ↓
„Was beschäftigt dich?“
   ↓
erster Lebenskompass
   ↓
erste Erkenntnis
   ↓
erste Möglichkeiten
   ↓
erste Entscheidung / erster Test
   ↓
HEUTE
   ↓
regelmäßige Reflexion
   ↓
KI lernt relevante Präferenzen
   ↓
Lebenskompass entwickelt sich
   ↓
neue Möglichkeiten
   ↓
neue Wege
   ↓
langfristige Entwicklung
```

---

# 84. DAS GEHEIME HERZ DER APP

Die App soll nicht primär sagen:

> „Erreiche dein Ziel.“

Sondern:

> **„Verstehe, was dir wichtig ist. Entdecke, was möglich ist. Entscheide, was du ausprobieren möchtest. Und lerne auf dem Weg mehr über dich selbst.“**

---

# 85. DEFINITION OF DONE – MVP

Das MVP ist nicht fertig, wenn alle Screens existieren.

Es ist fertig, wenn ein Nutzer:

1. ein Konto erstellen kann,
2. das Onboarding durchführen kann,
3. einen persönlichen Lebenskompass erhält,
4. sich auf „Heute“ wiederfindet,
5. persönliche Fragen beantworten kann,
6. mindestens einen persönlichen Insight erhält,
7. mehrere Möglichkeiten / Wege entdecken kann,
8. einen Weg auswählen kann,
9. einen nächsten Schritt definieren kann,
10. später wieder einsteigen kann,
11. relevante persönliche Informationen wiedererkennt,
12. diese Informationen kontrollieren und löschen kann,
13. den Coach sinnvoll nutzen kann,
14. Push-Einladungen erhalten kann,
15. die App auch ohne KI als verständliches Produkt erlebt.

---

# 86. FINALER PRODUKTSATZ

**Mein Lebensplan ist ein persönlicher Lebenskompass, der Menschen hilft, sich selbst besser zu verstehen, Möglichkeiten zu entdecken, bewusst Entscheidungen zu treffen und ihr Leben selbstwirksam zu gestalten – ohne ihnen vorzuschreiben, wer sie sein oder wie sie leben sollen.**

---

# 87. ANWEISUNG AN CLAUDE CODE

Beginne nicht sofort mit vollständiger Implementierung.

Zuerst:

1. Analysiere diese Specification.
2. Erstelle daraus eine technische Architektur.
3. Identifiziere fehlende technische Entscheidungen.
4. Markiere Widersprüche oder Ambiguitäten.
5. Erstelle einen Implementierungsplan.
6. Warte auf Freigabe, bevor du große Architekturentscheidungen triffst.

Danach implementiere **inkrementell**.

Nach jedem größeren Modul:

* Code testen
* Fehler prüfen
* Architektur dokumentieren
* relevante Tests schreiben
* Status aktualisieren

Keine großen unkontrollierten Änderungen.

---

# END OF MASTER SPECIFICATION

# MEIN LEBENSPLAN v1.0
