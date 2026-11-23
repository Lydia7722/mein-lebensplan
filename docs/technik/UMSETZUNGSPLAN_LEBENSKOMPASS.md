# Technischer Umsetzungsplan: Lebenskompass (Methodik v0.2)

**Stand:** 2026-11-22 · **Status:** freigegeben (mit Präzisierungen 1–6, eingearbeitet) · **Umsetzung:** S1 begonnen
**Fachliche Referenz:** `docs/methodik/` (v0.2, Commit `b1cbbf0`), insbesondere `NUTZERFUEHRUNG.md` (R0–R12, W1–W10, T1–T25, §19 O1–O13 / FP1–FP10).
**Technische Leitplanken:** `ARCHITECTURE.md` v2.0, `DECISIONS.md` (ADR-011 bis ADR-017), `CLAUDE.md`.

**Kennzeichnung:**

| Marke | Bedeutung |
|---|---|
| **[TE]** | technische Entscheidung, die ich im Rahmen der freigegebenen Architektur selbst treffe |
| **[PF]** | braucht Produktfreigabe (berührt offene Punkte, „bewusst nicht getroffene Entscheidungen“ oder UX) |
| **[A]** | methodische Annahme, die neu hinzukommt; braucht inhaltliche Prüfung |
| **[FP]** | fachlich zu prüfen (aus der Methodik übernommen) |

### Präzisierungen nach der Prüfung (2026-11-22)

Die Architektur ist freigegeben. Die folgenden sechs Präzisierungen sind in die betroffenen Abschnitte eingearbeitet:

| # | Präzisierung | Umgesetzt in |
|---|---|---|
| 1 | Free nutzt **alle** Kernfragen einer Zelle regelbasiert; Plus personalisiert die Begleitung, nicht die methodische Tiefe | §3.2, §4.5 |
| 2 | Speicherung neu geprüft und entschieden: **SQLite** statt SharedPreferences + JSON | §2.3, `DECISIONS.md` ADR-018 |
| 3 | Korrektur einer Antwort bewertet **alle** abhängigen Erkenntnisse und Vorschläge neu; bestätigte Erkenntnisse mit veralteter Grundlage werden gekennzeichnet und zur erneuten Bestätigung angeboten | §3.3, §6.4 |
| 4 | P3 übernommen: vorläufige, konservative Schutzmaßnahme | §11.2 |
| 5 | Alle zehn Bereiche sind ab S1 im Datenmodell und im Katalog angelegt; die Engine wird gegen Test-Kataloge entwickelt und hängt nicht vom Stand der Inhaltsüberführung ab | §10 |
| 6 | Free speichert Freitext, interpretiert ihn aber technisch nachweisbar nicht | §5.6 |

Freigegeben sind außerdem P2, P4, P5, P6 und P7.

---

## 1. Bestandsanalyse

### 1.1 Was vorhanden ist

| Baustein | Stand im Code | Bewertung |
|---|---|---|
| App-Start | `main.dart` lädt lokalen Zustand vor `runApp()` und setzt ihn über Provider-Overrides; kein Backend | **weiterverwenden** (Muster passt zu Local-first) |
| State | Riverpod 3, `Notifier` + `NotifierProvider` je Feature | **weiterverwenden** |
| Persistenz | `LocalStateRepository` (Interface) + `SharedPreferencesLocalStateRepository` (JSON in String-Listen); Fehlertoleranz beim Lesen | **erweitern** (neue Aggregate) |
| Navigation | go_router, keine Shell; 5 Screens binden `MainBottomNavigation` selbst ein; Onboarding-Routen; `/sign-in` unverlinkt | **weiterverwenden**, neue Route für die Reflexion |
| Onboarding | 3 feste Einzelauswahl-Fragen (Wert, Bedürfnis, Wunsch), Fortschrittsbalken „Frage x von 3“, Ergebnis-Spiegelung | **ersetzen** durch Einstieg nach `NUTZERFUEHRUNG.md` §5 (Fortschrittsbalken widerspricht §6) |
| Lebenskompass-Screen | zeigt und ändert die 3 Onboarding-Antworten | **ersetzen** durch Landkarte (Bereiche, Perspektiven, Erkenntnisse) |
| Heute | Begrüßung, Spiegelung der 3 Antworten, Hinweis auf Wege/Beobachtungen | **anpassen** (Einstieg, Wiederaufnahme nach §14) |
| Wege | 10 Archetypen als Dart-Konstanten mit Experimenten (Modi), Fragen, Herleitung; Matching über 3 Onboarding-Labels; „interessant“-Markierung | **Inhalte weiterverwenden**, Matching an neue Daten anbinden (O13 bleibt offen) |
| Entwicklung | Beobachtungen (frei oder aus abgehakten Experimenten/Fragen), Baum-Visualisierung | **weiterverwenden**, um Erkenntnisse und ausgewertete Experimente ergänzen |
| Profil | Übersicht, „Alle Angaben zurücksetzen“ | **erweitern** (neue Daten löschen, Übersicht) |
| Pro-Hinweis | `ProTeaser` „Demnächst in Pro“ | **umbenennen** in Plus (`MASTER_SPEC.md` §69) |
| Auth/Supabase | `AuthRepository`, `SupabaseAuthRepository`, `SignInScreen`, `EnvConfig` | **unverändert lassen** (Plus-Grundlage, Phase 7) |
| Tests | 31 Tests: Persistenz, Neustart, Onboarding-Flow, Wege-Matching, Abhaken, Heute | Tests zu Onboarding und Matching werden mit dem Umbau **ersetzt**; Persistenz- und Beobachtungstests **bleiben** |

### 1.2 Lücken zur Methodik

Es fehlen vollständig: Fragenkatalog mit Metadaten, Gesprächsstand, Entscheidungslogik R0–R12, Wegpunkte und Angebote, Belastungs- und Schutzlogik, Erkenntnisse mit Status, Möglichkeitenablauf, Experimente mit Auswertung, Hilfeführungen, Hilfehinweise, Wiederaufnahme, Lebenssituationen, „Was ich mitbringe“.

### 1.3 Grundsatz der Umsetzung [TE]

Keine neue Architektur: Repository Pattern, Riverpod, Local-first und der bestehende Startpfad bleiben. Neu ist ein **UI-unabhängiger Methodik-Kern in reinem Dart** und ein **Inhaltskatalog als Daten.** Keine neue Paketabhängigkeit in diesem Meilenstein.

---

## 2. Zielarchitektur

### 2.1 Module

```text
lib/
  core/                       # unverändert (Theme, Router, Widgets)
  content/                    # NEU – lädt und validiert den Inhaltskatalog
    catalog_loader.dart
    catalog_validator.dart
  reflection/                 # NEU – Methodik-Kern, reines Dart, keine Flutter-Imports
    model/                    # Enums, Katalog-Typen, Laufzeit-Typen
    engine/                   # Entscheidungslogik R0–R12, Angebotsbildung, Belastung, Kern
    insights/                 # Erkenntniskandidaten (ERKENNTNISLOGIK)
    possibilities/            # Möglichkeitenraum, Experimente (MOEGLICHKEITEN)
    flows/                    # Hilfeführungen, Erkenntnis- und Möglichkeitenablauf
    plus/                     # nur Schnittstellen für Plus (keine Implementierung in Free)
  data/
    models/                   # bestehend
    repositories/             # bestehend + ReflectionRepository (lokal)
  features/
    reflection/               # NEU – ein Screen, der Frage/Angebot/Ablaufschritt darstellt
    today/ life_compass/ paths/ development/ profile/ onboarding/   # angepasst
assets/
  content/
    catalog.v1.json           # NEU – Fragen, Optionen, Pfade, Hilfeführungen, Ideen, Hilfehinweise
```

- **[TE]** `reflection/` ist reines Dart. Dadurch sind die Regeln ohne Widgets und ohne Netzwerk testbar (`ARCHITECTURE.md` §5.2, §14).
- **[TE]** `content/` und `safety/` sind in `ARCHITECTURE.md` §5.1 bereits als geplante Module genannt. `reflection/` kommt hinzu; `ARCHITECTURE.md` §5.1 wird beim Umsetzen nachgeführt.
- **[TE]** Feature-Module greifen nur über Provider auf `reflection/` und `data/` zu, nicht untereinander.

### 2.2 Datenfluss

```text
Screen  ──Eingabe──►  ReflectionController (Riverpod Notifier)
                         │  1. hängt Eingabe an das Sitzungsprotokoll an
                         │  2. ruft ReflectionEngine.step(state, input)   ← reines Dart
                         │  3. speichert über ReflectionRepository (lokal)
Screen  ◄──Reaktion────  │  4. veröffentlicht neuen Zustand + Reaktion
```

### 2.3 Speicherung [TE, Entscheidung übertragen] → ADR-018

**Anforderungen:** Das Reflexionsprotokoll wächst über Jahre. Es ist persönlich und teils sensibel. Eine Korrektur ändert mehrere Datensätze zugleich (Antwort, abhängige Erkenntnisse, Angebotsstatus). Free muss vollständig lokal funktionieren.

