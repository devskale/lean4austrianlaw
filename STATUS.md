# Arbeitsstand vom 10. Dezember 2026

Meilenstein 1 "Schwellenwerte und Bereiche nach §§ 12 bis 16 BVergG 2018" ist umgesetzt: Die Quellen sind archiviert und inventarisiert, die Aussagen sind an das Gesetzestext gebunden, die Rechtsfolgen sind bewiesen, und ein Gesamtlauf prüft alles offline.

## Quellen

Vier Normenstände aus dem RIS (Bundesrecht konsolidiert, OGD-RIS API v2.6), Fassung vom 10.12.2026 mit Fassungsverlauf, 3.623 XML-Dokumente: ABGB (1.380 Dokumente in der Fassung), BVergG 2018 (400), BVergGKonz 2018 (134), BVergGVS 2012 (166). `python3 scripts/fetch_sources.py verify` prüft Prüfsummen, Sammelhash, Zeitgrenzen und Dokumentköpfe.

## Inventare

`bash scripts/check_normsets.sh` prüft jedes Gesetz in Lean: eindeutige Dokument- und Paragraphenschlüssel, aufsteigende Nummerierung, lückenlose Stammnummern (ABGB 1 bis 1503 mit 313 außer Kraft getretenen Nummern aus dem Verlauf; BVergG 2018 1 bis 382 ohne §§ 94 und 182), konsistente Status und Prüfsummenformate. Der Prüfer ist an einer Beispieldatei mit abgelehnten Gegenproben getestet.

## Aussagen und Regelbindung

55 Aussagen zu §§ 12–16 BVergG 2018 sind im Manifest verzeichnet, jede mit Dokument, Dateiprüfsumme, Fundstelle und Quellausschnitt; 39 sind an Lean-Regeln gebunden, 16 nur dokumentiert. Regel-, Theorem- und Fallbezug stammen aus dem JSON-Bericht der Auswertung. Gegenproben: Ein geänderter Betrag im Bericht, ein geänderter Quellausschnitt und eine ausgetragene Regelbindung werden abgelehnt.

## Nachweise

`bash scripts/verify.sh` baut, prüft die Axiomabhängigkeiten von 65 Theoremen (51 davon im Regelkatalog; nur `propext`, `Quot.sound`, `Classical.choice`), prüft Quellen und Quellenbindung, führt die Inventare und schreibt die Berichte.

35 Fälle: 31 sicher (21 Oberschwellenbereich, 10 Unterschwellenbereich), 4 offen (zweimal ungeklärte, einmal strittige Auftraggeberkategorie, einmal Intervall). Jeder Fall nennt die Fußnote, auf der sein Schwellenwert am Stichtag beruht; jeder der zwölf Kundmachungseinträge hat mindestens einen Fall am Stichtag seiner Kundmachung. 9 Losfälle mit 30 Losen: 28 sicher, 2 offen (Gesamtwert zwischen den beiden Schwellenwerten bei ungeklärter Kategorie).

## Nicht Bestandteil

Auftragsart, Anhang-XVI-Einstufung, Auftraggeberkategorie und geschätzter Wert sind Prämissen. Wettbewerbe, die Landesverteidigungseinschränkung, die Wahl des Verfahrens und das Übergangsrecht der Novellen sind nicht modelliert. Die Kundmachungen zu den Schwellenwerten sind nicht im Bundesgesetzblatt archiviert.

## Ausbau

1. VKG 2018 und das Verhältnis der Novelle BGBl. I Nr. 8/2026 zur Vergabeverordnung 2018 klären und archivieren.
2. Weitere vergaberechtliche Komplexe: Ausschlussgründe (§§ 78–80), Fristen (§§ 67 ff.), Zuschlag (§§ 142 ff.), Nachprüfungsverfahren (§§ 327 ff.).
3. Rechtsprechung aus der RIS-Judikatur (VwGH, BVwG) als Anschlussquellen.
