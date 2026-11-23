# ARCHITECTURE.md — Mein Lebensplan

**Version:** 2.0 (Stand 2026-11-22). Ausrichtung auf Local-first (Free) und eine klar abgegrenzte Plus-Architektur.
**Vorgänger:** Version 1.0, freigegeben am 2026-08-08 (Supabase-zentriert, Konto für alle Nutzer, vollständige KI-Pipeline G1–G9). Was davon gilt, was überholt ist und warum: [`DECISIONS.md`](./DECISIONS.md), ADR-011 bis ADR-017.
**Fachliche Grundlage:** [`MASTER_SPEC.md`](./MASTER_SPEC.md) (Produktlogik) und [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md) (Methodik). Bei Widersprüchen gelten diese Dokumente.

---

## 1. Zweck dieses Dokuments

Dieses Dokument beschreibt die **technische Architektur**: *wie* die Produktanforderungen umgesetzt werden. Es bündelt seit v2.0 auch die technischen Inhalte, die früher in `MASTER_SPEC.md` standen (Datenmodelle, Flutter-Struktur, Backend, KI-API, Context-Pipeline, Code-Qualität, Environment, Testing).

Es beschreibt nicht, *warum* einzelne Entscheidungen getroffen wurden (→ `DECISIONS.md`) und nicht, *was* das Produkt tun soll (→ `MASTER_SPEC.md`).

---

## 2. Grundprinzip: Local-first, zwei Produktstufen

| | **Free** | **Plus** |
|---|---|---|
| Datenhaltung | ausschließlich lokal auf dem Gerät | lokal + Cloud-Synchronisierung |
| Konto | keines | erforderlich |
| Backend | wird **nicht** initialisiert | Supabase (EU) |
| KI | keine | serverseitig über Edge Functions |
| Netzwerk | nicht erforderlich | für Sync und KI erforderlich |
| Laufende Kosten pro Nutzer | keine | Infrastruktur und KI-Nutzung |

Verbindliche Konsequenzen:

1. **Der Free-Startpfad initialisiert kein Backend** (kein `Supabase.initialize()`, kein Laden von `.env`), fordert keine Anmeldung und ruft keine KI auf. So ist es im Code bereits umgesetzt (`lib/main.dart`, `lib/core/router/app_router.dart`).
2. **Das lokale Gerät ist die primäre Datenquelle,** auch in Plus. Die Cloud ist in Plus eine Synchronisierungs- und KI-Kontextquelle, nicht Voraussetzung für die Nutzung.
3. **Free-Funktionen hängen nie von Plus-Infrastruktur ab.** Ein Ausfall von Backend oder KI-Anbieter darf Free nicht beeinträchtigen.
4. **Plus-Code ist modular abgegrenzt** und wird erst nach Anmeldung bzw. Freischaltung aktiv.

---

## 3. System-Überblick

### 3.1 Free

```text
┌──────────────────────────────────────────────────────────┐
│                     FLUTTER CLIENT                        │
│                                                            │
│  UI: Heute · Lebenskompass · Wege · Entwicklung · Profil │
│                     │                                      │
│        State Management: Riverpod                         │
│                     │                                      │
│   Repository Layer (Interfaces)                           │
│                     │                                      │
│   Lokale Implementierungen                                │
│   ├─ lokale Datenhaltung (SQLite + SharedPreferences)     │
│   ├─ redaktionelle Inhalte (in der App gebündelt)         │
│   ├─ Hilfehinweise (fest, offline)                        │
│   └─ lokale Erinnerungen (geplant, optional)              │
└──────────────────────────────────────────────────────────┘
        keine Verbindung zu eigenem Backend oder KI
```

Einzige vorgesehene Ausnahme vom Offline-Betrieb: der vom Nutzer ausgelöste Absprung zu einer externen Kartensuche (geplante Ausbaustufe, `MASTER_SPEC.md` §9a). Dabei verlässt der Nutzer die App; Mein Lebensplan überträgt selbst keine Daten.

### 3.2 Plus (zusätzlich)

