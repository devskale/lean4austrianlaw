# Methodik

Leitsatz: Bewiesen wird, was das Modell unter einer offen daliegenden Lesart folgt. Nicht bewiesen wird die Lesart.

Diese Seite wird geführt: Sie beschreibt, was wir tun, warum wir es so tun, und was sich ändert. Stand und Änderungen stehen unten im Protokoll.

## 1. Frage und Zweck

Gesetze sind Regelwerke mit Zahlen, Fristen und Bedingungen. Wir übersetzen Vorschriften so in Lean 4, dass ein Beweisprüfer nachrechnen kann, was die Regeln für jeden denkbaren Fall ergeben. Zweck ist dreierlei:

1. Eine Rechtsfrage für alle Fälle beantworten, nicht nur für Beispiele.
2. Jede Zahl und jedes Zitat an eine archivierte Fassung des Gesetzestextes binden, sodass eine Änderung des Gesetzes die Prüfung an der betroffenen Stelle abbrechen lässt.
3. Offenlegen, was bewiesen, was nur gelesen und was angenommen ist.

## 2. Die Vertrauenskette

| Glied | Was es ist | Wer bürgt dafür |
|---|---|---|
| Quelle | RIS-Dokument im XML, mit Prüfsumme archiviert | Skript: Prüfsumme, Sammelhash, Zeitgrenzen gegen die Dokumentliste |
| Aussage | Fundstelle und wörtliches Zitat aus dem Dokument | Skript: Ausschnitt muss an der Stelle stehen |
| Definition | Zahlen und Regeln in Lean, geschrieben von Menschen | Lesart. Niemand beweist sie; sie ist nachlesbar |
| Satz | Eigenschaft der Definition für alle Eingaben | Lean-Kernel, nur mit drei Standardaxiomen |
| Fall | Konkrete Eingabe und Ergebnis | Lean-Kernel durch Rechnung |

Zwei Glieder sind Interpretation: die Aussage (was gehört zur Regel) und die Definition (wie ist sie gelesen). Drei Glieder sind Maschinenprüfung. Ein Beweis ist ein korrekt rechnender Taschenrechner; ob die richtige Formel eingegeben wurde, entscheidet die Lesart.

## 3. Die fünf Prüf-Ebenen

| Ebene | Was geprüft wird | Wovon | Wie | Grenze |
|---|---|---|---|---|
| 1 Archiv | Jede Datei ist der abgerufene Stand; die Stichtagsliste passt zu den Zeitangaben | 16 Gesetze und 5 Kundmachungen, 6.744 XML-Dateien | SHA-256 je Datei, Sammelhash, Dokumentlisten, Kopfdaten; offline | Prüft Integrität, nicht rechtliche Verbindlichkeit |
| 2 Inventar | Schlüssel eindeutig, Nummern aufsteigend und lückenlos, Status stimmig | Die vier Gesetze des ersten Korpus: 2.080 geltende, 583 außer Kraft getretene Stellen; dazu SFBG (16 geltende), MRG und zehn Baugesetze mit 973 geltenden Dokumenten | Skript liest das XML, Lean prüft die Struktur; der Prüfer hat eigene Sätze und Gegenproben | Struktur, nicht Inhalt |
| 3 Aussagen | Jede Aussage steht wörtlich an ihrer Stelle; Betrag und Stichtag jedes Tabelleneintrags stehen im Text | 196 Aussagen in §§ 2, 12–16, 20, 46–48, 67, 78–82, 85–87, 106, 109, 125–127, 135, 138, 141, 143, 144, 165, 333, 343, 344, 354 und 376 sowie Anhängen X und XI BVergG 2018, in den Schwellenwert-Kundmachungen und in §§ 29 und 49k MRG | Skript: Ausschnitt im XML; Regel-, Theorem- und Fallbezug gegen den Lean-Bericht | Die Auswahl der Aussagen ist Lesung |
| 4 Modell | Fälle rechnen richtig; die Regeln haben bewiesene Eigenschaften | 36 Fälle, 33 Lose, 17 Mietfälle, 20 Nachweisfälle, 20 Signaturfälle, 28 Fristfälle, 196 Eignungsfälle, 422 Sätze im Axiomaudit | Kernel rechnet die Fälle; allgemeine Sätze sind bewiesen; Axiomaudit; verbotene Konstrukte werden abgewiesen | Gilt unter der Lesart |
| 5 Querverweise | Jeder innerer Verweis nennt eine geltende Stelle desselben Gesetzes | 4.518 innere Verweise in 15 Gesetzen, bewiesen; sechs ohne Ziel (ABGB § 870 → § 55, § 904 → § 704, § 953 → § 952; MRG § 37 → § 44, § 59 → § 29a; K-BO 1996 § 7 → § 7b). Dazu 2.839 Verweise auf Absätze, Ziffern und Buchstaben ohne die Bauordnungen, 17 ohne Ziel | Skript sammelt und ordnet und setzt die Schlüssel der geltenden Stellen als Zahlen in einen Suchbaum; Lean beweist, dass der Baum sortiert ist und genau diese Stellen trägt, dass die Zahlen die Schlüssel unterscheiden und dass jeder Verweis sein Ziel findet oder in der bewiesenen Liste ohne Ziel steht | Die Einordnung als innerer Verweis ist Lesung; die äußeren, zeitlich bestimmten und Änderungsanweisungen zählt nur das Skript |

## 4. Korpus: warum diese Gesetze

