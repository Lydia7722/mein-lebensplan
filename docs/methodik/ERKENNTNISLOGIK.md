# Erkenntnislogik des Lebenskompasses

**Stand:** 2026-11-22 · **Version:** v0.2 (angepasst an `NUTZERFUEHRUNG.md` v0.2) · **Status:** inhaltlich freigegeben (2026-11-22); offene Punkte siehe §12 und `NUTZERFUEHRUNG.md` §19. Festlegungen **[F]**, Vorschläge **[V]**, vorläufige Produktannahmen **[A]**, offene Punkte **[O]**, fachlich zu prüfen **[FP]**.
**Grundlagen:** `MASTER_SPEC.md` §6.3 und §29 [F]; TXT §14 (Erkenntnisarten, Formulierungsregeln, Nutzerkontrolle); `PSYCHOLOGICAL_FOUNDATION.md` §2.6 (Reflexion ≠ Einsicht), §2.11 (Barnum-Effekt, Fragen formen Antworten), §3.5.
**Zusammenspiel:** Die Nutzerführung entscheidet, *wann* eine Erkenntnis angeboten wird: nur an Wegpunkten, als Baustein R6 (`NUTZERFUEHRUNG.md` §9, §10). Dieses Dokument regelt, *ob* ein Kandidat reif ist und *wie* er formuliert und behandelt wird. Offene Punkte: zentrale Liste in `NUTZERFUEHRUNG.md` §19.

---

## 1. Grundsätze [F]

1. Erkenntnisse sind **Hypothesen oder Beobachtungen,** keine objektiven Wahrheiten über eine Person.
2. Sie werden **bestätigt, verändert, ergänzt oder abgelehnt** – vom Nutzer.
3. Ihre **Grundlage ist nachvollziehbar** („Du hast erwähnt …“, TXT 14.2).
4. **Keine** Diagnose, Persönlichkeitsbewertung, Prognose, moralische Bewertung oder automatische Handlungsempfehlung (TXT 14.2).
5. **Situation ≠ Erleben:** Aus einer äußeren Lage wird nie auf das innere Erleben geschlossen (Auftrag 2026-11-22).
6. **Free:** nur ausdrücklich angegebene Informationen verknüpfen; keine Persönlichkeitsmerkmale oder Hintergründe aus wenigen Antworten; als Möglichkeit kennzeichnen; Grundlage zeigen; keine Scheinerkenntnisse; keine komplexen Interpretationen (`MASTER_SPEC.md` §6.3).
7. Eine gute Erkenntnis ist wichtiger als viele (`MASTER_SPEC.md` §6.5).

---

## 2. Begriffe [V]

| Begriff | Bedeutung | Wer erzeugt | Beispiel |
|---|---|---|---|
| **Spiegelung** | Wiedergabe dessen, was der Nutzer gesagt hat, ohne Verknüpfung | Free/Plus | „Du hast *mehr Ruhe* genannt.“ |
| **Muster** | regelbasierte Verknüpfung mehrerer ausdrücklicher Angaben | Free/Plus | „*Ruhe* hast du in drei Bereichen genannt.“ |
| **Hypothese** | inhaltliche Deutung, die über die Verknüpfung hinausgeht | **nur Plus** (KI) | „Möglicherweise geht es dir weniger um … als um …“ |
| **Eigene Erkenntnis** | vom Nutzer selbst formulierte Einsicht | Free/Plus | „Mir ist klar geworden, dass …“ |
| **Erkenntnis (bestätigt)** | Muster, Hypothese oder eigene Erkenntnis, die der Nutzer bestätigt oder verändert hat | – | – |

Spiegelungen sind **keine** Erkenntnisse. Sie dienen dem Gefühl, verstanden zu werden, und der Zusammenfassung (`NUTZERFUEHRUNG.md` §14).

---

## 3. Erkenntnistypen in Free [V]

