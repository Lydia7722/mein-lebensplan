# DECISIONS.md — Architecture Decision Log

Dieses Dokument protokolliert die verbindlichen technischen Entscheidungen für „Mein Lebensplan", ihre Begründung, geprüfte Alternativen, Abhängigkeiten und Exit-Strategien. Es ergänzt [`ARCHITECTURE.md`](./ARCHITECTURE.md) (das *Wie* der Umsetzung) um das *Warum* und *Wovon abhängig*.

Fachliche Grundlage bleibt [`MASTER_SPEC.md`](./MASTER_SPEC.md).

**Freigabedatum ADR-001 bis ADR-010:** 2026-08-08
**Freigabedatum ADR-011 bis ADR-017:** 2026-11-22 (strategische Neuausrichtung, Festlegungen des Product Owners)
**Format:** Jede Entscheidung folgt dem Muster Kontext → Entscheidung → Begründung → Verworfene Alternativen → Abhängigkeiten → Exit-Strategie → Offene Punkte.
**Historie:** Bestehende Einträge werden nicht überschrieben. Ändert sich eine Entscheidung, erhält der alte Eintrag ein datiertes **Status-Update** mit Verweis auf den neuen Eintrag.
**Abschnittsverweise:** ADR-001 bis ADR-010 verweisen auf `MASTER_SPEC.md` v1.0 und `ARCHITECTURE.md` v1.0. Die Zuordnung zu den aktuellen Abschnitten steht in `ARCHITECTURE.md` §19 und `MASTER_SPEC.md` (Verweisabschnitte §24–25, §40–57, §77–79).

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
**Status-Update 2026-11-22:** Gültig, aber **Geltungsbereich auf Plus beschränkt.** Free nutzt kein Backend (ADR-011).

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
**Status-Update 2026-11-22:** Technologieentscheidung gültig. Der Pipeline-Umfang für den ersten Plus-Prototyp ist reduziert (ADR-014).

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
**Status-Update 2026-11-22:** **Zurückgestellt.** Free erhält keine Server-Push-Nachrichten; ob Plus Server-Push erhält, ist offen. Falls ja, bleibt FCM der vorgesehene Transport (ADR-015).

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
**Status-Update 2026-11-22:** RevenueCat bleibt gültig. Der Kontext „drei Stufen“ ist **überholt:** Es gibt zwei Stufen (Free/Plus), und nur Plus ist kostenpflichtig (ADR-012).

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
**Status-Update 2026-11-22:** Verfahren gültig, **Geltungsbereich auf Plus beschränkt.** Free erfordert kein Konto (ADR-013).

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

## ADR-011: Local-first – Free ohne Backend, Gerät als primäre Datenquelle

**Status:** Entschieden (2026-11-22). Ändert den Geltungsbereich von ADR-002, ADR-003 und ADR-009.

**Kontext:** Die strategische Neuausrichtung (`MASTER_SPEC.md` §69) verlangt: Free ist vollständig lokal nutzbar, ohne Konto, ohne KI, ohne verpflichtende Cloudverbindung und ohne laufende Kosten. ARCHITECTURE v1.0 setzte Supabase-Auth-UID als Schlüssel für *alle* Daten voraus. Der Code setzt Local-first bereits um (`main.dart`: kein `Supabase.initialize()`, kein `.env`-Laden).

**Entscheidung:**
- Free speichert alle Daten ausschließlich lokal und initialisiert kein Backend.
- Das Gerät bleibt auch in Plus die primäre Datenquelle; die Cloud dient Synchronisierung und KI-Kontext.
- Free-Module hängen nicht von Plus-Modulen ab.

**Begründung:** Erfüllt die Free-Vorgaben; minimiert Datenschutzrisiken bei potenziell sensiblen Reflexionsdaten (Art. 9 DSGVO); keine Infrastrukturkosten für Free-Nutzer; Free ist robust gegen Backend-Ausfälle.

**Verworfene Alternativen:**
- *Cloud-first mit anonymem Konto für alle* – widerspricht „keine verpflichtende Cloudverbindung“.
- *Optionale Cloud-Sicherung in Free* – widerspricht „keine laufenden Kosten“; nicht gewählt.

**Abhängigkeiten:** Repository Pattern (lokale und Cloud-Implementierungen hinter denselben Interfaces).

