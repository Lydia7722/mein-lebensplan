# Katalog-Kennzahlen und Leerlauf-Messung vor und nach K1–K5

Stand: 2026-11-30 · PO-Auftrag „Nutzertest-APK ‚Lebenskompass‘“ (2026-11-29), Abschnitte 1 und 5 · Entscheidung: `DECISIONS.md` ADR-020

Werkzeuge (reproduzierbar, fester Seed):

```text
dart run tool/measure/catalog_metrics.dart [katalog.json]
dart run tool/measure/idle_rate.dart
```

„Vorher“ ist der Katalog von Commit `89f2c3f`, „Nachher“ der Katalog nach S8.

## Katalog-Kennzahlen

| Kennzahl | Vorher | Nachher | Ziel |
|---|---|---|---|
| Kernfragen ohne Optionen (reiner Freitext) | 190 von 260 (73 %) | 100 von 260 (38 %) | ≤ 40 % (K1) |
| Zellen mit ≥ 2 Fragen mit Optionen | 6 von 70 | 70 von 70 | 70 (K1) |
| Optionen | 861 | 1525 | – |
| Optionen mit Querverbindung, je Bereich 1–10 | 7·4·3·1·2·3·1·1·1·1 (24) | 10·6·5·6·7·7·6·7·6·5 (65) | ≥ 4 je Bereich (K3) |
| Optionen mit Spannungspol, je Bereich 1–10 | 8·9·6·2·1·4·4·6·3·3 (46) | 16·16·9·6·5·12·11·12·7·11 (105) | Bereiche 4–10: ≥ 2 Paare mit beiden Polen (K4, per Test geprüft) |
| Ideen, je Bereich 1–10 | 7·5·5·5·5·5·5·5·5·5 (52) | 14·12·13·13·12·12·13·12·13·12 (126) | ≥ 12 je Bereich (K5) |
| Ideen kostenlos/niedrigschwellig | 0 (nicht erfasst) | 68 von 126 (54 %) | ≥ ⅓ (K5) |
| Ideen je Richtung | m1 4, m2 2, m3 2, m4 13, m5 8, m6 0, m7 7, ohne 16 | m1 23, m2 15, m3 17, m4 23, m5 20, m6 10, m7 18 | M1–M7, M3 und M7 je Bereich (K5) |
| Redaktionsstatus der Fragen | 147 redigiert, 182 Entwurf | 329 redigiert | alle redigiert (K8) |

**Verteilung der Bedürfnisse** (Optionen je Kategorie)

| | Vorher | Nachher |
|---|---|---|
| Verbundenheit | 12 | 44 |
| Unterstützung | 18 | 41 |
| Struktur | 15 | 34 |
| Selbstbestimmung | 6 | 32 |
| Wirksamkeit/Können | 3 | 31 |
| Sicherheit | 11 | 25 |
| Ruhe | 11 | 20 |
| Anerkennung | 9 | 11 |
| Freude | 5 | 10 |
| Sinn | 4 | 8 |
| Gesundheit | 7 | 8 |
| Freiheit | 3 | 7 |

**Werte** (vorher → nachher): Fürsorge 15→29, Freiheit 10→18, Fairness 10→17, Verlässlichkeit 11→14, Ruhe 7→14, Tradition 11→13, Sicherheit 7→12, Sinn 10→12, Freude 6→12, Wachstum 5→11, Leistung 6→10, Schönheit 7→9, Authentizität 5→9, Abwechslung 2→4, Einfluss 2→4.

## Leerlauf-Messung

300 Läufe je Bereich auf dem echten Katalog. Simuliertes Verhalten: direkter Einstieg je Bereich; 80 % Option, 10 % offen lassen, 5 % überspringen, 5 % Freitext; zufällige Wahl am Angebot einschließlich „weiter anschauen“; Ende nach 3 Angeboten oder 60 Schritten.

**Leerlauf** = Kern erreicht, aber kein Erkenntnis- oder Möglichkeitenangebot in der Sitzung.

| Kennzahl (gesamt) | Vorher | Nachher |
|---|---|---|
| Kern vollständig | 98,6 % | 98,6 % |
| **Leerlauf** | **2,0 %** | **1,9 %** |
| Leerlauf unter Sitzungen mit vollständigem Kern | 2,0 % | 2,0 % |
| Ø Fragen bis zum ersten Angebot | 2,4 | 2,4 |
| Sitzungen mit Erkenntnisangebot | 72,3 % | 70,6 % |
| Sitzungen mit Möglichkeitenangebot | 90,7 % | 91,0 % |
| erstes Angebot enthält Erkenntnis oder Möglichkeiten | 5,2 % | 5,2 % |
| Muster-Erkenntnis (Typ B–E) angeboten | 48,2 % | 47,6 % |

Nachher je Bereich (Kern · Leerlauf · Ø Fragen · Erkenntnis · Möglichkeiten · Muster):