Alle Typen arbeiten ausschließlich mit **gewählten Optionen und deren Metadaten** (`REFLEXIONSMODELL.md` §6). Freitexte werden in Free **nicht interpretiert.** Sie dürfen wörtlich als Grundlage angezeigt werden („Du hast geschrieben: …“), begründen aber kein Muster vom Typ B–E.

| Typ | Name | Grundlage (Mindestanforderung) | Formulierungsvorlage | Rückfrage |
|---|---|---|---|---|
| **A** | Ressource | eine Option mit `ressource: ja` | „Du hast *{X}* genannt. Möchtest du das zu ‚Was ich mitbringe‘ hinzufügen?“ (TXT 14.2) | ist selbst die Frage |
| **B** | Wiederkehrendes Thema | dieselbe Bedürfnis- oder Wertekategorie in **mindestens zwei Bereichen** oder in **zwei Sitzungen** benannt | „*{Kategorie}* hast du in {n} Bereichen genannt: {Bereich 1}, {Bereich 2}. Möglicherweise ist dir das gerade allgemein wichtig. Passt das?“ | ja |
| **C** | Spannung | **beide Pole** eines Spannungspaars (`REFLEXIONSMODELL.md` §9) vom Nutzer ausdrücklich benannt oder bestätigt, **oder** eine Spannungsoption selbst gewählt. Nie unterstellt [F]. | „Du hast sowohl *{Pol A}* als auch *{Pol B}* genannt. Beides kann wichtig sein. Möchtest du diese Spannung genauer anschauen?“ (TXT 14.2) | ja |
| **D** | Zusammenhang | eine Option mit `querverbindung` **vom Nutzer gewählt** (er hat den Zusammenhang selbst benannt), **oder** ein vom Nutzer angenommenes Verknüpfungsangebot (`NUTZERFUEHRUNG.md` §9.4). Eine Lebenssituation allein begründet keinen Zusammenhang. | „Du hast genannt: {Angabe 1}, {Angabe 2}. Möglicherweise hängen diese Dinge für dich zusammen. Möchtest du festhalten, was dir daran klar geworden ist?“ | ja; Formulierung durch den Nutzer |
| **E** | Richtung | eine Option aus „Wünsche & Richtung“ (außer `beobachten`) | „Eine mögliche Richtung für dich: *{X}*. Möchtest du sie festhalten?“ | ja |
| **F** | Eigene Erkenntnis | Freitext des Nutzers an einem Wegpunkt | Satzanfang „Mir ist klar geworden, dass …“ | – |

### 3.1 Was Free nie tut

- aus **einer einzelnen** Antwort mehr machen als eine Spiegelung,
- eine Verknüpfung behaupten, die der Nutzer nicht selbst gewählt oder bestätigt hat,
- ein Muster über ein **Erleben** bilden, das nicht aus der Perspektive Erleben stammt,
- Aussagen über Persönlichkeit, Ursachen oder Hintergründe treffen („weil“, „eigentlich“, „der wahre Grund“),
- **Wertungen** vergeben („gesund“, „ungesund“, „zu viel“),
- deutende Formulierungen vorschlagen (siehe `NUTZERFUEHRUNG.md` §16.1, Schritt 10),
- Freitext interpretieren oder daraus Kategorien, Bereiche oder Belastung ableiten.

### 3.2 Zusammenführen mehrerer Antworten

Zusammenführen ist erlaubt, wenn:
- die Angaben derselben Kategorie zugeordnet sind (Typ B) oder ein definiertes Paar bilden (Typ C) **oder** der Nutzer den Zusammenhang selbst benannt hat (Typ D),
- keine der Angaben vom Nutzer inzwischen geändert oder gelöscht wurde,
- Angaben aus verschiedenen Zeitpunkten **mit Datum** gezeigt werden („im Oktober“, „heute“).