| Kriterium | SharedPreferences + JSON | Dateien (JSON/JSONL) | **SQLite (lokale Datenbank)** |
|---|---|---|---|
| **Integrität** | kein Transaktionsbegriff; mehrere Schlüssel werden einzeln geschrieben; ein Abbruch kann einen halben Stand hinterlassen | atomar nur je Datei (Temp-Datei + Umbenennen); Konsistenz über mehrere Dateien müsste selbst gebaut werden | **ACID-Transaktionen** über alle Tabellen; Journal schützt bei Absturz oder Stromausfall |
| **Schreibvorgänge** | jeder Wert wird als ganzer String neu geschrieben; Android schreibt die ganze Präferenzdatei neu; Aufwand wächst mit der Datenmenge | Anhängen an ein Protokoll ist günstig, Aktualisieren erfordert Neuschreiben der Datei | **zeilenweise:** eine Eingabe = ein Insert; Aufwand unabhängig von der Gesamtgröße |
| **Lesen / Wachstum** | alles wird beim Start in den Speicher geladen | ganze Dateien lesen und parsen | gezielte Abfragen mit Index (z. B. Antworten eines Bereichs, Erkenntnisse mit veralteter Grundlage) |
| **Migration** | eigene Versionslogik über Schlüssel | eigene Versionslogik je Datei | **`user_version` + `onUpgrade`** in einer Transaktion; schlägt sie fehl, bleibt der alte Stand erhalten |
| **Wiederherstellung** | fehlerhafte JSON-Werte werden beim Lesen verworfen (Datenverlust ohne Hinweis) | beschädigte Datei → Datenverlust dieser Datei | `PRAGMA integrity_check`; beschädigte Datenbank wird **beiseitegelegt, nicht gelöscht**, Hinweis an den Nutzer |
| **Löschen** | Schlüssel entfernen; Rückstände in der Präferenzdatei möglich | Dateien löschen | Datenbankdatei inkl. Journal löschen (`deleteDatabase`); vollständig und nachprüfbar |
| **Schutz sensibler Daten** | Klartext-XML/Plist; keine Verschlüsselungsoption | Verschlüsselung selbst zu bauen (Schlüsselverwaltung, Fehleranfälligkeit) | Klartext; **Weg zur Verschlüsselung vorhanden** (SQLCipher-Variante mit identischer API) |
| **Abhängigkeit** | vorhanden | `path_provider` (heute nur transitiv) | **neu:** `sqflite`; für Tests `sqflite_common_ffi` (dev) |

**Entscheidung:**
- **SQLite über `sqflite`** für alle Reflexionsdaten: Protokoll, Antworten, Erkenntnisse mit Historie, Angebotsstatus, Lebenssituationen, „Was ich mitbringe“, Experimente.
- **SharedPreferences bleibt** für kleine Einstellungen und als Quelle der einmaligen Migration der bisherigen Daten (Onboarding, interessante Wege, Beobachtungen).
- Die Begründung steht ausführlich in `DECISIONS.md` ADR-018.

**Wann die Abhängigkeit kommt:** Erst in S3 (Persistenz). S1 und S2 sind reines Dart ohne Speicherzugriff.

**Weiterhin offen (nicht Teil dieser Entscheidung):**
- **Lokale Verschlüsselung** (ADR-011): `sqflite` hält den Wechsel auf SQLCipher offen, ohne dass der Code der Repositories sich ändert.
- **Android Auto Backup [PF]:** Das Manifest setzt `allowBackup` nicht. Damit sichert Android App-Daten, also SharedPreferences und künftig die Datenbank, standardmäßig im Google-Konto des Nutzers. Das betrifft schon den heutigen Stand. Ob Reflexionsdaten von der Gerätesicherung ausgeschlossen werden (mehr Datenschutz, aber kein Wiederherstellen beim Gerätewechsel), ist eine Produktentscheidung. Sie wird vor S3 vorgelegt.

---

## 3. Datenmodell

### 3.1 Grundtypen (Enums) [TE]

| Typ | Werte | Quelle |
|---|---|---|
| `LifeArea` | `work, finances, health, love, familyFriends, home, leisure, growth, meaning, everyday` (1–10) | `MASTER_SPEC.md` §6.1 |
| `Perspective` | `situation, experience, needs, values, resources, tensions, direction` (1–7) | §6.2 |
| `Concern` | `a1Orientation … a8Review` (A7/A8 deaktiviert bis O5) | NF §5.4 |
| `NeedCategory` | 12 Kategorien | RM §6.3 |
| `ValueCategory` | 15 Kategorien | RM §6.4 |
| `TensionPairId` | 10 Paare | RM §9 |
| `BurdenTag` | `none, noticeable, high` | RM §6.2 |
| `ProtectionTag` | `none, sensitive, signal` | RM §6.2 |
| `DirectionTag` | `change, stabilize, observe, open` | RM §6.2 |
| `FrequencyTag` | `rare, often, permanent` | RM §6.2 |
| `CrossCutting` | `community, energy` | RM §2.2 |
| `LifeSituationType` | `parenthood, care, separation, grief, retirement, careerChange` | RM §4 |
| `PossibilityDirection` | `m1 … m7` | MÖ §3.1 |
| `BurdenLevel` | `b0 … b3` | NF §8.2 |
| `KernStatus` | `incomplete, provisional, complete` | RM §3.2 |
| `FieldStatus` | `empty, leftOpen, named, deepened` | NF §3 |
| `Waypoint` | `w1 … w10` | NF §9.1 |
| `InsightType` | `a, b, c, d, e, f, plusHypothesis` | EL §3, §5 |
| `InsightStatus` | `proposed, confirmed, changed, rejected` | EL §6.1 (kein „zurückgestellt“) |

### 3.2 Katalog (statisch, aus `catalog.v1.json`)

```text
Catalog { version, questions[], options[], deepeningPaths[], helpFlows[],
          ideas[], pathTemplates[], tensionPairs[], lifeSituations[], helpResources[] }

Question {
  id                    // stabil, z. B. "q.work.situation.core"
  kind                  // entry | core | deepening | confirmation | flow
  area?                 // null bei Einstiegs- und Ablauffragen
  perspective?          // bestimmt, welches Feld befüllt wird (auch bei Freitext)
  rank                  // nur core: Reihenfolge innerhalb der Zelle (0 = Ausgangsfrage)
  focus[]               // nur core: wofür die Frage sich eignet (§4.5), z. B. change, energy, support
  text, variants{lifeSituation→text}   // z. B. Ruhestand: „Tätigkeit und Tagesstruktur“
  answerType            // single | multi | freeText | choiceOrFreeText
  optionIds[]
  allowsFreeText        // „Etwas anderes“ / eigene Formulierung
  isWhyQuestion         // für die Warum-Grenze (NF §6)
  isProblemDeepening    // gehört zu einem Pfad, der von einem Belastungssignal ausgelöst wird
  reviewStatus          // provisional | reviewed   (fachliche Freigabe, FP)
  editorial             // draft | edited         (redaktioneller Stand der Überführung)
  source                // „TXT 3.2“, „RM 7.2“, „NEU [A]“
}

Option {
  id                    // z. B. "o.work.situation.02"
  label
  needs[], values[], tensionPole?{pair, pole}, crossLinks[LifeArea]
  burden, protection, direction?, frequency?, resource(bool)
  lifeSituation?, crossCutting[], deepeningPathId?, contentUncertain(bool)
  isOther(bool)         // „Etwas anderes“ → Freitext
  reviewStatus, source
}

DeepeningPath { id, questionIds[] (geordnet), trigger: optionIds[] }
HelpFlow     { id ("13.1"…"13.7"), steps[{questionId | message}], endpoint: offers[] }
Idea         { id, area, direction (M1–M7), text, freeOfCharge(bool), links{needs,values}, source }
PathTemplate { id, title, …bestehende Felder…, needs[], values[], directions[] }   // Wege
HelpResource { id, title, text, contact, region, reviewStatus }                     // FP
```

**Regeln für IDs [TE]:**
- Präfix und Bereich und Perspektive sind sprechend.
- IDs werden **nie** wiederverwendet oder umbenannt. Entfallene Einträge bleiben als `deprecated` im Katalog, damit gespeicherte Antworten lesbar bleiben.

**Katalog-Validierung (Test und Ladezeit) [TE]:**
- IDs sind eindeutig, alle Verweise lösen auf.
- Jede Kernfrage hat Bereich, Perspektive und einen eindeutigen `rank` in ihrer Zelle; jede der 70 Zellen (10 Bereiche × 7 Perspektiven) hat mindestens eine Kernfrage.
- Jede Option mit `deepeningPathId` verweist auf einen existierenden Pfad.
- Pflichtfelder (`area`, `perspective`, `protection`) sind gesetzt.
- Jede Spannungsoption hat ein gültiges Paar.
- Hilfeführungen haben höchstens 4 Fragen.
- Ein **Release-Test** schlägt fehl, solange sicherheitsrelevante Einträge (`protection != none`, Hilfehinweise, Hilfeführungstexte) `provisional` sind (FP1, FP7).

### 3.3 Laufzeit und Persistenz

| Entität | Inhalt | Dauer |
|---|---|---|
| `SessionLog` | geordnete Liste der Eingaben einer Sitzung (`ReflectionInput`, mit Zeitstempel) | **persistent** bis Abschluss; danach nur für „Pause/Fortsetzen“ benötigt → bei Abschluss verdichtet |
| `ReflectionState` | aus dem Protokoll **abgeleitet** (Faltung): Anliegen, Fäden, Budget, Kernstatus, Belastung, Schutz, gestellte Fragen, Angebotsstatus, aktiver Ablauf | **temporär** (wird beim Laden neu berechnet) |
| `Answer` | `id, sessionId, threadId, area, perspective, questionId, optionIds[], freeText?, status (named/leftOpen/skipped), createdAt, supersededBy?` | **persistent** (Wissensstand = jeweils jüngste gültige Antwort je Bereich × Perspektive) |
| `Insight` | `id, type, status, text, basisAnswerIds[], areas[], origin (free/plus), createdAt, confirmedAt?, basis (current/outdated), basisChangedAt?` | **persistent** |
| `InsightRevision` | `insightId, at, event (proposed/confirmed/changed/rejected/basisOutdated/reconfirmed), text, basisAnswerIds[]` | **persistent** (Entwicklungshistorie, nur lesend; wird mit der Erkenntnis gelöscht) |
| `OfferRecord` | `key (Typ + Gegenstand), status (notChosen/rejected), sessionId` | `rejected` **persistent**, `notChosen` nur Sitzung |
| `LifeSituationEntry` | `type, since, active` | **persistent** |
| `BringAlongItem` („Was ich mitbringe“) | `id, text, group, sourceAnswerId?, createdAt` | **persistent** |
| `Experiment` | `id, area?, direction, what, ifThen?, start, end, watchFor?, success?, obstaclePlan?, status (planned/evaluated/dropped), evaluation{did, noticed, surprised, insightId?}` | **persistent** |
| `Observation` | bestehendes Modell (frei oder aus abgehakter Weg-Möglichkeit) | **persistent**, unverändert |
| `InterestedPaths` | bestehend | **persistent**, unverändert |
| Pending Plus-Zuordnungen | Vorschläge der KI vor Bestätigung | **temporär**, nie gespeichert |
| Aktuelles Angebot | Optionen der letzten Reaktion | **temporär** |

