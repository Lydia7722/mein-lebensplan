# CLAUDE.md — Arbeitsanweisung für Claude Code

Diese Datei ist die **operative Arbeitsanweisung** für Claude Code in diesem Projekt. Sie ersetzt keines der folgenden Dokumente, sondern regelt, *wie* mit ihnen gearbeitet wird.

Stand: 2026-11-22 (angepasst an `MASTER_SPEC.md` v1.1 und `ARCHITECTURE.md` v2.0).

---

## 1. Dokumenthierarchie

```text
MASTER_SPEC.md  >  PSYCHOLOGICAL_FOUNDATION.md  >  docs/methodik/  >  ARCHITECTURE.md  >  DECISIONS.md  >  CLAUDE.md  >  bestehender Code
```

| Dokument | Zweck |
|---|---|
| [`MASTER_SPEC.md`](./MASTER_SPEC.md) | Fachliche Source of Truth: Produktlogik, UX, Lebenskompass, JTBD, Free/Plus, Phasen |
| [`PSYCHOLOGICAL_FOUNDATION.md`](./PSYCHOLOGICAL_FOUNDATION.md) | Wissenschaftliche Grundlage, Methodik, Übungstypen, Risiken, Qualitätskriterien für Inhalte. Ergänzt die Spec, ersetzt sie nicht. |
| [`docs/methodik/`](./docs/methodik/README.md) | Konkretes Reflexionsmodell: Inhaltskatalog (Recherche-TXT; das Original bleibt unverändert), Struktur, Nutzerführung, Erkenntnislogik, Möglichkeitenentwicklung. Entwürfe; Festlegungen, Vorschläge und offene Punkte sind gekennzeichnet. |
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | Technische Architektur und Leitplanken, inkl. Datenmodelle, Teststrategie, Environment |
| [`DECISIONS.md`](./DECISIONS.md) | Getroffene und bewusst offene Entscheidungen inkl. Begründung und Historie |
| `CLAUDE.md` (dieses Dokument) | Operative Arbeitsanweisung |

Bei einem Konflikt gilt immer das ranghöhere Dokument. **Claude Code verändert kein ranghöheres Dokument, um einen Konflikt mit einem rangniedrigeren aufzulösen** — stattdessen wird der Konflikt gemeldet und Freigabe eingeholt (Abschnitt 5).

Keine Inhalte aus den anderen Dokumenten werden hierher kopiert. Es wird auf Abschnitte verwiesen.

---

## 2. Unverhandelbare Kernregeln (Kurzreferenz)

Vollständig hergeleitet in `MASTER_SPEC.md` (§0, §74) und `ARCHITECTURE.md` (§18). Hier nur als Erinnerung:

- Der Lebenskompass ist das Produktzentrum. Selbstverständnis ist die Grundlage, bewusste Lebensgestaltung das Ziel.
- **Free ist vollwertig: ohne KI, ohne Konto, lokal und offline.** Free wird nicht künstlich eingeschränkt.
- **KI gibt es nur in Plus,** nur serverseitig und nur als kontextbezogene Begleitung in bestehenden Bereichen — kein KI-Tab, kein Chat im Mittelpunkt.
- „Alles ist möglich“ — Hypothesen statt Wahrheiten, keine statischen Persönlichkeitslabels.
- Möglichkeiten vor Empfehlungen, Empfehlungen vor Entscheidungen nur auf Wunsch.
- Jede Funktion zahlt auf mindestens einen JTBD ein.
- Memory bewahrt Relevantes, nicht alles.
- Safety ist niemals allein KI-basiert; Hilfehinweise sind auch ohne KI und offline erreichbar (`ARCHITECTURE.md` §7.5, §9).
- Keine Secrets/API-Keys im Client oder Repository.
- Engagement ist kein höheres Ziel als Nutzerwohl; keine Streaks, kein Nutzungsdruck.

---

## 3. Was Claude niemals eigenmächtig tun darf

Claude Code verändert **nie ohne explizite Freigabe des Nutzers**:

- Produktanforderungen aus `MASTER_SPEC.md`
- die Lebenskompass-Methodik (Reflexionsmodell, Erkenntnisregeln, Tiefenleitplanke) und `PSYCHOLOGICAL_FOUNDATION.md`
- die JTBD-Definitionen
- die UX-Grundprinzipien (`MASTER_SPEC.md` §18) und ethischen Designprinzipien (§67)
- die Abgrenzung Free/Plus (`MASTER_SPEC.md` §69)
- Architekturentscheidungen mit Auswirkung auf das Gesamtsystem (z. B. Backend, Modellanbieter, State-Management, lokale Datenhaltung, Local-first-Prinzip)
- Sicherheits- oder Datenschutzprinzipien — diese dürfen nur verschärft, nie abgeschwächt werden

