# Quellen

## Herkunft

Alle Normtexte stammen aus dem **Rechtsinformationssystem des Bundes (RIS)**, abgerufen über die **OGD-RIS API v2.6**, Applikationen `BrKons` (Bundesrecht konsolidiert) und `LrKons` (Landesrecht konsolidiert). Grundlage ist das [OGD-RIS API Handbuch V2_6](../sources/originals/ogd-ris-api-handbuch-v2_6/dokumentation_ogd-ris_api.pdf), archiviert unter der Kennung `ogd-ris-api-handbuch-v2_6`.

Die konsolidierte Fassung dient laut RIS der Information und ist rechtlich nicht verbindlich. Verbindlich sind die kundgemachten Fassungen im Bundesgesetzblatt; sie sind für die hier modellierten Aussagen nicht gesondert archiviert.

## Normenstände

| Kennung | Gesetz | Gesetzesnummer | Fassung | Dokumente der Fassung | Fassungsverlauf |
|---|---|---|---|---|---|
| `ris-brkons-bvergg2018-20261210` | BVergG 2018 (Vergaberecht 2018), BGBl. I Nr. 65/2018 | 20010295 | 10.12.2026 | 400 | 563 |
| `ris-brkons-bverggkonz2018-20261210` | BVergGKonz 2018, BGBl. I Nr. 65/2018 | 20010294 | 10.12.2026 | 134 | 207 |
| `ris-brkons-bverggvs2012-20261210` | BVergGVS 2012, BGBl. I Nr. 10/2012 | 20007693 | 10.12.2026 | 166 | 287 |
| `ris-brkons-sfbg-20261210` | SFBG (Straßenfahrzeug-Beschaffungsgesetz), BGBl. I Nr. 163/2021 | 20011618 | 10.12.2026 | 16 | 22 |
| `ris-brkons-abgb-20261210` | ABGB, JGS Nr. 946/1811 | 10001622 | 10.12.2026 | 1.380 | 2.566 |

| `ris-brkons-mrg-20261210` | MRG, BGBl. Nr. 520/1981 | 10002531 | 10.12.2026 | 94 | 220 |
| `ris-lrkons-bofuerwien-20261210` | Bauordnung für Wien, LGBl. Nr. 11/1930 | Wien 20000006 | 10.12.2026 | 196 | 478 |
| `ris-lrkons-noebo2014-20261210` | NÖ Bauordnung 2014, LGBl. Nr. 1/2015 | Niederösterreich 20001079 | 10.12.2026 | 88 | 404 |
| `ris-lrkons-ooebauo1994-20261210` | Oö. Bauordnung 1994, LGBl. Nr. 66/1994 | Oberösterreich 10000411 | 10.12.2026 | 71 | 274 |
| `ris-lrkons-stmkbaug-20261210` | Steiermärkisches Baugesetz, LGBl. Nr. 59/1995 | Steiermark 20000070 | 10.12.2026 | 147 | 541 |
| `ris-lrkons-tbo2022-20261210` | Tiroler Bauordnung 2022, LGBl. Nr. 44/2022 | Tirol 20000911 | 10.12.2026 | 83 | 197 |
| `ris-lrkons-kbo1996-20261210` | Kärntner Bauordnung 1996, LGBl. Nr. 62/1996 | Kärnten 10000201 | 10.12.2026 | 61 | 213 |
| `ris-lrkons-sbgbaupolg-20261210` | Salzburger Baupolizeigesetz 1997, LGBl. Nr. 40/1997 | Salzburg 10001005 | 10.12.2026 | 40 | 224 |
| `ris-lrkons-sbgbautg2015-20261210` | Salzburger Bautechnikgesetz 2015, LGBl. Nr. 1/2016 | Salzburg 20001000 | 10.12.2026 | 67 | 100 |
| `ris-lrkons-vbgbaug-20261210` | Vorarlberger Baugesetz, LGBl. Nr. 52/2001 | Vorarlberg 20000734 | 10.12.2026 | 79 | 273 |
| `ris-lrkons-bgldbaug-20261210` | Burgenländisches Baugesetz 1997, LGBl. Nr. 10/1998 | Burgenland 10000504 | 10.12.2026 | 47 | 158 |

Im Landesrecht ist die Gesetzesnummer nur je Bundesland eindeutig: 20000006 ist in Wien die Bauordnung, in Salzburg, Vorarlberg und im Burgenland eine andere Vorschrift. Abbildungen (NÖ Bauordnung) sind nicht archiviert, nur ihr Platz im Text.

Je Abruf liegen gespeichert:

- die XML-Dokumente aller Fassungen (eine Datei je Dokumentationseinheit und Fassung),
- die Dokumentliste der Fassung vom Stichtag (`fassung/list-NN.json`) und des gesamten Verlaufs (`historie/list-NN.json`),
- `capture.json` mit Abrufzeit, HTTP-Antwort, Prüfsumme und Zeitgrenzen (Inkrafttreten, Außerkrafttreten) jedes Dokuments.

## Ausgabe für andere Programme

`scripts/export_texts.py` gibt das Vergaberecht aus dem Archiv nach [`reports/gesetze/`](../reports/gesetze/index.json) aus, je Vorschrift als JSON (alle Fassungen mit Geltungszeitraum) und Markdown (Fassung vom Stichtag). Der Gesamtlauf erzeugt die Dateien neu und bricht ab, wenn ein Text leer ist oder die Absätze nicht den ganzen Text ergeben.

Felder je Einheit (Paragraph, Anlage oder Dokumentkopf § 0):

| Feld | Inhalt |
|---|---|
| `bezeichnung`, `titel`, `dokument` | z. B. "§ 12", Überschrift, Dokumentnummer im RIS |
| `gliederung` | Teil, Hauptstück, Abschnitt und Unterabschnitt, soweit vorhanden. Sie unterscheidet gleichlautende Regeln, etwa § 144 (öffentliche Auftraggeber) und § 306 (Sektorenauftraggeber) |
| `ab`, `bis`, `amStichtag` | Geltungszeitraum; `bis` ist leer, wenn kein Ende feststeht |
| `text` | ganzer Wortlaut ohne die Nummern der Aufzählungen |
| `textMitNummern` | ganzer Wortlaut mit Nummern, z. B. "1.", "a)" |
| `absaetze[]` | `nr`, `text` und `punkte[]`; bei Anlagen auch `ueberschrift` |
| `absaetze[].punkte[]` | Aufzählung zum Absatz: `ebene`, `zeichen` ("1.", "a)"), `text` |

**Der Text eines Absatzes ist nur zusammen mit `punkte` vollständig.** Ein Punkt ohne `zeichen` ist eine Tabelle oder ein Schlusssatz nach der Aufzählung. `nr` ist "fn" bei Fußnoten und leer bei Absätzen ohne Nummer.

Nicht aufgenommen: die Kerndatenverordnung und die Publikationsmedienverordnung Verteidigung und Sicherheit 2019, beide seit 1.10.2026 außer Kraft.

## Materialien und Unionsrecht

Für die Lesarten zum Datum von Eignungsnachweisen, archiviert am 22.12.2026 mit Prüfsumme im Manifest (`origin_evidence`):

| Kennung | Inhalt |
|---|---|
| `erlrv-69-xxvi-gp` | Erläuterungen zur Regierungsvorlage 69 BlgNR 26. GP (Vergaberechtsreformgesetz 2018) |
| `erlrv-302-xxviii-gp` | Erläuterungen zur Regierungsvorlage 302 BlgNR 28. GP (Novelle BGBl. I Nr. 8/2026) |
| `vo-1182-71-de` | Verordnung (EWG, Euratom) Nr. 1182/71 über Fristen, deutsche Fassung |
| `avg-32`, `avg-33` | §§ 32 und 33 AVG über die Berechnung von Fristen (RIS `NOR12063019`, `NOR40254631`) |
| `feiertagsruhegesetz-1` | Art. I § 1 Feiertagsruhegesetz 1957, gesetzliche Feiertage (RIS `NOR40213432`) |

Sie stützen Lesarten, nicht Aussagen des Modells. Gerichtsentscheidungen sind im Review-Bogen zitiert und nicht archiviert.

## Zugang zu Rechtsdokumenten

Im Web geprüft am 21.12.2026.

