# ARCHITECTURE.md — Mein Lebensplan

Status: **Verbindlich für die erste technische Umsetzung** (freigegeben am 2026-08-08)
Fachliche Grundlage: [`MASTER_SPEC.md`](./MASTER_SPEC.md) — bleibt die Source of Truth für alle Produktentscheidungen.
Entscheidungshistorie: siehe [`DECISIONS.md`](./DECISIONS.md).

---

## 1. Zweck dieses Dokuments

Dieses Dokument beschreibt die **technische Architektur** von „Mein Lebensplan" — wie die in `MASTER_SPEC.md` beschriebenen Produktanforderungen technisch umgesetzt werden. Es beschreibt das *Wie*, nicht das *Warum* einzelner Entscheidungen (siehe dazu `DECISIONS.md`) und nicht *was* das Produkt tun soll (siehe dazu `MASTER_SPEC.md`).

---

## 2. System-Überblick

```text
┌─────────────────────────────────────────────────────────────┐
│                      FLUTTER CLIENT                          │
│              (iOS, Android — Web später optional)            │
│                                                                │
│   UI (Screens: Heute, Lebenskompass, Meine Wege,             │
│        Entwicklung, Profil, Coach-Kontext)                   │
│              │                                                │
│   State Management: Riverpod                                 │
│              │                                                │
│   Repository Layer (kapselt jeden externen Zugriff)          │
└──────┬──────────────┬──────────────┬──────────────┬──────────┘
       │              │              │              │
       ▼              ▼              ▼              ▼
┌─────────────┐ ┌───────────┐ ┌────────────┐ ┌──────────────┐
│  Supabase   │ │ Supabase  │ │  Firebase  │ │  RevenueCat  │
│  Auth       │ │ Postgres  │ │  Cloud     │ │  (Store-     │
│  (E-Mail,   │ │ (+ RLS)   │ │  Messaging │ │  Abstraktion)│
│  Apple,     │ │           │ │            │ │              │
│  Google)    │ │           │ │            │ │              │
└─────────────┘ └───────────┘ └────────────┘ └──────┬───────┘
                                                       │
                      ┌────────────────────────────────┘
                      ▼
              ┌───────────────┐        ┌─────────────────┐
              │  App Store /  │        │   Google Play    │
              │  Play Store   │        │                   │
              └───────────────┘        └─────────────────┘

       ┌───────────────────────────────────────────┐
       │        Supabase Edge Functions             │
       │        (AI-Service-Schicht)                 │
       │                                              │
       │  G9 Safety Check (deterministisch + KI)     │
       │  G2 Context Engine                          │
       │  G3 Memory Engine (Retrieval)                │
       │  Life Compass Context Assembly              │
       │  G1 JTBD Engine                             │
       │  G7 Personalization Engine                  │
       │  G5 Coach Engine / G6 Recommendation Engine │
       │  Response Generation                         │
       │  G9 Safety Validation (deterministisch)     │
       │              │                                │
       │              ▼                                │
       │   AI Provider Interface (providerunabhängig) │
       └──────────────┬──────────────────────────────┘
                       │
                       ▼
              ┌─────────────────┐
              │   OpenAI API     │   ← austauschbar, siehe Abschnitt 6.2
              └─────────────────┘
```

Der Flutter-Client hat **niemals** direkten Zugriff auf den KI-Modellanbieter oder dessen Zugangsdaten. Jede KI-Interaktion läuft über Supabase Edge Functions (siehe Abschnitt 6).

---

## 3. Technologie-Stack (Zusammenfassung)