```text
 FLUTTER CLIENT (wie Free)
   │
   ├─ Plus-Module: authentication/ · sync/ · ai/ · subscription/
   │      (nur nach Anmeldung / Freischaltung aktiv)
   ▼
┌───────────────┐  ┌──────────────────┐  ┌──────────────┐
│ Supabase Auth │  │ Supabase Postgres │  │  RevenueCat  │
│ (EU)          │  │ (EU, RLS)         │  │  (Stores)    │
└───────────────┘  └──────────────────┘  └──────┬───────┘
                                                 │ Webhook
┌────────────────────────────────────────────────▼───────┐
│            Supabase Edge Functions (EU)                 │
│  Entitlement- und Limit-Prüfung                         │
│  [1] Safety Check (deterministisch, ggf. + Moderation)  │
│  [2] Kontextzusammenstellung (minimal)                  │
│  [3] Antwortgenerierung ── AI Provider Interface ──►    │ ──► KI-Modellanbieter
│  [4] Safety Validation (deterministisch)                │      (austauschbar)
└─────────────────────────────────────────────────────────┘
```

Der Flutter-Client hat **niemals** direkten Zugriff auf den KI-Modellanbieter oder dessen Zugangsdaten.

---

## 4. Technologie-Stack

| Schicht | Technologie | Stufe | Status |
|---|---|---|---|
| Frontend | Flutter (Dart) | Free + Plus | entschieden (ADR-001) |
| State Management | Riverpod | Free + Plus | entschieden (ADR-004) |
| Lokale Datenhaltung | SQLite über `sqlite3` für Reflexionsdaten; `shared_preferences` für bisherige Daten und Einstellungen | Free + Plus | **entschieden** (ADR-018, ADR-019) |
| Lokale Erinnerungen | Paket für lokale Benachrichtigungen | Free + Plus | **offen**, neue Abhängigkeit, Freigabe nötig (ADR-015) |
| Backend/BaaS | Supabase (Region EU/Frankfurt) | nur Plus | entschieden (ADR-002), Geltungsbereich eingeschränkt (ADR-011) |
| Datenbank (Cloud) | PostgreSQL via Supabase, RLS | nur Plus | entschieden (ADR-003) |
| Authentifizierung | Supabase Auth (E-Mail passwortlos, Apple, Google) | nur Plus | entschieden (ADR-009), Geltungsbereich eingeschränkt (ADR-013) |
| KI-Service-Schicht | Supabase Edge Functions | nur Plus | entschieden (ADR-006), Umfang reduziert (ADR-014) |
| KI-Modellanbieter | OpenAI API, austauschbar | nur Plus | entschieden mit Nachprüfpflicht (ADR-005) |
| Server-Push | Firebase Cloud Messaging | – | **zurückgestellt** (ADR-015) |
| Monetarisierung | RevenueCat | nur Plus | entschieden (ADR-008), auf zwei Stufen angepasst (ADR-012) |
| Repository / CI | GitHub, GitHub Actions (später) | – | entschieden (ADR-010) |

---

## 5. Frontend-Architektur (Flutter)

### 5.1 Modulstruktur

Aktueller Stand und Zielstruktur:

```text
lib/
  core/            # Config, Theme, Router, gemeinsame Widgets – keine Feature-Logik
  features/        # ein Modul pro Bereich der App
    onboarding/
    today/
    life_compass/
    paths/
    development/
    profile/
  data/
    models/        # Domänenmodelle, backend-agnostisch
    repositories/  # Interfaces + lokale Implementierungen (+ später Cloud-Implementierungen)
  content/         # (geplant) redaktionelle Inhalte, Hilfehinweise – versioniert, offline
  safety/          # (geplant) deterministische Schutzlogik für Free und Plus
  reminders/       # (geplant) lokale Erinnerungen

  # --- nur Plus, erst nach Anmeldung/Freischaltung aktiv ---
  authentication/  # Supabase-Auth-Flows (existiert bereits, im Free-Pfad nicht erreichbar)
  sync/            # (geplant) Cloud-Synchronisierung
  ai/              # (geplant) Aufruf-Wrapper für Edge Functions, KI-Zustände – keine Modelllogik
  subscription/    # (geplant) RevenueCat-Integration

  main.dart
```

Ein `coach/`-Feature-Modul ist nicht vorgesehen. KI-Zustände werden in die bestehenden Feature-Module eingebettet.

### 5.2 Architekturregeln