| Was | Wo | Verbindlich |
|---|---|---|
| Bundesrecht, geltend und frühere Fassungen | OGD-RIS API, `Bundesrecht`, Applikation `BrKons` | nein |
| Landesrecht aller neun Länder, geltend; frühere Fassungen in vielen Ländern erst ab 2011 bis 2016 | `Landesrecht`, Applikation `LrKons`, Filter `Bundesland.SucheIn…` | nein |
| Bundesgesetzblatt ab 2004 | `BgblAuth` | ja, das signierte PDF |
| Landesgesetzblätter ab 2014 oder 2015 | `Landesrecht`, Applikation `LgblAuth` | ja, das signierte PDF |
| Rechtsprechung (VfGH, VwGH, OGH, BVwG, LVwG) | `Judikatur` | – |
| Technische Regeln zum Bauen (OIB-Richtlinien) | [oib.or.at](https://www.oib.or.at/); verbindlich erst durch die Bautechnikverordnung des Landes | nein |

[Nutzungsregeln der Schnittstelle](https://data.bka.gv.at/ris/api/v2.6/): keine Registrierung, Lizenz CC BY 4.0. Höchstens 0,5 Anfragen je Sekunde, keine parallelen Verbindungen. Größere Abrufe nur von 20 bis 5 Uhr, an Wochenenden und Feiertagen, und nur nach Ankündigung an ris.it@bka.gv.at mit Zweck, Applikationen, User-Agent, IP-Adresse und Zeitraum. Sammeldownloads bietet das RIS nicht an; Änderungen liefert die Abfrage `History`.

`fetch_sources.py` hält Pause und Uhrzeit seit 21.12.2026 selbst ein und lehnt größere Abrufe (mehr als 50 Dokumente, eigene Grenze) tagsüber ab. Davor arbeitete das Skript mit vier parallelen Verbindungen. Der Abruf des MRG und der sechs Bauordnungen am Vormittag des 21.12.2026 (Montag) lief so und ohne Ankündigung; er entsprach den Regeln nicht und wurde abgebrochen, als das auffiel. Die übrigen drei Länder folgten am selben Abend, angekündigt, mit einer Verbindung und zwei Sekunden Pause, von 20:03 bis 20:29 Uhr:

```bash
# größere Abrufe nur nach Ankündigung, abends oder am Wochenende; hier zusammen 26 Minuten
python3 scripts/fetch_sources.py capture --fassung-vom 2026-12-10 --typ LG --gesetz 10001005 --land Salzburg --abkuerzung "Sbg. BauPolG" --kundmachungsorgan "LGBl.Nr. 40/1997"
python3 scripts/fetch_sources.py capture --fassung-vom 2026-12-10 --typ LG --gesetz 20001000 --land Salzburg --abkuerzung "Sbg. BauTG 2015" --kundmachungsorgan "LGBl Nr 1/2016"
python3 scripts/fetch_sources.py capture --fassung-vom 2026-12-10 --typ LG --gesetz 20000734 --land Vorarlberg --abkuerzung "Vbg. BauG" --kundmachungsorgan "LGBl.Nr. 52/2001"
python3 scripts/fetch_sources.py capture --fassung-vom 2026-12-10 --typ LG --gesetz 10000504 --land Burgenland --abkuerzung "Bgld. BauG" --kundmachungsorgan "LGBl.Nr. 10/1998"
```

## Prüfung

`python3 scripts/fetch_sources.py verify` prüft offline:

1. die SHA-256-Prüfsumme jeder archivierten Datei gegen das Manifest,
2. den Sammelhash je Normenstand (Prüfsumme über alle Dokument-Prüfsummen der Fassung und des Verlaufs),
3. dass die Dokumentliste der Fassung genau die Dokumente enthält, deren Zeitgrenzen den Stichtag einschließen,
4. Dokumentnummer, Gesetzesnummer und Paragrafenbezeichnung im XML gegen die Liste (bei den 2015 konvertierten Dokumenten fehlen Dokument- und Gesetzesnummer im Kopf; sie werden geprüft, wo vorhanden).

## Aktualisieren

Das Quellenarchiv ist nicht Teil der Website, sondern im Repository. Es lässt sich jederzeit gegen das RIS abgleichen und um neuere Fassungen ergänzen:

```bash
bash scripts/update_sources.sh                        # alle Gesetze am heutigen Stichtag
bash scripts/update_sources.sh --stichtag 2027-01-01 # Fassung zu einem späteren Stichtag
bash scripts/update_sources.sh --only "BVergG 2018"  # nur ein Gesetz
```

`fetch_sources.py refresh` ruft die Fassung am Stichtag erneut ab. Trägt die gespeicherte Fassung bereits diesen Stichtag, werden alle Dokumente der Fassung neu geladen und mit dem Archiv verglichen; das Ergebnis ist eine Angabe, wie viele Dokumente bytegleich sind. Liegt der Stichtag später, wird die neue Fassung als eigener Abruf mit eigener Kennung archiviert und im Manifest verzeichnet, mit einem Vergleich je Paragraph (abweichend, neu, entfernt, neue Fassungen im Verlauf). Der Normenstand des Modells bleibt dabei unverändert; der neue Abruf ist ein Prüfkandidat. Der Bericht steht in `reports/quellenabgleich.md`. Danach prüft das Skript das ganze Archiv; es endet mit 0 ohne und mit 3 bei Abweichungen, jeder andere Wert ist ein Fehler. Ein Lauf über alle Vorschriften dauert mit der vorgeschriebenen Pause von zwei Sekunden bei etwa 6.000 Einzelabrufen mehr als drei Stunden.

Am 10.12.2026 wurde der Abgleich für BVergGKonz 2018 ausgeführt: 134 Dokumente der Fassung bytegleich, keine neuen Fassungen im Verlauf. Ein Abruf zum Stichtag 11.12.2026 war ebenfalls bytegleich und wurde nach der Probe wieder entfernt.

## Vom XML zum Quellausschnitt

`scripts/ris_xml.py` liest ein RIS-Dokument: nur Elemente mit `ct="text"` sind Normtext; Kopfdaten, Schlagworte und redaktionelle Anmerkungen sind getrennt. Aufzählungen tragen ihre Ebene im Attribut `ebene`, Fußnoten stehen als Erläuterungstexte nach den Absätzen. Die unterstützte Auszeichnung ist abschließend aufgezählt; eine unbekannte Form führt zu einem Fehler. Alle 6.744 archivierten Dokumente werden gelesen.

Eine Aussage im Manifest ([sources/sections/](../sources/sections/)) nennt Absatz, Satz, Ziffer und Buchstabe sowie den Quellausschnitt. `scripts/statements.py` prüft, dass der Ausschnitt an dieser Stelle steht. Fußnoten werden mit `"absatz": "fn"` bezeichnet.

## Zeitliche Anwendbarkeit

Die Schwellenwerte des § 12 Abs. 1 BVergG 2018 stehen im Gesetzestext von 2018 (144 000, 221 000, 5 548 000 Euro). Die Fußnoten Anm. 1 bis 3 nennen die geänderten Beträge mit dem Tag der Anwendung (1. Jänner 2020, 2022, 2024, 2026); die Fußnoten 2 und 3 nennen die Kundmachungsorgane nicht. Rechtsgrundlage sind fünf Kundmachungen des Bundesministers für Justiz, die seit dem 10.12.2026 archiviert sind: BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026 und 215/2026. Jede nennt in Abs. 1 die Beträge für die Stellen des BVergG 2018 und in Abs. 2: "Diese Schwellenwerte sind gemäß der Delegierten Verordnung (EU) … ab 1. Jänner 20XX anzuwenden." Jeder Eintrag der Schwellenwert-Tabelle stützt sich damit auf drei Aussagen: die Fußnote, den Betrag der Kundmachung und ihren Anwendungstag.

Das Inkrafttretensdatum, das das RIS den Paragraphen der Kundmachungen zuordnet (30.11.2019, 18.12.2021, 14.12.2023, 21.7.2026), ist der Tag der Kundmachung, nicht der Tag der Anwendung. Das Modell liest nur die im Dokument `NOR40206713` (Fassung vom 10.12.2026) enthaltenen Beträge und Stichtage; die Übereinstimmung mit den Kundmachungen prüft das Skript. Die Delegierten Verordnungen der Kommission sind nicht archiviert.

Auffälligkeit: Die Kundmachung BGBl. II Nr. 215/2026 führt im RIS nur § 3 (Schwellenwerte für das Bundesvergabegesetz Verteidigung und Sicherheit 2012). Die Inventarprüfung lehnt sie deshalb erwartungsgemäß ab; der Befund ist im Inventarbericht festgehalten.

Der Fassungsverlauf enthält für §§ 274 und 275 ABGB Dokumente mit Inkrafttreten 1.1.2029. Sie sind im Verlauf, nicht in der Fassung vom Stichtag. Das Übergangsrecht der Novellen ist nicht Teil des Modells.

## Auffälligkeiten

- Das BVergG 2018 wurde durch BGBl. I Nr. 8/2026 geändert (Inkrafttreten 1.3.2026 und 1.10.2026). Die §§ 94 und 182 sind entfallen; der Fassungsverlauf hält ihre letzte Fassung mit dem Vermerk "aufgehoben durch BGBl. I Nr. 8/2026".
- Die Bezeichnung "Art. 10" kommt im ABGB-Anhang zweimal vor (BGBl. Nr. 566/1983 und BGBl. I Nr. 136/1983); eindeutig ist nur die ELI-Adresse. Das Inventar verwendet sie als Schlüssel.
- Das RIS listet aufgehobene Paragraphen nicht in der Fassung, sondern nur im Verlauf. Die Inventarprüfung erklärt Nummernlücken deshalb aus den Verlaufsdaten (ABGB: 313 außer Kraft getretene Nummern, davon 269 mit Aufhebungsvermerk).
- In den 2015 konvertierten Dokumenten fehlen Dokument- und Gesetzesnummer im Kopf; die Verknüpfung beruht dort allein auf Dateiname und Dokumentliste.
