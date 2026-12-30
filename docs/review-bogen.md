# Review-Bogen: Lesarten für die juristische Durchsicht

Stand: 30. Dezember 2026. Dieser Bogen listet jede Stelle, an der das Modell den Gesetzestext auslegt oder eine Annahme trifft. Er ist die Vorlage für eine Durchsicht durch eine Juristin oder einen Juristen; eine solche Durchsicht hat bisher nicht stattgefunden.

**So ist der Bogen zu lesen:** Der Wortlaut ist wörtlich aus dem archivierten RIS-Dokument übernommen; ein Skript prüft bei jedem Gesamtlauf, dass er mit dem Quellenmanifest übereinstimmt. Unter jedem Punkt steht, was das Modell daraus macht, welche andere Lesart wir sehen, und was davon abhängt. Der Lean-Beweis sichert nur, dass das Modell unter der angegebenen Lesart richtig rechnet.

**Was wir erbitten:** je Punkt ein Ergebnis (zutreffend, anders zu lesen, strittig), möglichst mit Beleg aus Kommentar oder Rechtsprechung. Rückmeldungen nimmt das [Issue-Verzeichnis](https://github.com/devskale/lean4austrianlaw/issues) entgegen.

L1 bis L13 betreffen die Schwellenwerte: L2, L3, L5 und L6 entscheiden Fälle, L9 bis L11 betreffen nur die Beispiele zur Schätzung. L14 bis L16 betreffen die Mindestbefristung im Mietrecht, L17 bis L20 das Datum von Eignungsnachweisen im Vergaberecht, L21 und L22 Signatur und Unterschrift, L23 bis L35 strittige Punkte der Eignungsprüfung, L36 und L37 angebotene Produkte und Datenblätter, L38 andere Nachweiswege, L39 die Unterschrift bei gemeinsamer Vertretung, L40 bis L42 Stillhaltefrist, Zuschlag und Antragsfristen.

## L1. „mindestens“ und „nicht erreicht“

§ 12 BVergG 2018 Abs. 1 Satz 1, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.1.1.above-threshold-is-ober]: „Verfahren von öffentlichen Auftraggebern zur Vergabe von Aufträgen erfolgen im Oberschwellenbereich, wenn der geschätzte Auftragswert“

§ 12 BVergG 2018 Abs. 1 Z 4, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.1.z4.works-threshold]: „bei Bauaufträgen mindestens 5 548 000 Euro“

§ 12 BVergG 2018 Abs. 3 Satz 1, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.3.below-threshold-is-unter]: „Verfahren von öffentlichen Auftraggebern zur Vergabe von Aufträgen erfolgen im Unterschwellenbereich, wenn der geschätzte Auftragswert die in Abs. 1 genannten Beträge nicht erreicht.“

- **Unsere Lesart:** Ein Auftragswert genau in Höhe des Schwellenwerts liegt im Oberschwellenbereich; ein Euro darunter im Unterschwellenbereich. Beide Bereiche schließen einander aus und decken jeden Wert ab.
- **Andere mögliche Lesart:** Keine ersichtlich.
- **Auswirkung:** Betrifft jeden Fall an der Grenze.
- **In Lean:** `range`, `range_at_threshold`, `range_one_below`, `range_exclusive`.
- **Frage an die Durchsicht:** Ist das Verhältnis von Abs. 1 und Abs. 3 damit vollständig beschrieben?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L2. Geltender Betrag aus Fußnote und Kundmachung

§ 12 BVergG 2018 Abs. 1 Z 1, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.1.z1.central-supply-and-service-threshold]: „bei Liefer- und Dienstleistungsaufträgen, die von in Anhang III genannten öffentlichen Auftraggebern vergeben werden, mindestens 144 000 Euro“

§ 12 BVergG 2018 Fußnote, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.fn.anm1-2026]: „gemäß K, BGBl. II Nr. 214/2026, ab 1.1.2026: 140 000 Euro“

§ 1 KSchw 2026 Abs. 1 Satz 1, RIS-Dokument `NOR40279933`:

Wortlaut [kschw2026.1.1.z1-amount]: „140 000 Euro“

- **Unsere Lesart:** Der Gesetzestext nennt den Betrag von 2018. Maßgeblich ist der Betrag der letzten am Stichtag anzuwendenden Kundmachung; vor dem 1.1.2020 gilt der Betrag des Gesetzestextes.
- **Andere mögliche Lesart:** Der Betrag im Gesetzestext gilt, bis das Gesetz selbst geändert wird; die Kundmachung hätte dann nur mitteilenden Charakter.
- **Auswirkung:** Alle Schwellenwerte ab 2020. Mit der anderen Lesart wären sämtliche Fälle ab 2020 mit 144 000, 221 000 und 5 548 000 Euro zu rechnen.
- **In Lean:** `kundmachungen`, `lookup`, `centralThreshold`; Grenztage in `central_2019` bis `works_2026`.
- **Frage an die Durchsicht:** Auf welcher Rechtsgrundlage ersetzen die kundgemachten Beträge jene des Gesetzestextes, und ist die Fußnote der konsolidierten Fassung dafür eine taugliche Quelle?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L3. Anwendungstag der Kundmachung, nicht ihr Kundmachungstag

§ 1 KSchw 2026 Abs. 2 Satz 1, RIS-Dokument `NOR40279933`:

Wortlaut [kschw2026.1.2.applicable-from]: „ab 1. Jänner 2026 anzuwenden“

- **Unsere Lesart:** Die Beträge gelten ab dem Tag, den die Kundmachung nennt. BGBl. II Nr. 214/2026 ist am 21.7.2026 kundgemacht und nach ihrem Wortlaut ab 1.1.2026 anzuwenden; das Modell rechnet ab 1.1.2026 mit 140 000 Euro statt 143 000 Euro.
- **Andere mögliche Lesart:** Für Verfahren, die zwischen 1.1.2026 und 21.7.2026 eingeleitet wurden, gilt noch der alte Betrag, weil der neue nicht kundgemacht war.
- **Auswirkung:** Liefer- und Dienstleistungsaufträge der in Anhang III genannten Auftraggeber zwischen 140 000 und 142 999 Euro mit Stichtag in diesem Zeitraum: nach dem Modell Oberschwellenbereich, nach der anderen Lesart Unterschwellenbereich. Entsprechend bei Z 3 und Z 4.
- **In Lean:** `kundmachungen` (Eintrag 1.1.2026), Fall `Z1-2026-143k`.
- **Frage an die Durchsicht:** Welcher Betrag galt für Verfahren, die im ersten Halbjahr 2026 eingeleitet wurden? Die Angaben zu Kundmachungs- und Anwendungstag haben wir dem RIS-Dokument entnommen; bitte auch diese prüfen.

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L4. Stichtag des Schwellenwerts

§ 13 BVergG 2018 Abs. 3 Satz 2, RIS-Dokument `NOR40206714`:

Wortlaut [bvergg2018.13.3.relevant-moment]: „Maßgeblicher Zeitpunkt für die Ermittlung ist der Zeitpunkt der Einleitung des Vergabeverfahrens durch den öffentlichen Auftraggeber.“

§ 13 BVergG 2018 Abs. 3 Satz 3, RIS-Dokument `NOR40206714`:

Wortlaut [bvergg2018.13.3.prior-notice]: „Bei Vergabeverfahren mit vorheriger Bekanntmachung ist dies der Zeitpunkt der Absendung der Bekanntmachung“

§ 13 BVergG 2018 Abs. 3 Satz 3, RIS-Dokument `NOR40206714`:

Wortlaut [bvergg2018.13.3.no-prior-notice]: „bei Vergabeverfahren ohne vorherige Bekanntmachung die erste nach außen in Erscheinung tretende Entscheidung“

- **Unsere Lesart:** Der Schwellenwert wird zu demselben Zeitpunkt bestimmt wie der geschätzte Auftragswert: bei Einleitung des Verfahrens.
- **Andere mögliche Lesart:** § 13 Abs. 3 regelt nur den Zeitpunkt der Wertermittlung; der Schwellenwert könnte sich nach einem anderen Zeitpunkt richten, etwa nach Übergangsrecht.
- **Auswirkung:** Verfahren, die über einen Jahreswechsel mit Betragsänderung laufen.
- **In Lean:** `relevantDate`; der Stichtag `on` eines Falls.
- **Frage an die Durchsicht:** Ist der Zeitpunkt nach § 13 Abs. 3 auch für den anzuwendenden Schwellenwert maßgeblich?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L5. Dienstleistungen gemäß Anhang XVI

§ 12 BVergG 2018 Abs. 1 Z 2, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.1.z2.social-services-threshold]: „bei Dienstleistungsaufträgen gemäß Anhang XVI mindestens 750 000 Euro beträgt“

§ 12 BVergG 2018 Abs. 1 Z 3, RIS-Dokument `NOR40206713`:

Wortlaut [bvergg2018.12.1.z3.other-supply-and-service-threshold]: „bei allen übrigen Liefer- und Dienstleistungsaufträgen mindestens 221 000 Euro“

- **Unsere Lesart:** Für Dienstleistungen gemäß Anhang XVI gilt allein der Betrag der Z 2, unabhängig davon, ob der Auftraggeber in Anhang III genannt ist. Der Betrag von 750 000 Euro ändert sich nicht mit den Kundmachungen.
- **Andere mögliche Lesart:** Z 1 gilt für in Anhang III genannte Auftraggeber auch bei Dienstleistungen gemäß Anhang XVI.
- **Auswirkung:** Dienstleistungen gemäß Anhang XVI zwischen 140 000 und 749 999 Euro bei in Anhang III genannten Auftraggebern.
- **In Lean:** `serviceCandidates`, `socialServicesThreshold`; Fälle `S-2026-750k`, `SXVI?-2026-300k`.
- **Frage an die Durchsicht:** Geht Z 2 der Z 1 vor, und ist der Betrag der Z 2 tatsächlich von den Kundmachungen unberührt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L6. 20-%-Grenze bei Losen: welche Lose zählen

§ 14 BVergG 2018 Abs. 3 Satz 2, RIS-Dokument `NOR40206715`:

Wortlaut [bvergg2018.14.3.works-small-lot-exception]: „Dies gilt nicht für jene Lose, deren geschätzter Auftragswert weniger als 1 Million Euro beträgt, sofern der kumulierte Wert der vom öffentlichen Auftraggeber ausgewählten Lose 20% des kumulierten Wertes aller Lose nicht übersteigt.“

- **Unsere Lesart:** Gegen die 20-%-Grenze zählen nur die ausgewählten Lose unter der Losgrenze. Ein ausgewähltes Los in Höhe oder über der Losgrenze zählt nicht mit und hindert die Ausnahme für die kleinen Lose nicht.
- **Andere mögliche Lesart:** Jedes vom Auftraggeber ausgewählte Los zählt, auch eines über der Losgrenze (strenge Lesart).
- **Auswirkung:** Bewiesen: Die Lesarten weichen nur ab, wenn ein ausgewähltes Los die Losgrenze erreicht, und nur in eine Richtung (die strenge Lesart führt häufiger in den Oberschwellenbereich). Grenzfall: ausgewählte Lose von 100 000 und 50 000 Euro neben einem nicht ausgewählten von 350 000 Euro.
- **In Lean:** `selectedTotal` (Modell), `lotRangeStrict` (strenge Lesart), `lot_readings_differ`, `lotRange_unter_of_strict`, `selectedTotal_eq_strict`.
- **Frage an die Durchsicht:** Welche Lesart trifft zu? Gilt dasselbe für § 15 Abs. 4 und § 16 Abs. 5?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L7. „20% … nicht übersteigt“ und „weniger als“

§ 15 BVergG 2018 Abs. 4 Satz 2, RIS-Dokument `NOR40276039`:

Wortlaut [bvergg2018.15.4.supply-small-lot-exception]: „Dies gilt nicht für jene Lose, deren geschätzter Auftragswert weniger als 80 000 Euro beträgt, sofern der kumulierte Wert der vom öffentlichen Auftraggeber ausgewählten Lose 20% des kumulierten Wertes aller Lose nicht übersteigt.“

- **Unsere Lesart:** Genau 20 % sind zulässig; gerechnet wird ohne Rundung (fünffacher ausgewählter Wert höchstens gleich dem Gesamtwert). Ein Los genau in Höhe der Losgrenze (80 000 Euro, bei Bauaufträgen 1 Million Euro) ist nicht begünstigt.
- **Andere mögliche Lesart:** Keine ersichtlich.
- **Auswirkung:** Grenzfälle der Losregel.
- **In Lean:** `selectionAdmissible`, `lotLimit`, `selectionAdmissible_at_twenty_percent`, `lotRange_at_limit_not_excepted`; Losfälle `L-L-2026`, `L-B-2026-limit`.
- **Frage an die Durchsicht:** Ist der Bezugswert der 20 % der kumulierte Wert aller Lose einschließlich der ausgewählten?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L8. Lose bei ungeklärter Auftraggeberkategorie und bei Anhang XVI

