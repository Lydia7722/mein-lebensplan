# Reflexionsmodell des Lebenskompasses – Struktur und Ergänzungen

**Stand:** 2026-11-22 · **Version:** v0.2 · **Status:** inhaltlich freigegeben (2026-11-22); offene Punkte siehe §10 und `NUTZERFUEHRUNG.md` §19. Mit [V], [FP] und [O] gekennzeichnete Inhalte bleiben vorläufig bzw. fachlich zu prüfen.
**Verhältnis zu anderen Dokumenten:**
- **Inhaltskatalog** (Fragen, Antwortoptionen, Unterthemen, Querverbindungen, nächste Schritte): [`lebenskompass_methodik_recherche.txt`](./lebenskompass_methodik_recherche.txt) (TXT). Dieses Dokument **ersetzt die TXT nicht,** sondern verweist auf sie und ergänzt sie.
- **Wissenschaftliche Grundlage:** [`PSYCHOLOGICAL_FOUNDATION.md`](../../PSYCHOLOGICAL_FOUNDATION.md)
- **Produktfestlegungen:** [`MASTER_SPEC.md`](../../MASTER_SPEC.md) §5–6
- **Wie die App den nächsten Schritt wählt:** [`NUTZERFUEHRUNG.md`](./NUTZERFUEHRUNG.md)

**Kennzeichnung in diesem Dokument:**

| Marke | Bedeutung |
|---|---|
| **[F]** | Festlegung des Product Owners (Quelle angegeben) |
| **[TXT]** | Inhalt aus der Recherchedatei, unverändert übernommen oder nur verwiesen |
| **[V]** | Vorschlag aus dieser Ausarbeitung, Freigabe offen |
| **[FP]** | Vor Veröffentlichung fachlich zu prüfen (sensibler Inhalt) |
| **[O]** | offene Entscheidung |

Das gesamte Modell ist eine **eigene konzeptionelle Synthese [S]** und nicht wissenschaftlich validiert (`PSYCHOLOGICAL_FOUNDATION.md` §0).

---

## 1. Aufbau

```text
EBENE 1 – LEBENSWELT          EBENE 2 – PERSPEKTIVEN          EBENE 3 – ERKENNTNISSE
10 Lebensbereiche        ×    7 Zugänge zum Verstehen    →    Hypothesen, Muster, Richtungen
+ Querschnittsthemen          (keine Reihenfolge,              (vom Nutzer bestätigt,
+ Lebenssituationen            keine Checkliste)                verändert, verworfen)
+ „Was ich mitbringe“
```

Drei Ergänzungen zur bisherigen Struktur:
1. **Querschnittsthemen** wie Gemeinschaft und Engagement liegen quer zu den Bereichen [F].
2. **Bereichsübergreifende Lebenssituationen** (Elternschaft, Pflege, Trennung, Trauer, Ruhestand, berufliche Neuorientierung) betreffen mehrere Bereiche zugleich [F], ausgearbeitet in §4 [V].
3. **„Was ich mitbringe“** ist eine bereichsübergreifende Sammlung von Interessen, Stärken, Fähigkeiten und Selbstbild, ohne Typologie und ohne eigenen Lebensbereich [V], §5.

Damit das Modell **ohne KI dynamisch** genutzt werden kann, tragen Antwortoptionen **Metadaten** (§6) [V]. Sie sind die Brücke zwischen Inhaltskatalog und Nutzerführung.

---

## 2. Ebene 1 – Lebensbereiche

### 2.1 Übersicht

| # | Lebensbereich | Umfasst | TXT |
|---|---|---|---|
| 1 | Arbeit & Beruf | Tätigkeit, Rolle, Belastung, Zusammenarbeit, Einkommen und Perspektive, Lernen, Sinn in der Arbeit, Übergänge (Ausbildung, Arbeitslosigkeit, Selbstständigkeit, Ruhestand), Grenze Arbeit/Privat | §3 |
| 2 | Finanzen & Sicherheit | Einkommen, Ausgaben, Schulden, Rücklagen, Wohn- und Lebenshaltungskosten, finanzielle Unsicherheit, Unterstützung und Leistungen, Geld und Lebensqualität | §4 |
| 3 | Gesundheit & Wohlbefinden [F] | körperliche Gesundheit, psychisches Wohlbefinden, Energie, Vitalität, Schlaf, Regeneration, Bewegung, Ernährung, Selbstfürsorge [F]; Erkrankung, Schmerz, Versorgung [TXT] | §5 |
| 4 | Liebe & Partnerschaft | Beziehung oder Single-Sein, Nähe, Intimität, Kommunikation, Konflikte, Autonomie, Trennung, vielfältige Beziehungsformen | §6 |
| 5 | Familie & Freundschaften | Herkunftsfamilie, Elternschaft, Pflege, Freundschaften, Nachbarschaft/Community, Loyalitäten, Einsamkeit | §7 |
| 6 | Wohnen & Lebensumfeld | Wohnung, Wohnkosten, Ruhe/Sicherheit, Nachbarschaft, Mobilität, Natur, Zusammenleben, Umzug, Zugehörigkeit zum Ort | §8 |
| 7 | Freizeit & Erleben | Erholung, Interessen, Kreativität, Bewegung und Natur, Kultur, Reisen, Spiel, Stille, Medien, Zeitautonomie | §9 |
| 8 | Persönliche Entwicklung [F] | Lernen, Wachstum, Entfaltung, Kompetenzen, Fähigkeiten, Selbstbild und Identität, persönliche Veränderung [F] | §10 |
| 9 | Sinn & innere Ausrichtung [F] | Bedeutung, persönliche Orientierung, Werte, Beitrag, die Frage, wofür ich meine Zeit und Energie einsetzen möchte [F] | §11 |
| 10 | Alltag & Lebensgestaltung | Tagesstruktur, Zeit und Rhythmus, Organisation, Routinen, Prioritäten, digitale Gewohnheiten, Wege, Verantwortung für andere im Alltag [TXT §12.1] | §12 |

Grundsätze [F]: Die Bereiche sind optional, nicht validiert und keine Skala. Werte und Bedürfnisse sind Perspektiven, keine Bereiche.

### 2.2 Querschnittsthemen [F/V]

Querschnittsthemen haben keinen eigenen Bereich. Sie werden in passenden Bereichen berücksichtigt und über Metadaten (§6, Feld `querschnitt`) bereichsübergreifend auffindbar gemacht [V].

| Querschnittsthema | Vorkommen in der TXT (Auswahl) | Vorgeschlagene Kennzeichnung [V] |
|---|---|---|
| Gemeinschaft und Engagement [F] | 7.1 „Nachbarschaft, Community und Zugehörigkeit“; 7.4 „Mehr Gemeinschaft oder Zugehörigkeit“; 9.6 „Verein oder Community“; 11.1 „Ethik, Verantwortung und Beitrag“; 11.4 „Mehr Beitrag oder Engagement“; 11.8 „Eine Engagementmöglichkeit recherchieren“ | `querschnitt: gemeinschaft` |
| Zeit und Energie | 3.3, 5.3, 9.3, 12.3 („Was gibt dir Energie, was nimmt dir Energie?“) | `querschnitt: energie` |
| Selbstbestimmung | in Bedürfnissen und Werten aller Bereiche | über `beduerfnis: autonomie` / `wert: selbstbestimmung` (§6) |