**Exit-Strategie:** Repository-Interfaces erlauben einen Wechsel der lokalen Speichertechnologie mit Datenmigration beim App-Update.

**Offene Punkte:**
- ~~Technologie der strukturierten lokalen Datenhaltung~~ → entschieden in ADR-018 (2026-11-22)
- Lokale Verschlüsselung über den Schutz des Betriebssystems hinaus
- Exportformat
- Sync-Strategie, Konfliktauflösung, Upgrade Free → Plus, Downgrade/Kündigung, Mehrgerätenutzung

---

## ADR-012: Zwei Produktstufen – Free (ohne KI) und Plus (KI-Begleitung)

**Status:** Entschieden (2026-11-22). Ersetzt das Drei-Stufen-Modell (Free/Plus/Premium) aus `MASTER_SPEC.md` v1.0 §69; aktualisiert den Kontext von ADR-008.

**Kontext:** Das bisherige Modell begrenzte Free inhaltlich („begrenzte Reflexion“, „mehr Lebenswege“ in Plus). Das widerspricht der neuen Vorgabe, Free nicht künstlich einzuschränken.

**Entscheidung:**
- **Free:** dauerhaft kostenfrei, ohne KI, vollständig nutzbar, ohne inhaltliche Bezahlschranke und ohne Mengenlimits.
- **Plus:** kostenpflichtig; KI-Begleitung durch dieselbe Methode, Memory, Cloud-Synchronisierung, Entwicklungsrückblicke.
- Eine dritte Stufe wird vorerst nicht weiterentwickelt.
- `subscriptionTier` kennt die Werte `free` und `plus`.

**Begründung:** Klare Abgrenzung („Free gibt eine Methode, Plus begleitet individuell“); Kosten entstehen nur dort, wo KI und Cloud genutzt werden.

**Abhängigkeiten:** ADR-008 (RevenueCat), ADR-014 (KI-Umfang).

**Offene Punkte:** Preise; Umfang der Plus-Leistungen über den ersten Prototyp hinaus.

---

## ADR-013: Authentifizierung nur für Plus

**Status:** Entschieden (2026-11-22). Schränkt ADR-009 ein.

**Entscheidung:** Free erfordert kein Konto. Supabase Auth (Verfahren nach ADR-009) wird erst beim Wechsel zu Plus genutzt. Die bestehende Anmeldung (`authentication/`, Route `/sign-in`) bleibt als Plus-Grundlage im Code, ist im Free-Pfad nicht erreichbar.

**Begründung:** Vorgabe „Nutzung ohne Konto“; Vertrauen und niedrige Einstiegshürde.

**Offene Punkte:** wie ADR-009 (Magic Link vs. OTP, Recovery).

---

## ADR-014: Reduzierte KI-Pipeline für den ersten Plus-Prototyp

**Status:** Entschieden (2026-11-22). Reduziert den Umfang aus ADR-006 / `ARCHITECTURE.md` v1.0 §6.3.

**Kontext:** v1.0 plante neun KI-Module (G1–G9). Die Neuausrichtung verlangt, sie nicht automatisch alle umzusetzen, und Vereinfachung ist ausdrücklich erwünscht.

**Entscheidung:** Erster Plus-Prototyp mit:
- [0] Authentifizierung, Entitlement- und Limit-Prüfung (serverseitig)
- [1] Safety Check (deterministisch, optional Moderation)
- [2] minimale Kontextzusammenstellung (App-Kontext, relevanter Kompass-Ausschnitt, bestätigte Erkenntnisse)
- [3] Antwortgenerierung über das AI Provider Interface
- [4] Safety Validation (deterministisch)

JTBD Engine, erweiterte Personalisierung, Recommendation Engine, Push Engine und automatische Entwicklungs-Snapshots sind **spätere Ausbaustufen** und werden nur bei nachgewiesenem Bedarf umgesetzt (`ARCHITECTURE.md` §7.4).

**Begründung:** Geringere Komplexität und Kosten; Safety bleibt vollständig; die Modultrennung erlaubt späteren Ausbau ohne Umbau.

**Offene Punkte:** Höhe und Kommunikation der Nutzungslimits; Umfang der Coach-Modi im Prototyp; Speicherung von Gesprächszusammenfassungen.

---

## ADR-015: Erinnerungen – Free nur lokal, Server-Push zurückgestellt