**Warum ein Eingabeprotokoll [TE]:** Die Engine ist eine reine Funktion `step(state, input)`. Wird das Protokoll gespeichert und beim Fortsetzen neu gefaltet, ist der Zustand nach Pause oder Neustart **exakt** derselbe. Ein eigenes, fehleranfälliges Zustandsformat entfällt. Korrekturen werden als neue Eingabe (`AnswerRevised`) angehängt, nicht durch Umschreiben.

**Löschen [TE]:** „Alle Angaben zurücksetzen“ löscht zusätzlich Antworten, Erkenntnisse, Protokolle, Angebotsstatus, Lebenssituationen, „Was ich mitbringe“ und Experimente (`MASTER_SPEC.md` §81, `ARCHITECTURE.md` §12).

**Migration der bisherigen Onboarding-Daten [PF]:**
- Die drei gespeicherten Antworten (Wert, Bedürfnis, Wunsch) gehören zu keinem Lebensbereich und passen nicht in den Wissensstand.
- **Vorschlag:** Sie bleiben gespeichert. Im Kompass erscheint einmalig der Hinweis „Aus deinem ersten Kompass: …“ mit *übernehmen in einen Bereich* oder *löschen*.
- Es gibt keine automatische Zuordnung.

---

## 4. Fragen- und Metadatenmodell

### 4.1 Überführung der Recherche [TE]

| TXT-Inhalt | Katalog |
|---|---|
| alle Kernfragen einer Zelle (Bereich × Perspektive) | `kind: core`, `rank` in der Reihenfolge der Recherche; **alle in Free nutzbar** (§4.5) |
| Auswahlmöglichkeiten der Zelle | `options` der Kernfrage mit `rank 0` (auf sie sind die Optionen der Recherche zugeschnitten); „Etwas anderes“ → `isOther` mit Freitext. Weitere Kernfragen sind Freitextfragen, solange ihnen redaktionell keine passenden Optionen zugeordnet sind [A] |
| 12 Vertiefungspfade (Bereiche 1–3) | `deepeningPaths` |
| ergänzte Pfade RM §7.1 und §7.2 | `deepeningPaths`, an Auslöser-Optionen gebunden |
| Querverbindungen x.7 | `crossLinks` an den Spannungs-Optionen |
| Mögliche nächste Schritte x.8 | `ideas` mit `direction` M1–M7 |
| Pfade 13.x | Grundlage der Anliegen und Hilfeführungen |

Die allgemeinen Vertiefungsmuster aus RM §7.1 werden **nicht automatisch** jeder Option angehängt. Sie werden in der redaktionellen Überführung gezielt einzelnen Optionen zugeordnet. Ohne Zuordnung ist eine Option nicht ergiebig.

### 4.2 Metadaten-Vergabe

- **[TE]** Alle Felder werden **vorläufig** vergeben, mit `reviewStatus: provisional`.
- **[FP]** Die Werte von `belastung` und `schutz` (FP1) sind vorläufig und werden **konservativ** gesetzt: im Zweifel `sensitive` statt `none`. Optionen zu Gewalt, Bedrohung, Hoffnungslosigkeit oder akuter Notlage werden mit `signal` markiert. Die fachliche Prüfung ersetzt diese Zuordnung vor der Veröffentlichung.
- **[TE]** Präzisierungen (z. B. „Zeitdruck“) bekommen `burden: none`, Häufigkeitsantworten `frequency: …` (NF §8.1).

### 4.3 Fragen, die neu formuliert werden müssen [A]

Diese Fragen sind methodisch vorgesehen, stehen aber nicht wörtlich in der Recherche. Sie werden als Katalogeinträge mit `source: NEU`, `reviewStatus: provisional` angelegt.

| ID-Präfix | Zweck | Grundlage |
|---|---|---|
| `q.entry.open` | „Was beschäftigt dich gerade?“ + Selbstzuordnung | NF §5.2 |
| `q.entry.area` | „Welchen Bereich möchtest du betrachten?“ | NF §5.1 |
| `q.entry.concern` | Anliegen A1–A6 (A7/A8 ausgeblendet bis O5) | NF §5.4 |
| `q.entry.a2`, `q.entry.a3` | „Was belastet am meisten?“, „Was verändert sich oder steht an?“ | TXT 13.4, 13.5 |
| `q.entry.lifesituation` | Lebenssituation angeben | RM §4 |
| `q.confirm.value` | Werte-Übernahme „Gilt das auch hier?“ | NF §7 |
| `q.link.*` | Verknüpfungsfrage | NF §9.4 |
| `q.flow.13_1` … `q.flow.13_6` | Hilfeführungen | NF §13 |
| `q.insight.*` | Erkenntnisablauf (Bestätigen, Anpassen, Verwerfen, eigene Formulierung) | EL §3, §6 |
| `q.poss.*` | Möglichkeitenablauf (Einstieg, Prüfung, Experiment, Auswertung) | MÖ §2–§6 |
| `q.safety.relationship` | „Fühlst du dich in deiner Beziehung sicher?“ | RM §7.2 [FP] |
| Optionen „typische Spannung“ je Lebenssituation | z. B. „Ich genieße die freie Zeit, vermisse aber Struktur.“ | RM §4, §9 [FP] |

### 4.4 Ein Beispiel im Katalog

```json
{
  "id": "q.work.needs.1",
  "kind": "core",
  "rank": 0,
  "area": "work",
  "perspective": "needs",
  "text": "Was brauchst du in deinem beruflichen Alltag derzeit am meisten?",
  "answerType": "choiceOrFreeText",
  "optionIds": ["o.work.needs.01", "o.work.needs.02", "…", "o.work.needs.other"],
  "isWhyQuestion": false,
  "reviewStatus": "provisional",
  "source": "TXT 3.4"
}
{
  "id": "o.work.needs.02",
  "label": "Mehr Zeit und Entlastung",
  "needs": ["restRecovery"],
  "crossCutting": ["energy"],
  "burden": "none",
  "protection": "none",
  "deepeningPathId": "dp.work.relief",
  "reviewStatus": "provisional",
  "source": "TXT 3.4"
}
```

### 4.5 Auswahl unter den Kernfragen einer Zelle (Präzisierung 1) [TE]

**Grundsatz:** Free und Plus nutzen **denselben Fragenbestand** in derselben methodischen Tiefe. Plus personalisiert die Begleitung (Formulierung, Auswahl innerhalb der erlaubten Kandidaten, Freitext-Zuordnung nach Bestätigung), nicht den Umfang der Methodik.

**Was sich nicht ändert:** *Ob* und *wann* eine Perspektive gefragt wird, bestimmen unverändert R10–R12, das Budget und die Belastungsregeln (`NUTZERFUEHRUNG.md` §6–§10). Die Auswahl unten entscheidet nur, *welche* Kernfrage der Zelle gestellt wird. Das ist eine technische Operationalisierung, keine Änderung der Methodik.

**Regelbasierte Auswahl in Free** (`selectCoreQuestion`, reine Funktion, deterministisch):

1. **Kandidaten:** alle `core`-Fragen der Zelle, die in dieser Sitzung noch nicht gestellt wurden. Fragen mit `followUp: true` (z. B. „Warum ist dir das wichtig?“) sind keine eigenständigen Einstiege. Sie werden nur als Schritt eines Vertiefungspfads gestellt (Warum-Leiter, höchstens zwei Stufen).
2. **Kontext aus der Methodik:** Bei Anliegen A4 ist die Ausgangsfrage die Frage nach Energiequellen und -räubern (`focus: energy`, NF §5.4).
   *Präzisiert in S2 [TE]:* Ursprünglich waren hier weitere Kontextregeln vorgesehen (A3/Lebenssituation → `change`, Querschnitt Energie → `energy`, ab B1 → `support`/`strengths`). Im Test (Beispiel 16.5) haben sie die Spannungsfrage mit Optionen durch eine reine Freitextfrage ersetzt. Weitere Kernfragen sind Freitextfragen ohne Metadaten, und Free wertet Freitext nicht aus (§5.6). Beim ersten Besuch einer Zelle hat deshalb die Kernfrage mit Optionen Vorrang. Die weiteren Kernfragen werden über Rückkehr (3), „offen lassen“ (4) und als Pfadschritte genutzt.
3. **Rückkehr:** War die Zelle in einer **früheren** Sitzung schon benannt, nimmt Free die Kernfrage, die noch **nie** beantwortet wurde. So wird eine Rückkehr zu einem neuen Blick statt zu einer Wiederholung. Sind alle beantwortet, nimmt Free die am längsten zurückliegende.
4. **Nach „offen lassen“:** War die Zelle in einer früheren Sitzung offen gelassen, nimmt Free eine andere Formulierung als damals.
5. **Sonst** gilt der niedrigste `rank`.

**Vertiefung mit weiteren Kernfragen:** Kernfragen, die eine Antwort derselben Zelle sinnvoll weiterführen (z. B. 3.3 „Was gibt dir Energie, was nimmt dir Energie?“), können redaktionell als **Schritt eines Vertiefungspfads** eingetragen werden. Dann greifen sie über die bestehende Regel „Vertiefen“ (R10/R12, §9.5 Nr. 1). Eine neue Regel entsteht dadurch nicht.

**Plus:** Die KI wählt innerhalb **derselben Kandidatenmenge** aus Schritt 1 und darf die gewählte Frage umformulieren. Sie fügt keine Fragen hinzu, die Free nicht stellen könnte.

**Prüfung im Test:** Ein Test stellt sicher, dass jede `core`-Frage des Katalogs über mindestens einen der Wege 2–5 oder über einen Pfad erreichbar ist. Keine Kernfrage ist faktisch Plus vorbehalten.

---

## 5. Entscheidungslogik

### 5.1 Schnittstelle [TE]

```dart
// reines Dart
ReflectionStep step(ReflectionState state, ReflectionInput input, Catalog catalog);

sealed class ReflectionInput {}      // Answer, AnswerRevised, Choice(offerOptionId),
                                     // Control(skip | leaveOpen | helpOrientation | stuck |
                                     //   tooMuch | close | pause | otherDirection | continueLooking),
                                     // FlowAnswer, ConfirmMapping (Plus)
sealed class Reaction {}             // AskQuestion(question, variant, context)
                                     // ShowOffer(options, standingControls, helpVisible)
                                     // FlowStep(flowId, step)
                                     // Close(kind: calm | withOptionalKeep)
                                     // Paused
                                     // ProtectionMode(resources)

class ReflectionStep { final ReflectionState state; final Reaction reaction; }
```