§ 15 BVergG 2018 Abs. 4 Satz 1, RIS-Dokument `NOR40276039`:

Wortlaut [bvergg2018.15.4.supply-lots-above]: „Erreicht oder übersteigt der kumulierte Wert der Lose die in § 12 Abs. 1 Z 1 oder 3 genannten Schwellenwerte, so gelten die Bestimmungen dieses Bundesgesetzes für die Vergabe von Lieferaufträgen im Oberschwellenbereich für die Vergabe aller Lose.“

§ 16 BVergG 2018 Abs. 5 Satz 1, RIS-Dokument `NOR40276040`:

Wortlaut [bvergg2018.16.5.service-lots-above]: „Erreicht oder übersteigt der kumulierte Wert der Lose die in § 12 Abs. 1 Z 1 bis 3 genannten Schwellenwerte, so gelten die Bestimmungen dieses Bundesgesetzes für die Vergabe von Dienstleistungsaufträgen im Oberschwellenbereich für die Vergabe aller Lose.“

- **Unsere Lesart:** Maßgeblich ist der Schwellenwert, der für den Gesamtauftrag gilt. Ist die Auftraggeberkategorie oder die Einstufung nach Anhang XVI ungeklärt, bleibt ein Los offen, sobald die in Betracht kommenden Schwellenwerte zu verschiedenen Ergebnissen führen.
- **Andere mögliche Lesart:** „die in § 12 Abs. 1 Z 1 oder 3 genannten Schwellenwerte“ könnte als der jeweils niedrigere Wert gelesen werden.
- **Auswirkung:** Losfälle mit Gesamtwert zwischen den Schwellenwerten.
- **In Lean:** `lotCandidates`, `lotFinding`, `lotFinding_sound`; Losfälle `L-L?-2026`, `L-L?-2026-mid`, `L-S-2026`.
- **Frage an die Durchsicht:** Ist mit „Z 1 oder 3“ und „Z 1 bis 3“ der im Einzelfall einschlägige Schwellenwert gemeint?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L9. Leasing, Miete, Pacht, Ratenkauf

§ 15 BVergG 2018 Abs. 1 Z 1, RIS-Dokument `NOR40276039`:

Wortlaut [bvergg2018.15.1.z1.short-term]: „bei befristeten Aufträgen mit einer Laufzeit von höchstens zwölf Monaten der geschätzte Gesamtbetrag der während der Vertragsdauer voraussichtlich zu leistenden Entgelte“

§ 15 BVergG 2018 Abs. 1 Z 2, RIS-Dokument `NOR40276039`:

Wortlaut [bvergg2018.15.1.z2.long-term]: „bei befristeten Aufträgen mit einer Laufzeit von mehr als zwölf Monaten der geschätzte Gesamtbetrag der während der Vertragsdauer voraussichtlich zu leistenden Entgelte einschließlich des geschätzten Restwertes“

§ 15 BVergG 2018 Abs. 1 Z 3, RIS-Dokument `NOR40276039`:

Wortlaut [bvergg2018.15.1.z3.open-ended]: „bei unbefristeten Aufträgen oder bei unklarer Vertragsdauer das 48fache des voraussichtlich zu leistenden Monatsentgeltes“

- **Unsere Lesart:** Bis einschließlich zwölf Monaten zählen die Entgelte; ab mehr als zwölf Monaten zusätzlich der Restwert; unbefristet oder bei unklarer Dauer das 48-Fache des Monatsentgelts.
- **Andere mögliche Lesart:** Keine ersichtlich.
- **Auswirkung:** Nur die Beispiele zur Schätzung; die Schätzregeln fließen nicht in die Fallwerte ein.
- **In Lean:** `rentalValue`, `rental_residual`.
- **Frage an die Durchsicht:** Ist die Abgrenzung bei genau zwölf Monaten richtig gesetzt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L10. Dienstleistungen ohne Gesamtpreis

§ 16 BVergG 2018 Abs. 2 Z 1, RIS-Dokument `NOR40276040`:

Wortlaut [bvergg2018.16.2.z1.short-term]: „bei befristeten Aufträgen mit einer Laufzeit von höchstens 48 Monaten der geschätzte Gesamtwert für die Laufzeit des Vertrages“

§ 16 BVergG 2018 Abs. 2 Z 2, RIS-Dokument `NOR40276040`:

Wortlaut [bvergg2018.16.2.z2.long-term]: „bei unbefristeten Aufträgen oder Aufträgen mit einer Laufzeit von mehr als 48 Monaten das 48fache des zu leistenden Monatsentgeltes“

- **Unsere Lesart:** Bis einschließlich 48 Monaten zählt der Gesamtwert der Laufzeit; darüber und unbefristet das 48-Fache des Monatsentgelts.
- **Andere mögliche Lesart:** Keine ersichtlich.
- **Auswirkung:** Nur die Beispiele zur Schätzung.
- **In Lean:** `serviceValue`, `service_term_value`.
- **Frage an die Durchsicht:** Ist die Abgrenzung bei genau 48 Monaten richtig gesetzt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L11. Optionen und Vertragsverlängerungen

§ 13 BVergG 2018 Abs. 1 Satz 1, RIS-Dokument `NOR40206714`:

Wortlaut [bvergg2018.13.1.total-without-vat]: „der Gesamtwert ohne Umsatzsteuer, der vom öffentlichen Auftraggeber voraussichtlich zu zahlen ist“

§ 13 BVergG 2018 Abs. 1 Satz 2, RIS-Dokument `NOR40206714`:

Wortlaut [bvergg2018.13.1.options-and-extensions]: „einschließlich aller Optionen und etwaiger Vertragsverlängerungen, die in der Ausschreibung ausdrücklich vorgesehen werden sollen, zu berücksichtigen“

- **Unsere Lesart:** Der geschätzte Auftragswert ist die Summe aus Grundwert, Optionen und ausdrücklich vorgesehenen Verlängerungen, jeweils ohne Umsatzsteuer.
- **Andere mögliche Lesart:** Keine ersichtlich.
- **Auswirkung:** Nur das Beispiel `total`.
- **In Lean:** `estimatedTotal`.
- **Frage an die Durchsicht:** Fehlt ein Bestandteil, der stets einzurechnen ist (etwa Prämien nach § 13 Abs. 2, die wir nur dokumentiert haben)?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L12. Anwendungsbereich: öffentlicher Auftraggeber nach dem 2. Teil

Kein einzelnes Zitat; es geht um den Anwendungsbereich des Modells.

- **Unsere Lesart:** Das Modell setzt einen öffentlichen Auftraggeber im klassischen Bereich voraus. Sektorenauftraggeber (§ 185), Konzessionen (BVergGKonz 2018), Aufträge nach dem BVergGVS 2012, Wettbewerbe (§ 12 Abs. 2) und die Einschränkung für das Bundesministerium für Landesverteidigung sind nicht modelliert.
- **Andere mögliche Lesart:** Entfällt; es ist eine Abgrenzung, keine Auslegung.
- **Auswirkung:** Für diese Bereiche liefert das Modell keine Aussage; es prüft die Voraussetzung nicht selbst.
- **In Lean:** Als Annahme in `Report.scope`, nicht als Eingabe des Falls.
- **Frage an die Durchsicht:** Gibt es weitere Ausnahmen oder Sonderregime, die bei der Frage Ober- oder Unterschwellenbereich vorab zu prüfen sind?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L13. Umgang mit ungeklärten Tatsachen

Kein einzelnes Zitat; es geht um den Anwendungsbereich des Modells.

- **Unsere Lesart:** Ist die Auftraggeberkategorie oder die Einstufung nach Anhang XVI ungeklärt oder strittig, oder ist der Wert nur als Spanne bekannt, gilt ein Ergebnis nur dann als sicher, wenn es für jede Möglichkeit gleich lautet. Sonst bleibt es offen und nennt die Lücke.
- **Andere mögliche Lesart:** Im Zweifel den strengeren Bereich (Oberschwellenbereich) annehmen.
- **Auswirkung:** Fünf der 36 Fälle und zwei der 33 Lose bleiben offen.
- **In Lean:** `assess`, `assess_certain_ober_iff`, `assess_certain_unter_iff`, `assess_open_witness`.
- **Frage an die Durchsicht:** Ist „offen“ die richtige Auskunft, oder verlangt die Praxis eine Vermutungsregel?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L14. Mindestbefristung bei Wohnungen: fünf oder drei Jahre

§ 29 MRG Abs. 1 Z 3 lit. b, RIS-Dokument `NOR40273695`:

Wortlaut [mrg.29.1.z3.b.minimum]: „bei Wohnungen die ursprünglich vereinbarte Vertragsdauer oder die Verlängerung der Vertragsdauer (Abs. 4) jeweils mindestens fünf Jahre oder, sofern der Vermieter zum Zeitpunkt der Befristung kein Unternehmer im Sinn des Konsumentenschutzgesetzes, BGBl. Nr. 140/1979, in der jeweils geltenden Fassung war, mindestens drei Jahre beträgt“

§ 29 MRG Abs. 3 lit. a, RIS-Dokument `NOR40273695`:

Wortlaut [mrg.29.3.a.indefinite]: „Mietverträge auf bestimmte Zeit, deren Ablauf wegen eines Verstoßes gegen die Regelungen des Abs. 1 Z 3 oder des Abs. 4 nicht durchgesetzt werden kann, gelten als auf unbestimmte Zeit abgeschlossen oder erneuert.“

- **Unsere Lesart:** Fünf Jahre gelten, wenn der Vermieter bei Vereinbarung der Befristung Unternehmer im Sinn des KSchG war, sonst drei. Gerechnet wird in vollen Monaten (60 und 36). Wird die Frist oder die Schriftform verfehlt, gilt der Vertrag als unbefristet. Bei Geschäftsräumen gibt es keine Mindestdauer.
- **Andere mögliche Lesart:** Keine zur Frist. Ob ein privater Vermieter Unternehmer ist, prüft das Modell nicht; das ist Tatfrage mit eigener Rechtsprechung.
- **Auswirkung:** Alle Mietfälle; `M-U?-2026-48` bleibt wegen dieser Frage offen.
- **In Lean:** `minimumMonths`, `effect`, `entrepreneur_decisive_iff`.
- **Frage an die Durchsicht:** Kommt es bei mehreren Vermietern oder beim Eigentümerwechsel auf eine andere Person an? Gibt es Mietverträge über Wohnungen, für die § 29 gilt, die Mindestdauer aber nicht?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L15. Übergang zum neuen Recht am 1.1.2026

§ 49k MRG Abs. 4, RIS-Dokument `NOR40273697`:

Wortlaut [mrg.49k.4.new-law]: „ist auf Mietverträge anzuwenden, die nach dem 31. Dezember 2025 geschlossen oder vertraglich oder gesetzlich erneuert werden“

§ 49k MRG Abs. 4, RIS-Dokument `NOR40273697`:

Wortlaut [mrg.49k.4.old-law]: „für vor dem 1. Jänner 2026 vereinbarte Befristungen bleibt die bisherige Rechtslage weiter anwendbar“

- **Unsere Lesart:** Maßgeblich ist der Tag, an dem die Befristung vereinbart wurde, nicht der Beginn der Miete. Ein am 31.12.2025 geschlossener Vertrag mit Mietbeginn 2026 fällt unter das alte Recht. Eine vertragliche Verlängerung ab 1.1.2026 fällt unter das neue, auch bei einem alten Vertrag.
- **Andere mögliche Lesart:** Keine ersichtlich.
- **Auswirkung:** Fälle `M-U-2025-36` und `M-U-2026-36` (ein Tag Unterschied), `M-U-2026-verl-36`.
- **In Lean:** `reformDate`, `newLaw`, `transition_exact`.
- **Frage an die Durchsicht:** Welcher Tag zählt, wenn die Parteien an verschiedenen Tagen unterschreiben?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L16. Gesetzliche Erneuerung alter Verträge nach dem 31.12.2025

§ 29 MRG Abs. 3 lit. b, RIS-Dokument `NOR40273695`:

Wortlaut [mrg.29.3.b.statutory-renewal]: „gelten einmalig als auf fünf Jahre oder, sofern der Vermieter kein Unternehmer im Sinn des Konsumentenschutzgesetzes ist, als auf drei Jahre erneuert“

§ 29 MRG Abs. 3 lit. b in der bis 31.12.2025 geltenden Fassung, RIS-Dokument `NOR40105102`:

Wortlaut [mrg2009.29.3.b.statutory-renewal]: „gelten einmalig als auf drei Jahre erneuert“