Die folgende Begründung betrifft die vier Gesetze des ersten Korpus. Miet- und Baurecht sind am 21.12.2026 auf Wunsch des Projektinhabers dazugekommen, siehe unten.

### Der Gesamtkorpus

Das RIS führt das konsolidierte Bundesrecht in 442.668 Dokumenten über alle Fassungen; am 10.12.2026 sind 158.979 in Kraft. Die Zahl der Vorschriften selbst nennt die Schnittstelle nicht, offenesrecht.at zählt 10.691 Gesetze und Verordnungen. Unsere vier Gesetze sind 2.080 der 158.979 geltenden Dokumente, also 1,3 Prozent.

Für das Vergaberecht gibt es einen eigenen RIS-Index, "97 Öffentliches Auftragswesen". Er führt am selben Stichtag 15 Rechtsvorschriften mit 753 geltenden Dokumenten:

| Art | Vorschrift | Dokumente | bei uns |
|---|---|---|---|
| Bundesgesetz | BVergG 2018 | 400 | archiviert, inventarisiert, §§ 12–16 inhaltlich |
| Bundesgesetz | BVergGVS 2012 (Verteidigung und Sicherheit) | 166 | archiviert, inventarisiert |
| Bundesgesetz | BVergGKonz 2018 (Konzessionen) | 134 | archiviert, inventarisiert |
| Bundesgesetz | SFBG (Straßenfahrzeug-Beschaffungsgesetz) | 16 | archiviert |
| Verordnung | VergBmV 2026 (Metadaten, Kerndatenquellen, Standardformulare) | 5 | fehlt |
| Verordnung | Sanktionsmaßnahmen-Verordnung 2022 | 6 | fehlt |
| Verordnung | SFBG-Statistik-Verordnung 2025 | 3 | fehlt |
| Kundmachung | Schwellenwerte, BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026, 215/2026 | 17 | archiviert, inventarisiert, an die Schwellenwert-Tabelle gebunden; 215/2026 nur mit § 3 |
| Kundmachung | Bekanntmachungsverfahren, BGBl. II Nr. 105/2012 und 36/2006 | 4 | fehlt |
| Kundmachung | Durchführungsbeschluss Nichtwirtschaftlichkeit, BGBl. II Nr. 163/2022 | 2 | fehlt |

Von den vier Bundesgesetzen des Vergaberechts haben wir alle, von den fünf Schwellenwert-Kundmachungen alle, von den übrigen Verordnungen und Kundmachungen keine. Nach Dokumenten sind es 733 von 753. Ein "Vergabekontrollgesetz 2018" gibt es auf Bundesebene nicht; nur Länder haben eines. Das Nachprüfungsverfahren steht im vierten Teil des BVergG 2018. Eine "Vergabeverordnung 2018" steht heute nicht im Index und wird im Gesetz nicht erwähnt.

### Auswahlkriterien

Ein Gesetz kommt in den Korpus, wenn drei Bedingungen erfüllt sind:

1. **Eine konkrete Frage verlangt es.** Die Rechtsfrage, die beantwortet werden soll, stützt sich auf das Gesetz, oder eine bereits erfasste Vorschrift verweist darauf.
2. **Es ist maschinenlesbar und stabil abrufbar.** Das RIS führt es konsolidiert mit bleibenden Dokumentnummern und Zeitgrenzen je Fassung.
3. **Seine Regeln sind präzise genug für einen Beweis.** Zahlen, Fristen und Bedingungen lassen sich ohne offene Wertung als Regel schreiben. Was nur Auslegung ist, wird dokumentiert, nicht bewiesen.

### Die drei Vergabegesetze als Paket

Das Vergaberecht 2018 besteht aus drei Bundesgesetzen: BVergG 2018 für öffentliche Auftraggeber, BVergGKonz 2018 für Konzessionen, BVergGVS 2012 für den Verteidigungs- und Sicherheitsbereich. Sie teilen die Stammfassung BGBl. I Nr. 65/2018 bzw. sind aufeinander bezogen: BVergGVS 2012 verweist in § 4 auf §§ 168 bis 175 BVergG 2018, und die Novelle BGBl. I Nr. 8/2026 änderte alle drei zugleich. Eines davon allein zu archivieren ließee Verweise ins Leere laufen. Deshalb alle drei.

### Das ABGB als Grundlage und Maßstab

Das ABGB ist das allgemeine Zivilrecht. Der Zuschlag ist ein Vertrag nach ABGB, und Fragen der Nichtigkeit oder des Schadensersatzes im Vergabeverfahren führen in es hinein. Es entspricht dem BGB im Schwesterprojekt lean4germanlaw und macht die Ansätze vergleichbar. Mit 1.333 Paragraphen und knapp 200 Jahren Änderungen ist es zudem der Härtetest für die Werkzeuge: Erste Ergebnisse sind drei tote Verweise in gültigem Text, § 870 auf den 1938 aufgehobenen § 55, § 904 auf den aufgehobenen § 704 und § 953 auf den aufgehobenen § 952.

Ehrlicherweise: Im ABGB ist noch kein Paragraph inhaltlich bearbeitet. Sein Wert liegt bisher in Archiv, Inventar und Querverweisprüfung.

### Mietrecht und Baurecht

Das MRG ist Bundesrecht und führt Beträge, Fristen und Stichtage; es erfüllt die drei Kriterien. Zum Kern gehören noch das Richtwertgesetz und das Mieten-Wertsicherungsgesetz (seit 1.1.2026).