| Schicht | Technologie | Zweck |
|---|---|---|
| Frontend | Flutter (Dart) | iOS- und Android-App aus einer Codebasis |
| State Management | Riverpod | Reaktiver, testbarer App-Zustand |
| Backend/BaaS | Supabase (Region: EU/Frankfurt) | Auth, Datenbank, Edge Functions |
| Datenbank | PostgreSQL (via Supabase) | Persistenz aller Datenmodelle |
| AI-Service-Schicht | Supabase Edge Functions | Modulare KI-Pipeline, kapselt Modellzugriff |
| KI-Modellanbieter | OpenAI API | Erster Modellanbieter, austauschbar |
| Push Notifications | Firebase Cloud Messaging | Plattformübergreifender Push-Transport |
| Monetarisierung | RevenueCat | Abstraktion über App Store / Play Store Subscriptions |
| Authentifizierung | Supabase Auth (E-Mail passwordless, Apple, Google) | Nutzerkonten |
| Repository / CI | GitHub, GitHub Actions (später) | Versionierung, Analyse, Tests, Builds |

---

## 4. Frontend-Architektur (Flutter)

### 4.1 Modulstruktur

Basierend auf der in `MASTER_SPEC.md` (Abschnitt 53) empfohlenen Struktur:

```text
lib/
  core/            # Config, Constants, Errors, Theme, Utils — keine Feature-Logik
  features/        # Ein Modul pro Screen-Bereich, siehe unten
    onboarding/
    today/
    life_compass/
    paths/
    development/
    profile/
    coach/
  data/            # Models, Repositories, Services — Zugriff auf Supabase etc.
  ai/              # Client-seitige AI-Zustände/-Aufrufe (ruft NUR Edge Functions auf)
    context/
    memory/
    insights/
    coach/
    recommendations/
    personalization/
    safety/
  notifications/   # FCM-Integration
  authentication/  # Supabase-Auth-Flows
  subscription/    # RevenueCat-Integration
  main.dart
```

### 4.2 Architekturregeln

- **Repository Pattern** für jeden Datenzugriff (Supabase, RevenueCat, FCM) — UI-Widgets rufen niemals direkt einen externen Service auf.
- **Business Logic gehört nicht in UI-Widgets.** Sie lebt in Providern/Services innerhalb von `data/` bzw. `features/*/logic/`.
- **Feature-Module dürfen nicht unnötig voneinander abhängen** (Vorgabe aus `MASTER_SPEC.md`, Abschnitt 53). Gemeinsame Funktionalität wandert nach `core/` oder `data/`.
- Das `ai/`-Verzeichnis im Client enthält **keine Modell-Logik**, sondern nur: Zustände für laufende Coach-Gespräche, Aufruf-Wrapper für Edge-Function-Endpunkte, Anzeige-Logik für Empfehlungen/Insights. Die eigentliche KI-Pipeline lebt serverseitig (Abschnitt 6).
- Kein separater „KI"-Screen/Tab. KI-Zustände (Coach, Empfehlungen, Insights) werden kontextuell in `today/`, `life_compass/`, `paths/`, `development/` eingebettet.

### 4.3 State Management (Riverpod)

- Jedes Feature-Modul hat eigene, gekapselte Provider.
- Asynchrone/gestreamte KI-Antworten werden über `AsyncNotifier`/`StreamProvider`-artige Konstrukte abgebildet, damit UI reaktiv bleibt, ohne dass KI als eigener UI-Bereich sichtbar wird.
- Provider werden so geschnitten, dass sie isoliert testbar sind (Vorgabe: testbarer Code, `MASTER_SPEC.md` Abschnitt 77/79).

---

## 5. Backend-Architektur (Supabase)

### 5.1 Auth

- Supabase Auth als zentraler Identitätsanbieter.
- Unterstützte Verfahren: E-Mail (passwordless — genaue Mechanik noch offen, siehe `DECISIONS.md` ADR-009), Sign in with Apple, Google OAuth.
- `userId` (Supabase Auth UID) ist der durchgängige Fremdschlüssel für alle Datenmodelle aus `MASTER_SPEC.md` Abschnitt 40–51.

### 5.2 Datenbank (PostgreSQL)

