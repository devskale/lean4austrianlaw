# Intro

## Worum es geht

Gesetze sind Text. Wir übersetzen einzelne Vorschriften so in eine Form, dass ein Computer sie streng nachrechnen kann. Die Sprache dafür heißt [Lean 4](https://lean-lang.org/). Sie ist ein Programm mit einem eingebauten [Beweisprüfer](https://de.wikipedia.org/wiki/Lean_%28Beweisassistent%29): Er akzeptiert nur, was wirklich stimmt.

Unser erstes Beispiel ist das Vergaberecht: [§ 12 BVergG 2018](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010295) sagt, ab welchem Auftragswert eine Vergabe im „Oberschwellenbereich" liegt. Etwa: Liegt ein Lieferauftrag einer zentralen Bundesbehörde am 10.12.2026 bei 139 999 €, bleibt er unter der Schwelle von 140 000 €, also Unterschwellenbereich.

## Woher der Text kommt

Aus dem [RIS](https://www.ris.bka.gv.at/), dem öffentlichen Rechtsinformationssystem des Bundes. Wir speichern die Gesetzestexte mit einer Prüfsumme ([SHA-256](https://de.wikipedia.org/wiki/SHA-2)), damit nachprüfbar ist, welche Fassung wir verwendet haben: 16 Gesetze und die fünf [Kundmachungen zu den Schwellenwerten](https://www.ris.bka.gv.at/eli/bgbl/II/2026/214), Fassung vom 10.12.2026 samt Fassungsverlauf.

## Was wir beweisen

1. **Einzelne Fälle.** 36 Beispielfälle werden vom Beweisprüfer durchgerechnet. Er bestätigt zum Beispiel: genau 140 000 € ergibt Oberschwellenbereich, 139 999 € ergibt Unterschwellenbereich.
2. **Eigenschaften der Regeln, für alle möglichen Fälle.** Das ist der eigentliche Kern. Drei Beispiele:
   - Sagt das Programm „sicher", ist das Ergebnis unter jeder denkbaren Bewertung der ungeklärten Punkte gleich.
   - Sagt es „offen", gibt es wirklich einen Grund dafür.
   - Am Tag, an dem eine Änderung in Kraft tritt, gilt bereits der neue Wert, am Tag davor noch der alte.
3. **Struktur des Gesetzes.** Vom ganzen Gesetz wird geprüft, ob jeder Paragraph da ist und keine Nummer fehlt. Und ob jeder Verweis innerhalb des Gesetzes eine geltende Stelle nennt. Im [ABGB](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10001622) sind drei Verweise ohne Ziel: § 870 verweist auf den 1938 aufgehobenen § 55, § 904 auf den aufgehobenen § 704, § 953 auf den aufgehobenen § 952. Auf der Ebene der Absätze und Ziffern sind es 17 Verweise in den Vergabegesetzen, mehrere davon seit der Novelle 2026.

## Wie wir vorgehen

1. **Quelle sichern.** Gesetzestext aus dem RIS holen, archivieren, Prüfsumme bilden.
2. **Aussagen aufschreiben.** Für jede einzelne Aussage notieren wir, wo sie im Text steht, und zitieren sie wörtlich.
3. **In Lean übersetzen.** Wir schreiben die Zahlen und Regeln als Definitionen auf, zum Beispiel: „Oberschwellenbereich, wenn der Wert mindestens dem Schwellenwert entspricht."
4. **Beweisen.** Die allgemeinen Eigenschaften werden als Sätze formuliert und bewiesen. Die Fälle lässt der Prüfer rechnen.
5. **Die Prüfung prüfen.** Ein Skript liest die Beweisprotokolle und achtet darauf, dass nur die drei Grundaxiome von Lean vorkommen. Ein zweites Skript gleicht jede Zahl im Modell mit dem Gesetzestext ab. Versuchen wir, eine Zahl oder ein Zitat zu ändern, schlägt die Prüfung fehl.
6. **Ehrlich trennen.** Wir legen offen, was bewiesen ist, was nur gelesen und dokumentiert ist und was eine Annahme ist.

## Was kein Beweis kann

Der Beweis zeigt, dass unser Modell fehlerfrei rechnet. Er zeigt nicht, dass wir das Gesetz richtig gelesen haben, und nicht, dass die Tatsachen eines echten Falls stimmen. Der Beweisprüfer ist wie ein korrekt rechnender Taschenrechner: Ob die richtige Formel eingegeben wurde, entscheidet der Mensch. Deshalb ist jede Lesart für jeden nachlesbar.

## Stand

Archiviert und strukturell geprüft sind 16 Gesetze und fünf Kundmachungen. Vergabe- und Zivilrecht ([BVergG 2018](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010295), [BVergGKonz 2018](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20010294), [BVergGVS 2012](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20007693), Straßenfahrzeug-Beschaffungsgesetz [SFBG](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=20011618), [ABGB](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10001622)). Dazu das Mietrechtsgesetz ([MRG](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=Bundesnormen&Gesetzesnummer=10002531)) und die Bauordnungen von [Wien](https://www.ris.bka.gv.at/GeltendeFassung.wxe?Abfrage=LrW&Gesetzesnummer=20000006), Niederösterreich, Oberösterreich, der Steiermark, Tirol, Kärnten, Salzburg (zwei Gesetze), Vorarlberg und dem Burgenland. Baurecht ist Landesrecht, ein österreichisches Baugesetz gibt es nicht; alle neun Länder sind erfasst. Inhaltlich bearbeitet sind sieben Paragraphen: die §§ 12 bis 16 BVergG 2018 (fünf von 382) und die §§ 29 und 49k MRG (Mindestbefristung). Was auf jeder der fünf Ebenen geprüft wird, wo die Grenzen sind und warum diese Gesetze, steht in der [Methodik](methodik.md); die Zahlen und Nachweise auf der [Startseite](https://devskale.github.io/lean4austrianlaw/docs/site/).