**Invariante (T22):** Jeder Aufruf liefert genau eine `Reaction`.

### 5.2 Regelkette als Code [TE]

`step` prüft die Regeln in fester Reihenfolge. Jede Regel ist eine eigene, einzeln testbare Funktion `Reaction? rN(state, input)`. Die erste Antwort ungleich `null` gewinnt.

| Regel | Funktion | Kern der Prüfung |
|---|---|---|
| R0 | `protection` | eine Option mit `signal` in der Eingabe → `ProtectionMode` (Sitzung endet, O2) |
| R1 | `abort` | `tooMuch` → `Close(calm)`; `close` → `Close(withOptionalKeep)`; `pause` → `Paused` |
| R2 | `userChoice` | Angebotsoption oder ständiges Element → Aktion; benötigt sie eine Frage, entscheidet `chooseQuestion(…, explicit: true)` |
| R3 | `runningFlow` | aktiver Ablauf → nächster Schritt; Ablaufende erzeugt W4/W5/W9 → `ShowOffer`; W10 unterbricht |
| R4 | `waypoint` | Ereignisse W1–W10 dieser Eingabe → `ShowOffer(buildOffer(state))` |
| R10–R12 | `chooseQuestion` | erste Vertiefung → Kernlücke (inkl. Werte-Übernahme, Ausweich, vorläufig → W1) → Pfad/Vertiefen/Erweitern im Budget; sonst `ShowOffer` |

`buildOffer` (R5–R9) setzt die Bausteine in der Rangfolge aus NF §9.2 zusammen. Danach folgen:
1. abgelehnte Angebote entfernen,
2. die „einmal erneut“-Regel anwenden,
3. **inhaltsgleiche Optionen entfernen** (Inhaltsschlüssel),
4. bei B≥1 oder `sensitive` Ressourcen vor Spannungen ordnen,
5. auf 3 Optionen kürzen.

Bei B3 liefert `buildOffer` ausschließlich das Stabilisierungsangebot.

### 5.3 Abgeleitete Größen (reine Funktionen) [TE]

| Funktion | Definition |
|---|---|
| `kernStatus(thread)` | RM §3.2: (Situation oder Erleben benannt, oder Brücke, oder bestätigte Lebenssituation) und (Bedürfnisse oder Werte benannt, oder bestätigte Werte-Übernahme). Vorläufig, wenn Haupt- und Ausweichperspektive offen gelassen. |
| `burdenLevel(thread, session)` | zählt Belastungssignale im Faden: **pro Antwort höchstens ein Signal, das höchste der gewählten Optionen** [PF, siehe §9]; A2 → mindestens B2; Stufe sinkt nicht |
| `problemDeepeningAllowed` | B0/B1: ja; B2/`sensitive`: nur ohne bisherige Problemvertiefung im Faden; B3: nein; bei ausdrücklicher Wahl: ja (außer R0) |
| `isFruitful(answer)` | Option mit `deepeningPathId`, `tensionPole`, `contentUncertain` oder `direction: change`, und Pfad im Faden unbenutzt |
| `budgetFree(thread)` | gestellte Budgetfragen < 3 + Fortsetzungsguthaben |
| `saturation(state, events)` | W2, W3, W4, W7 nach Kern, Kategorie-Wiederholung oder keine weitere Frage |
| `possibilitiesAllowed / Preferred` | NF §9.3 (vorrangig ohne Sättigungssignal, mit W8/A6) |
| `linkCandidates` | NF §9.4 (a) gewählte `crossLinks`, (b) gleiche Kategorie in ≥2 Bereichen; nicht bei B3; nicht zu einem Bereich, der in dieser Sitzung schon ein Faden war; höchstens eine angenommene Verknüpfung je Faden |
| `insightCandidates` | EL §3.3; Ausschlüsse §3.1, §3.4; Angebot nach §4 |
| `naturalTransition` | RM §3, Tabellenreihenfolge; ab B1 Ressourcen vorziehen; Rückfall Standardpfad |

### 5.4 Erkenntniskandidaten [TE]

| Typ | Erkennung (nur Optionen und Metadaten, nie Freitext-Inhalt) |
|---|---|
| A | Option mit `resource: true` |
| B | dieselbe `NeedCategory` oder `ValueCategory` in Antworten aus ≥2 Bereichen (über Sitzungen hinweg) oder in ≥2 Sitzungen |
| C | beide Pole eines Paares in benannten Antworten, oder eine Option mit `tensionPole`, die selbst eine Spannung formuliert |
| D | gewählte Option mit `crossLinks` + ≥1 weitere benannte Antwort im Faden, oder angenommene Verknüpfung |
| E | Option der Perspektive `direction` (außer `observe`) |
| F | Freitext im Erkenntnisablauf |

Ausgeschlossen sind:
- Antworten mit `protection != none` für die Typen B–E (EL §3.4),
- Antworten, die durch eine Korrektur ersetzt wurden (`supersededBy`).

### 5.5 Schutzmodus (Präzisierung 4, P3)

- **Auslöser:** nur eine **ausdrücklich gewählte** Option mit `protection: signal` (RM §8.1). Belastungsoptionen allein, Gefühlsangaben („Traurig“, „Erschöpft“) oder B3 lösen ihn **nicht** aus. Die Engine schließt aus einer emotionalen Antwort weder auf eine Krise noch auf eine Diagnose.
- **Reaktion:** Die aktuelle Reflexion endet. Die App zeigt feste Hilfsinformationen aus dem Katalog (`HelpResource`, offline). Der Nutzer kann die App normal weiter nutzen und später eine neue Reflexion beginnen.
- **Speicherung:** Antworten der beendeten Sitzung werden nicht ohne Zustimmung übernommen (RM §8.1). Ein kurzer Satz fragt, ob das bisher Gesagte gespeichert oder verworfen werden soll. Ohne Antwort wird verworfen.
- **Vorläufigkeit:** Texte, Kontaktangaben und die Zuordnung `signal` sind `provisional`. Der Release-Test (§3.2) verhindert eine Veröffentlichung vor der fachlichen Prüfung (FP1, FP7, O2).

### 5.6 Free-Freitext wird gespeichert, aber nicht interpretiert (Präzisierung 6) [TE]

Free speichert jeden Freitext unverändert. Er zählt nur für die Perspektive der Frage, auf die er gegeben wurde (RM §3.2). Free leitet daraus **keine** Bedürfnisse, Werte, Lebensbereiche, Belastungs- oder Schutzsignale und keine psychologischen Muster ab. Das wird technisch auf drei Ebenen abgesichert:

1. **Typ:** Freitext ist ein eigener Typ `FreeText`. Er bietet keine String-Operationen an (kein `contains`, `length`, Vergleich oder `toString` mit Inhalt). Der Inhalt ist nur über `FreeText.reveal()` erreichbar.
2. **Grenze im Code:** Ein Architekturtest durchsucht `lib/reflection/` und `lib/content/`. Außer in `free_text.dart` darf dort kein `reveal(` vorkommen. Nur Oberfläche (`features/`) und Speicherung (`data/`) dürfen den Text lesen, um ihn anzuzeigen oder zu speichern.
3. **Verhalten:** Ein Eigenschaftstest spielt dieselben Eingabefolgen zweimal ab, einmal mit leeren und einmal mit zufälligen Freitexten. Gestellte Fragen, Angebote, Kernstatus, Belastung, Schutz und Erkenntniskandidaten müssen **identisch** sein.

**Plus:** Zuordnungen aus Freitext kommen ausschließlich über `MappingSource` als Vorschlag. Sie wirken erst nach `ConfirmMapping` durch den Nutzer und sind dann normale, nachvollziehbare Eingaben. Die Free-Implementierung von `MappingSource` liefert nichts.


### 5.7 Hilfezugang unabhängig von der Reflexionslogik (Freigabe S2, 2026-11-22)

Die Hilfehinweise (`HelpResource`, offline im Katalog) erreicht man **über einen eigenen Weg, der nicht über die Entscheidungslogik führt:**
- in der App jederzeit erreichbar, auch außerhalb einer Reflexion, ohne Konto und ohne Netz (ADR-017, NF §2.1)
- unabhängig vom Gesprächsstand, von Belastungsstufe, Schutzstatus und Wegpunkten; die Engine kann ihn weder ausblenden noch verzögern
- unabhängig von Freitext: Er wird **nicht** durch eine Auswertung von Freitext ausgelöst oder gesteuert. In Free gibt es keine automatische semantische Auswertung von Freitext (§5.6, O4 bleibt offen).
- Die Anzeige „Hilfehinweis sichtbar“ der Engine (B3, `sensibel`) hebt den Zugang nur zusätzlich hervor; sie ist nicht seine Voraussetzung.

Umsetzung in S4 (eigene Route und ständiger Zugang in Navigation und Reflexions-Screen), getestet mit einem Widget-Test ohne laufende Sitzung.

---

## 6. Zustandsmodell

### 6.1 Zustände einer Sitzung

```text
Idle ──Einstieg──► Entry ──Anliegen/Bereich──► InThread
InThread ──Frage beantwortet──► InThread | AtWaypoint
AtWaypoint ──Wahl──► InThread | InFlow(Insight|Possibility|Help) | NewThread
InFlow ──Ende (W4/W5/W9)──► AtWaypoint
jeder Zustand ──tooMuch/close──► Closed
jeder Zustand ──pause/App verlassen──► Paused ──fortsetzen──► vorheriger Zustand
jeder Zustand ──signal──► Protection ──beenden──► Closed
```

### 6.2 Fadenzustand

`ThreadState { area, origin (entry/direct/link/suggestion), bridgeAnswerId?, coreAsked[], budgetUsed, continuationCredit, deepenings, problemDeepeningUsed, activePathId?, pathCursor, burdenSignals, burdenLevel, linkAccepted, kernStatus, closed }`

### 6.3 Ereignisse und Wegpunkte