**Status:** Entschieden (2026-11-22). Stellt ADR-007 zurück.

**Entscheidung:**
- Free: nur lokal gespeicherte, vom Nutzer selbst aktivierte Erinnerungen; standardmäßig aus; keine Server-Push-Nachrichten; kein Konto nötig.
- Plus: Server-Push ist **offen.** Falls entschieden, bleibt FCM (ADR-007) der vorgesehene Transport.

**Begründung:** Festlegung des Product Owners; passt zu „Heute“ als ruhigem Einstiegspunkt ohne Nutzungsdruck (`MASTER_SPEC.md` §19, §36).

**Offene Punkte:** Paket für lokale Benachrichtigungen (neue Abhängigkeit, Freigabe nach `CLAUDE.md` §5); ob lokale Erinnerungen Teil des Free-MVP sind.

---

## ADR-016: Dokumentstruktur – Technik in ARCHITECTURE.md, Methodik in PSYCHOLOGICAL_FOUNDATION.md

**Status:** Entschieden (2026-11-22).

**Entscheidung:**
- `MASTER_SPEC.md` beschreibt die Produktlogik; technische Abschnitte (v1.0 §23–28 teilweise, §40–57, §77–79) wurden nach `ARCHITECTURE.md` verschoben und bleiben in der Spec als Verweis stehen (stabile Nummerierung).
- `PSYCHOLOGICAL_FOUNDATION.md` ergänzt die Spec als methodische und wissenschaftliche Grundlage.
- Dokumenthierarchie: `MASTER_SPEC.md` > `PSYCHOLOGICAL_FOUNDATION.md` > `ARCHITECTURE.md` > `DECISIONS.md` > `CLAUDE.md` > Code.

**Begründung:** Keine doppelten oder widersprüchlichen Definitionen; klare Zuständigkeit je Dokument.

**Status-Update 2026-11-22 (Ergänzung):** Das konkrete Reflexionsmodell liegt in `docs/methodik/` (Inhaltskatalog als Recherche-TXT mit unverändertem Original, `REFLEXIONSMODELL.md`, `NUTZERFUEHRUNG.md`, `ERKENNTNISLOGIK.md`, `MOEGLICHKEITEN.md`, `BESTANDSAUFNAHME.md`). Rang in der Hierarchie: unterhalb von `PSYCHOLOGICAL_FOUNDATION.md`, oberhalb von `ARCHITECTURE.md` (`CLAUDE.md` §1). Die Inhalte dieser Dokumente sind überwiegend **Vorschläge** und bis zur Freigabe nicht verbindlich.

---

## ADR-017: Schutzlogik auch ohne KI

**Status:** Entschieden (2026-11-22). Verschärft die Safety-Prinzipien (zulässig nach `CLAUDE.md` §3: Sicherheitsprinzipien dürfen nur verschärft werden).

**Kontext:** ARCHITECTURE v1.0 beschrieb Safety nur für die KI-Pipeline. Auch Free enthält Freitexte und sensible Themen (z. B. psychisches Wohlbefinden in „Gesundheit & Wohlbefinden“). Festlegung des Product Owners: Sensible Inhalte benötigen klare Schutz- und Verweisregeln und werden vor Veröffentlichung fachlich geprüft.

**Entscheidung:**
- Hilfehinweise sind in Free und Plus jederzeit, offline und ohne KI erreichbar; feste, versionierte, fachlich geprüfte Inhalte im App-Paket.
- Schutzlogik liegt in einem eigenen Modul und ist getestet.

**Offene Punkte:** ob Free-Freitexte lokal auf Signalwörter geprüft werden; konkrete Verweisregeln und Grenzfälle (Ausarbeitung mit Fachpersonen).

---

## ADR-018: Strukturierte lokale Datenhaltung – SQLite über `sqflite`

**Status:** Entschieden (2026-11-22). Die Entscheidung hat der Product Owner ausdrücklich an die technische Umsetzung übertragen („Triff danach selbstständig eine begründete technische Entscheidung“). Schließt den offenen Punkt „Technologie der strukturierten lokalen Datenhaltung“ aus ADR-011.

