# DECISIONS.md — Architecture Decision Log

Dieses Dokument protokolliert die verbindlichen technischen Entscheidungen für „Mein Lebensplan", ihre Begründung, geprüfte Alternativen, Abhängigkeiten und Exit-Strategien. Es ergänzt [`ARCHITECTURE.md`](./ARCHITECTURE.md) (das *Wie* der Umsetzung) um das *Warum* und *Wovon abhängig*.

Fachliche Grundlage bleibt [`MASTER_SPEC.md`](./MASTER_SPEC.md).

**Freigabedatum aller Entscheidungen unten:** 2026-08-08
**Format:** Jede Entscheidung folgt dem Muster Kontext → Entscheidung → Begründung → Verworfene Alternativen → Abhängigkeiten → Exit-Strategie → Offene Punkte.

---

## ADR-001: Frontend-Framework — Flutter

**Status:** Entschieden (durch `MASTER_SPEC.md` Abschnitt 52 bereits fachlich vorgegeben)

**Kontext:** Die App muss auf iOS und Android verfügbar sein, später optional Web.

**Entscheidung:** Flutter (Dart) als alleiniges Frontend-Framework.

**Begründung:** Eine Codebasis für beide Zielplattformen; explizite Vorgabe der Spec; Web-Unterstützung später ohne Frameworkwechsel möglich.

**Verworfene Alternativen:** Keine geprüft — durch Spec ausgeschlossen (React Native, native getrennte Apps).

**Abhängigkeiten:** Bestimmt die Wahl des State-Management-Ansatzes (ADR-004).

**Exit-Strategie:** Nicht vorgesehen; grundlegender Wechsel des Frontend-Frameworks wäre ein Produkt-Neuaufbau, kein Migrationsszenario.

**Offene Punkte:** Keine.

---

## ADR-002: Backend/BaaS — Supabase

**Status:** Entschieden

**Kontext:** Backend wird benötigt für Nutzerkonten, Auth, Datenpersistenz, sichere API-Kommunikation, KI-Aufrufe, Push, Subscription-Status, Memory, Entwicklungsstände (`MASTER_SPEC.md` Abschnitt 54).

**Entscheidung:** Supabase als Backend-as-a-Service für die erste Produktversion. Zielregion: **EU / Frankfurt**.

**Begründung:** Auth, Postgres-Datenbank, Edge Functions und Storage aus einer Hand; Row Level Security passt strukturell zum Architekturprinzip „Nutzerkontrolle"; Open-Source-Kern reduziert Lock-in-Risiko gegenüber rein proprietären BaaS-Lösungen; deckt sich mit der ausdrücklichen Nennung als Beispiel in `MASTER_SPEC.md` Abschnitt 54.

**Verworfene Alternativen:**
- *Firebase* — verworfen, da NoSQL/Firestore strukturell schlechter zu den stark relationalen Datenmodellen (Abschnitt 40–51) passt.
- *Eigenes Backend* (Node/NestJS oder Python/FastAPI + Postgres) — verworfen für Phase 1, da höherer Betriebsaufwand ohne klaren Zusatznutzen gegenüber der Spec-Regel „einfachste robuste Lösung" (Abschnitt 0, Regel 2).

**Abhängigkeiten:** Bestimmt Datenbank (ADR-003) und AI-Service-Schicht (ADR-006) direkt; beeinflusst technische Umsetzung von Auth (ADR-009).

**Exit-Strategie:** Repository Pattern kapselt jeden Supabase-Zugriff im Flutter-Client (siehe `ARCHITECTURE.md` 5.3); Domänenmodelle bleiben Supabase-agnostisch; Self-Hosting des Open-Source-Kerns als Zwischenschritt möglich, bevor ein vollständiger Anbieterwechsel nötig würde.

