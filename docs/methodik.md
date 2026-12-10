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
| 1 Archiv | Jede Datei ist der abgerufene Stand; die Stichtagsliste passt zu den Zeitangaben | 4 Gesetze und 5 Kundmachungen, 3.641 XML-Dateien | SHA-256 je Datei, Sammelhash, Dokumentlisten, Kopfdaten; offline | Prüft Integrität, nicht rechtliche Verbindlichkeit |
| 2 Inventar | Schlüssel eindeutig, Nummern aufsteigend und lückenlos, Status stimmig | Dieselben 4 Gesetze: 2.080 geltende, 583 außer Kraft getretene Stellen | Skript liest das XML, Lean prüft die Struktur; der Prüfer hat eigene Sätze und Gegenproben | Struktur, nicht Inhalt |
| 3 Aussagen | Jede Aussage steht wörtlich an ihrer Stelle; Betrag und Stichtag jedes Tabelleneintrags stehen im Text | 77 Aussagen in §§ 12–16 BVergG 2018 und in den Schwellenwert-Kundmachungen | Skript: Ausschnitt im XML; Regel-, Theorem- und Fallbezug gegen den Lean-Bericht | Die Auswahl der Aussagen ist Lesung |
| 4 Modell | Fälle rechnen richtig; die Regeln haben bewiesene Eigenschaften | 35 Fälle, 30 Lose, 65 Sätze | Kernel rechnet die Fälle; allgemeine Sätze sind bewiesen; Axiomaudit; verbotene Konstrukte werden abgewiesen | Gilt unter der Lesart |
| 5 Querverweise | Jeder innerer Verweis nennt eine geltende Stelle desselben Gesetzes | 3.652 innere Verweise in vier Gesetzen, bewiesen; zwei ohne Ziel im ABGB (§ 870 → § 55, § 904 → § 704) | Skript sammelt und ordnet und setzt die Schlüssel der geltenden Stellen als Zahlen in einen Suchbaum; Lean beweist, dass der Baum sortiert ist und genau diese Stellen trägt, dass die Zahlen die Schlüssel unterscheiden und dass jeder Verweis sein Ziel findet oder in der bewiesenen Liste ohne Ziel steht | Die Einordnung als innerer Verweis ist Lesung; die äußeren, zeitlich bestimmten und Änderungsanweisungen zählt nur das Skript |

## 4. Korpus: warum diese vier Gesetze

### Der Gesamtkorpus

Das RIS führt das konsolidierte Bundesrecht in 442.668 Dokumenten über alle Fassungen; am 10.12.2026 sind 158.979 in Kraft. Die Zahl der Vorschriften selbst nennt die Schnittstelle nicht, offenesrecht.at zählt 10.691 Gesetze und Verordnungen. Unsere vier Gesetze sind 2.080 der 158.979 geltenden Dokumente, also 1,3 Prozent.

Für das Vergaberecht gibt es einen eigenen RIS-Index, "97 Öffentliches Auftragswesen". Er führt am selben Stichtag 15 Rechtsvorschriften mit 753 geltenden Dokumenten:

| Art | Vorschrift | Dokumente | bei uns |
|---|---|---|---|
| Bundesgesetz | BVergG 2018 | 400 | archiviert, inventarisiert, §§ 12–16 inhaltlich |
| Bundesgesetz | BVergGVS 2012 (Verteidigung und Sicherheit) | 166 | archiviert, inventarisiert |
| Bundesgesetz | BVergGKonz 2018 (Konzessionen) | 134 | archiviert, inventarisiert |
| Bundesgesetz | SFBG (Straßenfahrzeug-Beschaffungsgesetz) | 16 | fehlt |
| Verordnung | VergBmV 2026 (Metadaten, Kerndatenquellen, Standardformulare) | 5 | fehlt |
| Verordnung | Sanktionsmaßnahmen-Verordnung 2022 | 6 | fehlt |
| Verordnung | SFBG-Statistik-Verordnung 2025 | 3 | fehlt |
| Kundmachung | Schwellenwerte, BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026, 215/2026 | 17 | archiviert, inventarisiert, an die Schwellenwert-Tabelle gebunden; 215/2026 nur mit § 3 |
| Kundmachung | Bekanntmachungsverfahren, BGBl. II Nr. 105/2012 und 36/2006 | 4 | fehlt |
| Kundmachung | Durchführungsbeschluss Nichtwirtschaftlichkeit, BGBl. II Nr. 163/2022 | 2 | fehlt |

Von den vier Bundesgesetzen des Vergaberechts haben wir drei, von den fünf Schwellenwert-Kundmachungen alle, von den übrigen Verordnungen und Kundmachungen keine. Nach Dokumenten sind es 717 von 753. Ein "Vergabekontrollgesetz 2018" gibt es auf Bundesebene nicht; nur Länder haben eines. Das Nachprüfungsverfahren steht im vierten Teil des BVergG 2018. Eine "Vergabeverordnung 2018" steht heute nicht im Index und wird im Gesetz nicht erwähnt.