**Kontext:** Das Reflexionsmodell (`docs/methodik/`, `docs/technik/UMSETZUNGSPLAN_LEBENSKOMPASS.md`) erzeugt ein langfristig wachsendes, persönliches und teils sensibles Protokoll: Eingaben je Sitzung, Antworten mit Korrekturhistorie, Erkenntnisse mit Status und Historie, Angebotsstatus, Lebenssituationen, „Was ich mitbringe“ und Experimente. Eine Korrektur ändert mehrere Datensätze zugleich. Bisher speichert die App drei Onboarding-Antworten, interessante Wege und Beobachtungen als Strings in SharedPreferences. Zielplattformen: Android und iOS.

**Entscheidung:**
- Reflexionsdaten werden in einer lokalen **SQLite**-Datenbank über das Paket **`sqflite`** gespeichert. Für Tests auf dem Entwicklungsrechner kommt **`sqflite_common_ffi`** als Dev-Abhängigkeit hinzu.
- Zugriff ausschließlich über Repository-Interfaces (`ARCHITECTURE.md` §6).
- Schema-Version über `PRAGMA user_version`; Migrationen laufen in einer Transaktion.
- Zusammengehörige Änderungen (z. B. Korrektur einer Antwort und Kennzeichnung abhängiger Erkenntnisse) werden in **einer** Transaktion geschrieben.
- Beim Start läuft eine Integritätsprüfung (`PRAGMA quick_check`). Eine beschädigte Datenbank wird umbenannt und aufbewahrt, nicht gelöscht; der Nutzer erhält einen Hinweis.
- „Alle Angaben zurücksetzen“ löscht die Datenbankdatei samt Journal sowie die SharedPreferences-Schlüssel.
- SharedPreferences bleibt für kleine Einstellungen und als Quelle der einmaligen Migration der bisherigen Daten.
- Die Abhängigkeit wird erst mit dem Persistenzschritt (S3) eingebunden.

**Begründung:**

| Kriterium | SharedPreferences + JSON | Dateien (JSON/JSONL) | SQLite |
|---|---|---|---|
| Integrität | keine Transaktionen über mehrere Schlüssel | atomar nur je Datei | ACID über alle Tabellen |
| Schreibaufwand | ganze Werte bzw. Präferenzdatei neu schreiben | Anhängen günstig, Ändern teuer | zeilenweise |
| Wachstum | alles im Speicher beim Start | ganze Dateien parsen | Abfragen mit Index |
| Migration | eigene Logik | eigene Logik | `user_version`, transaktional |
| Wiederherstellung | fehlerhafte Werte werden still verworfen | Datei verloren | Integritätsprüfung, Journal |
| Löschen | Schlüsselweise | Dateien | eine Datei samt Journal |
| Verschlüsselung | nicht vorgesehen | selbst zu bauen | SQLCipher-Variante mit gleicher API |

**Verworfene Alternativen:**
- *SharedPreferences + JSON* – für Einstellungen geeignet, nicht für ein wachsendes Protokoll mit Mehrfach-Änderungen.
- *Dateibasiert* – Konsistenz über mehrere Dateien und Verschlüsselung müssten selbst gebaut werden; das ist fehleranfälliger als eine bewährte Datenbank.
- *`drift`* – typsicher, braucht aber Codegenerierung (`build_runner`, `drift_dev`) und damit mehr Abhängigkeiten. Für ein kleines Schema überwiegt der Aufwand.
- *Objektdatenbanken (z. B. Isar, Hive)* – weniger Garantien bei Transaktionen bzw. unsichere Wartungslage.

**Abhängigkeiten:** ADR-011 (Local-first), Repository Pattern.

**Exit-Strategie:** Repository-Interfaces kapseln den Zugriff. Ein Wechsel (z. B. zu `drift` oder zu SQLCipher) betrifft nur die Implementierung und eine Datenmigration beim App-Update.

**Offene Punkte:**
- Lokale Verschlüsselung (weiter „bewusst nicht getroffen“; SQLCipher als vorbereiteter Weg).
- Ausschluss der Reflexionsdaten von Android Auto Backup / iCloud-Gerätesicherung (Produktentscheidung, vor S3) → entschieden in ADR-019.