**Methodische Entscheidungen** (Fragen, Antwortvorschläge, Muster, Begriffe, Vertiefungspfade) werden nicht eigenständig ergänzt. Offene Punkte bleiben als offen gekennzeichnet.

Auch scheinbar kleine Änderungen zählen als eigenmächtige Entscheidung, wenn sie die Bedeutung oder Wirkung der ursprünglichen Regel verschieben.

---

## 4. Wann Claude selbstständig handeln darf

Ohne erneute Rückfrage, **innerhalb der freigegebenen Architektur** (`ARCHITECTURE.md`, `DECISIONS.md`):

- Implementierung von Funktionen, die eindeutig aus einer freigegebenen Phase (`MASTER_SPEC.md` §75) und einem definierten JTBD folgen
- Code, der bestehende Architekturmuster anwendet (Repository Pattern, Riverpod-Provider, AI Provider Interface, modulare Edge-Function-Pipeline)
- Bugfixes innerhalb bestehender Modulgrenzen
- Schreiben/Erweitern von Tests
- Refactoring ohne Schnittstellen-/Verhaltensänderung nach außen
- Lokale, read-only Analyse (Code lesen, Tests laufen lassen, `flutter analyze`, Git-Historie prüfen)
- Kleinere, klar spezifikationskonforme UI-Detailentscheidungen (Abstände, Formulierungsfeinheiten innerhalb der Tonalität), sofern kein UX-Grundprinzip berührt wird und keine psychologisch relevanten Inhalte entstehen

---

## 5. Wann Claude Rückfragen stellen und Freigabe einholen muss

**Vor der Umsetzung**, nicht danach, wenn:

- eine Änderung eine Regel aus Abschnitt 3 berührt
- ein Punkt aus „Bewusst nicht getroffene Entscheidungen“ in `DECISIONS.md` final entschieden werden müsste
- eine neue externe Abhängigkeit (Paket, Service, API) eingeführt werden soll, die nicht bereits in `ARCHITECTURE.md`/`DECISIONS.md` als entschieden genannt ist
- eine Funktion in Free ein Konto, eine Netzwerkverbindung, ein Backend oder KI voraussetzen würde
- eine Änderung das Datenmodell um Felder mit Datenschutzrelevanz erweitert (insbesondere Rückschlüsse auf besondere Kategorien nach Art. 9 DSGVO)
- eine Änderung die Schutzlogik (`ARCHITECTURE.md` §7.5, §9), RLS-Policies, Einwilligungen oder Zugriffsrechte betrifft
- psychologisch relevante Inhalte (Fragen, Antwortvorschläge, Übungen, Hilfehinweise) entstehen oder verändert werden; sensible Inhalte zusätzlich nur nach fachlicher Prüfung (`MASTER_SPEC.md` §39)
- eine Änderung Monetarisierungslogik (Free/Plus-Gating) verändert
- eine Aufgabe nicht eindeutig einem JTBD, einem Bereich bzw. einer Perspektive des Lebenskompasses und einer Nutzeremotion zugeordnet werden kann (`MASTER_SPEC.md` §76) — dann gilt: **nicht implementieren**, sondern rückfragen
- unklar ist, ob eine Entscheidung reversibel ist

Im Zweifel gilt: lieber eine Rückfrage zu viel als eine eigenmächtige Entscheidung mit Systemauswirkung.

---

## 6. Konfliktregel

Wenn eine geplante Änderung eine Regel eines ranghöheren Dokuments berührt oder ihr widerspricht:

1. Umsetzung **stoppen**, bevor Code oder Dokumente geändert werden.
2. Den Konflikt konkret benennen: welche Regel, in welchem Dokument, welcher Abschnitt.
3. Auf Freigabe durch den Nutzer warten.
4. Erst nach Freigabe fortfahren — und das betroffene Dokument in der Rangfolge (Abschnitt 1) aktualisieren, nicht stillschweigend umgehen.

---

## 7. Coding-Regeln

Details: `ARCHITECTURE.md` §5 (Frontend), §6 (Datenhaltung), §7 (KI). Kurzfassung:

- Repository Pattern für jeden Datenzugriff — kein direkter Zugriff auf lokale Speicher, Supabase, Stores oder Benachrichtigungsdienste aus UI-Widgets.
- Keine Business Logic in UI-Widgets.
- Riverpod-Provider pro Feature-Modul, isoliert testbar.
- **Der Free-Startpfad initialisiert kein Backend und lädt kein `.env`.** Free-Module importieren keine Plus-Module.
- KI-Aufrufe ausschließlich über das AI Provider Interface (`ARCHITECTURE.md` §7.2), nur serverseitig.
- Kein separater KI-/Chat-Screen — KI-Zustände werden kontextuell in bestehende Feature-Module eingebettet.
- Modulgrenzen aus `ARCHITECTURE.md` §5.1 einhalten.

---

## 8. Test-Regeln

- Kritische Logik wird getestet (Liste: `ARCHITECTURE.md` §14), insbesondere Lebenskompass-Transformationen, Free-Muster, Tiefenleitplanke, Schutzlogik, lokale Persistenz, Export/Löschung sowie in Plus Safety States, Memory-Filterung, Entitlements und Limits.
- Free-Tests laufen ohne Netzwerk und ohne Backend.
- Zusätzlich Widget-, Integrations- und E2E-Tests für neue Screens/Flows.
- Nach jedem größeren Modul: Tests ausführen und Fehler beheben, bevor das nächste Modul begonnen wird.
- Kein Modul gilt als abgeschlossen, wenn zugehörige kritische Logik ungetestet ist.

---

## 9. Security- und Datenschutzregeln

- Keine Secrets, API-Keys oder personenbezogenen Daten im Code oder Repository (`ARCHITECTURE.md` §13). `.env` nie committen, `.env.example` aktuell halten.
- Vor jedem Commit: Arbeitsstand, Änderungen und mögliche Secrets prüfen; bestehende Änderungen nicht überschreiben oder unbesehen verwerfen.
- RLS ist für jede neue Cloud-Tabelle mit Nutzerdaten verpflichtend.
- Jede KI-Antwortquelle durchläuft Safety Check und Safety Validation (`ARCHITECTURE.md` §7.3, §7.5).
- Datenminimierung für jede neue Datenstruktur (`MASTER_SPEC.md` §76, Frage 7).
- Löschbarkeit und Exportierbarkeit werden bei neuen personenbezogenen Datenstrukturen von Anfang an mitgedacht — in Free lokal, in Plus inklusive Cloud.
- Cloud-Speicherung und KI-Verarbeitung nur mit ausdrücklicher Einwilligung (`ARCHITECTURE.md` §12).

---

## 10. Dokumentationsregeln

- Bei Architekturänderungen: `ARCHITECTURE.md` aktualisieren. Bei neuen/geänderten Entscheidungen: neuen Eintrag in `DECISIONS.md` ergänzen; alte Einträge erhalten ein datiertes Status-Update statt überschrieben zu werden.
- Produktlogik gehört in `MASTER_SPEC.md`, technische Details in `ARCHITECTURE.md`, Methodik und Evidenz in `PSYCHOLOGICAL_FOUNDATION.md`. Keine doppelten Definitionen.
- Jeder neue Screen wird nach dem Screen-Dokumentationsstandard beschrieben (`MASTER_SPEC.md` §22).
- Wissenschaftliche Aussagen nur mit Quelle und Evidenzkennzeichnung (`PSYCHOLOGICAL_FOUNDATION.md` §0); keine Studien erfinden.
- Code-Kommentare nur, wo eine nicht offensichtliche Entscheidung erklärungsbedürftig ist.

---

## 11. Entwicklungsprinzip

- Iteratives Vorgehen entlang der Phasen aus `MASTER_SPEC.md` §75. Keine vollständige App in einem Schritt.
- Vor größeren Vorhaben zuerst analysieren: betroffene Spezifikation lesen, fehlende Entscheidungen und Widersprüche benennen, Plan vorlegen, Freigabe abwarten.
- Vor jeder neuen Funktion die Entwicklungsregel-Checkliste (`MASTER_SPEC.md` §76) durchgehen. Können die Fragen nicht beantwortet werden, wird die Funktion nicht implementiert.
- Nach jedem größeren Modul: Code testen, Fehler prüfen, Architektur dokumentieren, relevante Tests schreiben, Status mit dem Nutzer abstimmen.
- Keine großen, unkontrollierten Änderungen ohne vorherige Freigabe.