- **Region: EU (Frankfurt)** — verbindlich für DSGVO-Konformität.
- **Row Level Security (RLS)** ist für alle nutzerbezogenen Tabellen verpflichtend aktiv: Ein Nutzer kann ausschließlich seine eigenen Zeilen lesen/schreiben. Keine Tabelle mit personenbezogenen Daten ohne RLS-Policy.
- **JSONB** wird gezielt für Felder eingesetzt, die laut Spec erweiterbar bleiben müssen, ohne Schema-Migration zu erfordern (z. B. `LifeCompass.values`, `.needs`, `.wishes`, `.lifeAreas` — vgl. `MASTER_SPEC.md` Abschnitt 41/70). Für Felder mit fester, abfragekritischer Struktur (IDs, Status, Timestamps, Foreign Keys) werden reguläre Spalten verwendet.
- **Versionierung von `LifeCompass`:** Das `version`-Feld aus Abschnitt 41 erfordert eine konkrete Strategie (einfache Versionsnummer mit Historientabelle vs. Event-Sourcing). Dies ist noch **nicht final entschieden** (siehe `DECISIONS.md`, offene Punkte).
- **Keine vollständige Gesprächshistorie als dauerhafte Struktur.** `Conversation` speichert laut Datenmodell nur `summary`, nicht den vollständigen Nachrichtenverlauf. Einzelne Nachrichten werden nur kurzfristig für die laufende Session verarbeitet (vgl. Abschnitt 51/57 der Spec).

### 5.3 Backend-Abstraktion (Exit-Fähigkeit)

Damit ein späterer Wechsel von Supabase möglich bleibt (Vorgabe `MASTER_SPEC.md` Abschnitt 54):

- Der Flutter-Client spricht **ausschließlich über die Repository-Schicht** (`data/repositories/`) mit Supabase — nie direkt aus UI oder Feature-Logik.
- Repository-Interfaces sind so geschnitten, dass eine alternative Implementierung (anderes BaaS oder eigenes Backend) dieselben Interfaces bedienen könnte, ohne Feature-Code zu ändern.
- Supabase-spezifische Konzepte (RLS-Policies, Edge-Function-Aufrufe) werden nicht in die Domänenmodelle „durchgereicht" — Domänenmodelle bleiben Supabase-agnostisch.

---

## 6. KI-Architektur

### 6.1 Grundprinzip: Product Logic > AI Provider

Die Lebenskompass-Logik, die JTBD-Klassifikation, die Personalisierungsregeln und die Safety-Regeln sind **Produkt-/Business-Logik**, die als Code (Datenbankabfragen, deterministische Regeln, strukturierte Prompts mit klar definiertem Input/Output-Schema) modelliert wird — **nicht** implizites Verhalten, das allein im LLM-Prompt „versteckt" ist. Der Modellanbieter liefert Sprachverständnis und -generierung; er ersetzt nicht die Produktlogik.

### 6.2 AI Provider Interface (providerunabhängig)

Die Edge Functions rufen Modelle ausschließlich über eine interne Abstraktion auf, nie direkt über einen anbieterspezifischen SDK-Aufruf verstreut im Code:

```text
interface AIProvider:
  complete(prompt, schema, safety_context) -> StructuredResponse
  moderate(text) -> ModerationResult   // falls vom Provider unterstützt
```

- `OpenAIProvider` ist die erste, einzige aktive Implementierung.
- Ein Wechsel des Modellanbieters bedeutet: neue Implementierung dieses Interfaces, **keine** Änderung an G1–G9-Modulen, Coach-Logik oder Produktlogik.
- API Keys/Secrets liegen ausschließlich in Supabase Secrets (Edge-Function-Umgebungsvariablen), niemals im Client, niemals im Repository.

### 6.3 Modulare AI-Pipeline (G1–G9)

Entsprechend `MASTER_SPEC.md` Abschnitt 23–39 und der Context-Pipeline aus Abschnitt 56, umgesetzt als **getrennte, klar geschnittene Module** innerhalb der Edge-Function-Schicht (keine monolithische Function):