Die Engine erzeugt die Wegpunkt-Ereignisse W1–W10 **beim Falten** einer Eingabe. Mehrere Ereignisse führen zu genau einem Angebot.

### 6.4 Wiederaufnahme und Abschluss

- **Pause / App verlassen:** Das Protokoll bleibt gespeichert. Beim nächsten Öffnen wird es neu gefaltet, und die App fragt „Dort weitermachen oder neu beginnen?“.
- **Abschluss:**
  - Zusammenfassung **nur aus den eigenen Angaben** (Labels und Freitext wörtlich).
  - Optional eine Frage „Möchtest du etwas festhalten?“.
  - Bei `tooMuch` nur ein ruhiger Satz und der Hilfehinweis.
  - Das Protokoll wird verdichtet: Antworten, Erkenntnisse und Angebotsablehnungen bleiben; das Eingabeprotokoll wird gelöscht.
- **„Heute“** zeigt höchstens ein Element: fällige Experiment-Auswertung → pausierte Sitzung → offene Frage (NF §14).
- **Korrektur einer Antwort (Präzisierung 3):** Die Korrektur ist eine neue Eingabe (`AnswerRevised` in der Sitzung bzw. eine neue Antwort mit `supersedes` im Kompass). Die alte Antwort erhält `supersededBy`. Danach wird **alles Abhängige neu bewertet,** in einer Datenbank-Transaktion:

  | Abhängiges | Neubewertung |
  |---|---|
  | Gesprächsstand (Kern, Belastung, Ergiebigkeit, Sättigung, Bereitschaft) | wird aus dem Protokoll neu gefaltet; die ersetzte Antwort zählt nicht mehr |
  | Erkenntniskandidaten und offene Angebote | werden neu berechnet; Kandidaten, deren Grundlage weggefallen ist, verschwinden; neue können entstehen |
  | Verknüpfungsvorschläge, Möglichkeiten-Bereitschaft, Wege-Matching | werden aus dem neuen Stand abgeleitet (sie sind nirgends gespeichert) |
  | „abgelehnt“ (NF §9.6) | bleibt bestehen; gilt nur als aufgehoben, wenn die neue Antwort eine **neue Angabe derselben Kategorie** ist (bestehende Regel) |
  | **bestätigte oder veränderte Erkenntnisse** mit der ersetzten Antwort in `basisAnswerIds` | `basis = outdated`, `basisChangedAt` gesetzt, Eintrag `basisOutdated` in der Historie. **Status und Text bleiben erhalten** (Entwicklungshistorie). |
  | verworfene Erkenntnisse | unverändert (sie sind ohnehin nicht aktuell) |

  **Darstellung:**
  - Eine Erkenntnis mit `basis = outdated` erscheint **nicht** unter den aktuellen bestätigten Erkenntnissen. Sie steht in einer eigenen Gruppe „Grundlage geändert“ mit dem Datum der Bestätigung und der geänderten Angabe.
  - Der Nutzer kann sie *erneut bestätigen* (`basis = current`, `reconfirmed`), *anpassen* (Status „verändert“, neuer Text) oder *verwerfen*.
  - Ohne Entscheidung bleibt sie in dieser Gruppe. Sie wird nicht als Erinnerung angemahnt (EL §9: „nie als wiederkehrende Erinnerung“).
  - Wege, Möglichkeiten und Kompass nutzen nur Erkenntnisse mit `basis = current`.

  Das ist die technische Umsetzung von EL §9 („wenn eine neue Angabe ihr widerspricht: *Hat sich daran etwas verändert?*“). Die vier Status aus EL §6.1 bleiben unverändert; `basis` ist ein eigenes Merkmal, kein fünfter Status.

---

## 7. Free und Plus

| Ebene | Free | Plus |
|---|---|---|
| Methodik-Kern `reflection/` | vollständig, deterministisch | **derselbe Kern** |
| Eingaben | Optionen, Freitext (nur gespeichert, Perspektive aus der Frage), Bedienelemente | zusätzlich `ConfirmMapping`: KI-Vorschläge werden **gemeinsam** zur Bestätigung gezeigt und erst danach als normale Eingaben eingespielt |
| Erkenntnisse | Typen A–F | zusätzlich `plusHypothesis` über ein Interface `HypothesisSource` (≥2 zitierte Angaben, Status wie alle) |
| Formulierungen | Katalogtexte | `PhrasingSource` darf Katalogfragen umformulieren; eine Frage pro Zug |
| Schutz | Katalog-Metadaten + feste Hilfehinweise | zusätzlich serverseitige Safety-Pipeline (`ARCHITECTURE.md` §7) |
| Technik | keine Netzwerkaufrufe, kein Backend | Schnittstellen in `reflection/plus/`; Implementierung erst in Phase 8 (Edge Functions) |

**[TE]** In diesem Meilenstein entstehen **nur die Schnittstellen** (`MappingSource`, `HypothesisSource`, `PhrasingSource`) mit einer leeren Free-Implementierung. Kein KI-Code, keine Schlüssel, keine Plus-Freischaltung. Die Umbenennung „Pro“ → „Plus“ in `ProTeaser` gehört dazu.

---

## 8. Validierung des Plans

### 8.1 Die fünf Beispiele aus NF §16

Ich habe jedes Beispiel als Folge von Eingaben gegen die Regeln aus §5 durchgespielt.

| Beispiel | Ergebnis | Kritische Stellen, die der Plan abdeckt |
|---|---|---|
| 16.1 Beruf → Familie | ✓ | R10 bei B2 erlaubt genau eine Problemvertiefung; Kernlücke vor dem Pfad; W1-Angebot mit Querschnitts-Option (`crossCutting: energy`); W2 mit Erkenntnis D und Verknüpfung; Brückenangabe als Lage; Sättigung durch Kategorie-Wiederholung (`connectedness`); „nicht gewählt“ höchstens einmal erneut → Schritt 11 ohne Möglichkeiten |
| 16.2 Plus | ✓ (Schnittstellen) | `ConfirmMapping` mit mehreren Zuordnungen; Bestätigung zählt nicht zum Budget |
| 16.3 Gesundheit + Variante | ✓ | Direkteinstieg → Kernfrage Situation; Inhaltsdoppel Pfadfrage/Möglichkeit entfernt; Variante: zwei Mal offen gelassen → W7 + vorläufiger Kern; B3 → nur Stabilisierung; `continueLooking` → Problemvertiefung erlaubt; `frequency` ohne Signal |
| 16.4 Hilfeführung | ✓ | Start über `stuck`; ≤ 4 Fragen; Endpunkt-Angebot mit Erkundungsexperiment ohne Kern |
| 16.5 Ruhestand | ✓ | Lebenssituation nur als Vorschlag mit Bezug; `variants` für „Tagesstruktur“; Spannungsoption selbst gewählt → Typ C; `q.confirm.value` als Ausgangsfrage (T25); W8 → Möglichkeiten vorrangig |

### 8.2 Grenzfälle

| Fall | Verhalten im Plan | Testart |
|---|---|---|
| Offener Einstieg, diffuse Unzufriedenheit | Freitext + Selbstzuordnung; ohne Zuordnung → Hilfe zur Orientierung (13.1) oder Bereichswahl | Szenario |
| Direkteinstieg | Kernfrage Situation des Bereichs (Auswahl nach §4.5) | Regel |
| „Weiß nicht, was ich möchte“ | `leaveOpen` → Wahl *offen lassen* / *Hilfe zur Orientierung* → 13.3 | Szenario |
| Konkrete Veränderungsabsicht | A6 → 13.6 → Möglichkeitenablauf | Szenario |
| Mehrere Bereiche | höchstens eine angenommene Verknüpfung je Faden; kein Rücksprung; ab 2 Fäden Abschluss zuerst | Szenario |
| Hohe Belastung | B2: eine Problemvertiefung; B3: Stabilisierung, Hilfehinweis sichtbar; ausdrückliche Fortsetzung möglich; jedes weitere `high` → W10 | Regel + Szenario |
| Nicht weiter reflektieren | `close` → eine optionale Festhalten-Frage; `tooMuch` → sofort ruhig | Regel |
| Fragen überspringen | kein Eintrag; zwei Mal in Folge → W7; dieselbe Frage nicht erneut in der Sitzung | Regel |
| Antwort korrigieren | `AnswerRevised` → neu falten; Kandidaten mit alter Grundlage entfallen; bestätigte Erkenntnisse → `basis = outdated`, nicht mehr unter „aktuell“, Angebot zur erneuten Bestätigung (§6.4) | Regel + Persistenz |
| Später zurückkehren | Protokoll falten → identischer Zustand; „Heute“ zeigt die pausierte Sitzung | Persistenz + Szenario |
| Schutzsignal mitten in einer Hilfeführung | R0 vor R3 → Schutzmodus | Regel |
| Alle Optionen eines Angebots abgelehnt | Angebot enthält nur die ständigen Elemente; „Weiter anschauen“ nur, wenn eine Frage verfügbar ist | Regel |
| Katalog ohne passende Frage | `chooseQuestion` liefert nichts → Angebot (Rückfall), nie leere Reaktion | Eigenschaftstest |

### 8.3 Schutz vor Endlosschleifen [TE]

Zwei **Eigenschaftstests** prüfen die Endlichkeit über zufällig erzeugte Eingabefolgen:
1. Ohne Nutzerwahl „Weiter anschauen“ stellt die App pro Faden höchstens 3 Budgetfragen + Kernfragen + Pfadfragen. Insgesamt sind es höchstens N Fragen (N wird aus dem Katalog berechnet).
2. Keine Frage-ID wird in einer Sitzung zweimal gestellt.

---

## 9. Testkonzept

