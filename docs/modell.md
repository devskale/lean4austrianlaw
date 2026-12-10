# Modell und Grenzen

## Grundbegriffe

- **Beleg (`Evidence`)**: `yes`, `no`, `unknown`, `disputed`. Nur ausdrücklich festgestellte Tatsachen gehen als sichere Prämisse ein.
- **Kalenderdatum (`Date`)**: Jahr, Monat, Tag; verglichen über eine laufende Nummer, die Jahr, Monat und Tag ordnungstreu abbildet. Ein Stichtag schließt den Tag selbst ein.
- **Wertintervall (`Interval`)**: Untergrenze und Obergrenze des geschätzten Auftragswerts in Euro ohne Umsatzsteuer. Ein bekannter Wert ist ein Intervall mit gleicher Unter- und Obergrenze.
- **Ergebnis (`Finding`)**: "sicher" mit Rechtsfolge oder "offen" mit benannten Lücken.

## Schwellenwerte (§ 12 Abs. 1 BVergG 2018)

Die Tabelle `kundmachungen` enthält die Beträge der Fußnoten Anm. 1 bis 3 mit ihrem Stichtag. `lookup` wählt den letzten in Kraft getretenen Eintrag (Stichtag erreicht), sonst den Betrag des Gesetzestextes. Die Folge ist aufsteigend (`kundmachungen_ascending`).

| Auftragsart | Gesetzestext 2018 | ab 2020 | ab 2022 | ab 2024 | ab 2026 |
|---|---|---|---|---|---|
| Z 1: Liefer- und Dienstleistungsaufträge in Anhang III genannter Auftraggeber | 144 000 | 139 000 | 140 000 | 143 000 | 140 000 |
| Z 3: übrige Liefer- und Dienstleistungsaufträge | 221 000 | 214 000 | 215 000 | 221 000 | 216 000 |
| Z 4: Bauaufträge | 5 548 000 | 5 350 000 | 5 382 000 | 5 538 000 | 5 404 000 |
| Z 2: Dienstleistungsaufträge gemäß Anhang XVI | 750 000 | – | – | – | – |

Nachgewiesen: Vor der ersten Kundmachung gilt der Gesetzestext (`lookup_ineligible`); sind alle Einträge in Kraft, gilt der letzte (`lookup_all_eligible`); ein späterer Eintrag ersetzt den früheren, ein noch nicht in Kraft getretener wirkt nicht (`lookup_later_entry`, `lookup_later_not_yet`); der Schwellenwert der Z 1 ist an jedem Stichtag nicht höher als der der Z 3 (`central_le_other`); die Grenztage 31.12.2025/1.1.2026 und 1.1.2020 sind einzeln geprüft.

## Bereich (§ 12 Abs. 1 und 3)

`range threshold value` lautet `ober`, wenn der Wert den Schwellenwert mindestens erreicht, sonst `unter`. "Mindestens erreicht" schließt den Schwellenwert selbst ein; "nicht erreicht" beginnt einen Euro darunter. Beides ist erschöpfend (`range_decides`) und schließt sich aus (`range_exclusive`).

## Auswertung eines Falls

Die in Betracht kommenden Schwellenwerte hängen von der Auftragsart ab. Bei Liefer- und Dienstleistungsaufträgen ist es der Schwellenwert der Z 1, wenn der Auftraggeber in Anhang III genannt ist, sonst der der Z 3. Ist die Kategorie ungeklärt oder strittig, bleiben beide in Betracht; bei Dienstleistungen nach Anhang XVI gilt unabhängig davon 750 000 Euro.

Das Ergebnis ist sicher "Oberschwellenbereich", wenn jeder in Betracht kommende Schwellenwert von der Untergrenze erreicht wird, und sicher "Unterschwellenbereich", wenn keiner von der Obergrenze erreicht wird. Sonst ist es offen.

Nachgewiesen: Ein sicheres Ergebnis gilt für jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls (`assess_certain_ober_sound`, `assess_certain_unter_sound`). Ein offenes Ergebnis hat einen Zeugen in jede Richtung: einen Schwellenwert, den die Untergrenze nicht erreicht, und einen, den die Obergrenze erreicht (`assess_open_witness`). Die Benennung der Lücken nennt die nicht sicher erreichten Schwellenwerte, die Intervallbreite und die Beleglage zur Auftraggeberkategorie.

