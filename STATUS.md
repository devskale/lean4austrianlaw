# Arbeitsstand vom 21. Dezember 2026

Meilenstein 1 "Schwellenwerte und Bereiche nach §§ 12 bis 16 BVergG 2018" ist umgesetzt: Die Quellen sind archiviert und inventarisiert, die Aussagen sind an das Gesetzestext gebunden, die Rechtsfolgen sind bewiesen, und ein Gesamtlauf prüft alles offline.

## Quellen

Neun Vorschriften aus dem RIS (Bundesrecht konsolidiert, OGD-RIS API v2.6), Fassung vom 10.12.2026 mit Fassungsverlauf, 3.641 XML-Dokumente: ABGB (1.380 Dokumente in der Fassung), BVergG 2018 (400), BVergGKonz 2018 (134), BVergGVS 2012 (166) und die fünf Schwellenwert-Kundmachungen BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026 und 215/2026 (17 Dokumente). `python3 scripts/fetch_sources.py verify` prüft Prüfsummen, Sammelhash, Zeitgrenzen und Dokumentköpfe.

Seit 21.12.2026 dazu das MRG (94) und sechs Bauordnungen aus dem Landesrecht: Wien (196), Niederösterreich (88), Oberösterreich (71), Steiermark (147), Tirol (83), Kärnten (61). Am Abend desselben Tages, nach Ankündigung beim RIS, die übrigen drei Länder: Salzburg mit Baupolizeigesetz (40) und Bautechnikgesetz (67), Vorarlberg (79), Burgenland (47); zusammen 20 Vorschriften und 6.722 XML-Dokumente.

Am 23.12.2026 dazu das SFBG (16 Dokumente in der Fassung, 22 im Verlauf); zusammen 21 Vorschriften und 6.744 XML-Dokumente. Das Vergaberecht liegt seither auch als JSON und Markdown in `reports/gesetze/` (`scripts/export_texts.py`).

## Inventare

`bash scripts/check_normsets.sh` prüft jedes Gesetz in Lean: eindeutige Dokument- und Paragraphenschlüssel, aufsteigende Nummerierung, lückenlose Stammnummern (ABGB 1 bis 1503 mit 313 außer Kraft getretenen Nummern aus dem Verlauf; BVergG 2018 1 bis 382 ohne §§ 94 und 182), konsistente Status und Prüfsummenformate. Der Prüfer ist an einer Beispieldatei mit abgelehnten Gegenproben getestet.

## Aussagen und Regelbindung

196 Aussagen sind im Manifest verzeichnet, jede mit Dokument, Dateiprüfsumme, Fundstelle und Quellausschnitt: 55 zu §§ 12–16 BVergG 2018 (39 an Regeln gebunden), 22 zu den Schwellenwert-Kundmachungen für § 12 (16 an Regeln gebunden), 11 zu §§ 29 und 49k MRG (10 an Regeln gebunden), 46 zu Eignungsnachweisen (§§ 46, 47, 79–82, 376 BVergG 2018; 39 an Regeln gebunden), 13 zur Signatur und zum Ausscheiden (§§ 48, 80, 126, 127, 138, 141, 165 BVergG 2018; 12 an Regeln gebunden), 11 zu Streitfragen der Eignung (§§ 20, 78, 80, 87, 109 BVergG 2018; alle an Regeln gebunden), 14 zu Angemessenheit und Leistungsfähigkeit (§§ 2, 85, 86, Anhänge X und XI BVergG 2018; alle an Regeln gebunden), 7 zu angebotenen Produkten (§§ 106, 125, 135 BVergG 2018; alle an Regeln gebunden) und 17 zu Stillhaltefrist, Zuschlag und Antragsfristen (§§ 67, 143, 144, 333, 343, 344, 354 BVergG 2018; alle an Regeln gebunden). Jeder Eintrag der Schwellenwert-Tabelle nennt drei Quellen: Fußnote, Betrag und Anwendungstag der Kundmachung. Regel-, Theorem- und Fallbezug stammen aus dem JSON-Bericht der Auswertung. Gegenproben: Ein geänderter Betrag im Bericht, ein geänderter Quellausschnitt und eine ausgetragene Regelbindung werden abgelehnt.

## Nachweise

