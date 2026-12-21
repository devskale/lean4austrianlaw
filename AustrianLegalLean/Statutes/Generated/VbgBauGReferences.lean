import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-lrkons-vbgbaug-20261210 – nicht von Hand ändern.
Innere Verweise (175), geprüft gegen die 78 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.VbgBauG

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "13a", "14", "15", "16", "17", "18", "19", "20", "20a", "21", "21a", "22", "23", "24", "25", "26", "26a", "27", "28", "29", "30", "31", "32", "33", "34", "34a", "34b", "34c", "34d", "34e", "35", "36", "37", "38", "39", "40", "41", "42", "43", "44", "45", "46", "47", "48", "48a", "49", "49a", "49b", "49c", "50", "50a", "50b", "51", "52", "53", "54", "55", "56", "57", "59", "60", "61", "63", "64", "65"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 Tree.leaf) 3145728 (Tree.node Tree.leaf 4194304 Tree.leaf)) 5242880 (Tree.node (Tree.node (Tree.node Tree.leaf 6291456 Tree.leaf) 7340032 Tree.leaf) 8388608 (Tree.node Tree.leaf 9437184 Tree.leaf))) 10485760 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 11534336 Tree.leaf) 12582912 Tree.leaf) 13631488 (Tree.node Tree.leaf 13631489 Tree.leaf)) 14680064 (Tree.node (Tree.node (Tree.node Tree.leaf 15728640 Tree.leaf) 16777216 Tree.leaf) 17825792 (Tree.node Tree.leaf 18874368 Tree.leaf)))) 19922944 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 20971520 Tree.leaf) 20971521 Tree.leaf) 22020096 (Tree.node Tree.leaf 22020097 Tree.leaf)) 23068672 (Tree.node (Tree.node (Tree.node Tree.leaf 24117248 Tree.leaf) 25165824 Tree.leaf) 26214400 (Tree.node Tree.leaf 27262976 Tree.leaf))) 27262977 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 28311552 Tree.leaf) 29360128 Tree.leaf) 30408704 (Tree.node Tree.leaf 31457280 Tree.leaf)) 32505856 (Tree.node (Tree.node (Tree.node Tree.leaf 33554432 Tree.leaf) 34603008 Tree.leaf) 35651584 (Tree.node Tree.leaf 35651585 Tree.leaf))))) 35651586 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 35651587 Tree.leaf) 35651588 Tree.leaf) 35651589 (Tree.node Tree.leaf 36700160 Tree.leaf)) 37748736 (Tree.node (Tree.node (Tree.node Tree.leaf 38797312 Tree.leaf) 39845888 Tree.leaf) 40894464 (Tree.node Tree.leaf 41943040 Tree.leaf))) 42991616 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 44040192 Tree.leaf) 45088768 Tree.leaf) 46137344 (Tree.node Tree.leaf 47185920 Tree.leaf)) 48234496 (Tree.node (Tree.node (Tree.node Tree.leaf 49283072 Tree.leaf) 50331648 Tree.leaf) 50331649 (Tree.node Tree.leaf 51380224 Tree.leaf)))) 51380225 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 51380226 Tree.leaf) 51380227 Tree.leaf) 52428800 (Tree.node Tree.leaf 52428801 Tree.leaf)) 52428802 (Tree.node (Tree.node (Tree.node Tree.leaf 53477376 Tree.leaf) 54525952 Tree.leaf) 55574528 (Tree.node Tree.leaf 56623104 Tree.leaf))) 57671680 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 58720256 Tree.leaf) 59768832 Tree.leaf) 61865984 (Tree.node Tree.leaf 62914560 Tree.leaf)) 63963136 (Tree.node (Tree.node Tree.leaf 66060288 Tree.leaf) 67108864 (Tree.node Tree.leaf 68157440 Tree.leaf))))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 3", "18", "(1) Bevor ein Bauantrag für Bauvorhaben nach § 18 Abs. 1 lit. a oder c eingebracht wird, "⟩,
⟨"§ 3", "18", "ällen des Abs. 6 – vor jedem Bauantrag für Bauvorhaben nach § 18 Abs. 1 lit. a und c ein Antrag auf Baug"⟩,
⟨"§ 3", "18", " Verpflichtung kann auch nur für bestimmte Bauvorhaben nach § 18 Abs. 1 lit. a oder c, die aufgrund von "⟩,
⟨"§ 3", "12", "er Höchstzahl der Stellplätze gelten die Anforderungen nach § 12 Abs. 1 und 2 sowie 8 und 9. In der Baug"⟩,
⟨"§ 5", "3", "nicht zu berücksichtigen. Im Falle einer Verfügung nach den §§ 3 Abs. 5 oder 29 Abs. 2 ist von der verfü"⟩,
⟨"§ 6", "19", " genügt ein Mindestabstand von 2 m für: kleine Gebäude nach § 19 lit. a bis c; Gebäudeteile nach § 5 Abs"⟩,
⟨"§ 6", "5", "r: kleine Gebäude nach § 19 lit. a bis c; Gebäudeteile nach § 5 Abs. 5 lit. b und c. (3) Abweichend von"⟩,
⟨"§ 7", "5", "(1) Die Behörde kann Ausnahmen von den Vorschriften des § 5 Abs. 1 bis 6 sowie des § 6 Abs. 1 bis 3"⟩,
⟨"§ 7", "6", "snahmen von den Vorschriften des § 5 Abs. 1 bis 6 sowie des § 6 Abs. 1 bis 3 zulassen (Abstandsnachsich"⟩,
⟨"§ 7", "5", "e öffentliche Verkehrsfläche oder das Baugrundstück selbst (§ 5 Abs. 5 und 6) betrifft, kann sie auch o"⟩,
⟨"§ 7", "5", "uung kleinere Abstandsflächen oder Mindestabstände als nach § 5 Abs. 1 bis 6 oder § 6 Abs. 1 bis 3, ist"⟩,
⟨"§ 7", "6", "flächen oder Mindestabstände als nach § 5 Abs. 1 bis 6 oder § 6 Abs. 1 bis 3, ist zusätzlich eine Absta"⟩,
⟨"§ 11", "10", "ichtet, mit Bescheid für jede Wohnung in einem Gebäude nach § 10 Abs. 1, für die eine Spielfläche nicht "⟩,
⟨"§ 11", "10", "er Höhe zu erheben: 1.840 Euro im Falle einer Ausnahme nach § 10 Abs. 5 und 1.300 Euro im Falle einer Fe"⟩,
⟨"§ 11", "10", "h § 10 Abs. 5 und 1.300 Euro im Falle einer Festlegung nach § 10 Abs. 6. (2) Die Beträge nach Abs. 1 lit"⟩,
⟨"§ 11", "10", "anspruch entsteht mit der Rechtskraft der Entscheidung nach § 10 Abs. 5 oder 6. (4) Die Gemeinde hat die"⟩,
⟨"§ 11", "31", "trag zurückzuzahlen, wenn die Baubewilligung erloschen ist (§ 31), weil mit der Bauausführung nicht bego"⟩,
⟨"§ 13", "12", "t, durch Beschluss der Gemeindevertretung in den Fällen des § 12 Abs. 7 für jeden fehlenden Einstell- od"⟩,
⟨"§ 16", "15", "behaltlich der an das Bauwerk oder die sonstige Anlage nach § 15 zu stellenden Anforderungen dürfen insb"⟩,
⟨"§ 17", "20", "ss die Freistellung für Solar- und Photovoltaikanlagen nach § 20 Abs. 2 nicht gilt. (5) An einem Gebäude"⟩,
⟨"§ 18", "19", "n Gebäuden; ausgenommen sind jene kleinen Gebäude, die nach § 19 lit. a bis c nur anzeigepflichtig sind,"⟩,
⟨"§ 18", "19", "en Betrieb eines Gastgartens betrifft und die insofern nach § 19 lit. d nur anzeigepflichtig sind; die w"⟩,
⟨"§ 18", "19", " die Verwendung für den Betrieb eines Gastgartens, die nach § 19 lit. d nur anzeigepflichtig ist; die Er"⟩,
⟨"§ 19", "18", "on Bauwerken, die keine Gebäude sind, sofern sie nicht nach § 18 Abs. 1 lit. c bewilligungspflichtig sin"⟩,
⟨"§ 20", "2", "(1) Bauvorhaben (§ 2 Abs. 1 lit. e), die weder einer Baubewi"⟩,
⟨"§ 20", "17", "t nicht, soweit eine Verordnung der Gemeindevertretung nach § 17 Abs. 4 letzter Satz anderes bestimmt. ("⟩,
⟨"§ 20a", "18", "(1) Abweichend von den §§ 18 bis 20 sowie den bau- und raumplanungsrechtlic"⟩,
⟨"§ 20a", "19", "(1) Abweichend von den §§ 18 bis 20 sowie den bau- und raumplanungsrechtlic"⟩,
⟨"§ 20a", "20", "(1) Abweichend von den §§ 18 bis 20 sowie den bau- und raumplanungsrechtlic"⟩,
⟨"§ 20a", "18", " Möglichkeit, für ein Bauvorhaben nach Abs. 1, das nach den §§ 18 und 19 bewilligungs- oder anzeigepflichtig wär"⟩,
⟨"§ 20a", "19", " Möglichkeit, für ein Bauvorhaben nach Abs. 1, das nach den §§ 18 und 19 bewilligungs- oder anzeigepflichtig wär"⟩,
⟨"§ 21", "23", "ch zu bestimmen, welche Unterlagen für eine Vorprüfung nach § 23 ausreichen. (2) In der Verordnung nach "⟩,
⟨"§ 21a", "21", "e, die von ihnen unter Berücksichtigung der Verordnung nach § 21 Abs. 2 ausgestellt werden und sich auf "⟩,
⟨"§ 21a", "49a", "Berechnungsdatei sind zum Zwecke des Abs. 3 und 4 sowie des § 49a in diese Datenbank einzubringen; durch "⟩,
⟨"§ 22", "21", "schreibungen; für die Richtigkeit des Energieausweises nach § 21 Abs. 2 und von Bestätigungen nach § 25 "⟩,
⟨"§ 22", "25", "nergieausweises nach § 21 Abs. 2 und von Bestätigungen nach § 25 Abs. 3 oder § 32 Abs. 4 der Verfasser d"⟩,
⟨"§ 22", "32", "ach § 21 Abs. 2 und von Bestätigungen nach § 25 Abs. 3 oder § 32 Abs. 4 der Verfasser des Energieausweis"⟩,
⟨"§ 23", "18", "f schriftlichen Antrag hat die Behörde bei Bauvorhaben nach § 18 eine Vorprüfung durchzuführen. (2) Bei "⟩,
⟨"§ 23", "4", " offensichtlich unbehebbare Hindernisse hinsichtlich der im § 4 (Verbindung mit einer öffentlichen Verk"⟩,
⟨"§ 23", "10", "er und Oberflächenwasser, Vermeidung von Naturgefahren), im § 10 (Kinderspielplätze, Grünflächen), im § "⟩,
⟨"§ 23", "12", "aturgefahren), im § 10 (Kinderspielplätze, Grünflächen), im § 12 (Stellplätze) und im § 17 (Orts- und La"⟩,
⟨"§ 23", "17", "nderspielplätze, Grünflächen), im § 12 (Stellplätze) und im § 17 (Orts- und Landschaftsbild) geforderten"⟩,
⟨"§ 23", "24", "g auf Durchführung einer Vorprüfung müssen lediglich die im § 24 Abs. 2 und 3 lit. a sowie die durch Ver"⟩,
⟨"§ 23", "21", "im § 24 Abs. 2 und 3 lit. a sowie die durch Verordnung nach § 21 Abs. 1 bestimmten Unterlagen angeschlos"⟩,
⟨"§ 23", "24", "h § 21 Abs. 1 bestimmten Unterlagen angeschlossen sein. Der § 24 Abs. 3a gilt sinngemäß. (4) Steht dem B"⟩,
⟨"§ 24", "4", "Baugrundstückes mit einer öffentlichen Verkehrsfläche gemäß § 4 Abs. 2; ein Verzeichnis der Nachbarn un"⟩,
⟨"§ 25", "24", "Zustimmung hat durch schriftliche Erklärung auf den Plänen (§ 24 Abs. 3 lit. b) zu erfolgen. Die Zustimm"⟩,
⟨"§ 25", "7", "e mehr als 16 m hoch ist, wenn eine Abstandsnachsicht gemäß § 7 zugelassen werden soll oder wenn es die"⟩,
⟨"§ 25", "48a", "n betreffend Gebäude mit besonderem Brandsicherheitsrisiko (§ 48a Abs. 1 und 4) kann auf brandschutztechn"⟩,
⟨"§ 26", "4", "ie Einhaltung der folgenden Vorschriften geltend zu machen: § 4 Abs. 4, soweit mit Auswirkungen auf sei"⟩,
⟨"§ 26", "5", "soweit mit Auswirkungen auf sein Grundstück zu rechnen ist; §§ 5 bis 7, soweit sie dem Schutz des Nachbarn die"⟩,
⟨"§ 26", "6", "soweit mit Auswirkungen auf sein Grundstück zu rechnen ist; §§ 5 bis 7, soweit sie dem Schutz des Nachbarn die"⟩,
⟨"§ 26", "7", "soweit mit Auswirkungen auf sein Grundstück zu rechnen ist; §§ 5 bis 7, soweit sie dem Schutz des Nachbarn die"⟩,
⟨"§ 26", "8", "ist; §§ 5 bis 7, soweit sie dem Schutz des Nachbarn dienen; § 8 Abs. 1 und 2, soweit mit Immissionen au"⟩,
⟨"§ 26", "8", "ck nicht mehr als 100 Meter vom Baugrundstück entfernt ist; § 8 Abs. 3, soweit der benachbarte Betrieb "⟩,
⟨"§ 26a", "18", "tsache, dass das Vorhaben Gegenstand einer Bewilligung nach § 18 Abs. 1 ist, Angaben über die Behörde, d"⟩,
⟨"§ 28", "29", "nd auch durch Befristungen, Auflagen oder Bedingungen gemäß § 29 nicht erfüllt werden können. (4) In der"⟩,
⟨"§ 28", "27", "t Beginn von Bauarbeiten, die über Vorarbeiten im Sinne des § 27 hinausgehen und die aufgrund einer dem "⟩,
⟨"§ 29", "28", "(1) Entspricht das Bauvorhaben den Voraussetzungen des § 28 Abs. 2 nicht, so ist durch Befristungen"⟩,
⟨"§ 29", "36", "abens festzulegen und besonders auch Maßnahmen im Sinne des § 36 Abs. 3 vorzuschreiben. (6) Wenn es zur "⟩,
⟨"§ 30", "24", "tlichen Verhältnissen, kann anstelle eines Bauantrages nach § 24 oder einer Bauanzeige nach § 32 eine Ba"⟩,
⟨"§ 30", "32", "elle eines Bauantrages nach § 24 oder einer Bauanzeige nach § 32 eine Baubewilligung für vorübergehende "⟩,
⟨"§ 30", "24", "bzw. die Dauer der Verwendungsänderung. Im Übrigen gilt der § 24. (2) Die Baubewilligung für vorübergehe"⟩,
⟨"§ 30", "28", "tigte Bestandsdauer abweichend von den Voraussetzungen nach § 28 Abs. 2 erteilt werden, sofern Interesse"⟩,
⟨"§ 32", "24", "beabsichtigte Verwendung des Bauvorhabens anzugeben. Die im § 24 Abs. 3 lit. a bis c angeführten Unterla"⟩,
⟨"§ 32", "24", " a bis c angeführten Unterlagen sind ihr anzuschließen. Der § 24 Abs. 3a gilt sinngemäß. (3) Die Bauanze"⟩,
⟨"§ 32", "25", "hen Zustellung mit Zustellnachweis nicht teilnimmt. (4) Der § 25 Abs. 3 gilt sinngemäß. (5) Die Bauanzei"⟩,
⟨"§ 33", "29", " a Raumplanungsgesetz), nicht entgegenstehen. Auflagen nach § 29 Abs. 5 sind zulässig. (3) Erfüllt das a"⟩,
⟨"§ 33", "19", "Abs. 3 müssen spätestens sechs Wochen, bei Bauvorhaben nach § 19 lit. d spätestens drei Monate nach Vorl"⟩,
⟨"§ 34", "19", "ns sechs Wochen, mit der Ausführung eines Bauvorhabens nach § 19 lit. d drei Monate nach Einlangen der v"⟩,
⟨"§ 34", "33", "ie Behörde innerhalb dieser Frist weder einen Bescheid nach § 33 Abs. 1 bis 3 noch eine Mitteilung nach "⟩,
⟨"§ 34", "33", "n Bescheid nach § 33 Abs. 1 bis 3 noch eine Mitteilung nach § 33 Abs. 3 abgefertigt hat. (3) Mit der Aus"⟩,
⟨"§ 34", "33", "egonnen werden, wenn zwar fristgerecht eine Mitteilung nach § 33 Abs. 3 erfolgt ist, dann die Behörde ab"⟩,
⟨"§ 34", "33", " dann die Behörde aber nicht innerhalb der vier Wochen nach § 33 Abs. 5 einen Bescheid abgefertigt hat. "⟩,
⟨"§ 34", "33", "ei Jahre zu verlängern, sofern kein Untersagungsgrund gemäß § 33 Abs. 3 vorliegt. Der § 31 Abs. 1 zweite"⟩,
⟨"§ 34b", "33", " Tage. (2) Die Entscheidungsfristen bestimmen sich nach den §§ 33 Abs. 4 und 34d Abs. 1 bis 3, im Übrigen"⟩,
⟨"§ 34c", "17", "(1) Im Zuge einer nach § 17 Abs. 6 durchzuführenden Interessenabwäg"⟩,
⟨"§ 34c", "17", "Sofern dies zum Schutz des Orts- und Landschaftsbildes nach § 17 Abs. 1 und 2 erforderlich ist, kann die"⟩,
⟨"§ 34d", "24", "(1) Die Behörde hat über einen Bauantrag nach § 24 betreffend die Errichtung oder Änderung"⟩,
⟨"§ 34d", "24", "hen). (2) Weiters hat die Behörde über einen Bauantrag nach § 24 oder über eine Bauanzeige nach § 32 bet"⟩,
⟨"§ 34d", "32", "er einen Bauantrag nach § 24 oder über eine Bauanzeige nach § 32 betreffend die Errichtung oder Änderung"⟩,
⟨"§ 34d", "28", "ses an das Verteilernetz nicht überschreitet, gilt als nach § 28 Abs. 2 bewilligt (Bewilligungsfiktion) "⟩,
⟨"§ 34d", "34", " § 28 Abs. 2 bewilligt (Bewilligungsfiktion) bzw. darf nach § 34 Abs. 1 ausgeführt werden, wenn die Behö"⟩,
⟨"§ 34d", "26", "waltungsgericht (Art. 132 B-VG) wegen Verletzung ihrer nach § 26 Abs. 1 gewährleisteten Rechte erheben. "⟩,
⟨"§ 34e", "34d", "- und Anzeigeverfahren, einschließlich Bescheinigungen nach § 34d Abs. 4, betreffend Vorhaben der Energie"⟩,
⟨"§ 35", "34", "ung nicht widerspricht und die Berechtigung zur Ausführung (§ 34) gegeben ist; oder für sich genommen fr"⟩,
⟨"§ 36", "18", "Die Bauausführenden sind verpflichtet, bei Bauvorhaben nach § 18 die Baubewilligung, bei Bauvorhaben nac"⟩,
⟨"§ 36", "19", "vorhaben nach § 18 die Baubewilligung, bei Bauvorhaben nach § 19 die Entscheidung über die Freigabe und "⟩,
⟨"§ 37", "15", "sich auf die Übereinstimmung mit den Anforderungen nach den §§ 15 und 16 zu erstrecken. (2) Der Rauchfangkehrer "⟩,
⟨"§ 37", "16", "sich auf die Übereinstimmung mit den Anforderungen nach den §§ 15 und 16 zu erstrecken. (2) Der Rauchfangkehrer "⟩,
⟨"§ 38", "15", "; und die Ausführung des Bauvorhabens den Anforderungen des § 15 und die verwendeten Bauprodukte den Anf"⟩,
⟨"§ 38", "16", " § 15 und die verwendeten Bauprodukte den Anforderungen des § 16 entsprechen. (2) Auf Verlangen der Behö"⟩,
⟨"§ 38", "16", "gen, dass die verwendeten Bauprodukte den Anforderungen des § 16 entsprechen. (3) Die Behörde hat, wenn "⟩,
⟨"§ 38", "29", "zeichnen von Bauprodukten). (4) Wenn die Behörde sich gemäß § 29 Abs. 6 dritter Satz eine Überprüfung vo"⟩,
⟨"§ 39", "38", "(1) Ergibt eine Überprüfung nach § 38 Abs. 1 lit. a bis c einen Grund zur Bea"⟩,
⟨"§ 40", "38", "(1) Ergibt eine Überprüfung nach § 38 Abs. 1 lit. a oder b einen Grund zur Be"⟩,
⟨"§ 40", "39", "ng, so hat die Behörde – unabhängig von einem Vorgehen nach § 39 – gegenüber dem Bauherrn alternativ nac"⟩,
⟨"§ 40", "39", "mit Bescheid binnen einer angemessen festzusetzenden Frist; § 39 Abs. 1 letzter Satz gilt sinngemäß. (2)"⟩,
⟨"§ 40", "39", " binnen einer angemessen festzusetzenden Frist zu verfügen. § 39 Abs. 1 letzter Satz gilt sinngemäß. (3)"⟩,
⟨"§ 40", "15", "äß. (3) Wenn ein Bauvorhaben entgegen den Anforderungen des § 15 ausgeführt wird oder Bauprodukte verwen"⟩,
⟨"§ 40", "16", "der Bauprodukte verwendet werden, die den Anforderungen des § 16 nicht entsprechen, hat die Behörde mit "⟩,
⟨"§ 40", "39", "ne Aufwand nicht unverhältnismäßig ist; die Interessen nach § 39 Abs. 3 müssen jedenfalls gewahrt sein. "⟩,
⟨"§ 40", "39", "Interessen nach § 39 Abs. 3 müssen jedenfalls gewahrt sein. § 39 Abs. 1 letzter Satz gilt sinngemäß. (4)"⟩,
⟨"§ 40", "18", " auf Entschädigung. (6) Ankündigungen und Werbeanlagen nach § 18 Abs. 2 lit. c und d müssen spätestens z"⟩,
⟨"§ 41", "31", "d 2 gelten auch im Falle des Erlöschens der Baubewilligung (§ 31) oder der Berechtigung zur Ausführung d"⟩,
⟨"§ 41", "34", "r Berechtigung zur Ausführung des angezeigten Bauvorhabens (§ 34 Abs. 5). Falls die weitere Ausführung a"⟩,
⟨"§ 43", "18", "(1) Die Vollendung von Bauvorhaben, die nach § 18 Abs. 1 bewilligungspflichtig sind, ist "⟩,
⟨"§ 43", "29", "eldet werden. Allenfalls noch ausständige Befunde gemäß den §§ 29 Abs. 6 erster Satz und 37 Abs. 2 sind d"⟩,
⟨"§ 43", "36", " unabhängig von der Verantwortlichkeit der Bauausführenden (§ 36) und besonderer Fachleute (§§ 29 Abs. 6"⟩,
⟨"§ 43", "29", "chkeit der Bauausführenden (§ 36) und besonderer Fachleute (§§ 29 Abs. 6 und 37) – die Verantwortung für "⟩,
⟨"§ 43", "15", "g für die der Baubewilligung und den Anforderungen nach den §§ 15 und 16 entsprechende Ausführung des Bauvorhabe"⟩,
⟨"§ 43", "16", "g für die der Baubewilligung und den Anforderungen nach den §§ 15 und 16 entsprechende Ausführung des Bauvorhabe"⟩,
⟨"§ 43", "48a", "ei einem Bauvorhaben mit besonderem Brandsicherheitsrisiko (§ 48a Abs. 1 und 4) oder sonstige Bauwerke od"⟩,
⟨"§ 44", "18", "(1) Bei Bauvorhaben, die nicht nach § 18 Abs. 1 bewilligungspflichtig sind, ist "⟩,
⟨"§ 44", "18", "ung nach Vollendung des Bauvorhabens zulässig. (2) Bei nach § 18 Abs. 1 bewilligungspflichtigen Bauvorha"⟩,
⟨"§ 44", "43", "hörde die Meldung über die Vollendung des Bauvorhabens nach § 43 Abs. 1 sowie die Befunde nach den §§ 29"⟩,
⟨"§ 46", "45", "ehörde mit Bescheid die erforderlichen Erhaltungsmaßnahmen (§ 45) zu verfügen und hiefür eine angemessen"⟩,
⟨"§ 47", "46", "nd Landschaftsbildes erfordern und eine Instandsetzung nach § 46 wirtschaftlich nicht zumutbar ist, hat "⟩,
⟨"§ 47", "46", "ufgetragen werden, wenn einer Verfügung zur Instandsetzung (§ 46) trotz Setzung einer angemessenen Nachf"⟩,
⟨"§ 48a", "38", "estellte Sachverständige, heranziehen. Die Vorschriften des § 38 Abs. 5 gelten sinngemäß. (4) Die Landes"⟩,
⟨"§ 49", "48a", "(1) Wird der Behörde – aus Anlass einer Überprüfung nach § 48a oder sonst – bekannt, dass rechtmäßig b"⟩,
⟨"§ 49", "48a", "– bekannt, dass rechtmäßig bestehende Bauwerke im Sinne des § 48a die Sicherheit oder die Gesundheit von "⟩,
⟨"§ 49", "15", "ßig bestehende sonstige Anlage die in einer Verordnung nach § 15 Abs. 4 festgelegten Anforderungen nicht"⟩,
⟨"§ 49a", "49b", " Inspektionsberichten über Heizungs- oder Klimaanlagen nach § 49b. (2) Die Landesregierung darf personenb"⟩,
⟨"§ 49a", "21a", "ln, soweit dies zur Erfüllung der Übermittlungspflicht nach § 21a Abs. 4 oder zur Überprüfung von Energie"⟩,
⟨"§ 49b", "21a", "rüfen: Energieausweise, die in der Energieausweisdatenbank (§ 21a) registriert wurden; Inspektionsbericht"⟩,
⟨"§ 49b", "15", "zungs- und Klimaanlagen, die aufgrund einer Verordnung nach § 15 Abs. 4 erstellt wurden. (2) Die Landesr"⟩,
⟨"§ 50a", "3", "zuholen. (2) Ein Bescheid über die Baugrundlagenbestimmung (§ 3), die Vorprüfung (§ 23) oder die Baubew"⟩,
⟨"§ 50a", "23", "eid über die Baugrundlagenbestimmung (§ 3), die Vorprüfung (§ 23) oder die Baubewilligung (§ 28) betreff"⟩,
⟨"§ 50a", "28", "mmung (§ 3), die Vorprüfung (§ 23) oder die Baubewilligung (§ 28) betreffend ein Bauvorhaben nach Abs. 1"⟩,
⟨"§ 50b", "39", "rden beim Landesverwaltungsgericht gegen Bescheide nach den §§ 39 Abs. 1 und 3 sowie 40 Abs. 1 lit. b, 2 "⟩,
⟨"§ 52", "55", " Entscheidungen nach diesem Gesetz – ausgenommen jenen nach § 55 – kommt insofern eine dingliche Wirkung"⟩,
⟨"§ 53", "38", " Gesundheit ist zur Herstellung des in den Vorschriften der §§ 38 Abs. 5, 39 Abs. 1 und 3, 40 Abs. 1 lit."⟩,
⟨"§ 53", "39", "wenn eine Bauausführung trotz verfügter Baueinstellung nach § 39 Abs. 1 oder entgegen einer Verfügung zu"⟩,
⟨"§ 53", "40", "r Verfügung zur Herstellung des rechtmäßigen Zustandes nach § 40 Abs. 1 lit. b, 2 oder 3 fortgesetzt wir"⟩,
⟨"§ 53", "39", "Grund für ihre Anwendung weggefallen ist und – im Falle der §§ 39 und 40 – die Wiederaufnahme einer unzulässigen"⟩,
⟨"§ 53", "40", "Grund für ihre Anwendung weggefallen ist und – im Falle der §§ 39 und 40 – die Wiederaufnahme einer unzulässigen"⟩,
⟨"§ 54", "38", "chen zur Sicherung der Ausübung der Überwachungsbefugnisse (§ 38 Abs. 5 sowie §§ 45 Abs. 6, 46 Abs. 3, 4"⟩,
⟨"§ 54", "45", " der Ausübung der Überwachungsbefugnisse (§ 38 Abs. 5 sowie §§ 45 Abs. 6, 46 Abs. 3, 47 Abs. 2, 48a Abs. "⟩,
⟨"§ 54", "38", "Abs. 2, 48a Abs. 3 und 49 Abs. 3, jeweils in Verbindung mit § 38 Abs. 5) und der Zwangsbefugnisse (§ 53)"⟩,
⟨"§ 55", "18", "(1) Eine Übertretung begeht, wer Bauvorhaben nach § 18 ohne Baubewilligung oder Bauvorhaben na"⟩,
⟨"§ 55", "19", "orhaben nach § 18 ohne Baubewilligung oder Bauvorhaben nach § 19 ohne Berechtigung (§ 34) ausführt; dazu"⟩,
⟨"§ 55", "34", "aubewilligung oder Bauvorhaben nach § 19 ohne Berechtigung (§ 34) ausführt; dazu zählt auch die wesentli"⟩,
⟨"§ 55", "10", "reigabe vorgeschrieben wurden; Verpflichtungen aufgrund der §§ 10, 12, 40 Abs. 6 oder 45 Abs. 3 letzter Satz und "⟩,
⟨"§ 55", "12", "reigabe vorgeschrieben wurden; Verpflichtungen aufgrund der §§ 10, 12, 40 Abs. 6 oder 45 Abs. 3 letzter Satz und "⟩,
⟨"§ 55", "40", "reigabe vorgeschrieben wurden; Verpflichtungen aufgrund der §§ 10, 12, 40 Abs. 6 oder 45 Abs. 3 letzter Satz und "⟩,
⟨"§ 55", "14", " Inanspruchnahme eines Grundstückes oder Bauwerkes entgegen § 14 Abs. 1 und 2 verweigert; eine unrichtig"⟩,
⟨"§ 55", "25", "s. 1 und 2 verweigert; eine unrichtige Bestätigung nach den §§ 25 Abs. 3 oder 32 Abs. 4 oder einen falsch"⟩,
⟨"§ 55", "29", "5 Abs. 3 oder 32 Abs. 4 oder einen falschen Befund nach den §§ 29 Abs. 6 erster Satz oder 37 Abs. 2 abgib"⟩,
⟨"§ 55", "36", "Abs. 2 abgibt; Bauvorhaben durch Unbefugte ausführen lässt (§ 36 Abs. 1) oder als Bauausführender dem § "⟩,
⟨"§ 55", "36", " ausführen lässt (§ 36 Abs. 1) oder als Bauausführender dem § 36 Abs. 2 bis 4 zuwiderhandelt; Überprüfun"⟩,
⟨"§ 55", "38", "chführen lässt, oder Organen und Sachverständigen gemäß den §§ 38 Abs. 5, 45 Abs. 6 und 48a Abs. 3 den Zu"⟩,
⟨"§ 55", "38", "er sonst Verfügungsberechtigter der Mitwirkungspflicht nach § 38 Abs. 6 nicht nachkommt; die nach § 39 A"⟩,
⟨"§ 55", "39", "twirkungspflicht nach § 38 Abs. 6 nicht nachkommt; die nach § 39 Abs. 1 eingestellte Bauausführung forts"⟩,
⟨"§ 55", "39", "t oder fortführen lässt; Verfügungen oder Aufträge nach den §§ 39 Abs. 3, 40 Abs. 1 lit. b, 2 und 3, 41 A"⟩,
⟨"§ 55", "43", ", 47 Abs. 1 und 2, 48 oder 49 nicht befolgt; Meldungen nach § 43 Abs. 1, einschließlich der dort genannt"⟩,
⟨"§ 56", "31", "en bleiben bestehen. § 28 Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind "⟩,
⟨"§ 56", "34", "iben bestehen. § 28 Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf de"⟩,
⟨"§ 56", "35", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "36", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "37", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "38", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "39", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "40", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "41", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "42", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "43", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "44", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "45", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "46", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "47", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "48", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "49", "Abs. 6, § 30 Abs. 3 zweiter Satz, § 31, § 34 Abs. 5 und die §§ 35 bis 49 sind auf derartige Bauvorhaben sinngemä"⟩,
⟨"§ 56", "24", "orderliche Berechtigung nach Wetten- oder Glücksspielrecht (§ 24 Abs. 3 lit. e) vorliegt. Wird bis zum A"⟩,
⟨"§ 56", "55", "änderung ab diesem Zeitpunkt rechtswidrig und strafbar nach § 55 Abs. 1 lit. a. (10) Bis zum 30. Juni 20"⟩]

