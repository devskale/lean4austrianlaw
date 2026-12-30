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

Die in Betracht kommenden Schwellenwerte hängen von der Auftragsart ab. Bei Liefer- und Dienstleistungsaufträgen ist es der Schwellenwert der Z 1, wenn der Auftraggeber in Anhang III genannt ist, sonst der der Z 3. Ist die Kategorie ungeklärt oder strittig, bleiben beide in Betracht; bei Dienstleistungen nach Anhang XVI gilt unabhängig davon 750 000 Euro. Ist die Einstufung nach Anhang XVI ungeklärt oder strittig, bleiben 750 000 Euro und die Schwellenwerte der Z 1 oder Z 3 nebeneinander in Betracht.

Auswertbar ist ein Fall nur, wenn der Stichtag ein Kalendertag ab dem Inkrafttreten des Gesetzes am 21.8.2018 ist und die Untergrenze des Werts die Obergrenze nicht übersteigt. Andernfalls bleibt das Ergebnis offen und nennt den Mangel; ein sicheres Ergebnis setzt einen auswertbaren Fall voraus (`assess_certain_wellFormed`, `assess_not_wellFormed`, für Lose `lotFinding_wellFormed`).

Das Ergebnis ist sicher "Oberschwellenbereich", wenn jeder in Betracht kommende Schwellenwert von der Untergrenze erreicht wird, und sicher "Unterschwellenbereich", wenn keiner von der Obergrenze erreicht wird. Sonst ist es offen.

Nachgewiesen: Ein sicheres Ergebnis gilt für jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls (`assess_certain_ober_sound`, `assess_certain_unter_sound`). Die Umkehrung gilt ebenfalls: Ist der Fall auswertbar und das Ergebnis für jeden Schwellenwert und jeden Wert gleich, lautet die Auswertung "sicher" (`assess_certain_ober_iff`, `assess_certain_unter_iff`). Ein offenes Ergebnis eines auswertbaren Falls hat einen Zeugen in jede Richtung: einen Schwellenwert, den die Untergrenze nicht erreicht, und einen, den die Obergrenze erreicht (`assess_open_witness`). Die Benennung der Lücken nennt die nicht sicher erreichten Schwellenwerte, die Intervallbreite und die Beleglage zur Auftraggeberkategorie und zur Einstufung nach Anhang XVI.

## Lose (§ 14 Abs. 3 und 4, § 15 Abs. 4 und 5, § 16 Abs. 5 und 6)

- Übersteigt der kumulierte Wert aller Lose den Schwellenwert nicht, bleiben alle Lose im Unterschwellenbereich.
- Sonst gelten alle Lose als im Oberschwellenbereich, außer den vom Auftraggeber ausgewählten Losen unter der Losgrenze (Bauaufträge 1 000 000 Euro, sonst 80 000 Euro), sofern ihr kumulierter Wert 20 % des Gesamtwerts nicht übersteigt. "20 % nicht übersteigen" wird ohne Rundung als `5 · ausgewählter Wert ≤ Gesamtwert` gerechnet; genau 20 % ist zulässig, ein Los in Höhe der Losgrenze ist nicht "unter" ihr.
- Ein ausgewähltes Los in Höhe oder über der Losgrenze zählt nicht zur Auswahl und verhindert die Ausnahme für die übrigen ausgewählten Lose nicht. Diese Lesart setzt die Auswahl als Menge der für den Unterschwellenbereich bestimmten kleinen Lose voraus; der Gesetzestext sagt dazu nur "die vom öffentlichen Auftraggeber ausgewählten Lose". Die strengere Lesart, nach der jedes ausgewählte Los gegen die 20-%-Grenze zählt, ist als `lotRangeStrict` ebenfalls codiert. Bewiesen ist: Beide stimmen überein, wenn kein ausgewähltes Los die Losgrenze erreicht (`selectedTotal_eq_strict`); was nach der strengen Lesart im Unterschwellenbereich bleibt, bleibt es auch im Modell (`lotRange_unter_of_strict`); und es gibt einen Grenzfall, an dem sie abweichen (`lot_readings_differ`: ausgewählte Lose von 100 000 und 50 000 Euro neben einem nicht ausgewählten von 350 000 Euro). Die Fälle rechnen weiter mit der ersten Lesart.