- **Unsere Lesart:** Läuft ein vor 2026 befristeter Vertrag nach dem 31.12.2025 ab und wird er weder verlängert noch aufgelöst, zählt der Tag der Erneuerung: Bei einem Unternehmer als Vermieter verlängert er sich um fünf Jahre. § 49k Abs. 4 nennt die gesetzliche Erneuerung ausdrücklich.
- **Andere mögliche Lesart:** Der zweite Halbsatz des § 49k Abs. 4 belässt es für „vor dem 1. Jänner 2026 vereinbarte Befristungen“ bei der bisherigen Rechtslage; dann wären es drei Jahre.
- **Auswirkung:** Alle vor 2026 befristeten Verträge mit Unternehmern, die ab 2026 stillschweigend weiterlaufen. Kein Fall rechnet damit, nur die Funktion.
- **In Lean:** `statutoryRenewalMonths`, `statutory_renewal_eq_minimum`.
- **Frage an die Durchsicht:** Gibt es dazu Entscheidungen? Nach dem Wortlaut gilt die gesetzliche Erneuerung auch für Geschäftsräume; trifft das zu?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L17. Höchstalter: Zählweise am Monatsende

§ 67 BVergG 2018, RIS-Dokument `NOR40206768`:

Wortlaut [bvergg2018.67.regulation-1182-71]: „findet auf Fristen die Verordnung (EWG, EURATOM) Nr. 1182/71 zur Festlegung der Regeln für die Fristen, Daten und Termine, ABl. Nr. L 124 vom 08.06.1971 S. 1, Anwendung“

- **Unsere Lesart:** Beide Zählweisen sind codiert. Rückwärts: Der Ausstellungstag darf nicht vor dem Tag liegen, der die Monate vor dem Bezugstag liegt. Vorwärts: Die Monate ab dem Ausstellungstag dürfen am Bezugstag nicht abgelaufen sein. Genau sechs Monate sind nicht „älter als“ sechs Monate.
- **Andere mögliche Lesart:** Die Verlängerung einer Frist, die an einem Samstag, Sonntag oder Feiertag endet (Art. 3 Abs. 4 der Verordnung), ist nicht codiert. Sie käme nur bei Vorwärtszählung in Betracht. Offen ist auch, ob ein Höchstalter überhaupt eine „Frist“ im Sinn des § 67 ist.
- **Auswirkung:** Nur am Monatsende, etwa am 31.8.2026: Ein Nachweis vom 28.2.2026 ist rückwärts gezählt rechtzeitig, vorwärts nicht. Fall `N-SR-Monatsende` bleibt offen.
- **In Lean:** `withinMonths`, `counting_irrelevant`, `counting_differs`, `Date.le_plusMonths_iff`.
- **Frage an die Durchsicht:** Ist ein Höchstalter eine Frist nach der Verordnung 1182/71, und welche Zählweise folgt daraus?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L18. Bezugstag der sechs Monate

§ 81 BVergG 2018 Abs. 2, RIS-Dokument `NOR40215340`:

Wortlaut [bvergg2018.81.2.six-months]: „Diese Auskunft darf nicht älter als sechs Monate sein.“

§ 82 BVergG 2018 Abs. 3, RIS-Dokument `NOR40276066`:

Wortlaut [bvergg2018.82.3.six-months]: „Diese Auskünfte dürfen nicht älter als sechs Monate sein.“

- **Unsere Lesart:** Das Gesetz sagt nicht, an welchem Tag die Auskunft höchstens sechs Monate alt sein darf. Codiert sind der Eignungszeitpunkt, der Tag der Prüfung und der Tag des Zuschlags. Die Frist trifft nur Auskünfte, die der Auftraggeber selbst einholt; für Nachweise der Bieter nennt das Gesetz kein Höchstalter. Das bestätigen die Erläuterungen (RV 69 BlgNR 26. GP zu §§ 81 und 82): Der Auftraggeber hat bekanntzugeben, wie alt Nachweise sein dürfen.
- **Andere mögliche Lesart:** Die sechs Monate als allgemeiner Maßstab für alle Nachweise. Dafür sehen wir keinen Anhalt.
- **Auswirkung:** Fall `N-VS-Bezugstag` bleibt offen. Bei Direktvergaben gelten die §§ 78 bis 87 nicht (§ 46 Abs. 1, § 47 Abs. 1), die sechs Monate daher auch nicht.
- **In Lean:** `statutoryMonths`, `statutory_limit_iff`, `AgeDay`, `no_limit_never_too_old`.
- **Frage an die Durchsicht:** Auf welchen Tag stellt die Praxis ab?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L19. Nachweis nach dem maßgeblichen Tag ausgestellt

§ 79 BVergG 2018 Abs. 1 Z 1, RIS-Dokument `NOR40276064`:

Wortlaut [bvergg2018.79.1.z1.open]: „beim offenen Verfahren zum Zeitpunkt der Angebotsöffnung“

§ 79 BVergG 2018 Abs. 2, RIS-Dokument `NOR40276064`:

Wortlaut [bvergg2018.79.2.reliability-and-capacity]: „Abweichend von Abs. 1 muss die Eignung hinsichtlich der Zuverlässigkeit und Leistungsfähigkeit gemäß § 80 Abs. 1 Z 2 bis 4“

§ 79 BVergG 2018 Abs. 2 Z 1, RIS-Dokument `NOR40276064`:

Wortlaut [bvergg2018.79.2.z1.submission-period]: „spätestens zum Zeitpunkt des Ablaufes der für die Vorlage oder Vervollständigung von Nachweisen gemäß § 80 Abs. 3 gesetzten Frist“

§ 376 BVergG 2018 Abs. 6 (zu BGBl. I Nr. 8/2026) Z 5 lit. a, RIS-Dokument `NOR40276156`:

Wortlaut [bvergg2018.376.6.z5.a.initiated]: „Bereits eingeleitete Vergabeverfahren sind nach der zum Zeitpunkt der Einleitung des jeweiligen Vergabeverfahrens geltenden Rechtslage zu Ende zu führen.“

- **Unsere Lesart:** Zwei Lesarten sind codiert. Streng: Schon das spätere Datum schadet; so BVwG 19.2.2020, W187 2227326-2 (unter Berufung auf VwGH 24.2.2010, 2005/04/0253). Nach dem Inhalt: Der Nachweis genügt, wenn er den Zustand am maßgeblichen Tag belegt; so LVwG Steiermark 24.9.2014, LVwG 443.15-4395/2014, das dieselbe Entscheidung des VwGH anders liest. Alle drei Entscheidungen haben wir im RIS gelesen. Der VwGH fragt, ob der Auftraggeber „auf Grund der nachgereichten Unterlage davon ausgehen“ konnte, dass die Leistungsfähigkeit schon am Tag der Öffnung bestand; bei einer später datierten Bankerklärung ohne Aussage dazu verneint er das. Belegt der Nachweis den Tag nicht, scheidet er nach beiden Lesarten aus.
- **Für die strenge Lesart bei Strafregisterbescheinigungen:** Nach den Erläuterungen zur Novelle 2026 (302 BlgNR 28. GP, zu § 79) vermag eine später datierte Bescheinigung die Zuverlässigkeit zum davorliegenden Zeitpunkt nicht zu belegen; deshalb wurde § 79 Abs. 2 geschaffen. Ebenso BVwG 4.5.2018, W138 2188714-2. BVwG 14.9.2021, W187 2244216-1, räumt ein, dass frühere und spätere Auskünfte zusammen eine Aussage erlauben können, hält diese Prüfung dem Auftraggeber aber nicht für zumutbar, wenn verschiedene Tilgungsfristen in Betracht kommen.
- **Seit 1.3.2026:** Für Zuverlässigkeit und Leistungsfähigkeit kann der maßgebliche Tag nach § 79 Abs. 2 später liegen (Fristende nach § 80 Abs. 3, Datenbankabfrage, Ende der Frist zur Mängelbehebung). Das gilt nicht für die Befugnis und nicht für vorher eingeleitete Verfahren. Dass die Auskunft nach § 81 Abs. 2 wie die Befugnis behandelt wird, folgt aus ihrer Stellung in § 81.
- **Auswirkung:** Fälle `N-SR-spät-alt`, `N-SR-spät-neu`, `N-SR-spät-Frist`, `N-BF-spät`, `N-BF-spät-Inhalt`, `E-N-spät` bis `E-N-spät-neu`. Das Modell prüft nicht, ob die Eignung später wieder verloren ging; nach den Erläuterungen darf sie das nicht.
- **In Lean:** `decisiveDay`, `authorization_never_deferred`, `old_law_never_deferred`, `late_without_content_fails`, `late_old_law_never_certain`.
- **Frage an die Durchsicht:** Welche Ansicht hat sich durchgesetzt? Entfallen beim Fristende nach § 79 Abs. 2 die Bedenken gegen spätere Nachweise ganz?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L20. „letztgültig“

§ 82 BVergG 2018 Abs. 2 Z 4, RIS-Dokument `NOR40276066`:

Wortlaut [bvergg2018.82.2.z4.latest-social-insurance]: „die letztgültige Kontobestätigung bzw. Unbedenklichkeitsbescheinigung des zuständigen Sozialversicherungsträgers“

§ 82 BVergG 2018 Abs. 2 Z 4, RIS-Dokument `NOR40276066`:

Wortlaut [bvergg2018.82.2.z4.latest-tax-arrears]: „die letztgültige Rückstandsbescheinigung gemäß § 229a der Bundesabgabenordnung“

- **Unsere Lesart:** Gesetz und Erläuterungen erklären den Begriff nicht. Codiert sind zwei Lesarten: die zuletzt ausgestellte Bescheinigung, oder eine, deren Inhalt am maßgeblichen Tag noch zutrifft.
- **Andere mögliche Lesart:** „Letztgültig“ verlangt, dass die Bescheinigung selbst eine Erklärung des Trägers ist. Nach BVwG 27.1.2020, W273 2226338-2, ist ein Kontoauszug über einen vom Unternehmer gewählten Zeitraum keine „letztgültige Kontobestätigung“. Das betrifft den Inhalt und ist nicht modelliert.
- **Auswirkung:** Fälle `N-SV-überholt` und `N-RB-ungeklärt` bleiben offen. Ein Alter in Monaten folgt aus dem Wort nicht, eine Geltung in die Zukunft auch nicht.
- **In Lean:** `requiresLatest`, `Reading.newest`.
- **Frage an die Durchsicht:** Gibt es eine Entscheidung zum zeitlichen Sinn des Begriffs?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L21. Fehlende Signatur: behebbar?

§ 48 BVergG 2018 Abs. 12, RIS-Dokument `NOR40276050`:

Wortlaut [bvergg2018.48.12.qualified]: „sind diese mit einer qualifizierten elektronischen Signatur, einem qualifizierten elektronischen Siegel oder einer Amtssignatur gemäß § 19 Abs. 1“

Wortlaut [bvergg2018.48.12.comparable]: „hat die Übermittlung so zu erfolgen, dass die Vollständigkeit, Echtheit und Unverfälschtheit der Datensätze mit einer Qualität gewährleistet ist, die mit der Qualität einer qualifizierten elektronischen Signatur bzw. eines qualifizierten elektronischen Siegels vergleichbar ist“

§ 127 BVergG 2018 Abs. 1 Z 9, RIS-Dokument `NOR40206828`:

Wortlaut [bvergg2018.127.1.z9.paper-offer]: „bei Angeboten in Papierform Datum und rechtsgültige Unterfertigung des Bieters“

§ 141 BVergG 2018 Abs. 1 Z 7, RIS-Dokument `NOR40206842`:

Wortlaut [bvergg2018.141.1.z7.defects]: „fehlerhafte oder unvollständige Angebote, wenn deren Mängel nicht behoben wurden oder nicht behebbar sind“

- **Unsere Lesart:** Bindet das Angebot den Bieter nicht, ist der Mangel nicht behebbar. Bindet es ihn trotz fehlender Form, sind beide Lesarten codiert. Für die Behebbarkeit spricht VwGH 15.12.2006, 2005/04/0091, zum BVergG 1997: Fehlt einem rechtsverbindlichen Angebot nur die in der Ausschreibung verlangte firmenmäßige Fertigung, ist das verbesserungsfähig. Dagegen spricht die Praxis zur qualifizierten Signatur: BVwG 1.2.2021, W134 2237183-3, bestätigt das Ausscheiden eines unsignierten Zweitangebots, allerdings gestützt auf die Ausschreibung; VwG Wien 9.7.2020, VGW-123/077/6406/2020, sieht in der fehlenden qualifizierten Signatur einer Vollmacht keinen bloßen Formalmangel.
- **Andere mögliche Lesart:** Ein elektronisches Angebot ohne qualifizierte Signatur bindet den Bieter nie. Dann entfällt die Frage. Im Modell entspricht das der Angabe „bindet nicht“.
- **Auswirkung:** Fälle `S-A-Scan`, `S-A-Papier-Datum`, `S-T-ohne` und `S-A-Plattform?` bleiben offen.
- **In Lean:** `statutoryForm`, `Reading.formRepairable`, `not_binding_excluded`, `reading_irrelevant_if_form_met`.
- **Frage an die Durchsicht:** Gibt es eine Entscheidung des VwGH zur fehlenden qualifizierten Signatur nach dem BVergG 2018?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L22. Wer unterschreiben muss

