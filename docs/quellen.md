# Quellen

## Herkunft

Alle Normtexte stammen aus dem **Rechtsinformationssystem des Bundes (RIS)**, abgerufen über die **OGD-RIS API v2.6**, Applikation `BrKons` (Bundesrecht konsolidiert). Grundlage ist das [OGD-RIS API Handbuch V2_6](sources/originals/ogd-ris-api-handbuch-v2_6/dokumentation_ogd-ris_api.pdf), archiviert unter der Kennung `ogd-ris-api-handbuch-v2_6`.

Die konsolidierte Fassung dient laut RIS der Information und ist rechtlich nicht verbindlich. Verbindlich sind die kundgemachten Fassungen im Bundesgesetzblatt; sie sind für die hier modellierten Aussagen nicht gesondert archiviert.

## Normenstände

| Kennung | Gesetz | Gesetzesnummer | Fassung | Dokumente der Fassung | Fassungsverlauf |
|---|---|---|---|---|---|
| `ris-brkons-bvergg2018-20261210` | BVergG 2018 (Vergaberecht 2018), BGBl. I Nr. 65/2018 | 20010295 | 10.12.2026 | 400 | 563 |
| `ris-brkons-bverggkonz2018-20261210` | BVergGKonz 2018, BGBl. I Nr. 65/2018 | 20010294 | 10.12.2026 | 134 | 207 |
| `ris-brkons-bverggvs2012-20261210` | BVergGVS 2012, BGBl. I Nr. 10/2012 | 20007693 | 10.12.2026 | 166 | 287 |
| `ris-brkons-abgb-20261210` | ABGB, JGS Nr. 946/1811 | 10001622 | 10.12.2026 | 1.380 | 2.566 |

Je Abruf liegen gespeichert:

- die XML-Dokumente aller Fassungen (eine Datei je Dokumentationseinheit und Fassung),
- die Dokumentliste der Fassung vom Stichtag (`fassung/list-NN.json`) und des gesamten Verlaufs (`historie/list-NN.json`),
- `capture.json` mit Abrufzeit, HTTP-Antwort, Prüfsumme und Zeitgrenzen (Inkrafttreten, Außerkrafttreten) jedes Dokuments.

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

`fetch_sources.py refresh` ruft die Fassung am Stichtag erneut ab. Trägt die gespeicherte Fassung bereits diesen Stichtag, werden alle Dokumente der Fassung neu geladen und mit dem Archiv verglichen; das Ergebnis ist eine Angabe, wie viele Dokumente bytegleich sind. Liegt der Stichtag später, wird die neue Fassung als eigener Abruf mit eigener Kennung archiviert und im Manifest verzeichnet, mit einem Vergleich je Paragraph (abweichend, neu, entfernt, neue Fassungen im Verlauf). Der Normenstand des Modells bleibt dabei unverändert; der neue Abruf ist ein Prüfkandidat. Der Bericht steht in `reports/quellenabgleich.md`. Ein Lauf über alle vier Gesetze dauert wegen der etwa 3.600 Einzelabrufe einige Minuten.

Am 10.12.2026 wurde der Abgleich für BVergGKonz 2018 ausgeführt: 134 Dokumente der Fassung bytegleich, keine neuen Fassungen im Verlauf. Ein Abruf zum Stichtag 11.12.2026 war ebenfalls bytegleich und wurde nach der Probe wieder entfernt.

## Vom XML zum Quellausschnitt

`scripts/ris_xml.py` liest ein RIS-Dokument: nur Elemente mit `ct="text"` sind Normtext; Kopfdaten, Schlagworte und redaktionelle Anmerkungen sind getrennt. Aufzählungen tragen ihre Ebene im Attribut `ebene`, Fußnoten stehen als Erläuterungstexte nach den Absätzen. Die unterstützte Auszeichnung ist abschließend aufgezählt; eine unbekannte Form führt zu einem Fehler. Alle 3.623 archivierten Dokumente werden gelesen.

Eine Aussage im Manifest ([sources/sections/](sources/sections/)) nennt Absatz, Satz, Ziffer und Buchstabe sowie den Quellausschnitt. `scripts/statements.py` prüft, dass der Ausschnitt an dieser Stelle steht. Fußnoten werden mit `"absatz": "fn"` bezeichnet.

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