Zusammenführen ist **nicht** erlaubt, wenn:
- sich Angaben widersprechen (dann Rückfrage, §8),
- eine Angabe als „offen gelassen“ markiert ist,
- Situation und Erleben verknüpft würden, um auf ein Gefühl zu schließen.

### 3.3 Mindestschwellen im Überblick

| Typ | Mindestens |
|---|---|
| Spiegelung | 1 Angabe |
| A, E | 1 ausdrückliche Angabe des passenden Typs |
| B | 2 Angaben derselben Kategorie in verschiedenen Bereichen oder Sitzungen |
| C | 2 Angaben (beide Pole) oder 1 Spannungsoption |
| D | 1 vom Nutzer gewählte Querverbindung oder 1 bestätigter Verknüpfungsvorschlag + mind. 1 weitere Angabe |
| Plus-Hypothese | 2 stützende Angaben (§5) |

### 3.4 Sensible Inhalte [V/FP]

Angaben mit `schutz: sensibel` oder `schutzsignal` (`REFLEXIONSMODELL.md` §6, §8) werden in Free **nicht automatisch** zu Mustern verknüpft. Beispiel: Es gibt kein „*Erschöpfung* hast du in drei Bereichen genannt“, wenn die Angaben psychische Belastung betreffen. Der Nutzer kann solche Zusammenhänge selbst formulieren (Typ F). Ob einzelne sensible Muster nach fachlicher Prüfung doch zulässig sind (z. B. TXT 14.2 „Du hast in mehreren Bereichen von Erschöpfung gesprochen …“), ist offen [O/FP].

---

## 4. Wann eine Erkenntnis angeboten wird [F/A]

Ein Kandidat ist **reif**, wenn die Grundlage nach §3.3 erfüllt ist. Als Option angeboten wird er nur, wenn zusätzlich gilt:

| Bedingung | Begründung |
|---|---|
| ein **Wegpunkt** ist erreicht (`NUTZERFUEHRUNG.md` §9.1) | keine Unterbrechung laufender Reflexion |
| **kein Schutzmodus;** bei Belastungsstufe **B3** keine Muster (Typ B–E) [F] | keine automatischen Deutungen oder Musterbehauptungen unter hoher Belastung |
| der gleiche oder ein inhaltsgleicher Kandidat wurde **nicht abgelehnt** (verworfen); ein *nicht gewählter* Kandidat darf höchstens einmal erneut erscheinen (`NUTZERFUEHRUNG.md` §9.6) | keine Wiederholung |
| pro Sitzung wird höchstens **ein neuer Musterkandidat** (Typ B–E) von sich aus angeboten [A]; seine einmalige Wiederholung nach „nicht gewählt“ zählt nicht als neuer Kandidat | eine gute statt vieler; weitere nur auf Wunsch („Weitere Zusammenhänge anzeigen“) |

Typ A (Ressource) und Typ F (eigene Erkenntnis) sind keine Musterbehauptungen und fallen nicht unter die Begrenzung.

Bei mehreren reifen Kandidaten hat der Vorrang, der sich auf den **aktuellen Faden** bezieht. Danach gilt die Reihenfolge Typ D vor C vor B vor E vor A.

**Gemeinsam mit einer Verknüpfung [F]:** Betrifft ein Typ-D-Kandidat einen Bereich, für den zugleich eine Verknüpfung angeboten werden kann, erscheinen beide als Optionen. Der Nutzer entscheidet die Reihenfolge (`NUTZERFUEHRUNG.md` §9.4).

---

## 5. Erkenntnisse in Plus (KI-Hypothesen) [V]

Plus darf über die Free-Typen hinaus **deutende Hypothesen** anbieten (`MASTER_SPEC.md` §29). Zusätzliche Regeln:

| Regel | Inhalt |
|---|---|
| **Stützung** | mindestens **zwei** stützende Angaben (ausdrückliche Optionen, bestätigte Freitext-Zuordnungen nach `NUTZERFUEHRUNG.md` §15, oder bestätigte Erkenntnisse) |
| **Zeitpunkt** | wie in Free nur an Wegpunkten; nicht bei B3 |
| **Quellen** | jede Hypothese zeigt ihre Grundlage („Du hast im Oktober … und heute … gesagt“) |
| **Unsicherheit** | Formulierungsstufen nach §10; nie „Der wahre Grund ist …“ |
| **Verbotene Inhalte** | Diagnosen, klinische Begriffe, Persönlichkeitstypen, Ursachenbehauptungen über Psyche oder Vergangenheit, Prognosen, Bewertungen (deterministisch geprüft, `ARCHITECTURE.md` §7.5) |
| **Widerspruch** | widersprechen sich Angaben, wird nicht geglättet, sondern gefragt: „Du hast einmal … und einmal … gesagt. Wie passt das für dich zusammen?“ |
| **Gegenhypothese** | wo sinnvoll, wird eine Alternative angeboten („… oder ist es eher …?“), um Suggestion zu vermeiden (`PSYCHOLOGICAL_FOUNDATION.md` §2.11) |
| **Speicherung** | eine Hypothese wird erst nach Bestätigung oder Veränderung zur Memory; unbestätigte Hypothesen werden nicht als Wissen über den Nutzer weiterverwendet (`MASTER_SPEC.md` §28) |
| **Sensible Inhalte** | Hypothesen zu sensiblen Themen nur mit Schutzregeln und nie im Schutzmodus [FP] |

---

## 6. Status und Nutzerkontrolle

### 6.1 Status [F + V]

| Status | Bedeutung | Quelle |
|---|---|---|
| vorgeschlagen | angeboten, noch nicht beantwortet | [F] |
| bestätigt | der Nutzer stimmt zu | [F] |
| verändert | der Nutzer hat präzisiert oder umformuliert (TXT 14.3) | [F] |
| verworfen | der Nutzer lehnt ab; wertvolles Ergebnis, kein Fehler | [F] |
| ~~zurückgestellt~~ | „später erneut prüfen“ (TXT 14.3) | **nicht im aktuellen Umfang [O]** |

**Aktueller Umfang:** die vier Status aus `MASTER_SPEC.md` §6.3 (vorgeschlagen, bestätigt, verändert, verworfen). Der Status „zurückgestellt“ wird für die aktuelle Implementierung **nicht benötigt** und ist **auf eine spätere Ausbaustufe verschoben** (offener Punkt O8, `NUTZERFUEHRUNG.md` §19). Bis dahin gilt: Ein nicht beantwortetes Erkenntnisangebot ist „nicht gewählt“ (§6.3). Der Nutzer kann eine Erkenntnis jederzeit später selbst formulieren (Typ F).

### 6.2 Aktionen (TXT 14.3)

| Aktion | Umsetzung [V] |
|---|---|
| Bestätigen | Status „bestätigt“ |
| Präzisieren / Umformulieren | Status „verändert“; der neue Wortlaut des Nutzers ersetzt den Vorschlag, der Vorschlag bleibt in der Historie |
| Verwerfen | Status „verworfen“; nicht erneut vorgeschlagen (§9) |
| Später erneut prüfen | **nicht im aktuellen Umfang** (siehe §6.1) |
| Kontext hinzufügen | Freitext-Notiz an der Erkenntnis |
| Löschen | vollständig entfernen, inkl. Historie |
| Als privat markieren | **[O]** In Free ist ohnehin alles lokal. Vorschlag für Plus: wird nie an die KI übergeben und nie synchronisiert. |

### 6.3 Unbeantwortete Vorschläge [V]

Ein Erkenntnisangebot, das der Nutzer **nicht wählt** (er wählt eine andere Option oder beendet), wird **nicht** als Erkenntnis gespeichert. Es darf nach `NUTZERFUEHRUNG.md` §9.6 höchstens einmal erneut erscheinen und verfällt danach bzw. am Sitzungsende.