**Offene Punkte:**
- Datenschutzrechtliche/vertragliche Prüfung (AVV, Standardvertragsklauseln) **vor produktivem Betrieb** separat durchzuführen — ausdrücklich noch nicht abgeschlossen.
- Konkrete RLS-Policy-Struktur pro Tabelle ist Teil der Implementierung, nicht dieser Entscheidung.

---

## ADR-003: Datenbank — PostgreSQL über Supabase

**Status:** Entschieden (direkte Konsequenz aus ADR-002)

**Kontext:** Die Datenmodelle aus `MASTER_SPEC.md` Abschnitt 40–51 sind durchgängig relational verknüpft (`userId`, `lifeAreaId`, `relatedGoal` etc.).

**Entscheidung:** PostgreSQL als alleinige Datenbank, mit:
- **RLS konsequent** für alle nutzerbezogenen Tabellen,
- **JSONB nur dort**, wo Struktur bewusst erweiterbar bleiben muss (z. B. `LifeCompass`-Unterfelder),
- **`LifeCompass` versionierbar**,
- **keine vollständige Gesprächshistorie** als dauerhafte Memory-Struktur.

**Begründung:** Relationale Integrität für stark verknüpfte Entitäten; RLS erfüllt „Nutzerkontrolle als Architekturprinzip" technisch; JSONB ermöglicht Erweiterbarkeit ohne Schema-Migration (Abschnitt 42/70 verlangen das ausdrücklich); `pgvector`-Erweiterbarkeit als Zukunftsoption für Memory-/Insight-Retrieval.

**Verworfene Alternativen:** MongoDB/Firestore (NoSQL) — verworfen, siehe ADR-002.

**Abhängigkeiten:** Abhängig von ADR-002. Beeinflusst Schema-Design für alle Datenmodelle und die Memory-Architektur (`ARCHITECTURE.md` Abschnitt 7).

**Exit-Strategie:** Standard-SQL-Dump/-Restore ermöglicht Migration auf jede andere Postgres-kompatible Umgebung, unabhängig vom BaaS-Anbieter.

**Offene Punkte:**
- Konkrete Versionierungsstrategie für `LifeCompass.version` (einfache Versionsnummer + Historientabelle vs. Event-Sourcing) — **bewusst noch nicht entschieden**, wird bei Implementierung des Lebenskompass-Datenmodells (Phase 4) final festgelegt.
- Konkrete Abgrenzung, welche Felder JSONB vs. reguläre Spalten werden — Teil der Implementierung.

---

## ADR-004: State Management — Riverpod

**Status:** Entschieden

