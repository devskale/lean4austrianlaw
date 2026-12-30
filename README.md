# AustrianLegalLean

AustrianLegalLean formalisiert österreichisches Recht in Lean 4 und bindet jede Aussage an den im RIS archivierten Gesetzestext. Erster Gegenstand ist das **Vergaberecht 2018**: Schwellenwerte und Bereichsbestimmung nach §§ 12 bis 16 BVergG 2018. Als allgemeines Zivilrecht ist daneben das ABGB archiviert und inventarisiert, seit 21.12.2026 auch das Mietrechtsgesetz und das Baurecht aller neun Länder (zehn Gesetze).

Die Quellen sind öffentlich zugänglich über die OGD-RIS API des Rechtsinformationssystems des Bundes (Bundes- und Landesrecht konsolidiert). Jede Datei ist über SHA-256 im Manifest gebunden, jeder Quellausschnitt wird gegen das archivierte XML geprüft, und jede Rechtsfolge ist ein von Lean bewiesener Satz. Unbekannte oder strittige Tatsachen bleiben als "offen" sichtbar.

## Intro

### Worum es geht

Gesetze sind Text. Wir übersetzen einzelne Vorschriften so in eine Form, dass ein Computer sie streng nachrechnen kann. Die Sprache dafür heißt [Lean 4](https://lean-lang.org/). Sie ist ein Programm mit einem eingebauten [Beweisprüfer](https://de.wikipedia.org/wiki/Lean_%28Beweisassistent%29): Er akzeptiert nur, was wirklich stimmt.

Unser erstes Beispiel ist das Vergaberecht: [§ 12 BVergG 2018](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010295) sagt, ab welchem Auftragswert eine Vergabe im „Oberschwellenbereich" liegt. Etwa: Liegt ein Lieferauftrag einer zentralen Bundesbehörde am 10.12.2026 bei 139 999 €, bleibt er unter der Schwelle von 140 000 €, also Unterschwellenbereich.

### Woher der Text kommt

Aus dem [RIS](https://www.ris.bka.gv.at/), dem öffentlichen Rechtsinformationssystem des Bundes. Wir speichern die Gesetzestexte mit einer Prüfsumme ([SHA-256](https://de.wikipedia.org/wiki/SHA-2)), damit nachprüfbar ist, welche Fassung wir verwendet haben: 16 Gesetze und die fünf [Kundmachungen zu den Schwellenwerten](https://www.ris.bka.gv.at/eli/bgbl/II/2026/214), Fassung vom 10.12.2026 samt Fassungsverlauf.

### Was wir beweisen

1. **Einzelne Fälle.** 36 Beispielfälle werden vom Beweisprüfer durchgerechnet. Er bestätigt zum Beispiel: genau 140 000 € ergibt Oberschwellenbereich, 139 999 € ergibt Unterschwellenbereich.
2. **Eigenschaften der Regeln, für alle möglichen Fälle.** Das ist der eigentliche Kern. Drei Beispiele:
   - Sagt das Programm „sicher", ist das Ergebnis unter jeder denkbaren Bewertung der ungeklärten Punkte gleich.
   - Sagt es „offen", gibt es wirklich einen Grund dafür.
   - Am Tag, an dem eine Änderung in Kraft tritt, gilt bereits der neue Wert, am Tag davor noch der alte.
3. **Struktur des Gesetzes.** Vom ganzen Gesetz wird geprüft, ob jeder Paragraph da ist und keine Nummer fehlt. Und ob jeder Verweis innerhalb des Gesetzes eine geltende Stelle nennt. Im [ABGB](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10001622) sind drei Verweise ohne Ziel: § 870 verweist auf den 1938 aufgehobenen § 55, § 904 auf den aufgehobenen § 704, § 953 auf den aufgehobenen § 952. Auf der Ebene der Absätze und Ziffern sind es 17 Verweise in den Vergabegesetzen, mehrere davon seit der Novelle 2026.

### Wie wir vorgehen

1. **Quelle sichern.** Gesetzestext aus dem RIS holen, archivieren, Prüfsumme bilden.
2. **Aussagen aufschreiben.** Für jede einzelne Aussage notieren wir, wo sie im Text steht, und zitieren sie wörtlich.
3. **In Lean übersetzen.** Wir schreiben die Zahlen und Regeln als Definitionen auf, zum Beispiel: „Oberschwellenbereich, wenn der Wert mindestens dem Schwellenwert entspricht."
4. **Beweisen.** Die allgemeinen Eigenschaften werden als Sätze formuliert und bewiesen. Die Fälle lässt der Prüfer rechnen.
5. **Die Prüfung prüfen.** Ein Skript liest die Beweisprotokolle und achtet darauf, dass nur die drei Grundaxiome von Lean vorkommen. Ein zweites Skript gleicht jede Zahl im Modell mit dem Gesetzestext ab. Versuchen wir, eine Zahl oder ein Zitat zu ändern, schlägt die Prüfung fehl.
6. **Ehrlich trennen.** Wir legen offen, was bewiesen ist, was nur gelesen und dokumentiert ist und was eine Annahme ist.

### Was kein Beweis kann

Der Beweis zeigt, dass unser Modell fehlerfrei rechnet. Er zeigt nicht, dass wir das Gesetz richtig gelesen haben, und nicht, dass die Tatsachen eines echten Falls stimmen. Der Beweisprüfer ist wie ein korrekt rechnender Taschenrechner: Ob die richtige Formel eingegeben wurde, entscheidet der Mensch. Deshalb ist jede Lesart für jeden nachlesbar.

### Stand

Archiviert und strukturell geprüft sind 16 Gesetze und fünf Kundmachungen. Vergabe- und Zivilrecht ([BVergG 2018](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010295), [BVergGKonz 2018](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010294), [BVergGVS 2012](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20007693), Straßenfahrzeug-Beschaffungsgesetz [SFBG](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20011618), [ABGB](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10001622)). Dazu das Mietrechtsgesetz ([MRG](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10002531)) und die Bauordnungen von [Wien](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=LrW&Gesetzesnummer=20000006), Niederösterreich, Oberösterreich, der Steiermark, Tirol, Kärnten, Salzburg (zwei Gesetze), Vorarlberg und dem Burgenland. Baurecht ist Landesrecht, ein österreichisches Baugesetz gibt es nicht; alle neun Länder sind erfasst. Inhaltlich bearbeitet sind sieben Paragraphen: die §§ 12 bis 16 BVergG 2018 (fünf von 382) und die §§ 29 und 49k MRG (Mindestbefristung). Was auf jeder der fünf Ebenen geprüft wird, wo die Grenzen sind und warum diese Gesetze, steht in der [Methodik](docs/methodik.md); die Zahlen und Nachweise auf der [Startseite](https://devskale.github.io/lean4austrianlaw/docs/site/).

Auf der Website ist dieser Text die Seite „Intro“; die Zahlen und Nachweise zeigt die [Startseite](https://devskale.github.io/lean4austrianlaw/docs/site/).

## Ausführen

Vorausgesetzt sind Lean und Lake aus der stabilen Toolchain **Lean 4.19.0** (Datei `lean-toolchain`, beispielsweise über Elan) sowie Python 3 mit Standardbibliothek. Der Build hat keine Fremdabhängigkeiten; mit den gespeicherten Quellen läuft alles offline.

```bash
lake build
lake exe legal-demo                       # alle Fälle als Text
lake exe legal-demo --case Z?-2026-150k   # ein Fall
lake exe legal-demo --los L-L?-2026-mid   # ein Losfall
lake exe legal-demo --miete M-U?-2026-48  # ein Mietfall
lake exe legal-demo --nachweis N-SR-Monatsende  # Datum eines Eignungsnachweises
lake exe legal-demo --nachweispruefung fall.json  # eigene Tatsachen zum Datum eines Nachweises, Felder in docs/modell.md
lake exe legal-demo --nachweisregeln  # Regeln dazu als JSON, auch in reports/nachweisregeln.json
lake exe legal-demo --signatur S-A-Scan   # Signatur einer Unterlage
lake exe legal-demo --signaturregeln  # Regeln dazu als JSON, auch in reports/signaturregeln.json
lake exe legal-demo --frist F-Z-Weihnachten  # Stillhaltefrist, Zuschlag oder Antragsfrist
lake exe legal-demo --fristpruefung fall.json  # eigene Tatsachen zu Fristen, Felder in docs/modell.md
lake exe legal-demo --fristregeln     # Regeln dazu als JSON, auch in reports/fristregeln.json
lake exe legal-demo --eignung E-R-klein   # Streitfrage der Eignungsprüfung
lake exe legal-demo --eignungsregeln  # Regeln dazu als JSON, auch in reports/eignungsregeln.json
lake exe legal-demo --json                # Bericht als JSON
bash scripts/verify.sh                    # Gesamtlauf: Build, verbotene Konstrukte, Axiome, Quellen, Inventare, Berichte, Website
bash scripts/deploy.sh                    # denselben Gesamtlauf auf einem Rechner per SSH, bei Erfolg Website auf einem zweiten ausliefern
bash scripts/check_normsets.sh            # nur Inventare
python3 scripts/fetch_sources.py verify --demo reports/demo.json   # nur Quellen und Quellenbindung
```

## Was geprüft ist

| Gegenstand | Stand |
|---|---|
| Quellen | ABGB, BVergG 2018, BVergGKonz 2018, BVergGVS 2012, SFBG, MRG, zehn Baugesetze der neun Länder und die fünf Schwellenwert-Kundmachungen: Fassung vom 10.12.2026 und Fassungsverlauf, 6.744 RIS-XML-Dokumente, Sammelhash je Normenstand |
| Inventare | Alle 16 Gesetze in Lean geprüft: Schlüssel, Reihenfolge, lückenlose Paragraphennummern, Status |
| Aussagen | 196 Aussagen in §§ 2, 12–16, 20, 46–48, 67, 78–82, 85–87, 106, 109, 125–127, 135, 138, 141, 143, 144, 165, 333, 343, 344, 354 und 376 sowie Anhängen X und XI BVergG 2018, in den Schwellenwert-Kundmachungen und in §§ 29 und 49k MRG, davon 165 modelliert und 31 nur dokumentiert; jeder Quellausschnitt am XML geprüft |
| Schwellenwerte | § 12 Abs. 1 mit den Fußnoten Anm. 1 bis 3: 16 Einträge, jeder gestützt auf Fußnote, Betrag und Anwendungstag der Kundmachung, Stichtagsabhängigkeit bewiesen |
| Bereich | § 12 Abs. 1 und 3: Ober- und Unterschwellenbereich, erschöpfend und ausschließend, Grenzfälle "mindestens" und "nicht erreicht" |
| Schätzung | § 13 Abs. 1 und 3, § 15 Abs. 1, § 16 Abs. 2: Wert ohne Umsatzsteuer, Stichtag der Schätzung, 12- und 48-Monats-Grenzen |
| Lose | §§ 14 Abs. 3–4, 15 Abs. 4–5, 16 Abs. 5–6: Kumulierung, Losgrenzen, 20-%-Grenze ohne Rundung |
| Fälle | 36 Fälle (31 sicher, 5 offen) und 10 Losfälle mit 33 Losen (31 sicher, 2 offen), Ergebnisse per `decide` geprüft; jeder Tabelleneintrag der Schwellenwerte hat einen Grenzfall am Stichtag seiner Kundmachung |
| Mindestbefristung | § 29 MRG mit Übergangsrecht: 17 Fälle (12 sicher, 5 offen); bewiesen ist unter anderem, wann es darauf ankommt, ob der Vermieter Unternehmer ist |
| Datum von Eignungsnachweisen | §§ 79, 81 und 82 BVergG 2018 mit Übergangsrecht: 20 Fälle (12 sicher, 8 offen). Ein gesetzliches Höchstalter gibt es nur für Auskünfte, die der Auftraggeber selbst einholt; vier offene Lesarten sind nebeneinander codiert |
| Signatur | §§ 48, 126, 127 und 165 BVergG 2018: 20 Fälle (13 sicher, 7 offen). Angebote brauchen elektronisch eine qualifizierte Signatur oder Gleichwertiges, Eignungsnachweise nur, wenn die Ausschreibung es verlangt |
| Stillhaltefrist, Zuschlag und Antragsfristen | §§ 143, 144, 343, 344 und 354 BVergG 2018: 28 Fälle (22 sicher, 6 offen), sieben davon aus Entscheidungen des Bundesverwaltungsgerichts, alle übereinstimmend. Fristenden für jeden Tag von 2018 bis 2040 in Python nachgerechnet |
| Streitfragen der Eignung | §§ 2, 20, 78, 80, 85, 86, 87, 106, 109, 125, 127, 135, 138 und 141 sowie Anhänge X und XI BVergG 2018: 196 Fälle (149 sicher, 47 offen) zu nachgereichten Nachweisen, Strafregisterauszügen für Prokuristen, kleinen Rückständen, Prüferentscheidungen darüber, widersprüchlichen Mindestsummen, Datenbankabfragen, Datenblättern, Zertifikaten, Haftpflichtversicherungen und deren Höhe, Mindestumsatz, Referenzen, Kommunalsteuer, angebotenen Produkten, anderen Nachweiswegen und der Unterschrift bei gemeinsamer Vertretung |
| Nachweise | 422 Theoreme im Axiomaudit, nur `propext`, `Quot.sound` und `Classical.choice` |
| Gegenprobe | Schwellenwert-Tabelle in Lean aus dem Wortlaut von Fußnoten und Kundmachungen gelesen und mit der Tabelle verglichen; zweite Schwellenwert-Funktion mit Übereinstimmungssatz; 16 Tabellenzeilen, 36 Fälle, 33 Lose, 17 Mietfälle, 20 Nachweisfälle, 20 Signaturfälle, 28 Fristfälle und 196 Eignungsfälle in Python unabhängig nachgerechnet |
| Querverweise | 4.518 innere Verweise in 15 Gesetzen geprüft; ohne geltendes Ziel sind sechs: im ABGB § 870 → § 55, § 904 → § 704, § 953 → § 952, im MRG § 37 → § 44 und § 59 → § 29a, in der K-BO 1996 § 7 → § 7b, bewiesen |
| Absätze und Ziffern | 2.839 innere Verweise auf Absätze, Ziffern und Buchstaben geprüft (Vergabegesetze, ABGB, MRG; nicht die Bauordnungen); 17 ohne geltendes Ziel (6 im BVergG 2018, 11 im BVergGVS 2012), in Lean geprüft ([Bericht](reports/verweise-fein.json)) |
| Kalenderdaten | 1.479 Nennungen in den geltenden Fassungen und 6.321 im Fassungsverlauf geprüft, kein unmöglicher Tag; die 485 verschiedenen geltenden Daten prüft Lean |
| Fremde Befunde | Sechs Verweisstellen aus [austrian-law-lean](https://github.com/haraldschilly/austrian-law-lean) (AußStrG, EPG, TEG, ArbVG) am eigenen RIS-Abruf nachgerechnet, alle bestätigt ([Bericht](reports/fremdbefunde.json)) |

Berichte: [Fallbericht](reports/demo.md) · [JSON](reports/demo.json) · [Axiomprotokoll](reports/axioms.txt) · [Inventar BVergG 2018](reports/inventar-bvergg2018.md) · [Inventar ABGB](reports/inventar-abgb.md)

## Website

Die begleitende Website ist statisch und ohne Fremdressourcen: Startseite mit Rechnern zu Schwellenwerten und Mindestbefristung, Befunden und Daten, Belege, Methodik, Quellen, Modell, Lean-Nachweise und Beobachten als eigene Seiten. Startseite: **https://devskale.github.io/lean4austrianlaw/docs/site/** (Quelle: [docs/site/index.html](docs/site/index.html)). Sie wird bei jedem Gesamtlauf aus den Berichten neu erzeugt und bei jedem Push über einen GitHub-Actions-Workflow ausgeliefert, zusammen mit den Berichten und dem Manifest, ohne das Quellenarchiv. Der Rechner läuft im Browser (`scripts/rechner.js`). Seine Beträge kommen aus Lean (`lake exe legal-demo --rechner`, `reports/rechner.json`); den Vergleich in JavaScript prüft der Gesamtlauf an 6.468 Prüffällen gegen `assess`, bewiesen ist er nicht. Ebenso der Rechner zur Mindestbefristung nach § 29 MRG (`scripts/mietrechner.js`, `lake exe legal-demo --mietrechner`, `reports/mietrechner.json`): 6.336 Prüffälle gegen `assessLease`. Die [Belegseite](docs/site/belege.html) zeigt: Stand, was geprüft ist, Schwellenwerte nach Stichtag, alle Fälle mit der Fußnote, auf der ihr Schwellenwert beruht, Lose, Schätzung, Quellen, Grenzen, alle Aussagen mit Zitat und Fundstelle, alle Nachweise mit Axiomen, den Fassungsverlauf ausgewählter Paragraphen und die Beobachtungsliste.

Lokal ansehen:

```bash
python3 -m http.server 8000   # im Wurzelverzeichnis, dann http://localhost:8000/docs/site/ öffnen
```

Markdown-Verweise der Website öffnen auf GitHub, damit sie gerendert werden; Dateiverweise auf JSON, Text und Manifest zeigen die ausgelieferten Berichte.

## Vergaberecht zum Einbinden

Dieses Repository ist die eine Quelle für den Text des Vergaberechts. Andere Programme lesen ihn von hier und führen keine eigene Kopie. Je Vorschrift gibt es zwei Dateien, aus dem Archiv erzeugt mit `scripts/export_texts.py`:

- **JSON:** alle Fassungen jedes Paragraphen mit Geltungszeitraum (`ab`, `bis`), gegliedert nach Absätzen und Aufzählungspunkten ([Felder](docs/quellen.md#ausgabe-für-andere-programme)). Für eine Prüfung die Fassung wählen, die am maßgeblichen Tag gilt.
- **Markdown:** die Fassung vom Stichtag zum Lesen.

Das Verzeichnis mit allen Adressen: [`index.json`](https://devskale.github.io/lean4austrianlaw/reports/gesetze/index.json). Beispiel:

```bash
curl -s https://devskale.github.io/lean4austrianlaw/reports/gesetze/bvergg2018.json
```

Enthalten sind BVergG 2018, BVergGKonz 2018, BVergGVS 2012, SFBG und die fünf Schwellenwert-Kundmachungen. Der Stand steht in jeder Datei; er wird nicht automatisch erneuert. Abbildungen sind nicht enthalten, Tabellen stehen als Text. Maßgeblich bleibt das Bundesgesetzblatt. Quellenangabe: RIS, Bundeskanzleramt, CC BY 4.0.

## Zusammenspiel mit klark.one

[klark.one](https://klark.one) ist unsere Web-App für die Prüfung von Angeboten in Vergabeverfahren. Dort lesen Sprachmodelle die Unterlagen und schlagen je Anforderung ein Ergebnis vor; entscheiden muss ein Mensch. Die Regeln aus diesem Projekt sollen die rechtliche Seite dieser Vorschläge überprüfbar machen. Eine technische Verbindung gibt es noch nicht. Geplant sind drei Schritte:

1. **Testfälle:** Die Fälle in [`eignungsregeln.json`](reports/eignungsregeln.json), [`nachweisregeln.json`](reports/nachweisregeln.json), [`signaturregeln.json`](reports/signaturregeln.json) und [`fristregeln.json`](reports/fristregeln.json) haben je eine Beschreibung und ein von Lean berechnetes Ergebnis. Das Sprachmodell beantwortet dieselben Fälle, ein Skript vergleicht.
2. **Prompts abstimmen:** Bei Abweichungen schlägt ein Agent eine Änderung am Prompt vor. Übernommen wird sie nur, wenn kein vorher richtiger Fall schlechter wird und ein Mensch zustimmt. Die Regeln und Fälle in Lean darf der Agent nicht ändern.
3. **Laufende Prüfung:** Das Sprachmodell liest nur noch die Tatsachen aus den Unterlagen, Lean berechnet die Rechtsfolge. Dafür muss das Programm beliebige Tatsachen annehmen. Für das Datum von Eignungsnachweisen geht das seit 29.12.2026 ([Eingabe](docs/modell.md#eigene-tatsachen-eingeben)), für Stillhaltefrist, Zuschlag und Antragsfristen seit 30.12.2026 ([Eingabe](docs/modell.md#eigene-fristen-prüfen)); bei den anderen Regeln rechnet es nur die eingebauten Fälle.

Ist die Rechtslage strittig, meldet Lean „offen“. Dann soll auch die App den Prüfer fragen und nicht selbst entscheiden. Eine Übereinstimmung mit Lean heißt nur, dass der Prompt unserer Lesart folgt; die juristische Durchsicht dieser Lesart steht noch aus.

## Schwesterprojekt RAXS

[RAXS](https://github.com/devskale/RAXS) ist eine Suche mit Antworten zum österreichischen Vergaberecht. Man stellt eine Frage in Alltagssprache; RAXS sucht die passenden Paragraphen, Landesgesetze und Gerichtsentscheidungen, und ein Sprachmodell formuliert daraus eine Antwort mit Fundstellen. Dieses Projekt berechnet dagegen die Rechtsfolge für die wenigen Vorschriften, die in Lean codiert sind, und beweist Eigenschaften dieser Regeln.

RAXS übernimmt von hier:

- **Gesetzestext:** das BVergG 2018 mit allen Fassungen aus der [JSON-Ausgabe](#vergaberecht-zum-einbinden).
- **Lesarten:** die Auslegungen offener Stellen aus dem [Review-Bogen](docs/review-bogen.md), dort als nicht juristisch geprüft gekennzeichnet.
- **Testfragen:** Aussagen und Fälle, an denen RAXS seine Suche und seine Antworten misst.

Ändern sich die Felder der JSON-Ausgabe oder der Aufbau des Review-Bogens, muss der Import in RAXS angepasst werden (`corpus_builder/lean_import.py` und `corpus_builder/readings_import.py`).

Beim Antworten ruft RAXS Lean nicht auf; seine Regeln für Beträge sind eigener Python-Code. Stimmen beide Projekte überein, heißt das nur, dass sie das Gesetz gleich lesen, nicht dass die Lesart juristisch richtig ist.

## Aufbau

- `AustrianLegalLean/Core.lean`: Belege, Kalenderdatum, Wertintervalle, Ergebnisse "sicher" oder "offen"
- `AustrianLegalLean/Statutes/BVergG2018/`: Schwellenwerte (`Thresholds`), Bereich (`Scope`), Schätzung (`Estimation`), Lose (`Lots`), Fälle (`Cases`, `LotCases`)
- `AustrianLegalLean/Statutes/Inventory.lean`: Inventarprüfung eines Normenstands
- `AustrianLegalLean/Analysis/Report.lean`: Text- und JSON-Bericht mit Regelkatalog
- `AustrianLegalLean/Verification/Trust.lean`: Axiomprüfung aller Nachweise
- `scripts/fetch_sources.py`: Abruf und Offline-Prüfung der RIS-Quellen
- `scripts/ris_xml.py`: Parser für Normtext, Aufzählungen, Fußnoten und Quellausschnitte
- `scripts/normset_inventory.py`, `scripts/bind_statements.py`, `scripts/statements.py`: Inventar, Quellenbindung, Prüfung
- `sources/manifest.json`, `sources/sections/`: Quellen, Aussagen und ihre Regelbindung
- [Methodik](docs/methodik.md): Frage und Zweck, Vertrauenskette, fünf Prüf-Ebenen, Korpusregeln, Delegation an schwächere Modelle, Änderungsprotokoll
- [Intro](docs/intro.md) · [Quellen](docs/quellen.md) · [Modell und Grenzen](docs/modell.md) · [Lean-Nachweise im Vergleich](docs/lean-nachweise.md) · [Review-Bogen](docs/review-bogen.md) · [Arbeitsstand](STATUS.md) · [Beobachten](NOTES.md)

- [`results/`](results/summary.json): Befunde als CSV und JSONL nach dem Standards-Entwurf von [awesome-formal-law](https://github.com/lexifina/awesome-formal-law); [`formalisation.json`](formalisation.json): Selbstausweis

## Quellenarchiv aktualisieren

Das Archiv wird nicht mit der Website ausgeliefert; es liegt im Repository und lässt sich gegen das RIS abgleichen. `bash scripts/update_sources.sh` ruft die Fassung am heutigen Stichtag aller Gesetze erneut ab, vergleicht sie mit dem Archiv und archiviert eine neuere Fassung als eigenen Abruf, ohne den Normenstand des Modells zu ändern. Siehe [Quellen, Aktualisieren](docs/quellen.md).

## Weitere Vorschriften erfassen

Jedes im RIS konsolidierte Bundes- und Landesrecht lässt sich über seine Gesetzesnummer archivieren; danach kann es inventarisiert und mit Aussagen gebunden werden:

```bash
python3 scripts/fetch_sources.py capture --gesetz 20010295 --abkuerzung "BVergG 2018" \
  --fassung-vom 2026-12-10 --kundmachungsorgan "BGBl. I Nr. 65/2018"
python3 scripts/fetch_sources.py capture --gesetz 20000006 --land Wien --abkuerzung "BO für Wien" \
  --fassung-vom 2026-12-10 --kundmachungsorgan "LGBl. Nr. 11/1930" --typ LG
```

Im Landesrecht ist `--land` nötig: Die Gesetzesnummer ist nur je Bundesland eindeutig. Das Skript hält die [Nutzungsregeln des RIS](docs/quellen.md#zugang-zu-rechtsdokumenten) ein; größere Abrufe muss man dort vorher ankündigen.

## Lizenz

Code und Dokumentation stehen unter der [Apache License 2.0](LICENSE). Ausgenommen sind die Rechtstexte und Metadaten aus dem RIS (Datenlizenz CC BY 4.0, Quelle: Rechtsinformationssystem des Bundes; Gesetze, Verordnungen und Kundmachungen sind nach § 7 UrhG freie Werke) und Teile, die aus [lean4germanlaw](https://github.com/lukaskawerau/lean4germanlaw) übernommen oder angepasst sind: Jenes Projekt nennt keine Lizenz, deshalb können wir dafür keine erteilen. Die Dateien stehen in [NOTICE](NOTICE).

## Grenzen

Die Auftragsart, die Einstufung als Dienstleistung nach Anhang XVI, die Auftraggeberkategorie und der geschätzte Auftragswert sind Fallprämissen. Wettbewerbe (§ 12 Abs. 2), die Einschränkung für das Bundesministerium für Landesverteidigung, die Wahl des Vergabeverfahrens und das Übergangsrecht der Novellen sind nicht Teil des Modells. Die konsolidierte Fassung im RIS dient der Information und ist rechtlich unverbindlich; die fachjuristische Prüfung bleibt eigene Aufgabe.