§ 127 BVergG 2018 Abs. 1 Z 9, RIS-Dokument `NOR40206828`:

Wortlaut [bvergg2018.127.1.z9.paper-offer]: „bei Angeboten in Papierform Datum und rechtsgültige Unterfertigung des Bieters“

§ 80 BVergG 2018 Abs. 3, RIS-Dokument `NOR40276065`:

Wortlaut [bvergg2018.80.3.completion]: „Der öffentliche Auftraggeber kann die Vorlage, Vervollständigung bzw. Erläuterung bestimmter Nachweise binnen einer angemessenen Frist von bestimmten Bewerbern oder Bietern“

- **Unsere Lesart:** Es genügt, dass die Erklärung den Bieter zivilrechtlich bindet. Eine Eintragung im Firmenbuch ist nicht nötig, und der Bieter muss die Vollmacht nicht von sich aus vorlegen (VwGH 23.5.2007, 2005/04/0214, und 15.12.2006, 2005/04/0091, beide zum BVergG 1997 und im RIS gelesen). Wir wenden das auch auf elektronische Angebote und Teilnahmeanträge an. Verlangt die Ausschreibung den Nachweis, gilt sie: Fehlt er, ist das behebbar, außer die Ausschreibung droht das Ausscheiden an. So LVwG Vorarlberg 10.2.2025, LVwG-314-3/2024-S2, zum BVergGKonz 2018: Ein nur gemeinsam vertretungsbefugter Prokurist hatte allein signiert, die verlangte Vollmacht lag nicht bei.
- **Eignungsnachweise:** § 48 Abs. 12 nennt sie nicht; eine Unterschrift ist nur nötig, wenn die Ausschreibung sie verlangt. Dass sie nach § 80 Abs. 3 nachgeholt werden kann, ist unsere Auslegung.
- **Woraus sich die Bindung ergibt:** siehe L39.
- **Auswirkung:** Fälle `S-A-Prokura` bis `S-A-Prokura?`, `S-N-ohne`, `S-N-verlangt`.
- **In Lean:** `register_irrelevant`, `ProofRule`, `evidence_no_statutory_form`, `evidence_never_excluded`.
- **Frage an die Durchsicht:** Gilt die Rechtsprechung zur Unterfertigung unverändert für die qualifizierte elektronische Signatur?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L23. Ausstellungsdatum oder Signaturdatum

Das Gesetz sagt nicht, welches Datum zählt, wenn eine Bestätigung später elektronisch signiert wird.

- **Unsere Lesart:** Beide Daten sind geprüft. Nur wenn beide zum selben Ergebnis führen, ist es sicher. Ist der Nachweis nach dem Ausstellungsdatum nicht sicher verwendbar, kann ihn eine spätere Signatur nicht sicher verwendbar machen.
- **Andere mögliche Lesart:** Die Signatur bestätigt den Inhalt neu; dann zählt nur ihr Datum. Oder sie bestätigt bloß die Herkunft; dann zählt nur die Ausstellung.
- **Auswirkung:** Fälle `E-N-Signatur-nach`, `E-N-Signatur-nach-ohne`, `E-N-Signatur-vor`.
- **In Lean:** `evidenceAnswers`, `signature_never_cures`.
- **Frage an die Durchsicht:** Gibt es dazu eine Entscheidung?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L24. Für wen ein Strafregisterauszug nötig ist

§ 78 BVergG 2018 Abs. 2 Z 1, RIS-Dokument `NOR40276063`:

Wortlaut [bvergg2018.78.2.z1.persons]: „die Voraussetzung des Abs. 1 Z 1 in Bezug auf eine Person erfüllt ist, die Mitglied im Verwaltungs-, Leitungs- oder Aufsichtsorgan des Unternehmers ist oder die darin Vertretungs-, Entscheidungs- oder Kontrollbefugnisse hat“

- **Unsere Lesart:** Geschäftsführung, Aufsichtsrat und Prokura sind erfasst, Ausgeschiedene nicht. Prokuristen gelten auch dann als erfasst, wenn die Ausschreibung von „in der Geschäftsführung tätigen“ Personen spricht: VwGH 12.9.2016, Ra 2015/04/0081, zu § 68 BVergG 2006, im RIS gelesen. Dort fehlten die Auszüge von 18 Prokuristen eines Mitglieds; die Nichtzulassung hielt. Beschränkt die Ausschreibung den Nachweis ausdrücklich auf die Geschäftsführung, folgen wir ihr.
- **Offen:** ob Handlungsvollmacht oder eine beherrschende Beteiligung genügt und ob „in der Geschäftsführung tätig“ heute auch den Aufsichtsrat meint. Die Erläuterungen (69 BlgNR 26. GP, zu § 78) verlangen eine typisierende Betrachtung; der Auftraggeber muss nicht prüfen, wer faktisch welche Befugnisse hat.
- **Auswirkung:** Fälle `E-P-…`.
- **In Lean:** `certificateNeeded`, `procuration_iff`, `former_never_needed`.
- **Frage an die Durchsicht:** Darf die Ausschreibung den Kreis enger ziehen als § 78 Abs. 2 Z 1?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L25. Geringfügiger Rückstand

§ 78 BVergG 2018 Abs. 1 Z 6, RIS-Dokument `NOR40276063`:

Wortlaut [bvergg2018.78.1.z6.arrears]: „der Unternehmer seine Verpflichtungen zur Entrichtung der Sozialversicherungsbeiträge oder der Steuern und Abgaben in Österreich oder nach den Vorschriften des Landes, in dem er seinen Sitz hat, nicht erfüllt hat“

§ 78 BVergG 2018 Abs. 4, RIS-Dokument `NOR40276063`:

Wortlaut [bvergg2018.78.4.refrain]: „Der öffentliche Auftraggeber hat von einem Ausschluss gemäß Abs. 1 Z 6 Abstand zu nehmen, wenn“

§ 78 BVergG 2018 Abs. 4 Z 1, RIS-Dokument `NOR40276063`:

Wortlaut [bvergg2018.78.4.z1.settled]: „er festgestellt hat, dass der Unternehmer seinen Verpflichtungen zur Entrichtung der Sozialversicherungsbeiträge oder der Steuern und Abgaben dadurch nachgekommen ist, dass er die Zahlung vorgenommen oder eine verbindliche Vereinbarung im Hinblick auf die Entrichtung“

§ 78 BVergG 2018 Abs. 4 Z 2, RIS-Dokument `NOR40276063`:

Wortlaut [bvergg2018.78.4.z2.minor]: „nur ein geringfügiger Rückstand hinsichtlich der Sozialversicherungsbeiträge oder der Steuern und Abgaben besteht“

§ 78 BVergG 2018 Abs. 4 Z 3, RIS-Dokument `NOR40276063`:

Wortlaut [bvergg2018.78.4.z3.disproportionate]: „der Ausschluss aus anderen Gründen offensichtlich unverhältnismäßig wäre“

- **Unsere Lesart:** Ob ein Rückstand geringfügig ist, ist in den Fällen `E-R-…` Angabe des Falls; wie man es beurteilt, steht in L30. Ein fester Betrag kann die Regel nicht wiedergeben. Nach den Erläuterungen (69 BlgNR 26. GP, zu § 78) kommt es auf den Einzelfall an: laufender oder eben beendeter Zeitraum, Zeitpunkt des Entstehens, Höhe im Verhältnis zum Unternehmen, etwa zum Umsatz. LVwG Niederösterreich 25.7.2020, LVwG-VG-6/001-2020, hielt rund 9 und 10 % der jährlichen sozialen Aufwendungen für nicht geringfügig.
- **Fremder Rückstand:** Bei Z 6 zählt nach den Erläuterungen nur der Verstoß des Unternehmens selbst.
- **Auswirkung:** Fälle `E-R-…`. Eine Bagatellgrenze in einem Prüfprogramm ist eine Arbeitsregel, keine Rechtsregel.
- **In Lean:** `mustExclude`, `no_fixed_amount`, `settled_never_excluded`, `foreign_never_excluded`.
- **Frage an die Durchsicht:** Gibt es Entscheidungen zu sehr kleinen Beträgen?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L26. Widersprüchliche Mindestsummen in der Ausschreibung

Das Gesetz regelt den Fall nicht.

- **Unsere Lesart:** Jede genannte Summe steht für eine Lesart. Wer die höchste erreicht, erfüllt die Anforderung sicher; wer die niedrigste nicht erreicht, sicher nicht; dazwischen ist das Ergebnis offen. Ausschreibungen sind nach dem objektiven Erklärungswert für einen fachkundigen Bieter auszulegen, im Zweifel gesetzeskonform (VwGH 12.9.2016, Ra 2015/04/0081, mit Verweis auf Ra 2016/04/0015).
- **Andere mögliche Lesart:** Unklarheiten gehen zu Lasten des Auftraggebers, so die Erläuterungen (69 BlgNR 26. GP); dann gilt die niedrigere Summe.
- **Auswirkung:** Fall `E-M-zwischen`.
- **In Lean:** `between_demands_open`, `all_demands_met`.
- **Frage an die Durchsicht:** Trägt die Regel zu Lasten des Auftraggebers auch bei Eignungskriterien?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L27. Nachweis über eine Datenbank

§ 80 BVergG 2018 Abs. 5, RIS-Dokument `NOR40276065`:

Wortlaut [bvergg2018.80.5.database]: „Der Unternehmer muss jene Nachweise nicht vorlegen, die der öffentliche Auftraggeber direkt über eine für den öffentlichen Auftraggeber kostenlos zugängliche Datenbank erhalten kann.“

§ 80 BVergG 2018 Abs. 5, RIS-Dokument `NOR40276065`:

Wortlaut [bvergg2018.80.5.consent]: „Enthält ein auf diese Weise verfügbarer Nachweis personenbezogene Daten, muss der Unternehmer der Verwendung seiner Daten zugestimmt haben.“

- **Unsere Lesart:** Kann der Auftraggeber den Nachweis direkt und kostenlos abrufen, darf sein Fehlen im Angebot nicht als Mangel gelten. Für die Insolvenzdatei sagen das die Erläuterungen ausdrücklich: Der Auftraggeber „muss“ selbst zugreifen (69 BlgNR 26. GP, zu § 82). Für Kontobestätigungen der Sozialversicherung gilt es nach den Erläuterungen nicht. Beim Firmenbuch hängt es vom Zugang des Auftraggebers ab.
- **Grenze:** Auch die Abfrage muss etwas über den maßgeblichen Tag aussagen (L19).
- **Auswirkung:** Fälle `E-D-…`.
- **In Lean:** `mustSubmit`, `free_database_waives`, `no_access_must_submit`.
- **Frage an die Durchsicht:** Gilt das auch, wenn die Ausschreibung die Vorlage ausdrücklich verlangt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L28. Aktualität von Datenblättern und Zertifikaten

§ 87 BVergG 2018 Abs. 1, RIS-Dokument `NOR40206788`:

Wortlaut [bvergg2018.87.1.quality]: „so hat er auf Qualitätssicherungssysteme Bezug zu nehmen, die den einschlägigen europäischen Normen genügen und von akkreditierten Stellen zertifiziert sind“

§ 109 BVergG 2018 Abs. 1, RIS-Dokument `NOR40206810`:

Wortlaut [bvergg2018.109.1.certificates]: „die Vorlage eines Testberichtes einer Konformitätsbewertungsstelle oder einer von dieser ausgegebenen Zertifizierung als Nachweis für die Übereinstimmung mit den technischen Spezifikationen“

- **Unsere Lesart:** Das Vergaberecht nennt kein Alter. Ein Datenblatt muss die angebotene Ausführung beschreiben, ein Zertifikat am maßgeblichen Tag gültig sein; der letzte Tag der Gültigkeit zählt mit. Ein Höchstalter gilt nur, wenn die Ausschreibung es auch für diese Unterlagen festlegt.
- **Offen:** ob eine Klausel im Kapitel über die Eignung („sämtliche geforderten Nachweise“) auch Datenblätter und Zertifikate trifft. Dagegen spricht ihr Platz und ihr Zweck.
- **Außerhalb des Vergaberechts, nicht modelliert:** EU-Baumusterprüfbescheinigungen für persönliche Schutzausrüstung gelten höchstens fünf Jahre (Verordnung (EU) 2016/425, Anhang V Z 6.1). Sicherheitsdatenblätter haben kein Ablaufdatum, sind aber bei neuen Erkenntnissen unverzüglich zu aktualisieren (Verordnung (EG) Nr. 1907/2006, Art. 31 Abs. 9).
- **Auswirkung:** Fälle `E-Z-…`.
- **In Lean:** `documentCurrent`, `expired_never_current`, `age_irrelevant_without_limit`.
- **Frage an die Durchsicht:** Welcher Tag zählt bei Zertifikaten nach § 109, die keine Eignungsnachweise sind?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L29. Aufrechte Versicherung