**Status-Update 2026-11-23 (Paketwahl, freigegeben als L2):** Statt `sqflite` wird das Paket **`sqlite3` (3.x, ab 3.5.2)** verwendet; für Tests entfällt `sqflite_common_ffi`. Zusätzlich **`path_provider`** für den Speicherort. Die Technologie SQLite und die übrigen Punkte dieses Eintrags gelten unverändert. Begründung: `docs/technik/EMPFEHLUNG_LOKALE_VERSCHLUESSELUNG.md`.
- **Durchstich (2026-11-23):**
  - Tests auf dem Entwicklungsrechner: Transaktionen, Rollback, erneutes Öffnen und Hintergrund-Isolate funktionieren.
  - Android-Build mit API 24 als Mindeststufe der nativen Bibliothek; Release-APK mit `libsqlite3.so` für arm64-v8a, armeabi-v7a und x86_64.
  - SQLite3MultipleCiphers über Build-Hooks (`source: sqlite3mc`): Host-Test und Android-Build erfolgreich; eine bestehende Klartext-Datenbank ließ sich mit `PRAGMA rekey` verschlüsseln und war danach ohne Schlüssel unlesbar.
  - **Nicht geprüft:** iOS-Build (kein Mac verfügbar) und Lauf auf einem echten Android-Gerät (kein Gerät/Emulator).
- **Ausdrücklich:** Das eingebundene `sqlite3` ist **nicht verschlüsselt.** Ein `PRAGMA key` würde ignoriert. Deshalb bricht das Öffnen ab, wenn ein Schlüssel geliefert wird, die eingebundene Variante aber nicht verschlüsseln kann (`EncryptionUnavailableException`). Eine spätere Verschlüsselung braucht die Variante SQLite3MultipleCiphers, eine Schlüsselverwaltung (Implementierung von `DatabaseKeyProvider`, getrennt vom Repository) und eine geprüfte Migration bestehender Daten (`PRAGMA rekey`, mit Sicherung und Test).

---

## ADR-019: Gerätesicherung und Weitergabe der Reflexionsdaten (P8)

**Status:** Entschieden (2026-11-22) durch den Product Owner. Grundlage: `docs/technik/ENTSCHEIDUNGSVORLAGE_P8_BACKUP.md`.

**Kontext:** Android und iOS sichern App-Daten standardmäßig in der Cloud des Nutzers bei Google bzw. Apple. Die App setzt dazu bisher keine Regeln. Reflexionsdaten sind sensibel (Art. 9 DSGVO); Free ist lokal (ADR-011).

**Entscheidung:**
- **Grundsatz:** Reflexionsdaten verlassen das Gerät nur Ende-zu-Ende verschlüsselt oder nach ausdrücklicher Entscheidung des Nutzers. Keine unbemerkte, intransparente Cloud-Sicherung.
- **Android:** Cloud-Sicherung der Reflexionsdaten nur, wenn sie Ende-zu-Ende verschlüsselt ist (Displaysperre). Nachweis durch Tests auf Geräten; ohne zuverlässigen Nachweis werden sie von der Cloud-Sicherung ausgeschlossen. Der direkte Gerätewechsel bleibt nach Möglichkeit erlaubt.
- **iOS:** Reflexionsdaten werden von iCloud- und Computer-Sicherungen ausgeschlossen.
- Die Regeln gelten für die Reflexionsdatenbank und für die bisherigen SharedPreferences-Daten.
- **Export und Import** werden vorgezogen und sind spätestens vor der ersten öffentlichen iOS-Veröffentlichung verfügbar: vollständig, versioniert, mit Integritätsprüfung.
- **Transparenz:** Die App erklärt verständlich, wo die Daten liegen, welche Sicherungen stattfinden und was bei Geräteverlust oder Gerätewechsel passiert. Die Datenschutzhinweise werden vor Veröffentlichung rechtlich geprüft.

**Verworfene Alternativen:** Status quo (unbemerkte Cloud-Sicherung); vollständiger Ausschluss auch des Gerätewechsels (unzumutbarer Datenverlust).

**Abhängigkeiten:** ADR-011, ADR-017, ADR-018; lokale Verschlüsselung (offen, Empfehlung vorgelegt).

**Exit-Strategie:** Die Regeln liegen in Plattform-Konfigurationsdateien und lassen sich mit einem App-Update ändern. Ein Export macht die Daten unabhängig von den Sicherungswegen der Plattform.