`bash scripts/verify.sh` baut, prüft die Axiomabhängigkeiten von 422 Theoremen (384 davon im Regelkatalog; nur `propext`, `Quot.sound`, `Classical.choice`), prüft Quellen und Quellenbindung, rechnet Tabelle, Fälle und Lose in einer zweiten Umsetzung nach (`scripts/gegenprobe.py`), vergleicht die beiden Rechner der Website mit Lean (`scripts/check_rechner.js`, `scripts/check_mietrechner.js`, brauchen Node), prüft Kalenderdaten und die nachgerechneten fremden Befunde, führt die Inventare aus, vergleicht die erzeugten Querverweis-Dateien mit dem Archiv und schreibt die Berichte.

36 Fälle: 31 sicher (21 Oberschwellenbereich, 10 Unterschwellenbereich), 5 offen (zweimal ungeklärte, einmal strittige Auftraggeberkategorie, einmal Intervall, einmal ungeklärte Einstufung nach Anhang XVI). Ein Fall oder Losfall mit einem Stichtag, den es im Kalender nicht gibt oder der vor dem 21.8.2018 liegt, oder mit einem Intervall, dessen Untergrenze über der Obergrenze liegt, bleibt offen und nennt den Mangel (`assess_certain_wellFormed`, `lotFinding_wellFormed`). Jeder Fall nennt die Fußnote, auf der sein Schwellenwert am Stichtag beruht; jeder der zwölf Kundmachungseinträge hat mindestens einen Fall am Stichtag seiner Kundmachung. 10 Losfälle mit 33 Losen: 31 sicher, 2 offen (Gesamtwert zwischen den beiden Schwellenwerten bei ungeklärter Kategorie).

## Befunde

- Die Kundmachung BGBl. II Nr. 215/2026 führt im RIS nur § 3. Die Inventarprüfung lehnt sie erwartungsgemäß ab (Bericht `reports/inventar-kschw2026b.md`).
- Im ABGB verweisen § 870 auf den 1938 aufgehobenen § 55, § 904 auf den aufgehobenen § 704 und § 953 auf den aufgehobenen § 952. Das ist bewiesen: Von 502 inneren Verweisen des ABGB lösen sich alle auf bis auf diese drei; im BVergG 2018 (729), im BVergGKonz 2018 (206) und im BVergGVS 2012 (315) löst sich jeder auf. Das Skript sammelt und ordnet die Verweise (1.752 innerliche, dazu 635 äußere, 58 zeitlich bestimmte und 504 in Änderungsanweisungen, gelesen); Lean prüft an einem Suchbaum über die Schlüsselzahlen, dass er sortiert ist, genau die geltenden Stellen trägt und jeder innere Verweis sein Ziel findet oder in der bewiesenen Liste ohne Ziel steht.
- Auf Absatz- und Ziffernebene haben 17 von 2.839 inneren Verweisen kein geltendes Ziel (im MRG keiner von 394); sieben Befunde daraus sind als mutmaßliche Fehler geführt, einer als Beobachtung.
  - Durch die Novelle BGBl. I Nr. 8/2026 ins Leere gefallen: BVergG 2018 §§ 64 Abs. 4, 131 Abs. 3 und 143 Abs. 2 Z 2 (→ § 44 Abs. 2 Z 2), § 151 Abs. 8 (→ § 64 Abs. 6), § 312 Abs. 8 (→ § 234 Abs. 6), § 380 Abs. 1 Z 7 (→ § 340 Abs. 1 Z 2); BVergGVS 2012 § 30 Abs. 2 (→ Abs. 9).
  - Ziel gab es nie: BVergGVS 2012 § 112 Abs. 4 (→ § 30 Abs. 4 Z 1, vermutlich § 130 gemeint; Absatz 2026 angefügt) und § 95 Abs. 3 (→ § 31 Abs. 1 Z 3 und 4, § 25 Abs. 1).
  - Nur der Absatz falsch bezeichnet: BVergGVS 2012 § 3 Z 45, § 25 Z 6, § 57 Abs. 2.
  - Für vor der Novelle eingeleitete Verfahren gilt die frühere Rechtslage weiter. Ob die Stellen Fehler sind, entscheidet die fachjuristische Prüfung.