Anhang X Abs. 1 Z 2 BVergG 2018 erlaubt es, den Nachweis einer Berufshaftpflichtversicherung in geeigneter Höhe zu verlangen. Wie er zu führen ist, sagt er nicht.

- **Unsere Lesart:** Nachzuweisen ist der Schutz am maßgeblichen Tag: Laufzeit und keine Leistungsfreiheit wegen Zahlungsverzugs. Eine offene Folgeprämie allein beendet den Schutz nicht; nötig sind eine schriftliche Mahnung mit mindestens zwei Wochen Frist und der Ablauf dieser Frist (§ 39 VersVG, dazu § 38 für die erste Prämie und § 39a für kleine Rückstände; im RIS gelesen, nicht archiviert).
- **Folge für den Nachweis:** Am besten ist eine Bestätigung des Versicherers über den aufrechten Schutz an diesem Tag. Die Polizze allein lässt die Prämie offen. Verlangt die Ausschreibung zusätzlich einen Zahlungsnachweis, gilt das daneben.
- **Auswirkung:** Fälle `E-V-…`.
- **In Lean:** `insured`, `insured_within_term`, `expired_never_insured`.
- **Frage an die Durchsicht:** Ersetzt die Bestätigung des Versicherers einen ausdrücklich verlangten Zahlungsnachweis?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## Protokoll

| Datum | Wer | Punkte | Ergebnis |
|---|---|---|---|
| – | – | – | Noch keine Durchsicht. |

## L30. Maßstab für „geringfügig“

Der Wortlaut steht bei L25 (§ 78 Abs. 4 Z 2 BVergG 2018). Eine Grenze nennt er nicht, und eine Entscheidung des VwGH dazu haben wir nicht gefunden (Suche im RIS am 22.12.2026). Die folgenden Quellen sind gelesen, aber nicht archiviert.

| Quelle | Was sie sagt | Grenze der Aussagekraft |
|---|---|---|
| EuGH 10.7.2014, C-358/12 | Ein Ausschluss erst über 100 Euro und zugleich über 5 % des Geschuldeten je Zeitraum ist zulässig. | Italienische Regel. Der Gerichtshof erlaubt sie, schreibt sie aber nicht vor. |
| BVwG 25.7.2014, W187 2008585-2 | Zieht das Urteil auch für Steuern heran. 12.968,75 Euro sind hoch, weil sie den Großteil der Quartalsschuld von 16.843,06 Euro ausmachen, auch wenn sie neben der Bilanzsumme gering sind. | Zum BVergG 2006; entscheidend war auch der fehlende Nachweis zum Stichtag. |
| LVwG Niederösterreich 25.7.2020, LVwG-VG-6/001-2020 | 9,1 % und 9,88 % der sozialen Aufwendungen eines Jahres sind nicht geringfügig. | Ein Gericht erster Instanz. |
| LVwG Vorarlberg 28.5.2020, LVwG-314-1/2020-S1 | Rund 17.600 Euro an Beiträgen für einen Monat, zwei Tage überfällig, sind „beträchtlich“ und tragen den Ausschluss mit. | „Geringfügig“ wird nicht erörtert; die Bewerbung scheiterte auch an den Referenzen. |
| § 67b Abs. 1 ASVG | Rückstände bis 10 % der Beiträge eines Monats bleiben für die Liste der haftungsfreistellenden Unternehmen außer Betracht. | Anderer Zweck. |
| Erläuterungen, 69 BlgNR 26. GP, zu § 78 | Einzelfall: laufender oder eben beendeter Zeitraum, Entstehung, Höhe im Verhältnis zum Unternehmen, etwa zum Umsatz. | Keine Zahl. |

- **Unsere Lesart:** Drei Maßstäbe gelten nebeneinander: höchstens 100 Euro oder 5 % eines Monats (`european`), höchstens 10 % eines Monats (`socialInsurance`), unter 9,1 % eines Jahres (`decided`). Dazu die offene Frage, ob ein älterer kleiner Rückstand noch geringfügig ist. Sicher ist nur, was nach allen gleich ausgeht.
- **Ergebnis:**
  - Sicher geringfügig: laufender oder eben beendeter Zeitraum, höchstens 10 % eines Monats und dabei höchstens 5 % oder höchstens 100 Euro.
  - Sicher nicht geringfügig: über 100 Euro und mindestens 9,1 % eines Jahres, also etwas mehr als ein voller Monatsbeitrag.
  - Dazwischen: offen, zu begründen im Einzelfall.
- **Annahmen:** „Sicher“ heißt hier nur: nach diesen drei Maßstäben. Bezugsgröße ist das im Durchschnitt je Monat Geschuldete derselben Art; die Entscheidungen verwenden Monat, Quartal oder Jahr. Das LVwG Niederösterreich rechnet mit den sozialen Aufwendungen laut Gewinn- und Verlustrechnung. Ein Vergleich mit dem Umsatz ist nicht modelliert.
- **Auswirkung:** Fälle `E-G-…`. Eine feste Grenze in Euro trifft es nie: Über jeder Grenze gibt es sicher geringfügige Rückstände. Bis 100 Euro ist ein Rückstand aber nie sicher schädlich.
- **In Lean:** `ArrearsSize`, `Scale`, `minorUnder`, `certainly_minor_iff`, `certainly_not_minor_iff`, `above_any_limit_minor`, `below_limit_not_minor`, `hundred_euro_never_certainly_not_minor`, `minor_monotone`.
- **Frage an die Durchsicht:** Ist ein voller, eben erst fälliger Monatsbeitrag noch geringfügig? Das Modell lässt es offen; das LVwG Vorarlberg spricht dagegen.

## L31. Entscheidung des Prüfers über einen Rückstand

§ 20 BVergG 2018 Abs. 1, RIS-Dokument `NOR40276042`:

Wortlaut [bvergg2018.20.1.equal-treatment]: „unter Beachtung der unionsrechtlichen Grundsätze wie insbesondere der Gleichbehandlung aller Bewerber und Bieter“

§ 141 BVergG 2018 Abs. 3, RIS-Dokument `NOR40206842`:

Wortlaut [bvergg2018.141.3.reasons]: „Der öffentliche Auftraggeber hat den Bieter vom Ausscheiden seines Angebotes unter Angabe des Grundes zu verständigen.“

- **Unsere Lesart:** Der Prüfer entscheidet nicht frei. Er beurteilt, ob der Rückstand geringfügig ist; ob auszuschließen ist, folgt dann aus § 78 Abs. 4. Das Modell meldet vier Fehler:
  1. Das Urteil widerspricht allen drei Maßstäben aus L30.
  2. Die Maßstäbe lassen beide Urteile zu, aber eine der drei Fragen der Erläuterungen ist nicht beantwortet (Zeitraum, Entstehung, Verhältnis zum Unternehmen).
  3. Die Folge passt nicht: Ausschluss trotz Geringfügigkeit, Zahlung, Vereinbarung oder Unverhältnismäßigkeit, oder kein Ausschluss, obwohl nichts davon vorliegt.
  4. Ein Bieter, der nicht schlechter steht, ist strenger beurteilt, ohne dass ein sachlicher Unterschied genannt ist.
- **Annahmen:** Der Rückstand ist der eigene und nachgewiesen. Dass auch die Annahme zu begründen ist, steht so nicht im Gesetz; wir verlangen es, weil sie sonst nicht nachprüfbar ist. „Nicht schlechter“ heißt: Anteil am Monatsbeitrag nicht höher und Zeitraum nicht älter; der Betrag zählt nur bis 100 Euro. Die Ausnahme nach § 78 Abs. 5 ist nicht modelliert.
- **Grenze:** „Kein Fehler erkennbar“ heißt nicht „richtig“. Ob eine Begründung inhaltlich trägt, entscheidet im Streit das Gericht.
- **Auswirkung:** Fälle `E-U-…`. Bei 800 Euro Rückstand und 10.000 Euro Monatsbeitrag sind mit Begründung beide Urteile möglich, ohne Begründung keines.
- **In Lean:** `Review`, `reviewDefects`, `consequence_bound`, `minor_bars_exclusion`, `reasons_required`, `both_judgements_possible`, `equal_treatment`, `noWorse_within`.
- **Frage an die Durchsicht:** Reicht für eine strengere Beurteilung, dass der Bieter schon früher im Rückstand war?

## L32. Verlangte Haftpflichtversicherung

§ 80 BVergG 2018 Abs. 1 Satz 2, RIS-Dokument `NOR40276065`:

Wortlaut [bvergg2018.80.1.justified]: „Nachweise dürfen nur so weit festgelegt werden, wie es durch den Gegenstand des Auftrages sachlich gerechtfertigt ist.“

Ob überhaupt eine Haftpflichtversicherung nachzuweisen ist und in welcher Höhe, legt der Auftraggeber fest; Anhang X Abs. 1 Z 2 sagt nur „in geeigneter Höhe“. Die Entscheidungen sind im RIS gelesen, aber nicht archiviert.

| Entscheidung | Was sie sagt |
|---|---|
| BVwG 26.5.2014, W123 2007137-1 | Verlangt ist eine zur Angebotsöffnung bestehende Versicherung. Eine abgelaufene Polizze mit einem Kontoauszug über eine Prämie genügt nicht: Umfang und Summe sind daraus nicht erkennbar. Auch die in der Ausschreibung zugelassene Erklärung, im Auftragsfall abzuschließen, muss spätestens zur Angebotsöffnung vorliegen. |
| BVwG 23.2.2018, W138 2182130-2 | Bei mitversicherten Unternehmen muss erkennbar sein, dass die verlangte Summe dem Bieter unbeschränkt zur Verfügung steht. Dieselbe Bestätigung noch einmal vorzulegen, klärt nichts auf. |
| VKS Wien 14.1.2010, VKS-8022/09 | 750.000 Euro sind bei Einzelaufträgen bis 100.000 Euro und Gerüstarbeiten nicht unsachlich. |

- **Unsere Lesart:** Nachgewiesen ist die Versicherung, wenn sie am maßgeblichen Tag besteht, die ausgeschriebene Tätigkeit deckt und die verlangte Summe dem Bieter ungeteilt zusteht. Eine Zusage für den Auftragsfall genügt nur, wenn die Ausschreibung sie zulässt, und nur in voller Höhe und rechtzeitig.
- **Ungeklärtes:** Zuerst ist aufzuklären, das Ergebnis bleibt offen. Bringt der Bieter trotz Aufforderung nichts Klares, gilt der Nachweis als nicht erbracht.
- **Annahmen:** Die beiden Entscheidungen betreffen das BVergG 2006. In Verfahren, die ab 1.3.2026 eingeleitet wurden, kann der maßgebliche Tag später liegen als die Angebotsöffnung (§ 79 Abs. 2, siehe L19). Welcher Tag gilt, ist Angabe des Falls.
- **Nicht modelliert:** die Unterscheidung zwischen Summe je Schadensfall und je Jahr, Selbstbehalt, Bietergemeinschaften und Subunternehmer. Gesetzliche Pflichtversicherungen gelten daneben, etwa § 99 Abs. 7 GewO 1994 für Baumeister.
- **Auswirkung:** Fälle `E-H-…`.
- **In Lean:** `LiabilityProof`, `liabilityProven`, `burden`, `lapsed_policy_never_proves`, `low_sum_never_proves`, `late_commitment_never_helps`, `commitment_suffices`, `unclear_after_clarification_fails`.
- **Frage an die Durchsicht:** Genügt eine Polizze mit laufender Vertragsdauer ohne Zahlungsnachweis, wenn die Ausschreibung nur die „Vorlage der Polizze“ verlangt?

## L33. Angemessenheit der verlangten Versicherungssumme

§ 2 BVergG 2018 Z 22 lit. c, RIS-Dokument `NOR40276078`:

Wortlaut [bvergg2018.2.z22.c.criteria]: „Eignungskriterien sind die vom Auftraggeber festgelegten, nicht diskriminierenden, mit dem Auftragsgegenstand in Verbindung stehenden und zu diesem verhältnismäßigen Mindestanforderungen“

Anhang X BVergG 2018 Abs. 1 Z 2, RIS-Dokument `NOR40276165`:

Wortlaut [bvergg2018.anl10.1.z2.insurance]: „den Nachweis einer entsprechenden Berufshaftpflichtversicherung in geeigneter Höhe“

Das Gesetz nennt keinen Betrag. Die Entscheidungen sind im RIS gelesen, aber nicht archiviert.

