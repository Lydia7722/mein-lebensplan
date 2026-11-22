# PSYCHOLOGICAL_FOUNDATION.md — Psychologische Grundlage von „Mein Lebensplan“

**Status:** Entwurf v0.2, Stand 2026-11-22 (v0.1 vom 2026-11-21; v0.2 arbeitet die methodischen Festlegungen vom 2026-11-22 ein). Konzeptionelle Grundlage, noch nicht mit Nutzern geprüft.
**Einordnung:** Ergänzt [`MASTER_SPEC.md`](./MASTER_SPEC.md) und ersetzt sie nicht. Die MASTER_SPEC legt fest, *was* das Produkt ist und tut. Dieses Dokument begründet, *warum* die Methodik so aufgebaut ist, und legt fest, *wie gut* einzelne Annahmen belegt sind.
**Geltungsbereich:** Methodik des Lebenskompasses, Reflexions- und Übungstypen, Qualitätskriterien für Inhalte (Free und Plus).

> **Wichtige Abgrenzung.** Mein Lebensplan ist keine Therapie, stellt keine Diagnosen und erkennt oder behandelt keine psychischen Erkrankungen. Die hier zitierte Forschung begründet Gestaltungsentscheidungen. Sie belegt nicht die Wirksamkeit der App. Das hier beschriebene Reflexionsmodell ist **unsere eigene Synthese** und **nicht wissenschaftlich validiert**.

---

## 0. Evidenzlegende

Jede Aussage in diesem Dokument ist einer der folgenden Kategorien zugeordnet:

| Kürzel | Bedeutung | Wie wir damit umgehen |
|---|---|---|
| **[E]** | **Empirisch gut gestützt:** Meta-Analysen, systematische Reviews oder mehrfach replizierte Befunde | Darf Produktentscheidungen tragen. Effektgrößen ehrlich benennen. |
| **[T]** | **Theoretisches Modell:** etablierte, empirisch geprüfte Theorie, deren Einzelannahmen aber umstritten oder unterschiedlich gut belegt sind | Als Denkrahmen nutzen, nicht als Messinstrument oder Wahrheit über den Nutzer |
| **[S]** | **Eigene Synthese:** unsere Zusammenführung mehrerer Ansätze zu einer Produktmethodik | Transparent als unsere Konstruktion kennzeichnen, keine Validierung behaupten |
| **[A]** | **Produktannahme:** plausibel, aber ungeprüft | Mit Nutzern testen, bevor darauf aufgebaut wird (siehe Abschnitt 9) |

**Übertragbarkeit:** Viele Befunde stammen aus Laborstudien, studentischen Stichproben, klinischen Kontexten oder Befragungen. Eine Übertragung auf eine selbstgesteuerte Lifestyle-App ist immer eine **Annahme** und wird als solche markiert. Klinische Interventionsforschung wird nicht als Beleg für die Wirkung im Alltagskontext verwendet.

---

## 1. Kurzfassung

0. **Selbstverständnis ist die Grundlage, nicht das Ziel.** Die Methodik dient dazu, Klarheit über persönliche Möglichkeiten zu schaffen und ein bewussteres Leben zu ermöglichen (`MASTER_SPEC.md` §1).
1. **Lebensqualität ist mehrdimensional.** Lebensbereiche und subjektives Erleben müssen getrennt erfasst werden [E/T]. Grundlage: OECD, WHOQOL, Cummins.
2. **Bedürfnisse, Werte, Wünsche und Ziele sind verschiedene Dinge.** Psychologische Grundbedürfnisse (Autonomie, Kompetenz, Eingebundenheit) gelten als universell [E/T]. Werte sind individuelle, bereichsübergreifende Prioritäten [T]. Wünsche und Ziele sind konkrete Ausdrucksformen und oft Mittel zu etwas Tieferem [S].
3. **Reflexion ist nicht automatisch hilfreich.** Neugierige Selbstreflexion und Grübeln sind unterschiedliche Prozesse [E]. Die App muss aktiv verhindern, dass Reflexion in Grübeln übergeht.
4. **Erkenntnis entsteht nicht aus Nachdenken allein,** sondern aus Unterscheiden, Perspektivwechsel und Erproben [T/A].
5. **Der Schritt von der Absicht zum Handeln** wird durch konkrete Wenn-dann-Pläne und das bewusste Gegenüberstellen von Wunsch und Hindernis (mentales Kontrastieren) messbar unterstützt [E].
6. **Effekte selbstgesteuerter Wohlbefindensinterventionen sind klein** [E]. Das Produkt verspricht deshalb Orientierung und Selbstverständnis, keine Glücksteigerung.
7. **Antwortvorschläge beeinflussen Antworten** [E]. Jede vorgeschlagene Option ist eine Gestaltungsentscheidung mit Verantwortung.

---

## 2. Wissenschaftliche Grundlagen

Jeder Abschnitt folgt demselben Aufbau: **Kernaussage → Evidenz → Grenzen → Konsequenz für das Produkt.**

### 2.1 Lebensqualität als mehrdimensionales Konstrukt (OECD, WHOQOL, Cummins)

**Kernaussage.** Lebensqualität lässt sich nicht auf eine Zahl oder einen Lebensbereich reduzieren. Die etablierten Rahmenwerke unterscheiden:
- **äußere Lebensbedingungen,** z. B. Einkommen, Wohnen, Arbeit und Gesundheit,
- **subjektives Erleben,** z. B. Lebenszufriedenheit, Gefühle, Sinnerleben.