- **Repository Pattern** für jeden Datenzugriff (lokal, Supabase, RevenueCat, Benachrichtigungen). UI-Widgets rufen nie direkt einen Speicher oder externen Dienst auf.
- **Keine Business Logic in UI-Widgets.** Sie lebt in Providern/Services.
- **Feature-Module hängen nicht unnötig voneinander ab.** Gemeinsames gehört nach `core/` oder `data/`.
- **Free-Module importieren keine Plus-Module.** Plus-Module dürfen Free-Repositories nutzen, nicht umgekehrt.
- Das `ai/`-Verzeichnis enthält **keine Modelllogik,** sondern nur Aufruf-Wrapper für Edge-Function-Endpunkte und Anzeigezustände.
- Kein separater KI-Screen oder -Tab.

### 5.3 State Management (Riverpod)

- Jedes Feature-Modul hat eigene, gekapselte Provider.
- Provider sind isoliert testbar geschnitten.
- Der lokale Zustand wird vor `runApp()` geladen und über Provider-Overrides bereitgestellt (aktuelles Muster in `main.dart`).
- Asynchrone KI-Antworten (Plus) werden über `AsyncNotifier`-/`StreamProvider`-artige Konstrukte abgebildet.

### 5.4 Free-Startpfad

- Kein Backend-Init, kein `.env`-Laden, kein Auth-Gate.
- Die Route `/sign-in` existiert als Grundlage für Plus, ist im Free-Fluss nicht verlinkt.
- Bestehende Bezeichnung im Code: „Pro“ (`pro_teaser.dart`). Die Produktstufe heißt **Plus** (`MASTER_SPEC.md` §69). Die Umbenennung im Code ist eine spätere Codeänderung.

### 5.5 Code-Qualität

*(aus `MASTER_SPEC.md` §77 v1.0)*

Der Code ist modular, testbar, wartbar, dokumentiert, type-safe, möglichst wenig redundant und erweiterbar. Keine unnötigen Abhängigkeiten, keine unnötige Komplexität. Services kapseln externe Systeme. KI-Aufrufe laufen über klar definierte Interfaces. Kommentare nur, wo eine nicht offensichtliche Entscheidung erklärt werden muss.

---

## 6. Datenhaltung

### 6.1 Free: lokal

- Alle Nutzerdaten liegen **ausschließlich auf dem Gerät.**
- Heute über `SharedPreferencesLocalStateRepository` (Onboarding-Antworten, markierte Wege, Beobachtungen).
- **Reflexionsdaten (seit S3):** SQLite über das Paket `sqlite3` (ADR-018) in `<App-Support>/reflection/reflection.db`, Zugriff ausschließlich über `ReflectionRepository` (`lib/data/repositories/`). Alle Datenbankzugriffe laufen in einem eigenen Isolate (`DatabaseWorker`), Transaktionen für zusammengehörige Änderungen, Schema-Version über `PRAGMA user_version`, Integritätsprüfung beim Öffnen (beschädigte Dateien werden beiseitegelegt, nicht gelöscht).
- **Schutz auf dem Gerät:** In der internen Entwicklungsphase **keine App-Verschlüsselung** (L1); Schutz durch die Verschlüsselung des Betriebssystems. Das eingebundene `sqlite3` ist **nicht verschlüsselt.** Verschlüsselung ist vorbereitet: SQLite3MultipleCiphers über Build-Hooks, Schlüssel über `DatabaseKeyProvider` (getrennt vom Repository), Migration bestehender Daten mit `PRAGMA rekey`. **Verbindliche Entscheidung spätestens vor der ersten öffentlichen Veröffentlichung** (ADR-019, L3).
- **Sicherungen (ADR-019):** Android – Reflexionsdaten nicht in der Cloud-Sicherung (Rückfall C, bis Lösung B auf Geräten nachgewiesen ist), Gerätewechsel erlaubt; iOS – von iCloud- und Computer-Sicherungen ausgeschlossen.
- **Datenverlust und Export:** Export und Import (versioniert, CRC-32-Prüfsumme, vollständig) sind in der Datenschicht vorhanden (`exportAll`/`importAll`); die Oberfläche folgt vor der ersten iOS-Veröffentlichung.
- **Versionierung der lokalen Daten:** Schema-Migrationen müssen bei App-Updates ohne Datenverlust möglich sein.

### 6.2 Plus: Cloud (Supabase)

- **Region: EU (Frankfurt).**
- **Row Level Security** für jede Tabelle mit Nutzerdaten verpflichtend.
- `userId` (Supabase Auth UID) ist Fremdschlüssel für alle Cloud-Datensätze.
- **JSONB** nur dort, wo Struktur bewusst erweiterbar bleiben muss (z. B. Inhalte pro Perspektive). IDs, Status, Zeitstempel und Fremdschlüssel sind reguläre Spalten.
- **Keine vollständige Gesprächshistorie** als dauerhafte Struktur (§8).