Baurecht ist in Gesetzgebung Landessache. Statt eines Gesetzes gibt es je Land ein eigenes, in Salzburg zwei. Archiviert sind alle neun Länder. Nicht erfasst sind Raumordnungsgesetze, Bautechnikverordnungen und OIB-Richtlinien.

Beide Gebiete stehen auf den Ebenen 1, 2 und 5. Aussagen und eine Regel (Ebenen 3 und 4) gibt es bisher nur im Mietrecht: die Mindestbefristung nach § 29 MRG. Bei den Bauordnungen ist nur geprüft, ob der genannte Paragraph besteht: Die Länder zeichnen Ziffern und Buchstaben im RIS uneinheitlich aus (Wien "Punkt C lit. d", Tirol "lit. a Z 1"), und eine Probe auf der feineren Ebene ergab überwiegend Lesefehler des Skripts.

### Warum nicht weniger

Weniger als die drei Vergabegesetze hieße, den Gegenstand zu zerschneiden, weil sie ein Paket sind. Das ABGB streichen würde den Maßstab und den Härtetest kosten und die Vergleichbarkeit mit dem deutschen Projekt aufgeben.

### Warum nicht mehr

Mehr Gesetze kosten beim Archiv und Inventar nur Minuten, inhaltlich aber den ganzen Aufwand von Aussage, Modell und Beweis. Ein Gesetz ohne bearbeitete Frage hätte eine geprüfte Struktur, aber keinen geprüften Inhalt. Deshalb gilt: Tiefe zuerst im Gesetz, das die Frage beantwortet; Breite nur, wo eine Frage sie verlangt.

Den ganzen Korpus zu archivieren wäre technisch möglich, brächte aber ohne Fragen keine bewiesene Aussage. Er würde nur den Speicher und die Abrufzeit beim RIS vergrößern.

### Regel für weitere Gesetze

| Kandidat | Grund | Stand |
|---|---|---|
| Die fünf Schwellenwert-Kundmachungen | Rechtsgrundlage der Beträge in den Fußnoten zu § 12; seit 10.12.2026 archiviert und an die Tabelle gebunden | erledigt |
| Übrige Paragraphen des BVergG 2018 (375) | Ausschlussgründe, Fristen, Zuschlag, Nachprüfungsverfahren | Vor weiteren Gesetzen |
| SFBG | Beschaffung sauberer Straßenfahrzeuge; verweist auf die Vergabevorschriften | Text seit 23.12.2026 archiviert; inhaltlich erst bei der Frage "Gilt das SFBG für diesen Auftrag?" |
| Verordnungen des Index | VergBmV regelt Metadaten und Standardformulare, die in den Anlagen des BVergG 2018 vorausgesetzt werden | Wenn eine Frage sie braucht |

## 5. Auswahl der Paragraphen

Die ersten fünf Paragraphen sind §§ 12 bis 16 BVergG 2018: Schwellenwerte, geschätzter Auftragswert und Lose. Sie sind bewusst gewählt:

- Die Antwort hängt von Zahlen, Stichtagen und Auftraggeberkategorie ab; das ist eine Rechnung.
- Die Grenzfälle sind eindeutig ("mindestens", "nicht erreicht", "weniger als", "nicht übersteigt").
- Die Stichtagsabhängigkeit zwingt, den Fassungsverlauf sauber zu behandeln.
- Es lässt sich zeigen, was passiert, wenn Tatsachen ungeklärt sind.

Die Regel für die nächsten Paragraphen ist dieselbe wie für Gesetze: zuerst solche, deren Regeln präzise sind und die eine praktische Frage beantworten; Streitfragen der Auslegung werden dokumentiert oder in zwei Lesarten geführt, nicht stillschweigend entschieden.

## 6. Was bewiesen, was gelesen, was angenommen ist

**Bewiesen** (Lean-Kernel, nur `propext`, `Quot.sound`, `Classical.choice`):

- Die 36 Fälle und 33 Lose liefern die hinterlegten Ergebnisse.
- Ein als sicher ausgegebenes Ergebnis gilt für jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls.
- Ein offenes Ergebnis eines auswertbaren Falls hat in jede Richtung einen Zeugen.
- Ein sicheres Ergebnis gibt es nur für einen Kalendertag ab dem Inkrafttreten des Gesetzes und ein gültiges Intervall.
- Die Schwellenwert-Suche hat die zeitliche Semantik: vor der ersten Kundmachung der Gesetzestext, am Stichtag der neue Betrag, am Tag davor der alte.
- Die Auflösung der inneren Verweise der 15 Gesetze, bis auf sechs genannte.
- Welche der gesammelten Verweise auf Absätze, Ziffern und Buchstaben in der Liste der geltenden Stellen fehlen (17). Dass verschiedene Stellen verschiedene Zahlen haben, prüft hier das Skript.
- Die Eigenschaften des Inventarprüfers.

**Gelesen** (Skripte nach Regeln, vom Menschen festgelegt):

- Welche Stellen eines Dokuments Normtext sind.
- Welche Fundstellen als Verweis gelten und ob sie die eigene Vorschrift meinen.
- Welche Aussagen eine Vorschrift hat und wo sie genau steht.

**Angenommen** (Fallprämissen, keine Behauptung des Modells):