- MRG und zehn Baugesetze: 2.766 innere Verweise auf Paragraphen, drei ohne Ziel. MRG § 59 weist den Ländern den seit 2000 aufgehobenen § 29a zu (mutmaßlicher Fehler). MRG § 37 nennt den ebenfalls aufgehobenen § 44, K-BO 1996 § 7 Abs. 3 einen § 7b, den es dort nie gab; vermutlich ist das K-ROG 2021 gemeint (beides Beobachtungen). In Salzburg, Vorarlberg und im Burgenland löst sich jeder auf. Aus dem Baurecht ist keine Regel codiert.
- Berichtigt am 21.12.2026: Bis dahin zählte der Verweissammler in Gesetzen, deren Text mit der eigenen Paragraphenzahl beginnt ("§ 1. Der Inbegriff …"), diese Zahl als inneren Verweis mit. Statt 6.365 sind es in den elf früheren Gesetzen 4.143 innere Verweise (ABGB 502 statt 1.820). Die Verweise ohne Ziel und die Befunde bleiben gleich; die Ebene der Absätze und Ziffern war nicht betroffen.
- Mindestbefristung nach § 29 MRG mit Übergangsrecht (§ 49k Abs. 4): 11 Aussagen, 17 Fälle (12 sicher, 5 offen), 14 Sätze, Gegenprobe in Python. Offene Lesarten L14 bis L16 im Review-Bogen; die wichtigste: ob ein alter Vertrag, der ab 2026 stillschweigend weiterläuft, sich um fünf oder drei Jahre erneuert.
- Datum von Eignungsnachweisen (§§ 79, 81, 82 BVergG 2018), seit 22.12.2026: 20 Fälle (12 sicher, 8 offen), Regeltabelle in `reports/nachweisregeln.json`. Für Nachweise der Bieter nennt das Gesetz kein Höchstalter. Offen sind L17 bis L20 im Review-Bogen; die wichtigste: ob ein nach dem maßgeblichen Tag ausgestellter Nachweis genügt, wenn er diesen Tag inhaltlich belegt. Dazu widersprechen sich zwei gelesene Entscheidungen.
- Signatur und Unterschrift (§§ 48, 126, 127, 165 BVergG 2018), seit 22.12.2026: 20 Fälle (13 sicher, 7 offen), Regeltabelle in `reports/signaturregeln.json`. Offen ist vor allem L21: ob eine fehlende Signatur nachgeholt werden kann, wenn das Angebot den Bieter bindet.
- Stillhaltefrist, Zuschlag und Antragsfristen (§§ 143, 144, 343, 344, 354 BVergG 2018), seit 30.12.2026: 28 Fälle (22 sicher, 6 offen), Regeltabelle in `reports/fristregeln.json`. Sieben Fälle stammen aus Entscheidungen des Bundesverwaltungsgerichts und stimmen überein. Bewiesen ist: Endet die Stillhaltefrist nach der Verordnung 1182/71 und nicht nach dem AVG, kann ein Zuschlag um Karfreitag oder den 24. Dezember wirksam sein, während ein Nachprüfungsantrag noch rechtzeitig wäre (`award_while_review_open`). Offen sind L40 bis L42 im Review-Bogen. Eigene Tatsachen nimmt `--fristpruefung` an; die Antwort nennt letzten Tag, sicheren Tag und das Ergebnis je Lesart.
- Strittige Punkte der Eignungsprüfung (§§ 2, 20, 78, 80, 85, 86, 87, 106, 109, 125, 127, 135, 138, 141, Anhänge X und XI BVergG 2018), seit 22.12.2026: 196 Fälle (149 sicher, 47 offen), Regeltabelle in `reports/eignungsregeln.json`. Bewiesen ist unter anderem: In vor dem 1.3.2026 eingeleiteten Verfahren ist ein nach der Angebotsöffnung ausgestellter Nachweis nie sicher verwendbar. Offen sind L23 bis L39 im Review-Bogen.

## Nicht Bestandteil

Auftragsart, Stichtag und geschätzter Wert sind Prämissen; Auftraggeberkategorie und Anhang-XVI-Einstufung können ungeklärt oder strittig geführt werden; ebenso, dass ein öffentlicher Auftraggeber nach dem 2. Teil vergibt (keine Sektorenauftraggeber nach § 185, keine Konzession, kein Auftrag nach dem BVergGVS 2012, keine Ausnahme vom Gesetz). Wettbewerbe, die Landesverteidigungseinschränkung, die Wahl des Verfahrens und das Übergangsrecht der Novellen sind nicht modelliert. Die Kundmachungen zu den Schwellenwerten sind nicht im Bundesgesetzblatt archiviert.