### 6.3 Synchronisierung und Stufenwechsel (offen)

Grundsatz: Lokal bleibt primär; Sync ist eine Plus-Funktion. **Offen** (ADR-011):

- Synchronisierungsstrategie und Konfliktauflösung (z. B. Zeitstempel je Eintrag, letzter Schreibzugriff gewinnt, oder feinere Regeln)
- Welche Daten überhaupt synchronisiert werden (Datenminimierung: z. B. nur, was für KI-Kontext und Mehrgerätenutzung nötig ist)
- **Upgrade Free → Plus:** Übernahme lokaler Daten nur nach informierter Zustimmung (`MASTER_SPEC.md` §81)
- **Downgrade / Kündigung:** Was mit Cloud-Daten geschieht (Löschfrist, lokale Kopie bleibt erhalten?)
- Mehrgerätenutzung

### 6.4 Backend-Abstraktion (Exit-Fähigkeit)

- Der Client spricht ausschließlich über die Repository-Schicht mit Speichern und Backend.
- Repository-Interfaces erlauben lokale, Supabase- oder andere Implementierungen, ohne Feature-Code zu ändern.
- Domänenmodelle bleiben backend-agnostisch.

### 6.5 Fachliche Datenmodelle

Die Datenmodelle aus `MASTER_SPEC.md` v1.0 (§40–51) stehen in **Anhang A** (unverändert, als Ausgangsstand). Sie müssen für das Reflexionsmodell und Local-first überarbeitet werden. Bekannter Anpassungsbedarf:

| Modell | Anpassungsbedarf |
|---|---|
| `User` | existiert nur in Plus; Free hat keinen Nutzerdatensatz mit E-Mail |
| `LifeCompass` | Struktur der Ebenen ersetzt durch Einträge pro Lebensbereich × Perspektive; Versionierungsstrategie offen |
| `LifeArea` | zehn Bereiche (`MASTER_SPEC.md` §6.1) statt acht Typen |
| `Insight` | Status vorgeschlagen / bestätigt / verändert / verworfen statt `userConfirmed`; Herkunft (selbst formuliert / Free-Muster / KI) und Grundlage der Verknüpfung |
| `Path` | Ableitung aus dem Reflexionsmodell; Experimente mit optionalem Wenn-dann-Plan und Auswertung |
| `Memory`, `DevelopmentSnapshot`, `Recommendation`, `PersonalizationProfile`, `Conversation` | nur Plus; Umfang im ersten Prototyp reduziert (§7, §8) |
| `NotificationPreferences` | Free: nur lokale, selbst aktivierte Erinnerungen |
| neu: Beobachtung/Experiment | existiert im Code (`Observation`), fehlt in den Modellen von v1.0 |

Die Überarbeitung erfolgt **mit** der Umsetzung des Reflexionsmodells (Phase 2), nicht vorab.

---

## 7. KI-Architektur (nur Plus)

### 7.1 Grundprinzip: Product Logic > AI Provider

Lebenskompass-Logik, Erkenntnisregeln, Schutzregeln und Zugriffsrechte sind **nachvollziehbare Produktlogik** im Code (deterministische Regeln, strukturierte Prompts mit definiertem Input/Output). Sie stecken nicht implizit in einem Prompt. Der Modellanbieter liefert Sprachverständnis und -generierung, nicht die Produktlogik.

### 7.2 AI Provider Interface

```text
interface AIProvider:
  complete(prompt, schema, safety_context) -> StructuredResponse
  moderate(text) -> ModerationResult   // falls vom Anbieter unterstützt
```

- Erste Implementierung: `OpenAIProvider` (ADR-005).
- Anbieterwechsel = neue Implementierung dieses Interfaces, keine Änderung an Pipeline oder Produktlogik.
- API-Schlüssel ausschließlich in Supabase Secrets. Niemals im Client, niemals im Repository.

### 7.3 Pipeline des ersten Plus-Prototyps

Reduziert gegenüber v1.0 (ADR-014):