| Ebene | Inhalt | Werkzeug |
|---|---|---|
| **Katalog** | Schema, Eindeutigkeit, Verweise, Pflichtfelder, ≤ 4 Fragen je Hilfeführung; Release-Test für `provisional` bei sicherheitsrelevanten Einträgen | `flutter test` (reines Dart) |
| **Regeln** | T1–T25 aus NF §17, je ein Test mit konstruiertem Zustand | reines Dart |
| **Abgeleitete Größen** | Kern, Belastung, Sättigung, Bereitschaft, Verknüpfung, Erkenntniskandidaten, Inhaltsdoppel | reines Dart |
| **Szenarien** | Beispiele 16.1–16.5 + Grenzfälle aus §8.2 als Eingabefolgen mit erwarteten Reaktionen | reines Dart (Golden-Sequenzen) |
| **Eigenschaften** | Endlichkeit, keine Doppelfrage, genau eine Reaktion | reines Dart, zufällige Folgen mit festem Seed |
| **Persistenz** | Protokoll speichern und falten; Migration der alten Onboarding-Daten; Löschen; fehlertolerantes Laden | SQLite im Test über `sqflite_common_ffi` (In-Memory); Migration aus SharedPreferences mit den bestehenden Testmustern |
| **Widgets** | Reflexions-Screen rendert Frage, Angebot, Ablauf, Schutzmodus; ständige Bedienelemente immer sichtbar; Hilfehinweis-Zugang offline | `testWidgets` |
| **Integration** | Neustart mitten in einer Sitzung; „Heute“ zeigt Wiederaufnahme | bestehendes Muster aus `app_restart_persistence_test.dart` |

Alle Free-Tests laufen ohne Netzwerk (`ARCHITECTURE.md` §14).

---

## 10. Umsetzungsreihenfolge

Jeder Schritt endet mit grünen Tests und `flutter analyze` ohne Befund (`CLAUDE.md` §8).

| Schritt | Inhalt | Ergebnis |
|---|---|---|
| **S1** | Grundtypen (**alle zehn Bereiche**), Katalog-Typen, `FreeText`, Loader, Validator, ID-Register. Katalog-Generator aus der Recherche: **alle zehn Bereiche strukturell vollständig** (alle Kernfragen, Optionen, TXT-Pfade, Querverbindungen, nächste Schritte). Metadaten für alle Bereiche als regelbasierter Entwurf (`editorial: draft`); **Bereiche 1–3 redaktionell überarbeitet** (`editorial: edited`). Neue Einstiegs-, Bestätigungs-, Verknüpfungs- und Schutzprüfungsfragen | Katalog lädt, ist valide, enthält alle zehn Bereiche; Architekturtest Freitext |
| **S2** | Engine: Zustand, Faltung, R0–R12, `buildOffer`, Belastung, Kern, Budget, Kernfragen-Auswahl (§4.5), Wegpunkte, Erkenntniskandidaten, Möglichkeiten-Bereitschaft. **Getestet gegen kleine Test-Kataloge**, nicht gegen den Inhaltsstand | T1–T25, Szenarien 16.1–16.5 als Test-Katalog-Sequenzen, Eigenschaftstests, Freitext-Invarianz grün |
| **S3** | SQLite-Repository (Protokoll, Antworten, Erkenntnisse mit Historie, Angebotsstatus, Lebenssituationen, Mitbringen, Experimente); Schema-Version; Migration aus SharedPreferences; Korrektur-Transaktion (§6.4); Löschen; Integritätsprüfung | Persistenztests grün; vorher Entscheidung Auto Backup (§2.3) |
| **S4** | Reflexions-Screen + `ReflectionController`; Route `/reflection`; Einstieg aus Heute (offen) und Kompass (direkt); ständige Bedienelemente; **Hilfezugang unabhängig von der Reflexionslogik** (§5.7); Hilfehinweise (vorläufige Texte, gekennzeichnet) | erster durchgängiger Free-Ablauf |
| **S5** | Erkenntnisablauf; Kompass-Landkarte (Bereiche, Kernstatus ohne Bewertung, Erkenntnisse mit Status, Antwort ändern) | |
| **S6** | Möglichkeitenablauf, Experimente, Auswertung; Anbindung der Wege (bestehende Archetypen, Matching über Kategorien statt Onboarding-Labels, O13 bleibt offen); Entwicklung zeigt Erkenntnisse und ausgewertete Experimente | |
| **S7** | Hilfeführungen 13.1–13.7; Lebenssituationen mit Bereichsvorschlägen und Formulierungsvarianten | Szenarien 16.4, 16.5 grün |
| **S8** | Redaktion Bereiche 4–10 (`draft` → `edited`): Metadaten prüfen, Pfade aus RM §7.2 zuordnen | Szenarien 16.1–16.5 zusätzlich gegen den echten Katalog grün; alle Eigenschaftstests grün |
| **S9** | Heute (Wiederaufnahme), Profil (Löschen, Übersicht), Ersatz des alten Onboardings, Migration sichtbar, „Pro“ → „Plus“, Plus-Schnittstellen (leer) | alte Onboarding- und Matching-Tests ersetzt |
| **S10** | Doku: `ARCHITECTURE.md` §5.1/§6.5, ADR zu Katalog als JSON und Eingabeprotokoll | |

**Abhängigkeiten (bereinigt, Präzisierung 5):**
- Datenmodell und Katalogschema kennen ab S1 alle zehn Bereiche. Kein späterer Schritt ändert das Schema, um Bereiche hinzuzufügen.
- Die Engine (S2) hängt nur vom Schema ab. Ihre Tests nutzen eigene Test-Kataloge. Deshalb blockiert der Stand der Inhaltsüberführung keine Logik.
- Die Inhaltsüberführung schreitet unabhängig voran (S1: Bereiche 1–3 überarbeitet, S8: 4–10). Unfertige Inhalte sind über `editorial: draft` sichtbar und vom Release-Test erfasst.

Die **Veröffentlichung** setzt die fachliche Prüfung voraus. Der Release-Test aus §3.2 verhindert, dass vorläufige sicherheitsrelevante Inhalte unbemerkt ausgeliefert werden.

---

## 11. Entscheidungen

### 11.1 Technische Entscheidungen, die ich selbst treffe [TE]

- Methodik-Kern als reines Dart in `lib/reflection/`, Katalog-Laden in `lib/content/`
- Katalog als versioniertes JSON-Asset mit Validator; stabile, nie wiederverwendete IDs
- Engine als reine Funktion `step(state, input)`; Zustand wird aus einem Eingabeprotokoll gefaltet
- alle Kernfragen einer Zelle als `core` mit `rank` und `focus`; regelbasierte Auswahl in Free (§4.5)
- Vertiefungsmuster nur dort, wo sie redaktionell zugeordnet sind
- Speicherung in SQLite über `sqflite` (§2.3, ADR-018; Entscheidung übertragen)
- Erkenntnisse mit eigenem Merkmal `basis` (current/outdated) und Historie (§6.4)
- `FreeText` als undurchsichtiger Typ mit Architektur- und Invarianztest (§5.6)
- Inhaltsschlüssel für die Doppel-Erkennung
- ein Reflexions-Screen für Frage, Angebot und Ablaufschritt; Route `/reflection`
- Plus nur als leere Schnittstellen
- Testebenen und Eigenschaftstests wie in §9

### 11.2 Produktentscheidungen (Stand 2026-11-22)

| # | Entscheidung | Ergebnis | Berührt |
|---|---|---|---|
| P1 | Lokale Speichertechnik | **an mich übertragen und entschieden:** SQLite über `sqflite` (§2.3, ADR-018) | ADR-011 |
| P2 | Zählung der Belastungssignale bei Mehrfachauswahl | **freigegeben:** pro Antwort höchstens ein Signal (das höchste) | O1 (Schwellen) |
| P3 | Schutzmodus bis zur Klärung von O2 | **freigegeben als vorläufige, konservative Maßnahme** (§5.5); fachliche Prüfung bleibt Voraussetzung für die Veröffentlichung | O2, FP |
| P4 | Bisherige Onboarding-Antworten | **freigegeben:** erhalten; einmaliger Hinweis im Kompass mit *übernehmen* / *löschen* | UX, Migration |
| P5 | „Was ich mitbringe“ bis zur Klärung von O9 | **freigegeben:** speichern und im Profil unter „Deine Daten“ einsehen und löschen; kein eigener Bereich | O9 |
| P6 | Ersatz des bisherigen Onboardings | **freigegeben:** Willkommen → Einstieg nach NF §5 (ohne Fortschrittsbalken) | `MASTER_SPEC.md` §58 |
| P7 | Vorgehen bei den Katalogtexten | **freigegeben:** Überführung und Entwicklung durch mich; neue und ungeprüfte Inhalte `provisional` | FP1, FP7, FP8 |
| P8 | Gerätesicherung der Reflexionsdaten | **entschieden 2026-11-22** (ADR-019): Android B (Rückfall C), iOS C, Export/Import vorgezogen, Transparenz | Datenschutz |
| P9 | Lokale Verschlüsselung | **freigegeben 2026-11-23 (L1–L3):** in S3 keine App-Verschlüsselung, verschlüsselungsfähig gebaut; Paket `sqlite3`; verbindliche Entscheidung spätestens vor der ersten öffentlichen Veröffentlichung | Datenschutz, ADR-018, ADR-019 |

### 11.3 Bis zur Klärung umgesetzter Standard (nichts davon gilt als entschieden)

| Offener Punkt | Verhalten im Code bis zur Entscheidung |
|---|---|
| O1 Belastungsschwellen | Startwerte aus NF §8.2 als **konfigurierbare Konstanten** an einer Stelle |
| O2 Schutzmodus | siehe P3 |
| O3 Trauer | Möglichkeiten bei aktiver Trauer nicht von sich aus (NF §9.3) |
| O4 Signalwortprüfung in Free | **nicht** umgesetzt |
| O5 A7/A8 | ausgeblendet |
| O6 Aktualitätsgrenze | **keine** „Gilt das noch?“-Abfrage |
| O7 Gesamtbefindensfrage | nicht angezeigt |
| O8 „zurückgestellt“, „privat“ | nicht umgesetzt |
| O9 „Was ich mitbringe“ | siehe P5 |
| O10 weitere Lebenssituationen | nur die sechs festgelegten |
| O11 Skalen | keine |
| O12 Startwerte | als Konstanten (Budget 3/+2, 2 Fäden, 3 Optionen, 4 Hilfefragen, 2 Warum-Stufen) |
| O13 Ableitung der Wege | bestehende Archetypen, Matching über Kategorien |
| ADR-015 lokale Erinnerungen | Experiment ohne Erinnerungsfunktion |
| Exportformat (ADR-011) | kein Export in diesem Meilenstein |