## Arbeitsausblick

Die Reihenfolge folgt dem Abgleich mit der etablierten Praxis ([Methodik, Abschnitt 9a](docs/methodik.md)) und dem Vergleich mit den beobachteten Projekten ([Lean-Nachweise](docs/lean-nachweise.md)). Zuerst kommt, was die Aussagekraft des Vorhandenen erhöht, dann der Ausbau.

### Erledigt

1. Erledigt am 11.12.2026: Die CI führt den Gesamtlauf aus und liefert die Website nur aus, wenn er durchläuft.
2. Erledigt am 11.12.2026: Die zweite Lesart der 20-%-Grenze ist als `lotRangeStrict` codiert. `lot_readings_differ` zeigt den Grenzfall, an dem die Lesarten abweichen; `lotRange_unter_of_strict` zeigt, dass sie nur in eine Richtung abweichen können.
3. Erledigt am 11.12.2026: `assess_certain_ober_iff` und `assess_certain_unter_iff` verbinden "sicher" und "eindeutig" in beide Richtungen.
4. Erledigt am 11.12.2026: Der Wortlaut jeder modellierten Aussage steht als Kommentar neben ihrer Lean-Definition; `scripts/check_wortlaut.py` prüft die 55 Zitate im Gesamtlauf gegen das Manifest.
5. Erledigt am 11.12.2026: Die Befunde stehen unter `findings` in `reports/demo.json`, mit Grundlage und, wenn bewiesen, den Sätzen; der Gesamtlauf prüft, dass diese im Axiomaudit stehen.
6. Erledigt am 11.12.2026: [Review-Bogen](docs/review-bogen.md) mit 13 Lesarten und Annahmen, jeweils mit Wortlaut, anderer Lesart, Auswirkung und Frage. Die Durchsicht selbst steht aus.
7. Erledigt am 11.12.2026: Gegenprobe. In Lean steht eine zweite Schwellenwert-Funktion, die nur auf das Jahr des Stichtags sieht; `central_eq_byYear`, `other_eq_byYear` und `works_eq_byYear` zeigen die Übereinstimmung für jeden gültigen Tag. `scripts/gegenprobe.py` liest die Beträge aus dem Manifest und rechnet 16 Tabellenzeilen, 36 Fälle und 33 Lose unabhängig von Lean nach. Beide Fassungen stammen von derselben Hand; einen gemeinsamen Lesefehler findet die Gegenprobe nicht.
8. Erledigt am 11.12.2026: `Wortlaut.lean` führt den Wortlaut der Fußnoten, der Kundmachungen und der Ziffern des § 12 Abs. 1 als Zeichenketten und liest Stichtag und Betrag daraus. `kundmachungen_from_footnotes`, `kundmachungen_from_notices` und `statutory_from_text` zeigen, dass die Tabelle den gelesenen Zeilen gleicht. Die Zuordnung einer Fußnote zu ihrer Ziffer bleibt Lesart.

Aus der Beobachtung vom 15.12.2026 ([Notizen](NOTES.md), "Recht in Lean 4: die Welle vom Dezember 2026"):