```text
Anfrage aus einem App-Kontext (z. B. Lebenskompass, Wege)
   │
   ▼
[0] Authentifizierung, Entitlement- und Limit-Prüfung (serverseitig)
   │
   ▼
[1] Safety Check – deterministische Regeln (Signalwörter/Muster) für eine
    Vorklassifikation SAFE … CRISIS; optional zusätzlich Moderation des Anbieters
   │
   ▼
[2] Kontextzusammenstellung – minimal: aktueller App-Kontext, relevanter
    Ausschnitt des Lebenskompasses, vom Nutzer bestätigte Erkenntnisse
   │
   ▼
[3] Antwortgenerierung über das AI Provider Interface – strukturierte Ausgabe,
    Hypothesenformulierung, Methodikregeln (MASTER_SPEC §6, §29, §30)
   │
   ▼
[4] Safety Validation – deterministisch (z. B. keine Diagnosen, keine
    Gewissheitsbehauptungen, Pflichthinweise bei erhöhter Stufe)
   │
   ▼
Antwort an den Client
```

Jeder Schritt ist ein eigenständiges, isoliert testbares Modul.

### 7.4 Spätere Ausbaustufen (nicht im ersten Prototyp)

| v1.0-Modul | Zweck | Status |
|---|---|---|
| G1 JTBD Engine | aktuellen Job erkennen (`currentJTBD`, `confidence`, `reason`) | später, nur bei nachgewiesenem Bedarf |
| G2 Context Engine (erweitert) | Tageszeit, letzte Interaktion etc. | im Prototyp nur minimal in [2] |
| G3 Memory Engine (Retrieval) | relevante Memory abrufen | im Prototyp: nur bestätigte Erkenntnisse |
| G4 Insight Engine | Erkenntnisse vorschlagen | im Prototyp innerhalb von [3], immer als Hypothese |
| G5 Coach Engine / Modi | Antwortstrategie, Modi | im Prototyp innerhalb von [3]; Umfang der Modi offen |
| G6 Recommendation Engine | Empfehlungen | später |
| G7 Personalization Engine | implizite Präferenzen | später |
| G8 Push Engine | Einladungen per Server-Push | zurückgestellt (ADR-015) |
| G9 Safety & Boundaries | Schutz | **im Prototyp verpflichtend** ([1] und [4]) |

### 7.5 Safety: deterministisch verankert

Verbindlich: **Safety darf niemals ausschließlich durch die KI gewährleistet werden.**

- [1] enthält deterministische Regeln, die unabhängig von der Modellantwort greifen.
- [4] prüft die generierte Antwort zusätzlich deterministisch.
- Bei `HIGH_RISK`/`CRISIS` überschreiben deterministische Regeln jede KI-Antwortstrategie: feste, vorab redigierte und fachlich geprüfte Texte mit Verweis auf menschliche/professionelle Hilfe.
- Die Signalwortlisten und festen Texte werden mit qualifizierten Fachpersonen erarbeitet und geprüft (`MASTER_SPEC.md` §39).

### 7.6 Context Budget

*(aus `MASTER_SPEC.md` §57 v1.0)*

Pro Anfrage nur **minimal notwendiger Kontext** („Minimal necessary context“ statt „alles, was wir jemals über den Nutzer wissen“). Kein „alles an den Prompt anhängen“. Das ist zugleich Datenschutz- und Kostenprinzip.

Priorisierung (Zielbild aus v1.0):

1. aktueller Gesprächskontext
2. aktuelle Lebenssituation
3. relevanter Lebenskompass
4. relevante aktive Ziele
5. relevante Insights (bestätigte Erkenntnisse)
6. relevante Memory
7. Personalization
8. historische Informationen nur bei Bedarf

Im ersten Plus-Prototyp werden nur die Stufen 1, 3 und 5 genutzt (§7.3); die übrigen kommen mit den späteren Ausbaustufen (§7.4).

### 7.7 Zugriffskontrolle und Nutzungslimits

- Jeder KI-Aufruf prüft **serverseitig** Authentifizierung und Plus-Berechtigung (`subscriptionTier`, synchronisiert über RevenueCat-Webhook). Der Client-Status allein genügt nicht.
- **Nutzungslimits pro Nutzer** (z. B. Anfragen pro Zeitraum) schützen vor Missbrauch und unkalkulierbaren Kosten. Höhe und Kommunikation an den Nutzer: **offen.**
- Bei Erreichen eines Limits bleibt die gesamte Free-Funktionalität verfügbar.

---