| Bereich | Kern | Leerlauf | Ø Fragen | Erkenntnis | Möglichkeiten | Muster |
|---|---|---|---|---|---|---|
| 1 Arbeit & Beruf | 99,7 % | 2,0 % | 2,5 | 76,0 % | 91,0 % | 49,7 % |
| 2 Finanzen & Sicherheit | 99,7 % | 2,0 % | 2,7 | 68,0 % | 93,3 % | 32,3 % |
| 3 Gesundheit & Wohlbefinden | 95,0 % | 2,0 % | 2,4 | 73,3 % | 86,7 % | 49,0 % |
| 4 Liebe & Partnerschaft | 98,7 % | 2,0 % | 2,3 | 68,3 % | 92,3 % | 42,0 % |
| 5 Familie & Freundschaften | 98,7 % | 3,0 % | 2,3 | 75,3 % | 90,0 % | 48,3 % |
| 6 Wohnen & Lebensumfeld | 98,7 % | 1,0 % | 2,4 | 80,7 % | 90,7 % | 63,7 % |
| 7 Freizeit & Erleben | 98,7 % | 2,0 % | 2,4 | 76,0 % | 90,7 % | 61,0 % |
| 8 Persönliche Entwicklung | 98,7 % | 2,0 % | 2,4 | 78,0 % | 89,0 % | 53,0 % |
| 9 Sinn & innere Ausrichtung | 99,0 % | 1,3 % | 2,4 | 31,7 % | 95,7 % | 16,3 % |
| 10 Alltag & Lebensgestaltung | 99,0 % | 2,0 % | 2,4 | 78,3 % | 90,7 % | 60,7 % |

## Einordnung

- Das Ziel „Leerlauf unter 20 %“ ist vorher und nachher deutlich erreicht.
- Die Anreicherung verändert die ersten Schritte kaum: Die ergänzten Optionen liegen bei Fragen, die meist erst nach dem ersten Angebot gestellt werden. Ihre Wirkung (weniger Freitext, mehr Bedürfnis- und Wertekategorien für spätere Muster) zeigt diese Simulation nur begrenzt. Der Nutzertest soll das prüfen (`docs/test/NUTZERTEST.md`).
- Auffällig bleibt **Bereich 9 Sinn**: Erkenntnisangebote in 31,7 % und Muster in 16,3 % der Läufe, deutlich weniger als in anderen Bereichen. Regeln wurden dafür nicht verändert (Vorgabe des Auftrags); offener Punkt für den Product Owner.
- Die Simulation ersetzt keinen Nutzertest. Sie misst die Entscheidungslogik, nicht das Erleben.

---

## Nachtrag 2026-12-01: Bereich „Sinn & innere Ausrichtung“

PO-Auftrag 2026-12-01, Punkt 5. Behebung nur über Inhalte und Metadaten; Regeln und Schutzmerkmale unverändert. Werkzeug: `dart run tool/measure/insight_diagnosis.dart`.

**Ursache.** Im Bereich Sinn führt die Ausgangsfrage nach der Situation zur **Werte-Frage**; in den anderen Bereichen ist es die Bedürfnis-Frage. Danach folgen meist der Pfad „Warum ist dir das wichtig?“ (Freitext, ohne Merkmale) und die erste Spannungsfrage. Die Optionen dieser Fragen trugen kaum Merkmale, aus denen Erkenntnisse entstehen:

- keine Ressourcen (Typ A),
- fast keine Querverbindungen (Typ D),
- keine Richtungen (Typ E).

Typ B entsteht erst über mehrere Bereiche oder Sitzungen und ist in dieser Einzelsitzungs-Simulation überall 0.

| Kandidaten reif (% der Läufe), vorher | A | C | D | E |
|---|---|---|---|---|
| andere Bereiche (Spanne) | 52–65 | 0–5 | 0–13 | 27–58 |
| Sinn | 21 | 5 | 4 | 8 |

**Änderung** (`tool/catalog/editorial.dart`, Abschnitt „Sinn-Analyse“):

- *Ressource* bei „Ich bin religiös oder spirituell verbunden.“, „Ich fühle mich mit Natur oder Gemeinschaft verbunden.“ und „Mein Leben gibt mir Sinn und Halt.“
- *Querverbindungen* bei:
  - „Ich engagiere mich …“ → Freizeit
  - „… Natur oder Gemeinschaft …“ → Familie & Freundschaften
  - „Ich habe wenig Zeit für das, was mir wichtig ist.“ → Alltag
  - „Meine Werte kollidieren mit äußeren Anforderungen.“ → Arbeit
  - „Ich suche nach neuer Richtung.“ → Persönliche Entwicklung

Verworfen nach Messung:

- Querverbindungen an den Werte-Optionen: Sinn wäre auf 90 % gestiegen, und schon das erste Angebot hätte in 73 % der Läufe eine Erkenntnis enthalten.
- Ressource an „Ich habe ein klares Gefühl für meine Richtung.“

| Sinn | vorher | nachher | andere Bereiche |
|---|---|---|---|
| mit Erkenntnisangebot | 31,7 % | **71,0 %** | 68,0–80,7 % |
| Muster-Erkenntnis (B–E) | 16,3 % | 44,0 % | 32,3–63,7 % |
| Leerlauf | 1,3 % | 1,0 % | 1,0–3,0 % |
| erstes Angebot mit Erkenntnis/Möglichkeiten | 5,0 % | 37,7 % | 2,0–8,3 % |
| Gesamt: mit Erkenntnisangebot | 70,6 % | 74,5 % | – |

**Offen:**

- Im Bereich Sinn enthält das erste Angebot häufiger eine Erkenntnis (meist „Zu ‚Was ich mitbringe‘ hinzufügen“ nach einer Halt gebenden Situation). Das ist regelkonform, aber anders als in den übrigen Bereichen.
- „Ich erlebe Zweifel oder Verlust an Orientierung.“ ist über das Schlüsselwort „Verlust“ als *sensibel* und *Trauer* markiert. Fachlich zu prüfen (FP); nicht geändert, weil das die Schutzmerkmale beträfe.