- Auftragsart, Einstufung nach Anhang XVI, Auftraggeberkategorie, geschätzter Auftragswert und Stichtag eines Falls.
- Dass die konsolidierte RIS-Fassung den Fall richtig wiedergibt; Übergangsrecht ist nicht erfasst.
- Dass ein öffentlicher Auftraggeber nach dem 2. Teil des BVergG 2018 vergibt: kein Sektorenauftraggeber (§ 185), keine Konzession, kein Auftrag nach dem BVergGVS 2012, keine Ausnahme vom Geltungsbereich.
- Dass der Schwellenwert zum Zeitpunkt der Schätzung nach § 13 Abs. 3 maßgeblich ist.
- Dass die Beträge einer Kundmachung ab dem in ihr genannten Anwendungstag gelten, auch wenn sie später kundgemacht wurde (BGBl. II Nr. 214/2026: kundgemacht im Juli 2026, anzuwenden ab 1.1.2026).
- Unbelegt führbar sind Auftraggeberkategorie, Einstufung nach Anhang XVI und Wert; Auftragsart, Stichtag, Loswerte und Losauswahl gehen als feste Werte ein. Einzelheiten in [Modell und Grenzen](modell.md).

## 7. Gegenproben und Audits

- **Axiomaudit:** Alle Sätze werden auf ihre Axiomabhängigkeit geprüft. Zulässig sind nur die drei Standardaxiome; ein `sorry` oder eigenes Axiom fällt auf.
- **Verbotene Konstrukte:** Der Gesamtlauf weist `sorry`, `native_decide`, `axiom`, `implemented_by`, `extern`, `unsafe`, `partial` und `#eval` in den Lean-Dateien ab. Sie könnten die kompilierte Ausgabe vom bewiesenen Term trennen.
- **Quellenbindung:** Wird eine Zahl im Bericht, ein Zitat in der Abschnittsdatei oder eine Regelbindung im Manifest geändert, schlägt die Prüfung fehl. Das ist mit drei Gegenproben belegt.
- **Inventarprüfer:** Neun Gegenproben an einer Beispieldatei zeigen, dass doppelte Schlüssel, Lücken, falsche Reihenfolge und unstimmige Status abgelehnt werden.
- **Zweite Umsetzung:** `scripts/gegenprobe.py` liest Beträge und Stichtage aus den Quellausschnitten des Manifests und rechnet Tabelle, Fälle und Lose unabhängig von Lean nach. In Lean stimmt eine zweite, nach dem Jahr des Stichtags geschriebene Schwellenwert-Funktion für jeden gültigen Tag mit der ersten überein. Ein geändertes Ergebnis, ein geänderter Betrag und eine geänderte Zeichenkette in `Wortlaut.lean` werden abgelehnt; das ist mit vier Gegenproben belegt.
- **Fremde Befunde:** Sechs Verweisstellen aus austrian-law-lean sind am eigenen RIS-Abruf auf Absatz- und Ziffernebene nachgerechnet und bestätigt (`scripts/fremdbefunde.py`). Das prüft deren Befunde und unser Werkzeug zum Lesen der Gliederung, nicht unser Modell der §§ 12 bis 16.
- **Verweise auf Absätze und Ziffern:** `scripts/fine_references.py` muss bei jedem Lauf fünf bekannte Verweisketten richtig zerlegen und an den archivierten Paragraphen aus austrian-law-lean genau die fünf fehlenden Ziele finden, ohne ihre Fundstellen zu kennen. Ein Ziel, das besteht, aber einen anderen Inhalt bekommen hat (EPG § 5 Abs. 2), findet die Prüfung nicht.
- **Was fehlt:** Eine Gegenprobe durch eine zweite Person. Modell, zweite Umsetzung und Erwartungen stammen von derselben Hand; eine gemeinsame falsche Lesart bleibt unentdeckt. Siehe [Lean-Nachweise im Vergleich](lean-nachweise.md).

## 8. Ablauf und Werkzeuge

| Schritt | Werkzeug | Netz nötig |
|---|---|---|
| Gesetz archivieren | `scripts/fetch_sources.py capture` | ja |
| Archiv mit dem RIS abgleichen, neuere Fassung als Prüfkandidaten | `scripts/update_sources.sh` | ja |
| Alles andere prüfen | `bash scripts/verify.sh` | nein |
| Auf einem Rechner prüfen, bei Erfolg auf einem zweiten ausliefern | `bash scripts/deploy.sh` (nur prüfen: `--nur-pruefen`) | nein, nur SSH zu beiden Rechnern |

Der Gesamtlauf baut, weist verbotene Konstrukte ab, prüft die Axiome, die Quellen und ihre Bindung, führt die Inventare und die Querverweisprüfung aus und erzeugt Berichte und Website. Ein sauberer Lauf dauert auf diesem Rechner wenige Minuten; die Querverweisprüfung des ABGB wird noch beschleunigt.

## 8a. Delegation an ein schwächeres Modell

Ziel: Auch ein weniger mächtiges Sprachmodell soll die Arbeit ausführen können, ohne dass die Sicherheit der Ergebnisse von seiner Kraft abhängt. Dafür gelten drei Bedingungen:

1. **Jeder Schritt hat eine Vorlage und ein Abnahmekriterium, das eine Maschine prüft.** Das Modell liefert in ein Schema; Skripte und der Lean-Kernel entscheiden, ob es angenommen wird.
2. **Das Modell schreibt keinen Gesetzestext und keine Zahl ab.** Skripte übernehmen Zitate, Beträge und Stichtage aus dem XML und legen sie als Vorschlag vor.
3. **Was Lesung ist, wird als Lesung markiert** und landet als Prüfkandidat, nicht als Ergebnis.