### 2.3 Abgrenzung Persönliche Entwicklung / Sinn – Zuordnung der TXT-Unterthemen [V]

Die TXT-Unterthemen bleiben unverändert. Vorgeschlagen wird nur, wo ein überschneidendes Thema **primär** betrachtet wird:

| Unterthema (TXT) | Primär in | Begründung |
|---|---|---|
| Selbstbild, Selbstakzeptanz und Selbstwert (10.1) | Entwicklung | Festlegung: Selbstbild gehört zu Entwicklung |
| Identität, Lebensphase und Wandel (10.1) | Entwicklung | Identität als *Veränderung des Selbst* |
| Identität, Zugehörigkeit und Weltbild (11.1) | Sinn | Identität als *Orientierung und Zugehörigkeit zu etwas* |
| Ziele, Prioritäten und persönliche Richtung (10.1) | Entwicklung | Ziele der *eigenen Entfaltung* (Was will ich lernen, können, verändern?) |
| Zukunft, Ziele und Lebensentwurf (11.1) | Sinn | *Wofür* möchte ich leben, Zeit und Energie einsetzen |
| Werte, Überzeugungen und Haltung (11.1) | Sinn | Festlegung: Werte als Orientierung gehören zu Sinn; Werte als Perspektive bleiben in allen Bereichen |

Faustregel [V]: **Entwicklung fragt „Wie möchte ich mich verändern und entfalten?“, Sinn fragt „Wofür und woraufhin?“.**

### 2.4 Sensible Bereiche und Unterthemen [F/FP]

Sensibel im Sinne von `MASTER_SPEC.md` §39 sind insbesondere:

| Bereich | Sensible Unterthemen (TXT) |
|---|---|
| 3 Gesundheit & Wohlbefinden | psychische Belastung und seelische Gesundheit, chronische Erkrankung, Schmerz, Körperbild/Essen |
| 2 Finanzen & Sicherheit | Schulden, Unfähigkeit, laufende Kosten zu decken, Abhängigkeit von Hilfe |
| 4 Liebe & Partnerschaft | belastende Beziehung, Kontrolle/Gewalt, Trennung, Sexualität |
| 5 Familie & Freundschaften | Konflikte, Bruch, Pflegeüberlastung, Einsamkeit |
| 6 Wohnen & Lebensumfeld | Wohnungsnot, Unsicherheit im Umfeld |
| 9 Sinn & innere Ausrichtung | Verlust, Krise, Leere, Religion/Weltanschauung |
| 8 Persönliche Entwicklung | Scham, starke Selbstkritik |

Für alle gilt die ergänzte Schutzlogik in §8.

---

## 3. Ebene 2 – Perspektiven als Zugänge

Die Perspektiven sind **unterschiedliche Zugänge** zu einer Situation, keine Stationen [F]. Für die Nutzerführung braucht jede Perspektive eine klare **Funktion:** Was trägt sie zum Verständnis bei, woran erkennt man, dass sie ergiebig ist, und wohin führt sie natürlicherweise?

| Perspektive | Klärt | Beitrag zum „Verständniskern“ (§3.2) | Ergiebig, wenn … | Natürliche Übergänge | Grübelrisiko |
|---|---|---|---|---|---|
| **1 Situation** | Was ist? Was hat sich verändert? | **Lage** | eine Veränderung, Unklarheit oder Belastung benannt wird | Erleben; bei Klarheit direkt Bedürfnisse | gering |
| **2 Erleben** | Wie geht es mir damit? | **Resonanz** | ein starkes oder ambivalentes Gefühl gewählt wird | Bedürfnisse; bei Belastung Ressourcen | **hoch** bei negativen Gefühlen |
| **3 Bedürfnisse** | Was brauche ich, was fehlt? | **Bedarf** | ein konkretes Bedürfnis benannt wird | Ressourcen; Wünsche & Richtung; Verknüpfen (gleiches Bedürfnis anderswo) | mittel |
| **4 Werte & Motive** | Was ist mir wichtig, warum? | **Bedeutung** | zwei Werte in Spannung stehen oder ein Motiv hinter einem Wunsch sichtbar wird | Spannungen; Wünsche & Richtung | mittel (abstrakt) |
| **5 Ressourcen & Möglichkeiten** | Was steht mir zur Verfügung? | (stärkt Handlungsfähigkeit) | etwas Vorhandenes benannt wird | Wünsche & Richtung; Möglichkeiten öffnen | gering; Gefahr toxischer Positivität |
| **6 Spannungen & Zusammenhänge** | Was passt zusammen, was widerspricht sich? | (verbindet) | eine Spannung oder ein Bereichszusammenhang benannt wird | Werte; Verknüpfen; Perspektivwechsel; Möglichkeiten | **hoch** |
| **7 Wünsche & Richtung** | Wie möchte ich es gestalten? | (Richtung; zählt nicht zum Kern) | eine Richtung außer „beobachten“ gewählt wird | Möglichkeiten öffnen; Abschluss | gering; Gefahr verfrühter Festlegung |

**Verwendung der Übergänge [F]:** Beim **automatischen** Erweitern (`NUTZERFUEHRUNG.md` R12) nutzt die App nur die natürlichen Übergänge dieser Tabelle. An einem **Wegpunkt** darf sie zusätzlich „Wo wirkt sich das noch aus?“ (Spannungen & Zusammenhänge) anbieten, wenn eine benannte Antwort ein **Querschnittsthema** trägt (§2.2), sowie Bereichsvorschläge aus einer Lebenssituation (§4). Diese wählt der Nutzer selbst (`NUTZERFUEHRUNG.md` §9.5).

### 3.1 Situation ist nicht Erleben [F]

Aus einer äußeren Situation wird **nie** automatisch auf das Erleben geschlossen (Auftrag 2026-11-22; OECD-Unterscheidung, TXT §1.1).
- Wer „Es ist eng, aber machbar“ wählt, wird nicht als „gestresst“ behandelt.
- Wer „Meine Gesundheit ist stabil“ wählt, wird nicht als „zufrieden“ behandelt.
- Das Erleben wird nur aus Antworten der Perspektive Erleben (oder ausdrücklichen Gefühlsangaben) übernommen.

Gleiches gilt umgekehrt: Wohlbefinden ist kein Beleg dafür, dass die äußere Lage unproblematisch ist (TXT §1.1).

### 3.2 Verständniskern [F]

Der Verständniskern ist eine **interne Orientierung,** ab wann passende Angebote (Erkenntnis, Verknüpfung, Möglichkeiten) sinnvoll sind. Er ist **kein Qualitätsurteil** über die Reflexion und **keine Voraussetzung** für jede hilfreiche Erfahrung: Hilfeführungen und ausdrückliche Nutzerwünsche funktionieren auch ohne Kern. Die App erzwingt keine Vollständigkeit der Perspektiven.