| Entscheidung | Was sie sagt |
|---|---|
| VKS Wien 6.6.2012, VKS-4016/12 | 1,5 Millionen Euro sind trotz geringen Auftragswerts zulässig: Gearbeitet wird in bewohnten Anlagen, Menschen können zu Schaden kommen. |
| VKS Wien 4.10.2012, VKS-8782/12 | 1 Million Euro ist bei Blitzschutzprüfungen auf Dächern bewohnter Häuser gerechtfertigt; die Prämie kann einkalkuliert werden. |
| VwG Wien 9.10.2019, VGW-123/077/10956/2019 | Bei Bewachungsleistungen können mehrere Fehler zusammen über 10 Millionen Euro Schaden verursachen. Der Auftraggeber muss die möglichen Schäden nicht im Einzelnen auflisten. |
| UVS Steiermark 22.4.2005, 44.15-2/2005 (Rechtssatz) | Eine Versicherung ohne Angabe der Summe zu verlangen, verletzt das Transparenzgebot. |
| VKS Wien 15.7.2005, VKS-2127/05 | Nicht bekämpfte Festlegungen werden unanfechtbar und gelten für das weitere Verfahren. |

- **Unsere Lesart:** Angemessen ist eine Summe, die in der Ausschreibung genannt ist, ein Risiko der ausgeschriebenen Leistung betrifft und nicht über den denkbaren Schaden hinausgeht. Der Auftragswert entscheidet nicht. Liegt die Summe innerhalb der Schätzung des Schadens, ist das Ergebnis offen.
- **Annahmen:** Die Obergrenze „denkbarer Schaden“ ist unsere Verallgemeinerung; keine gelesene Entscheidung hat eine Summe als zu hoch aufgehoben. Eine Summe bis zur gesetzlichen Pflichtsumme gilt immer als angemessen, wenn sie zur Leistung gehört. Die Schätzung des Schadens ist Angabe des Falls.
- **Kein Vergleich mit dem Umsatz:** Die Grenze des Zweifachen in Anhang X Abs. 2 gilt für den Mindestumsatz, nicht für die Versicherungssumme.
- **Anfechtung:** Ob rechtzeitig angefochten wurde, ist Angabe des Falls. Die Fristen stehen in § 343 BVergG 2018: 10 Tage bei elektronischer Bereitstellung, bei einer Angebotsfrist über 17 Tagen bis 7 Tage vor deren Ablauf. Für Länder und Gemeinden gilt Landesrecht.
- **Auswirkung:** Fälle `E-A-…`.
- **In Lean:** `SumDemand`, `sumJustified`, `sumBinding`, `contract_value_irrelevant`, `damage_range_covered`, `statutory_sum_justified`, `unstated_sum_never_justified`, `unchallenged_binds`.
- **Frage an die Durchsicht:** Gibt es Entscheidungen, die eine Versicherungssumme als überhöht aufgehoben haben, und nach welchem Maßstab?

## L34. Leistungsfähigkeit: Umsatz, Mittel anderer, Referenzen

Anhang X BVergG 2018 Abs. 2 und 4, RIS-Dokument `NOR40276165`:

Wortlaut [bvergg2018.anl10.2.cap]: „Der gemäß Abs. 1 Z 7 verlangte Mindestgesamtjahresumsatz darf nicht das Zweifache des geschätzten Auftragswertes überschreiten, außer in hinreichend begründeten Fällen, die mit den speziellen Risiken zusammenhängen, die die Wesensart der Leistung betreffen.“

Wortlaut [bvergg2018.anl10.2.reasons]: „Der Auftraggeber hat die wichtigsten Gründe für eine solche Überschreitung in der Ausschreibung oder im Vergabevermerk anzugeben.“

Wortlaut [bvergg2018.anl10.4.framework]: „Bei einer Rahmenvereinbarung ist der höchstzulässige Gesamtjahresumsatz gemäß Abs. 2 auf Grundlage“

Wortlaut [bvergg2018.anl10.4.unknown]: „so ist als Grundlage der geschätzte Wert der Rahmenvereinbarung heranzuziehen“

§ 85 BVergG 2018 Abs. 2 und 3, RIS-Dokument `NOR40206786`:

Wortlaut [bvergg2018.85.2.details]: „Nachweise über erbrachte Leistungen (Referenzen) müssen jedenfalls folgende Angaben enthalten“

Wortlaut [bvergg2018.85.3.own-share]: „Werden Nachweise über Leistungen vorgelegt, die der Unternehmer in Arbeitsgemeinschaften erbracht hat, ist der vom Unternehmer erbrachte Leistungsteil anzugeben.“

§ 86 BVergG 2018, RIS-Dokument `NOR40206787`:

Wortlaut [bvergg2018.86.others]: „kann sich ein Unternehmer für einen bestimmten Auftrag auf die Kapazitäten anderer Unternehmer ungeachtet des rechtlichen Charakters der zwischen ihm und diesen Unternehmern bestehenden Verbindungen stützen“

Wortlaut [bvergg2018.86.experience]: „nur auf die Kapazitäten jener Unternehmer stützen, die die Leistung tatsächlich erbringen werden, für die diese Kapazitäten benötigt werden“

Wortlaut [bvergg2018.86.available]: „Der Unternehmer kann mit allen geeigneten Mitteln den Nachweis erbringen, dass ihm für die Ausführung des Auftrages die bei den anderen Unternehmern im erforderlichen Ausmaß vorhandenen Mittel auch tatsächlich zur Verfügung stehen.“

Anhang XI BVergG 2018 Abs. 1 bis 3, je Z 1, RIS-Dokument `NOR40207094`:

Wortlaut [bvergg2018.anl11.1.z1.supplies]: „Referenzen über die wesentlichen, in den letzten drei Jahren erbrachten Lieferungen“

Wortlaut [bvergg2018.anl11.2.z1.works]: „Referenzen über die wesentlichen, in den letzten fünf Jahren erbrachten Bauleistungen“

Wortlaut [bvergg2018.anl11.3.z1.services]: „Referenzen über die wesentlichen, in den letzten drei Jahren erbrachten Dienstleistungen“

- **Mindestumsatz:** Über dem Zweifachen des Auftragswerts nur bei besonderen Risiken und angegebenen Gründen. Bei Rahmenvereinbarungen nennt Abs. 4 zwei Grundlagen, verbunden mit „oder“. Sind beide bekannt, rechnen wir beide; weichen sie ab, ist das Ergebnis offen. Dass die Grenze eingehalten ist, heißt nicht, dass der Umsatz sachlich gerechtfertigt ist.
- **Mittel anderer Unternehmen:** Sie zählen, wenn sie nachweislich zur Verfügung stehen, etwa durch eine verbindliche Zusage (Erläuterungen zu § 86). Fehlt die Zusage, rechnen wir mit und ohne diese Mittel.
- **Referenzen:** Es zählt die Fertigstellung im Zeitraum. So liest BVwG 21.8.2026, W279 2339150-2, eine Ausschreibung, die das festlegt; dass es ohne Festlegung ebenso gilt, ist unsere Annahme. Fremde Anteile einer Arbeitsgemeinschaft zählen nicht (EuGH C-387/14, Esaprojekt, zitiert nach den Erläuterungen zu § 85). Fremde Referenzen zählen nur, wenn das andere Unternehmen die Leistung ausführt.
- **Unvollständige Referenz:** Sie zählt nicht, solange die Angaben fehlen. Ob sie verbessert werden darf, ist nicht beantwortet.
- **Nicht modelliert:** laufende Aufträge und Teilleistungen, Bonität und Rating, Eigenkapitalquote (LVwG Steiermark 2.6.2022, LVwG 443.22-5072/2022, hielt 15 % für gerechtfertigt), Umsatz junger Unternehmen, Umsatz für Gruppen von Losen, dynamische Beschaffungssysteme, Personal und Geräte.
- **Auswirkung:** Fälle `E-T-…`, `E-L-…` und `E-F-…`.
- **In Lean:** `TurnoverDemand`, `turnoverWithinCap`, `cap_without_reasons`, `CapacityProof`, `credited_between`, `unavailable_never_counts`, `ReferenceProof`, `referenceCounts`, `borrowed_paper_never_counts`, `more_references_never_hurt`.
- **Frage an die Durchsicht:** Darf der Auftraggeber bei einer Rahmenvereinbarung zwischen den beiden Grundlagen wählen? Zählt eine Referenz, die vor dem Zeitraum begonnen und darin abgeschlossen wurde, zur Gänze?

## L35. Bestätigung über die Kommunalsteuer

§ 82 BVergG 2018 Abs. 2 Z 4, RIS-Dokument `NOR40276066`:

Wortlaut [bvergg2018.82.2.z4.latest-tax-arrears]: „die letztgültige Rückstandsbescheinigung gemäß § 229a der Bundesabgabenordnung“

Das Kommunalsteuergesetz 1993 (KommStG) und die Bundesabgabenordnung (BAO) sind im RIS gelesen, aber nicht archiviert.

| Stelle | Was sie sagt |
|---|---|
| § 229a BAO | Das Finanzamt bescheinigt den „beim Finanzamt vollstreckbar aushaftenden Rückstand“. |
| § 11 Abs. 2 KommStG | Die Kommunalsteuer ist bis zum 15. des Folgemonats an die Gemeinde zu entrichten. |
| § 1, § 7 Abs. 1 KommStG | Steuerpflichtig sind Löhne an Dienstnehmer inländischer Betriebsstätten, in der Gemeinde der Betriebsstätte. |
| § 4 Abs. 1 KommStG, § 29 Abs. 2 lit. c BAO | Bauausführungen gelten als Betriebsstätte, wenn sie über sechs Monate dauern oder voraussichtlich dauern werden. |
| § 4 Abs. 3, § 7 Abs. 1 KommStG | Bei Arbeitskräfteüberlassung bleibt sechs Kalendermonate die Gemeinde des Überlassers zuständig, danach die Gemeinde, in der die Unternehmensleitung des inländischen Beschäftigers sitzt. |
| BMF, KommSt-Info, Begutachtungsentwurf 2022, Rz 42 | Die bloße Vereinbarung von Homeoffice begründet keine Betriebsstätte, außer der Arbeitgeber hat Verfügungs- oder Nutzungsrechte. |

- **Unsere Lesart:** Die Bescheinigung des Finanzamts sagt nichts über die Kommunalsteuer. Eine Bestätigung der Gemeinde ist nur vorzulegen, wenn die Ausschreibung sie verlangt. Verlangt sie alle Betriebsstätten, braucht es eine je Gemeinde, in der Kommunalsteuer anfällt. Mehrere Standorte in derselben Gemeinde brauchen nur eine.
- **Ungenaue Forderung:** Sagt die Ausschreibung nicht, welche Gemeinden gemeint sind, ist nur der Sitz sicher erfasst; bei weiteren Gemeinden ist das Ergebnis offen.
- **Ausschluss davon getrennt:** Auch die Kommunalsteuer ist eine Abgabe im Sinn des § 78 Abs. 1 Z 6. Weiß der Auftraggeber von einem Rückstand bei irgendeiner Gemeinde, gilt L30 und L31, auch ohne verlangte Bestätigung.
- **Annahmen:** Ob ein Auftraggeber eine Bestätigung der Gemeinde überhaupt verlangen darf, ist zweifelhaft: § 82 Abs. 2 zählt sie nicht auf, und nach den Erläuterungen zu § 80 dürfen andere als die genannten Nachweise nicht verlangt werden. Eine nicht angefochtene Festlegung gilt trotzdem (L33). Eine Entscheidung dazu haben wir nicht gefunden.
- **Nicht modelliert:** Befreiungen nach § 8 KommStG und der Abzug für kleine Lohnsummen nach § 9 sind in der Angabe „Kommunalsteuer fällt an“ enthalten; Wanderunternehmen, Schifffahrt und Betriebsstätten über mehrere Gemeinden fehlen. Das Alter der Bestätigung regelt das Gesetz nicht.
- **Auswirkung:** Fälle `E-K-…`.
- **In Lean:** `TaxDemand`, `Presence`, `municipalAnswers`, `undemanded_never_needed`, `untaxed_never_needed`, `construction_needed_iff`, `seat_always_covered`, `vague_demand_ambiguous`.
- **Frage an die Durchsicht:** Darf ein Auftraggeber eine Bestätigung der Gemeinde verlangen, obwohl § 82 Abs. 2 Z 4 nur das Finanzamt nennt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L36. Produktangabe und Gleichwertigkeit

§ 106 BVergG 2018 Abs. 6, RIS-Dokument `NOR40206807`:

Wortlaut [bvergg2018.106.6.criteria]: „Die maßgeblichen Kriterien für die Beurteilung der Gleichwertigkeit sind in der Leistungsbeschreibung anzugeben.“

Wortlaut [bvergg2018.106.6.details]: „Angaben über Fabrikat und Type der von ihm gewählten gleichwertigen Produkte“

§ 125 BVergG 2018 Abs. 7, RIS-Dokument `NOR40206826`:

Wortlaut [bvergg2018.125.7.example]: „Die in der Ausschreibung als Beispiele genannten Erzeugnisse gelten als angeboten, wenn vom Bieter keine anderen Erzeugnisse in die frei befüllbaren Felder des Leistungsverzeichnisses eingesetzt wurden.“