**Lokale Verschlüsselung (L1, L3, freigegeben 2026-11-23):** In der internen Entwicklungsphase wird die Datenbank nicht in der App verschlüsselt; die Architektur ist verschlüsselungsfähig (ADR-018, Status-Update). **Prüfpunkt: Die lokale Verschlüsselung wird spätestens vor der ersten öffentlichen Veröffentlichung verbindlich entschieden.** Werden die Daten früher mit echten Nutzerdaten verwendet, ist eine frühere Neubewertung nötig.

**Umsetzungsstand (S3, 2026-11-23):**
- Android: Regeldateien `data_extraction_rules.xml` (ab Android 12) und `backup_rules.xml` (bis Android 11) schließen den Ordner `reflection/` und die bisherigen SharedPreferences von der Cloud-Sicherung aus. Das ist **vorläufig Lösung C**, weil die Ende-zu-Ende-Bedingung von Lösung B noch nicht auf Geräten nachgewiesen ist. Der Gerätewechsel bleibt ab Android 12 erlaubt; bis Android 11 gelten dieselben Regeln auch für den Gerätewechsel.
- **Ausdrücklich keine endgültige Produktentscheidung (Freigabe S3, 2026-11-23):** Dass unter Android 7–11 der Gerätewechsel die Reflexionsdaten nicht überträgt, weicht vom Ziel ab, den Gerätewechsel zu erhalten. Der Zustand ist **nur für die interne Testphase** akzeptiert. **Vor einer öffentlichen Veröffentlichung** muss eine zuverlässige Datenübertragung bereitstehen, entweder nachgewiesene Lösung B oder vollständiger Export/Import mit Oberfläche.
- iOS: Ausschluss über `isExcludedFromBackup` (Methodenkanal im `AppDelegate`), nach jedem Öffnen erneut gesetzt. Noch nicht auf einem Gerät gebaut oder geprüft.

**Offene Punkte:** Gerätetests Android (Ende-zu-Ende-Bedingung für Lösung B) und iOS (Build, Ausschluss, Verhalten beim direkten Umzug); Text der Hinweise; rechtliche Prüfung.

---

## ADR-020: Katalog-Anreicherung und Erkenntnis-Darstellung für den Nutzertest (K1–K8, U1–U3)

**Status:** Entschieden (2026-11-29) durch den Product Owner im Auftrag „Nutzertest-APK ‚Lebenskompass‘ (S4–S9 und Katalog-Anreicherung)“. Umgesetzt 2026-11-30.

**Kontext:** Die Katalogprüfung zeigte viele reine Freitextfragen (73 % der Kernfragen), wenige Querverbindungen und Spannungspole in den Bereichen 4–10, wenige Ideen je Bereich und Grundbedürfnisse, die kaum vorkommen. Für einen Nutzertest mit 5–8 Personen soll die Reflexion leichter beantwortbar und greifbarer werden.

**Entscheidung:**
- **K1–K8** (Inhalte): festgehalten in `docs/methodik/REFLEXIONSMODELL.md` §11 und `MOEGLICHKEITEN.md` §12. Umgesetzt im Generator `tool/catalog/` (`enrichment.dart`, `editorial.dart`, `authored_content.dart`); bestehende IDs bleiben erhalten. Alle neuen Inhalte haben `review: provisional` und die Quelle „PO-Auftrag 2026-11-29“. Die Mindestwerte prüft ein Test (`checkContentMinimums`).
- **U1–U3** (Darstellung): festgehalten in `docs/methodik/ERKENNTNISLOGIK.md` §13.
- Regeln R0–R12, Budgets sowie Belastungs- und Schutzlogik bleiben unverändert. Neue Optionen erhalten ihre Merkmale über dieselben Regeln wie bestehende (`rules.annotate`); ausdrücklich gesetzte Merkmale (Bedürfnisse, Werte, Pole, Querverbindungen, Richtung) haben Vorrang.

**Auslegung zur Bestätigung:** „Ich weiß es noch nicht“ (K1) ist bei jeder Frage bereits ein ständiges Bedienelement (NF R1, mit „Offen lassen“ und „Hilfe zur Orientierung“). Es wird deshalb nicht zusätzlich als Antwortoption angelegt, weil eine Option eine benannte Antwort wäre und die Bedeutung von R1 verschieben würde.

