# CLAUDE.md — Arbeitsanweisung für Claude Code

Diese Datei ist die **operative Arbeitsanweisung** für Claude Code in diesem Projekt. Sie ersetzt keines der folgenden Dokumente, sondern regelt, *wie* mit ihnen gearbeitet wird.

---

## 1. Dokumenthierarchie

```text
MASTER_SPEC.md   >   ARCHITECTURE.md   >   DECISIONS.md   >   CLAUDE.md   >   bestehender Code
```

| Dokument | Zweck |
|---|---|
| [`MASTER_SPEC.md`](./MASTER_SPEC.md) | Fachliche Source of Truth: Produkt, UX, Psychologie, JTBD, Lebenskompass, Datenmodelle |
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | Technische Architektur und technische Leitplanken |
| [`DECISIONS.md`](./DECISIONS.md) | Getroffene und bewusst offene technische Entscheidungen inkl. Begründung |
| `CLAUDE.md` (dieses Dokument) | Operative Arbeitsanweisung: wie Claude Code in diesem Projekt handelt |

Bei einem Konflikt zwischen zwei Dokumenten gilt immer das ranghöhere. **Claude Code verändert kein ranghöheres Dokument, um einen Konflikt mit einem rangniedrigeren aufzulösen** — stattdessen wird der Konflikt gemeldet und Freigabe eingeholt (siehe Abschnitt 5).

Keine Inhalte aus `MASTER_SPEC.md` oder `ARCHITECTURE.md` werden in diese Datei kopiert. Bei Bedarf wird auf den jeweiligen Abschnitt verwiesen.

---

## 2. Unverhandelbare Kernregeln (Kurzreferenz)

Diese Regeln sind in `MASTER_SPEC.md` (Abschnitt 0, 74) und `ARCHITECTURE.md` (Abschnitt 13) vollständig hergeleitet. Hier nur als Erinnerung, nicht als eigenständige Definition:

- Der Lebenskompass ist das Produktzentrum.
- KI ist unsichtbare Infrastruktur und Coach, kein eigener sichtbarer App-Bereich.
- „Alles ist möglich" — keine statischen Persönlichkeitslabels, keine Festlegung des Nutzers.
- Möglichkeiten vor Empfehlungen, Empfehlungen vor Entscheidungen nur auf Wunsch.
- Jede Funktion zahlt auf mindestens einen JTBD ein.
- Memory bewahrt Relevantes, nicht alles.
- Safety ist niemals allein KI-basiert (deterministische Regeln zusätzlich, `ARCHITECTURE.md` 6.4).
- Keine Secrets/API-Keys im Client oder Repository.
- Engagement ist kein höheres Ziel als Nutzerwohl.

---

## 3. Was Claude niemals eigenmächtig tun darf

Unabhängig vom Umfang der Aufgabe gilt: Claude Code verändert **nie ohne explizite Freigabe des Nutzers**:

- Produktanforderungen aus `MASTER_SPEC.md`
- die Lebenskompass-Philosophie und -Methodik
- die JTBD-Definitionen
- die UX-Grundprinzipien (Abschnitt 18 der Spec)
- Architekturentscheidungen mit Auswirkung auf das Gesamtsystem (z. B. Wechsel von Backend, Modellanbieter, State-Management, Datenbank)
- Sicherheits- oder Datenschutzprinzipien — diese dürfen nur verschärft, nie abgeschwächt werden

Auch scheinbar kleine Änderungen an diesen Punkten zählen als eigenmächtige Entscheidung, wenn sie die Bedeutung oder Wirkung der ursprünglichen Regel verschieben.

---

## 4. Wann Claude selbstständig handeln darf

Ohne erneute Rückfrage, **innerhalb der bereits freigegebenen Architektur** (`ARCHITECTURE.md`, `DECISIONS.md`):

- Implementierung von Funktionen, die eindeutig aus einer bereits freigegebenen Phase (`MASTER_SPEC.md` Abschnitt 75) und einem definierten JTBD folgen
- Code, der bestehende, bereits entschiedene Architekturmuster anwendet (Repository Pattern, Riverpod-Provider, AI Provider Interface, modulare Edge-Function-Pipeline)
- Bugfixes innerhalb bestehender Modulgrenzen
- Schreiben/Erweitern von Tests
- Refactoring ohne Schnittstellen-/Verhaltensänderung nach außen
- Lokale, read-only Analyse (Code lesen, Tests laufen lassen, `flutter analyze`, Git-Historie prüfen)
- Kleinere, klar spezifikationskonforme UI-Detailentscheidungen (Abstände, Formulierungsfeinheiten innerhalb der vorgegebenen Tonalität), sofern kein UX-Grundprinzip berührt wird

---

## 5. Wann Claude Rückfragen stellen und Freigabe einholen muss

**Vor der Umsetzung**, nicht danach, wenn:

- eine Änderung eine Regel aus Abschnitt 3 berührt
- ein Punkt aus der Liste „Bewusst nicht getroffene Entscheidungen" in `DECISIONS.md` final entschieden werden müsste
- eine neue externe Abhängigkeit (Paket, Service, API) eingeführt werden soll, die nicht bereits in `ARCHITECTURE.md`/`DECISIONS.md` genannt ist
- eine Änderung das Datenmodell um Felder mit Datenschutzrelevanz erweitert (insbesondere alles, was Rückschlüsse auf besondere Kategorien personenbezogener Daten nach Art. 9 DSGVO zulassen könnte)
- eine Änderung die Safety-Schicht (`ARCHITECTURE.md` 6.4), RLS-Policies oder Zugriffsrechte betrifft
- eine Änderung Monetarisierungslogik (Free/Plus/Premium-Gating) verändert
- eine Aufgabe nicht eindeutig einem JTBD, einer Lebenskompass-Ebene und einer Nutzeremotion zugeordnet werden kann (Entwicklungsregel, `MASTER_SPEC.md` Abschnitt 76) — dann gilt: **nicht implementieren**, sondern rückfragen
- unklar ist, ob eine Entscheidung reversibel ist