```text
User Input
   │
   ▼
[1] Safety Check (deterministisch: Keyword-/Pattern-Regeln + KI-gestützte Klassifikation)
   │
   ▼
[2] Context Engine (G2) — Tageszeit, aktiver Lebensbereich, letzte Interaktion
   │
   ▼
[3] Memory Retrieval (G3) — nur relevante Memory, nicht „alles"
   │
   ▼
[4] Life Compass Context Assembly — relevante Ebenen des Lebenskompasses
   │
   ▼
[5] JTBD Engine (G1) — currentJTBD, confidence, reason
   │
   ▼
[6] Personalization Engine (G7) — WHAT/HOW/WHEN, explizite vor impliziten Präferenzen
   │
   ▼
[7] Coach Engine (G5) / Recommendation Engine (G6) — Modusauswahl, Antwortstrategie
   │
   ▼
[8] Response Generation — AI Provider Interface (6.2)
   │
   ▼
[9] Safety Validation (deterministisch, zusätzlich zur KI-Antwort geprüft)
   │
   ▼
Response an Client
```

Jeder nummerierte Schritt ist ein eigenständiges, isoliert testbares Modul. Diese Trennung ist Voraussetzung dafür, dass:

- einzelne Module unabhängig weiterentwickelt werden können,
- eine spätere Migration auf einen dedizierten AI-Service (weg von Edge Functions) modulweise statt als „großer Umzug" erfolgen kann,
- Safety nicht von der Qualität einer einzelnen LLM-Antwort abhängt (siehe 6.4).

### 6.4 Safety: deterministisch verankert, nicht allein KI-basiert

Verbindliches Prinzip aus der Freigabe: **Safety darf niemals ausschließlich durch die KI gewährleistet werden.**

Umsetzung:

- Schritt [1] (Safety Check) enthält deterministische Regeln (z. B. Keyword-/Pattern-Listen für Krisenindikatoren), die unabhängig von der LLM-Antwort greifen und die Safety-Stufe (`SAFE`/`CAUTION`/`SENSITIVE`/`HIGH_RISK`/`CRISIS`, vgl. Abschnitt 39) mindestens grob vorklassifizieren.
- Schritt [9] (Safety Validation) prüft die generierte Antwort **zusätzlich** deterministisch (z. B. Blockieren bestimmter Aussagetypen wie Diagnosen, unbegründete Gewissheitsbehauptungen) und nicht nur durch erneutes Modell-Prompting.
- Bei `HIGH_RISK`/`CRISIS` überschreiben deterministische Regeln jede von der KI vorgeschlagene Antwortstrategie (Eskalation auf feste, vorab redigierte Antworttexte mit Verweis auf professionelle/menschliche Hilfe ist zulässig und im Zweifel vorzuziehen).

### 6.5 Context Budget