> **Lage oder Resonanz** (Situation oder Erleben) **+ Bedarf oder Bedeutung** (Bedürfnis oder Wert/Motiv) – jeweils **pro Faden** (Lebensbereich in einer Sitzung)

| Hälfte | Wird erfüllt durch |
|---|---|
| **Lage** | eine benannte Antwort auf eine **Situations-Frage**; **oder** eine bestätigte Brückenangabe aus einer Verknüpfung (`NUTZERFUEHRUNG.md` §9.4); **oder** eine Lebenssituation (§4), deren Bezug zu diesem Bereich der Nutzer bestätigt hat (`NUTZERFUEHRUNG.md` §5.5) |
| **Resonanz** | eine benannte Antwort auf eine **Erlebens-Frage** |
| **Bedarf** | eine benannte Antwort auf eine **Bedürfnis-Frage** |
| **Bedeutung** | eine benannte Antwort auf eine **Werte- oder Motiv-Frage** (auch Warum-Leiter); **oder** ein aus einem anderen Bereich übernommener Wert, den der Nutzer für diesen Bereich bestätigt hat (`NUTZERFUEHRUNG.md` §7) |

Ressourcen, Spannungen und Wünsche tragen **nicht** zum Kern bei. Situation und Erleben füllen dieselbe Hälfte, werden aber nicht gleichgesetzt; keine wird aus der anderen abgeleitet (§3.1).

**Freitext:**
- **Free:** Ein Freitext zählt für die Perspektive der Frage, auf die der Nutzer ihn gibt. Free interpretiert ihn nicht und leitet daraus keine Bedürfnisse, Werte, Lebensbereiche oder Belastung ab.
- **Plus:** Die KI darf Zuordnungen vorschlagen. Sie zählen erst nach Bestätigung durch den Nutzer.

| Kernstatus | Bedingung |
|---|---|
| **vollständig** | (Lage oder Resonanz) und (Bedarf oder Bedeutung) |
| **vorläufig** | eine Hälfte ist leer, weil Haupt- und Ausweichperspektive „offen gelassen“ wurden. Das ist ein **legitimer Reflexionsstand,** kein minderwertiges Ergebnis. |
| **unvollständig** | sonst |

Wie die Führung den Kern nutzt: `NUTZERFUEHRUNG.md` §7.

---

## 4. Bereichsübergreifende Lebenssituationen [F/V/FP]

**Festlegung [F]:** Lebenssituationen wie Elternschaft, Pflege, Trennung, Trauer, Ruhestand oder berufliche Neuorientierung werden bereichsübergreifend berücksichtigt.

**Vorgeschlagene Funktionsweise [V]:**
1. Eine Lebenssituation kann **ausdrücklich angegeben** werden: im offenen Einstieg als Auswahl („Ich bin gerade in einer besonderen Lebenssituation“) oder über passende Situations-Optionen der Bereiche (z. B. TXT 3.2 „Ich bin pflegend oder familiär eingebunden“). Sie wird **nie erschlossen.**
2. Sie wirkt als **Kontext,** nicht als Etikett [F]:
   - Sie **schlägt** möglicherweise betroffene Bereiche **vor** (mit ausdrücklich formuliertem Bezug, `NUTZERFUEHRUNG.md` §5.5, §9.5).
   - Sie löst **keine automatische Verknüpfung** aus. Eine Verknüpfung entsteht nur durch Bestätigung oder eigene Benennung des Nutzers.
   - Sie zählt nur dann als **Lage** eines Bereichs, wenn der Nutzer den Bezug zu diesem Bereich bestätigt hat (§3.2).
   - Sie aktiviert passende Formulierungs- und Schutzhinweise.
   - **Typische Spannungen** (Tabelle) werden nie unterstellt. Sie erscheinen höchstens als **Antwortoption** in einer Spannungs-Frage (§9).
3. Sie ist zeitlich: Der Nutzer kann sie jederzeit als „nicht mehr aktuell“ markieren.

| Lebenssituation | Häufig betroffene Bereiche | Typische Spannungen (als Fragen anbieten, nicht unterstellen) | Hilfreiche Perspektiven | Schutz- und Formulierungshinweise |
|---|---|---|---|---|
| **Elternschaft** (werdend, klein, jugendlich, erwachsen) | Familie, Partnerschaft, Arbeit, Alltag, Gesundheit, Finanzen | Fürsorge ↔ eigene Bedürfnisse; Zeit für Arbeit ↔ Familie; Partnerschaft ↔ Elternrolle | Bedürfnisse, Ressourcen, Spannungen | keine Ideale von „guter Elternschaft“; Erschöpfung ernst nehmen; bei Überlastung auf Unterstützungsangebote verweisen [FP] |
| **Pflege von Angehörigen** | Familie, Arbeit, Gesundheit, Finanzen, Alltag, Sinn | Verantwortung ↔ Selbstfürsorge; Loyalität ↔ Grenzen; Pflicht ↔ eigene Pläne | Erleben, Bedürfnisse, Ressourcen | Schuldgefühle nicht verstärken; Entlastung und Unterstützung anbieten (TXT 7.4 „Mehr Unterstützung bei Pflege“); Überlastung als Schutzsignal [FP] |
| **Trennung / Scheidung** | Partnerschaft, Familie, Wohnen, Finanzen, Gesundheit, Sinn | Abschied ↔ Neuanfang; Autonomie ↔ Einsamkeit | Erleben, Ressourcen, Wünsche (behutsam, nicht früh) | keine Bewertung, wer „schuld“ ist; bei Gewalt- oder Bedrohungshinweisen Schutzmodus (TXT 6.2) [FP] |
| **Trauer / Verlust** | Sinn, Familie, Gesundheit, Alltag, Partnerschaft | Festhalten ↔ Weitergehen (nicht als Aufgabe!) | Erleben (behutsam), Ressourcen, Sinn | **keine Möglichkeiten- oder Veränderungsführung von sich aus;** kein „nächster Schritt“-Druck; Tempo vollständig beim Nutzer; Hinweis auf Trauerbegleitung; bei Hoffnungslosigkeit Schutzmodus [FP] |
| **Ruhestand / Übergang** | Arbeit (Tagesstruktur), Sinn, Freizeit, Familie, Gesundheit, Finanzen | Freiheit ↔ Strukturverlust; Ruhe ↔ Bedeutung | Situation, Werte, Wünsche & Richtung | Arbeit-Fragen sprechen von Tagesstruktur und Tätigkeit statt Beruf |
| **Berufliche Neuorientierung** | Arbeit, Finanzen, Entwicklung, Sinn, Familie | Sicherheit ↔ Freiheit; Bewährtes ↔ Neues | Werte, Ressourcen, Möglichkeiten | Life-Design-Logik: erproben statt „passenden Beruf finden“ (`PSYCHOLOGICAL_FOUNDATION.md` §2.9) |

**Weitere Kandidaten [O]:** schwere Erkrankung, Arbeitslosigkeit, Umzug/neuer Ort, Migration (TXT §18), Studium/Ausbildungsbeginn. Ob diese als eigene Lebenssituationen geführt werden, ist offen.