**Messung (Leerlauf, 300 Läufe je Bereich, `tool/measure/idle_rate.dart`):** vor K1–K5 2,0 % Leerlauf, 2,4 Fragen bis zum ersten Angebot; danach 1,9 % und 2,4. Das Ziel „unter 20 %“ war schon vorher erreicht; die Anreicherung wirkt vor allem nach dem ersten Angebot.

**Verworfene Alternativen:** Optionen von Hand im JSON (nicht reproduzierbar, ID-Risiko); „Ich weiß es noch nicht“ als zusätzliche Option (doppelt zum Bedienelement, verschiebt R1).

**Abhängigkeiten:** ADR-017 (Schutzlogik ohne KI); `docs/technik/UMSETZUNGSPLAN_LEBENSKOMPASS.md` §3–§4.

**Offene Punkte:** fachliche Prüfung aller neuen Inhalte (FP1) und der Hilfetexte inkl. Erreichbarkeitszeiten (FP7); Bestätigung der Auslegung zu „Ich weiß es noch nicht“.

**Status-Update 2026-12-01 (Product Owner, nach Prüfung des Berichts):**
- „Ich weiß es noch nicht“ als ständiges Bedienelement statt Antwortoption: **bestätigt**.
- „Was ich mitbringe“ (O9) wird als eigener Abschnitt im Kompass sichtbar (ansehen, ergänzen, löschen); Hilfeführung 13.3 bietet „Als Interesse hinzufügen“ an (NF 16.4).
- Wege-Texte: Du-Form, kein Imperativ, Sätze möglichst unter 20 Wörtern, Bedeutung unverändert, weiterhin vorläufig.
- Behoben: „Zurück zu Heute“ führt immer zu „Heute“; nach einem festgehaltenen Versuch im selben Faden keine erneute Möglichkeiten-Option; Ideen nach Lebenssituation gefiltert (Merkmale `situations`, `excluded_situations`); 13.2 zählt die Antwort für die ursprüngliche Frage (NF §13.2).
- Bereich Sinn: Metadaten ergänzt, Erkenntnisangebote 31,7 % → 71,0 % (`docs/test/KATALOG_MESSUNG_S8.md`, Nachtrag).
- Typ D vor Typ C (ein neuer Musterkandidat je Sitzung): **bleibt so**.
- Maps-Link („Möglichkeiten im Alltag“): erst nach dem Nutzertest.
- R0–R12, Budgets und Schutzlogik unverändert.

---

## ADR-021: Schutzmerkmale nur vorsichtiger, nie lockerer ohne fachliche Prüfung

**Status:** Entschieden (2026-12-01) durch den Product Owner.

**Kontext:** Schutzmerkmale (`protection`) und Lebenssituationen der Antwortoptionen entstehen im Generator teils über Schlagwörter (`tool/catalog/rules.dart`). Die Durchsicht vom 2026-12-01 fand Fehlzuordnungen in beide Richtungen.

**Entscheidung:**
- Ohne fachliche Prüfung dürfen Schutzmerkmale nur **verschärft** werden (z. B. `none` → `sensitive`), nie gelockert.
- Zuordnungen, die vermutlich zu vorsichtig sind, bleiben unverändert und stehen zur Prüfung in `docs/methodik/NUTZERFUEHRUNG.md` §19.3.
- Fehlzuordnungen einer Lebenssituation dürfen korrigiert werden, wenn das Schutzmerkmal gleich bleibt oder strenger wird.
- Muss eine Option inhaltlich getrennt werden, wird sie zurückgezogen (`deprecated`, ID nie neu vergeben, in `retired_options` der Frage weiter abspielbar) und durch neue Optionen mit neuen IDs ersetzt.
- Alle so geänderten Inhalte bleiben `provisional` [FP].

**Umsetzung 2026-12-01:** „Zweifel oder Verlust an Orientierung“ ohne *Trauer*; Sicherheitsfrage Liebe „Meistens“ → `sensitive`; `o.love.situation.05` aufgeteilt in Trennung (`o.love.situation.12`) und Trauer (`o.love.situation.13`).

**Abhängigkeiten:** ADR-017 (Schutzlogik auch ohne KI), ADR-020.

---

## Bewusst nicht getroffene Entscheidungen

Diese Punkte sind absichtlich **nicht** fixiert. „Phase“ bezieht sich auf den Phasenplan in `MASTER_SPEC.md` §75 (v1.1).