### Auswahlkriterien

Ein Gesetz kommt in den Korpus, wenn drei Bedingungen erfüllt sind:

1. **Eine konkrete Frage verlangt es.** Die Rechtsfrage, die beantwortet werden soll, stützt sich auf das Gesetz, oder eine bereits erfasste Vorschrift verweist darauf.
2. **Es ist maschinenlesbar und stabil abrufbar.** Das RIS führt es konsolidiert mit bleibenden Dokumentnummern und Zeitgrenzen je Fassung.
3. **Seine Regeln sind präzise genug für einen Beweis.** Zahlen, Fristen und Bedingungen lassen sich ohne offene Wertung als Regel schreiben. Was nur Auslegung ist, wird dokumentiert, nicht bewiesen.

### Die drei Vergabegesetze als Paket

Das Vergaberecht 2018 besteht aus drei Bundesgesetzen: BVergG 2018 für öffentliche Auftraggeber, BVergGKonz 2018 für Konzessionen, BVergGVS 2012 für den Verteidigungs- und Sicherheitsbereich. Sie teilen die Stammfassung BGBl. I Nr. 65/2018 bzw. sind aufeinander bezogen: BVergGVS 2012 verweist in § 4 auf §§ 168 bis 175 BVergG 2018, und die Novelle BGBl. I Nr. 8/2026 änderte alle drei zugleich. Eines davon allein zu archivieren ließee Verweise ins Leere laufen. Deshalb alle drei.

### Das ABGB als Grundlage und Maßstab

Das ABGB ist das allgemeine Zivilrecht. Der Zuschlag ist ein Vertrag nach ABGB, und Fragen der Nichtigkeit oder des Schadensersatzes im Vergabeverfahren führen in es hinein. Es entspricht dem BGB im Schwesterprojekt lean4germanlaw und macht die Ansätze vergleichbar. Mit 1.333 Paragraphen und knapp 200 Jahren Änderungen ist es zudem der Härtetest für die Werkzeuge: Erste Ergebnisse sind zwei tote Verweise in gültigem Text, § 870 auf den 1938 aufgehobenen § 55 und § 904 auf den aufgehobenen § 704.

Ehrlicherweise: Im ABGB ist noch kein Paragraph inhaltlich bearbeitet. Sein Wert liegt bisher in Archiv, Inventar und Querverweisprüfung.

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
| SFBG | Beschaffung sauberer Straßenfahrzeuge; verweist auf die Vergabevorschriften | Bei der Frage "Gilt das SFBG für diesen Auftrag?" |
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

- Die 35 Fälle und 30 Lose liefern die hinterlegten Ergebnisse.
- Ein als sicher ausgegebenes Ergebnis gilt für jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls.
- Ein offenes Ergebnis hat in jede Richtung einen Zeugen.
- Die Schwellenwert-Suche hat die zeitliche Semantik: vor der ersten Kundmachung der Gesetzestext, am Stichtag der neue Betrag, am Tag davor der alte.
- Die Auflösung der inneren Verweise der drei Vergabegesetze.
- Die Eigenschaften des Inventarprüfers.

**Gelesen** (Skripte nach Regeln, vom Menschen festgelegt):

- Welche Stellen eines Dokuments Normtext sind.
- Welche Fundstellen als Verweis gelten und ob sie die eigene Vorschrift meinen.
- Welche Aussagen eine Vorschrift hat und wo sie genau steht.

**Angenommen** (Fallprämissen, keine Behauptung des Modells):

- Auftragsart, Einstufung nach Anhang XVI, Auftraggeberkategorie, geschätzter Auftragswert und Stichtag eines Falls.
- Dass die konsolidierte RIS-Fassung den Fall richtig wiedergibt; Übergangsrecht ist nicht erfasst.

## 7. Gegenproben und Audits

- **Axiomaudit:** Alle Sätze werden auf ihre Axiomabhängigkeit geprüft. Zulässig sind nur die drei Standardaxiome; ein `sorry` oder eigenes Axiom fällt auf.
- **Verbotene Konstrukte:** Der Gesamtlauf weist `sorry`, `native_decide`, `axiom`, `implemented_by`, `extern`, `unsafe`, `partial` und `#eval` in den Lean-Dateien ab. Sie könnten die kompilierte Ausgabe vom bewiesenen Term trennen.
- **Quellenbindung:** Wird eine Zahl im Bericht, ein Zitat in der Abschnittsdatei oder eine Regelbindung im Manifest geändert, schlägt die Prüfung fehl. Das ist mit drei Gegenproben belegt.
- **Inventarprüfer:** Neun Gegenproben an einer Beispieldatei zeigen, dass doppelte Schlüssel, Lücken, falsche Reihenfolge und unstimmige Status abgelehnt werden.
- **Was fehlt:** Eine unabhängige Gegenprobe durch eine zweite Person oder ein zweites, anders geschriebenes Modell. Die Erwartungen der Fälle stammen von derselben Hand wie die Implementierung. Siehe [Lean-Nachweise im Vergleich](lean-nachweise.md).