---

## 5. „Was ich mitbringe“ – übergreifende persönliche Merkmale [V]

**Auftrag:** Interessen, Stärken, Fähigkeiten und Selbstverständnis berücksichtigen, ohne Typologie und ohne zusätzlichen Lebensbereich.

**Vorschlag:** eine **bereichsübergreifende, vom Nutzer geführte Sammlung** „Was ich mitbringe“.

| Aspekt | Regel |
|---|---|
| Quellen | nur ausdrückliche Angaben: Ressourcen-Optionen aller Bereiche (z. B. TXT 3.6 „Organisationsfähigkeit“, 10.6 „Anpassungsfähigkeit“), Interessen aus Freizeit (9.6), Energiequellen (3.3, 9.3), eigene Freitexte |
| Aufnahme | nur auf Nachfrage: „Du hast *Organisationsfähigkeit* genannt. Möchtest du das zu ‚Was ich mitbringe‘ hinzufügen?“ (TXT §14.2: „Soll das als mögliche Ressource gespeichert werden?“) |
| Darstellung | eine Liste in den Worten des Nutzers, gruppiert nach *Interessen*, *Fähigkeiten und Stärken*, *Erfahrungen*, *Unterstützung durch andere*; **ohne** Rangfolge, Punktwerte, Typbezeichnung oder Profilsatz („Du bist ein …“) |
| Nutzung | als Ressource in jedem Bereich und bei der Möglichkeitenentwicklung (`MOEGLICHKEITEN.md` §3) |
| Selbstbild | Aussagen über sich selbst (z. B. aus 10.2/10.3) werden **nicht** automatisch aufgenommen; Selbstbild bleibt Reflexionsgegenstand in Bereich 8 |
| Veränderung | jeder Eintrag datiert, jederzeit änder- und löschbar |

Damit ist die frühere Ebene „Was macht mich aus?“ (`MASTER_SPEC.md` §6.7, dort als offen markiert) **inhaltlich** abgedeckt, ohne Persönlichkeitsprofil. Als eigener Ort in der App sichtbar: **[F] 2026-12-01** – Abschnitt „Was ich mitbringe“ im Kompass, ansehen, ergänzen, löschen (`DECISIONS.md` ADR-020, Status-Update).

---

## 6. Antwort-Metadaten – Grundlage der Führung ohne KI [V]

### 6.1 Zweck

Free darf keine Freitexte interpretieren (keine KI) und Erkenntnisse nur aus **ausdrücklich gegebenen** Antworten bilden [F]. Damit die Führung trotzdem dynamisch ist, trägt **jede Antwortoption redaktionell vergebene Metadaten.** Die App „versteht“ dann nicht den Menschen, sondern weiß, was eine gewählte Option methodisch bedeutet. Das ist transparent, prüfbar und deterministisch.

In Plus kann die KI Freitexte auf **dasselbe Vokabular** abbilden. Diese Abbildung ist ein Vorschlag und wirkt erst nach Bestätigung durch den Nutzer (`NUTZERFUEHRUNG.md` §15).

### 6.2 Vokabular

| Feld | Werte | Zweck |
|---|---|---|
| `bereich` | 1–10 | Zuordnung |
| `perspektive` | 1–7 | Zuordnung |
| `beduerfnis` | Kategorien aus 6.3 | Muster „gleiches Bedürfnis in mehreren Bereichen“ |
| `wert` | Kategorien aus 6.4 | Wertemuster, Spannungen |
| `spannungspol` | ID eines Spannungspaars (§9) + Pol A/B | Spannungserkennung |
| `querverbindung` | Zielbereich(e) | Vorschlag „Verknüpfen“ |
| `belastung` | `keine` / `spuerbar` / `hoch` | **einzige Quelle** für Belastungssignale in Free (`NUTZERFUEHRUNG.md` §8). Präzisierungen (z. B. „Zeitdruck“) erhalten in der Regel `keine`. Zuordnung [FP]. |
| `haeufigkeit` | z. B. `selten` / `oft` / `dauerhaft` | Häufigkeits- und Dauerangaben. **Erzeugt und erhöht keine Belastung.** |
| `schutz` | `nein` / `sensibel` / `schutzsignal` | Schutzlogik (§8) |
| `richtung` | `veraendern` / `stabilisieren` / `beobachten` / `offen` | Bereitschaft für Möglichkeiten |
| `ressource` | ja/nein | Aufnahme in „Was ich mitbringe“ |
| `lebenssituation` | ID aus §4 | Kontext |
| `querschnitt` | z. B. `gemeinschaft`, `energie` | Querschnittsthemen |
| `vertiefung` | ID eines Vertiefungspfads | Vertiefen |
| `inhaltlich_unsicher` | ja/nein | Optionen, die inhaltliche Unsicherheit **ausdrücken** (z. B. „Ich bin unsicher, was ich möchte“). Sie sind eine ergiebige Aussage und können eine Hilfeführung anbieten lassen. Sie sind **nicht** dasselbe wie „Ich weiß es noch nicht“. |

„Ich weiß es noch nicht“ ist **keine Antwortoption,** sondern ein ständiges Bedienelement. Es markiert ein Feld als „offen gelassen“ und zählt allein für W7 (festgefahren) (`NUTZERFUEHRUNG.md` §2.1, §9.1).

Nicht jede Option braucht jedes Feld. Pflicht sind `bereich`, `perspektive` und, falls zutreffend, `schutz`.

### 6.3 Bedürfniskategorien (Alltagssprache) und theoretischer Hintergrund

Grundlage: TXT §1.4 (dort als eigene Synthese gekennzeichnet). **Diese Liste ist keine wissenschaftlich einheitliche Bedürfnistaxonomie** [F].

| Kategorie (UI-Sprache) | Hintergrund | Art |
|---|---|---|
| Autonomie und Selbstbestimmung | SDT-Grundbedürfnis | [E/T] |
| Kompetenz, Wirksamkeit und Entwicklung | SDT-Grundbedürfnis | [E/T] |
| Verbundenheit, Zugehörigkeit und Nähe | SDT-Grundbedürfnis | [E/T] |
| Sicherheit, Stabilität und Vorhersehbarkeit | in Tay & Diener (2011) als Bedürfnis untersucht; nicht Teil der SDT | [S] |
| Ruhe, Erholung und Regeneration | praktisch begründet; Forschungsgrundlage nicht aufgearbeitet | [S/A] |
| Anerkennung, Wertschätzung und Respekt | in Tay & Diener (2011) untersucht | [S] |
| Sinn, Bedeutung und Richtung | Martela & Steger (2016) | [S] |
| Freiheit, Spielraum und Abwechslung | überschneidet sich mit Autonomie; im Alltag eigenständig erlebt | [S] |
| Unterstützung, Hilfe und Verlässlichkeit | praktisch begründet | [S] |
| Gesundheit, Energie und körperliches Wohlbefinden | praktisch/physisch | [S] |
| Struktur, Klarheit und Übersicht | praktisch begründet | [S/A] |
| Freude, Neugier und Genuss | praktisch; Bezug zu Genussfähigkeit (`MASTER_SPEC.md` §4) | [S/A] |

