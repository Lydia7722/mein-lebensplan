# MASTER SPECIFICATION

# MEIN LEBENSPLAN

## Product, UX, AI & Technical Architecture

### Version 1.0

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

Er ist kein statisches Persönlichkeitsprofil.

Er ist ein dynamisches Orientierungssystem.

## Kernfunktion

Der Lebenskompass hilft dem Nutzer zu verstehen:

* Was macht mich aus?
* Was ist mir wichtig?
* Was brauche ich?
* Was wünsche ich mir?
* Wie möchte ich leben?
* Wie möchte ich nicht leben?
* Was möchte ich nicht?
* Welche Möglichkeiten ergeben sich daraus?
* Welche Wege könnte ich gehen?
* Was lerne ich durch meine Erfahrungen?

---

# 6. LEBENSKOMPASS – METHODISCHE STRUKTUR

Der Lebenskompass besteht aus mehreren miteinander verbundenen Ebenen.

## Ebene 1 – Was macht mich aus?

Nicht „Wer bin ich?“, da dies zu statisch wirkt.

Beispiele:

* Eigenschaften
* Interessen
* Stärken
* Erfahrungen
* wiederkehrende Muster
* Dinge, die Freude machen
* Dinge, die Energie geben
* Dinge, die Energie entziehen

Diese Informationen dürfen sich verändern.

---

## Ebene 2 – Was ist mir wichtig?

Werte und persönliche Prioritäten.

Beispiele:

* Freiheit
* Familie
* Sicherheit
* Abenteuer
* Anerkennung
* Kreativität
* Selbstbestimmung
* Nähe
* Wachstum
* Ruhe
* Wirkung
* Neugier

Nicht als starres Wertequiz.

Die KI darf Werte aus Gesprächen ableiten, muss sie aber vorsichtig als Hypothese behandeln.

---

## Ebene 3 – Was brauche ich?

Bedürfnisse.

Beispiele:

* Sicherheit
* Autonomie
* Anerkennung
* Ruhe
* soziale Nähe
* Gestaltungsspielraum
* Herausforderung
* Sinn
* finanzielle Sicherheit
* Zeit

---

## Ebene 4 – Was wünsche ich mir?

Wünsche und Sehnsüchte.

Beispiele:

* reich werden
* mehr Zeit haben
* beruflich etwas anderes machen
* reisen
* Familie
* Selbstständigkeit
* mehr Freiheit
* etwas erschaffen
* gesund alt werden

Wünsche werden nicht automatisch als Ziele behandelt.

---

## Ebene 5 – Wie möchte ich leben?

Lebensvision.

Nicht:

„Was ist dein Ziel?“

Sondern:

> „Wie soll sich dein Leben anfühlen und gestalten?“

---

## Ebene 6 – Wie möchte ich nicht leben?

Diese Ebene ist ausdrücklich Teil des Lebenskompasses.

Menschen können häufig leichter sagen, was sie nicht möchten.

Beispiele:

* keine ständige Fremdbestimmung
* keine 60-Stunden-Woche
* keine finanzielle Abhängigkeit
* keine oberflächlichen Beziehungen
* keine dauernde Überforderung

Diese Negativdefinitionen sind wertvolle Orientierung.

---

## Ebene 7 – Was möchte ich bewirken?

Dies ersetzt die sichtbare Verwendung des Begriffs „Zweck der Existenz“.

Der Begriff ZDE darf intern als methodischer Hintergrund verwendet werden.

Im UI nicht als Pflichtkonzept verwenden.

Ziel:

> „Was soll durch mein Leben entstehen?“

Nicht vermitteln:

> „Ohne einen definierten Lebenszweck ist dein Leben sinnlos.“

Der Nutzer darf auch keinen „Zweck“ definieren.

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
