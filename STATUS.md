# Arbeitsstand vom 10. Dezember 2026

Meilenstein 1 "Schwellenwerte und Bereiche nach §§ 12 bis 16 BVergG 2018" ist umgesetzt: Die Quellen sind archiviert und inventarisiert, die Aussagen sind an das Gesetzestext gebunden, die Rechtsfolgen sind bewiesen, und ein Gesamtlauf prüft alles offline.

## Quellen

Neun Vorschriften aus dem RIS (Bundesrecht konsolidiert, OGD-RIS API v2.6), Fassung vom 10.12.2026 mit Fassungsverlauf, 3.641 XML-Dokumente: ABGB (1.380 Dokumente in der Fassung), BVergG 2018 (400), BVergGKonz 2018 (134), BVergGVS 2012 (166) und die fünf Schwellenwert-Kundmachungen BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026 und 215/2026 (17 Dokumente). `python3 scripts/fetch_sources.py verify` prüft Prüfsummen, Sammelhash, Zeitgrenzen und Dokumentköpfe.

## Inventare

`bash scripts/check_normsets.sh` prüft jedes Gesetz in Lean: eindeutige Dokument- und Paragraphenschlüssel, aufsteigende Nummerierung, lückenlose Stammnummern (ABGB 1 bis 1503 mit 313 außer Kraft getretenen Nummern aus dem Verlauf; BVergG 2018 1 bis 382 ohne §§ 94 und 182), konsistente Status und Prüfsummenformate. Der Prüfer ist an einer Beispieldatei mit abgelehnten Gegenproben getestet.

## Aussagen und Regelbindung

77 Aussagen sind im Manifest verzeichnet, jede mit Dokument, Dateiprüfsumme, Fundstelle und Quellausschnitt: 55 zu §§ 12–16 BVergG 2018 (39 an Regeln gebunden) und 22 zu den vier Schwellenwert-Kundmachungen für § 12 (16 an Regeln gebunden). Jeder Eintrag der Schwellenwert-Tabelle nennt drei Quellen: Fußnote, Betrag und Anwendungstag der Kundmachung. Regel-, Theorem- und Fallbezug stammen aus dem JSON-Bericht der Auswertung. Gegenproben: Ein geänderter Betrag im Bericht, ein geänderter Quellausschnitt und eine ausgetragene Regelbindung werden abgelehnt.

## Nachweise

`bash scripts/verify.sh` baut, prüft die Axiomabhängigkeiten von 102 Theoremen (88 davon im Regelkatalog; nur `propext`, `Quot.sound`, `Classical.choice`), prüft Quellen und Quellenbindung, führt die Inventare aus, vergleicht die erzeugten Querverweis-Dateien mit dem Archiv und schreibt die Berichte.

35 Fälle: 31 sicher (21 Oberschwellenbereich, 10 Unterschwellenbereich), 4 offen (zweimal ungeklärte, einmal strittige Auftraggeberkategorie, einmal Intervall). Jeder Fall nennt die Fußnote, auf der sein Schwellenwert am Stichtag beruht; jeder der zwölf Kundmachungseinträge hat mindestens einen Fall am Stichtag seiner Kundmachung. 9 Losfälle mit 30 Losen: 28 sicher, 2 offen (Gesamtwert zwischen den beiden Schwellenwerten bei ungeklärter Kategorie).

## Befunde

- Die Kundmachung BGBl. II Nr. 215/2026 führt im RIS nur § 3. Die Inventarprüfung lehnt sie erwartungsgemäß ab (Bericht `reports/inventar-kschw2026b.md`).
- Im ABGB verweisen § 870 auf den 1938 aufgehobenen § 55 und § 904 auf den aufgehobenen § 704. Das ist bewiesen: Von 1.748 inneren Verweisen des ABGB lösen sich alle auf bis auf diese zwei; im BVergG 2018 (1.107), im BVergGKonz 2018 (327) und im BVergGVS 2012 (470) löst sich jeder auf. Das Skript sammelt und ordnet die Verweise (3.652 innerliche, dazu 635 äußere, 72 zeitlich bestimmte und 509 in Änderungsanweisungen, gelesen); Lean prüft an einem Suchbaum über die Schlüsselzahlen, dass er sortiert ist, genau die geltenden Stellen trägt und jeder innere Verweis sein Ziel findet oder in der bewiesenen Liste ohne Ziel steht.

## Nicht Bestandteil

Auftragsart, Anhang-XVI-Einstufung, Auftraggeberkategorie und geschätzter Wert sind Prämissen. Wettbewerbe, die Landesverteidigungseinschränkung, die Wahl des Verfahrens und das Übergangsrecht der Novellen sind nicht modelliert. Die Kundmachungen zu den Schwellenwerten sind nicht im Bundesgesetzblatt archiviert.

## Ausbau

1. VKG 2018 und das Verhältnis der Novelle BGBl. I Nr. 8/2026 zur Vergabeverordnung 2018 klären und archivieren.
2. Weitere vergaberechtliche Komplexe: Ausschlussgründe (§§ 78–80), Fristen (§§ 67 ff.), Zuschlag (§§ 142 ff.), Nachprüfungsverfahren (§§ 327 ff.).
3. Rechtsprechung aus der RIS-Judikatur (VwGH, BVwG) als Anschlussquellen.