Beispiel-Zuordnung von TXT-Optionen: 3.4 „Mehr Einfluss und Entscheidungsspielraum“ → `autonomie`; 3.4 „Mehr Planbarkeit und Vorhersehbarkeit“ → `sicherheit`; 7.4 „Mehr klare Grenzen“ → `autonomie`; 12.4 „Mehr Struktur und Rhythmus“ → `struktur`.

**„Zeit“ ist keine eigene Bedürfniskategorie [F].** Optionen mit Zeitbezug erhalten die inhaltlich passende Kategorie und zusätzlich `querschnitt: energie` („Zeit und Energie“, §2.2). Beispiele: 3.4 „Mehr Zeit und Entlastung“ → `ruhe_erholung` + `querschnitt: energie`; 7.4 „Mehr Zeit mit nahestehenden Menschen“ → `verbundenheit` + `querschnitt: energie`.

### 6.4 Wertekategorien (Alltagssprache) und theoretischer Hintergrund

Grundlage: die Werte-Optionen der TXT; Hintergrund Schwartz (TXT §1.5). **Die Zuordnung dient nur der internen Mustererkennung (z. B. Spannungen), wird nie als Werteprofil angezeigt und ist keine Messung** [F/V].

| Kategorie (UI-Sprache, Beispiele aus der TXT) | Nächstliegender Schwartz-Wert | Anmerkung |
|---|---|---|
| Freiheit, Selbstbestimmung, Unabhängigkeit | Selbstbestimmung | |
| Abwechslung, Neues, Abenteuer, Stimulation | Stimulation | |
| Freude, Genuss, Leichtigkeit, Spaß | Hedonismus | |
| Leistung, Erfolg, Kompetenz, Können | Leistung | |
| Einfluss, Verantwortung (Führung), Status | Macht | Anerkennung kann auch Leistung sein |
| Sicherheit, Stabilität, Absicherung, Geborgenheit | Sicherheit | |
| Verlässlichkeit, Pflicht, Verbindlichkeit | Konformität / Wohlwollen | uneindeutig |
| Tradition, Zugehörigkeit, Kontinuität, Bescheidenheit | Tradition | Zugehörigkeit ist uneindeutig |
| Fürsorge, Verbundenheit, Treue, Familie | Wohlwollen | |
| Fairness, Gerechtigkeit, Natur, Nachhaltigkeit, Mitgefühl | Universalismus | |
| Sinn, Bedeutung, Beitrag | – | kein direktes Pendant |
| Wachstum, Lernen, Entwicklung | Selbstbestimmung (teilweise) | |
| Ruhe, Ausgeglichenheit, Gelassenheit | – | kein direktes Pendant |
| Authentizität, Integrität, Wahrhaftigkeit, Ehrlichkeit | – | kein direktes Pendant |
| Schönheit, Ästhetik, Kreativität, Selbstausdruck | Selbstbestimmung (Kreativität) | teilweise |

### 6.5 Beispiel: Metadaten für TXT-Optionen

| TXT | Option | Metadaten [V] |
|---|---|---|
| 3.2 | „Ich bin berufstätig, aber stark belastet.“ | `bereich:1, perspektive:1, belastung:hoch, vertiefung:arbeit_belastung` |
| 3.3 | „Erschöpft“ | `bereich:1, perspektive:2, belastung:hoch, querverbindung:[3], vertiefung:arbeit_erschoepfung` |
| 3.5 | „Sicherheit und Stabilität“ | `bereich:1, perspektive:4, wert:sicherheit, spannungspol:SICHERHEIT_FREIHEIT/A` |
| 3.5 | „Freiheit und Selbstbestimmung“ | `bereich:1, perspektive:4, wert:freiheit, spannungspol:SICHERHEIT_FREIHEIT/B` |
| 3.7 | „Arbeit nimmt zu viel Zeit für Familie oder Freundschaften.“ | `bereich:1, perspektive:6, querverbindung:[5], beduerfnis:verbundenheit, spannungspol:ARBEIT_PRIVAT/A` |
| 4.2 | „Ich habe Schwierigkeiten, laufende Kosten zu decken.“ | `bereich:2, perspektive:1, belastung:hoch, schutz:sensibel, vertiefung:finanzen_not` |
| 5.2 | „Ich bin psychisch belastet.“ | `bereich:3, perspektive:1, belastung:hoch, schutz:sensibel` |
| 6.2 | „Ich bin in einer schwierigen oder belastenden Beziehung.“ | `bereich:4, perspektive:1, belastung:hoch, schutz:sensibel, vertiefung:liebe_belastung` |
| 3.8 | „Erst einmal beobachten und nichts verändern“ | `bereich:1, perspektive:7, richtung:beobachten` |
| 10.6 | „Anpassungsfähigkeit“ | `bereich:8, perspektive:5, ressource:ja` |
| 3.2 (Pfad) | „Zeitdruck“ (auf „Was belastet dich am stärksten?“) | `bereich:1, perspektive:1, belastung:keine` (Präzisierung) |
| 3.4 | „Mehr Zeit und Entlastung“ | `bereich:1, perspektive:3, beduerfnis:ruhe_erholung, querschnitt:energie, vertiefung:arbeit_entlastung` |
| 7.4 | „Mehr Zeit mit nahestehenden Menschen“ | `bereich:5, perspektive:3, beduerfnis:verbundenheit, querschnitt:energie` |
| 5.3 (Pfad) | „Eigentlich immer“ (auf „Wann tritt die Erschöpfung auf?“) | `bereich:3, perspektive:2, haeufigkeit:dauerhaft` – **kein** Belastungssignal |
| 10.2 | „Ich bin unsicher, was ich möchte.“ | `bereich:8, perspektive:1, inhaltlich_unsicher:ja` |

Die vollständige Vergabe der Metadaten für alle Optionen ist Teil von Phase 1 (Methodik und Inhalte) und unterliegt den Qualitätskriterien sowie für `schutz`-Felder der fachlichen Prüfung [FP].

---

## 7. Ergänzte Vertiefungspfade [V/FP]

Die TXT enthält 12 Vertiefungspfade (Arbeit, Finanzen, Gesundheit). Sie bleiben unverändert gültig. Ergänzt werden:
- **7.1** allgemeine Vertiefungsmuster je Perspektive, die in **jedem** Bereich verwendbar sind,
- **7.2** bereichsspezifische Pfade für die Bereiche 4–10 und für die bisher nicht abgedeckten Auslöser.

Für alle Pfade gilt [F]:
- Das **Fragenbudget** und die Wegpunkte der Nutzerführung (`NUTZERFUEHRUNG.md` §6, §9).
- Vor einem vollständigen oder vorläufigen Verständniskern wird **nur die erste Frage** eines Pfades gestellt.
- Die **Belastungsregeln** (`NUTZERFUEHRUNG.md` §8.3): Bei B2 oder `sensibel` höchstens eine ungefragte Problemvertiefung pro Faden, bei B3 keine. Bricht ein Pfad dadurch ab, ist das kein Wegpunkt.
- Die reguläre letzte Frage eines Pfades führt zu Wegpunkt W3.