| Punkt | Warum zurückgestellt | Relevant ab |
|---|---|---|
| ~~Technologie strukturierter lokaler Datenhaltung (ADR-011)~~ | **entschieden 2026-11-22: ADR-018** | – |
| Lokale Verschlüsselung (ADR-011) | Abwägung Schutzbedarf vs. Komplexität | Phase 2 |
| Exportformat (ADR-011) | Abhängig vom Datenmodell | Phase 5 |
| Sync-Strategie, Konfliktauflösung, Upgrade/Downgrade, Mehrgerätenutzung (ADR-011) | Erst mit Plus relevant | Phase 7 |
| Paket für lokale Erinnerungen; Erinnerungen im Free-MVP ja/nein (ADR-015) | Neue Abhängigkeit, Produktfrage | Phase 5 |
| Server-Push in Plus ja/nein (ADR-015) | Produktfrage | Phase 10 |
| Lokale Signalwortprüfung in Free (ADR-017) | Erfordert fachliche Ausarbeitung | Phase 1/5 |
| Nutzungslimits Plus (ADR-014) | Erfordert Kosten- und Nutzungsdaten | Phase 8 |
| Gesprächszusammenfassungen speichern ja/nein (ADR-014) | Datenminimierung vs. Nutzen | Phase 8 |
| Analytics in Free ja/nein; Monitoring-/Error-Tracking-/Analytics-Tooling | Free ohne verpflichtende Cloudverbindung; Datenschutz; Analytics-Prinzipien sind spec-seitig vorgegeben (`MASTER_SPEC.md` §82), Tool-Wahl nicht | Phase 6 |
| `LifeCompass`-Versionierungsstrategie (ADR-003) | Hängt vom neuen Datenmodell ab | Phase 2 (lokal) / Phase 7 (Cloud) |
| Passwortloser E-Mail-Auth-Mechanismus (ADR-009) | UX/Security/Recovery-Abwägung | Phase 7 |
| Schwellenkriterium Edge Functions → dediziertes Backend (ADR-006) | Erfordert reale Nutzungsdaten | nach Plus-Launch |
| Konkrete Modellwahl beim KI-Anbieter (ADR-005) | Implementierungsdetail | Phase 8 |
| Retention-Fristen für Memory/Insights/Conversations | Abwägung Nutzen vs. Datenminimierung | Phase 7/8 |
| Rechtliche Prüfung KI-Anbieter (DPA, Datenresidenz, Zero Data Retention) (ADR-005) | vor produktivem Plus-Betrieb | Phase 8 |
| iOS-Signing-Strategie in CI (ADR-010) | Erst relevant mit CI/CD | später |
| Einsatz von `pgvector` | Zukunftsoption | bei Bedarf nach Phase 10 |
| Multi-Provider-Ansatz für KI | unnötige Komplexität vor Prototyp | bei Bedarf |
| Technische Umsetzung „Möglichkeiten im Alltag“ | Produktanforderung erst als spätere Ausbaustufe beschlossen (`MASTER_SPEC.md` §9a); Vorprüfung siehe unten | bei Einplanung der Ausbaustufe |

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
  - Der Aufruf erfordert einen API-Schlüssel, deshalb ist er **nur serverseitig** möglich (Edge Function, Schlüssel in Secrets; sinngemäß wie `ARCHITECTURE.md` §7.2).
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
                └─► ADR-011 Local-first (Free + Plus: Gerät ist primäre Datenquelle)
                         └─► ADR-015 lokale Erinnerungen · ADR-017 Schutzlogik ohne KI

ADR-012 Free/Plus ──► bestimmt, was nur Plus nutzt:

  nur Plus:
  ADR-002 Supabase ──┬──► ADR-003 PostgreSQL
                      ├──► ADR-006 Edge Functions ──► ADR-014 reduzierte Pipeline
                      └──► ADR-009 Auth ──► ADR-013 (nur Plus)

  ADR-005 OpenAI ─────────► aufgerufen NUR über Interface in ADR-006
  ADR-008 RevenueCat ─────► Webhook in ADR-006 → subscriptionTier (free | plus)
  ADR-007 FCM ────────────► zurückgestellt (ADR-015)

ADR-010 GitHub Actions ─► späterer Zugriff auf Secrets aus ADR-002/005/008
ADR-016 Dokumentstruktur
```