| Schritt | Schwächeres Modell | Tor (Maschine prüft) | Bleibt bei Mensch oder starkem Modell |
|---|---|---|---|
| Archiv und Inventar | nicht nötig | Prüfsummen, Inventarsätze | – |
| Aussagen vorschlagen | ja, aus vom Skript vorbereiteten Absätzen und Ziffern | Zitat steht an der Stelle; Schema stimmt | Abgrenzung streitiger Aussagen |
| Regel definieren | ja, nach Mustern für Schwellenwert, Frist, Aufzählung, Betrag | Build, Axiomaudit, verbotene Konstrukte | neue Muster; Mehrdeutigkeiten als zwei Lesarten |
| Fälle und Erwartungen | ja, in Tabellenform | Kernel rechnet die Fälle; die zweite Umsetzung rechnet nach | Herleitung der Erwartungen durch eine zweite Person |
| Sätze | ja, aus einem Katalog wiederverwendbarer Sätze | Build, Axiomaudit | neue Beweismuster |
| Bericht, Website, Doku | ja | Skripte | – |
| Gegenproben | ja, nach Liste | Prüfungen müssen anschlagen | neue Angriffe |

Nicht delegierbar sind drei Dinge: die Lesart einer Vorschrift, die Entscheidung, was eine Aussage ist, und die Bewertung, ob ein Befund ein Fehler im Gesetz ist. Für sie gilt die Regel aus Abschnitt 5: dokumentieren oder in zwei Lesarten führen, nie stillschweigend entscheiden.

Was dafür noch fehlt: ein Gerüstwerkzeug, das zu einem Paragraphen die Absätze und Ziffern aus dem XML liest, Aussagen und Beträge vorbelegt und die Lean-Dateien anlegt; ein Katalog bewährter Sätze; und eine Arbeitsanleitung mit diesen Toren als Checkliste.

## 9. Vergleich mit anderen Projekten

lean4germanlaw, Lexifinas `lean-us-law` und offenesrecht.at halten dieselbe Grundregel ein: nur Lean-Kern, keine eigenen Axiome, kleine Kerne mit Sätzen, Fälle per Kernel, Trennung von Bewiesenem und Gelesenem. Unterschiede und übernehmbare Ideen stehen in [Lean-Nachweise im Vergleich](lean-nachweise.md), die beobachteten Quellen in [NOTES.md](../NOTES.md).

Kurz gefasst: Bei Ehrlichkeit und Nachvollziehbarkeit sind wir gleichauf oder besser, bei Umfang und Werkzeugen klar dahinter. Die anderen decken ganze Gesetzbücher oder Rechtsordnungen ab und bieten Suche, API oder Datenformate; wir bearbeiten sieben Paragraphen inhaltlich (§§ 12 bis 16 BVergG 2018, §§ 29 und 49k MRG), führen dafür aber jeden Fall bis zur Fundstelle. Eine Gegenprüfung durch eine zweite Stelle haben alle drei; wir haben seit 11.12.2026 eine zweite Umsetzung, aber von derselben Hand. Die Tabelle dazu steht in [Lean-Nachweise, Darstellung und Zugang](lean-nachweise.md), die Folgerungen im [Arbeitsausblick](../STATUS.md).

## 9a. Abgleich mit etablierter Praxis