### 7.1 Allgemeine Vertiefungsmuster je Perspektive

| Perspektive | Auslöser | Vertiefungsfragen (max. 2–3, in dieser Reihenfolge) | Endpunkt |
|---|---|---|---|
| Situation | Veränderung oder Unklarheit benannt | 1. „Was genau hat sich verändert, oder was ist gerade unklar?“ 2. „Seit wann ist das so?“ 3. „Was davon kannst du beeinflussen, was nicht?“ | Übergang zu Erleben oder Bedürfnissen anbieten |
| Erleben | starkes oder ambivalentes Gefühl | 1. „In welchen Momenten spürst du das am deutlichsten?“ 2. „Gibt es Momente, in denen es anders ist?“ 3. (bei Belastung) „Was hat dir in ähnlichen Phasen geholfen?“ | Ressourcen oder Abschluss anbieten, **nicht** weitere Problemfragen |
| Erleben – ambivalent | „Ambivalent“ gewählt | 1. „Was zieht dich in die eine Richtung, was in die andere?“ 2. „Darf beides gerade gleichzeitig da sein?“ | Spannungen oder Abschluss |
| Bedürfnisse | konkretes Bedürfnis benannt | 1. „Woran würdest du merken, dass dieses Bedürfnis besser erfüllt ist?“ 2. „Wo im Leben ist es schon (etwas) erfüllt?“ 3. „Wer oder was könnte dazu beitragen?“ | Ressourcen, Verknüpfen oder Wünsche |
| Werte & Motive | ein Wert gewählt | 1. „Wann hast du zuletzt danach gehandelt?“ 2. „Was würde sich ändern, wenn dieser Wert mehr Raum hätte?“ | Wünsche & Richtung |
| Werte & Motive – Wunsch mit unklarem Motiv | Wunsch benannt (Warum-Leiter) | 1. „Was würde sich verändern, wenn das Wirklichkeit wäre?“ 2. „Und was wäre daran für dich wichtig?“ (**höchstens zwei Stufen**, danach Wechsel ins Konkrete) | Angebot: Zusammenhang als eigene Erkenntnis festhalten |
| Ressourcen | „Ich weiß nicht, was ich kann“ (TXT 3.6) oder wenig benannt | TXT 3.6 (Rückmeldungen anderer, Selbstverständliches, Gemeistertes) – in allen Bereichen verwendbar | „Was ich mitbringe“ anbieten |
| Spannungen | Spannung oder Zusammenhang gewählt | 1. „Wann spürst du diese Spannung besonders?“ 2. „Was würde sie ein wenig mildern?“ 3. „Gibt es etwas, das beiden Seiten zumindest teilweise gerecht wird?“ (TXT 3.5) | Möglichkeiten öffnen **oder** bewusst stehen lassen („Diese Spannung darf auch erst einmal da sein.“) |
| Wünsche & Richtung | Richtung „verändern“ gewählt | 1. „Woran würdest du in zwei Wochen merken, dass es sich in diese Richtung bewegt?“ (TXT 13.8) 2. „Was soll dabei auf jeden Fall bleiben?“ | Möglichkeiten öffnen (`MOEGLICHKEITEN.md`) |
| Wünsche & Richtung – Abgrenzung | „Wie möchte ich nicht leben?“ / Vermeidungsziel | 1. „Was möchtest du hier auf keinen Fall mehr?“ 2. „Was wäre stattdessen da, wenn das weg wäre?“ (Angebot, kein Muss) | Richtung festhalten |

### 7.2 Bereichsspezifische Ergänzungen

**4 Liebe & Partnerschaft**
- *Auslöser „Einsam“ / „Ich habe wenig Nähe oder Kontakt“:* 1. „Fehlt dir eher Nähe zu einer bestimmten Person oder Verbundenheit allgemein?“ 2. „Gab es Zeiten, in denen du dich verbundener gefühlt hast? Was war da anders?“ → Querverbindung Familie & Freundschaften anbieten.
- *Auslöser „Ich wünsche mir mehr Nähe, aber auch mehr Autonomie“ (6.7):* Spannungsmuster NÄHE_AUTONOMIE (§9): 1. „In welchen Situationen brauchst du eher Nähe, in welchen eher Raum?“ 2. „Weiß die andere Person davon?“
- *Auslöser „Ich bin in einer schwierigen oder belastenden Beziehung“:* **zuerst Schutzprüfung** (§8): „Fühlst du dich in deiner Beziehung sicher?“ (Optionen: ja / meistens / nein / möchte ich nicht beantworten). Bei „nein“ → Schutzmodus. Bei „ja/meistens“: „Was belastet dich am meisten: Kommunikation, Konflikte, fehlende Nähe, unterschiedliche Vorstellungen oder etwas anderes?“ [FP]

**5 Familie & Freundschaften**
- *Auslöser „Ich habe familiäre Verpflichtungen oder Pflegeaufgaben“ / „Ich fühle mich verantwortlich, aber überfordert“:* Lebenssituation Pflege (§4) anbieten. 1. „Was davon trägst du allein?“ 2. „Welche Unterstützung würde dich am meisten entlasten, auch wenn sie gerade nicht verfügbar scheint?“ [FP]
- *Auslöser „Ich habe Konflikte in der Familie“:* 1. „Möchtest du an dem Konflikt etwas verändern, oder geht es eher darum, besser damit umzugehen?“ 2. „Was ist dir in dieser Beziehung trotz allem wichtig?“
- *Auslöser „Ich wünsche mir mehr Freundschaften oder Gemeinschaft“:* 1. „Wie sähe ein Kontakt aus, der dir guttut?“ 2. „Wo begegnest du Menschen bereits, wenn auch flüchtig?“ → Querschnitt Gemeinschaft, Möglichkeiten im Alltag (`MASTER_SPEC.md` §9a).

**6 Wohnen & Lebensumfeld**
- *Auslöser „Ich bin unsicher, ob ich bleiben oder umziehen möchte“:* 1. „Was hält dich, was zieht dich weg?“ 2. „Was müsste ein anderer Ort mindestens bieten?“ → Werte, Spannungen.
- *Auslöser „Meine Wohnkosten sind hoch“:* Querverbindung Finanzen anbieten; bei „Ich suche eine Wohnung“ mit hoher Belastung Schutzlogik Wohnungsnot (§8).
- *Auslöser „Ich fühle mich in meinem Umfeld unsicher“:* Schutzprüfung (§8).

**7 Freizeit & Erleben**
- *Auslöser „Ich weiß nicht, was mir guttun würde“:* 1. „Was hast du früher gern gemacht, auch als Kind oder Jugendliche/r?“ 2. „Wann hast du zuletzt die Zeit vergessen?“ → „Was ich mitbringe“ (Interessen).
- *Auslöser „Ich fühle mich verpflichtet, produktiv zu sein“ (9.7):* 1. „Wessen Erwartung ist das?“ 2. „Wie fühlt sich freie Zeit ohne Zweck für dich an?“ → Spannungsmuster LEISTUNG_RUHE.
- *Auslöser „Ich verbringe viel Zeit mit Bildschirmen“:* ohne Bewertung: 1. „Wie geht es dir meist danach?“ 2. „Möchtest du daran etwas verändern, oder passt es gerade so?“