## 8. Memory (nur Plus)

| Ebene | Persistenz | Erster Prototyp |
|---|---|---|
| Conversation Memory | kurzfristig, nur laufende Sitzung | ja, nicht dauerhaft gespeichert |
| Insight Memory | langfristig, nutzerbestätigt | ja: **nur vom Nutzer bestätigte Erkenntnisse** |
| Personal Memory | langfristig, selektiv | später |
| Development Snapshot | periodisch verdichtet | später |

- Typisierung Fakt / Präferenz / Hypothese / Insight als Feld, nicht als Textkonvention. Hypothesen werden nie als Fakten weiterverarbeitet.
- Ob Gesprächszusammenfassungen (`Conversation.summary`) gespeichert werden: **offen.**
- Jeder Memory-Eintrag ist für den Nutzer einsehbar, korrigierbar und löschbar.
- Retention-Fristen: **offen.**

---

## 9. Psychologische Sicherheit und Schutzlogik (Free und Plus)

Fachliche Vorgaben: `MASTER_SPEC.md` §37–39, `PSYCHOLOGICAL_FOUNDATION.md` §6.

| Baustein | Free | Plus |
|---|---|---|
| Hilfehinweise (fest, offline, redaktionell gepflegt, fachlich geprüft) | ✓ jederzeit erreichbar | ✓ |
| Schutz- und Verweisregeln für sensible Inhalte | ✓ in redaktionellen Inhalten | ✓ zusätzlich in KI-Antworten |
| Prüfung von Freitext auf Signalwörter | **offen** (wenn, dann lokal und ohne Übertragung) | ✓ serverseitig in [1] |
| Safety States SAFE … CRISIS | – | ✓ |
| Deterministische Antwortprüfung | – (keine generierten Antworten) | ✓ in [4] |

Technische Anforderungen:

- Hilfehinweise und Schutztexte sind **im App-Paket gebündelt,** damit sie ohne Netz verfügbar sind, und **versioniert,** damit Änderungen nachvollziehbar sind.
- Schutzlogik liegt in einem eigenen Modul (`safety/`), nicht verstreut in Feature-Modulen.
- Schutzlogik ist mit Tests abgedeckt (§14).

---

## 10. Erinnerungen und Push

- **Free:** nur **lokal** geplante, vom Nutzer selbst aktivierte Erinnerungen. Kein Server, kein Konto, standardmäßig aus. Technische Umsetzung über ein Paket für lokale Benachrichtigungen (**neue Abhängigkeit, Freigabe nötig**). Benachrichtigungstexte enthalten keine sensiblen Inhalte.
- **Plus:** Server-Push ist **offen.** Falls entschieden: FCM als Transport (ADR-007), Payloads ohne sensible Inhalte, Device-Token RLS-geschützt.

---

## 11. Monetarisierung (nur Plus)

- RevenueCat abstrahiert App Store und Google Play Billing.
- Abostatus wird per Webhook serverseitig empfangen und in `subscriptionTier` (`free` | `plus`) synchronisiert.
- Plus-Berechtigungen für KI und Sync werden **serverseitig** durchgesetzt.
- **Free-Funktionen werden nie gegated.** Es gibt keine Mengenlimits für Free-Inhalte (`MASTER_SPEC.md` §69).

---

## 12. Datenschutz-, Einwilligungs- und Löschkonzept

| Thema | Free | Plus |
|---|---|---|
| Speicherort | nur Gerät | Gerät + Supabase (EU) |
| Übertragung an Dritte | keine (Ausnahme: vom Nutzer ausgelöster Absprung zu externer Kartensuche, §3.1) | KI-Modellanbieter (nur minimaler Kontext), RevenueCat (Abostatus) |
| Rechtsgrundlage / Einwilligung | – | **ausdrückliche Einwilligung** für Cloud-Speicherung und KI-Verarbeitung, da Art.-9-Daten möglich |
| Einsicht | in der App | in der App |
| Export | ✓ (Format offen) | ✓ inkl. Cloud-Daten |
| Löschen | alles lokal löschen (existiert bereits: „Alle Angaben zurücksetzen“) | Konto und alle Cloud-Daten löschen; Backups gemäß Retention (offen) |
| Widerruf | – | Widerruf der Einwilligung beendet Cloud- und KI-Verarbeitung; Umgang mit vorhandenen Cloud-Daten wie Löschung |