Gemäß `MASTER_SPEC.md` Abschnitt 57 wird pro Anfrage nur der **minimal notwendige Kontext** zusammengestellt (Priorisierung: aktueller Gesprächskontext → aktuelle Lebenssituation → relevanter Lebenskompass → relevante aktive Ziele → relevante Insights → relevante Memory → Personalization → historische Informationen nur bei Bedarf). Dies ist sowohl ein Datenschutz- als auch ein Kostenprinzip und wird in Schritt [3]/[4] der Pipeline technisch durchgesetzt (kein „alles an den Prompt anhängen").

---

## 7. Memory-Architektur

Entsprechend `MASTER_SPEC.md` Abschnitt 26–28 werden vier Memory-Ebenen unterschieden und **unterschiedlich behandelt**:

| Ebene | Persistenz | Beispiel |
|---|---|---|
| Conversation Memory | Kurzfristig, nicht dauerhaft | Laufender Gesprächskontext einer Session |
| Personal Memory | Langfristig, selektiv | „Nutzer arbeitet aktuell in Bereich X" |
| Insight Memory | Langfristig, nutzerbestätigbar | „Es scheint, dass..." (Hypothese → ggf. Insight) |
| Development Snapshot | Periodisch verdichtet | Jährlicher/phasenbezogener Entwicklungsstand |

Zusätzlich unterscheidet die Memory Engine zwischen **Fakt**, **Präferenz**, **Hypothese** und **Insight** (Abschnitt 28) — diese Unterscheidung wird als Feld/Typisierung im `Memory`-Datenmodell abgebildet, nicht nur als Textkonvention. Hypothesen werden nie als Fakten weiterverarbeitet oder ausgegeben.

**Datenminimierung:** Es wird nicht „alles gespeichert, was gesagt wurde". Einzelne Gesprächsdetails werden nach Verdichtung in Insights/Snapshots nicht unbegrenzt vorgehalten (Abschnitt 27/81).

---

## 8. Push-Architektur (Firebase Cloud Messaging)

- FCM ist reiner **Transport-Layer**. Inhalt/Timing/Ob-überhaupt-gesendet-wird entscheidet ausschließlich die Push Engine (G8) serverseitig (Edge Function).
- Push-Payloads enthalten **keine sensiblen personenbezogenen Inhalte** im Klartext (kein „Du hast Angst vor X"). Payloads sind generische Einladungstexte; Detailinhalte werden erst nach Öffnen der App aus dem Backend geladen.
- Device-Token wird mit `userId` verknüpft und in Supabase gespeichert (RLS-geschützt).

---

## 9. Monetarisierungs-Architektur (RevenueCat)

- RevenueCat abstrahiert App Store und Google Play Billing.
- Subscription-Status wird über RevenueCat-Webhooks serverseitig (Edge Function) empfangen und in `User.subscriptionTier` (Supabase/Postgres) synchronisiert — der Client verlässt sich nicht allein auf den lokalen RevenueCat-SDK-Zustand für sicherheitsrelevante Feature-Gates.
- Free/Plus/Premium-Gating wird serverseitig durchgesetzt, wo es um KI-Nutzungsumfang geht (z. B. Tiefe der Coach-Begleitung), nicht nur clientseitig versteckt.

---

## 10. Abhängigkeiten zwischen Architekturkomponenten

```text
Flutter ──────────────► Riverpod (State Management, App-weit)

Supabase (BaaS) ───┬──► PostgreSQL (Datenbank)
                    ├──► Edge Functions (AI-Service-Schicht)
                    └──► Supabase Auth (E-Mail/Apple/Google)

OpenAI API ─────────────► wird ausschließlich über AI Provider Interface
                           von Edge Functions aufgerufen (6.2)

RevenueCat ─────────────► Webhook in Edge Function/Backend-Endpunkt,
                           synchronisiert User.subscriptionTier in Postgres

FCM ────────────────────► Device-Token verknüpft mit userId (Supabase Auth),
                           gespeichert in Postgres

GitHub Actions ─────────► späterer Zugriff auf Signing-Zertifikate (App Store/
                           Play Store) und Supabase-/RevenueCat-Konfiguration
                           für Deploy-Pipelines
```

---

## 11. Exit- und Migrationsstrategien

| Komponente | Exit-Szenario | Vorkehrung in dieser Architektur |
|---|---|---|
| Supabase (BaaS) | Wechsel zu anderem BaaS oder eigenem Backend | Repository Pattern kapselt jeden Supabase-Zugriff; Domänenmodelle sind Supabase-agnostisch; Open-Source-Kern erlaubt theoretisch Self-Hosting als Zwischenschritt |
| OpenAI (KI-Anbieter) | Wechsel zu anderem Modellanbieter | AI Provider Interface (6.2); G1–G9-Module rufen nie einen Anbieter-SDK direkt auf |
| Supabase Edge Functions (AI-Service) | Migration auf dedizierten Backend-Service | Pipeline ist in Schritt [1]–[9] modularisiert (6.3); jedes Modul einzeln portierbar |
| Firebase Cloud Messaging | Wechsel zu anderem Push-Anbieter | Push-Aufruf gekapselt im `notifications/`-Modul und in einer eigenen Edge Function; kein FCM-spezifischer Code in Feature-Modulen |
| RevenueCat | Eigenimplementierung gegen Store-APIs | Subscription-Status wird als abstraktes `subscriptionTier`-Feld modelliert; Client-Feature-Gates fragen nur dieses Feld ab, nie RevenueCat-spezifische Objekte direkt |
| Riverpod | Wechsel State-Management (unwahrscheinlich, aber der Vollständigkeit halber) | Business Logic liegt in Services/Repositories, nicht in Riverpod-spezifischen Konstrukten — reduziert Kopplung |

---

## 12. Offene technische Punkte (nicht blockierend für Phase 1)

Diese Punkte sind bewusst noch nicht entschieden. Details und Status siehe `DECISIONS.md`, Abschnitt „Bewusst nicht getroffene Entscheidungen":

- Konkrete `LifeCompass`-Versionierungsstrategie (Historientabelle vs. Event-Sourcing)
- Konkreter passwordloser E-Mail-Auth-Mechanismus (Magic Link vs. OTP) inkl. Recovery-Flow
- Genaues Schwellenkriterium, wann Edge Functions an Grenzen stoßen und auf dediziertes Backend migriert werden sollte
- Retention-Fristen für Memory-/Insight-/Conversation-Daten (konkrete Zeiträume)
- Konkrete rechtliche Prüfung des OpenAI-DPA/Datenresidenz vor Produktivbetrieb
- Monitoring-/Error-Tracking-/Analytics-Tooling (Analytics-Prinzipien sind in `MASTER_SPEC.md` Abschnitt 82 vorgegeben, Tool-Wahl offen)
- iOS-Signing-Strategie innerhalb GitHub Actions (Runner-Kosten/-Dauer)
- Einsatz von `pgvector` für Memory-/Insight-Retrieval (Zeitpunkt, nicht Grundsatzentscheidung)

---

## 13. Verbindliche Architekturprinzipien

Diese Prinzipien gelten für jede spätere Implementierungsentscheidung, unabhängig von der jeweiligen Phase:

1. **Product Logic > AI Provider** — die Lebenskompass-, JTBD-, Personalisierungs- und Safety-Logik ist nachvollziehbare Produkt-/Business-Logik, nicht implizites Prompt-Verhalten.
2. **KI ist Infrastruktur, kein eigener sichtbarer App-Bereich.**
3. **Der Coach ist eine Produktfunktion**, keine generische Chat-Oberfläche.
4. **JTBD bleibt das Kriterium** für jede Funktion — keine Funktion ohne definierten JTBD-Bezug.
5. **Keine statischen Persönlichkeitslabels** — Personalisierung erfolgt situativ, mit Confidence/LastObserved/Expiration.
6. **„Alles ist möglich"** bleibt zentrales Grundprinzip — die App eröffnet Möglichkeiten, entscheidet nicht für den Nutzer.
7. **Memory folgt Datenminimierung** — nicht alles speichern, das Wesentliche bewahren.
8. **Keine unbegrenzte Gesprächshistorie** als persönliches Gedächtnis — Verdichtung statt Vollspeicherung.
9. **Entwicklungsstände als verdichtete Snapshots**, nicht als Rohdatenhistorie.
10. **Nutzerkontrolle über persönliche Daten** ist Architekturprinzip (Einsicht, Korrektur, Löschung, Export technisch vorzusehen).
11. **Safety ist niemals allein KI-basiert** — deterministische Regeln zusätzlich zur KI-Antwort verankert (siehe 6.4).
12. **Backend- und Modellanbieter-Abstraktion** — beide müssen austauschbar bleiben, ohne Produkt-/Coach-Logik neu zu schreiben.

---

*Dieses Dokument wird bei größeren Architekturänderungen aktualisiert (vgl. `MASTER_SPEC.md`, Regel 14: „Vor größeren Änderungen die Auswirkungen auf bestehende Module prüfen")."*