## Lose (§ 14 Abs. 3 und 4, § 15 Abs. 4 und 5, § 16 Abs. 5 und 6)

- Übersteigt der kumulierte Wert aller Lose den Schwellenwert nicht, bleiben alle Lose im Unterschwellenbereich.
- Sonst gelten alle Lose als im Oberschwellenbereich, außer den vom Auftraggeber ausgewählten Losen unter der Losgrenze (Bauaufträge 1 000 000 Euro, sonst 80 000 Euro), sofern ihr kumulierter Wert 20 % des Gesamtwerts nicht übersteigt. "20 % nicht übersteigen" wird ohne Rundung als `5 · ausgewählter Wert ≤ Gesamtwert` gerechnet; genau 20 % ist zulässig, ein Los in Höhe der Losgrenze ist nicht "unter" ihr.
- Ein ausgewähltes Los in Höhe oder über der Losgrenze zählt nicht zur Auswahl und verhindert die Ausnahme für die übrigen ausgewählten Lose nicht. Diese Lesart setzt die Auswahl als Menge der für den Unterschwellenbereich bestimmten kleinen Lose voraus; der Gesetzestext sagt dazu nur "die vom öffentlichen Auftraggeber ausgewählten Lose".

Jedes Los wird für jeden in Betracht kommenden Schwellenwert ausgewertet; sicher ist das Ergebnis nur bei Übereinstimmung (`lotFinding_sound`).

## Geschätzter Auftragswert (§ 13 Abs. 1 und 3, § 15 Abs. 1, § 16 Abs. 2)

- Gesamtwert ohne Umsatzsteuer aus Grundwert, ausdrücklich vorgesehenen Optionen und Vertragsverlängerungen.
- Maßgeblicher Stichtag: Einleitung des Verfahrens, bei vorheriger Bekanntmachung die Absendung, sonst die erste nach außen in Erscheinung tretende Entscheidung.
- Leasing, Miete, Pacht, Ratenkauf: bis zwölf Monate die Entgelte, darüber einschließlich Restwert, unbefristet oder unklar das 48-fache Monatsentgelt.
- Dienstleistungen ohne Gesamtpreis: bis 48 Monaten der Laufzeitwert, sonst das 48-fache Monatsentgelt.

## Was nicht modelliert ist

- Die Auftragsart (§§ 5–8), die Einstufung nach Anhang XVI, die Auftraggeberkategorie und der geschätzte Wert sind Fallprämissen. Eine sachkundige Schätzung, die Verarbeitung von Prämien, wiederkehrenden Aufträgen und Organisationseinheiten (§ 13 Abs. 2 und 4, § 15 Abs. 2 und 3, § 16 Abs. 1 und 3 und 4) ist nur dokumentiert.
- Wettbewerbe (§ 12 Abs. 2 und 3), die Einschränkung für das Bundesministerium für Landesverteidigung (Anhang IV), die Wahl des Vergabeverfahrens und das Übergangsrecht der Novellen sind nicht Teil des Modells.
- Die Beträge stammen aus der konsolidierten Fassung im RIS mit ihren Fußnoten. Die Kundmachungen im Bundesgesetzblatt II sind nicht archiviert; die Fußnoten 2 und 3 nennen ihre Organe nicht.

## Nachweise

Die Ergebnisse aller Fälle und Lose sind durch `decide` geprüft (`cases_checked`, `lot_cases_checked`). Die allgemeinen Sätze über Schwellenwerte, Bereich, Auswertung, Lose und Schätzung sind bewiesen; das Axiomprotokoll weist nur `propext`, `Quot.sound` und `Classical.choice` aus. Die Quellenbindung prüft ein Skript: Fundstelle jeder Aussage im XML, Betrag und Stichtag jedes Tabelleneintrags im Wortlaut, Regel- und Fallbezug jeder Aussagen gegen den Bericht.