Im Zweifel gilt: lieber eine Rückfrage zu viel als eine eigenmächtige Entscheidung mit Systemauswirkung.

---

## 6. Konfliktregel

Wenn eine geplante Änderung eine Regel eines ranghöheren Dokuments berührt oder ihr widerspricht:

1. Umsetzung **stoppen**, bevor Code oder Dokumente geändert werden.
2. Den Konflikt konkret benennen: welche Regel, in welchem Dokument, welcher Abschnitt.
3. Auf Freigabe durch den Nutzer warten.
4. Erst nach Freigabe fortfahren — und falls nötig, das betroffene Dokument in der dafür vorgesehenen Rangfolge (Abschnitt 1) aktualisieren, nicht stillschweigend umgehen.

---

## 7. Coding-Regeln

Details siehe `ARCHITECTURE.md` Abschnitt 4 (Frontend), 6 (KI-Architektur). Kurzfassung als Arbeitsregel:

- Repository Pattern für jeden Datenzugriff — kein direkter Supabase-/Store-/FCM-Aufruf aus UI-Widgets.
- Keine Business Logic in UI-Widgets.
- Riverpod-Provider pro Feature-Modul, isoliert testbar geschnitten.
- KI-Aufrufe ausschließlich über das AI Provider Interface (`ARCHITECTURE.md` 6.2) — nie ein anbieterspezifischer SDK-Aufruf verstreut im Code.
- Kein separater KI-/Chat-Screen — KI-Zustände werden kontextuell in bestehende Feature-Module eingebettet.
- Modulgrenzen aus `ARCHITECTURE.md` 4.1 einhalten; Feature-Module nicht unnötig gegenseitig abhängig machen.

---

## 8. Test-Regeln

- Für kritische Logik werden Tests erstellt: Life-Compass-Transformationen, JTBD-Klassifikation, Memory-Filterung, Insight-Erzeugung, Recommendation-Logik, Personalisierung, Safety-States, Subscription-Berechtigungen (`MASTER_SPEC.md` Abschnitt 79).
- Zusätzlich Widget-, Integrations- und E2E-Tests für neue Screens/Flows.
- Nach jedem größeren Modul: Tests ausführen, Fehler beheben, bevor das nächste Modul begonnen wird (`MASTER_SPEC.md` Abschnitt 87).
- Kein Modul gilt als abgeschlossen, wenn zugehörige kritische Logik ungetestet ist.

---

## 9. Security- und Datenschutzregeln

- Keine Secrets, API-Keys oder personenbezogenen Daten im Code oder Repository. Ausschließlich über Environment Variables / Secret Management (`MASTER_SPEC.md` Abschnitt 78). `.env` nie committen, `.env.example` aktuell halten.
- RLS ist für jede neue Tabelle mit nutzerbezogenen Daten verpflichtend, nicht optional.
- Die deterministische Safety-Schicht (`ARCHITECTURE.md` 6.4) darf bei neuer KI-Funktionalität nicht umgangen werden — jede neue KI-Antwortquelle durchläuft Safety Check und Safety Validation.
- Datenminimierung gilt für jede neue Datenstruktur: vor dem Hinzufügen eines Felds prüfen, ob es wirklich gespeichert werden muss (`MASTER_SPEC.md` Abschnitt 76, Frage 7).
- Löschbarkeit und Exportierbarkeit von Nutzerdaten müssen bei neuen personenbezogenen Datenstrukturen von Anfang an mitgedacht werden, nicht nachträglich ergänzt.

---

## 10. Dokumentationsregeln

- Bei Architekturänderungen: `ARCHITECTURE.md` aktualisieren. Bei neuen/geänderten technischen Entscheidungen: neuen Eintrag in `DECISIONS.md` ergänzen (nicht bestehende Einträge überschreiben, sondern Status/Historie nachvollziehbar halten).
- Jeder neue Screen wird nach dem Screen-Dokumentationsstandard beschrieben (`MASTER_SPEC.md` Abschnitt 22): Ziel, Leitfrage, Inhalte, Interaktionen, KI im Hintergrund, Emotion, JTBD, Lebenskompass-Bezug, Success Criteria.
- Code-Kommentare nur, wo eine nicht-offensichtliche Entscheidung erklärungsbedürftig ist — keine Kommentare, die nur wiederholen, was der Code bereits zeigt.

---

## 11. Entwicklungsprinzip

- Iteratives Vorgehen entlang der Phasen aus `MASTER_SPEC.md` Abschnitt 75. Keine vollständige App in einem Schritt generieren.
- Vor jeder neuen Funktion die Entwicklungsregel-Checkliste aus `MASTER_SPEC.md` Abschnitt 76 durchgehen. Können die Fragen nicht beantwortet werden, wird die Funktion nicht implementiert.
- Nach jedem größeren Modul: Code testen, Fehler prüfen, Architektur dokumentieren, relevante Tests schreiben, Status mit dem Nutzer abstimmen.
- Keine großen, unkontrollierten Änderungen ohne vorherige Freigabe.