Bei Losen einer Dienstleistung gemäß Anhang XVI kommt nur der Schwellenwert von 750 000 Euro in Betracht (§ 16 Abs. 5 und 6 verweisen auf § 12 Abs. 1 Z 1 bis 3; `lotCandidates_social`). Jedes Los wird für jeden in Betracht kommenden Schwellenwert ausgewertet; sicher ist das Ergebnis nur bei Übereinstimmung (`lotFinding_sound`).

## Geschätzter Auftragswert (§ 13 Abs. 1 und 3, § 15 Abs. 1, § 16 Abs. 2)

- Gesamtwert ohne Umsatzsteuer aus Grundwert, ausdrücklich vorgesehenen Optionen und Vertragsverlängerungen.
- Maßgeblicher Stichtag: Einleitung des Verfahrens, bei vorheriger Bekanntmachung die Absendung, sonst die erste nach außen in Erscheinung tretende Entscheidung.
- Leasing, Miete, Pacht, Ratenkauf: bis zwölf Monate die Entgelte, darüber einschließlich Restwert, unbefristet oder unklar das 48-fache Monatsentgelt.
- Dienstleistungen ohne Gesamtpreis: bis 48 Monaten der Laufzeitwert, sonst das 48-fache Monatsentgelt.

## Datum von Eignungsnachweisen (§§ 46, 47, 79, 81, 82, 376 BVergG 2018)

Frage: Ist ein Eignungsnachweis nach seinem Datum verwendbar?

| Nachweis | Höchstalter | Woher |
|---|---|---|
| Auskünfte aus den Verwaltungsstrafevidenzen, vom Auftraggeber eingeholt | 6 Monate | § 81 Abs. 2, § 82 Abs. 3 |
| Kontobestätigung, Rückstandsbescheinigung | keines im Gesetz, aber „letztgültig“ | § 82 Abs. 2 Z 4 |
| Strafregister, Insolvenzdatei, Firmenbuch, GISA, Befugnis, Leistungsfähigkeit | keines im Gesetz | gegebenenfalls Ausschreibung |

Bei Direktvergaben gelten die §§ 78 bis 87 nicht, also auch die sechs Monate nicht. Der maßgebliche Tag richtet sich nach der Verfahrensart (`Procedure.event`), im offenen Verfahren ist es die Angebotsöffnung. In Verfahren, die seit 1.3.2026 eingeleitet wurden, kann er nach § 79 Abs. 2 später liegen, für die Befugnis nie (`authorization_never_deferred`).

Vier Fragen beantwortet das Gesetz nicht. Alle Lesarten sind codiert (`Reading`, Review-Bogen L17 bis L20): die Zählweise am Monatsende, der Bezugstag der sechs Monate, der Wert eines später ausgestellten Nachweises und die Bedeutung von „letztgültig“. Sicher ist ein Ergebnis nur, wenn es in jeder Lesart und für jeden vereinbaren Sachverhalt gleich lautet (`assess_sound`); offen nur, wenn beide Ergebnisse möglich sind (`assess_open_witness`).

Nachgewiesen ist außerdem: Ohne Höchstalter in Gesetz oder Ausschreibung ist kein Nachweis zu alt (`no_limit_never_too_old`). Ein jüngerer Nachweis ist beim Alter nie schlechter (`younger_never_worse`). Die Zählweise ist nur von Belang, wenn es den Tag des Bezugstags im Zielmonat nicht gibt (`counting_irrelevant`).

Nicht modelliert: Rahmenvereinbarungen und dynamische Beschaffungssysteme (mehrere Zeitpunkte), späterer Verlust der Eignung, Nachforderung fehlender Nachweise, Form und Unterschrift (nächster Abschnitt), Sektorenauftraggeber, Verfahren vor 2020.

### Eigene Tatsachen eingeben

`lake exe legal-demo --nachweispruefung fall.json` wendet die Regeln auf eigene Tatsachen an. Die Datei enthält einen Fall oder eine Liste von Fällen; `-` statt des Dateinamens liest die Standardeingabe.