## 8. Ablauf und Werkzeuge

| Schritt | Werkzeug | Netz nötig |
|---|---|---|
| Gesetz archivieren | `scripts/fetch_sources.py capture` | ja |
| Archiv mit dem RIS abgleichen, neuere Fassung als Prüfkandidaten | `scripts/update_sources.sh` | ja |
| Alles andere prüfen | `bash scripts/verify.sh` | nein |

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
| Fälle und Erwartungen | ja, in Tabellenform | Kernel rechnet die Fälle | unabhängige Herleitung der Erwartungen |
| Sätze | ja, aus einem Katalog wiederverwendbarer Sätze | Build, Axiomaudit | neue Beweismuster |
| Bericht, Website, Doku | ja | Skripte | – |
| Gegenproben | ja, nach Liste | Prüfungen müssen anschlagen | neue Angriffe |

Nicht delegierbar sind drei Dinge: die Lesart einer Vorschrift, die Entscheidung, was eine Aussage ist, und die Bewertung, ob ein Befund ein Fehler im Gesetz ist. Für sie gilt die Regel aus Abschnitt 5: dokumentieren oder in zwei Lesarten führen, nie stillschweigend entscheiden.

Was dafür noch fehlt: ein Gerüstwerkzeug, das zu einem Paragraphen die Absätze und Ziffern aus dem XML liest, Aussagen und Beträge vorbelegt und die Lean-Dateien anlegt; ein Katalog bewährter Sätze; und eine Arbeitsanleitung mit diesen Toren als Checkliste.

## 9. Vergleich mit anderen Projekten

lean4germanlaw, Lexifinas `lean-us-law` und offenesrecht.at halten dieselbe Grundregel ein: nur Lean-Kern, keine eigenen Axiome, kleine Kerne mit Sätzen, Fälle per Kernel, Trennung von Bewiesenem und Gelesenem. Unterschiede und übernehmbare Ideen stehen in [Lean-Nachweise im Vergleich](lean-nachweise.md), die beobachteten Quellen in [NOTES.md](../NOTES.md).

## 10. Offene Fragen

- Gerüstwerkzeug, Satzkatalog und Arbeitsanleitung für die Delegation.
- Herleitung der Schwellenwert-Tabelle aus dem Fußnotentext innerhalb von Lean, damit der Kernel die Übernahme prüft und nicht nur das Skript.
- Ein Gleichheitssatz für die Auswertung, der "sicher" und "eindeutig" in beide Richtungen verbindet.
- Zweitlesart der 20-%-Grenze bei Losen als eigener Satz.
- Unabhängige Gegenprobe.
- Ob der Gesamtkorpus für die Ebenen 1 und 2 vollständig archiviert werden soll.

## 11. Änderungsprotokoll

| Datum | Änderung |
|---|---|
| 10.12.2026 | Methodikseite angelegt: Vertrauenskette, fünf Ebenen, Korpusregeln für Gesetze und Paragraphen |
| 10.12.2026 | Querverweisprüfung als Ebene 5 aufgenommen: drei Vergabegesetze bewiesen, ABGB in Arbeit |
| 10.12.2026 | Querverweisprüfung für alle vier Gesetze bewiesen: Suchbaum über Schlüsselzahlen statt Listenvergleich (der Kernel durchläuft Listen zu langsam), Schlüsselzahlen als injektiv nachgewiesen; 102 Theoreme im Axiomaudit, erzeugte Dateien werden im Gesamtlauf mit dem Archiv verglichen |
| 10.12.2026 | Verbotene Konstrukte werden im Gesamtlauf abgewiesen |
| 10.12.2026 | Korpus nach dem RIS-Index "Öffentliches Auftragswesen" gezählt: 15 Vorschriften, drei bei uns; "Vergabekontrollgesetz 2018" gestrichen, es gibt es auf Bundesebene nicht; Schwellenwert-Kundmachungen als nächster Abruf |
| 10.12.2026 | Abschnitt zur Delegation an schwächere Modelle ergänzt |
| 10.12.2026 | Fünf Schwellenwert-Kundmachungen archiviert; jeder Eintrag der Schwellenwert-Tabelle stützt sich jetzt auf Fußnote, Betrag und Anwendungstag der Kundmachung. Befund: BGBl. II Nr. 215/2026 führt im RIS nur § 3; die Inventarprüfung lehnt sie erwartungsgemäß ab |
