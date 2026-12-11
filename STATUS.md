# Arbeitsstand vom 11. Dezember 2026

Meilenstein 1 "Schwellenwerte und Bereiche nach §§ 12 bis 16 BVergG 2018" ist umgesetzt: Die Quellen sind archiviert und inventarisiert, die Aussagen sind an das Gesetzestext gebunden, die Rechtsfolgen sind bewiesen, und ein Gesamtlauf prüft alles offline.

## Quellen

Neun Vorschriften aus dem RIS (Bundesrecht konsolidiert, OGD-RIS API v2.6), Fassung vom 10.12.2026 mit Fassungsverlauf, 3.641 XML-Dokumente: ABGB (1.380 Dokumente in der Fassung), BVergG 2018 (400), BVergGKonz 2018 (134), BVergGVS 2012 (166) und die fünf Schwellenwert-Kundmachungen BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026 und 215/2026 (17 Dokumente). `python3 scripts/fetch_sources.py verify` prüft Prüfsummen, Sammelhash, Zeitgrenzen und Dokumentköpfe.

## Inventare

`bash scripts/check_normsets.sh` prüft jedes Gesetz in Lean: eindeutige Dokument- und Paragraphenschlüssel, aufsteigende Nummerierung, lückenlose Stammnummern (ABGB 1 bis 1503 mit 313 außer Kraft getretenen Nummern aus dem Verlauf; BVergG 2018 1 bis 382 ohne §§ 94 und 182), konsistente Status und Prüfsummenformate. Der Prüfer ist an einer Beispieldatei mit abgelehnten Gegenproben getestet.

## Aussagen und Regelbindung

77 Aussagen sind im Manifest verzeichnet, jede mit Dokument, Dateiprüfsumme, Fundstelle und Quellausschnitt: 55 zu §§ 12–16 BVergG 2018 (39 an Regeln gebunden) und 22 zu den vier Schwellenwert-Kundmachungen für § 12 (16 an Regeln gebunden). Jeder Eintrag der Schwellenwert-Tabelle nennt drei Quellen: Fußnote, Betrag und Anwendungstag der Kundmachung. Regel-, Theorem- und Fallbezug stammen aus dem JSON-Bericht der Auswertung. Gegenproben: Ein geänderter Betrag im Bericht, ein geänderter Quellausschnitt und eine ausgetragene Regelbindung werden abgelehnt.

## Nachweise

`bash scripts/verify.sh` baut, prüft die Axiomabhängigkeiten von 124 Theoremen (108 davon im Regelkatalog; nur `propext`, `Quot.sound`, `Classical.choice`), prüft Quellen und Quellenbindung, rechnet Tabelle, Fälle und Lose in einer zweiten Umsetzung nach (`scripts/gegenprobe.py`), führt die Inventare aus, vergleicht die erzeugten Querverweis-Dateien mit dem Archiv und schreibt die Berichte.

36 Fälle: 31 sicher (21 Oberschwellenbereich, 10 Unterschwellenbereich), 5 offen (zweimal ungeklärte, einmal strittige Auftraggeberkategorie, einmal Intervall, einmal ungeklärte Einstufung nach Anhang XVI). Ein Fall oder Losfall mit einem Stichtag, den es im Kalender nicht gibt oder der vor dem 21.8.2018 liegt, oder mit einem Intervall, dessen Untergrenze über der Obergrenze liegt, bleibt offen und nennt den Mangel (`assess_certain_wellFormed`, `lotFinding_wellFormed`). Jeder Fall nennt die Fußnote, auf der sein Schwellenwert am Stichtag beruht; jeder der zwölf Kundmachungseinträge hat mindestens einen Fall am Stichtag seiner Kundmachung. 10 Losfälle mit 33 Losen: 31 sicher, 2 offen (Gesamtwert zwischen den beiden Schwellenwerten bei ungeklärter Kategorie).

## Befunde

- Die Kundmachung BGBl. II Nr. 215/2026 führt im RIS nur § 3. Die Inventarprüfung lehnt sie erwartungsgemäß ab (Bericht `reports/inventar-kschw2026b.md`).
- Im ABGB verweisen § 870 auf den 1938 aufgehobenen § 55 und § 904 auf den aufgehobenen § 704. Das ist bewiesen: Von 1.748 inneren Verweisen des ABGB lösen sich alle auf bis auf diese zwei; im BVergG 2018 (1.107), im BVergGKonz 2018 (327) und im BVergGVS 2012 (470) löst sich jeder auf. Das Skript sammelt und ordnet die Verweise (3.652 innerliche, dazu 635 äußere, 72 zeitlich bestimmte und 509 in Änderungsanweisungen, gelesen); Lean prüft an einem Suchbaum über die Schlüsselzahlen, dass er sortiert ist, genau die geltenden Stellen trägt und jeder innere Verweis sein Ziel findet oder in der bewiesenen Liste ohne Ziel steht.

