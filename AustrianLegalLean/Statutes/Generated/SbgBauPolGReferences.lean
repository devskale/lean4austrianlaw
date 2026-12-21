import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-lrkons-sbgbaupolg-20261210 – nicht von Hand ändern.
Innere Verweise (126), geprüft gegen die 38 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.SbgBauPolG

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "3a", "4", "5", "6", "7", "7a", "8", "8a", "8b", "9", "10", "10a", "11", "12", "13", "14", "15", "16", "17", "17a", "17b", "17c", "18", "19", "19a", "19b", "20", "21", "22", "22a", "23", "24", "24a", "24b", "25"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 Tree.leaf) 3145728 (Tree.node Tree.leaf 3145729 Tree.leaf)) 4194304 (Tree.node (Tree.node (Tree.node Tree.leaf 5242880 Tree.leaf) 6291456 Tree.leaf) 7340032 (Tree.node Tree.leaf 7340033 Tree.leaf))) 8388608 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 8388609 Tree.leaf) 8388610 Tree.leaf) 9437184 (Tree.node Tree.leaf 10485760 Tree.leaf)) 10485761 (Tree.node (Tree.node (Tree.node Tree.leaf 11534336 Tree.leaf) 12582912 Tree.leaf) 13631488 (Tree.node Tree.leaf 14680064 Tree.leaf)))) 15728640 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 16777216 Tree.leaf) 17825792 Tree.leaf) 17825793 (Tree.node Tree.leaf 17825794 Tree.leaf)) 17825795 (Tree.node (Tree.node (Tree.node Tree.leaf 18874368 Tree.leaf) 19922944 Tree.leaf) 19922945 (Tree.node Tree.leaf 19922946 Tree.leaf))) 20971520 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 22020096 Tree.leaf) 23068672 Tree.leaf) 23068673 (Tree.node Tree.leaf 24117248 Tree.leaf)) 25165824 (Tree.node (Tree.node Tree.leaf 25165825 Tree.leaf) 25165826 (Tree.node Tree.leaf 26214400 Tree.leaf)))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 1", "2", " Anlage: das durch eine bauliche Maßnahme oder aufgrund des § 2 Abs 2 bewilligungsfrei Hergestellte sow"⟩,
⟨"§ 2", "10", " bedürfen: eingeschoßige Nebenanlagen zu Wohnbauten (iS des § 10 Abs 4), ausgenommen Garagen, im Bauland"⟩,
⟨"§ 3", "2", "(1) Die im § 2 Abs 2 Z 17, 17a und 24a bewilligungsfre"⟩,
⟨"§ 3", "2", "e; bei nachträglichen Wärmedämmungen der Gebäudehülle gemäß § 2 Abs 2 Z 17 oder 17a ein Energieausweis "⟩,
⟨"§ 3a", "10", "rfahren nach Abs 1 findet keine Anwendung: für Bauten gemäß § 10 Abs 2; für Bauten, für die ein Erhaltun"⟩,
⟨"§ 3a", "10a", "igung oder lediglich eine Vollständigkeitsbestätigung gemäß § 10a Abs 4, gilt die mitgeteilte Maßnahme al"⟩,
⟨"§ 4", "5", "n (Pläne) und eine technische Beschreibung nach Maßgabe des § 5; ein Verzeichnis der gemäß § 7 als Part"⟩,
⟨"§ 4", "7", "eschreibung nach Maßgabe des § 5; ein Verzeichnis der gemäß § 7 als Parteien in Betracht kommenden Rech"⟩,
⟨"§ 4", "2", "015. (1a) Der Bewilligungswerber hat bei Bauführungen gemäß § 2 Abs 1 Z 1 dafür zu sorgen, dass der Pla"⟩,
⟨"§ 4", "7", "lligungswerber dies im Ansuchen bekanntzugeben und das nach § 7 Abs. 9 vorletzter und letzter Satz fest"⟩,
⟨"§ 5", "7", "r Lage des Baues im Bauplatz und im Verhältnis zu den gemäß § 7 Abs. 1 Z 1 maßgebenden Grundstücken ein"⟩,
⟨"§ 5", "17a", "e Ausstellung eines Energieausweises, wenn ein solcher nach § 17a Abs 1 und 2 erforderlich ist; eine Besc"⟩,
⟨"§ 5", "2", "ser der Unterlagen zu unterfertigen. Für Bauführungen gemäß § 2 Abs. 1 Z 1 mit einem umbauten Raum von "⟩,
⟨"§ 6", "5", "(1) Ist zur Vornahme von Vorarbeiten zur Herstellung der im § 5 angeführten Unterlagen eine vorübergehe"⟩,
⟨"§ 7", "2", "der Bewilligungswerber und außerdem als Nachbarn bei den im § 2 Abs 1 Z 1 angeführten baulichen Maßnahm"⟩,
⟨"§ 7", "2", "ußenwänden weniger als zwei Meter entfernt sind; bei den im § 2 Abs 1 Z 5 angeführten baulichen Maßnahm"⟩,
⟨"§ 7", "9", "it a angeführten Personen, soferne die Zweckänderung die im § 9 Abs 1 Z 1 und 2 angeführten raumordnung"⟩,
⟨"§ 7", "2", "nd baurechtlichen Voraussetzungen berühren kann; bei den im § 2 Abs 1 Z 7 angeführten baulichen Maßnahm"⟩,
⟨"§ 7", "2", "ung nicht weiter als deren Höhe entfernt liegen; bei den im § 2 Abs 1 Z 7a angeführten baulichen Maßnah"⟩,
⟨"§ 7", "2", " das Doppelte ihrer höchsten Höhe entfernt sind; bei den im § 2 Abs 1 Z 8 angeführten baulichen Maßnahm"⟩,
⟨"§ 7", "2", "die in lit a bezeichneten Grundstückseigentümer; bei den im § 2 Abs 1 Z 9 angeführten baulichen Maßnahm"⟩,
⟨"§ 7", "6", " (2) Parteien im Verfahren zur Bewilligung von Vorarbeiten (§ 6) und der Inanspruchnahme fremder Liegen"⟩,
⟨"§ 7", "14", "eiten (§ 6) und der Inanspruchnahme fremder Liegenschaften (§ 14) sind außer dem Bewilligungswerber die "⟩,
⟨"§ 7", "9", " Partei in einem Verfahren zur Verlängerung der Frist gemäß § 9 Abs 7 ist der Bauherr. (4) Partei im Ve"⟩,
⟨"§ 7", "13", " im Verfahren zur Erlassung behördlicher Vorkehrungen gemäß § 13 ist der Bauherr (Bewilligungswerber), g"⟩,
⟨"§ 7", "16", "nenfalls der Bauführer. (5) Partei in einem Verfahren gemäß § 16 ist der vorgesehene Adressat des baupol"⟩,
⟨"§ 7", "16", "auten auf Antrag des Nachbarn eingeleiteten Verfahren gemäß § 16 Abs 1 bis 4 ist auch der dadurch in sei"⟩,
⟨"§ 7", "17", " Nachbar Partei. (5a) Partei im Überprüfungsverfahren gemäß § 17 ist der Bauherr. (6) Partei im Verfahre"⟩,
⟨"§ 7", "19", ". (6) Partei im Verfahren zur Erlassung von Aufträgen gemäß § 19 Abs 3 sowie § 20 ist der Eigentümer der"⟩,
⟨"§ 7", "20", "erfahren zur Erlassung von Aufträgen gemäß § 19 Abs 3 sowie § 20 ist der Eigentümer der baulichen Anlage"⟩,
⟨"§ 7", "2", "r der baulichen Anlage. (7) Partei in einem Verfahren gemäß § 2 Abs 1 Z 6 und § 21 ist außer dem Grunde"⟩,
⟨"§ 7", "21", "lage. (7) Partei in einem Verfahren gemäß § 2 Abs 1 Z 6 und § 21 ist außer dem Grundeigentümer und allfä"⟩,
⟨"§ 7", "21", "ei der Herstellung ordnungsgemäßer Abflußverhältnisse gemäß § 21 Abs 3 auch der Antragsteller. (8) Parte"⟩,
⟨"§ 7", "9", "tei im Verfahren zur Erlassung eines Abbruchauftrages gemäß § 9 Abs 2 ist der Grundeigentümer und, wenn"⟩,
⟨"§ 7", "9", "ersonen im Hinblick auf ihre subjektiv-öffentlichen Rechte (§ 9 Abs 1 Z 5 und 6) der baulichen Maßnahme"⟩,
⟨"§ 8", "9", "hafte Weise, daß das Vorhaben aus öffentlichen Rücksichten (§ 9 Abs 1) unzulässig ist, so ist das Ansuc"⟩,
⟨"§ 8", "7", "sind beizuziehen: die Parteien, ausgenommen jene, die gemäß § 7 Abs 9 der baulichen Maßnahme zugestimmt"⟩,
⟨"§ 8", "9", "ur Maßnahme hinsichtlich der subjektiv-öffentlichen Rechte (§ 9 Abs 1 Z 6), wenn die Partei auf diese R"⟩,
⟨"§ 8a", "7", "§ 8a Ein Nachbar, der nicht gemäß § 42 AVG oder gemäß den §§ 7 Abs 9 oder 8 Abs 3 seine Parteistellung"⟩,
⟨"§ 8b", "8", "des § 4 BauTG zu übermitteln, wenn das Ansuchen nicht gemäß § 8 Abs. 1 abzuweisen ist. In Gebieten, für"⟩,
⟨"§ 8b", "8", "lichen Gutachtens des bautechnischen Sachverständigen gemäß § 8 Abs. 2. (4) Die Kosten der Begutachtung"⟩,
⟨"§ 9", "7", "erspricht; die bauliche Maßnahme den von den Parteien gemäß § 7 Abs. 1 Z 2 wahrzunehmenden Interessen e"⟩,
⟨"§ 9", "5", "ch Auflagen kann insbesondere auch die Einhaltung des gemäß § 5 Abs. 7 oder 8 vorgelegten oder erforder"⟩,
⟨"§ 9", "17", "t der Aufnahme der Benützung des so bewilligten Baues gemäß § 17 Abs. 1 wirksam. (2a) In der Baubewillig"⟩,
⟨"§ 9", "16", "ligungsdauer gilt die bauliche Anlage als nicht bewilligte (§ 16). Eine einmalige Verlängerung der Frist"⟩,
⟨"§ 9", "17", "elche Bestätigungen bestimmter Sachverständiger im Sinn des § 17 Abs. 2 Z 2 vom Bauherrn der Anzeige gem"⟩,
⟨"§ 9", "17", " im Sinn des § 17 Abs. 2 Z 2 vom Bauherrn der Anzeige gemäß § 17 Abs. 1 anzuschließen sind. (5) Einwendu"⟩,
⟨"§ 9", "17", " umgewidmet wird; oder mit Rechtskraft des Bescheides gemäß § 17 Abs. 8 zweiter Satz. Das Erlöschen eine"⟩,
⟨"§ 10", "2", "d, sowie die Errichtung von technischen Einrichtungen gemäß § 2 Abs 1 Z 2 von solchen Bauten; die erheb"⟩,
⟨"§ 10", "2", "Z 2 von solchen Bauten; die erhebliche Änderung im Sinn des § 2 Abs. 1 Z 3 und 4 von unter Z 1 fallende"⟩,
⟨"§ 10", "2", "en; die Änderung der Art des Verwendungszweckes im Sinn des § 2 Abs. 1 Z 5 von unter Z 1 fallenden Baut"⟩,
⟨"§ 10", "2", "t und nicht die Zustimmung des Straßenerhalters oder ein im § 2 Abs. 1 Z 6a genannter Bescheid vorliegt"⟩,
⟨"§ 10", "5", "ein vereinfachtes Verfahren zu erklären. (4) Abweichend von § 5 Abs 9 zweiter und dritter Satz müssen d"⟩,
⟨"§ 10", "9", "cht gleichzeitig um eine Ausnahme davon angesucht wird. (5) § 9 Abs 4 zweiter Satz ist mit der Maßgabe "⟩,
⟨"§ 10", "17", " dass die Vorschreibung der Vorlage einer Bestätigung gemäß § 17 Abs 2 Z 2 lit g nicht in Betracht kommt"⟩,
⟨"§ 10", "8b", "sche Beurteilung ist in die Baubewilligung aufzunehmen. (7) § 8b ist nicht anzuwenden. (8) Die Baubehörd"⟩,
⟨"§ 10a", "10", "bs 1 nach § 73 AVG, bei Vorliegen der Voraussetzungen gemäß § 10 Abs 1 und 2 richtet sie sich nach § 10 "⟩,
⟨"§ 10a", "10", "oraussetzungen gemäß § 10 Abs 1 und 2 richtet sie sich nach § 10 Abs 8; die Entscheidungsfrist beginnt m"⟩,
⟨"§ 10a", "2", "örde hat über Anträge auf Erteilung einer Bewilligung gemäß § 2 Abs 1 für eine Solaranlage und einen En"⟩,
⟨"§ 10a", "2", "örde hat über Anträge auf Erteilung einer Bewilligung gemäß § 2 Abs 1 (bzw § 2 Abs 1 iVm § 10) für eine"⟩,
⟨"§ 10a", "2", "nträge auf Erteilung einer Bewilligung gemäß § 2 Abs 1 (bzw § 2 Abs 1 iVm § 10) für eine Solaranlage mi"⟩,
⟨"§ 10a", "10", "eilung einer Bewilligung gemäß § 2 Abs 1 (bzw § 2 Abs 1 iVm § 10) für eine Solaranlage mit einer Kapazit"⟩,
⟨"§ 10a", "2", "uf Erteilung einer Bewilligung für eine Erdwärmepumpe gemäß § 2 Abs 1 innerhalb von drei Monaten und üb"⟩,
⟨"§ 10a", "2", "epumpen, die eine Kapazität von 50 MW unterschreiten, gemäß § 2 Abs 1 (bzw § 2 Abs 1 iVm § 10) innerhal"⟩,
⟨"§ 10a", "2", "ne Kapazität von 50 MW unterschreiten, gemäß § 2 Abs 1 (bzw § 2 Abs 1 iVm § 10) innerhalb eines Monats "⟩,
⟨"§ 10a", "10", "on 50 MW unterschreiten, gemäß § 2 Abs 1 (bzw § 2 Abs 1 iVm § 10) innerhalb eines Monats zu entscheiden."⟩,
⟨"§ 11", "2", " der Bewilligung (Bauherr) hat sich zur Ausführung einer im § 2 Abs 1 Z 1 bis 4, 6 und 8 angeführten ba"⟩,
⟨"§ 11", "10", "thallen, Zelte und Wohnwagen sowie Nebenanlagen im Sinn des § 10 Abs 4 zweiter Satz, solcher Personen zu"⟩,
⟨"§ 11", "2", " Bauherr hat ferner für die Überwachung der Vornahme von im § 2 Abs 1 Z 1 bis 4, 6 und 8 angeführten ba"⟩,
⟨"§ 12", "9", "s Vorhaben auch vom Standpunkt der öffentlichen Interessen (§ 9 Abs. 1) keine Bedenken bestehen, über E"⟩,
⟨"§ 12", "11", "rden ist. (4) Mit dieser Anzeige ist der vom Bauherrn gemäß § 11 bestellte Bauführer namhaft zu machen. "⟩,
⟨"§ 14", "6", "Inanspruchnahme fremder Liegenschaften die Bestimmungen des § 6 sinngemäß. (2) Über Antrag des Eigentüm"⟩,
⟨"§ 14", "6", " Entschädigung zu leisten, die in sinngemäßer Anwendung des § 6 zu bestimmen ist. Als unumgänglich notw"⟩,
⟨"§ 15", "11", "ilen zugänglich zu machen und über ihr Verlangen von den in § 11 angeführten Personen Auskünfte zu ertei"⟩,
⟨"§ 15", "13", "die Weiterverwendung einer Maschine, die unzulässigen Lärm (§ 13 Abs 1) verursacht, im Rahmen der betref"⟩,
⟨"§ 16", "12", " sei denn, es handelt sich im letzten Fall um Arbeiten nach § 12 Abs 2; die bauliche Maßnahme nicht durc"⟩,
⟨"§ 16", "11", "ie bauliche Maßnahme nicht durch eine hiezu befugte Person (§ 11) ausgeführt bzw überwacht wird; die im "⟩,
⟨"§ 16", "13", "cht erfüllt werden; baubehördlichen Anordnungen im Sinn des § 13 nicht entsprochen wird; sie in einem Ge"⟩,
⟨"§ 16", "4", "ehörde die Vorlage der erforderlichen Pläne und Unterlagen (§§ 4 und 5) verlangen. Bei Bauten, die unter § 17 "⟩,
⟨"§ 16", "5", "ehörde die Vorlage der erforderlichen Pläne und Unterlagen (§§ 4 und 5) verlangen. Bei Bauten, die unter § 17 "⟩,
⟨"§ 16", "17", "nd Unterlagen (§§ 4 und 5) verlangen. Bei Bauten, die unter § 17 Abs 4 fallen, kann die Genehmigung über"⟩,
⟨"§ 16", "17", "ige Abweichungen genügt die Angabe in der Bestätigung gemäß § 17 Abs 2 Z 1."⟩,
⟨"§ 17", "11", "es Bauausführenden oder des Bauführers, soweit solche gemäß § 11 Abs 1 bzw 2 zu bestellen waren, über di"⟩,
⟨"§ 17", "9", "oweit dies in der Baubewilligung vorgeschrieben worden ist (§ 9 Abs 4) eine Bestätigung eines Rauchfang"⟩,
⟨"§ 17", "10", "ist bei Neubauten, ausgenommen für Nebenanlagen im Sinn des § 10 Abs 4 zweiter Satz, ein von einem hiezu"⟩,
⟨"§ 17", "9", "fzutragen. (9) Sind in der Baubewilligung Bedingungen gemäß § 9 Abs 2 dritter Satz aufgenommen, darf di"⟩,
⟨"§ 17a", "9", "die Gesamtenergieeffizienz; im Fall einer Bewilligung gemäß § 9 Abs 1b hat sich die Bestätigung auf den"⟩,
⟨"§ 17b", "17a", "ängige Stelle des Landes Salzburg oder durch Personen gemäß § 17a Abs 1 auf Basis standardisierter Modell"⟩,
⟨"§ 17c", "19b", "gseinheiten, Energieausweiserstellern und Prüforganen gemäß § 19b Abs 1, Erzeugern und Importeuren von Ba"⟩,
⟨"§ 19a", "19b", "en und Bauteilen durchzuführen: Heizungs- und Klimaanlagen (§ 19b), private Wasserversorgungsanlagen, Heb"⟩,
⟨"§ 20", "19", "(1) Soweit bauliche Anlagen vom Eigentümer gemäß § 19 Abs 1 in einem den Bauvorschriften ents"⟩,
⟨"§ 20", "17", "ahmen zu treffen. (7) Stellt die Baubehörde eine den in den §§ 17 Abs 9 und 19 Abs 2 aufgestellten Grunds"⟩,
⟨"§ 21", "16", "ilichen Auftrages zur Beseitigung einer baulichen Maßnahme (§ 16 Abs 3 und 4) oder zum Abbruch einer bau"⟩,
⟨"§ 21", "20", "(§ 16 Abs 3 und 4) oder zum Abbruch einer baulichen Anlage (§ 20 Abs 4 und 5) kann die Baubehörde die zu"⟩,
⟨"§ 22", "2", "zur Erteilung der Bewilligung für bauliche Maßnahmen der in § 2 Abs 1 Z 1, 3, 4 und 8 angeführten Art s"⟩,
⟨"§ 22", "21", "ngs- oder Abbruchaufträgen notwendigen Sicherungsmaßnahmen (§ 21 Abs 1) ein Sachverständiger heranzuzieh"⟩,
⟨"§ 22a", "17c", "e nach den vorstehenden Absätzen übermittelten Daten findet § 17c Abs 1, 4 und 5 sinngemäß Anwendung."⟩,
⟨"§ 23", "12", "baubehördliche Bewilligung eine bauliche Maßnahme ausführt (§ 12 Abs 1 und 2); trotz Einstellung gemäß §"⟩,
⟨"§ 23", "16", "ßnahme ausführt (§ 12 Abs 1 und 2); trotz Einstellung gemäß § 16 Abs 1 und 2 bzw 7 eine bauliche Maßnahm"⟩,
⟨"§ 23", "16", "hen Maßnahme nicht nur geringfügig vom Baukonsens abweicht (§ 16 Abs 4 bzw 7); Bauten oder Teile von sol"⟩,
⟨"§ 23", "17", "e von solchen vor vollständiger Erstattung der Anzeige nach § 17 Abs 2 benützt (§ 17 Abs 1 dritter Satz)"⟩,
⟨"§ 23", "17", "llständiger Erstattung der Anzeige nach § 17 Abs 2 benützt (§ 17 Abs 1 dritter Satz); als Bauausführende"⟩,
⟨"§ 23", "17", "n Teilen dieser unrichtigerweise bestätigt bzw bescheinigt (§ 17 Abs 2 Z 1 bis 3); als Bauausführender, "⟩,
⟨"§ 23", "17", "Bauvorschriften unrichtigerweise bestätigt bzw bescheinigt (§ 17 Abs 2 Z 1 bis 3); eine bauliche Anlage "⟩,
⟨"§ 23", "9", "rer Bewilligungsdauer bzw Dauer der Kenntnisnahme entfernt (§ 9 Abs 3 bzw § 10 Abs 1); sich trotz der V"⟩,
⟨"§ 23", "10", "gsdauer bzw Dauer der Kenntnisnahme entfernt (§ 9 Abs 3 bzw § 10 Abs 1); sich trotz der Verpflichtung de"⟩,
⟨"§ 23", "11", "§ 9 Abs 3 bzw § 10 Abs 1); sich trotz der Verpflichtung des § 11 Abs 1 nicht eines befugten Bauausführen"⟩,
⟨"§ 23", "11", "ewilligung und der maßgeblichen Bauvorschriften im Sinn des § 11 Abs 3 bzw 4 sorgt; als Bauherr, Bauausf"⟩,
⟨"§ 23", "11", "ie Verfügungen der Baubehörde nicht ohne Verzug im Sinn des § 11 Abs 5 weitergibt; den Beginn der Ausfüh"⟩,
⟨"§ 23", "12", " der Anzeige nicht einen erforderlichen Vertrag anschließt (§ 12 Abs 3); mit der Anzeige der baulichen M"⟩,
⟨"§ 23", "11", "); mit der Anzeige der baulichen Maßnahme nicht einen gemäß § 11 bestellten bzw im Fall der Bestellung e"⟩,
⟨"§ 23", "12", "lichen Maßnahme den neu bestellten Bauführer namhaft macht (§ 12 Abs 4); bei der Ausführung der bauliche"⟩,
⟨"§ 23", "13", "er gegen eine auf § 13 Abs 1 gestützte Verordnung verstößt (§ 13 Abs. 1); Organen der Baubehörde den Zut"⟩,
⟨"§ 23", "17", "Benützung von Bauten oder Teilen von solchen nicht anzeigt (§ 17 Abs. 1); mit Vollendung der baulichen M"⟩,
⟨"§ 23", "17", "lt oder Baustelleneinrichtungen nicht vollständig entfernt (§ 17 Abs. 6); vor der Herstellung von gemäß "⟩,
⟨"§ 23", "9", "ändig entfernt (§ 17 Abs. 6); vor der Herstellung von gemäß § 9 Abs. 2 dritter Satz vorgeschriebenen Ne"⟩,
⟨"§ 23", "17", " vorgeschriebenen Nebenanlagen die bauliche Anlage benützt (§ 17 Abs. 9); als Aussteller eines Energieau"⟩,
⟨"§ 23", "17c", "flichtung zur Registrierung und Verarbeitung der Daten nach § 17c Abs 2 zweiter Satz nicht ohne Verzug na"⟩,
⟨"§ 23", "18", "scht oder abändert, die Anbringung von Orientierungstafeln (§ 18 Abs. 5), Straßentafeln (§ 18 Abs. 8) ni"⟩,
⟨"§ 23", "18", "ngung von Orientierungstafeln (§ 18 Abs. 5), Straßentafeln (§ 18 Abs. 8) nicht duldet oder Orientierungs"⟩,
⟨"§ 23", "19b", "ls Eigentümer Heizungsanlagen oder Klimaanlagen im Sinn des § 19b Abs 1 nicht überprüfen lässt; als Ausst"⟩,
⟨"§ 23", "19b", "richts seiner Verpflichtung zur Verarbeitung der Daten nach § 19b Abs 3 dritter Satz nicht ohne Verzug na"⟩,
⟨"§ 23", "9", "avon ohne die erforderliche Bewilligung in einer mit den im § 9 Abs. 1 Z 1 angeführten raumordnungsrech"⟩,
⟨"§ 23", "3", "Dritten wissentlich nutzen lässt, es unterlässt, eine gemäß § 3 anzeigepflichtige Maßnahme vor Beginn i"⟩,
⟨"§ 23", "12", " werden. (3) Der strafbare Tatbestand einer Übertretung des § 12 Abs. 1 endet hinsichtlich des unzulässi"⟩,
⟨"§ 23", "17", "konsens. Die Übertretung der Nichtbefolgung des Gebotes des § 17 Abs. 1 endet erst mit der Erstattung de"⟩]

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

end AustrianLegalLean.Refs.SbgBauPolG