Wortlaut [bvergg2018.125.7.proof]: „Die Gleichwertigkeit ist vom Bieter nachzuweisen.“

Wortlaut [bvergg2018.125.7.fallback]: „Wenn die vom Bieter genannten Erzeugnisse nach sachverständiger Prüfung den in der Ausschreibung angeführten Kriterien der Gleichwertigkeit nicht entsprechen, gilt das ausgeschriebene Erzeugnis nur dann als angeboten, wenn der Bieter dies in einer zu seinem Angebot gesonderten Erklärung erklärt hat.“

| Entscheidung | Was sie sagt |
|---|---|
| BVwG 28.8.2026, W187 2347808-2 | Nur Hersteller oder Produktreihe: Das Produkt ist nicht eindeutig bezeichnet, eine Prüfung ist nicht möglich. Kriterien der Gleichwertigkeit sind Mindestanforderungen; volle Übereinstimmung mit dem Beispiel ist nicht verlangt. |
| BVwG 10.12.2021, W139 2246070-1 | Der Zusatz „oder gleichwertig“ beim angebotenen Produkt lässt die Wahl offen; der Mangel ist unbehebbar. |
| BVwG 3.4.2025, W187 2308098-2 | Nennt die Ausschreibung ein Beispiel und bleibt das Feld leer, gilt das Beispiel als angeboten. |

- **Unsere Lesart:** Ohne Beispiel und ohne Angabe ist kein Produkt angeboten. Gemessen wird nur an den genannten Kriterien.
- **Offen:** ob die gesonderte Erklärung auch bei unklarer Produktangabe hilft. Der Wortlaut regelt nur das nicht gleichwertige Produkt; die Entscheidung vom 28.8.2026 erwähnt nur, dass eine solche Erklärung fehlte. Nennt die Ausschreibung keine Kriterien, fehlt der Maßstab.
- **Nicht modelliert:** ob die Ausschreibung ein Produkt überhaupt nennen durfte (§ 106 Abs. 5), Alternativ- und Abänderungsangebote (§ 125 Abs. 4 und 5), Gütezeichen (§ 108).
- **Auswirkung:** Fälle `E-B-…` und `E-Q-…`.
- **In Lean:** `offeredAnswers`, `equivalenceAnswers`, `blank_offers_example`, `vague_entry_never_certain`, `unstated_criterion_ignored`, `fallback_saves_position`.
- **Frage an die Durchsicht:** Gilt das ausgeschriebene Produkt aufgrund der Erklärung auch dann als angeboten, wenn der Bieter nur einen Hersteller nennt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L37. Datenblatt: Werte, Sprache, Fassung, Nachreichung

§ 125 BVergG 2018 Abs. 2, RIS-Dokument `NOR40206826`:

Wortlaut [bvergg2018.125.2.language]: „Sofern in den Ausschreibungsunterlagen nicht ausdrücklich anderes festgelegt wird, ist das Angebot mit sämtlichen dazugehörenden Unterlagen (zB Prüfzertifikate) in deutscher Sprache und in Euro zu erstellen.“

§ 135 BVergG 2018 Abs. 1, RIS-Dokument `NOR40206836`:

Wortlaut [bvergg2018.135.1.criteria]: „Die Prüfung der Angebote erfolgt in technischer und wirtschaftlicher Hinsicht nach den in der Ausschreibung festgelegten Kriterien.“

| Entscheidung | Was sie sagt |
|---|---|
| BVwG 23.1.2025, W139 2302754-5 | Verlangt die Ausschreibung den Nachweis durch Datenblatt, muss jeder Wert der Anforderung und ihrer Norm zuordenbar sein. Der Prüfer darf ihn nicht aus einem anderen Ergebnis ableiten. |
| BVwG 16.12.2020, W187 2236898-2 | Zusage im Formular, aber das beigelegte Datenblatt zeigt einen anderen Wert: Es gilt das Datenblatt, der Mangel ist unbehebbar. |
| BVwG 23.7.2021, W139 2240743-1 | Ein nachträglich angepasstes Datenblatt ändert das Angebot und ist unzulässig. |
| BVwG 19.2.2020, W187 2227326-2 | Die Übersetzung eines rechtzeitigen Nachweises darf später kommen, weil sie den Inhalt nicht ändert (zu einem Eignungsnachweis). |

- **Unsere Lesart:** Ein eindeutig verfehlter Wert entscheidet. Ein fehlender Wert oder eine nicht erkennbare Norm bleibt offen und ist aufzuklären. „Aktuell“ ist ein Datenblatt, das das angebotene, lieferbare Modell beschreibt; das Datum entscheidet nicht (siehe L28).
- **Annahmen:** Die Entscheidung zur Übersetzung übertragen wir von Eignungsnachweisen auf Datenblätter. Ein fehlendes Datenblatt darf nachkommen, wenn das Produkt im Angebot eindeutig ist und die Ausschreibung nicht das Ausscheiden androht; eine Entscheidung genau dazu haben wir nicht gefunden. „Nicht zulässige Sprache“ heißt Übersetzung nötig, nicht Ausscheiden.
- **Nicht modelliert:** Änderungen im Verhandlungsverfahren; sie bleiben offen.
- **Auswirkung:** Fälle `E-W-…`, `E-S-…`, `E-O-…` und die `E-Z-…` zu Fassung und Modell.
- **In Lean:** `sheetAnswers`, `lateAnswers`, `languageAnswers`, `currentAnswers`, `one_failure_fails`, `missing_value_never_certain`, `assurance_irrelevant`, `changed_offer_never_accepted`, `threatened_sheet_never_accepted`, `german_always_allowed`, `changed_revision_open`, `predecessor_sheet_only_for_predecessor`.
- **Frage an die Durchsicht:** Darf ein fehlendes Datenblatt nachgereicht werden, wenn erst das Blatt zeigt, ob das eindeutig bezeichnete Produkt die Anforderungen erfüllt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L38. Andere Nachweiswege: Eigenerklärung, Datenbank, früheres Verfahren

§ 80 BVergG 2018 Abs. 2, 3 und 6, RIS-Dokument `NOR40276065`:

Wortlaut [bvergg2018.80.2.european]: „Der Bewerber oder Bieter kann seine Eignung sowie gegebenenfalls die Erfüllung der Auswahlkriterien auch durch die Vorlage einer Einheitlichen Europäischen Eigenerklärung“

Wortlaut [bvergg2018.80.2.below]: „Im Unterschwellenbereich ist der Bewerber oder Bieter jedenfalls auch zur Vorlage einer Erklärung darüber, dass er die vom öffentlichen Auftraggeber verlangten Eignungskriterien erfüllt und die festgelegten Nachweise auf Aufforderung unverzüglich beibringen kann (Eigenerklärung), berechtigt“

Wortlaut [bvergg2018.80.2.above]: „im Oberschwellenbereich bedarf es dazu einer Festlegung des öffentlichen Auftraggebers“

Wortlaut [bvergg2018.80.2.licences]: „In einer solchen Eigenerklärung sind die Befugnisse anzugeben, über die der Unternehmer konkret verfügt.“

Wortlaut [bvergg2018.80.3.evidence-before-award]: „hat der öffentliche Auftraggeber vor Zuschlagserteilung die Vorlage der festgelegten Nachweise vom Zuschlagsempfänger bzw. von der bzw. den Parteien der Rahmenvereinbarung jedenfalls zu verlangen“

Wortlaut [bvergg2018.80.6.earlier]: „Ein Unternehmer muss im Oberschwellenbereich jene Nachweise nicht vorlegen, die dem öffentlichen Auftraggeber bereits in einem früheren Vergabeverfahren im Oberschwellenbereich vorgelegt wurden und geeignet sind, die Eignung nachzuweisen.“

| Entscheidung | Was sie sagt |
|---|---|
| VwGH 12.9.2016, Ra 2015/04/0081 (BVergG 2006) | Bei bloßer Eigenerklärung ist der fehlende Nachweis kein Mangel, sondern „ein Wesenselement“ dieses Weges. Der Verweis auf ein Verzeichnis führt den Nachweis dagegen schon; fehlt dort etwas, folgt die Mängelbehebung, auch wenn daneben eine Eigenerklärung liegt. |
| BVwG 12.10.2018, W139 2200549-1 (BVergG 2006) | Der Firmencode im Formular der Eigenerklärung allein ist noch kein Verweis auf das Verzeichnis. Wer daneben den Nachweis vorlegt, verlässt aber die bloße Eigenerklärung. |
| BVwG 8.8.2022, W139 2253938-1 | Ein im Kataster liegender, zu alter Strafregisterauszug ist ein behebbarer Mangel; eine Aufforderung. |
| BVwG 25.9.2026, W139 2338627-2 (Sektorenbereich) | Liegen für ein Unternehmen einige Nachweise vor, ist die Aufforderung zu den fehlenden schon die Mängelbehebung; eine Eigenerklärung kann nicht mehr nachkommen. |

Die Erläuterungen zu § 80 (69 BlgNR XXVI. GP) sagen: Die Verwendung der Europäischen Eigenerklärung „ist ein Recht des Unternehmers, nicht aber eine Verpflichtung“. Die bloße Erklärung, „befugt“ zu sein, ist „keinesfalls ausreichend“. Bei einem Verweis auf frühere Nachweise hat der Unternehmer das Verfahren und die vergebende Stelle zu bezeichnen.

- **Unsere Lesart:** Die anderen Wege sind keine eigene Anforderung. Für jeden verlangten Nachweis genügt ein Weg; wer keinen nutzt und den Nachweis vorlegt, hat nichts verfehlt.
- **Offen:** ob eine Eigenerklärung ohne Befugnisse für die übrigen Nachweise genügt; ob ein Verweis auf ein früheres Verfahren ohne dessen Bezeichnung genügt (die Pflicht steht nur in den Erläuterungen, oft auch in der Ausschreibung); ob die Eigenerklärung für einen fehlenden Nachweis noch zählt, wenn andere schon vorliegen.
- **Annahmen:** Ein Verweis auf ein früheres Verfahren führt den Nachweis wie der Verweis auf ein Verzeichnis. Fehlt der Firmencode, kommt es darauf an, ob der Eintrag trotzdem eindeutig zu finden ist. Entscheidungen dazu haben wir nicht gefunden.
- **Übergang:** Bis 28.2.2026 sah Abs. 2 die einfache Eigenerklärung nur für den Unterschwellenbereich vor (`NOR40206781`). Für vorher eingeleitete Verfahren gilt die Regel über die Zulassung im Oberschwellenbereich nicht; das ist nicht codiert.
- **Nicht modelliert:** Bewerber mit Subunternehmern oder Bietergemeinschaften (je Unternehmen einzeln zu prüfen), falsche Eigenerklärungen (§ 78 Abs. 1 Z 10), Ausschreibungen, die das Fehlen mit Ausscheiden bedrohen, § 155 Abs. 3 und 4.
- **Auswirkung:** Fälle `E-X-…` und `E-Y-…`.
- **In Lean:** `routeAnswers`, `lastCallAnswers`, `anyOf_all_true`, `fitting_document_suffices`, `nothing_never_suffices`, `declaration_never_enough_before_award`, `declaration_beside_document_irrelevant`, `european_declaration_always_allowed`, `simple_declaration_needs_admission`, `earlier_proof_only_above`, `first_request_after_declaration`, `proof_leaves_one_call`, `bare_code_is_no_proof`.
- **Frage an die Durchsicht:** Gilt BVwG W139 2338627-2 auch außerhalb des Sektorenbereichs und dann, wenn wirklich eine Eigenerklärung vorliegt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L39. Gemeinsame Vertretung: nur eine Person hat unterschrieben

§ 127 BVergG 2018 Abs. 1 Z 9, RIS-Dokument `NOR40206828`:

Wortlaut [bvergg2018.127.1.z9.paper-offer]: „bei Angeboten in Papierform Datum und rechtsgültige Unterfertigung des Bieters“

§ 138 BVergG 2018 Abs. 1, RIS-Dokument `NOR40276075`:

Wortlaut [bvergg2018.138.1.clarification]: „werden Mängel festgestellt, so ist, sofern die Unklarheiten für die Beurteilung der Angebote von Bedeutung sind, vom Bieter eine verbindliche Aufklärung zu verlangen“

§ 141 BVergG 2018 Abs. 1 Z 7, RIS-Dokument `NOR40206842`:

Wortlaut [bvergg2018.141.1.z7.defects]: „fehlerhafte oder unvollständige Angebote, wenn deren Mängel nicht behoben wurden oder nicht behebbar sind“