Vor produktivem Plus-Betrieb **offen bzw. zu prüfen:**

- Auftragsverarbeitungsverträge (Supabase, KI-Anbieter, RevenueCat), Datenresidenz, Zero-Data-Retention beim KI-Anbieter, keine Nutzung der Daten für Modelltraining
- Datenschutz-Folgenabschätzung (voraussichtlich erforderlich wegen Art.-9-Daten)
- Retention-Fristen
- Inhalte der Datenschutzinformationen für Free und Plus

---

## 13. Environment und Secrets

*(aus `MASTER_SPEC.md` §78 v1.0)*

- Secrets ausschließlich über Environment Variables / Secret Management.
- Client (Plus): nur öffentliche Konfiguration (`SUPABASE_URL`, `SUPABASE_ANON_KEY`), gebündelt in `EnvConfig`.
- Server: KI-Schlüssel und Webhook-Secrets nur in Supabase Secrets.
- `.env` wird nie committet, `.env.example` wird aktuell gehalten.
- Free benötigt keine Environment-Variablen.

---

## 14. Teststrategie

*(aus `MASTER_SPEC.md` §79 v1.0, aktualisiert)*

Tests für kritische Logik:

- Lebenskompass-Transformationen (Einträge, Status von Erkenntnissen)
- Free-Muster: Verknüpfen nur ausdrücklich angegebener Informationen, Nachvollziehbarkeit der Grundlage
- Leitplanken der Reflexionstiefe
- Schutzlogik: Erreichbarkeit der Hilfehinweise, Verweisregeln
- lokale Persistenz inkl. App-Neustart und Schema-Migration
- Export und Löschung
- Plus: Safety States, deterministische Validierung, Memory-Filterung, Entitlements und Limits, Sync-Konflikte

Zusätzlich Widget-, Integrations- und End-to-End-Tests für neue Screens und Flows. Free-Tests laufen ohne Netzwerk und ohne Backend.

---

## 15. Abhängigkeiten zwischen Komponenten

```text
Flutter ──► Riverpod
        ──► lokale Datenhaltung (Free + Plus)
        ──► lokale Benachrichtigungen (geplant)

nur Plus:
Supabase ──┬─► PostgreSQL (RLS)
           ├─► Auth
           └─► Edge Functions ──► AI Provider Interface ──► KI-Anbieter
RevenueCat ──► Webhook (Edge Function) ──► subscriptionTier
FCM ──► zurückgestellt
GitHub Actions ──► später: Secrets für Signing, Supabase, RevenueCat
```

---

## 16. Exit- und Migrationsstrategien

| Komponente | Exit-Szenario | Vorkehrung |
|---|---|---|
| Lokale Datenhaltung | Wechsel der lokalen Speichertechnologie | Repository-Interfaces; Migration der lokalen Daten beim Update |
| Supabase | anderes BaaS oder eigenes Backend | Repository Pattern; backend-agnostische Domänenmodelle; betrifft nur Plus |
| KI-Anbieter | anderer Anbieter | AI Provider Interface (§7.2) |
| Edge Functions | dedizierter Service | Pipeline in eigenständige Module getrennt (§7.3) |
| Firebase Cloud Messaging (falls eingeführt) | anderer Push-Anbieter | Push gekapselt in einem eigenen Modul und einer eigenen Edge Function; kein FCM-spezifischer Code in Feature-Modulen |
| RevenueCat | Eigenimplementierung | abstraktes Feld `subscriptionTier` |
| Riverpod | anderes State Management | Business Logic in Services/Repositories |

---

## 17. Offene technische Punkte

Details und Status: `DECISIONS.md`, „Bewusst nicht getroffene Entscheidungen“.

- Technologie der strukturierten lokalen Datenhaltung; lokale Verschlüsselung
- Exportformat
- Sync-Strategie, Konfliktauflösung, Upgrade/Downgrade
- Paket für lokale Erinnerungen
- Server-Push in Plus ja/nein
- Lokale Signalwortprüfung in Free ja/nein
- Nutzungslimits (Höhe, Kommunikation)
- Gesprächszusammenfassungen speichern ja/nein; Retention-Fristen
- `LifeCompass`-Versionierung
- E-Mail-Auth-Mechanismus (Magic Link vs. OTP)
- Rechtliche Prüfung KI-Anbieter (DPA, Datenresidenz, Retention)
- Analytics in Free ja/nein; Tooling
- Schwellenkriterium Edge Functions → dedizierter Service
- `pgvector` (Zukunftsoption)
- iOS-Signing in CI
- Technik der Ausbaustufe „Möglichkeiten im Alltag“