## Nicht Bestandteil

Auftragsart, Stichtag und geschätzter Wert sind Prämissen; Auftraggeberkategorie und Anhang-XVI-Einstufung können ungeklärt oder strittig geführt werden; ebenso, dass ein öffentlicher Auftraggeber nach dem 2. Teil vergibt (keine Sektorenauftraggeber nach § 185, keine Konzession, kein Auftrag nach dem BVergGVS 2012, keine Ausnahme vom Gesetz). Wettbewerbe, die Landesverteidigungseinschränkung, die Wahl des Verfahrens und das Übergangsrecht der Novellen sind nicht modelliert. Die Kundmachungen zu den Schwellenwerten sind nicht im Bundesgesetzblatt archiviert.

## Arbeitsausblick

Die Reihenfolge folgt dem Abgleich mit der etablierten Praxis ([Methodik, Abschnitt 9a](docs/methodik.md)) und dem Vergleich mit den beobachteten Projekten ([Lean-Nachweise](docs/lean-nachweise.md)). Zuerst kommt, was die Aussagekraft des Vorhandenen erhöht, dann der Ausbau.

### Als Nächstes (klein)

1. Erledigt am 11.12.2026: Die CI führt den Gesamtlauf aus und liefert die Website nur aus, wenn er durchläuft.
2. Erledigt am 11.12.2026: Die zweite Lesart der 20-%-Grenze ist als `lotRangeStrict` codiert. `lot_readings_differ` zeigt den Grenzfall, an dem die Lesarten abweichen; `lotRange_unter_of_strict` zeigt, dass sie nur in eine Richtung abweichen können.
3. Erledigt am 11.12.2026: `assess_certain_ober_iff` und `assess_certain_unter_iff` verbinden "sicher" und "eindeutig" in beide Richtungen.
4. Erledigt am 11.12.2026: Der Wortlaut jeder modellierten Aussage steht als Kommentar neben ihrer Lean-Definition; `scripts/check_wortlaut.py` prüft die 55 Zitate im Gesamtlauf gegen das Manifest.
5. Erledigt am 11.12.2026: Die Befunde stehen unter `findings` in `reports/demo.json`, mit Grundlage und, wenn bewiesen, den Sätzen; der Gesamtlauf prüft, dass diese im Axiomaudit stehen.
6. Erledigt am 11.12.2026: [Review-Bogen](docs/review-bogen.md) mit 13 Lesarten und Annahmen, jeweils mit Wortlaut, anderer Lesart, Auswirkung und Frage. Die Durchsicht selbst steht aus.

7. Erledigt am 11.12.2026: Gegenprobe. In Lean steht eine zweite Schwellenwert-Funktion, die nur auf das Jahr des Stichtags sieht; `central_eq_byYear`, `other_eq_byYear` und `works_eq_byYear` zeigen die Übereinstimmung für jeden gültigen Tag. `scripts/gegenprobe.py` liest die Beträge aus dem Manifest und rechnet 16 Tabellenzeilen, 36 Fälle und 33 Lose unabhängig von Lean nach. Beide Fassungen stammen von derselben Hand; einen gemeinsamen Lesefehler findet die Gegenprobe nicht.
8. Erledigt am 11.12.2026: `Wortlaut.lean` führt den Wortlaut der Fußnoten, der Kundmachungen und der Ziffern des § 12 Abs. 1 als Zeichenketten und liest Stichtag und Betrag daraus. `kundmachungen_from_footnotes`, `kundmachungen_from_notices` und `statutory_from_text` zeigen, dass die Tabelle den gelesenen Zeilen gleicht. Die Zuordnung einer Fußnote zu ihrer Ziffer bleibt Lesart.

### Danach (mittel)

9. Auftragsart als ungeklärte oder strittige Tatsache zulassen; Sektorenauftraggeber (§ 185) und Konzessionen als eigene Regime.
10. Website: einen Fall selbst ausprobieren (vorberechnete Auswahl ohne JavaScript oder Befehlszeile), englische Kurzfassung.
11. Gerüstwerkzeug, Satzkatalog und Arbeitsanleitung für weitere Paragraphen.

### Größer

12. Juristische Durchsicht der Lesarten durch eine zweite Person, mit Protokoll. Das ist die schwächste Stelle des Projekts und lässt sich nicht durch Technik ersetzen.
13. VKG 2018 und das Verhältnis der Novelle BGBl. I Nr. 8/2026 zur Vergabeverordnung 2018 klären und archivieren.
14. Weitere vergaberechtliche Komplexe: Ausschlussgründe (§§ 78–80), Fristen (§§ 67 ff.), Zuschlag (§§ 142 ff.), Nachprüfungsverfahren (§§ 327 ff.).
15. Rechtsprechung aus der RIS-Judikatur (VwGH, BVwG) als Anschlussquellen.