---

## 7. Datierung und Aktualität [V]

- Jede Erkenntnis hat ein **Entstehungsdatum** und ein **Datum der letzten Bestätigung.**
- Eine Erkenntnis beschreibt **den Stand zu diesem Zeitpunkt** (`MASTER_SPEC.md` §11).
- Ab welchem Alter eine Erkenntnis als „Gilt das noch?“ angeboten wird, ist offen [O]. Das geschieht nur im Rückblick oder wenn neue Angaben sie berühren (§9), nie als Erinnerung mit Druck.

---

## 8. Wann eine Rückfrage erforderlich ist [V]

| Situation | Rückfrage |
|---|---|
| widersprüchliche Angaben | „Du hast einmal … und einmal … gesagt. Wie passt das für dich zusammen?“ |
| Angabe älter als die Aktualitätsgrenze [O] | „Gilt das für dich noch?“ |
| Plus: Zuordnung aus Freitext mit inhaltlicher Wirkung | „Ich habe verstanden: … Stimmt das?“ – mehrere Zuordnungen werden **gemeinsam und transparent** in einem Schritt vorgelegt (`NUTZERFUEHRUNG.md` §15) |
| uneindeutige Option (z. B. „Ambivalent“, „Etwas anderes“) | „Magst du kurz sagen, was du damit meinst?“ (optional) |
| sensible Angabe als Grundlage | keine automatische Erkenntnis; höchstens Angebot, selbst zu formulieren |
| Zusammenhang über Bereiche, den der Nutzer nicht selbst benannt hat | immer als Frage (`NUTZERFUEHRUNG.md` §9.4) |

---

## 9. Erneutes Aufgreifen [V]

| Status | Darf erneut aufgegriffen werden … | Nie … |
|---|---|---|
| bestätigt / verändert | im Rückblick (Entwicklung); wenn eine neue Angabe sie stützt oder ihr widerspricht („Das passt zu deiner Erkenntnis von …“ / „Hat sich daran etwas verändert?“); auf Wunsch | als wiederkehrende Erinnerung |
| ~~zurückgestellt~~ | nicht im aktuellen Umfang (§6.1) | – |
| verworfen | **Free:** nicht. **Plus:** nur, wenn mindestens zwei *neue* stützende Angaben hinzukommen, höchstens einmal, mit Hinweis „Du hattest das früher verworfen …“ [V] | ohne neue Grundlage |
| vorgeschlagen, unbeantwortet | nicht (§6.3) | – |

**Integration:** Bestätigte Erkenntnisse fließen in den Lebenskompass (Landkarte, `MASTER_SPEC.md` §61), in Wege und Möglichkeiten (`MOEGLICHKEITEN.md` §3, §7) und in den Rückblick (`MASTER_SPEC.md` §63). Ausgewertete Experimente können Erkenntnisse bestätigen, verändern oder neue anstoßen (`MOEGLICHKEITEN.md` §6).

---

## 10. Unsicherheit kenntlich machen [V]

### 10.1 Sprachliche Stufen

| Stufe | Verwendung | Formulierung |
|---|---|---|
| Spiegelung | eine Angabe | „Du hast … genannt.“ |
| Beobachtung | Muster aus mehreren Angaben (Free/Plus) | „… taucht in mehreren Bereichen auf.“ / „Du hast sowohl … als auch … genannt.“ |
| Möglichkeit | Verknüpfung (Free/Plus) | „Möglicherweise hängt … mit … zusammen.“ |
| Hypothese | Deutung (nur Plus) | „Es könnte sein, dass … Passt das, oder ist es anders?“ |

Nie: „Du bist …“, „Eigentlich …“, „Der wahre Grund …“, „Das zeigt, dass …“, „Typisch für dich …“.

### 10.2 Visuelle Unterscheidung