**8 Persönliche Entwicklung**
- *Auslöser „Ich habe wenig Vertrauen in meine Fähigkeiten“ / „Selbstkritisch“ / „Schamhaft“:* 1. „Was würdest du einer guten Freundin in deiner Lage sagen?“ (Selbstdistanz, `PSYCHOLOGICAL_FOUNDATION.md` §2.6) 2. Ressourcen-Muster (TXT 3.6). **Keine** Frage nach „Warum bist du so?“ [FP]
- *Auslöser „Ich stehe unter Druck, besser oder erfolgreicher zu sein“:* 1. „Woher kommt dieser Druck, eher von dir oder von außen?“ 2. „Was wäre für dich ‚gut genug‘?“
- *Auslöser „Ich bin unsicher, was ich möchte“ (`inhaltlich_unsicher`):* Hilfeführung „Ich weiß nicht, was ich eigentlich möchte“ als Option anbieten (`NUTZERFUEHRUNG.md` §13.3).

**9 Sinn & innere Ausrichtung**
- *Auslöser „Ich suche nach mehr Sinn oder Orientierung“:* Facetten nach Martela & Steger: 1. „Wann hattest du zuletzt das Gefühl, dass etwas wirklich zählt?“ (Bedeutsamkeit) 2. „Wofür setzt du deine Zeit und Energie gerade ein, und wofür würdest du sie gern einsetzen?“ (Richtung)
- *Auslöser „Ich erlebe Verlust oder Krise“ / „Leer“ / „Traurig“:* Lebenssituation Trauer (§4), **keine** Möglichkeitenführung von sich aus; Schutzprüfung bei Hoffnungslosigkeit (§8) [FP].
- *Auslöser „Meine Werte kollidieren mit äußeren Anforderungen“:* Spannungsmuster (§9); 1. „Welcher Wert kommt gerade zu kurz?“ 2. „Wo im Alltag könnte er ein kleines Stück mehr Raum bekommen?“

**10 Alltag & Lebensgestaltung**
- *Auslöser „Mein Alltag ist voll und hektisch“ / „Zu viele Verpflichtungen“:* 1. „Welche Verpflichtung kostet am meisten im Verhältnis zu dem, was sie dir gibt?“ 2. „Was davon hast du selbst gewählt?“ → Möglichkeiten (streichen, verschieben, delegieren; TXT 12.8).
- *Auslöser „Ich habe wenig Struktur oder Rhythmus“ / „viel unstrukturierte Zeit“:* 1. „Zu welcher Tageszeit fällt es dir am leichtesten, etwas anzufangen?“ 2. „Welche kleine feste Gewohnheit würde dir Halt geben?“ → Querverbindung Gesundheit/Arbeit (Lebenssituation Ruhestand, Arbeitslosigkeit prüfen).
- *Auslöser „Ich habe zu viel Struktur und wenig Spontaneität“:* Spannungsmuster STRUKTUR_SPONTANEITAET.

**1–3 (Ergänzung zu den TXT-Pfaden)**
- *Arbeit, Spannungen:* „Meine Arbeit entspricht nicht meinen Werten“ → 1. „Welcher Wert kommt in deiner Arbeit zu kurz?“ 2. „Gibt es Teile deiner Arbeit, in denen er doch vorkommt?“
- *Finanzen, Wünsche:* „Schulden oder Verträge angehen“ → Ressourcenhinweis auf Beratung (TXT 4.6), keine Finanzberatung (`MASTER_SPEC.md` §37) [FP].
- *Gesundheit, Situation „Ich bin psychisch belastet“:* Schutzprüfung (§8) vor jeder Vertiefung [FP].

---

## 8. Ergänzte Schutzlogik je Bereich [V/FP]

Die TXT enthält Sicherheitslogik für Gesundheit (5.2), Partnerschaft (6.2) und allgemein (16.2). Ergänzt wird ein **einheitliches Muster** für alle Bereiche. **Alle Inhalte dieses Abschnitts müssen vor Veröffentlichung von qualifizierten psychologischen Fachpersonen geprüft werden** [F].

### 8.1 Stufen

Schutz ist eine **eigene Achse,** unabhängig von den Belastungsstufen B0–B3 (`NUTZERFUEHRUNG.md` §8). Belastung löst nie automatisch den Schutzmodus aus.

| Stufe | Auslöser (ausdrücklich gewählte Optionen; in Plus zusätzlich KI- und Regelerkennung) | Reaktion |
|---|---|---|
| **sensibel** | Option mit `schutz:sensibel` (z. B. psychisch belastet, Schulden, belastende Beziehung, Pflegeüberlastung) | normaler Fluss, aber: behutsame Formulierung, Hilfehinweis sichtbar (nicht aufdrängend), keine Vertiefung des Problems über eine Stufe hinaus, Ressourcen zuerst; **keine automatischen Free-Muster mit diesem Inhalt** (`ERKENNTNISLOGIK.md` §3.4) |
| **Schutzsignal** | Option mit `schutz:schutzsignal` (z. B. Unsicherheit in der Beziehung bejaht, Gefährdung, akute Notlage, Hoffnungslosigkeit) | **Schutzmodus:** Reflexionsführung pausiert; feste, geprüfte Texte; Verweis auf Hilfsangebote; Angebot, die Reflexion zu beenden oder später fortzusetzen; nichts wird ohne Zustimmung gespeichert (TXT 16.2 „keine Speicherung voraussetzen“) |

### 8.2 Ergänzungen je Bereich

| Bereich | Mögliche Schutzsignale (Beispiele) | Verweisrichtung (Inhalte fachlich zu erarbeiten) |
|---|---|---|
| 1 Arbeit | starke Erschöpfung über lange Zeit, Mobbing, Bedrohung am Arbeitsplatz | ärztliche/psychologische Unterstützung; Beratungsstellen |
| 2 Finanzen | laufende Kosten nicht gedeckt, Verlust der Wohnung droht, Grundversorgung gefährdet | Schuldner- und Sozialberatung (TXT 4.6); keine Finanzberatung |
| 3 Gesundheit | akute Symptome, Suizidgedanken, Gefährdung (TXT 5.2) | medizinischer Notruf, Krisendienste |
| 4 Partnerschaft | Gewalt, Kontrolle, Bedrohung (TXT 6.2) | Hilfetelefone, Beratungsstellen, Notruf |
| 5 Familie | Gewalt in der Familie, Gefährdung von Kindern oder Pflegebedürftigen, schwere Pflegeüberlastung | Hilfetelefone, Pflegeberatung, Jugendhilfe, Notruf |
| 6 Wohnen | Wohnungslosigkeit droht, Unsicherheit/Bedrohung im Umfeld | Wohnungsnotfallhilfe, Beratungsstellen, Notruf |
| 8 Entwicklung | starke Selbstabwertung, Gedanken, „nichts wert“ zu sein | wie Gesundheit; Selbstdistanz-Formulierungen |
| 9 Sinn | Hoffnungslosigkeit, Lebensmüdigkeit, akute Trauerkrise | Krisendienste, Trauerbegleitung |
| 7, 10 | i. d. R. keine eigenen Signale; Belastung über Querverbindung | wie verknüpfter Bereich |