| Entscheidung | Was sie sagt |
|---|---|
| VwGH 15.12.2006, 2005/04/0091 (BVergG 1997) | Von zwei gemeinsam vertretungsbefugten Geschäftsführern hatte einer unterschrieben. Der andere kann ihn ermächtigen, allein zu vertreten. Es „reicht es aus, dass eine derartige Vollmacht bis zum Ende der Angebotsfrist erteilt wurde“; offengelegt werden muss sie mit dem Angebot nicht. Bei Unklarheiten „hat der Auftraggeber“ Aufklärung zu verlangen. |
| VwGH 22.4.2010, 2008/04/0077 (BVergG 2006) | Das Fehlen einer rechtsgültigen Unterfertigung ist ein unbehebbarer Mangel. Das Erkenntnis von 2006 ist „auch hier maßgeblich“. |
| VGW 9.7.2020, VGW-123/077/6406/2020 (BVergG 2018) | Die nachgereichte Vollmacht trug nur das Datum des Tages, an dem die Teilnahmefrist um 12 Uhr endete. Ob sie rechtzeitig erteilt war, blieb damit offen; die verlangte qualifizierte Signatur mit Zeitstempel fehlte. |
| LVwG Vorarlberg 10.2.2025, LVwG-314-3/2024-S2 (BVergGKonz 2018) | Verlangt die Ausschreibung die Vollmacht mit dem Angebot und nennt sie ihr Fehlen einen unbehebbaren Mangel, ist auszuscheiden (siehe L22). |

- **Unsere Lesart:** Diese Rechtsprechung gilt nach dem BVergG 2018 weiter, auch für elektronische Angebote. Wer nur gemeinsam vertritt und allein signiert, bindet den Bieter nur mit einer Vollmacht, die bis zum Ende der Angebotsfrist erteilt war. Eine spätere Vollmacht oder Genehmigung hilft nicht; das folgern wir aus den beiden Erkenntnissen, ausdrücklich gesagt ist es dort nicht.
- **Aufklärung:** Liegt keine Vollmacht vor und wurde nicht gefragt, ist das Ergebnis offen und der Bieter zu fragen. Nachgereicht werden kann der Beleg für eine rechtzeitige Vollmacht, nicht die Vollmacht selbst.
- **Vorgabe der Ausschreibung:** Manche Ausschreibungen verlangen eine Vollmacht, die vor der Unterfertigung des Angebots unterschrieben wurde. Das ist strenger als das Fristende (`before_signing_is_stricter`). Gilt die Vorgabe nur für Personen, die nicht als vertretungsbefugt im Firmenbuch stehen, ist offen, ob sie auch gemeinsam Vertretungsbefugte erfasst.
- **Nicht modelliert:** die Folge, wenn eine Vollmacht den Bieter bindet, aber die strengere Vorgabe verfehlt; Anscheinsvollmacht; Abweichungen zwischen Firmenbuch und tatsächlicher Bestellung; Bietergemeinschaften (je Mitglied einzeln zu prüfen); Form der Vollmacht.
- **Auswirkung:** Fälle `E-J-…`.
- **In Lean:** `Signing.answers`, `Signing.clarify`, `PowerDemand.answers`, `sole_signature_binds`, `joint_alone_never_binds`, `power_in_time_binds`, `late_power_never_binds`, `attachment_irrelevant`, `clarify_iff`, `unasked_joint_needs_clarification`, `date_only_stays_open`, `before_signing_is_in_time`, `before_signing_is_stricter`, `not_binding_not_repairable`.
- **Frage an die Durchsicht:** Gibt es eine Entscheidung zum BVergG 2018, die eine nach dem Fristende erteilte Genehmigung zulässt? Was gilt, wenn die Vollmacht zwischen Unterfertigung und Fristende erteilt wurde und die Ausschreibung sie vor der Unterfertigung verlangt?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L40. Ende der Stillhaltefrist: Verordnung 1182/71 oder AVG

§ 67 BVergG 2018, RIS-Dokument `NOR40206768`:

Wortlaut [bvergg2018.67.regulation-1182-71]: „findet auf Fristen die Verordnung (EWG, EURATOM) Nr. 1182/71 zur Festlegung der Regeln für die Fristen, Daten und Termine, ABl. Nr. L 124 vom 08.06.1971 S. 1, Anwendung“

§ 144 BVergG 2018 Abs. 1, RIS-Dokument `NOR40276077`:

Wortlaut [bvergg2018.144.1.length]: „Sie beträgt bei einer Übermittlung bzw. Bereitstellung auf elektronischem Weg 10 Tage, bei einer Übermittlung über den Postweg oder einen anderen geeigneten Weg 15 Tage.“

§ 333 BVergG 2018, RIS-Dokument `NOR40207034`:

Wortlaut [bvergg2018.333.avg]: „sind die Bestimmungen des AVG mit Ausnahme der §§ 1 bis 5 sowie des IV. Teiles in den Verfahren vor dem Bundesverwaltungsgericht nach diesem Bundesgesetz sinngemäß anzuwenden“

| Quelle | Was sie sagt |
|---|---|
| Verordnung (EWG, Euratom) Nr. 1182/71, Art. 3 Abs. 4 | Eine Frist, die an einem Feiertag, Sonntag oder Sonnabend enden würde, endet mit dem folgenden Arbeitstag. Karfreitag und 24. Dezember sind nicht genannt. |
| § 33 Abs. 2 AVG | Nennt neben Samstag, Sonntag und gesetzlichem Feiertag auch Karfreitag und 24. Dezember. |
| Erläuterungen 69 BlgNR XXVI. GP zu § 144 und zu § 343 | Zur Stillhaltefrist wird auf § 67 verwiesen, für die Antragsfristen auf die §§ 32 f. AVG. |
| BVwG 31.10.2025, W139 2318108-2 | Die Stillhaltefrist ist materiellrechtlich, richtet sich an den Auftraggeber und läuft unabhängig von der Antragsfrist. |
| BVwG 29.1.2021, W273 2238848-1 | Berechnet auch die „Stillhaltefrist“ nach den §§ 32 und 33 AVG. |

- **Unsere Lesart:** Nach § 67 gilt die Verordnung. Das Modell rechnet beide Wege und nennt ein Ergebnis nur sicher, wenn sie übereinstimmen.
- **Folge:** Fällt der letzte Tag auf den Karfreitag oder den 24. Dezember, endet die Stillhaltefrist nach der Verordnung vor der Antragsfrist. Ein Zuschlag dazwischen wäre wirksam, obwohl ein Antrag noch rechtzeitig wäre. Das widerspricht dem Zweck, den das Bundesverwaltungsgericht der Stillhaltefrist zuschreibt. Der Karfreitag und der 24. Dezember sind keine gesetzlichen Feiertage nach dem Feiertagsruhegesetz; ob sie nach Art. 2 der Verordnung als Feiertage mitgeteilt wurden, haben wir nicht geprüft.
- **Auswirkung:** `F-Z-Weihnachten`, `F-Z-Karfreitag`.
- **In Lean:** `Reading.standstillAvg`, `standstillEnd`, `standstill_never_after_review`, `same_end_on_open_day`, `avg_same_end`, `award_while_review_open`.
- **Frage an die Durchsicht:** Endet die Stillhaltefrist am Karfreitag oder am 24. Dezember? Hat ein Gericht über einen Zuschlag zwischen den beiden Enden entschieden?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L41. „bis spätestens 7 Tage vor Ablauf“ der Angebotsfrist

§ 343 BVergG 2018 Abs. 3, RIS-Dokument `NOR40207044`:

Wortlaut [bvergg2018.343.3.extension]: „können über den in Abs. 1 genannten Zeitraum hinaus bis spätestens 7 Tage vor Ablauf der Angebotsfrist, der Frist zur Vorlage der Wettbewerbsarbeiten oder der Teilnahmeantragsfrist eingebracht werden, sofern diese Frist mehr als 17 Tage beträgt“

| Quelle | Was sie sagt |
|---|---|
| Erläuterungen 69 BlgNR XXVI. GP zu § 343 Abs. 3 | Keine Frist im Sinn des AVG, sondern ein Endzeitpunkt; § 33 AVG ist nicht anzuwenden. |
| VwGH 26.9.2012, 2008/04/0161, und VwSlg. 17.299 A/2007 (BVergG 2006) | Verfahrensrechtliche Frist. Bei drei Tagen und Fristende am 19.5.2006 war der 15.5. der letzte Tag; der Antrag vom 16.5. war verspätet. |
| BVwG 11.7.2025, W606 2315308-2, und 29.8.2025, W606 2314800-2 | Folgt der Rechtsprechung des Verwaltungsgerichtshofs auch zum BVergG 2018. |

- **Unsere Lesart:** Keine. Codiert sind drei Wege: der siebte Tag vor dem Ablauf; sieben volle Tage dazwischen, also der achte Tag davor; und dieser verschoben, wenn er geschlossen ist. Wer sicher gehen will, bringt den Antrag spätestens am achten Tag davor ein, bei einem geschlossenen Tag am offenen Tag davor.
- **Zum Wortlaut:** Bei einer Angebotsfrist von genau 17 Tagen fällt der siebte Tag vor dem Ablauf auf den zehnten Tag nach der Bekanntmachung (`seventeen_days`). Als Endzeitpunkt gelesen bringt Abs. 3 also gerade ab „mehr als 17 Tagen“ etwas, bei sieben vollen Tagen erst ab 19. Das spricht für die Erläuterungen, die Rechtsprechung dagegen.
- **Annahme:** Die Dauer der Angebotsfrist zählt ab dem Tag nach der Bekanntmachung. Wird die Angebotsfrist verlängert, gilt das neue Ende nur, solange die Antragsfrist noch läuft (VwGH 4.7.2016, Ra 2016/04/0023); das ist nicht modelliert.
- **Auswirkung:** `F-A-siebter-Tag`, `F-A-Sonntag`.
- **In Lean:** `Backward`, `backwardEnd`, `tenderEnd`, `full_days_one_earlier`, `seventeen_days`, `extension_never_shortens`, `vwgh_2007_example`.
- **Frage an die Durchsicht:** Gilt die Zählweise von 2007 für das BVergG 2018 trotz der Erläuterungen? Verschiebt sich ein zurückgerechnetes Fristende, das auf ein Wochenende fällt, und wohin?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______

## L42. Zuschlag ohne Mitteilung und Ausnahmen von der Stillhaltefrist

§ 143 BVergG 2018 Abs. 1, RIS-Dokument `NOR40276076`:

Wortlaut [bvergg2018.143.1.notice]: „Der öffentliche Auftraggeber hat den im Vergabeverfahren verbliebenen Bietern mitzuteilen, welchem Bieter der Zuschlag erteilt werden soll.“

§ 144 BVergG 2018 Abs. 1, RIS-Dokument `NOR40276077`:

Wortlaut [bvergg2018.144.1.void]: „Der öffentliche Auftraggeber darf den Zuschlag bei sonstiger absoluter Nichtigkeit nicht vor Ablauf der Stillhaltefrist erteilen.“

§ 144 BVergG 2018 Abs. 1, RIS-Dokument `NOR40276077`:

Wortlaut [bvergg2018.144.1.no-standstill]: „Keine Stillhaltefrist besteht, wenn eine Leistung aufgrund einer Rahmenvereinbarung oder eines dynamischen Beschaffungssystems vergeben werden soll.“

§ 143 BVergG 2018 Abs. 2 Z 3, RIS-Dokument `NOR40206844`:

Wortlaut [bvergg2018alt.143.2.z3.call-off]: „eine Leistung aufgrund einer Rahmenvereinbarung oder eines dynamischen Beschaffungssystems vergeben werden soll“

- **Unsere Lesart:** Ohne Mitteilung beginnt keine Stillhaltefrist, also ist der Zuschlag nicht schon nach § 144 nichtig. Das Unterlassen kann in einem Feststellungsverfahren zur Nichtigerklärung führen (VwGH 3.7.2025, Ro 2023/04/0039).
- **Abrufe:** In Verfahren, die vor dem 1.3.2026 eingeleitet wurden, war bei Abrufen aus Rahmenvereinbarungen schon die Mitteilung nicht nötig. Seither ist sie es bei mehreren Teilnehmern, eine Stillhaltefrist gibt es weiterhin nicht. Für die Frage nach der Nichtigkeit macht das keinen Unterschied.
- **Freiwillige Mitteilung:** Bei einem einzigen Bieter und in den genannten Verhandlungsverfahren nimmt das Modell auch dann keine Stillhaltefrist an, wenn der Auftraggeber freiwillig mitteilt. Das Gesetz sagt das nicht ausdrücklich.
- **Auswirkung:** `F-Z-Abruf`, `F-Z-einziger-Bieter`, `F-Z-ohne-Mitteilung`.
- **In Lean:** `Exemption`, `runs`, `exempt_never_void`.
- **Frage an die Durchsicht:** Löst eine freiwillige Mitteilung die Stillhaltefrist aus?

Ergebnis: ☐ zutreffend · ☐ anders zu lesen · ☐ strittig — Beleg (Kommentar, Entscheidung): ______  Anmerkung: ______