**Evidenz und Modelle.**
- Das **OECD Well-being Framework** (*How's Life? 2020*) beschreibt aktuelles Wohlbefinden in **11 Dimensionen**: Einkommen und Vermögen, Arbeit und Arbeitsqualität, Wohnen, Gesundheit, Wissen und Fähigkeiten, Umweltqualität, subjektives Wohlbefinden, Sicherheit, Work-Life-Balance, soziale Beziehungen sowie bürgerschaftliches Engagement [T].
- Die **OECD Guidelines on Measuring Subjective Well-being** (2013, **2025 aktualisiert**) unterscheiden drei Komponenten des subjektiven Wohlbefindens: **Lebensbewertung, Affekt (Gefühle) und Eudaimonie (Sinn und Erfüllung)** [T]. Die Unterscheidung selbst blieb 2025 unverändert.
- **WHOQOL** (WHO) definiert Lebensqualität als *subjektive* Wahrnehmung der eigenen Lage im Kontext von Kultur, Werten, Zielen und Erwartungen. Der WHOQOL-100 umfasst **6 Domänen und 24 Facetten** (u. a. körperlich, psychisch, Unabhängigkeit, soziale Beziehungen, Umwelt, Spiritualität/persönliche Überzeugungen). Der WHOQOL-BREF verdichtet sie auf vier Domänen [E für die Messgüte, T für die Domänenstruktur].
- **Cummins (1996)** ordnete die Vielzahl der in der Forschung verwendeten Lebensbereiche und schlug sieben Domänen vor. Daten auf Domänenebene unterschieden sich nicht wesentlich von globalen Einzelfragen zur Lebenszufriedenheit [T].

**Grenzen.**
- Alle Rahmenwerke sind **Messinstrumente für Bevölkerungen oder Gesundheitskontexte,** keine Reflexionsmethoden für Einzelne.
- Die genaue Zahl und der Zuschnitt der Lebensbereiche ist **konventionell, nicht naturgegeben.** Jedes Rahmenwerk schneidet anders.

**Produktkonsequenz.**
- Die Trennung von **Lebenswelt** (Ebene 1) und **Perspektiven** (Ebene 2, darunter *Situation* vs. *Erleben*) folgt der Unterscheidung zwischen objektiven Bedingungen und subjektivem Erleben.
- Unsere zehn Lebensbereiche sind eine **eigene Auswahl [S]**, gestützt auf diese Rahmenwerke, aber nicht aus ihnen abgeleitet (Abgleich siehe 3.2).
- Wir **messen** keine Lebensqualität und vergeben keine Scores (vgl. MASTER_SPEC §4: „kein Score“).

### 2.2 Psychologisches Wohlbefinden nach Ryff

**Kernaussage.** Ryff (1989) beschreibt eudaimonisches Wohlbefinden in **sechs Dimensionen**:
- Selbstakzeptanz
- positive Beziehungen
- Autonomie
- Umweltbewältigung (*environmental mastery*)
- Lebenssinn
- persönliches Wachstum

**Evidenz.** Das Modell ist breit genutzt (Ryff & Keyes, 1995) [T]. **Die Sechs-Faktoren-Struktur ist jedoch umstritten:** Springer & Hauser (2006) fanden sehr hohe Korrelationen zwischen vier der sechs Dimensionen und stellten deren Trennbarkeit infrage. Ryff & Singer widersprachen, die Debatte ist nicht abgeschlossen.

**Grenzen.** Die Dimensionen sind konzeptuell wertvoll, aber als getrennte Messgrößen unsicher.

**Produktkonsequenz.**
- Ryffs Dimensionen dienen als **Prüfraster** dafür, ob die Methodik wichtige Aspekte eines gelingenden Lebens abdeckt.
- Die vier „Elemente eines gelungenen Lebens“ aus MASTER_SPEC §4 (Präsenz, Selbstakzeptanz, Genussfähigkeit, Selbstwirksamkeit) lassen sich **teilweise** anbinden: Selbstakzeptanz an Ryff, Selbstwirksamkeit an Bandura. *Präsenz* und *Genussfähigkeit* stammen eher aus der Achtsamkeits- und Savoring-Forschung, die hier noch nicht aufgearbeitet ist (Lücke, siehe 9).

### 2.3 Selbstbestimmungstheorie (Self-Determination Theory, SDT)

**Kernaussage.** Menschen haben drei **psychologische Grundbedürfnisse**:
- **Autonomie:** Erleben von Freiwilligkeit und Selbstbestimmung, nicht Unabhängigkeit
- **Kompetenz:** Erleben von Wirksamkeit
- **soziale Eingebundenheit:** Erleben von Verbundenheit

Ihre Befriedigung fördert Wohlbefinden, ihre aktive *Frustration* fördert Belastung (Ryan & Deci, 2000; Vansteenkiste, Ryan & Soenens, 2020).

**Evidenz.**
- **[E]** Die Zusammenhänge sind in vielen Studien und Kulturen belegt. Chen et al. (2015) fanden in Belgien, China, den USA und Peru, dass jedes der drei Bedürfnisse eigenständig mit Wohlbefinden (bei Befriedigung) und Belastung (bei Frustration) zusammenhängt, und zwar unabhängig davon, wie stark Personen sich die Befriedigung *wünschten*.
- Tay & Diener (2011) fanden in Daten aus 123 Ländern, dass die Erfüllung universeller Bedürfnisse mit Wohlbefinden zusammenhängt. Die von Maslow angenommene **strenge Rangfolge** war dabei **kaum relevant** [E].

**Grenzen.**
- Ob es weitere Grundbedürfnisse gibt (z. B. Sicherheit, Sinn, Wohltätigkeit), ist offene Forschungsfrage. Vansteenkiste et al. (2020) nennen strenge Kriterien dafür, was als Grundbedürfnis gelten darf.
- Befunde sind überwiegend korrelativ oder selbstberichtet.

**Produktkonsequenz.**
- Die Perspektive **„Bedürfnisse“** nutzt die drei SDT-Bedürfnisse als **Hintergrundstruktur [T].** Gegenüber Nutzern verwenden wir aber **Alltagssprache.** „Ruhe“, „Sicherheit“ oder „Freiraum“ sind zulässige Antwortvorschläge, auch wenn sie nicht 1:1 einem SDT-Bedürfnis entsprechen. Die Zuordnung ist eine Synthese [S] (siehe 3.4).
- Da Bedürfnisse als **universell** gelten, eignen sie sich **nicht zur Typisierung** („Du bist ein Autonomie-Typ“). Sinnvoll ist die situative Frage, *wie erfüllt* ein Bedürfnis in einem Lebensbereich gerade ist. Das stützt die Spec-Regel „keine statischen Persönlichkeitslabels“.
- Die Unterscheidung zwischen *Befriedigung* und *Frustration* hat eine Produktfolge: Ein Bereich kann wenig Erfüllung bieten oder aktiv belasten, und das ist nicht dasselbe.
- Die Erkenntnis „Es gibt keine feste Rangfolge der Bedürfnisse“ verbietet eine Pyramiden-Logik („Erst Sicherheit, dann Sinn“).

### 2.4 Werte nach Schwartz

**Kernaussage.**
- Werte sind **bereichsübergreifende, motivationale Ziele,** die als Leitprinzipien im Leben dienen.
- Schwartz (1992) beschreibt zehn Grundwerte in einem **Kreismodell:** Selbstbestimmung, Stimulation, Hedonismus, Leistung, Macht, Sicherheit, Konformität, Tradition, Wohlwollen, Universalismus.
- Benachbarte Werte sind miteinander vereinbar, gegenüberliegende stehen in **Spannung,** z. B. Offenheit für Wandel vs. Bewahrung. Die verfeinerte Theorie (Schwartz et al., 2012) unterscheidet 19 Werte.

**Evidenz.** [T] Die Kreisstruktur ist in vielen Ländern repliziert. Die Theorie ist ein **Messmodell auf Gruppenebene** und keine Reflexionsmethode.

**Grenzen.**
- Ein Wertequiz mit Ergebnis („Deine Top-3-Werte“) wäre eine Typisierung und widerspricht der Produktphilosophie.
- Selbstberichtete Werte sind anfällig für soziale Erwünschtheit.

**Produktkonsequenz.**
- **Werte sind keine Eigenschaft eines Lebensbereichs, sondern zeigen sich in Lebensbereichen.** Die Perspektive „Werte & Motive“ fragt deshalb pro Bereich, was *hier* wichtig ist. Die Erkenntnis-Ebene führt diese Antworten bereichsübergreifend zusammen („Freiheit taucht in drei Bereichen auf“) [S].
- **Spannungen zwischen Werten sind normal und erwartbar,** keine Fehlfunktion. Die Perspektive „Spannungen & Zusammenhänge“ nutzt die Kreislogik als Denkhilfe [T→S].
- Kein Werte-Ranking als Ergebnis und kein „Werteprofil“.

### 2.5 Motivation: intrinsisch/extrinsisch, Selbstkonkordanz, Annäherung/Vermeidung

**Kernaussagen und Evidenz.**
- **Intrinsische vs. extrinsische Lebensziele:**
  - Höhere relative Wichtigkeit extrinsischer Ziele (Geld, Aussehen, Anerkennung) ging mit geringerer Vitalität und mehr Belastung einher.
  - Intrinsische Ziele (Selbstakzeptanz, Beziehungen, Gemeinschaft, Gesundheit) zeigten das umgekehrte Muster (Kasser & Ryan, 1996) [E, korrelativ].
- **Selbstkonkordanz:** Ziele, die zu den eigenen Interessen und Werten passen, werden ausdauernder verfolgt und eher erreicht. Ihre Erreichung erhöht das Wohlbefinden stärker, vermittelt über Bedürfnisbefriedigung (Sheldon & Elliot, 1999, drei Längsschnittdatensätze) [E].
- **Annäherung vs. Vermeidung:** Menschen unterscheiden sich darin, ob sie stärker auf Positives zu- oder von Negativem wegstreben. Vermeidungsorientierung hängt mit Vermeidungszielen zusammen (Elliot & Thrash, 2002) [T/E].

**Grenzen.**
- „Extrinsisch“ ist nicht „schlecht“. Finanzielle Sicherheit kann z. B. ein legitimes Mittel zu Autonomie sein.
- Wertungen über Wünsche von Nutzern sind unzulässig.

**Produktkonsequenz.**
- **Wünsche werden nicht bewertet, sondern erkundet.** Die Frage „Was würde sich dadurch verändern?“ (MASTER_SPEC §7) ist methodisch eine Frage nach Selbstkonkordanz und den dahinterliegenden Bedürfnissen [S].
- **„Wie möchte ich nicht leben?“ bleibt ein gültiger Einstieg,** weil viele Menschen leichter benennen, was sie *nicht* wollen [A]. Die Methodik bietet dann eine Umformulierung in eine Annäherungsrichtung an („Was wäre stattdessen da?“), *ohne sie zu erzwingen* [S].

### 2.6 Selbstreflexion: Reflexion, Grübeln, Einsicht

**Kernaussagen und Evidenz.**
- **Reflexion ≠ Grübeln:**
  - Trapnell & Campbell (1999) trennen zwei Formen der Selbstaufmerksamkeit. *Reflexion* ist neugierig und erkundend, *Rumination* ist bedrohungsgetrieben und kreisend. Rumination hängt mit Belastung zusammen, Reflexion nicht [E].
  - Watkins (2008) zeigt in einem Review: Wiederholtes Nachdenken kann konstruktiv sein (Verarbeitung, Planung) oder schädlich (Depression, Angst). Entscheidend sind u. a. **abstrakte vs. konkrete Verarbeitung** und der emotionale Kontext [E].
  - Nolen-Hoeksema, Wisco & Lyubomirsky (2008): Rumination verstärkt negatives Denken, verschlechtert Problemlösen und hängt mit mehreren Belastungsformen zusammen [E].
- **Reflexion ≠ Einsicht:**
  - Grant, Franklin & Langford (2002) zeigen, dass *Beschäftigung* mit sich selbst und *Klarheit* über sich selbst getrennte Faktoren sind. Man kann viel reflektieren, ohne Einsicht zu gewinnen [E].
  - In Folgestudien sagte vor allem *Einsicht* psychologisches Wohlbefinden vorher (Harrington & Loffredo, 2011) [E, korrelativ].
- **Selbstdistanzierung:** Wer belastende Erfahrungen aus einer beobachtenden, distanzierten Perspektive betrachtet (z. B. „Wie würde ich das einer Freundin erklären?“, Selbstansprache in der dritten Person), berichtet weniger Belastung und grübelt weniger (Kross & Ayduk, 2011) [E, überwiegend Laborstudien].
- **Gefühle differenziert benennen:** Menschen, die unangenehme Gefühle feiner unterscheiden, regulieren sie besser (Kashdan, Barrett & McKnight, 2015) [E, korrelativ]. Das Benennen von Gefühlen kann die emotionale Reaktion dämpfen (Lieberman et al., 2007) [E, Laborbefunde].
- **Grenzen der Selbsterkenntnis:** Introspektion ist begrenzt. Menschen schätzen eigene Motive, Gefühle und Zukunftsreaktionen oft falsch ein (Wilson & Gilbert, 2005; siehe 2.9) [E].

**Produktkonsequenz (zentral).**
- **Die App ist ein Reflexions-, kein Grübelwerkzeug.** Daraus folgen konkrete Regeln (siehe 4.4 und 6):
  - konkrete statt nur abstrakte Fragen („Wann zuletzt …?“ statt nur „Warum bin ich so?“)
  - neugieriger statt bewertender Ton
  - eingebaute Perspektivwechsel und Selbstdistanz-Fragen
  - klare Endpunkte statt endloser Frageketten
  - Übergang vom Verstehen ins Erproben
- **Erkenntnis wird nicht durch Menge an Reflexion erzeugt.** Kein „Mehr Fragen = besser“.
- **Hypothesen statt Wahrheiten:** Weil Selbstwissen begrenzt ist, formuliert die App Erkenntnisse immer als prüfbare Vermutungen.
- Die Perspektive **„Erleben“** nutzt differenzierte Gefühlsbegriffe als Antwortvorschläge, nicht nur „gut/schlecht“.

### 2.7 Ressourcen, Stärken, Selbstwirksamkeit

**Kernaussagen und Evidenz.**
- **Selbstwirksamkeit:** Die Überzeugung, eine Handlung ausführen zu können, beeinflusst, ob Menschen etwas versuchen und dabeibleiben. Ihre stärkste Quelle sind **eigene Bewältigungserfahrungen** („mastery experiences“) (Bandura, 1977) [T, breit empirisch gestützt].
- **Ressourcen:** Die Conservation-of-Resources-Theorie beschreibt Belastung als drohenden oder tatsächlichen Verlust von Ressourcen (Hobfoll, 1989). Ressourcen sind u. a. Zeit, Energie, Beziehungen, Fähigkeiten und materielle Mittel [T].
- **Stärkenorientierte Übungen** (Einsatz eigener „Signatur-Stärken“) zeigen in einer Meta-Analyse positive Effekte auf Glück und Lebenszufriedenheit (Schutte & Malouff, 2019) [E, wenige Studien, Vorsicht].

**Grenzen.** Ressourcenorientierung darf strukturelle Probleme (Geldnot, Krankheit, Diskriminierung) nicht ins Individuum verlagern („Du hast doch Ressourcen“).

**Produktkonsequenz.**
- Die Perspektive **„Ressourcen & Möglichkeiten“** ist gleichrangig mit den Defizit-Perspektiven. Sie verhindert, dass Reflexion nur Probleme sammelt.
- **Kleine Experimente** sind die produktseitige Umsetzung von Bewältigungserfahrungen. Sie zielen auf Selbstwirksamkeit, nicht auf Zielerreichung [T→S].
- Ressourcen werden **realistisch** erfragt, inklusive dessen, was *fehlt*.

### 2.8 Spannungen und Zusammenhänge

**Kernaussagen und Evidenz.**
- **Zielkonflikte:** Konflikte zwischen persönlichen Bestrebungen gehen mit geringerem Wohlbefinden einher. Menschen handeln seltener auf konfliktbehaftete Ziele hin, *denken aber mehr darüber nach* (Emmons & King, 1988) [E]. Das ist ein direkter Anknüpfungspunkt für Grübeln.
- Kelly, Mansell & Wood (2015) ordnen Zielkonflikt, Ambivalenz, Selbstdiskrepanz und Selbstkonkordanz in einem hierarchischen Modell. Konflikte auf **höheren, abstrakteren Ebenen** (z. B. zwischen Werten) belasten eher als Konflikte auf konkreter Ebene [T, Review].
- **Selbstdiskrepanz:** Abweichungen zwischen tatsächlichem, ideal gewünschtem und gesolltem Selbst gehen mit unterschiedlichen Gefühlslagen einher (Higgins, 1987) [T].
- **Zusammenhänge zwischen Lebensbereichen:** Die Forschung zu Arbeit und Familie beschreibt Mechanismen wie *Spillover* (Übertragung von Stimmungen, Werten, Verhalten), *Kompensation* und *Ressourcenabfluss* (Edwards & Rothbard, 2000) [T].

**Grenzen.** Konflikte sind nicht immer auflösbar. Ambivalenz kann ein angemessener Zustand sein.

**Produktkonsequenz.**
- Die Perspektive **„Spannungen & Zusammenhänge“** ist der methodische Kern des Schritts „Zusammenhänge erkennen“. Sie benennt Spannungen **beschreibend, nicht wertend** („Hier ziehen zwei Dinge in verschiedene Richtungen“).
- **Bereichsübergreifende Zusammenhänge** (z. B. Arbeit ↔ Partnerschaft) sind ein ausdrücklicher Erkenntnistyp. Die Spillover/Kompensation/Ressourcen-Logik liefert dafür Fragemuster [S].
- Weil Konflikte Grübeln begünstigen, folgt auf eine erkannte Spannung **immer ein Angebot zur Öffnung** (Möglichkeiten, Perspektivwechsel, kleines Experiment) oder zum bewussten Stehenlassen. Sie wird nicht nur vertieft.

### 2.9 Vom Wunsch zum Handeln: Wenn-dann-Pläne, mentales Kontrastieren, Experimente

**Kernaussagen und Evidenz.**
- **Wenn-dann-Pläne (Implementation Intentions):** „Wenn Situation X eintritt, dann tue ich Y.“ Eine Meta-Analyse über 94 unabhängige Tests fand einen **mittleren bis großen Effekt** auf die Zielerreichung (d = .65; Gollwitzer & Sheeran, 2006) [E].
- **Mentales Kontrastieren mit Wenn-dann-Plänen** (bekannt als WOOP: Wunsch, Ergebnis, Hindernis, Plan; nach Oettingen): Eine Meta-Analyse über 21 Studien bestätigt positive Effekte auf die Zielerreichung (Wang, Wang & Gai, 2021) [E]. Der Mechanismus: Wunsch und *inneres* Hindernis werden bewusst gegenübergestellt.
- **Affektive Vorhersagen:** Menschen überschätzen systematisch, wie stark und wie lange sie künftige Ereignisse emotional berühren werden („impact bias“; Wilson & Gilbert, 2005) [E]. Das spricht dafür, Wünsche im **Kleinen zu erproben,** statt sie nur gedanklich zu bewerten.
- **Mögliche Selbste:** Vorstellungen davon, wer man werden könnte oder nicht werden möchte, steuern Motivation (Markus & Nurius, 1986) [T].
- **„Best Possible Self“-Übung:** Das Schreiben über das bestmögliche zukünftige Selbst zeigt kleine positive Effekte auf Wohlbefinden (d ≈ .33) und Optimismus (Carrillo et al., 2019; 29 Studien) [E].
- **Life Design:** Die Laufbahnforschung beschreibt berufliche Orientierung als lebenslangen, kontextuellen, erzählenden Konstruktionsprozess. Sie versteht sie nicht als einmalige „Passung“ zwischen Person und Beruf (Savickas et al., 2009) [T].

**Grenzen.**
- Wenn-dann-Pläne sind vor allem für die *Umsetzung* gut belegt, nicht für die *Wahl* von Zielen.
- Zu frühe Konkretisierung kann Erkundung abschneiden.

**Produktkonsequenz.**
- **Erproben ist Teil der Methode, nicht Zusatz.** Wege münden in kleine Experimente mit optionalem Wenn-dann-Plan.
- **Mentales Kontrastieren** ist eine Übungsform für die Perspektive „Wünsche & Richtung“, wenn ein Nutzer eine Richtung konkretisieren will. Sie ist ausdrücklich **nicht** für die Erkundungsphase gedacht.
- **Experimente werden ausgewertet** („Was hast du bemerkt?“). Erst dadurch werden sie zu Bewältigungserfahrungen und Erkenntnissen (Brücke zu 2.7 und 3.5) [S].
- **Life Design statt Matching:** Die App „matcht“ keine Menschen zu Lebenswegen. Sie unterstützt das Konstruieren und Erproben [T→S].
- **Konkrete Möglichkeiten im Alltag** (MASTER_SPEC §9a): Wenn-dann-Pläne setzen eine *konkrete Gelegenheit* voraus („Wenn Dienstag 18 Uhr, dann Lauftreff im Park“). Redaktionelle Ideen und eine optionale Suche nach Angeboten in der Umgebung können diese Lücke zwischen Richtung und Handlung schließen. Die Vermutung, dass konkrete lokale Optionen die Umsetzung erleichtern, ist plausibel, aber für diese Produktform **ungeprüft [A].**

### 2.10 Positive Psychologie und Sinn

**Evidenz zur Wirksamkeit.**
- Bolier et al. (2013) fanden in einer Meta-Analyse randomisierter Studien **kleine Effekte** positiv-psychologischer Interventionen auf subjektives Wohlbefinden (SMD 0,34), psychologisches Wohlbefinden (0,20) und Depressivität (0,23) [E].
- White, Uttl & Holder (2019) analysierten frühere Meta-Analysen neu und korrigierten dabei für die Verzerrung durch kleine Stichproben. Ergebnis: Der Effekt auf Wohlbefinden ist **deutlich kleiner** (etwa r ≈ .10), der Effekt auf Depressivität nicht robust [E].
- Carr et al. (2021) fanden über 347 Studien kleine bis mittlere Effekte (z. B. g = 0,39 auf Wohlbefinden). Die stärksten Effekte zeigten sich bei längeren, begleiteten Programmen und klinischen Stichproben, also gerade **nicht** im Kontext einer selbstgesteuerten App [E].
- **Sinn im Leben** wird heute in drei Facetten unterschieden: **Kohärenz** (das Leben ergibt Sinn), **Zweck** (Richtung, Ziele) und **Bedeutsamkeit** (das Leben ist es wert, gelebt zu werden) (Martela & Steger, 2016) [T].

**Produktkonsequenz.**
- **Ehrliches Wirkversprechen:** Wir versprechen keine Steigerung von Glück oder Wohlbefinden. Wir versprechen eine **Methode zur Orientierung und Selbstklärung.** Wirkannahmen sind Produktannahmen [A] und werden über Impact-Metriken geprüft (MASTER_SPEC §72).
- **Sinn ist mehr als ein „Lebenszweck“.** Der Lebensbereich „Sinn & innere Ausrichtung“ fragt nach allen drei Facetten. Ein Nutzer muss keinen Zweck definieren (vgl. `MASTER_SPEC.md` §6.7).

### 2.11 Methodische Risiken bei Fragen, Antwortvorschlägen und Rückmeldungen

**Kernaussagen und Evidenz.**
- **Fragen formen Antworten:** Antwortskalen, Reihenfolge, vorgegebene Optionen und vorangehende Fragen beeinflussen nachweislich, was Menschen über sich berichten (Schwarz, 1999) [E].
- **Barnum-/Forer-Effekt:** Menschen halten vage, allgemeingültige Persönlichkeitsbeschreibungen für treffend auf sich selbst (Forer, 1949) [E].

**Produktkonsequenz.**
- **Antwortvorschläge sind nie neutral.** Sie werden nach den Qualitätskriterien in Abschnitt 7 geprüft: ausgewogen, nicht suggestiv, mit Freitext- und „Weiß ich noch nicht“-Option.
- **Rückmeldungen dürfen nicht vage-schmeichelnd sein.** Jede Erkenntnis muss erkennbar auf konkrete Antworten des Nutzers zurückgehen (Transparenzregel) und zurückweisbar sein. Das gilt besonders für KI-Hypothesen in Plus.

---

## 3. Das Reflexionsmodell des Lebenskompasses [S]

> **Status:** Eigene konzeptionelle Synthese, vorläufig. Die Struktur (Lebensbereiche, Perspektiven) ist noch nicht mit Nutzern geprüft und nicht wissenschaftlich validiert. Konkrete Unterthemen, Fragen, Antwortvorschläge und Vertiefungspfade werden noch gemeinsam ausgearbeitet.

> **Konkrete Ausarbeitung:** Inhaltskatalog, Struktur, Nutzerführung, Erkenntnislogik und Möglichkeitenentwicklung stehen in [`docs/methodik/`](./docs/methodik/README.md). Dieser Abschnitt beschreibt die methodischen Grundsätze; die Methodikdokumente setzen sie um und verweisen für Evidenz hierher.

### 3.1 Überblick

```text
EBENE 1 – LEBENSWELT            EBENE 2 – PERSPEKTIVEN            EBENE 3 – ERKENNTNISSE
(Wo?)                           (Wie schaue ich hin?)             (Was wird klar?)

10 Lebensbereiche     ×         7 Reflexionsperspektiven    →     Hypothesen, die der Nutzer
                                                                  bestätigt, verändert oder
                                                                  verwirft
```

Das Modell verbindet **äußere Lebensrealität** (Lebensbereiche, Situation, Ressourcen) mit **innerem Erleben** (Erleben, Bedürfnisse, Werte und Motive, Wünsche).

**Wichtig:** Das Modell ist eine **Landkarte, kein Fragebogen.**
- 10 × 7 = 70 mögliche Felder sind kein Pensum.
- Ein Nutzer betrachtet die Bereiche, die ihn gerade beschäftigen, und vertieft dort innerhalb der Tiefenleitplanke (4.4) [S].

**Einstieg (Festlegung 2026-11-22):** zwei gleichwertige Einstiege, der **offene** („Was beschäftigt dich gerade?“) und der **bereichsbezogene** („Welchen Bereich deines Lebens möchtest du näher betrachten?“). Der Nutzer muss nicht bereits wissen, worum es ihm geht.

**Produkthierarchie:** Das Reflexionsmodell dient dem *ersten Schritt* (sich selbst und die eigene Lebenssituation verstehen). Ziel ist nicht Selbstverständnis als Selbstzweck, sondern Klarheit über Möglichkeiten und eine bewusstere Lebensgestaltung (`MASTER_SPEC.md` §1). Inhalte führen deshalb vom Verstehen zu Möglichkeiten und Erproben weiter.

### 3.2 Ebene 1 – Lebenswelt: zehn Lebensbereiche

| # | Lebensbereich | Bezug in Rahmenwerken (Auswahl) |
|---|---|---|
| 1 | Arbeit & Beruf | OECD: Arbeit & Arbeitsqualität; Cummins: Produktivität |
| 2 | Finanzen & Sicherheit | OECD: Einkommen & Vermögen, Sicherheit; WHOQOL: Umwelt (finanzielle Ressourcen) |
| 3 | Gesundheit & Wohlbefinden | OECD: Gesundheit, subjektives Wohlbefinden; WHOQOL: körperlich, psychisch |
| 4 | Liebe & Partnerschaft | OECD: soziale Beziehungen; Cummins: Intimität; WHOQOL: soziale Beziehungen |
| 5 | Familie & Freundschaften | OECD: soziale Beziehungen; WHOQOL: soziale Beziehungen |
| 6 | Wohnen & Lebensumfeld | OECD: Wohnen, Umweltqualität; WHOQOL: Umwelt |
| 7 | Freizeit & Erleben | WHOQOL: Umwelt (Freizeitmöglichkeiten); OECD: Work-Life-Balance (Zeit) |
| 8 | Persönliche Entwicklung | OECD: Wissen & Fähigkeiten; Ryff: persönliches Wachstum |
| 9 | Sinn & innere Ausrichtung | WHOQOL: Spiritualität/persönliche Überzeugungen; Martela & Steger; Ryff: Lebenssinn |
| 10 | Alltag & Lebensgestaltung | OECD: Work-Life-Balance; WHOQOL: Unabhängigkeit/Alltagsaktivitäten |

**Festlegungen 2026-11-22:**
- Die zehn Bereiche bleiben vorerst bestehen.
- **Bereich 3 heißt „Gesundheit & Wohlbefinden“** und umfasst körperliche Gesundheit, psychisches Wohlbefinden, Energie, Vitalität, Schlaf, Regeneration, Bewegung, Ernährung und Selbstfürsorge. Damit ist er ein **sensibler Bereich** (Schutzregeln, Art. 9 DSGVO, fachliche Prüfung; siehe 6).
- **Persönliche Entwicklung:** Lernen, Wachstum, Entfaltung, Kompetenzen, Selbstbild, persönliche Veränderung.
- **Sinn & innere Ausrichtung:** Bedeutung, persönliche Orientierung, Werte, Beitrag und die Frage, wofür ich meine Zeit und Energie einsetzen möchte.
- **Werte und Bedürfnisse bleiben übergreifende Perspektiven,** keine eigenständigen Lebensbereiche. Im Bereich „Sinn“ geht es um Orientierung und Beitrag; die Werte selbst werden über die Perspektive „Werte & Motive“ in allen Bereichen erkundet.
- **Gemeinschaft und Engagement** erhalten vorerst keinen eigenen Bereich, sondern werden als übergreifende Themen in passenden Bereichen berücksichtigt (konkrete Zuordnung: bei der inhaltlichen Ausarbeitung).

**Befunde aus dem Abgleich mit Rahmenwerken:**
- **Gut abgedeckt:** Arbeit, Finanzen, Gesundheit und Wohlbefinden, Beziehungen, Wohnen.
- **Bewusst übergreifend statt eigener Bereich:** gesellschaftliches Engagement und Zugehörigkeit (OECD: bürgerschaftliches Engagement; Cummins: Gemeinschaft).
- **Nur angedeutet:** physische Sicherheit (OECD), über „Finanzen & Sicherheit“ bzw. „Wohnen & Lebensumfeld“. Ob das ausreicht, ist offen (siehe 9).
- **Überschneidung:** „Alltag & Lebensgestaltung“ überschneidet sich mit Arbeit, Wohnen und Freizeit (Zeitverwendung). Die Abgrenzung erfolgt in den Unterthemen; eine Arbeitsbeschreibung des Bereichs ist noch offen.
- **Kultur und Lebensform:** Die Bereiche sollen Lebensformen nicht normativ vorgeben. Partnerschaft ist z. B. nicht für jeden relevant. **Jeder Bereich ist optional,** „trifft gerade nicht zu“ ist eine gültige Antwort.

### 3.3 Ebene 2 – sieben Reflexionsperspektiven

| # | Perspektive | Leitfrage | Wissenschaftliche Grundlage | Evidenz |
|---|---|---|---|---|
| 1 | **Situation** | Wie sieht meine aktuelle Situation aus? | OECD/WHOQOL: objektive Lebensbedingungen; Watkins: konkrete Verarbeitung | T / E |
| 2 | **Erleben** | Wie geht es mir damit? | OECD-SWB: Affekt und Lebensbewertung; Kashdan et al.: Gefühlsdifferenzierung; Lieberman et al.: Benennen von Gefühlen | T / E |
| 3 | **Bedürfnisse** | Was brauche ich? | SDT/BPNT (Ryan & Deci; Vansteenkiste et al.; Chen et al.); Tay & Diener | E / T |
| 4 | **Werte & Motive** | Was ist mir wirklich wichtig – und warum? | Schwartz; Kasser & Ryan; Sheldon & Elliot (Selbstkonkordanz); Elliot & Thrash (Annäherung/Vermeidung) | T / E |
| 5 | **Ressourcen & Möglichkeiten** | Was steht mir zur Verfügung? | Bandura (Selbstwirksamkeit); Hobfoll (COR); Schutte & Malouff (Stärken) | T / E |
| 6 | **Spannungen & Zusammenhänge** | Was passt zusammen, was widerspricht sich? | Emmons & King; Kelly et al. (Zielkonflikt); Higgins (Selbstdiskrepanz); Edwards & Rothbard (Spillover); Schwartz (Wertespannungen) | E / T |
| 7 | **Wünsche & Richtung** | Wie möchte ich meine Situation gestalten? | Markus & Nurius (mögliche Selbste); Wilson & Gilbert (affektive Vorhersagen); Oettingen/Wang et al. (mentales Kontrastieren); Gollwitzer & Sheeran; Savickas (Life Design) | E / T |

**Reihenfolge.** Die Nummerierung ist eine *sinnvolle Standardreihenfolge* (vom Beschreiben über das Verstehen zum Gestalten), **keine Pflicht** [S]. Nutzer dürfen bei jeder Perspektive einsteigen, z. B. direkt bei einem Wunsch.

**Bezug zur Erkenntnis-Schleife (MASTER_SPEC):**

| Schritt der Schleife | Getragen von |
|---|---|
| Wahrnehmen | Situation, Erleben |
| Verstehen | Bedürfnisse, Werte & Motive |
| Zusammenhänge erkennen | Spannungen & Zusammenhänge, Erkenntnis-Ebene |
| Möglichkeiten entdecken | Ressourcen & Möglichkeiten, Wünsche & Richtung, Wege |
| Erproben | Experimente (Wege) |
| Erkenntnisse integrieren | Erkenntnis-Ebene, Entwicklung |

### 3.4 Begriffsabgrenzungen (verbindlich für Inhalte)

Diese Abgrenzungen sind die Antwort auf die Analysefrage „Werden Werte, Bedürfnisse, Wünsche und Motive sauber unterschieden?“. Bislang war das nicht der Fall. Zum Beispiel standen „Sicherheit“ und „Ruhe“ sowohl bei Werten als auch bei Bedürfnissen.

| Begriff | Arbeitsdefinition | Typische Frageform | Beispiel |
|---|---|---|---|
| **Situation** | Beschreibbare äußere Umstände | „Wie sieht es gerade aus?“ | „Ich arbeite 45 Stunden, pendle 1 Stunde.“ |
| **Erleben** | Gefühle und Bewertungen in Bezug auf die Situation | „Wie geht es dir damit?“ | „Erschöpft, manchmal leer.“ |
| **Bedürfnis** | Etwas, das ein Mensch *braucht,* um sich wohl und funktionsfähig zu fühlen. Grundsätzlich bei allen Menschen vorhanden, situativ mehr oder weniger erfüllt. Hintergrundstruktur: SDT [T]; Alltagssprache: Ruhe, Sicherheit, Freiraum, Nähe … [S] | „Was fehlt dir hier? Was brauchst du?“ | „Ich brauche mehr Selbstbestimmung über meine Zeit.“ |
| **Wert** | Bereichsübergreifendes Leitprinzip: was einem *wichtig* ist, wonach man sein Handeln ausrichten möchte. Individuell gewichtet [T] | „Was ist dir dabei wichtig? Wofür stehst du hier ein?“ | „Familie ist mir wichtig.“ |
| **Motiv** | Der *Beweggrund* hinter einem Wunsch oder Verhalten, das „Warum“. Kann annähernd oder vermeidend sein [T] | „Warum möchtest du das? Was würde sich dadurch verändern?“ | „Damit ich nicht mehr fremdbestimmt bin.“ |
| **Wunsch** | Konkrete Vorstellung davon, was anders sein soll. **Nicht automatisch ein Ziel** (MASTER_SPEC §7) | „Was wünschst du dir?“ | „Ich möchte reich werden.“ |
| **Richtung** | Eine noch offene Orientierung, wohin es gehen soll, ohne festes Ziel | „Wohin soll es sich bewegen?“ | „Mehr Zeit für Familie, weniger Abhängigkeit vom Job.“ |
| **Ziel** | Ein bewusst gewählter, konkreter Zielzustand. Entsteht **nur auf Wunsch** des Nutzers | „Was genau möchtest du erreichen?“ | „Ab Herbst 4-Tage-Woche.“ |
| **Ressource** | Etwas, das *vorhanden* ist und genutzt werden kann (Zeit, Energie, Beziehungen, Fähigkeiten, Geld, Erfahrungen) | „Was hilft dir? Was hast du schon?“ | „Meine Schwester hat das schon einmal gemacht.“ |
| **Möglichkeit** | Ein denkbarer Handlungsspielraum, der sich aus Ressourcen und Richtung ergibt | „Was wäre denkbar?“ | „Teilzeit für ein Jahr ausprobieren.“ |

**Wissenschaftliche Modelle und Alltagssprache (Festlegung 2026-11-22):** SDT und die Wertetheorie nach Schwartz sind die **theoretische Grundlage.** Die Oberfläche verwendet **verständliche Alltagssprache.** Bedürfnisse und Werte werden methodisch sauber unterschieden. Eine von uns zusammengestellte Liste von Begriffen ist eine **eigene Synthese [S]** und darf **nicht** als wissenschaftlich einheitliche Bedürfnis- oder Werteliste bezeichnet werden. Welche Begriffe die Listen konkret enthalten, ist offen (siehe 9).

**Regel für Antwortvorschläge:** Ein Begriff darf in mehreren Perspektiven vorkommen, wenn er dort **jeweils etwas anderes bedeutet**. Beispiel: *Sicherheit* als Wert („Sicherheit ist mir wichtig“) vs. als Bedürfnis („Ich brauche gerade Sicherheit“). Die Frageformulierung muss den Unterschied dann deutlich machen. Identische Optionslisten in verschiedenen Perspektiven sind unzulässig.

**Laddering als Kernbewegung [S]:** Die zentrale Verbindungsbewegung im Modell führt vom **Wunsch** über das **Motiv** zum **Bedürfnis** und **Wert**:

> Wunsch: „reich werden“ → Motiv: „nicht mehr im Job arbeiten müssen“ → Bedürfnis: Autonomie über Zeit → Wert: Familie

Diese Bewegung ist in Free als geführte Fragefolge (ohne KI) möglich und in Plus dialogisch vertiefbar – in beiden Fällen innerhalb der Tiefenleitplanke (4.4): keine endlosen Warum-Fragen.

### 3.5 Ebene 3 – Erkenntnisse

**Erkenntnistypen:**
1. erkannte Bedürfnisse (und wie erfüllt sie gerade sind)
2. erkannte Werte (und wo sie sich zeigen)
3. Zusammenhänge zwischen Lebensbereichen (z. B. Spillover)
4. wiederkehrende Themen und Spannungen
5. vorhandene Ressourcen
6. Wünsche und persönliche Prioritäten
7. mögliche Entwicklungsrichtungen

**Status einer Erkenntnis (Hypothesen-Lebenszyklus):**

```text
vorgeschlagen  ──►  bestätigt
      │       ──►  verändert (Nutzer formuliert um)
      │       ──►  verworfen
      ▼
 (jede Erkenntnis hat ein Datum und darf später erneut geprüft werden)
```

**Regeln:**
- **Eine Erkenntnis ist eine Hypothese, bis der Nutzer sie bestätigt.** Auch bestätigte Erkenntnisse beschreiben *den aktuellen Stand,* keine stabile Persönlichkeitseigenschaft.
- **Formulierung:** „Es scheint, dass …“, „Mehrfach taucht … auf“. **Nie** „Du bist …“ oder „Der wahre Grund ist …“ (MASTER_SPEC §29).
- **Transparenz:** Jede vorgeschlagene Erkenntnis zeigt, *woraus* sie abgeleitet ist („Du hast bei Arbeit und Partnerschaft ‚Zeit‘ genannt“).
- **Verwerfen ist ein wertvolles Ergebnis,** kein Fehler. Es wird nicht als Misserfolg dargestellt.

**Herkunft von Erkenntnissen nach Produktstufe:**

| | Free (ohne KI) | Plus (mit KI) |
|---|---|---|
| **Vom Nutzer selbst formuliert** | ✓ (Freitext, „Was ist dir klar geworden?“) | ✓ |
| **Einfache, transparente Muster und Verknüpfungen** | ✓ z. B. „‚Freiheit‘ hast du in drei Bereichen genannt“ | ✓ |
| **Inhaltliche Hypothesen aus Freitext und Verlauf** | – | ✓ KI-Hypothesen, immer als Vorschlag, mit Herleitung, bestätigbar/veränderbar/verwerfbar |

**Regeln für Erkenntnisse in Free (Festlegung 2026-11-22):**
1. Nur **ausdrücklich angegebene** Informationen werden verknüpft.
2. **Keine** Persönlichkeitsmerkmale oder psychologischen Hintergründe aus wenigen Antworten ableiten.
3. Hypothesen werden ausdrücklich als **Möglichkeiten** gekennzeichnet.
4. Die **Grundlage** jeder Verknüpfung wird nachvollziehbar gemacht.
5. **Keine Scheinerkenntnisse** erzeugen.
6. Komplexe psychologische Interpretationen werden **nicht** als automatische Free-Erkenntnisse ausgegeben.

Die Free-Erkenntnisse sind damit bewusst **einfache, nachvollziehbare Verknüpfungen** und keine Pseudo-Interpretationen. Das ist zugleich Schutz vor dem Barnum-Effekt (2.11). Welche Muster konkret angeboten werden, ist offen (siehe 9).

---

## 4. UX-Prinzip: Offenheit mit Orientierung [S]

### 4.1 Drei Zugänge zu jeder relevanten Frage

1. **Auswahl** aus passenden Vorschlägen (Mehrfachauswahl, wo inhaltlich sinnvoll)
2. **Eigene Formulierung** per Freitext
3. **„Ich weiß es noch nicht“** mit Unterstützung bei der Orientierung

Die App setzt **nie** voraus, dass ein Nutzer schon weiß, was ihn beschäftigt oder was er braucht.

### 4.2 Anforderungen an Antwortvorschläge

- passen zur **Frage und Perspektive** (keine Werte-Optionen bei einer Bedürfnisfrage)
- schließen sich **nicht gegenseitig aus**, wenn Mehrfachauswahl angeboten wird
- sind **ausgewogen** (nicht nur positive oder nur problematische Optionen, keine Reihenfolge, die eine Antwort nahelegt)
- decken **Annäherung und Vermeidung** ab, wo relevant
- sind **konkret und alltagssprachlich,** keine Fachbegriffe wie „Autonomie“ ohne Erläuterung
- enthalten immer die **Freitext-** und die **„Weiß ich noch nicht“-Option**
- sind nach Schwarz (1999) **Einflussfaktoren** und werden deshalb redaktionell geprüft (Abschnitt 7)

### 4.3 „Ich weiß es noch nicht“ – Orientierung ohne KI (Free)

Diese Unterstützungsformen sind ohne KI umsetzbar [S]:
- **Beispiele** dafür, was andere in ähnlichen Situationen genannt haben (redaktionell, nicht aus Nutzerdaten)
- **Annäherung über das Gegenteil:** „Was möchtest du hier auf keinen Fall?“
- **Annäherung über konkrete Momente:** „Denk an den letzten Tag, an dem es sich hier gut / schlecht angefühlt hat.“
- **Perspektivwechsel:** „Was würde eine Freundin, die dich gut kennt, vermuten?“
- **Zurückstellen:** „Lass es offen. Wir kommen später darauf zurück.“ Das ist ausdrücklich ein gültiger Zustand.

In Plus kann zusätzlich der Coach dialogisch nachfragen.

### 4.4 Dosierte Vertiefung statt endloser Frageketten

**UX-Leitplanke (Festlegung 2026-11-22):**
- **eine Ausgangsfrage,**
- anschließend **höchstens zwei bis drei gezielte Vertiefungen,** sofern diese sinnvoll sind,
- weitere Lebensbereiche **nur bei plausiblen Zusammenhängen** einbeziehen,
- jederzeit **überspringen, pausieren und beenden,**
- **keine endlosen Warum-Fragen** oder künstlichen Frageketten.

> Eine gute Erkenntnis ist wichtiger als eine große Anzahl von Fragen.

Ergänzend (aus der Forschung zu Grübeln, 2.6):
- Nach einer Vertiefung gibt es einen **natürlichen Endpunkt,** z. B. *Erkenntnis festhalten* oder *für heute genug*.
- Warum-Fragen wechseln nach spätestens zwei bis drei Schritten ins Konkrete (Situationen, Momente, kleine Experimente).
- **Belastende Inhalte** („Erleben“, „Spannungen“) enden nicht mit einer weiteren Problemfrage. Sie enden mit Öffnung, Ressource oder Abschluss.
- Es gibt **keinen Vollständigkeitsdruck:** keine Fortschrittsanzeige über 70 Felder, kein „Du hast erst 20 % ausgefüllt“.

---

## 5. Reflexions- und Übungstypen

Die folgenden Typen sind **Formate,** keine fertigen Inhalte. Konkrete Fragen werden gemeinsam ausgearbeitet und nach Abschnitt 7 geprüft.

| Typ | Zweck | Perspektive(n) | Grundlage | Evidenz für das *Prinzip* | Free | Plus-Ergänzung | Hauptrisiko |
|---|---|---|---|---|---|---|---|
| **Bestandsaufnahme** | Situation konkret beschreiben | Situation | OECD/WHOQOL; Watkins (konkret) | T | ✓ | Rückfragen | Pflichtgefühl, Vollständigkeitsdruck |
| **Gefühle benennen** | Erleben differenziert wahrnehmen | Erleben | Kashdan et al.; Lieberman et al. | E (Labor/korrelativ) | ✓ (differenzierte Gefühlswörter) | Spiegeln | Grübeln, Krisensignale |
| **Bedürfnis-Check** | Erfüllung von Bedürfnissen in einem Bereich einschätzen | Bedürfnisse | SDT/BPNT | E/T | ✓ | Zusammenhänge über Bereiche | Pseudo-Messung, Score-Gefühl |
| **Werte im Alltag** | Werte konkret verorten („Wann hast du zuletzt danach gehandelt?“) | Werte & Motive | Schwartz; Selbstkonkordanz | T | ✓ | Muster erkennen | Soziale Erwünschtheit |
| **Warum-Leiter (Laddering)** | Vom Wunsch zum dahinterliegenden Bedürfnis/Wert | Wünsche → Motive → Bedürfnisse/Werte | Sheldon & Elliot; MASTER_SPEC §7 | S | ✓ (geführte Fragefolge) | Dialogische Vertiefung | Endlosfragen, Abstraktion → Grübeln |
| **Ressourcen-Inventar** | Vorhandenes sichtbar machen | Ressourcen | Hobfoll; Bandura; Stärkenforschung | T/E | ✓ | Ressourcen bereichsübergreifend verknüpfen | Toxische Positivität |
| **Spannungsbild** | Zwei Dinge gegenüberstellen, die in verschiedene Richtungen ziehen | Spannungen & Zusammenhänge | Emmons & King; Kelly et al.; Schwartz | E/T | ✓ (Gegenüberstellung aus eigenen Antworten) | Hypothesen zu Ursachen | Grübeln, Lähmung |
| **Bereichsbrücke** | Zusammenhang zwischen zwei Lebensbereichen erkunden („Was nimmst du von der Arbeit mit nach Hause?“) | Spannungen & Zusammenhänge | Edwards & Rothbard | T | ✓ | Muster über Zeit | Überinterpretation |
| **Perspektivwechsel / Selbstdistanz** | Abstand gewinnen (Freundesperspektive, dritte Person, „in fünf Jahren“) | alle, v. a. Erleben, Spannungen | Kross & Ayduk | E (Labor) | ✓ | Gezielter Einsatz | Kann distanziert wirken |
| **Möglichkeitsraum** | Mehrere (2–4) unterschiedliche Optionen denken, bevor bewertet wird | Ressourcen & Möglichkeiten; Wünsche & Richtung | MASTER_SPEC §9; Savickas | T/S | ✓ (redaktionelle Wege + eigene Optionen) | Personalisierte Wege | Überforderung durch Optionen |
| **Mentales Kontrastieren** | Wunsch, bestes Ergebnis, inneres Hindernis, Wenn-dann-Plan | Wünsche & Richtung | Oettingen; Wang et al. 2021 | E | ✓ | Begleitung beim Formulieren | Zu früh im Prozess |
| **Ideen für den Alltag** (geplante Ausbaustufe, MASTER_SPEC §9a) | Aus einer Richtung konkrete Aktivitäten und Angebote ableiten, inkl. kostenloser Möglichkeiten; optional Suche in der Umgebung | Ressourcen & Möglichkeiten; Wünsche & Richtung | Gollwitzer & Sheeran (konkrete Gelegenheit); Bandura | A | ✓ (redaktionell + Absprung zur Kartensuche) | Ideen persönlich zuschneiden | Kommerzialisierung, Kaufdruck, ungeprüfte Anbieter |
| **Kleines Experiment mit Wenn-dann-Plan** | Eine Möglichkeit im Kleinen erproben | Erproben | Gollwitzer & Sheeran; Bandura; Wilson & Gilbert | E | ✓ | Anpassen, Nachfassen | Leistungsdruck |
| **Experiment-Auswertung** | „Was hast du bemerkt? Was überrascht dich?“ | Erkenntnisse | Bandura (Bewältigungserfahrung); Grant et al. (Einsicht) | T/S | ✓ | Verknüpfung mit Kompass | Bewertung als Erfolg/Misserfolg |
| **Rückblick** | Was hat sich über Zeit verändert? Welche Erkenntnisse gelten noch? | Erkenntnisse integrieren | Hypothesen-Lebenszyklus (3.5) | S | ✓ (auf eigene Einträge) | Verdichtete Entwicklungsrückblicke | Selbstabwertung („nichts geschafft“) |
| **Bestes mögliches Selbst** (optional) | Positive Zukunftsvorstellung | Wünsche & Richtung | Carrillo et al. 2019 | E (klein) | ✓ (optional) | – | Druck, Diskrepanzgefühl |

---

## 6. Grenzen und Risiken

| Risiko | Beschreibung | Gegenmaßnahme (Produkt) |
|---|---|---|
| **Grübeln statt Reflexion** | Abstraktes, kreisendes „Warum“-Denken bei belastenden Themen | Konkrete Fragen, Selbstdistanz-Angebote, Endpunkte, begrenzte Laddering-Tiefe, Öffnung nach Spannungen (2.6, 4.4) |
| **Überforderung** | 70-Felder-Landkarte als Pensum erlebt | Bereichsauswahl, keine Vollständigkeitsanzeige, „für heute genug“ |
| **Suggestion** | Antwortvorschläge legen Antworten nahe | Qualitätskriterien (7), Freitext, „Weiß ich noch nicht“, Ausgewogenheit |
| **Barnum-Effekt / Scheinerkenntnis** | Vage Rückmeldungen wirken treffend | Transparenzregel, nur nachvollziehbare Muster in Free, Herleitung bei KI-Hypothesen |
| **Typisierung durch die Hintertür** | Muster werden zu Etiketten („Du bist freiheitsorientiert“) | Hypothesen-Lebenszyklus, Datierung, situative Formulierung |
| **Selbstoptimierungsdruck** | Reflexion wird zur Leistung | Kein Score, keine Streaks, keine Bewertung von Experimenten als Erfolg/Misserfolg |
| **Individualisierung struktureller Probleme** | „Du musst nur deine Ressourcen nutzen“ | Ressourcen realistisch inkl. Fehlendem erfragen, keine Schuldzuweisung |
| **Belastung, Krise** | Reflexion berührt Trauer, Gewalt, Suizidgedanken, psychische Erkrankung | **Auch in Free:** jederzeit erreichbare Hilfehinweise mit festen, fachlich geprüften Texten; klare Schutz- und Verweisregeln für sensible Inhalte (`MASTER_SPEC.md` §39). Ob Free-Freitexte lokal auf Signalwörter geprüft werden, ist offen. Plus: Safety-Pipeline (`ARCHITECTURE.md` §7.5, §9). |
| **Übertragung klinischer Befunde** | Wirkbelege aus Therapie werden für die App behauptet | Evidenzlegende, ehrliches Wirkversprechen (2.10) |
| **Kleine Effekte** | Selbstgesteuerte Interventionen wirken im Mittel wenig | Kein Wohlbefindensversprechen; Wirkung über Impact-Metriken prüfen |
| **Kulturelle und lebensformbezogene Verzerrung** | Lebensbereiche und Werte implizieren Normen | Optionale Bereiche, neutrale Formulierungen, Prüfung mit diversen Nutzern |
| **Besonders schützenswerte Daten** | Erleben, Gesundheit, Sinn/Religion, Partnerschaft berühren Art. 9 DSGVO | Free lokal; Plus nur mit ausdrücklicher Einwilligung und Datenminimierung (`ARCHITECTURE.md` §12) |
| **Kommerzialisierung von Möglichkeiten** | Lokale Vorschläge verschieben den Fokus von Selbstklärung zu Konsum („Buch einen Kurs“) | Kostenlose Möglichkeiten gleichwertig; Ideen sind Aktivitätsarten, keine Anbieter; keine bezahlten Platzierungen ohne Produktentscheidung (MASTER_SPEC §9a) |
| **Scheinempfehlung** | Externe Suchergebnisse wirken wie von der App geprüft | Klare Trennung redaktionell/extern; Hinweis „nicht von uns geprüft“ |
| **Abhängigkeit** | Nutzer delegiert Selbstverständnis an App/KI | Hypothesen statt Urteile, Ermutigung zu menschlichen Gesprächen (MASTER_SPEC §38) |

---

## 7. Qualitätskriterien für Inhalte

Jeder Inhalt (Frage, Antwortvorschlag, Übung, Weg, Impuls) wird vor Aufnahme gegen diese Kriterien geprüft.

| # | Kriterium | Prüffrage | Nicht erfüllt, wenn … |
|---|---|---|---|
| 1 | **Psychologische Relevanz** | Ist erkennbar, welche Perspektive und welcher Mechanismus (Abschnitt 2/3) angesprochen wird? | Die Frage ist nur „schön“ und hat keine methodische Funktion. |
| 2 | **Konkrete Verständlichkeit** | Versteht man die Frage ohne Vorwissen, in einem Lesedurchgang? | Fachbegriffe, Abstraktionen, Mehrfachfragen in einem Satz |
| 3 | **Differenzierung** | Unterscheidet der Inhalt sauber zwischen Situation, Erleben, Bedürfnis, Wert, Motiv, Wunsch (3.4)? | Optionslisten wiederholen sich über Perspektiven hinweg ohne Bedeutungsunterschied. |
| 4 | **Perspektivenvielfalt** | Bietet der Inhalt eine andere Sicht an, als der Nutzer vermutlich schon hat? | Er bestätigt nur, was der Nutzer ohnehin denkt. |
| 5 | **Anschluss an die Lebensrealität** | Bezieht sich der Inhalt auf konkrete Situationen, Momente oder Handlungen? | Er bleibt rein abstrakt („Was ist der Sinn deines Lebens?“ ohne Hinführung). |
| 6 | **Freiwillige Vertiefung** | Kann der Nutzer aufhören, überspringen, „weiß ich nicht“ sagen, ohne Nachteil? | Es gibt Pflichtfelder, Fortschrittsdruck oder Schuldsprache. |
| 7 | **Möglichkeit zur Erprobung** | Führt der Inhalt (direkt oder über wenige Schritte) zu etwas, das man im Kleinen ausprobieren kann? | Es gibt nur Nachdenken, nie Handeln. |
| 8 | **Keine Suggestion, keine Manipulation** | Ist die Frage offen und ausgewogen? Sind alle Antworten gleich legitim? | Sie enthält wertende Begriffe, eine erwünschte Antwort oder Angst-/Verknappungsrhetorik. |
| 9 | **Grübelschutz** *(zusätzlich)* | Gibt es nach belastenden Fragen einen Endpunkt, eine Öffnung oder einen Perspektivwechsel? | Problemfragen reihen sich ohne Ausweg aneinander. |
| 10 | **Keine Typisierung** *(zusätzlich)* | Beschreibt der Inhalt einen aktuellen Stand statt einer festen Eigenschaft? | „Du bist …“, „Dein Typ …“ |
| 11 | **Evidenzehrlichkeit** *(zusätzlich)* | Behauptet der Inhalt nur, was die Evidenz trägt? | „Wissenschaftlich bewiesen“, Wirkversprechen ohne Beleg |
| 12 | **Safety-Tauglichkeit** *(zusätzlich)* | Ist klar, was passiert, wenn ein Nutzer hier etwas Belastendes eingibt? | Kein Hilfehinweis erreichbar, Frage lädt zu Krisenexploration ein |

**Prüfprozess:**

**Verbindlich (Festlegung 2026-11-22):** Sensible Inhalte und Grenzfälle werden **vor Veröffentlichung durch qualifizierte psychologische Fachpersonen geprüft.** Ohne diese Prüfung werden sie nicht veröffentlicht.

Vorgeschlagener Ablauf ([A], noch nicht festgelegt):
1. Erstellung mit Kennzeichnung von Perspektive, Mechanismus und Evidenzkürzel
2. Redaktionelle Prüfung gegen die 12 Kriterien (Vier-Augen-Prinzip)
3. Fachliche Prüfung sensibler Inhalte (u. a. Gesundheit & Wohlbefinden, Partnerschaft, Sinn, Perspektiven „Erleben“ und „Spannungen“, Hilfehinweise). Wer prüft und wie das organisiert wird, ist offen.
4. Test mit Nutzern (Verständlichkeit, Belastung, Erkenntnisgewinn)
5. Versionierung der Inhalte, damit Änderungen nachvollziehbar bleiben

---

## 8. Übersetzung in Produktentscheidungen

| Erkenntnis aus der Forschung | Produktentscheidung |
|---|---|
| Lebensbedingungen ≠ Erleben (OECD, WHOQOL) | Perspektiven „Situation“ und „Erleben“ getrennt |
| Grundbedürfnisse sind universell, nicht typisierend (SDT) | Bedürfnisse situativ pro Bereich, nie als Persönlichkeitstyp |
| Keine strenge Bedürfnishierarchie (Tay & Diener) | Keine Pyramiden-Logik in der Methodik |
| Werte sind bereichsübergreifend, Spannungen normal (Schwartz) | Werte pro Bereich erfragen, bereichsübergreifend zusammenführen; Spannungen beschreibend benennen |
| Selbstkonkordante Ziele wirken (Sheldon & Elliot) | Warum-Leiter vom Wunsch zum Bedürfnis/Wert |
| Reflexion ≠ Grübeln (Trapnell & Campbell; Watkins) | Konkrete Fragen, Endpunkte, Selbstdistanz, begrenzte Tiefe |
| Reflexion ≠ Einsicht (Grant et al.) | Erkenntnisse explizit festhalten lassen, nicht nur Fragen stellen |
| Zielkonflikte fördern Grübeln (Emmons & King) | Nach Spannungen immer Öffnung oder Abschluss anbieten |
| Wenn-dann-Pläne und mentales Kontrastieren wirken (Gollwitzer & Sheeran; Wang et al.) | Experimente mit optionalem Wenn-dann-Plan; mentales Kontrastieren für die Konkretisierung |
| Affektive Vorhersagen sind fehleranfällig (Wilson & Gilbert) | Wünsche im Kleinen erproben statt nur gedanklich bewerten |
| Bewältigungserfahrungen stärken Selbstwirksamkeit (Bandura) | Experiment-Auswertung als fester Schritt |
| Fragen formen Antworten (Schwarz) | Redaktionelle Prüfung jeder Antwortoption |
| Barnum-Effekt (Forer) | Transparenzregel; Free nur nachvollziehbare Muster |
| Kleine Effekte von Wohlbefindensinterventionen (Bolier; White et al.; Carr et al.) | Ehrliches Wirkversprechen: Orientierung und Selbstklärung, nicht Glück |
| Sinn hat drei Facetten (Martela & Steger) | Bereich „Sinn“ fragt nach Kohärenz, Richtung, Bedeutsamkeit, nicht nur nach „Zweck“ |
| Life Design statt Matching (Savickas) | Wege werden konstruiert und erprobt, nicht „gematcht“ |

---

## 9. Offene methodische Fragen und zu prüfende Annahmen

> Stand 2026-11-22: Zu mehreren der folgenden Punkte gibt es inzwischen **Vorschläge** in `docs/methodik/` (u. a. Muster für Free in `ERKENNTNISLOGIK.md` §3, Vertiefungstiefe in `NUTZERFUEHRUNG.md` §6, Lebenssituationen und „Was ich mitbringe“ in `REFLEXIONSMODELL.md` §4–5). Sie bleiben offen, bis sie freigegeben sind. Eine vollständige Liste der offenen Punkte der Methodik steht in `docs/methodik/BESTANDSAUFNAHME.md` §5 und am Ende jedes Methodikdokuments.

**Am 2026-11-22 entschieden** (eingearbeitet in 3.1, 3.2, 3.4, 3.5, 4.4, 7):
- Lebensbereiche bleiben bei zehn; Gemeinschaft/Engagement übergreifend; Bereich 3 „Gesundheit & Wohlbefinden“; Abgrenzung „Persönliche Entwicklung“ / „Sinn & innere Ausrichtung“
- zwei gleichwertige Einstiege
- Tiefenleitplanke: eine Ausgangsfrage, höchstens zwei bis drei Vertiefungen
- SDT/Schwartz als Theorie, Alltagssprache im UI, keine Bezeichnung eigener Listen als „wissenschaftlich“
- Regeln für Free-Erkenntnisse
- fachliche Prüfung sensibler Inhalte vor Veröffentlichung
- Limbic® Map nicht Teil der Grundlage; „ZDE“ nur interne historische Inspiration (siehe 11)

**Weiterhin offen (gemeinsam zu klären):**
1. **Konkrete Begriffslisten:** Welche Alltagsbegriffe für Bedürfnisse und Werte werden angeboten, und wie werden sie den Modellen (SDT, Schwartz) im Hintergrund zugeordnet (z. B. „Sicherheit“, „Ruhe“, „Sinn“, die keine SDT-Grundbedürfnisse sind)?
2. **Konkrete Free-Muster:** Welche Verknüpfungen erfüllen die Regeln aus 3.5 und sind zugleich hilfreich?
3. **Unterthemen und Arbeitsbeschreibungen** für die Bereiche ohne Beschreibung (u. a. „Alltag & Lebensgestaltung“); Zuordnung von Gemeinschaft/Engagement zu Bereichen.
4. **Physische Sicherheit:** Reicht die Abdeckung über „Finanzen & Sicherheit“ bzw. „Wohnen & Lebensumfeld“?
5. **Eigenschaften und Interessen** (frühere Ebene „Was macht mich aus?“): Brauchen sie einen eigenen bereichsübergreifenden Ort?
6. **„Wie möchte ich nicht leben?“ und „Was möchte ich bewirken?“:** konkrete Ausgestaltung als Zugänge innerhalb von „Wünsche & Richtung“ bzw. „Sinn“.
7. **Wie das erste Aha-Erlebnis in Free entsteht** (Onboarding).
8. **Schutz- und Verweisregeln im Detail,** Grenzfälle, Hilfehinweise; ob Free-Freitexte lokal auf Signalwörter geprüft werden.
9. **Organisation der fachlichen Prüfung** (wer, wie, wann).
10. **Präsenz und Genussfähigkeit** (MASTER_SPEC §4): Werden Achtsamkeits- und Savoring-Forschung als eigene Grundlage aufgenommen?
11. **Möglichkeiten im Alltag:** Wann wird von der Reflexion zu konkreten Ideen übergeleitet, ohne die Erkundung zu früh abzuschneiden? Welche Kategorien gelten als sensibel?

**Zu prüfende Produktannahmen [A]:**
- A1: Nutzer erleben eine Landkarte aus Bereichen und Perspektiven als orientierend, nicht als überfordernd.
- A2: Die Warum-Leiter führt in Free ohne KI zu einem Aha-Erlebnis.
- A3: Regelbasierte Muster („taucht in drei Bereichen auf“) werden als hilfreich und nicht als banal erlebt.
- A4: „Ich weiß es noch nicht“ wird genutzt und nicht als Scheitern empfunden.
- A5: Kleine Experimente mit Auswertung sind ein tragfähiger Grund, nach einigen Tagen zurückzukehren, ohne Nutzungsdruck.
- A6: Die drei Zugänge (Auswahl, Freitext, offen lassen) senken die Einstiegshürde gegenüber reiner Einzelauswahl.
- A7: Konkrete Ideen und lokale Angebote erhöhen die Wahrscheinlichkeit, dass aus einer Richtung ein Experiment wird.

**Noch nicht aufgearbeitete Forschungsbereiche:** Achtsamkeit und Savoring; Entscheidungsforschung (z. B. Umgang mit vielen Optionen); Forschung zu digitalen Selbsthilfe-Apps bei *nicht-klinischen* Nutzern (Engagement, Abbruch, Wirkung); Narrative Identität.

---

## 10. Quellen

**Prüfstatus:** ✓ = Titel, Publikationsort und DOI bzw. stabiler Link wurden im Rahmen dieser Ausarbeitung (2026-11-21) per Recherche bestätigt. ◐ = Titel und Publikationsort bestätigt, DOI nicht bestätigt (stabiler Link angegeben). ○ = Standardliteratur, bibliografische Angaben aus Fachkenntnis, **vor externer Veröffentlichung gegenprüfen.**

### Rahmenwerke zu Lebensqualität und Wohlbefinden
- ✓ OECD (2013). *OECD Guidelines on Measuring Subjective Well-being.* OECD Publishing. https://doi.org/10.1787/9789264191655-en
- ◐ OECD (2025). *OECD Guidelines on Measuring Subjective Well-being: 2025 Update.* OECD Publishing. https://www.oecd.org/en/publications/oecd-guidelines-on-measuring-subjective-well-being-2025-update_9203632a-en.html
- ◐ OECD (2020). *How's Life? 2020: Measuring Well-being.* OECD Publishing. https://www.oecd.org/en/publications/how-s-life/volume-/issue-_9870c393-en/full-report.html
- ✓ The WHOQOL Group (1995). The World Health Organization Quality of Life assessment (WHOQOL): Position paper from the World Health Organization. *Social Science & Medicine, 41*(10), 1403–1409. https://doi.org/10.1016/0277-9536(95)00112-K
- ✓ The WHOQOL Group (1998). Development of the World Health Organization WHOQOL-BREF quality of life assessment. *Psychological Medicine, 28*(3), 551–558. https://doi.org/10.1017/S0033291798006667
- ✓ Cummins, R. A. (1996). The domains of life satisfaction: An attempt to order chaos. *Social Indicators Research, 38*(3), 303–328. https://doi.org/10.1007/BF00292050
- ○ Ryff, C. D. (1989). Happiness is everything, or is it? Explorations on the meaning of psychological well-being. *Journal of Personality and Social Psychology, 57*(6), 1069–1081. https://doi.org/10.1037/0022-3514.57.6.1069
- ○ Ryff, C. D., & Keyes, C. L. M. (1995). The structure of psychological well-being revisited. *Journal of Personality and Social Psychology, 69*(4), 719–727. https://doi.org/10.1037/0022-3514.69.4.719
- ◐ Springer, K. W., & Hauser, R. M. (2006). An assessment of the construct validity of Ryff's Scales of Psychological Well-Being: Method, mode, and measurement effects. *Social Science Research, 35*(4), 1080–1102. Preprint: https://users.ssc.wisc.edu/~hauser/Springer_Hauser_PWB_MS_SSR_081805.pdf

### Bedürfnisse und Motivation
- ○ Ryan, R. M., & Deci, E. L. (2000). Self-determination theory and the facilitation of intrinsic motivation, social development, and well-being. *American Psychologist, 55*(1), 68–78. https://doi.org/10.1037/0003-066X.55.1.68
- ✓ Vansteenkiste, M., Ryan, R. M., & Soenens, B. (2020). Basic psychological need theory: Advancements, critical themes, and future directions. *Motivation and Emotion, 44*, 1–31. https://doi.org/10.1007/s11031-019-09818-1
- ✓ Chen, B., Vansteenkiste, M., Beyers, W., et al. (2015). Basic psychological need satisfaction, need frustration, and need strength across four cultures. *Motivation and Emotion, 39*(2), 216–236. https://doi.org/10.1007/s11031-014-9450-1
- ✓ Tay, L., & Diener, E. (2011). Needs and subjective well-being around the world. *Journal of Personality and Social Psychology, 101*(2), 354–365. https://doi.org/10.1037/a0023779
- ✓ Kasser, T., & Ryan, R. M. (1996). Further examining the American dream: Differential correlates of intrinsic and extrinsic goals. *Personality and Social Psychology Bulletin, 22*(3), 280–287. https://doi.org/10.1177/0146167296223006
- ✓ Sheldon, K. M., & Elliot, A. J. (1999). Goal striving, need satisfaction, and longitudinal well-being: The self-concordance model. *Journal of Personality and Social Psychology, 76*(3), 482–497. https://doi.org/10.1037/0022-3514.76.3.482
- ◐ Elliot, A. J., & Thrash, T. M. (2002). Approach–avoidance motivation in personality: Approach and avoidance temperaments and goals. *Journal of Personality and Social Psychology, 82*(5), 804–818. https://www.personality-project.org/revelle/syllabi/classreadings/psp825804.pdf

### Werte
- ○ Schwartz, S. H. (1992). Universals in the content and structure of values: Theoretical advances and empirical tests in 20 countries. *Advances in Experimental Social Psychology, 25*, 1–65. https://doi.org/10.1016/S0065-2601(08)60281-6
- ✓ Schwartz, S. H., Cieciuch, J., Vecchione, M., et al. (2012). Refining the theory of basic individual values. *Journal of Personality and Social Psychology, 103*(4), 663–688. https://doi.org/10.1037/a0029393

### Selbstreflexion und Erleben
- ◐ Trapnell, P. D., & Campbell, J. D. (1999). Private self-consciousness and the five-factor model of personality: Distinguishing rumination from reflection. *Journal of Personality and Social Psychology, 76*(2), 284–304. (DOI nicht bestätigt; erwartet: https://doi.org/10.1037/0022-3514.76.2.284)
- ✓ Watkins, E. R. (2008). Constructive and unconstructive repetitive thought. *Psychological Bulletin, 134*(2), 163–206. https://doi.org/10.1037/0033-2909.134.2.163
- ✓ Nolen-Hoeksema, S., Wisco, B. E., & Lyubomirsky, S. (2008). Rethinking rumination. *Perspectives on Psychological Science, 3*(5), 400–424. https://doi.org/10.1111/j.1745-6924.2008.00088.x
- ✓ Grant, A. M., Franklin, J., & Langford, P. (2002). The Self-Reflection and Insight Scale: A new measure of private self-consciousness. *Social Behavior and Personality, 30*(8), 821–836. https://doi.org/10.2224/sbp.2002.30.8.821
- ◐ Harrington, R., & Loffredo, D. A. (2011). Insight, rumination, and self-reflection as predictors of well-being. *The Journal of Psychology, 145*(1), 39–57. https://doi.org/10.1080/00223980.2010.528072 (Autoren und Seiten aus Fachkenntnis)
- ✓ Kross, E., & Ayduk, O. (2011). Making meaning out of negative experiences by self-distancing. *Current Directions in Psychological Science, 20*(3), 187–191. https://doi.org/10.1177/0963721411408883
- ✓ Kashdan, T. B., Barrett, L. F., & McKnight, P. E. (2015). Unpacking emotion differentiation: Transforming unpleasant experience by perceiving distinctions in negativity. *Current Directions in Psychological Science, 24*(1), 10–16. https://doi.org/10.1177/0963721414550708
- ○ Lieberman, M. D., Eisenberger, N. I., Crockett, M. J., et al. (2007). Putting feelings into words: Affect labeling disrupts amygdala activity in response to affective stimuli. *Psychological Science, 18*(5), 421–428. https://doi.org/10.1111/j.1467-9280.2007.01916.x

### Ressourcen und Selbstwirksamkeit
- ○ Bandura, A. (1977). Self-efficacy: Toward a unifying theory of behavioral change. *Psychological Review, 84*(2), 191–215. https://doi.org/10.1037/0033-295X.84.2.191
- ○ Hobfoll, S. E. (1989). Conservation of resources: A new attempt at conceptualizing stress. *American Psychologist, 44*(3), 513–524. https://doi.org/10.1037/0003-066X.44.3.513
- ✓ Schutte, N. S., & Malouff, J. M. (2019). The impact of signature character strengths interventions: A meta-analysis. *Journal of Happiness Studies, 20*(4), 1179–1196. https://doi.org/10.1007/s10902-018-9990-2

### Spannungen und Zusammenhänge
- ✓ Emmons, R. A., & King, L. A. (1988). Conflict among personal strivings: Immediate and long-term implications for psychological and physical well-being. *Journal of Personality and Social Psychology, 54*(6), 1040–1048. https://doi.org/10.1037/0022-3514.54.6.1040
- ✓ Kelly, R. E., Mansell, W., & Wood, A. M. (2015). Goal conflict and well-being: A review and hierarchical model of goal conflict, ambivalence, self-discrepancy and self-concordance. *Personality and Individual Differences, 85*, 212–229. https://doi.org/10.1016/j.paid.2015.05.011
- ○ Higgins, E. T. (1987). Self-discrepancy: A theory relating self and affect. *Psychological Review, 94*(3), 319–340. https://doi.org/10.1037/0033-295X.94.3.319
- ✓ Edwards, J. R., & Rothbard, N. P. (2000). Mechanisms linking work and family: Clarifying the relationship between work and family constructs. *Academy of Management Review, 25*(1), 178–199. https://doi.org/10.2307/259269 (Titelvariante in Quellen uneinheitlich)

### Ziele, Handeln, Zukunft
- ✓ Gollwitzer, P. M., & Sheeran, P. (2006). Implementation intentions and goal achievement: A meta-analysis of effects and processes. *Advances in Experimental Social Psychology, 38*, 69–119. https://doi.org/10.1016/S0065-2601(06)38002-1
- ✓ Wang, G., Wang, Y., & Gai, X. (2021). A meta-analysis of the effects of mental contrasting with implementation intentions on goal attainment. *Frontiers in Psychology, 12*, 565202. https://doi.org/10.3389/fpsyg.2021.565202
- ◐ Wilson, T. D., & Gilbert, D. T. (2005). Affective forecasting: Knowing what to want. *Current Directions in Psychological Science, 14*(3), 131–134. https://sites.lifesci.ucla.edu/psych-sanlab/wp-content/uploads/sites/31/2016/03/Wilson-Gilbert-2005-CDPsychSci.pdf
- ○ Markus, H., & Nurius, P. (1986). Possible selves. *American Psychologist, 41*(9), 954–969. https://doi.org/10.1037/0003-066X.41.9.954
- ✓ Carrillo, A., Rubio-Aparicio, M., Molinari, G., Enrique, Á., Sánchez-Meca, J., & Baños, R. M. (2019). Effects of the Best Possible Self intervention: A systematic review and meta-analysis. *PLoS ONE, 14*(9), e0222386. https://doi.org/10.1371/journal.pone.0222386
- ✓ Savickas, M. L., Nota, L., Rossier, J., et al. (2009). Life designing: A paradigm for career construction in the 21st century. *Journal of Vocational Behavior, 75*(3), 239–250. https://doi.org/10.1016/j.jvb.2009.04.004

### Positive Psychologie und Sinn
- ✓ Bolier, L., Haverman, M., Westerhof, G. J., Riper, H., Smit, F., & Bohlmeijer, E. (2013). Positive psychology interventions: A meta-analysis of randomized controlled studies. *BMC Public Health, 13*, 119. https://doi.org/10.1186/1471-2458-13-119
- ✓ White, C. A., Uttl, B., & Holder, M. D. (2019). Meta-analyses of positive psychology interventions: The effects are much smaller than previously reported. *PLoS ONE, 14*(5), e0216588. https://doi.org/10.1371/journal.pone.0216588
- ◐ Carr, A., Cullen, K., Keeney, C., et al. (2021). Effectiveness of positive psychology interventions: A systematic review and meta-analysis. *The Journal of Positive Psychology, 16*(6), 749–769. (DOI nicht bestätigt)
- ✓ Martela, F., & Steger, M. F. (2016). The three meanings of meaning in life: Distinguishing coherence, purpose, and significance. *The Journal of Positive Psychology, 11*(5), 531–545. https://doi.org/10.1080/17439760.2015.1137623

### Methodische Risiken
- ✓ Schwarz, N. (1999). Self-reports: How the questions shape the answers. *American Psychologist, 54*(2), 93–105. https://doi.org/10.1037/0003-066X.54.2.93
- ○ Forer, B. R. (1949). The fallacy of personal validation: A classroom demonstration of gullibility. *Journal of Abnormal and Social Psychology, 44*(1), 118–123. https://doi.org/10.1037/h0059240

---

## 11. Nicht Teil der wissenschaftlichen Grundlage

Festlegung 2026-11-22:

| Element | Status |
|---|---|
| **Limbic® Map** (kommerzielles Neuromarketing-Modell) | Wird **nicht** als wissenschaftliche Grundlage, Klassifikationsmodell oder Instrument der Nutzerprofilierung verwendet. Motivation wird über die in 2.3 und 2.5 beschriebene Forschung betrachtet. |
| **„ZDE“ / „Zweck der Existenz“** (Ratgeberliteratur) | **Ausschließlich interne historische Inspiration** für die frühere Ebene „Was möchte ich bewirken?“. Keine wissenschaftliche Theorie, kein Produktbegriff, nicht im UI. Sinn wird über Martela & Steger (2.10) und den Bereich „Sinn & innere Ausrichtung“ betrachtet. |
| **„Neuromarketing“** als Gestaltungsbegriff | Ersetzt durch **ethische Designprinzipien** (`MASTER_SPEC.md` §67): Autonomie, Transparenz, Freiwilligkeit, Selbstbestimmung, Verzicht auf manipulative Verhaltenssteuerung. |

---

*Dieses Dokument wird fortgeschrieben, wenn Inhalte ausgearbeitet, Annahmen geprüft oder neue Forschungsbereiche aufgenommen werden. Änderungen an Methodik-Grundsätzen erfordern die Freigabe des Product Owners (vgl. `CLAUDE.md` §3).*