Konkrete Kontaktangaben werden redaktionell gepflegt, regelmäßig geprüft und sind offline verfügbar (`ARCHITECTURE.md` §9). Ob Free-Freitexte zusätzlich lokal auf Signalwörter geprüft werden, bleibt offen [O].

---

## 9. Spannungspaare [V]

Für die regelbasierte Erkennung von Spannungen in Free werden **typische Spannungspaare** redaktionell definiert.

**Spannungen werden nie unterstellt [F].** Eine Spannung wird nur angesprochen, wenn
- der Nutzer **beide Pole ausdrücklich** benannt oder bestätigt hat, **oder**
- er selbst eine **Spannungsoption** gewählt hat (z. B. TXT 6.7 „Ich wünsche mir mehr Nähe, aber auch mehr Autonomie“).

Typische Spannungen einer Lebenssituation (§4) erscheinen nur als solche Antwortoption (`ERKENNTNISLOGIK.md` §3, Typ C).

| ID | Pol A | Pol B | Quelle in der TXT |
|---|---|---|---|
| SICHERHEIT_FREIHEIT | Sicherheit, Stabilität | Freiheit, Selbstbestimmung | 3.5, 4.7, 10.5 |
| NAEHE_AUTONOMIE | Nähe, Verbundenheit | Autonomie, eigener Raum | 6.7, 7.7 |
| SICHERHEIT_GENUSS | Sparen, Absicherung | Genuss, Lebensqualität | 4.5, 4.7 |
| LEISTUNG_RUHE | Leistung, Produktivität | Ruhe, Erholung | 9.7, 10.7, 12.5 |
| VERANTWORTUNG_SELBSTFUERSORGE | Verantwortung für andere | eigene Bedürfnisse, Selbstfürsorge | 5.5, 7.7 |
| STRUKTUR_SPONTANEITAET | Struktur, Verlässlichkeit | Freiheit, Spontaneität | 12.5, 12.7 |
| ARBEIT_PRIVAT | Arbeit | Familie, Freizeit, Erholung | 3.7, 7.7, 9.7 |
| ENTWICKLUNG_ZEIT | Entwicklung, Wachstum | Zeit, Alltag | 10.7 |
| WERTE_ANFORDERUNGEN | eigene Werte | äußere Anforderungen | 3.7, 11.7 |
| UNABHAENGIGKEIT_UNTERSTUETZUNG | Unabhängigkeit | Angewiesensein auf Unterstützung | 4.7 |

Formulierung immer **beschreibend und entlastend:** „Sicherheit und Freiheit können beide wichtig sein.“ (TXT 3.5). Spannungen sind kein Fehler (`PSYCHOLOGICAL_FOUNDATION.md` §2.8).

---

## 10. Offene Punkte dieses Dokuments

Die konsolidierte Liste aller offenen Entscheidungen und fachlichen Prüfpunkte der Methodik steht in `NUTZERFUEHRUNG.md` §19. Die folgende Tabelle nennt die Punkte, die dieses Dokument betreffen.

| # | Punkt | Art |
|---|---|---|
| 1 | Freigabe der Antwort-Metadaten (§6) als Grundprinzip der Free-Führung | Produkt-/Methodikentscheidung |
| 2 | Freigabe der ergänzten Vertiefungspfade (§7) und Schutzlogik (§8) | fachliche Prüfung + Freigabe |
| 3 | „Was ich mitbringe“ als sichtbarer Ort in der App (§5) | **entschieden 2026-12-01** (Abschnitt im Kompass) |
| 4 | weitere Lebenssituationen (§4) | Produktentscheidung |
| 5 | Selbsteinschätzungsskalen im Erleben (`BESTANDSAUFNAHME.md` §4.4) | Methodikentscheidung |
| 6 | weitere Themen aus TXT §18 (Bildung, Politik, Kultur, Digitalität, Sexualität, Migration) als Querschnittsthemen oder Unterthemen | Methodikentscheidung |
| 7 | Arbeitsbeschreibung „Alltag & Lebensgestaltung“ (hier aus TXT §12.1 übernommen) bestätigen | Bestätigung |

---

## 11. Festlegungen aus dem PO-Auftrag „Nutzertest-APK“ (2026-11-29) [F]

Festgelegt durch den Product Owner am 2026-11-29, umgesetzt am 2026-11-30 im Katalog-Generator (`tool/catalog/enrichment.dart`). Alle ergänzten Inhalte bleiben `provisional` und sind fachlich zu prüfen (FP1). Entscheidung: `DECISIONS.md` ADR-020.

| # | Festlegung [F] | Umsetzung |
|---|---|---|
| K1 | Kernfragen erhalten 4–8 Antwortvorschläge plus „Etwas anderes …“ und „Ich weiß es noch nicht“. Je Zelle mindestens 2 Fragen mit Vorschlägen; höchstens 40 % reine Freitext-Kernfragen. | „Ich weiß es noch nicht“ ist bei jeder Frage als ständiges Bedienelement vorhanden (NF R1) und wird nicht zusätzlich als Option geführt [A, Bestätigung offen]. Die Folgefrage „Warum ist dir das wichtig?“ bleibt offen. |
| K2 | Jede Bedürfnisfrage enthält die Grundbedürfnisse Selbstbestimmung, Wirksamkeit/Können und Verbundenheit (§6.3). | in jeder Bedürfnisfrage mit Optionen, bereichsspezifisch formuliert |
| K3 | Je Bereich mindestens 4 Optionen mit Querverbindung (`cross_links`). | Verknüpfung bleibt ein Angebot (NF R7) |
| K4 | Bereiche 4–10 haben mindestens 2 Spannungspaare (§9), deren beide Pole einzeln wählbar sind. | beschreibend formuliert, ohne Wertung |
| K5 | Je Bereich mindestens 12 Ideen über M1–M7 (`MOEGLICHKEITEN.md` §3), mindestens ein Drittel kostenlos oder niedrigschwellig, Beibehalten und Loslassen gleichwertig, kein Imperativ. | Merkmal `low_threshold` je Idee |
| K6 | Plausibilitätsprüfung der Wertezuordnung (§6.4). | fehlende Zuordnungen ergänzt, unpassende ersetzt (`editorial.dart`) |
| K7 | Hilfehinweis „Gewalt und Bedrohung“ geschlechtsneutral mit beiden Hilfetelefonen; Hilfetexte bleiben fachlich zu prüfen (FP). | 116 016 (rund um die Uhr) und 0800 123 99 00 (Mo–Do 8–20, Fr 8–15 Uhr) |
| K8 | Bereiche 4–10 vom Entwurf auf redigiert. | Status `edited`, weiterhin `provisional` |

Die Mindestwerte prüft `checkContentMinimums` in `lib/content/catalog_validator.dart` als Test.
