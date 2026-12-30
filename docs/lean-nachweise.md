# Lean-Nachweise: Wie wir Lean einsetzen, verglichen mit den beobachteten Projekten

Stand: 10. Dezember 2026. Verglichen werden [lean4germanlaw](https://github.com/lukaskawerau/lean4germanlaw), [Lexifinas `lean-us-law`](https://github.com/lexifina/lean-us-law) und die Law-as-Codierung von [offenesrecht.at](https://offenesrecht.at) mit diesem Projekt.

## Gemeinsame Grundregeln

Alle vier Projekte halten dieselbe Disziplin ein:

- Nur Lean-Kern und `Std`, keine Mathlib.
- Kein `sorry`, keine eigenen Axiome, kein `native_decide`. Zulässig sind nur `propext`, `Quot.sound` und `Classical.choice`.
- Ein kleiner handgeschriebener Kern mit Sätzen, die eine entscheidbare Prüfung mit ihrer Aussage verbinden ("Soundness"): die Boolesche Funktion liefert `true` genau dann, wenn die Eigenschaft gilt.
- Einzelfälle und große Datenlisten werden mit `decide` vom Kernel gerechnet.
- Was bewiesen ist, wird von dem getrennt ausgewiesen, was nur gelesen oder per Skript geprüft ist.

| Projekt | Vom Kernel geprüft | Nicht bewiesen | Besonderheit |
|---|---|---|---|
| lean4germanlaw | Regelmaschine mit bewiesener Semantik (`grounded_iff`, `conflict_iff`), erschöpfende Suche über 144 Fälle, Gegenbeispiele, Inventar, Normpakete per `decide` | Zuordnung der 631 Pakete zu den Vorschriften (Lesung) | Unabhängige Gegenprüfungen dokumentiert; Axiomaudit je Paket |
| Lexifina `lean-us-law` | Struktur, 1 214 903 Querverweise (Ziel existiert und ist in Kraft), Abdeckung jeder Stelle; 26 186 Befunde | 33 486 Befunde nur durch Lesen | Lean-Daten werden aus dem amtlichen XML erzeugt; `tools/audit.sh` verbietet `sorry`, `native_decide`, `axiom`, `implemented_by`, `extern` |
| offenesrecht.at | 114 geprüfte Paragraphen; Befundarten Widerspruch, Lücke, Leerlauf, Redundanz; formal belegt nur mit Theorem ohne `sorry` | Bewertung als Fehler im Gesetz (Abstimmung) | Bei Mehrdeutigkeit beide Lesarten codieren; unabhängiger Prüf-Bot; `unsafe`, `partial`, `IO` verboten |
| Dieses Projekt | 422 Sätze: Soundness der Auswertung, Schwellenwert-Suche, Bereich, Lose, Schätzung, Mindestbefristung, Datum von Eignungsnachweisen, Signatur, Stillhalte- und Antragsfristen, Streitfragen der Eignung, Inventarprüfer; 36 Fälle, 33 Lose, 17 Mietfälle, 20 Nachweisfälle, 20 Signaturfälle, 28 Fristfälle und 196 Eignungsfälle per `decide` | Lesart des Gesetzes; Übereinstimmung der Zeichenketten mit dem Archiv (Skript) | Quellenbindung mit Prüfsummen und Quellausschnitten; Inventar aller 15 Gesetze |

## Was wir richtig machen

1. **Fälle und allgemeine Sätze:** Die 36 Fälle sind durchgerechnet. Zusätzlich gelten Sätze für jede Eingabe: Ein sicheres Ergebnis stimmt für jeden in Betracht kommenden Schwellenwert und jeden Wert des Intervalls (`assess_certain_ober_sound`, `assess_certain_unter_sound`); ein offenes Ergebnis hat einen Zeugen in jede Richtung (`assess_open_witness`).
2. **Axiomaudit:** Alle 422 Sätze werden vom Kernel geprüft, nur mit den drei Standardaxiomen. Der Gesamtlauf weist zusätzlich `sorry`, `native_decide`, `axiom`, `implemented_by`, `extern`, `unsafe`, `partial` und `#eval` in den Lean-Dateien ab. Diese Konstrukte könnten die kompilierte Ausgabe vom bewiesenen Term trennen.
3. **Der Prüfer ist selbst geprüft:** Der Inventarprüfer ist Gegenstand von Sätzen (`coversRange_iff`: "lückenlos" heißt genau, dass jede Nummer im Bestand ist) und von neun Gegenproben.
4. **Ehrliche Bezeichnung:** Aussagen sind "modelliert" oder "nur dokumentiert"; offene Ergebnisse nennen ihre Lücken.

## Lücken im Vergleich

1. **Von der Quelle zur Definition:** Die Schwellenwerte sind in Lean von Hand eingetragen. Ein Skript prüft, dass Betrag und Stichtag im Quellausschnitt stehen. Lexifina erzeugt seine Lean-Daten dagegen aus dem amtlichen XML. *Verbesserung A (mittel):* Die Fußnotenzeilen als Zeichenliste in Lean führen und die Tabelle mit einem Parser aus ihnen herleiten; die Transkription wäre dann kernel-geprüft statt nur skript-geprüft. *Umgesetzt am 11.12.2026:* `Wortlaut.lean` liest Stichtag und Betrag aus dem Wortlaut der Fußnoten, der Kundmachungen und der Ziffern; `kundmachungen_from_footnotes`, `kundmachungen_from_notices` und `statutory_from_text` zeigen die Gleichheit mit der Tabelle. Dass die Zeichenketten dem Archiv gleichen, prüft weiterhin ein Skript, und die Zuordnung von Fußnote zu Ziffer bleibt Lesart.
2. **Keine Strukturprüfung des Gesetzes selbst:** Lexifinas stärkste bewiesene Schicht sind Querverweise. Unser Inventar kennt jede Stelle und ihren Status, wird aber noch nicht dafür verwendet. *Verbesserung B (mittel), umgesetzt am 10.12.2026:* Alle inneren Verweise der vier Gesetze (1.752, berichtigt am 21.12.2026) werden gegen das Inventar aufgelöst, in Lean bewiesen je Vorschrift: der Suchbaum über die Schlüsselzahlen ist sortiert und trägt genau die geltenden Stellen, die Zahlen unterscheiden die Schlüssel, und jeder Verweis findet sein Ziel oder steht in der bewiesenen Liste ohne Ziel (im ABGB § 870 → § 55, § 904 → § 704 und § 953 → § 952). Das Skript sammelt und ordnet die Verweise; diese Einordnung bleibt Lesung. Der erste Anwendungsfall ist damit erledigt: Die Fassung vom 10.12.2026 enthält keinen inneren Verweis auf die durch die Novelle BGBl. I Nr. 8/2026 entfallenen §§ 94 und 182 (sonst wäre `allResolve` falsch); die Stellen stehen nur im Fassungsverlauf.
3. **Keine unabhängige Gegenprobe und keine Erschöpfung:** lean4germanlaw beweist Eigenschaften über alle enumerated Fälle. Wir haben 36 Fälle und keine zweite Herleitung. *Verbesserung C (klein bis mittel):* Eine zweite, unabhängig geschriebene Schwellenwert-Funktion als geschachtelte Verzweigung nach dem Wortlaut der Fußnoten, mit dem Satz, dass beide für jeden Stichtag übereinstimmen; dazu `decide` über ein Wertfenster um jeden Schwellenwert. *Umgesetzt am 11.12.2026, in anderer Form:* Die zweite Funktion verzweigt nach dem Jahr des Stichtags; `central_eq_byYear`, `other_eq_byYear` und `works_eq_byYear` gelten für jeden gültigen Tag. Das Wertfenster ist nicht nötig, weil `range_ober_iff` und `range_unter_iff` für alle Werte gelten.
4. **Vollständigkeit der Auswertung:** Bewiesen ist "sicher ⇒ eindeutig" und "offen ⇒ Zeuge vorhanden". Die Rückrichtung "eindeutig ⇒ sicher" folgt nur per Kontraposition. *Verbesserung D (klein):* Ein Gleichheitssatz `assess c = .certain r ↔ gültiges Intervall ∧ für jeden Kandidaten und jeden Wert gilt r`. *Umgesetzt am 11.12.2026:* `assess_certain_ober_iff` und `assess_certain_unter_iff`.
5. **Mehrdeutigkeiten:** offenesrecht codiert bei Mehrdeutigkeit beide Lesarten und beweist am Beispiel, dass sie abweichen. Unsere Lesart zur 20-%-Grenze der Lose (ein ausgewähltes Los ab der Losgrenze zählt nicht mit) ist eine solche Stelle. *Verbesserung E (klein):* Die zweite Lesart als eigene Definition und ein Satz, dass beide am Grenzfall unterscheidbare Ergebnisse liefern, als ausgewiesener Befund statt einer bloßen Anmerkung. *Umgesetzt am 11.12.2026:* `lotRangeStrict` codiert die strenge Lesart; `lot_readings_differ` beweist den abweichenden Grenzfall, `lotRange_unter_of_strict` die Richtung der Abweichung, `selectedTotal_eq_strict` die Übereinstimmung, wenn kein ausgewähltes Los die Losgrenze erreicht.
6. **Kein zweiter Prüfer:** Unsere Erwartungen stammen von derselben Hand wie die Implementierung; offenesrecht hat einen Prüf-Bot, lean4germanlaw dokumentierte unabhängige Gegenprüfungen. *Teilweise umgesetzt am 11.12.2026:* `scripts/gegenprobe.py` ist eine zweite Umsetzung der Regeln in Python; sie liest die Beträge aus dem Manifest und rechnet 36 Fälle und 33 Lose nach. *Offen:* eine Gegenprobe durch eine zweite Person, denn beide Umsetzungen stammen von derselben Hand.

## Darstellung und Zugang im Vergleich

Stand: 11. Dezember 2026, Angaben zu diesem Projekt vom 22. Dezember 2026. Verglichen ist, was ein Besucher ohne Vorwissen vorfindet. Nicht abgerufen werden konnten der Fehler-Explorer von Lexifina und große Teile der Startseite von offenesrecht.at; die Angaben dazu stammen aus README, API-Beschreibung und unseren [Notizen](../NOTES.md).

| | Dieses Projekt | lean4germanlaw | Lexifina `lean-us-law` | offenesrecht.at |
|---|---|---|---|---|
| Website für Laien | ja, mit Intro und Diagrammen | nur README und Berichte | README und Fehler-Explorer | Web-App |
| Grenzen ausdrücklich genannt | ja | ja | ja | im Leitfaden für Bots |
| Weg vom Ergebnis zur Quelle | je Fall und je Aussage | Quellenakte je Paragraph | wörtliches Zitat je Befund | Schlüssel je Stelle |
| Umfang | 7 Paragraphen inhaltlich, 16 Gesetze strukturell | BGB §§ 1–2385 inventarisiert, 631 Normpakete | 3 235 128 Vorschriften | 114 geprüfte Paragraphen |
| Befundverzeichnis | 18 Einträge mit Grundlage | eigene Berichte | 65 233 Befunde in fünf Familien | Befundarten mit Schweregrad |
| Suche, API, Datenformate | nein; JSON-Bericht | JSON-Berichte | CSV, JSON, SQLite, MCP | API und MCP |
| Unabhängige Gegenprüfung | zweite Umsetzung, dieselbe Hand | dokumentiert | zweites Lesen | Prüf-Bot |

**Einordnung:** Bei Ehrlichkeit und Nachvollziehbarkeit sind wir gleichauf oder besser: Jeder Fall führt zur Fundstelle, und die Grenzen stehen auf der Startseite. Bei Umfang und Werkzeugen liegen wir klar dahinter. Übernommen haben wir am 11.12.2026 zwei Ideen der anderen: Abdeckung mit Nenner und Befunde mit Angabe der Grundlage. Es fehlen ein "Fall ausprobieren", eine englische Fassung und eine Gegenprüfung durch eine zweite Stelle; sie stehen im [Arbeitsausblick](../STATUS.md).

## Fazit

Wir setzen Lean korrekt ein für das, was wir behaupten: Kernel-geprüfte Sätze mit nur Standardaxiomen, Sätze für alle Eingaben neben den durchgerechneten Fällen, und eine klare Trennung von Bewiesenem und Gelesenem. Im Vergleich sind wir vorsichtiger im Umfang und weniger streng an einer Stelle: Eine Gegenprobe durch eine zweite Person oder Stelle fehlt. Die Verbesserungen A bis E sind seit 11.12.2026 umgesetzt, ohne neue Abhängigkeiten.