/-- Der Baum ist sortiert. -/
theorem inForce_sorted : inForceTree.ok none none = true := by decide

/-- Er trägt genau die Zahlen der geltenden Schlüssel, aufsteigend. -/
theorem inForce_keys : inForceTree.toList = inForceKeys.map keyOf := by
  rw [← Tree.keys_eq]
  decide

/-- Die Zahlen unterscheiden die geltenden Schlüssel und die Ziele der Verweise. -/
theorem keys_distinct : (inForceKeys ++ references.map Ref.target).all (fun key => decide (nameOf (keyOf key) = key)) = true := by decide

/-- Die Verweise ohne geltendes Ziel, in der Reihenfolge ihres Auftretens. -/
def danglingRefs : List Ref := []

/-- Der Suchweg findet genau diese Verweise nicht. -/
theorem dangling_refs : references.filter (fun r => !inForceTree.contains (keyOf r.target)) = danglingRefs := by
  decide

/-- Dieselben Verweise: ihre Ziele. -/
theorem dangling_targets : (references.filter fun r => !inForceTree.contains (keyOf r.target)).map Ref.target = [] := by
  rw [dangling_refs]
  rfl

/-- Dieselben Verweise: ihre Quellen. -/
theorem dangling_sources : (references.filter fun r => !inForceTree.contains (keyOf r.target)).map Ref.source = [] := by
  rw [dangling_refs]
  rfl

/-- Jeder innere Verweis nennt eine geltende Stelle derselben Vorschrift. -/
theorem allResolve : ∀ ref ∈ references, ref.target ∈ inForceKeys :=
  all_resolve references inForceTree inForceKeys inForce_sorted inForce_keys keys_distinct dangling_targets

end AustrianLegalLean.Refs.VbgBauG