```json
{"kind": "criminalRecord", "procedure": "open", "initiatedOn": "2026-09-01", "eventOn": "2026-10-15",
 "laterOn": null, "issued": "2026-07-14", "limitMonths": 3, "limitOn": null}
```

| Feld | Bedeutung | Wenn unbekannt |
|---|---|---|
| `kind`, `procedure` | Nachweis und Verfahrensart, Kennungen in [`nachweisregeln.json`](../reports/nachweisregeln.json) | Pflicht |
| `initiatedOn` | Einleitung des Verfahrens | Pflicht |
| `eventOn` | Tag des maßgeblichen Ereignisses, im offenen Verfahren die Angebotsöffnung | Pflicht |
| `laterOn` | Tag nach § 79 Abs. 2, etwa Ende der Nachreichfrist | Pflicht; `null`, wenn es keinen gibt |
| `issued` | Ausstellungstag | Pflicht; `null`, wenn undatiert |
| `limitMonths` | Höchstalter in Monaten laut Ausschreibung | Pflicht; `null`, wenn sie keines nennt |
| `limitOn` | Bezugstag dieses Höchstalters | Pflicht neben einem Höchstalter; `null` heißt: der maßgebliche Tag |
| `checkedOn`, `awardOn` | Tag der Prüfung, Tag des Zuschlags | weglassen; bei Auskünften, die der Auftraggeber einholt, ist das Ergebnis dann offen |
| `covers` | Der Nachweis belegt den Zustand am maßgeblichen Tag: `yes`, `no`, `unknown`, `disputed` | weglassen, gilt als ungeklärt |
| `newest` | Es ist die zuletzt ausgestellte Bescheinigung (Werte wie zuvor) | weglassen, gilt als ungeklärt |
| `accurate` | Der Inhalt trifft am maßgeblichen Tag noch zu (Werte wie zuvor) | weglassen, gilt als ungeklärt |
| `id`, `description` | Kennung und Beschreibung, werden nur wiederholt | weglassen |

Die Antwort nennt je Fall unter `case.finding` das Ergebnis: `status` ist `certain` oder `open`, `fits` ist `true`, `false` oder `null`, `reasons` nennt die Gründe oder die offenen Punkte. `sentence` fasst das Ergebnis in einem fertigen Satz zusammen, zum unveränderten Übernehmen. Ist der Fall offen, nennt `alternatives` das Ergebnis für jede Lesart und jede ungeklärte Tatsache, auf die es ankommt; bewiesen ist, dass jede dieser Zeilen für alle Lagen gilt, die sie nennt, und dass keine Lage fehlt (`alternatives_sound`, `alternatives_cover`). Dazu kommen Fundstellen (`citations`) und Hinweise (`warnings`), etwa wenn das Verfahren nach dem archivierten Gesetzesstand eingeleitet wurde. Fehlende Pflichtfelder, unbekannte Felder und falsche Formate werden je Fall unter `errors` gemeldet; der Rückgabewert ist dann 2.

Die Sätze oben gelten für jeden Fall, also auch für eingegebene. Nicht bewiesen ist das Einlesen: `scripts/check_eingabe.py` vergleicht es bei jedem Gesamtlauf an 5.000 Zufallsfällen mit der Gegenprobe. Ob die Tatsachen stimmen, kann das Programm nicht prüfen.

## Signatur und Unterschrift (§§ 48, 80, 126, 127, 141, 165 BVergG 2018)

Fragen: Verlangt das Gesetz eine Signatur? Ist sie da? Welche Folge hat ein Mangel?

| Unterlage | elektronisch | auf Papier |
|---|---|---|
| Angebot | qualifizierte Signatur, qualifiziertes Siegel, Amtssignatur oder gleichwertig gesicherte Übermittlung (§ 48 Abs. 12) | Datum und rechtsgültige Unterschrift (§ 127 Abs. 1 Z 9) |
| Teilnahmeantrag, Wettbewerbsarbeit, Ausschreibungsunterlagen, Auftragsbestätigung | wie beim Angebot, nicht bei Wettbewerben im Unterschwellenbereich (§ 165 Abs. 8) | keine |
| Korrektur eines Papierangebots | – | Datum und rechtsgültige Unterschrift (§ 126 Abs. 6) |
| Dokumentation des Preisgerichts | keine | Unterschrift der Preisrichter (§ 165 Abs. 6) |
| Eignungsnachweise und andere Beilagen | keine | keine |