16. Erledigt am 15.12.2026: Der Code steht unter Apache-2.0 (`LICENSE`); `NOTICE` nennt die RIS-Daten (CC BY 4.0 laut data.gv.at; § 7 UrhG) und die aus lean4germanlaw übernommenen Teile, für die mangels Lizenz dort keine erteilt werden kann. `formalisation.json` liegt im Wurzelverzeichnis und wird aus dem Manifest erzeugt. Ein Antrag auf Aufnahme in `awesome-formal-law` war nicht nötig: Das Projekt ist dort eingetragen.
17. Erledigt am 15.12.2026: `results/faults.csv`, `results/faults.jsonl` und `results/summary.json` entstehen aus `reports/demo.json` (`scripts/write_results.py`); jedes Zitat wird im RIS-Dokument gesucht. Zwei Befunde sind mutmaßliche Fehler (`fault`: ABGB §§ 870 und 904), vier bloße Beobachtungen. Der Befund zur 20-%-Grenze ist von "bewiesen" auf "gelesen" zurückgestuft: Bewiesen ist, dass die Lesarten abweichen, nicht, dass der Text beide zulässt. Die vom Entwurf verlangte zweite Lesung steht aus.
18. Erledigt am 15.12.2026: `scripts/check_dates.py` prüft 501 Nennungen in den geltenden Fassungen und 2.970 im Fassungsverlauf aller neun Vorschriften; kein unmöglicher Tag. Die 177 verschiedenen geltenden Daten prüft Lean (`citedDates_calendar`). Andere Schreibweisen als "31. Dezember 2026", "31. Dezember" und "31.12.2026" findet das Skript nicht.
19. Erledigt am 15.12.2026: Sechs Verweisstellen aus fünf Befundseiten von `austrian-law-lean` sind am eigenen RIS-Abruf vom 15.12.2026 nachgerechnet und bestätigt (`scripts/fremdbefunde.py`, `reports/fremdbefunde.json`): AußStrG § 131c Abs. 1, EPG § 5 Abs. 2 und § 19 Abs. 2 Z 4, TEG § 21 Abs. 2 und § 23 Abs. 2, ArbVG § 237 Abs. 6. Berichtigt: Seine 27 Befundseiten (Stand `88aa046`) und unsere Befunde überschneiden sich nicht, wohl aber sein Gesamtlauf über 615 Gesetze vom 13.12.2026 (`reviews/2026-12-13-verweise-gesamtlauf.md`): Er verzeichnet die drei Verweise auf § 44 Abs. 2 Z 2 BVergG 2018 (§ 64 Abs. 4, § 131 Abs. 3, § 143 Abs. 2 Z 2) vor uns. Unter seinen neuen Befunden nicht genannt sind § 151 Abs. 8, § 312 Abs. 8 und § 380 Abs. 1 Z 7 BVergG 2018; das BVergGVS 2012 kommt in dem Bericht nicht vor. Die sechs nachgerechneten Stellen hätte unsere Prüfung auf Paragraphenebene nicht gefunden; die Prüfung aus Nummer 24 findet die fünf mit fehlendem Ziel.