Geprüft am 11.12.2026 gegen das Schrifttum zu "Rules as Code" und zur Formalisierung von Recht. Quellen: Merigoux, Chataing und Protzenko, [Catala: A Programming Language for the Law](https://arxiv.org/pdf/2103.03198) (2021); Mohun und Roberts, [Cracking the Code](https://oecd-opsi.org/wp-content/uploads/2022/03/rac-wp.pdf) (OECD 2020); Bench-Capon und Coenen, [Isomorphism and Legal Knowledge Based Systems](https://cgi.csc.liv.ac.uk/~tbc/publications/AILawIsomorphism.pdf) (1992); Lean-Referenz, [Validating a Lean Proof](https://lean-lang.org/doc/reference/latest/ValidatingProofs/); [OpenFisca](https://openfisca.org/doc/coding-the-legislation/legislation_parameters.html); OASIS [LegalRuleML](https://docs.oasis-open.org/legalruleml/legalruleml-core-spec/v1.0/legalruleml-core-spec-v1.0.html) und [Akoma Ntoso](https://docs.oasis-open.org/legaldocml/akn-core/v1.0/akn-core-v1.0-part1-vocabulary.html); Leith, [The rise and fall of the legal expert system](https://www.ejlt.org/index.php/ejlt/article/view/14/25) (2010).

| Nr. | Praxis | Quelle | Stand | Bei uns |
|---|---|---|---|---|
| 1 | Jede formale Einheit stammt aus genau einer Stelle der Quelle (Isomorphie) | Bench-Capon/Coenen; OECD | teilweise | Jede Aussage hat eine Fundstelle. Die Losregel fasst aber § 14, § 15 und § 16 in einer Definition zusammen. |
| 2 | Gesetzestext steht unmittelbar neben dem Code | Catala | erfüllt | Der Wortlaut jeder modellierten Aussage steht als Kommentar neben ihrer Lean-Definition; ein Skript prüft ihn gegen das Manifest und dieses gegen das XML. |
| 3 | Ausnahmen als eigene, vorrangige Regeln statt als verschachtelte Bedingung | Catala; LegalRuleML | teilweise | Die Losausnahme ist von Hand als Bedingung geschrieben. Eine Regelmaschine mit Vorrang fehlt. |
| 4 | Dauerhafte Kennung der Quelle mit Fassung und Prüfsumme | Akoma Ntoso; ELI | erfüllt | RIS-Dokumentnummer, Fassungstag, SHA-256 je Datei, Sammelhash. |
| 5 | Recht nach Stichtag; jeder Wert mit Fundstelle | OpenFisca; Akoma Ntoso | teilweise | Schwellenwerte nach Stichtag mit Grenztagen und drei Quellen je Wert. Los- und Schätzregeln sind undatiert; Übergangsrecht ist ausdrücklich ausgenommen. |
| 6 | Auslegung sichtbar machen | OECD | teilweise | Lesarten und Annahmen sind aufgelistet (Abschnitt 6). Es fehlt die Begründung aus Kommentar oder Rechtsprechung. |
| 7 | Strittige Stellen in mehreren Lesarten codieren | LegalRuleML | erfüllt | Die einzige bisher erkannte Mehrdeutigkeit, die 20-%-Grenze bei Losen, ist in beiden Lesarten codiert; ein Satz zeigt den Grenzfall, an dem sie abweichen (`lot_readings_differ`). |
| 8 | Unbestimmte Begriffe dem Menschen überlassen | Bench-Capon/Coenen | erfüllt | Auftragsart, Kategorie und Wert sind Eingaben; "sachkundig" und "sachliche Gründe" sind nicht modelliert. |
| 9 | Juristin oder Jurist arbeitet mit | Catala; OECD | offen | Keine dokumentierte juristische Durchsicht. Der [Review-Bogen](review-bogen.md) bereitet sie vor. |
| 10 | Prüfung durch Lesen der Regeln, nicht nur durch Tests | Bench-Capon/Coenen | offen | Die Definitionen sind kurz und lesbar; ein Prüfprotokoll einer zweiten Person gibt es nicht. |
| 11 | Testfälle unabhängig hergeleitet | Catala; OpenFisca | teilweise | Eine zweite Umsetzung in Python rechnet jeden Fall und jedes Los aus dem Manifest nach. Sie stammt von derselben Hand wie das Modell. Grenzwerte sind abgedeckt. |
| 12 | Abgleich mit einer zweiten Umsetzung | Catala | erfüllt | Zweite Schwellenwert-Funktion in Lean mit Übereinstimmungssatz; zweite Umsetzung der Regeln in Python; die Tabelle ist in Lean aus dem Wortlaut der Fußnoten und der Kundmachungen gelesen, und beide Quellen stimmen überein (`footnotes_agree_with_notices`). |
| 13 | Axiomaudit; keine native Auswertung | Lean-Referenz | erfüllt | Je Satz geprüft, nur die drei Standardaxiome; der Gesamtlauf bricht sonst ab. Ein zweiter Kernel-Lauf (`lean4checker`) fehlt. |
| 14 | Aussage der Sätze prüfen: bewiesen ist nicht dasselbe wie gemeint | Lean-Referenz; Pollack | teilweise | Die Trennung steht in Intro, Methodik und Website. Bei der Durchsicht fiel ein Satz auf, der nur die Definition wiederholt (`central_at_relevant_date`). |
| 15 | Schutz vor leeren Beweisen; Gegenproben | Catala | teilweise | Fälle sind Zeugen; Gegenproben gibt es für Skripte und Inventarprüfer, nicht systematisch für die Lean-Definitionen. |
| 16 | Reproduzierbar: feste Toolchain, Prüfsummen, Lauf in der CI | Lean-Referenz | erfüllt | Toolchain und Quellen sind fixiert, der Gesamtlauf arbeitet offline. Die CI führt ihn bei jedem Push aus und liefert die Website nur aus, wenn er durchläuft. |
| 17 | Geltungsbereich nennen; Weg, Fehler zu melden | OECD | teilweise | Der Bereich ist genannt. Fehler nimmt das [Issue-Verzeichnis](https://github.com/devskale/lean4austrianlaw/issues) entgegen. |
| 18 | Ehrliche Darstellung für Laien; Ergebnis nennt seine Stellen | OECD; Catala | erfüllt | Intro, Grenzen, Befunde mit Grundlage; jeder Fall nennt seine Quellen. |

Neun von achtzehn Punkten sind erfüllt, sieben teilweise, zwei offen (Stand nach den Nacharbeiten vom 11.12.2026; zuvor fünf, acht und fünf). Die offenen betreffen beide dasselbe: Die Lesart hat bisher niemand außer uns geprüft. Das Schrifttum hält genau das für den schwächsten Punkt solcher Projekte: Ein Lean-Beweis gilt nur, soweit die Codierung das Gesetz trifft, und Tests aus derselben Hand finden die eigenen Lesefehler nicht.

## 10. Offene Fragen

- Juristische Durchsicht der Lesarten mit Protokoll, anhand des [Review-Bogens](review-bogen.md); Begründung der Lesarten aus Kommentar und Rechtsprechung.
- Gerüstwerkzeug, Satzkatalog und Arbeitsanleitung für die Delegation.
- Gegenprobe durch eine zweite Person; die zweite Umsetzung stammt von derselben Hand.
- Ob der Gesamtkorpus für die Ebenen 1 und 2 vollständig archiviert werden soll.

## 11. Änderungsprotokoll

| Datum | Änderung |
|---|---|
| 22.12.2026 | Datum von Eignungsnachweisen (§§ 79, 81, 82 BVergG 2018). Erstmals sind mehrere Lesarten Teil der Auswertung: Ein Ergebnis ist nur sicher, wenn alle übereinstimmen. Erläuterungen zweier Regierungsvorlagen und die Verordnung 1182/71 archiviert. 264 Sätze im Axiomaudit. |
| 22.12.2026 | Signatur und Unterschrift (§§ 48, 80, 126, 127, 141, 165 BVergG 2018) mit einer offenen Lesart zur Behebbarkeit. 280 Sätze im Axiomaudit. |
| 22.12.2026 | Strittige Punkte der Eignungsprüfung (§§ 78, 80, 87, 109 BVergG 2018): sieben Fragen in 39 Fällen. L19 im Review-Bogen um Erläuterungen und Entscheidungen ergänzt. 301 Sätze im Axiomaudit. |
| 22.12.2026 | Maßstäbe für „geringfügig“ (§ 78 Abs. 4 Z 2 BVergG 2018) aus Rechtsprechung und ASVG, achte Eignungsfrage mit acht Fällen, Review-Bogen L30. 309 Sätze im Axiomaudit. |
| 22.12.2026 | Kontrolle einer Prüferentscheidung über Rückstände (§§ 20, 78, 141 BVergG 2018): neunte Eignungsfrage mit neun Fällen, Review-Bogen L31. 316 Sätze im Axiomaudit. |
| 22.12.2026 | Nachweis der verlangten Haftpflichtversicherung (§ 80 BVergG 2018): zehnte Eignungsfrage mit elf Fällen, Review-Bogen L32. 322 Sätze im Axiomaudit. |
| 22.12.2026 | Angemessenheit und Leistungsfähigkeit (§§ 2, 85, 86, Anhänge X und XI BVergG 2018): fünf weitere Eignungsfragen mit 34 Fällen, Review-Bogen L33 und L34. 334 Sätze im Axiomaudit. |
| 23.12.2026 | Andere Nachweiswege (§ 80 Abs. 2, 5 und 6 BVergG 2018): zwei weitere Fragen mit 28 Fällen, Review-Bogen L38. 180 Aussagen, 362 Sätze im Axiomaudit. |
| 30.12.2026 | Eingabe eigener Tatsachen zu Stillhaltefrist, Zuschlag und Antragsfristen (`--fristpruefung`); das Einlesen ist an 5.000 Zufallsfällen mit der Gegenprobe abgeglichen (`scripts/check_fristeingabe.py`). 422 Sätze im Axiomaudit. |
| 30.12.2026 | Stillhaltefrist, Zuschlag und Antragsfristen (§§ 143, 144, 343, 344, 354 BVergG 2018) mit eigener Tagesrechnung samt Feiertagen: fünf Fragen, 28 Fälle, sieben davon aus Entscheidungen, Review-Bogen L40 bis L42. Fristenden für jeden Tag von 2018 bis 2040 in Python nachgerechnet (`scripts/check_fristen.py`). 196 Aussagen, 414 Sätze im Axiomaudit. |
| 29.12.2026 | Eingabe beliebiger Tatsachen zum Datum von Eignungsnachweisen (`--nachweispruefung`); das Einlesen ist nicht bewiesen, sondern an 5.000 Zufallsfällen mit der Gegenprobe abgeglichen (`scripts/check_eingabe.py`). Bei offenen Fällen steht das Ergebnis je Lesart dabei, dazu ein fertiger Satz. 381 Sätze im Axiomaudit. |
| 25.12.2026 | Unterschrift bei gemeinsamer Vertretung (§§ 127, 138 und 141 BVergG 2018): drei weitere Fragen mit 16 Fällen, Review-Bogen L39. 375 Sätze im Axiomaudit. |
| 22.12.2026 | Angebotene Produkte und Datenblätter (§§ 106, 125, 135 BVergG 2018): sechs weitere Fragen mit 35 Fällen, Review-Bogen L36 und L37. 175 Aussagen, 351 Sätze im Axiomaudit. |
| 22.12.2026 | Bestätigung über die Kommunalsteuer (§ 82 BVergG 2018 mit KommStG 1993): sechzehnte Eignungsfrage mit 16 Fällen, Review-Bogen L35. 339 Sätze im Axiomaudit. |
| 21.12.2026 | Erste Regel aus dem Mietrecht: Mindestbefristung (§ 29 MRG) mit Übergang zum 1.1.2026. Aussagen dürfen seither auch aus einer früheren Fassung stammen, wenn das Übergangsrecht sie weiter anwendet. 208 Sätze im Axiomaudit. |
| 21.12.2026 | Rechner zur Mindestbefristung auf der Startseite. Lean gibt die Fristen je Zeitraum aus, der Vergleich im Browser ist an 6.336 Prüffällen samt Begründung offener Ergebnisse mit Lean abgeglichen. 213 Sätze im Axiomaudit. |
| 21.12.2026 | Baurecht vollständig: Salzburg (zwei Gesetze), Vorarlberg und Burgenland archiviert, inventarisiert, 375 innere Verweise geprüft, alle mit Ziel. 241 Sätze im Axiomaudit. |
| 21.12.2026 | Berichtigt: Der Verweissammler zählte die eigene Paragraphenzahl am Textanfang ("§ 1. Der Inbegriff …") als inneren Verweis. In den elf früheren Gesetzen sind es 4.143 statt 6.365 (ABGB 502 statt 1.820, BVergG 2018 729 statt 1.107). Verweise ohne Ziel und Befunde bleiben gleich. Ältere Zahlen in dieser Tabelle sind entsprechend zu hoch. |
| 21.12.2026 | Mietrecht (MRG) und Baurecht (sechs Bauordnungen) archiviert, inventarisiert, 2.641 innere Verweise geprüft, drei ohne Ziel. Abruf für Landesrecht erweitert, Nutzungsregeln des RIS eingebaut. 194 Sätze im Axiomaudit. |
| 15.12.2026 | Berichtigt: Der Verweissammler überging die alte Schreibweise "§." im ABGB. 3.724 statt 3.654 innere Verweise, drei statt zwei ohne Ziel (neu § 953 → § 952, als Beobachtung geführt). Ein §-Zeichen, das nicht als Verweis gelesen wird, lässt das Skript jetzt scheitern. |
| 15.12.2026 | Querverweise auf Absatz-, Ziffern- und Buchstabenebene: 2.445 innere Verweise, 17 ohne Ziel, acht neue Befunde (sieben mutmaßliche Fehler, eine Beobachtung). 139 Sätze im Axiomaudit. |
| 15.12.2026 | Befunde nach dem Standards-Entwurf von awesome-formal-law (`results/`), Grundlagen `proved`, `mechanical`, `reading`; die 20-%-Grenze auf "gelesen" zurückgestuft. Kalenderdaten geprüft, 177 davon in Lean. Sechs fremde Verweisbefunde am eigenen Abruf bestätigt. Verweissammler erfasst Bereiche mit Gedankenstrich ("§§ 704 – 706"): 3.654 statt 3.652 innere Verweise. Apache-2.0, `NOTICE`, `formalisation.json`. 126 Sätze im Axiomaudit. |
| 10.12.2026 | Methodikseite angelegt: Vertrauenskette, fünf Ebenen, Korpusregeln für Gesetze und Paragraphen |
| 10.12.2026 | Querverweisprüfung als Ebene 5 aufgenommen: drei Vergabegesetze bewiesen, ABGB in Arbeit |
| 10.12.2026 | Querverweisprüfung für alle vier Gesetze bewiesen: Suchbaum über Schlüsselzahlen statt Listenvergleich (der Kernel durchläuft Listen zu langsam), Schlüsselzahlen als injektiv nachgewiesen; 102 Theoreme im Axiomaudit, erzeugte Dateien werden im Gesamtlauf mit dem Archiv verglichen |
| 10.12.2026 | Verbotene Konstrukte werden im Gesamtlauf abgewiesen |
| 10.12.2026 | Korpus nach dem RIS-Index "Öffentliches Auftragswesen" gezählt: 15 Vorschriften, drei bei uns; "Vergabekontrollgesetz 2018" gestrichen, es gibt es auf Bundesebene nicht; Schwellenwert-Kundmachungen als nächster Abruf |
| 10.12.2026 | Abschnitt zur Delegation an schwächere Modelle ergänzt |
| 11.12.2026 | Schwellenwert-Tabelle in Lean aus dem Wortlaut gelesen (`Wortlaut.lean`); zweite Schwellenwert-Funktion mit Übereinstimmungssatz; `scripts/gegenprobe.py` rechnet Tabelle, Fälle und Lose nach. 124 Sätze im Axiomaudit. Stand des Abgleichs: neun erfüllt, sieben teilweise, zwei offen. |
| 11.12.2026 | Wortlaut neben den Lean-Definitionen (55 Zitate, geprüft); Befunde maschinenlesbar im JSON-Bericht; [Review-Bogen](review-bogen.md) für die juristische Durchsicht. Stand des Abgleichs: acht erfüllt, sechs teilweise, vier offen. |
| 11.12.2026 | Nacharbeiten aus dem Abgleich: Gesamtlauf in der CI; zweite Lesart der 20-%-Grenze codiert (`lotRangeStrict`, `lot_readings_differ`); Vollständigkeit der Auswertung bewiesen (`assess_certain_ober_iff`, `assess_certain_unter_iff`). Stand des Abgleichs: sieben erfüllt, sieben teilweise, vier offen. |
| 11.12.2026 | Abgleich mit etablierter Praxis (Abschnitt 9a): fünf Punkte erfüllt, acht teilweise, fünf offen. Website mit Diagrammen zu Ergebnissen, Abdeckung, Vertrauenskette und Schwellenwerten, dazu ein Befundverzeichnis |
| 11.12.2026 | Durchsicht der Annahmen: Losfälle unterscheiden Dienstleistungen gemäß Anhang XVI (§ 16 Abs. 5: Z 1 bis 3), neuer Losfall und Satz `lotCandidates_social`; die Einstufung nach Anhang XVI kann ungeklärt oder strittig geführt werden (neuer Fall); Stichtag und Intervall werden geprüft, ein nicht auswertbarer Fall bleibt offen; Losfälle nennen nur noch die Aussagen ihrer eigenen Auftragsart; Liste der Annahmen um Auftraggeberregime, Stichtag des Schwellenwerts, Anwendungstag der Kundmachungen und feste Prämissen ergänzt |
| 10.12.2026 | Fünf Schwellenwert-Kundmachungen archiviert; jeder Eintrag der Schwellenwert-Tabelle stützt sich jetzt auf Fußnote, Betrag und Anwendungstag der Kundmachung. Befund: BGBl. II Nr. 215/2026 führt im RIS nur § 3; die Inventarprüfung lehnt sie erwartungsgemäß ab |