Bei Direktvergaben gelten diese Vorschriften nicht (`direct_award_no_statutory_form`). Für Nachweise kann nur die Ausschreibung eine Unterschrift verlangen (`evidence_no_statutory_form`).

Das Ergebnis lautet „kein Mangel“, „behebbarer Mangel“ oder „nicht behebbarer Mangel“. Nachgewiesen ist: Ein Angebot, das den Bieter nicht bindet, ist auch mit qualifizierter Signatur nicht zu retten (`not_binding_excluded`). Ohne Vorgabe der Ausschreibung kommt es auf das Firmenbuch nicht an (`register_irrelevant`). Ist die Form eingehalten, spielt die offene Rechtsfrage keine Rolle (`reading_irrelevant_if_form_met`).

Offen ist, ob eine fehlende Form bei einem bindenden Angebot nachgeholt werden kann (Review-Bogen L21). Ob jemand das Unternehmen binden kann und ob eine Signatur technisch gültig ist, sind Angaben des Falls.

## Stillhaltefrist, Zuschlag und Antragsfristen (§§ 143, 144, 343, 344, 354 BVergG 2018)

Fragen: Kam der Zuschlag nach Ablauf der Stillhaltefrist? Ist ein Antrag rechtzeitig?

| Vorgang | Frist | Tage, an denen sie nicht endet |
|---|---|---|
| Zuschlag nach der Mitteilung der Zuschlagsentscheidung | erst nach 10 Tagen, bei Versand per Post nach 15 (§ 144 Abs. 1) | Samstag, Sonntag, Feiertag; in der anderen Lesart auch Karfreitag und 24. Dezember |
| Nachprüfungsantrag | 10 oder 15 Tage; bei Direktvergaben 10 Tage ab möglicher Kenntnis (§ 343 Abs. 1 und 2) | Samstag, Sonntag, Feiertag, Karfreitag, 24. Dezember (§ 33 Abs. 2 AVG) |
| Antrag gegen die Ausschreibung | bei einer Angebotsfrist von mehr als 17 Tagen, bei nicht elektronischen Unterlagen mehr als 22, bis 7 Tage vor deren Ablauf (§ 343 Abs. 3) | offen |
| Feststellungsantrag | 6 Monate ab möglicher Kenntnis vom Zuschlag oder Widerruf (§ 354 Abs. 2) | wie beim Nachprüfungsantrag |

Der Tag der Mitteilung zählt nicht mit (`event_day_not_counted`); am letzten Tag ist ein Zuschlag noch nichtig und ein Antrag noch rechtzeitig (`last_day_counts`). Bei Abrufen aus Rahmenvereinbarungen oder dynamischen Beschaffungssystemen, bei einem einzigen Bieter und in den genannten Verhandlungsverfahren läuft keine Stillhaltefrist (`exempt_never_void`).

Nachgewiesen ist auch, wie die beiden Fristen zusammenhängen: Die Stillhaltefrist endet nie nach der Antragsfrist (`standstill_never_after_review`), und an gewöhnlichen Arbeitstagen enden beide gemeinsam (`same_end_on_open_day`). Nach der Verordnung 1182/71 gerechnet, können sie um Karfreitag und den 24. Dezember auseinanderfallen: Bei einer Mitteilung am 14.12.2026 endet die Stillhaltefrist am 24.12., die Antragsfrist am 28.12. (`award_while_review_open`).

Die Tagesrechnung (`Calendar.lean`) zählt über Monats-, Jahres- und Schalttage richtig weiter (`serial_next`); dass Wochentage, Ostern und Feiertage stimmen, ist nicht allgemein bewiesen, sondern für jeden Tag von 2018 bis 2040 mit Python abgeglichen (`scripts/check_fristen.py`). Sieben Fälle (`F-G-…`) stammen aus Entscheidungen des Bundesverwaltungsgerichts; das Ergebnis und, wo genannt, der letzte Tag stimmen überein (`decided_cases_agree`).