Vorschläge und bestätigte Erkenntnisse müssen **sichtbar unterscheidbar** sein (TXT §18: „Wie kann man Hypothesen sichtbar von Fakten unterscheiden?“). Die konkrete Gestaltung ist eine UX-Entscheidung [O].

---

## 11. Beispiele (Ergänzung zu TXT 14.2)

| Gut | Warum |
|---|---|
| „*Ruhe* hast du bei Arbeit und bei Wohnen genannt. Möglicherweise ist sie dir gerade allgemein wichtig. Passt das?“ | Typ B, Grundlage sichtbar, als Möglichkeit, Rückfrage |
| „Du hast sowohl *Sicherheit* als auch *Freiheit* genannt. Beides kann wichtig sein. Möchtest du diese Spannung genauer anschauen?“ | Typ C, entlastend, freiwillig |
| „Du hast *Unterstützung durch Freunde* erwähnt. Soll das zu ‚Was ich mitbringe‘?“ | Typ A |

| Nicht zulässig | Warum |
|---|---|
| „Deine Situation ist eng – das stresst dich sicher.“ | Situation → Erleben |
| „Du bist ein sicherheitsorientierter Mensch.“ | Typisierung |
| „Hinter deiner Unzufriedenheit steckt eigentlich …“ (Free) | Deutung in Free, Ursachenbehauptung |
| „Du solltest weniger arbeiten.“ | Handlungsempfehlung ohne Nutzerentscheidung |
| „Du hast in drei Bereichen *psychisch belastet* gewählt.“ (automatisch, Free) | sensibles Muster ohne fachliche Freigabe (§3.4) |

---

## 12. Offene Punkte

Konsolidierte Liste: `NUTZERFUEHRUNG.md` §19. Dieses Dokument betrifft:

| # | Punkt | Art |
|---|---|---|
| 1 | Status „zurückgestellt“: aus dem aktuellen Umfang verschoben; ob er in einer späteren Ausbaustufe eingeführt wird, ist offen (§6.1, O8) | Produktentscheidung (später) |
| 2 | Bedeutung von „als privat markieren“ (§6.2) | Produktentscheidung |
| 3 | Aktualitätsgrenze (§7) | Methodikentscheidung |
| 4 | Ein neuer Musterkandidat pro Sitzung (§4) | vorläufige Produktannahme [A], nach Nutzertests bestätigen |
| 5 | Sensible Muster in Free (§3.4) | fachliche Prüfung |
| 6 | Wiederaufgreifen verworfener Erkenntnisse in Plus (§9) | Produktentscheidung |
| 7 | Visuelle Unterscheidung Vorschlag/Erkenntnis (§10.2) | UX-Entscheidung |
| 8 | Nutzertest: Werden Free-Muster als hilfreich oder banal erlebt? (Annahme A3) | Validierung |

---

## 13. Festlegungen aus dem PO-Auftrag „Nutzertest-APK“ (2026-11-29) [F]

Festgelegt durch den Product Owner am 2026-11-29, umgesetzt am 2026-11-30 (S5). Entscheidung: `DECISIONS.md` ADR-020.

| # | Festlegung [F] | Umsetzung |
|---|---|---|
| U1 | Die eigenen Worte des Nutzers werden wörtlich gespiegelt („Du hast geschrieben: …“), nicht umformuliert. | Erkenntnisablauf und Angebotsansicht zeigen Freitexte unverändert |
| U2 | Jede Sitzung endet mit einer greifbaren Zusammenfassung: Bedürfnisse, Werte, Erkenntnis, nächster kleiner Schritt. Sie ist im Kompass wieder auffindbar. | Abschlussansicht; „Deine letzten Reflexionen“ im Kompass |
| U3 | Die Kompass-Landkarte „Was ich über mich weiß“ zeigt je Bereich Bedürfnisse und Werte, wiederkehrende Themen und festgehaltene Erkenntnisse; jede Angabe ist änderbar. | keine Punktwerte, keine Fortschrittsanzeige |