**Fachliche Prüfpunkte FP1–FP10** bleiben offen. Im Code sind sie über `reviewStatus` und den Release-Test sichtbar und blockieren die Veröffentlichung.

---

## 12. Risiken

| Risiko | Gegenmaßnahme |
|---|---|
| Umfang der Katalogüberführung (ca. 280 Fragen, 800 Optionen) | in zwei Schritten (S1: Bereiche 1–3, S8: 4–10); Validator fängt Strukturfehler |
| Vorläufige Metadaten wirken wie geprüft | `reviewStatus` + Release-Test; keine Veröffentlichung ohne fachliche Prüfung |
| Neue Abhängigkeit `sqflite` | etabliertes Paket; hinter dem Repository-Interface; SQLCipher-Variante mit gleicher API für spätere Verschlüsselung |
| Komplexität der Engine | reine Funktionen, eine Regel je Funktion, Szenario- und Eigenschaftstests |
| UX des Angebots (Wahl statt Weiterfragen) wird als bremsend erlebt | Startwerte konfigurierbar (O12); Nutzertests |

---

## 13. Stand der Umsetzung

### S1 – abgeschlossen (2026-11-22, nicht committet)

| Baustein | Datei |
|---|---|
| Grundvokabular (alle zehn Bereiche, sieben Perspektiven, Kategorien, Spannungspaare, Merkmale) | `lib/reflection/model/vocabulary.dart` |
| Katalogmodell (Fragen, Optionen, Pfade, Ideen, Querverbindungen, Hilfehinweise) | `lib/reflection/model/catalog.dart` |
| Freitext als undurchsichtiger Typ (§5.6) | `lib/reflection/model/free_text.dart` |
| Validator mit Release-Blockern, Loader | `lib/content/catalog_validator.dart`, `lib/content/catalog_loader.dart` |
| Katalog (erzeugt) | `assets/content/catalog.v1.json` |
| Generator, Regeln, redaktionelle Überarbeitung, verfasste Inhalte, ID-Register | `tool/catalog/` |
| Tests | `test/content/`, `test/architecture/` |

**Katalog:** 326 Fragen, 861 Optionen, 31 Pfade, 52 Ideen, 4 Hilfehinweise. Alle 70 Zellen haben Kernfragen. Bereiche 1–3 sind redaktionell überarbeitet (`edited`), Bereiche 4–10 sind regelbasierter Entwurf (`draft`). Alles ist `provisional`.

**Technische Detailentscheidungen in S1 [TE]:**
- Der Enum-Wert für „Werte & Motive“ heißt im Code `Perspective.valuesMotives`, weil `values` in Dart-Enums reserviert ist. Der gespeicherte Code bleibt `values`.
- Kernfragen mit `rank 0` tragen die Optionen der Recherche und erlauben Mehrfachauswahl und Freitext (TXT 2.3). Weitere Kernfragen sind Freitextfragen.
- „Warum ist dir das wichtig?“ ist eine Folgefrage (`followUp`). Sie wird als erster Schritt eines Werte-Pfads je Zelle gestellt (RM 7.1 „ein Wert gewählt“), danach folgt das allgemeine Muster „Was würde sich ändern, wenn dieser Wert mehr Raum hätte?“.
- Auswahlen, die in Pfadfragen eingebettet sind („Arbeitsmenge, Zeitdruck, … oder etwas anderes?“), werden zu Optionen ohne Belastungssignal (Präzisierungen, RM 6.2).
- Spannungspole werden nur bei Werten vergeben (RM 9). Optionen der Perspektive Spannungen, die eine Spannung selbst formulieren, tragen das Paar mit Pol `both`. RM 6.5 nennt für „Arbeit nimmt zu viel Zeit für Familie“ den Pol A; `both` drückt genauer aus, dass die Option beide Pole benennt. Für die Erkennung (Typ C) ist das gleichwertig.
- Ob eine Vertiefung eine Problemvertiefung ist, ergibt sich aus der auslösenden Antwort (NF 8.1), nicht aus dem Pfad.
- **Schutzsignal** tragen nur zwei Optionen, beide Antworten auf ausdrückliche Schutzprüfungen: „Nein“ auf „Fühlst du dich in deiner Beziehung sicher?“ (RM 7.2) und „Ja, ich brauche jetzt Unterstützung“. Keine Gefühlsoption löst den Schutzmodus aus (P3). Ein Test sichert das ab.

**Neu formulierte Inhalte [A], alle `provisional`:**
- Einstiegsfragen und Optionen für Anliegen, Bereiche und Lebenssituationen
- Werte-Übernahme, Verknüpfungsfrage
- Schutzprüfung Gesundheit „Gibt es gerade etwas, bei dem du sofort Unterstützung brauchst?“ als erster Schritt nach „Ich bin psychisch belastet“ (RM 7.2)
- Optionen „Ich weiß nicht, was ich kann“ (Arbeit) und „Ich weiß nicht, wo ich Unterstützung finde“ (Finanzen): Die Recherche nennt sie als Auslöser ihrer Pfade, führt sie aber nicht als Option
- Häufigkeitsauswahl zu „Wann tritt die Erschöpfung typischerweise auf?“ (RM 6.5)
- vier Hilfehinweise (Notruf, Telefonseelsorge, Hilfetelefon, Schuldnerberatung): Kontaktangaben müssen fachlich geprüft werden (FP7)

**Weiterhin offen:** alle Punkte aus §11.3, O1–O13, FP1–FP10 sowie P8 (Auto Backup, vor S3).

### S1 – committet als `b58631a` (2026-11-22)

### S2 – Entscheidungslogik: umgesetzt (2026-11-22, nicht committet)

| Baustein | Datei |
|---|---|
| Startwerte (Budget, Fortsetzung, Schwellen B0–B3, Angebotsgröße, Warum-Grenze, Musterlimit) an einer Stelle | `lib/reflection/engine/config.dart` |
| Eingaben (Einstieg, Antwort, Korrektur, Bedienelemente, Andere Richtung, Angebotswahl, Ablehnung, Abläufe, Fortsetzen) | `lib/reflection/engine/inputs.dart` |
| Reaktionen (Frage, Angebot, Ablaufschritt, Abschluss, Pause, Schutzmodus) | `lib/reflection/engine/reactions.dart` |
| Gesprächsstand (Faden, Antworten, Verlauf, früherer Wissensstand) | `lib/reflection/engine/state.dart` |
| Kern, Belastung, Problemvertiefung, Budget, Sitzungsorientierung | `lib/reflection/engine/derive.dart` |
| R10–R12, Auswahl unter Kernfragen (§4.5), natürliche Übergänge | `lib/reflection/engine/question_selection.dart` |
| Angebotsbildung Rang 0–7, Bereitschaft für Möglichkeiten, Verknüpfung, Weiterverstehen, Verlauf, Inhaltsdoppel | `lib/reflection/engine/offers.dart` |
| Erkenntniskandidaten A–E, Auswahl am Wegpunkt | `lib/reflection/insights/candidates.dart` |
| R0–R12, `step`, `replay` | `lib/reflection/engine/engine.dart` |

**Katalogergänzungen in S2** (`provisional`):
- Fokus auch für Pfadfragen; daran erkennt die Logik doppelte Inhalte
- Perspektive je Pfadfrage, wenn sie eindeutig ist („Was hat dir früher geholfen?“ → Ressourcen, „kleiner Schritt“ → Wünsche & Richtung)
- Lebenssituationen als Optionen der A3-Einstiegsfrage (Beispiel 16.5)
- drei Fragen für Perspektivwechsel und Selbstdistanz (`perspective_change`), davon eine neu (Zeitperspektive)
- vorgeschlagene Bereiche je Lebenssituation (RM 4) als Konstante

**Abläufe:** S2 kennt nur Beginn, Schritt und Ende der Abläufe (R3, W4/W5/W9). Ihre Inhalte folgen in S5–S7. T18 wird dort geprüft, T23 mit den Plus-Schnittstellen (S9).

**Tests:**
- 30 Regel- und Szenariotests auf einem Test-Katalog: T1–T17, T19–T22, T24, T25 sowie die Beispiele 16.1, 16.3 mit Variante a–e, 16.4 und 16.5
- 6 Eigenschaftstests, je auf dem Test-Katalog und dem echten Katalog:
  - Invarianten über 300 Zufallsverläufe: keine Doppelfrage, Budget, höchstens 3 Optionen, keine Inhaltsdoppel, keine Muster oder Verknüpfung bei B3, nach dem Schutzmodus keine Reflexion
  - Endlichkeit
  - Freitext-Invarianz (Präzisierung 6)

**Technische Auslegungen in S2 [TE], ohne methodische Wirkung:**
- Die Ausgangsfrage zählt beim Stellen nicht zum Budget, jede weitere zählende Frage beim Stellen.
- „nicht gewählt“ entsteht, wenn der Nutzer eine andere Option, ein Bedienelement oder „Abschließen“ wählt.
- Die Bereichsvorschläge im Einstieg (NF §5.5) sind Bereichswahl und kein Angebot nach §9.2. Sie zählen deshalb nicht für „nicht gewählt“.
- Das Möglichkeiten-Angebot zählt „nicht gewählt“ sitzungsweit (Beispiel 16.1 Schritt 11). „Die Erkenntnis reicht mir“ gilt je Bereich.
- „Keine Frage zweimal“ (NF §12) betrifft Reflexionsfragen. Die Werte-Übernahme ist eine Bestätigungsfrage mit Platzhalter und kann in jedem Faden einmal vorkommen.
- „Andere Richtung“ fragt keine Perspektive erneut, die im Faden schon benannt oder offen gelassen ist (T13).

**Entscheidungen E1–E8:** am 2026-11-22 mit den Präzisierungen unten **freigegeben.** Die Beispiele 16.1 und 16.5 sind in `NUTZERFUEHRUNG.md` §16 als unvollständig gekennzeichnet; die Regeln haben Vorrang.