24. Erledigt am 15.12.2026: `scripts/fine_references.py` prüft 2.445 innere Verweise auf Absätze, Ziffern und Buchstaben (ABGB 212, BVergG 2018 1.356, BVergGKonz 2018 476, BVergGVS 2012 401); 17 finden kein geltendes Ziel, Lean prüft die Liste (`dangling_exact`). Offen bleiben Verweise auf Sätze, sublit. und Anhänge, Schlussbestimmungen und Ziele mit geändertem Inhalt.
26. Erledigt am 15.12.2026: Schwellenwert-Rechner auf der Startseite (`scripts/rechner.js`). Lean gibt die Schwellenwerte je Zeitraum und Auftragslage aus; `candidates_constant` zeigt, dass es nur auf den Zeitraum ankommt, `labelled_amounts`, dass die Zuordnung zu den Ziffern keinen Betrag ändert. Der Vergleich im Browser ist nicht bewiesen, sondern an 6.468 Prüffällen mit `assess` abgeglichen. Die Startseite ist auf Rechner, Befunde, Daten und Umfang gekürzt; alles Übrige steht auf `belege.html`.
27. Erledigt am 15.12.2026: Fassungsverlauf zu 55 Bundes-Zeilen aus dem Gesamtlauf von `austrian-law-lean` (Abschnitt 3.1, Issue #1013 dort; ohne IESG und BVergG) am RIS abgefragt. 41 Ziele sind später weggefallen: 33 bestanden, als die Verweisworte in den Text kamen, 2 waren da schon außer Kraft (TabStG 2022 § 31, TNRSG § 10), bei 6 beginnt der Fassungsverlauf des Ziels zu spät. Von den übrigen 14 Zeilen, einzeln am Wortlaut gelesen, sind 4 keine toten Verweise (StVG § 106, KDV § 20, InvFG 2011 § 190, ErdgasAbgG § 6), 9 finden in keiner RIS-Fassung ein Ziel, 1 ist nicht entscheidbar. Gelesen hat ein KI-Agent, noch kein Mensch; die Abfrage liegt nicht als Skript im Repository. Dort noch nicht gemeldet.

### Als Nächstes (klein)

28. Erledigt am 21.12.2026: Baurecht vervollständigt (Salzburg, Vorarlberg, Burgenland), nach Ankündigung bei ris.it@bka.gv.at abgerufen. Offen: Verweise zwischen Baugesetz und Raumordnungsgesetz; Bgld. BauG § 33 nennt noch das Raumplanungsgesetz von 1969, § 2 schon das Bgld. RPG 2019.
29. Mietrecht ergänzen: Richtwertgesetz und Mieten-Wertsicherungsgesetz (seit 1.1.2026). Danach die Wertsicherung als Regel. Die Mindestbefristung (§ 29) ist seit 21.12.2026 codiert, mit Rechner auf der Startseite (`scripts/mietrechner.js`, an 6.336 Prüffällen mit `assessLease` abgeglichen; `assessLease_period` zeigt, dass es nur auf den Zeitraum ankommt).
30. Absatz- und Ziffernebene für die Bauordnungen: Gliederungen wie "Punkt C lit. d" und "lit. a Z 1" lesen.

25. Lizenz der übernommenen Teile klären: den Autor von lean4germanlaw um eine Lizenz bitten oder die in `NOTICE` genannten Teile neu schreiben. Stand 16.12.2026: Im Issue #176 dort spricht sich der Autor für MIT aus; eine Lizenzdatei gibt es noch nicht.

### Danach (mittel)

9. Auftragsart als ungeklärte oder strittige Tatsache zulassen; Sektorenauftraggeber (§ 185) und Konzessionen als eigene Regime.
10. Website: englische Kurzfassung; Lose und Schätzung im Rechner.
11. Gerüstwerkzeug, Satzkatalog und Arbeitsanleitung für weitere Paragraphen.
20. Blinde zweite Lesung mit Quote (ergänzt Nummer 12): Die Landkarte zeigt die Form. Rumänien: jede Lesart wird zweimal gelesen, die zweite ohne Kenntnis der ersten; 85 % Übereinstimmung, Abweichungen werden protokolliert. Bosnien und Herzegowina: Ein Widerspruch zählt erst, wenn eine zweite, unabhängige Codierung ihn ebenfalls beweist. Auf den Review-Bogen anwenden, solange die zweite Person fehlt, in getrennten Läufen.
21. Gemeinsamer Kern prüfen: `CarterCole/lean-law-core` führt `Verdict` (ja, nein, offen; Belnap), `Reading` (offene Begriffe mit benannten Lesarten), `Fault` und `Default`. Klären, ob sich `Evidence`, `Finding` und die Lesarten darauf abbilden lassen, ohne die Bindung ans Archiv und den Axiomaudit aufzuweichen; dazu Reifegrad und Lizenz.
22. Eigene Treue messen: Nach Bommaritos Vergleich an Title 3 (kompilierte Regeln 68 %, direktes Lesen durch ein Sprachmodell 93 %) die 36 Fälle als Benchmark mit Lösungsschlüssel herausgeben und beide Wege dagegen laufen lassen. Die Zahl sagt etwas über die Codierung, nicht über den Beweis.

### Größer

12. Juristische Durchsicht der Lesarten durch eine zweite Person, mit Protokoll. Das ist die schwächste Stelle des Projekts und lässt sich nicht durch Technik ersetzen.
13. VKG 2018 und das Verhältnis der Novelle BGBl. I Nr. 8/2026 zur Vergabeverordnung 2018 klären und archivieren.
14. Weitere vergaberechtliche Komplexe: Ausschlussgründe (§§ 78–80), Fristen (§§ 67 ff.), Zuschlag (§§ 142 ff.), Nachprüfungsverfahren (§§ 327 ff.).
15. Rechtsprechung aus der RIS-Judikatur (VwGH, BVwG) als Anschlussquellen.
23. Law-as-Code-Bericht der Bundesregierung verfolgen (Entschließung des Nationalrates vom 15.10.2026): welche Rechtsmaterien er für geeignet hält und ob das Vergaberecht mit Beträgen und Stichtagen darunter ist. Erscheint er, dieses Projekt an seinen Kriterien abgleichen.