Offene Lesarten stehen im Review-Bogen (L40 bis L42). Wann etwas zuging, bekannt sein konnte oder einlangte, sind Angaben des Falls; Uhrzeit und Amtsstunden rechnet das Modell nicht.

### Eigene Fristen prüfen

`lake exe legal-demo --fristpruefung fall.json` rechnet mit eigenen Tatsachen; Aufbau der Datei und Fehlermeldungen wie bei [Nachweisen](#eigene-tatsachen-eingeben).

```json
{"question": "award", "event": "2026-12-14", "electronic": "yes", "exemption": "none", "noticed": true, "act": null}
```

| Feld | Bedeutung | Wenn unbekannt |
|---|---|---|
| `question` | `award`: Zuschlag nach der Stillhaltefrist; `review`: Nachprüfungsantrag; `directAward`: Antrag bei einer Direktvergabe; `tender`: Antrag gegen die Ausschreibung; `declaration`: Feststellungsantrag | Pflicht |
| `event` | Tag der Mitteilung, Entscheidung oder Bekanntmachung; bei `directAward` und `declaration` der Tag, an dem man davon wissen konnte | Pflicht; `null` nur, wenn `noticed` `false` ist |
| `act` | Tag des Zuschlags oder des Einlangens des Antrags | Pflicht; `null`, solange er aussteht, dann wird nur die Frist berechnet |
| `deadline` | Ende der Angebots- oder Teilnahmefrist | Pflicht bei `tender`, sonst nicht zulässig |
| `exemption` | Ausnahme von der Stillhaltefrist: `none`, `singleBidder` (einziger Bieter), `negotiated` (genannte Verhandlungsverfahren), `callOff` (Abruf) | Pflicht bei `award` |
| `noticed` | Die Zuschlagsentscheidung wurde mitgeteilt: `true` oder `false` | Pflicht bei `award` |
| `electronic` | Elektronisch übermittelt, bereitgestellt oder bekanntgemacht: `yes`, `no`, `unknown`, `disputed` | weglassen, gilt als ungeklärt |
| `id`, `description` | Kennung und Beschreibung, werden nur wiederholt | weglassen |

Die Antwort enthält je Fall `sentence`, `case.lastDays` (mögliche letzte Tage), `case.finding` (`status` ist `certain`, `open` oder, solange `act` aussteht, `pending`), `alternatives`, `citations` und `warnings`. `safeDay` ist der sichere Tag: Ab ihm ist die Stillhaltefrist in jeder Lesart abgelaufen, oder bis zu ihm ist ein Antrag in jeder Lesart rechtzeitig (`safeDay_sound`). Ob dem Zuschlag etwas anderes entgegensteht, etwa eine einstweilige Verfügung, prüft das Programm nicht. Dass die Zeilen in `alternatives` stimmen und keine Lage fehlt, ist auch hier bewiesen.

Nicht bewiesen ist das Einlesen: `scripts/check_fristeingabe.py` vergleicht es bei jedem Gesamtlauf an 5.000 Zufallsfällen, gehäuft an Feiertagen und Fristenden, mit der Gegenprobe.

## Strittige Punkte der Eignungsprüfung (§§ 2, 20, 78, 80, 85, 86, 87, 106, 109, 125, 127, 135, 138, 141, Anhänge X und XI BVergG 2018)

Siebenundzwanzig Fragen mit Ja oder Nein (`Question`). Zu jeder sammelt das Modell alle Antworten, die nach Beleglage und Lesart möglich sind (`answers`); sicher ist ein Ergebnis nur, wenn alle übereinstimmen (`assess_sound`).

| Frage | Ergebnis |
|---|---|
| Nachweis erst nach der Angebotsöffnung ausgestellt, Verfahren vor dem 1.3.2026 eingeleitet | nie sicher verwendbar (`late_old_law_never_certain`) |
| Alter Nachweis, später signiert | die Signatur macht ihn nie sicher verwendbar (`signature_never_cures`) |
| Strafregisterauszug für Prokuristen | nötig, außer die Ausschreibung beschränkt ihn auf die Geschäftsführung (`procuration_iff`) |
| Ausschluss wegen eines Rückstands | nicht, wenn bezahlt, vereinbart, geringfügig oder fremd; ein fester Betrag kann das nicht abbilden (`no_fixed_amount`) |
| Geringfügiger Rückstand | sicher ja bis 10 % eines Monats, wenn höchstens 5 % oder höchstens 100 Euro und aus einem laufenden oder eben beendeten Zeitraum (`certainly_minor_iff`); sicher nein über 100 Euro ab 9,1 % eines Jahres (`certainly_not_minor_iff`); sonst offen |
| Entscheidung des Prüfers über einen Rückstand | fehlerhaft, wenn sie allen Maßstäben widerspricht, im offenen Bereich nicht begründet ist (`reasons_required`), die falsche Folge zieht (`consequence_bound`) oder gleich gelagerte Bieter ungleich behandelt (`equal_treatment`); im offenen Bereich sind beide Urteile möglich (`both_judgements_possible`) |
| Zwei verschiedene Mindestsummen in der Ausschreibung | dazwischen offen (`between_demands_open`) |
| Fehlender Nachweis, den der Auftraggeber kostenlos abrufen kann | nicht vorzulegen, bei personenbezogenen Daten nur mit Zustimmung (`mustSubmit`) |
| Datenblatt oder Zertifikat | muss zutreffen und gültig sein; das Alter zählt nur, wenn die Ausschreibung eines festlegt (`age_irrelevant_without_limit`) |
| Versicherung | aufrecht innerhalb der Laufzeit, solange der Versicherer nicht wegen Zahlungsverzugs leistungsfrei ist (`insured_within_term`) |
| Verlangte Haftpflichtversicherung | nachgewiesen, wenn sie am maßgeblichen Tag besteht, die Tätigkeit deckt und die verlangte Summe dem Bieter ungeteilt zusteht, oder durch eine zugelassene, rechtzeitige Zusage (`commitment_suffices`); Ungeklärtes ist zuerst aufzuklären und geht danach zulasten des Bieters (`unclear_after_clarification_fails`) |
| Verlangte Versicherungssumme | angemessen, wenn sie genannt ist, zur Leistung gehört und nicht über den denkbaren Schaden oder die gesetzliche Pflichtsumme hinausgeht; der Auftragswert entscheidet nicht (`contract_value_irrelevant`) |
| Überzogene Summe | muss trotzdem erreicht werden, wenn niemand rechtzeitig angefochten hat (`unchallenged_binds`) |
| Verlangter Mindestumsatz | höchstens das Zweifache des Auftragswerts, außer bei besonderen Risiken mit angegebenen Gründen (`cap_without_reasons`) |
| Verlangter Mindestwert, auch mit Mitteln anderer | erreicht, wenn eigene und nachweislich verfügbare fremde Mittel reichen; ohne Zusage offen, wenn es darauf ankommt (`credited_between`) |
| Referenzen | vollständig, vergleichbar und in den letzten drei Jahren fertiggestellt, bei Bauaufträgen fünf; fremde nur, wenn das andere Unternehmen die Leistung ausführt (`borrowed_paper_never_counts`) |
| Bestätigung über die Kommunalsteuer | nur, wenn die Ausschreibung sie verlangt (`undemanded_never_needed`); dann je Gemeinde, in der Kommunalsteuer anfällt, Baustellen erst über sechs Monate (`construction_needed_iff`); bei ungenauer Forderung ist nur der Sitz sicher (`vague_demand_ambiguous`) |
| Angebotenes Produkt | ein leeres Feld bedeutet das Beispiel der Ausschreibung (`blank_offers_example`); nur Hersteller oder „oder gleichwertig“ ergibt nie sicher ein Produkt (`vague_entry_never_certain`) |
| Werte im Datenblatt | ein verfehlter Wert entscheidet (`one_failure_fails`), ein fehlender lässt kein sicheres Ja zu (`missing_value_never_certain`), eine Zusage ändert nichts (`assurance_irrelevant`) |
| Gleichwertigkeit | nur genannte Kriterien zählen (`unstated_criterion_ignored`); die gesonderte Erklärung rettet die Position (`fallback_saves_position`) |
| Nachreichung zum Produkt | andere Werte oder ein anderes Produkt nie, außer im Verhandlungsverfahren (`changed_offer_never_accepted`) |
| Sprache | Deutsch, außer die Ausschreibung lässt anderes zu (`german_always_allowed`) |
| Fassung und Modell | andere Werte in neuerer Fassung: offen (`changed_revision_open`); das Blatt des Vorgängers belegt nur den Vorgänger (`predecessor_sheet_only_for_predecessor`) |
| Andere Nachweiswege | keine eigene Anforderung (`fitting_document_suffices`); Europäische Eigenerklärung immer zulässig (`european_declaration_always_allowed`), einfache im Oberschwellenbereich nur mit Festlegung (`simple_declaration_needs_admission`); vor dem Zuschlag dort nie genug (`declaration_never_enough_before_award`) |
| Erste oder letzte Aufforderung | nach bloßer Eigenerklärung noch keine Mängelbehebung (`first_request_after_declaration`); wer den Nachweis führt, hat nur eine (`proof_leaves_one_call`); der Firmencode allein führt ihn nicht (`bare_code_is_no_proof`) |
| Unterschrift bei gemeinsamer Vertretung | einer allein ohne Vollmacht bindet nicht (`joint_alone_never_binds`); eine bis zum Fristende erteilte Vollmacht genügt (`power_in_time_binds`), eine spätere nie (`late_power_never_binds`); ob sie beilag, ist ohne Belang (`attachment_irrelevant`); bei unklarer Lage ist aufzuklären (`clarify_iff`) |

Nicht modelliert: die übrigen Ausschlussgründe, § 78 Abs. 5, Selbstreinigung (§ 83), Subunternehmer, Produktrecht. Lesarten: Review-Bogen L19 und L23 bis L39.

## Mindestbefristung (§ 29 Abs. 1 Z 3, Abs. 3 und 4, § 49k Abs. 4 MRG)

Frage: Endet ein befristeter Mietvertrag durch Zeitablauf, oder gilt er als unbefristet?

| Vereinbart | Vermieter | Mindestdauer bei Wohnungen |
|---|---|---|
| 1.4.2009 bis 31.12.2025 | jeder | 3 Jahre |
| ab 1.1.2026 | Unternehmer im Sinn des KSchG | 5 Jahre |
| ab 1.1.2026 | kein Unternehmer | 3 Jahre |

Die Befristung ist durchsetzbar, wenn sie schriftlich vereinbart ist und bei Wohnungen die Mindestdauer erreicht (`effect_expires_iff`). Sonst gilt der Vertrag als unbefristet. Schriftform, Wohnung und Unternehmereigenschaft können ungeklärt oder strittig sein; das Ergebnis ist nur sicher, wenn jede Möglichkeit dazu führt (`assessLease_sound`), und offen nur, wenn beide Ergebnisse möglich sind (`assessLease_open_witness`).

Nachgewiesen: Fünf Jahre genügen bei Schriftform immer (`five_years_suffice`), unter drei Jahren nie (`under_three_years_never`). Die Unternehmereigenschaft entscheidet genau dann, wenn eine Wohnung nach dem 31.12.2025 schriftlich auf mindestens drei und weniger als fünf Jahre vermietet wird (`entrepreneur_decisive_iff`). Der Übergang hat keine Lücke (`transition_exact`).

Nicht modelliert: ob § 29 MRG gilt (§ 1 MRG; Fallfeststellung), wer Unternehmer ist, Vereinbarungen vor dem 1.4.2009, das Kündigungsrecht des Mieters (§ 29 Abs. 2), Mietzins und Wertsicherung.

## Was nicht modelliert ist

- Die Auftragsart (§§ 5–8), die Einstufung nach Anhang XVI, die Auftraggeberkategorie und der geschätzte Wert sind Fallprämissen. Die Schätzregeln (§ 13 Abs. 1, § 15 Abs. 1, § 16 Abs. 2) sind eigene Funktionen mit eigenen Sätzen; der Wert eines Falls wird nicht aus ihnen berechnet, sondern eingegeben. Eine sachkundige Schätzung, die Verarbeitung von Prämien, wiederkehrenden Aufträgen und Organisationseinheiten (§ 13 Abs. 2 und 4, § 15 Abs. 2 und 3, § 16 Abs. 1 und 3 und 4) ist nur dokumentiert.
- Vorausgesetzt ist ein öffentlicher Auftraggeber, der nach dem 2. Teil des BVergG 2018 vergibt. Sektorenauftraggeber (§ 185, eigene Schwellenwerte), Konzessionen (BVergGKonz 2018), Aufträge nach dem BVergGVS 2012 und die Ausnahmen vom Geltungsbereich sind nicht modelliert; für sie wäre ein "sicheres" Ergebnis falsch.
- Als unbelegt führbar sind die Auftraggeberkategorie und die Einstufung nach Anhang XVI (`Evidence`) sowie der Wert (Intervall). Auftragsart, Stichtag, Loswerte und Losauswahl gehen als feste Werte ein.
- Der Stichtag für den Schwellenwert wird mit dem Zeitpunkt der Schätzung nach § 13 Abs. 3 gleichgesetzt. Das ist Lesart: § 13 Abs. 3 regelt den Zeitpunkt der Wertermittlung, nicht ausdrücklich den des Schwellenwerts.
- Die Beträge einer Kundmachung gelten im Modell ab dem in ihr genannten Anwendungstag, nicht ab ihrem Inkrafttreten. BGBl. II Nr. 214/2026 ist im RIS mit Inkrafttreten 21.7.2026 geführt und nennt die Anwendung ab 1.1.2026; das Modell rechnet ab 1.1.2026 mit 140 000 statt 143 000 Euro.
- Wettbewerbe (§ 12 Abs. 2 und 3), die Einschränkung für das Bundesministerium für Landesverteidigung (Anhang IV), die Wahl des Vergabeverfahrens und das Übergangsrecht der Novellen sind nicht Teil des Modells.
- Die Beträge stammen aus der konsolidierten Fassung im RIS mit ihren Fußnoten. Die Kundmachungen sind in der konsolidierten RIS-Fassung archiviert, nicht in der authentischen Fassung des Bundesgesetzblatts II; die Fußnoten 2 und 3 nennen ihre Organe nicht.

## Nachweise

Die Ergebnisse aller Fälle und Lose sind durch `decide` geprüft (`cases_checked`, `lot_cases_checked`, `lease_cases_checked`, `certificate_cases_checked`, `signature_cases_checked`, `deadline_cases_checked`, `suitability_cases_checked`). Die allgemeinen Sätze über Schwellenwerte, Bereich, Auswertung, Lose und Schätzung sind bewiesen; das Axiomprotokoll weist nur `propext`, `Quot.sound` und `Classical.choice` aus. Die Quellenbindung prüft ein Skript: Fundstelle jeder Aussage im XML, Betrag und Stichtag jedes Tabelleneintrags im Wortlaut, Regel- und Fallbezug jeder Aussagen gegen den Bericht.

Die Schwellenwert-Tabelle ist zusätzlich in Lean selbst an den Wortlaut gebunden (`Wortlaut.lean`): Der Text der zwölf Fußnoten, der vier Kundmachungen und der vier Ziffern steht dort als Zeichenkette; Lean liest Stichtag und Betrag daraus, und die Sätze `kundmachungen_from_footnotes`, `kundmachungen_from_notices` und `statutory_from_text` zeigen, dass die gelesenen Zeilen der Tabelle gleichen. Ein Skript prüft, dass die Zeichenketten dem Manifest gleichen. Welche Fußnote zu welcher Ziffer gehört, steht nicht im Zitat und bleibt Lesart.

Als Gegenprobe gibt es eine zweite Schwellenwert-Funktion, die nur auf das Jahr des Stichtags sieht (`centralByYear`, `otherByYear`, `worksByYear`); für jeden gültigen Tag stimmt sie mit der ersten überein (`central_eq_byYear`, `other_eq_byYear`, `works_eq_byYear`). Außerhalb von Lean rechnet `scripts/gegenprobe.py` Tabelle, Fälle und Lose aus den Quellausschnitten des Manifests nach und vergleicht mit den Ergebnissen aus Lean. Beide Fassungen stammen von derselben Hand; eine gemeinsame falsche Lesart findet die Gegenprobe nicht.