**Kontext:** Nicht durch `MASTER_SPEC.md` vorgegeben, aber notwendig für eine testbare, modulare Flutter-Architektur (Spec-Regel: „Keine Business Logic direkt in UI Widgets", Abschnitt 77).

**Entscheidung:** Riverpod als alleiniges State-Management.

**Begründung:** Compile-safe, gut testbar, klare Trennung von UI und Logik, passt zur modularen `features/`/`ai/`-Struktur, gut geeignet für reaktive/asynchrone KI-Zustände ohne dass KI als eigener UI-Bereich erscheint.

**Verworfene Alternativen:**
- *Bloc/Cubit* — verworfen: mehr Boilerplate für den hier benötigten Umfang, kein klarer Zusatznutzen gegenüber Riverpod für dieses Projekt.
- *Provider* (Vorgänger von Riverpod) — verworfen: weniger robust, wird vom Ökosystem zunehmend durch Riverpod abgelöst.
- *GetX* — verworfen: schlechtere Testbarkeit widerspricht Spec-Anforderung „testbarer Code" (Abschnitt 77).

**Abhängigkeiten:** Abhängig von ADR-001 (Flutter). Prägt die gesamte Client-Architektur — schwer nachträglich zu wechseln.

**Exit-Strategie:** Business Logic liegt bewusst in Services/Repositories statt in Riverpod-spezifischen Konstrukten, um die Kopplung an das State-Management-Framework gering zu halten. Ein späterer Wechsel bliebe dennoch aufwändig; daher früh und bewusst fixiert.

**Offene Punkte:** Keine grundsätzlichen; Codegen- vs. manuelle Provider-Schreibweise ist Implementierungsdetail.

---

## ADR-005: KI-Modellanbieter — OpenAI API

**Status:** Entschieden, mit expliziter Nachprüfpflicht vor Produktivbetrieb

**Kontext:** `MASTER_SPEC.md` Abschnitt 55 macht keine Anbietervorgabe, verlangt aber: serverseitiger Aufruf, keine Keys im Client, KI tritt nicht als „ChatGPT" auf, sondern als „Coach".

**Entscheidung:** OpenAI API als erster Modellanbieter. Die AI-Service-Schicht wird providerunabhängig abstrahiert (siehe ADR-006 und `ARCHITECTURE.md` 6.2). Datenschutz, Datenresidenz und Retention werden entsprechend der verfügbaren OpenAI-API-Optionen konfiguriert und **vor produktivem Einsatz nochmals rechtlich geprüft**.

**Begründung:** Ausgereifte API mit gutem strukturiertem Output (nützlich für G1–G9 als strukturierte Engine-Ergebnisse mit `confidence`/`reason`), vorhandene Moderation-API als Baustein für G9.

**Verworfene Alternativen:**
- *Anthropic Claude API* — nicht verworfen im Sinne von „ungeeignet", sondern zurückgestellt: gilt in der Einschätzung als potenziell sicherheits-/nuancenbewusster für sensible Coaching-Kontexte, wurde aber für die erste Version nicht gewählt. Bleibt relevante Option bei Bedarf für einen Anbieterwechsel oder Multi-Provider-Ansatz.
- *Google Gemini* — nicht vertieft geprüft, keine Ausschlussgründe bekannt, aber nicht gewählt.
- *Multi-Provider von Anfang an* (unterschiedliche Modelle je Aufgabe) — verworfen für Phase 1 als unnötige Komplexität vor MVP; die Interface-Abstraktion (ADR-006) macht das jederzeit nachrüstbar.

**Abhängigkeiten:** Wird ausschließlich über das AI Provider Interface aus ADR-006 aufgerufen. Beeinflusst maßgeblich die Qualität der in der Spec geforderten vorsichtigen Hypothesenformulierung (Abschnitt 28/29) und Safety-Erkennung (Abschnitt 39) — bei Qualitätsproblemen ist ein Anbieterwechsel ohne Produktlogik-Änderung vorgesehen.

**Exit-Strategie:** Vollständig gekapselt hinter `AIProvider`-Interface (`ARCHITECTURE.md` 6.2). Anbieterwechsel = neue Interface-Implementierung, keine Änderung an G1–G9-Modulen oder Coach-/Produktlogik.

**Offene Punkte:**
- **Rechtliche Prüfung von DPA/Standardvertragsklauseln, Datenresidenz und Retention-Optionen vor Produktivbetrieb** — ausdrücklich noch offen, nicht Teil dieser technischen Entscheidung.
- Konkrete Modellauswahl innerhalb der OpenAI-Produktpalette (z. B. für Klassifikationsaufgaben vs. Coach-Dialog) ist Implementierungsdetail, nicht Architekturentscheidung.
- Zero-Data-Retention-Konfiguration ja/nein — Teil der rechtlichen Prüfung.

---

## ADR-006: AI-Service-Schicht — Supabase Edge Functions

**Status:** Entschieden

**Kontext:** `MASTER_SPEC.md` Abschnitt 55/56 verlangt: Client → Backend → AI Service → Model Provider, mit mehrstufiger Context-Pipeline (Safety Check → Context → Memory Retrieval → Life Compass Context → JTBD → Personalization → Response Generation → Safety Validation).

**Entscheidung:** Supabase Edge Functions als AI-Service-Schicht, **modular aufgebaut** — keine monolithische Function. Safety, Context Assembly, Memory Retrieval, Life Compass Context, JTBD, Personalization, Response Generation und Safety Validation sind klar getrennte Module/Services.

**Begründung:** Keine zusätzliche Backend-Infrastruktur neben Supabase nötig; Secrets bleiben serverseitig; gute Integration mit Auth/RLS-Kontext; ausreichend für MVP-Volumen; entspricht Spec-Regel „einfachste robuste Lösung".

**Verworfene Alternativen:**
- *Eigener dedizierter Backend-Service* (Node/NestJS, Python/FastAPI) — für Phase 1 verworfen: höherer Betriebsaufwand, kein klarer Vorteil bei MVP-Last; bleibt spätere Migrationsoption, falls Edge-Function-Laufzeitlimits zum Problem werden.

**Abhängigkeiten:** Abhängig von ADR-002 (Supabase). Ruft ADR-005 (OpenAI) über das Provider-Interface auf. Empfängt RevenueCat-Webhooks (ADR-008).

**Exit-Strategie:** Pipeline ist von Beginn an in nummerierte, eigenständige Module getrennt (`ARCHITECTURE.md` 6.3) — Migration auf dediziertes Backend kann modulweise statt als „großer Umzug" erfolgen.

**Offene Punkte:**
- Konkretes Schwellenkriterium (Laufzeit, Requestvolumen, Kosten), ab dem eine Migration auf dediziertes Backend geprüft werden sollte — **bewusst noch nicht festgelegt**, wird anhand realer Nutzungsdaten nach Launch bewertet.
- Genaue Aufteilung der neun Pipeline-Schritte auf einzelne Edge Functions vs. eine orchestrierende Function mit internen Modulen — Implementierungsdetail von Phase 6.

---

## ADR-007: Push Notifications — Firebase Cloud Messaging

**Status:** Entschieden

**Kontext:** G8 Push Engine (`MASTER_SPEC.md` Abschnitt 36) beschreibt nur Verhalten, keine Technologie: persönliche Einladungen statt Engagement-Tricks.

**Entscheidung:** Firebase Cloud Messaging als plattformübergreifender Push-Transport. Push-Inhalte enthalten keine sensiblen personenbezogenen Informationen; Details werden erst nach Öffnen der App geladen.

**Begründung:** De-facto-Standard, kostenlos, exzellente Flutter-Integration, funktioniert unabhängig vom gewählten Backend.

**Verworfene Alternativen:**
- *OneSignal* — verworfen: zusätzlicher Drittanbieter mit eigenem Tracking-/Geschäftsmodell, datenschutzrechtlich aufwändiger zu prüfen ohne klaren Zusatznutzen.

**Abhängigkeiten:** Device-Token wird mit `userId` (aus ADR-009/Supabase Auth) verknüpft und in Postgres (ADR-003) gespeichert.

**Exit-Strategie:** FCM-Aufruf gekapselt im `notifications/`-Modul (Client) und einer eigenen Edge Function (Server) — kein FCM-spezifischer Code in Feature-Modulen.

**Offene Punkte:** Konkretes Payload-Format/-Design (was genau im generischen Einladungstext steht) ist Implementierungsdetail von Phase 9.

---

## ADR-008: Monetarisierung — RevenueCat

**Status:** Entschieden

**Kontext:** `MASTER_SPEC.md` Abschnitt 69 verlangt drei Stufen (Free/Plus/Premium) über App Store und Google Play.

**Entscheidung:** RevenueCat als Abstraktionsschicht über App Store und Google Play Billing. Subscription-Status wird serverseitig verifiziert und mit dem `User`-Modell synchronisiert.

**Begründung:** Abstrahiert komplexe StoreKit/Play-Billing-APIs, liefert plattformübergreifenden Entitlement-Status, spart erheblichen Aufwand bei Renewal-/Grace-Period-Handling; entspricht Spec-Regel „einfachste robuste Lösung".

**Verworfene Alternativen:**
- *Eigenimplementierung gegen App Store Server API / Play Billing Library* — verworfen: deutlich mehr Wartungsaufwand für serverseitige Validierung und plattformübergreifenden Abgleich ohne Architektur-Zusatznutzen.

**Abhängigkeiten:** Abhängig von App Store/Google Play als Zahlungsplattformen. Sendet Webhooks an die AI-Service-/Backend-Schicht (ADR-006), um `User.subscriptionTier` (ADR-003) zu synchronisieren.

**Exit-Strategie:** `subscriptionTier` wird als abstraktes Feld modelliert; Client-Feature-Gates fragen nur dieses Feld ab, nie RevenueCat-spezifische Objekte direkt — reduziert Umstellungsaufwand bei Anbieterwechsel.

**Offene Punkte:** Konkrete Webhook-Endpunkt-Implementierung ist Teil von Phase 10 (Monetization), nicht dieser Entscheidung.

---

## ADR-009: Authentifizierung — E-Mail (passwordless bevorzugt), Apple, Google

**Status:** Entschieden, mit einem offenen Umsetzungsdetail

**Kontext:** `MASTER_SPEC.md` Abschnitt 58/59 verlangt niedrigschwelliges, vertrauensbildendes Onboarding statt Fragebogen-Charakter.

**Entscheidung:** Supabase Auth mit drei Verfahren: E-Mail, Sign in with Apple, Google OAuth. Für E-Mail wird ein möglichst reibungsarmer passwordloser Flow bevorzugt, sofern er UX-, Security- und Recovery-Anforderungen sinnvoll erfüllt.

**Begründung:** Social Login reduziert Onboarding-Reibung; Apple Sign-In ist ohnehin App-Store-Pflicht sobald Google/E-Mail-Login angeboten wird; E-Mail als Fallback für Nutzer ohne/ohne Wunsch nach Social Login; passwordlose Verfahren reduzieren Credential-Diebstahl-Risiko und passen zum „ruhigen" UX-Anspruch (Abschnitt 18).

**Verworfene Alternativen:**
- *Nur E-Mail/Passwort ohne Social Login* — verworfen: höhere Onboarding-Reibung, widerspricht Abschnitt 58/59.
- *Zusätzlich Facebook-Login* — nicht gewählt: für diese Zielgruppe vermutlich verzichtbar, keine Notwendigkeit erkennbar.

**Abhängigkeiten:** Abhängig von ADR-002 (Supabase Auth als Basis). Beeinflusst FCM-Token-Zuordnung (ADR-007).

**Exit-Strategie:** Auth-Provider-Wechsel wäre an Supabase-Migration (ADR-002) gekoppelt, nicht separat zu betrachten.

**Offene Punkte:**
- **Konkreter passwordloser Mechanismus (Magic Link vs. OTP) inkl. Recovery-Flow bei Verlust des E-Mail-Zugangs — bewusst noch nicht entschieden.** Wird bei Umsetzung von Phase 1/2 final festgelegt, unter Abwägung von UX (Reibungsarmut) gegen Security (Phishing-Resistenz von Magic Links) und Recovery-Komplexität.

---

## ADR-010: Repository / CI — GitHub, GitHub Actions

**Status:** Entschieden (Repository bereits im Einsatz)

**Kontext:** Projekt-Repository existiert bereits auf GitHub.

**Entscheidung:** GitHub bleibt zentrales Repository. GitHub Actions wird später für Analyse (`flutter analyze`), Tests (`flutter test`) und Builds eingesetzt. Keine Secrets im Repository.

**Begründung:** Nahtlose Actions-Integration, gute Secret-Verwaltung über GitHub Environments/Encrypted Secrets, kostenlos für dieses Projektvolumen, bereits etabliert.

**Verworfene Alternativen:**
- *Codemagic* — nicht verworfen im Sinne von ungeeignet (oft einfacheres iOS-Signing), aber kein Wechselgrund, da GitHub bereits gesetzt ist. Bleibt Option, falls iOS-Signing über GitHub Actions sich als unverhältnismäßig aufwändig erweist.

**Abhängigkeiten:** CI-Pipeline benötigt später Zugriff auf Signing-Zertifikate (App Store/Play Store) und Supabase-/RevenueCat-Konfiguration als Secrets.

**Exit-Strategie:** Repository-Historie ist über `git` portabel; CI-Workflow-Wechsel betrifft nur `.github/workflows/`, kein Einfluss auf Anwendungscode.

**Offene Punkte:** Konkrete iOS-Signing-Strategie innerhalb GitHub Actions (Runner-Kosten/-Dauer) — Implementierungsdetail, das erst relevant wird, wenn CI/CD tatsächlich aufgebaut wird (nicht vor Phase 1 blockierend).

---

## Bewusst nicht getroffene Entscheidungen

Diese Punkte wurden absichtlich **nicht** in dieser Entscheidungsrunde fixiert, um keine verfrühten Festlegungen zu treffen, bevor die entsprechende Implementierungsphase ansteht:

| Punkt | Warum zurückgestellt | Relevant ab |
|---|---|---|
| `LifeCompass`-Versionierungsstrategie (ADR-003) | Hängt von konkretem Nutzungsmuster ab, das erst bei Implementierung des Datenmodells sichtbar wird | Phase 4 (Lebenskompass) |
| Passwordloser E-Mail-Auth-Mechanismus (ADR-009) | UX/Security/Recovery-Abwägung erfordert konkreten Implementierungsvergleich | Phase 1/2 |
| Schwellenkriterium Edge Functions → dediziertes Backend (ADR-006) | Erfordert reale Nutzungsdaten, die vor Launch nicht existieren | Nach Launch, bei Bedarf |
| Konkrete Modellwahl innerhalb OpenAI-Palette (ADR-005) | Implementierungsdetail, kein Architekturentscheid | Phase 6 (Coach) |
| Retention-Fristen für Memory/Insights/Conversations | Erfordert Abwägung zwischen Produktnutzen und Datenminimierung im konkreten Fall | Phase 6/8 |
| Monitoring-/Error-Tracking-/Analytics-Tooling | Analytics-Prinzipien sind spec-seitig vorgegeben (Abschnitt 82), Tool-Wahl nicht | Phase 11 (Qualität) |
| iOS-Signing-Strategie in CI (ADR-010) | Erst relevant, wenn CI/CD tatsächlich aufgebaut wird | Später, nicht blockierend |
| Einsatz von `pgvector` für Memory-/Insight-Retrieval | Zukunftsoption, kein MVP-Erfordernis | Bei Bedarf nach Phase 8 |
| Multi-Provider-Ansatz für KI (mehrere Modelle je Aufgabe) | Für Phase 1 unnötige Komplexität; Interface (ADR-006) macht es jederzeit nachrüstbar | Bei Bedarf |
| Technische Umsetzung „Möglichkeiten im Alltag“ (externe Kartensuche vs. In-App-Darstellung lokaler Angebote) | Produktanforderung erst als spätere Ausbaustufe beschlossen (`MASTER_SPEC.md` §9a); Vorprüfung siehe unten | Bei Einplanung der Ausbaustufe |

---

## Vorprüfung (nicht entschieden): Möglichkeiten im Alltag – lokale Angebote

**Status:** Offen. Vorgeprüft am 2026-11-21, keine Implementierung, keine neue Abhängigkeit eingeführt.
**Produktanforderung:** `MASTER_SPEC.md` §9a.
**Hinweis:** Preise, Kontingente und Nutzungsbedingungen von Drittanbietern ändern sich. Alle Angaben sind vor einer Entscheidung erneut gegen die Originalquellen zu prüfen.

### Option A – Google Maps URLs (Kandidat für die erste Ausbaustufe)

- **Funktionsweise:** Die App öffnet eine Suche in Google Maps (App oder Browser) über eine URL der Form `https://www.google.com/maps/search/?api=1&query=<URL-kodierter Suchbegriff>`. `api=1` ist Pflicht, sonst werden alle Parameter ignoriert ([Google Maps URLs](https://developers.google.com/maps/documentation/urls/get-started)).
- **Ort:**
  - „Yoga in der Nähe“: Die Standortermittlung übernimmt Google Maps mit eigener Berechtigung. **Mein Lebensplan braucht keine Standortberechtigung.**
  - Manuell: „Yoga Berlin“.
- **Kosten/Schlüssel:** Für Maps URLs ist nach Google-Dokumentation kein API-Schlüssel erforderlich. Vor Umsetzung gegenprüfen.
- **Flutter:** Öffnen externer URLs über das offizielle Paket `url_launcher` (externer Modus). Das ist eine **neue Abhängigkeit** und braucht Freigabe nach `CLAUDE.md` §5. Plattformkonfiguration beachten (Android: Paket-Sichtbarkeit/`queries`, iOS: erlaubte URL-Schemata).
- **Datenschutz:** Mein Lebensplan überträgt selbst nichts. Erst wenn der Nutzer tippt, geht der Suchbegriff an Google, und der Nutzer verlässt die App. Darauf wird im UI und in der Datenschutzerklärung hingewiesen. Keine Tracking-Parameter. Bei sensiblen Suchbegriffen (Gesundheit, psychische Belastung) gibt es einen zusätzlichen Hinweis (`MASTER_SPEC.md` §9a).
- **Passt zur Free-Strategie:** kein Backend, keine KI, keine laufenden Kosten, funktioniert ohne Konto.
- **Grenzen:**
  - Keine Darstellung oder Filterung in der App (z. B. „nur kostenlos“).
  - Abhängigkeit von Google.
  - Auf iOS ohne Google-Maps-App öffnet sich der Browser.

### Option B – Plattformnative Karten-Apps

- **iOS / Apple Maps:** URL `https://maps.apple.com/?q=<Suchbegriff>` (`q` wird wie eine Eingabe ins Suchfeld behandelt). Apple dokumentiert inzwischen ein neueres Format („Unified Maps URLs“). Das aktuelle Format ist vor Umsetzung zu prüfen.
- **Android:** `geo:`-URI (öffnet die Standard-Karten-App des Nutzers). Vor Umsetzung prüfen.
- **Vorteil:** Respektiert die Kartenwahl des Nutzers, keine Festlegung auf Google.
- **Nachteil:** Zwei Plattformpfade, uneinheitliche Ergebnisse.
- **Mögliche Kombination mit A:** Auswahl durch den Nutzer oder plattformabhängiger Standard.

### Option C – Google Places API (spätere Ausbaustufe, Darstellung in der App)

- **Kosten:** Seit 1. März 2025 ersetzt Google das monatliche 200-US-$-Guthaben durch **kostenlose Monatskontingente pro SKU.** Laut FAQ liegen sie für die meisten Core-Services-SKUs bei etwa 10.000 (Essentials), 5.000 (Pro) bzw. 1.000 (Enterprise) Abrufen ([Änderungen März 2025](https://developers.google.com/maps/billing-and-pricing/march-2025), [FAQ](https://developers.google.com/maps/billing-and-pricing/faq)). Die Einstufung der benötigten Places-SKUs und die Preise sind vor einer Entscheidung zu prüfen.
- **EWR-Bedingungen:** Seit 8. Juli 2025 gelten für Projekte mit Rechnungsadresse im EWR eigene **Google Maps Platform EEA Terms of Service.** Für die Places API gibt es u. a. Einschränkungen bei der Darstellung von Places-Inhalten zusammen mit Karten (ausgenommen Breiten-/Längengrad und `place_id`). Das Places UI Kit ist ausgenommen ([EEA-FAQ](https://developers.google.com/maps/comms/eea/faq), [Places-Anpassungen EWR](https://developers.google.com/maps/comms/eea/places), [EEA Service Specific Terms](https://cloud.google.com/archive/terms/maps-platform/eea/maps-service-terms-20251001)). **Rechtliche Prüfung erforderlich.**
- **Nutzungsregeln:** Places-Inhalte dürfen grundsätzlich nicht zwischengespeichert werden, `place_id` ausgenommen. Es gelten Attributionspflichten (Google-Logo, Drittanbieter-Attributionen). Places-Daten auf einer Karte nur auf einer Google-Karte ([Places API Policies](https://developers.google.com/maps/documentation/places/web-service/policies)).
- **Architektur:**
  - Der Aufruf erfordert einen API-Schlüssel, deshalb ist er **nur serverseitig** möglich (Edge Function, Schlüssel in Secrets; ARCHITECTURE 6.2 sinngemäß).
  - Das ist unvereinbar mit der Free-Vorgabe „keine verpflichtende Backendinitialisierung, keine laufenden Kosten“. Eine In-App-Suche käme daher nur für Plus infrage oder gar nicht.
  - Standortdaten erreichen dann unseren Server: Datenminimierung (Ort statt exakter Koordinaten), keine Speicherung.

### Option D – OpenStreetMap-Daten (Nominatim, Overpass)

- Offene Daten unter ODbL. Attribution „© OpenStreetMap-Mitwirkende“ ist Pflicht.
- Der öffentliche Nominatim-Server erlaubt **höchstens 1 Anfrage pro Sekunde, summiert über alle Nutzer einer Anwendung,** und keine intensive Nutzung ([Nominatim Usage Policy](https://operations.osmfoundation.org/policies/nominatim/)). Für eine App ist das nur mit eigenem Server oder einem kommerziellen OSM-Anbieter sinnvoll, also mit Betriebsaufwand und Kosten.
- Die Datenqualität für Kurse, Studios und Vereine schwankt regional.

### Option E – Kuratierte Quellen und Partner

- Z. B. Kursdatenbanken von Volkshochschulen, Vereinssuchen von Sportverbänden.
- Inhaltlich oft passender und häufiger kostenlos, aber Verfügbarkeit, Schnittstellen und Lizenzen sind einzeln zu prüfen.
- **Partnerschaften berühren Monetarisierung und Neutralität** und erfordern Freigabe (`CLAUDE.md` §5).

### Vorläufige Einschätzung (keine Entscheidung)

1. **Erste Ausbaustufe:** redaktionelle Ideen (offline, Free) plus Absprung zur externen Kartensuche per URL (Option A, ggf. mit B kombiniert). Keine Standortberechtigung, kein API-Schlüssel, kein Backend, keine laufenden Kosten.
2. **In-App-Darstellung (C/D/E):** erst bei nachgewiesenem Bedarf, nach rechtlicher Prüfung der EWR-Bedingungen und Kostenabschätzung. Nicht in Free.
3. **Vor Umsetzung freizugeben:** neue Abhängigkeit `url_launcher`, Plattformwahl (A/B), Hinweistexte (Verlassen der App, sensible Suchen).

---

## Zusammenfassung: Abhängigkeitskette

```text
ADR-001 Flutter ──► ADR-004 Riverpod

ADR-002 Supabase ──┬──► ADR-003 PostgreSQL
                    ├──► ADR-006 Edge Functions
                    └──► ADR-009 Auth

ADR-005 OpenAI ─────────► aufgerufen NUR über Interface in ADR-006

ADR-008 RevenueCat ─────► Webhook in ADR-006 → synchronisiert Feld aus ADR-003

ADR-007 FCM ────────────► Token verknüpft mit ADR-009 → gespeichert in ADR-003

ADR-010 GitHub Actions ─► späterer Zugriff auf Secrets aus ADR-002/005/008
```