---

## 18. Verbindliche Architekturprinzipien

1. **Local-first:** Das Gerät ist die primäre Datenquelle; Free funktioniert vollständig offline, ohne Konto und ohne Backend.
2. **Free hängt nie von Plus-Infrastruktur ab.**
3. **Product Logic > AI Provider.**
4. **KI nur in Plus, nur serverseitig,** ohne Schlüssel im Client.
5. **KI ist kein eigener App-Bereich;** sie ist in bestehende Module eingebettet. Der Coach ist eine Produktfunktion, keine generische Chat-Oberfläche.
6. **JTBD bleibt Kriterium** für jede Funktion.
7. **Keine statischen Persönlichkeitslabels;** Erkenntnisse haben Status und Datum.
8. **„Alles ist möglich“:** Die App eröffnet Möglichkeiten und entscheidet nicht für den Nutzer.
9. **Memory folgt Datenminimierung;** keine unbegrenzte Gesprächshistorie, Verdichtung statt Vollspeicherung. Entwicklungsstände (Plus) als verdichtete Snapshots, nicht als Rohdatenhistorie.
10. **Nutzerkontrolle:** Einsicht, Korrektur, Löschung und Export sind in Free und Plus vorgesehen.
11. **Safety ist niemals allein KI-basiert;** Hilfehinweise sind auch ohne KI und ohne Netz erreichbar.
12. **Backend- und Modellanbieter-Abstraktion.**
13. **Serverseitige Durchsetzung** von Berechtigungen und Limits für Plus.

---

## 19. Verweis-Zuordnung zu Version 1.0

ADR-001 bis ADR-010 und `CLAUDE.md` v1 verweisen auf Abschnittsnummern der Version 1.0:

| v1.0 | v2.0 |
|---|---|
| 2 System-Überblick | 3 |
| 3 Technologie-Stack | 4 |
| 4 Frontend / 4.1 Modulstruktur / 4.2 Regeln / 4.3 State | 5 / 5.1 / 5.2 / 5.3 |
| 5 Backend / 5.1 Auth / 5.2 Datenbank / 5.3 Abstraktion | 6 / 6.2 / 6.2 / 6.4 |
| 6 KI / 6.1 / 6.2 / 6.3 / 6.4 / 6.5 | 7 / 7.1 / 7.2 / 7.3–7.4 / 7.5 / 7.6 |
| 7 Memory | 8 |
| 8 Push | 10 |
| 9 Monetarisierung | 11 |
| 10 Abhängigkeiten | 15 |
| 11 Exit | 16 |
| 12 Offene Punkte | 17 |
| 13 Prinzipien | 18 |

---

## Anhang A – Datenmodelle (Stand v1.0, Überarbeitung ausstehend)

Aus `MASTER_SPEC.md` §40–51 (v1.0) unverändert übernommen. Anpassungsbedarf: §6.5.

### A.1 User (v1.0 §40)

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

### A.2 LifeCompass (v1.0 §41)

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

### A.3 LifeArea (v1.0 §42)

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

Typen v1.0 (überholt, siehe `MASTER_SPEC.md` §6.1): Beruf, Beziehungen, Familie, Finanzen, Gesundheit, Persönlichkeit, Freizeit, Sinn, individuell. Neue Lebensbereiche müssen ohne Architekturänderung hinzugefügt werden können.

### A.4 Goal (v1.0 §43)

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

### A.5 Path (v1.0 §44)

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

### A.6 Insight (v1.0 §45)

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

### A.7 Memory (v1.0 §46)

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

### A.8 DevelopmentSnapshot (v1.0 §47)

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

### A.9 Recommendation (v1.0 §48)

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

### A.10 PersonalizationProfile (v1.0 §49)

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

### A.11 NotificationPreferences (v1.0 §50)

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

### A.12 Conversation (v1.0 §51)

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

Einzelne Nachrichten werden nur kurzfristig verarbeitet. Langfristig wird nur relevanter Kontext verdichtet gespeichert.

---

*Dieses Dokument wird bei Architekturänderungen aktualisiert. Neue oder geänderte Entscheidungen werden in `DECISIONS.md` als neue Einträge protokolliert.*