| # | Punkt | Umgesetzter Vorschlag | Fundstelle |
|---|---|---|---|
| E1 | **Beispiel 16.1, Schritt 11:** Nach NF §9.5 Nr. 3 erscheint zusätzlich „Wo wirkt sich das noch aus?“, weil „Mehr Zeit mit nahestehenden Menschen“ das Querschnittsthema Energie trägt. Das Beispiel zeigt zwei Optionen. | Regel hat Vorrang; das Beispiel gilt als nicht vollständig | `test/reflection/scenarios_test.dart` |
| E2 | **Beispiel 16.5, Schritt 9:** Hat der Spannungspfad noch eine offene Frage (RM 7.1 hat drei), setzt NF §9.5 „Vertiefen“ vor den Bereichsvorschlag. Das Beispiel zeigt den Bereichsvorschlag. | Regel hat Vorrang; mit dem zweistufigen Pfad des Beispiels stimmt das Ergebnis überein | ebenda |
| E3 | **R11 und Budget:** Ist das Budget erschöpft und der Kern noch unvollständig, stellt die App keine weitere Kernfrage, sondern macht ein Angebot. Sonst würde T19 verletzt. | T19 hat Vorrang | `question_selection.dart` |
| E4 | **Überspringen der Hauptperspektive:** Die Ausweichperspektive wird wie nach „offen lassen“ gefragt. NF §7 nennt nur „offen gelassen“. | gleich behandelt | ebenda |
| E5 | **Werte-Übernahme „weiß nicht“:** wie „anders“, also folgt die normale Werte-Frage. | wie „anders“ | ebenda |
| E6 | **Schutzprüfung** (z. B. nach „Ich bin psychisch belastet“): zählt weder zum Budget noch als Problemvertiefung. Bei B3 wird sie nicht ungefragt gestellt, weil dann auch keine Vertiefung folgt. | **vorläufige Schutzregel [FP]:** muss vor Veröffentlichung fachlich geprüft werden (FP1, FP8). Die Schutzfragen sind `provisional` und vom Release-Test erfasst. | `engine.dart` |
| E7 | **Korrektur und Belastung:** Nach einer Korrektur wird die Stufe aus den aktuellen Antworten neu bestimmt und kann sinken. „Die Stufe sinkt nicht“ (NF §8.2) gilt für den normalen Verlauf. | Neubewertung nach Präzisierung 3 | `derive.dart` |
| E8 | **Perspektivwechsel und Selbstdistanz:** sind Fragen nach Nutzerwahl und zählen zum Budget wie „Erweitern“. Bei erschöpftem Budget gelten sie als bewusste Fortsetzung. | so umgesetzt | `engine.dart` |

## 14. P8 und bestehende App (2026-11-22)

### 14.1 Folgen von P8 für S3

- Plattformregeln für die Sicherung (Android `data_extraction_rules.xml` und `backup_rules.xml`; iOS „nicht sichern“) gelten für die Reflexionsdatenbank **und** die bisherigen SharedPreferences.
- Gerätetests Android: ob die Bedingung „nur Ende-zu-Ende verschlüsselt“ greift; sonst Rückfall C. Gerätetests iOS: Verhalten beim direkten Umzug.
- **Exportfähigkeit von Anfang an:** Das Schema bildet alle Daten vollständig ab, einschließlich Historie. Es hat eine Schema-Version, stabile IDs und Zeitstempel. Ein späterer Export ist eine Abbildung des Schemas auf ein versioniertes Format mit Prüfsumme; ein Import prüft vollständig und schreibt in einer einzigen Transaktion (siehe `EMPFEHLUNG_LOKALE_VERSCHLUESSELUNG.md` §4.1 Nr. 4).
- Transparenzhinweise („Wo sind meine Daten?“) werden in S9 umgesetzt; rechtliche Prüfung vor Veröffentlichung.

### 14.2 Bestehende App und Test-APK

| Punkt | Stand | Vorgehen |
|---|---|---|
| Paket-ID | `de.mahnke.meinlebensplan` (Android und iOS) | bleibt unverändert |
| Build-Konfiguration | `android/app/build.gradle.kts`, minSdk 24 (Android 7), targetSdk nach Flutter-Standard | bleibt; Änderungen nur für P8 (Manifest und Regeldateien) und für die Einbindung des Datenbankpakets |
| Signierung | kein eigener Release-Keystore; die bisherige `app-release.apk` ist mit dem Debug-Schlüssel dieses Rechners signiert | Test-APKs werden weiter auf diesem Rechner mit demselben Schlüssel gebaut. Dann lassen sie sich über die installierte Version installieren, und die vorhandenen Daten bleiben erhalten. Ein eigener Release-Schlüssel ist vor einer Veröffentlichung nötig. Ein Wechsel des Schlüssels erzwingt eine Neuinstallation (Datenverlust ohne Export). Das wird rechtzeitig vorgelegt. |
| Vorhandene Daten | SharedPreferences: drei Onboarding-Antworten, interessante Wege, Beobachtungen | Migration in S3 (P4): bleiben erhalten, kein Datenverlust; Migration wird gegen einen gespeicherten Altbestand getestet |
| Praxistest | – | Nach S4 (erster durchgängiger Ablauf) wird eine installierbare Test-APK gebaut; Installation über die bisherige Version wird geprüft |

**Zu beachten:** Nach `minSdk 24` laufen auch Android 7 und 8. Dort gibt es keine Ende-zu-Ende-verschlüsselte Cloud-Sicherung; nach P8 werden die Reflexionsdaten dort nicht in die Cloud gesichert.

### S2 – committet als `02755ad` (2026-11-22)

### S3 – Lokale Speicherung: umgesetzt (2026-11-23, nicht committet)

| Baustein | Datei |
|---|---|
| Schlüssel-Nahtstelle, getrennt vom Repository (S3: kein Schlüssel) | `lib/data/local/database_key.dart` |
| Schema v1, Migrationen, Integritätsprüfung, Schutz gegen zu neues Schema und gegen Schlüssel ohne Verschlüsselung | `lib/data/local/reflection_schema.dart` |
| Datenbankzugriff in eigenem Isolate | `lib/data/local/database_worker.dart` |
| Speicherort, iOS-Ausschluss von Sicherungen | `lib/data/local/database_location.dart`, `ios/Runner/AppDelegate.swift` |
| Eingabeprotokoll (versioniert) | `lib/data/reflection/input_codec.dart` |
| Gespeicherte Datentypen | `lib/data/reflection/stored_models.dart` |
| Verdichtung einer Sitzung, früherer Wissensstand | `lib/data/reflection/session_condenser.dart` |
| Export/Import (versioniert, CRC-32, vollständig) | `lib/data/reflection/export_format.dart` |
| Repository-Interface und SQLite-Implementierung | `lib/data/repositories/reflection_repository.dart`, `sqlite_reflection_repository.dart` |
| Android-Sicherungsregeln (ADR-019, vorläufig Lösung C) | `android/app/src/main/res/xml/`, `AndroidManifest.xml` |
| App-Start: Datenbank öffnen, bisherige Daten abgleichen; Rückfall ohne Datenbank | `lib/main.dart` |
| „Alle Angaben zurücksetzen“ löscht auch die Datenbank | `lib/features/profile/profile_screen.dart` |

**Technische Detailentscheidungen in S3 [TE]:**
- **Bisherige Daten (P4):** Die bestehenden Funktionen (Heute, Kompass, Wege, Entwicklung) lesen und schreiben weiter über SharedPreferences, bis sie in S4–S9 umgestellt werden. Bis dahin spiegelt die Datenbank diese Daten bei jedem App-Start (`syncLegacy`, idempotent; Löschungen werden übernommen). Beim Umstellen der Funktionen wird die Datenbank zur einzigen Quelle.
- **Ausfallsicherheit:** Kann die Datenbank nicht geöffnet werden, startet die App mit einem Platzhalter-Repository. Es werden keine Inhalte protokolliert.
- **Verdichtung:** „Überspringen“ erzeugt keinen Eintrag. Ersetzte Antworten bleiben mit `superseded_by` erhalten (Historie). Nach einem Schutzsignal ohne Zustimmung werden die Antworten verworfen (Plan §5.5).
- **Journal:** WAL mit `synchronous = FULL`. Löschen entfernt Datenbank, `-wal`, `-shm` und beiseitegelegte beschädigte Kopien.
- **Integrität des Exports:** CRC-32 erkennt Beschädigung, schützt aber nicht vor absichtlicher Veränderung. Eine Passwort-Verschlüsselung der Exportdatei folgt mit der Export-Oberfläche.
- **Build-Nummer** auf `1.0.0+2` erhöht, damit die Test-APK von der bisherigen unterscheidbar ist. Paket-ID und Build-Konfiguration sind unverändert.

**Nachträge aus der Freigabe S3 (2026-11-23):**
- **Vollständiges Zurücksetzen** (`lib/data/full_reset.dart`): Zuerst wird eine Markierung gesetzt, dann werden die bisherigen Daten gelöscht (mit Warten auf das Ende), dann die Datenbank. Erst danach wird die Markierung entfernt. Ein unterbrochenes Zurücksetzen schließt der nächste Start ab, bevor etwas importiert wird. Vorher wurden die bisherigen Daten ohne Warten gelöscht; bei sofortigem Beenden der App hätten sie zurückkehren können.
- **App-Start** ausgelagert in `lib/app_bootstrap.dart` (testbar, ohne Oberfläche).
- **Tests** (`test/data/migration_reset_test.dart`):
  - Migration → Zurücksetzen → Neustart ohne alte Daten
  - Abbruch mitten im Zurücksetzen
  - wiederholter Start ohne Duplikate und ohne Überschreiben neuer Daten
  - Profil-Knopf löst das vollständige Zurücksetzen aus
- **Gerätewechsel unter Android 7–11:** nur für die interne Testphase akzeptiert, keine endgültige Produktentscheidung (ADR-019). Vor einer öffentlichen Veröffentlichung: zuverlässige Datenübertragung oder vollständiger Export/Import mit Oberfläche.
- **Test-APKs** werden mit `tool/release/build_test_apk.sh <Stand>` gebaut und unter `dist/apk/mein-lebensplan_<Version>_<Stand>_<Datum>_<Commit>.apk` mit SHA-256-Prüfsumme abgelegt (nicht versioniert).

**Nicht geprüft (Werkzeuge fehlen):** iOS-Build, Lauf auf einem Android-Gerät, Ende-zu-Ende-Bedingung (Lösung B), iOS-Ausschluss von Sicherungen.
