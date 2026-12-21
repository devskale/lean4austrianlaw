import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-lrkons-stmkbaug-20261210 – nicht von Hand ändern.
Innere Verweise (170), geprüft gegen die 146 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.StmkBauG

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "11a", "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23", "24", "25", "26", "26a", "27", "28", "28a", "29", "29a", "30", "31", "32", "33", "34", "35", "36", "37", "38", "39", "40", "41", "42", "43", "44", "48", "49", "50", "51", "52", "53", "54", "55", "56", "57", "58", "59", "60", "61", "62", "63", "64", "65", "66", "67", "68", "69", "70", "71", "72", "73", "74", "75", "76", "77", "78", "79", "80", "80a", "80b", "80c", "80d", "80e", "80f", "80g", "80h", "81", "81a", "82", "83", "84", "86", "87", "88", "89", "89a", "90", "91", "92", "92a", "92b", "95", "96", "97", "98", "99", "100", "101", "101a", "101b", "117", "118", "118a", "118b", "119", "119a", "119b", "119c", "119d", "119e", "119f", "119g", "119h", "119i", "119j", "119k", "119l", "119m", "119n", "119o", "119p", "119q", "119r", "119s", "119t", "119u", "119v", "119w", "119x", "119y", "120", "120a", "121"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 Tree.leaf) 3145728 (Tree.node Tree.leaf 4194304 Tree.leaf)) 5242880 (Tree.node (Tree.node (Tree.node Tree.leaf 6291456 Tree.leaf) 7340032 Tree.leaf) 8388608 (Tree.node Tree.leaf 9437184 Tree.leaf))) 10485760 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 11534336 Tree.leaf) 11534337 Tree.leaf) 12582912 (Tree.node Tree.leaf 13631488 Tree.leaf)) 14680064 (Tree.node (Tree.node Tree.leaf 15728640 Tree.leaf) 16777216 (Tree.node Tree.leaf 17825792 Tree.leaf)))) 18874368 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 19922944 Tree.leaf) 20971520 Tree.leaf) 22020096 (Tree.node Tree.leaf 23068672 Tree.leaf)) 24117248 (Tree.node (Tree.node Tree.leaf 25165824 Tree.leaf) 26214400 (Tree.node Tree.leaf 27262976 Tree.leaf))) 27262977 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 28311552 Tree.leaf) 29360128 Tree.leaf) 29360129 (Tree.node Tree.leaf 30408704 Tree.leaf)) 30408705 (Tree.node (Tree.node Tree.leaf 31457280 Tree.leaf) 32505856 (Tree.node Tree.leaf 33554432 Tree.leaf))))) 34603008 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 35651584 Tree.leaf) 36700160 Tree.leaf) 37748736 (Tree.node Tree.leaf 38797312 Tree.leaf)) 39845888 (Tree.node (Tree.node (Tree.node Tree.leaf 40894464 Tree.leaf) 41943040 Tree.leaf) 42991616 (Tree.node Tree.leaf 44040192 Tree.leaf))) 45088768 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 46137344 Tree.leaf) 50331648 Tree.leaf) 51380224 (Tree.node Tree.leaf 52428800 Tree.leaf)) 53477376 (Tree.node (Tree.node Tree.leaf 54525952 Tree.leaf) 55574528 (Tree.node Tree.leaf 56623104 Tree.leaf)))) 57671680 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 58720256 Tree.leaf) 59768832 Tree.leaf) 60817408 (Tree.node Tree.leaf 61865984 Tree.leaf)) 62914560 (Tree.node (Tree.node Tree.leaf 63963136 Tree.leaf) 65011712 (Tree.node Tree.leaf 66060288 Tree.leaf))) 67108864 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 68157440 Tree.leaf) 69206016 Tree.leaf) 70254592 (Tree.node Tree.leaf 71303168 Tree.leaf)) 72351744 (Tree.node (Tree.node Tree.leaf 73400320 Tree.leaf) 74448896 (Tree.node Tree.leaf 75497472 Tree.leaf)))))) 76546048 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 77594624 Tree.leaf) 78643200 Tree.leaf) 79691776 (Tree.node Tree.leaf 80740352 Tree.leaf)) 81788928 (Tree.node (Tree.node (Tree.node Tree.leaf 82837504 Tree.leaf) 83886080 Tree.leaf) 83886081 (Tree.node Tree.leaf 83886082 Tree.leaf))) 83886083 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 83886084 Tree.leaf) 83886085 Tree.leaf) 83886086 (Tree.node Tree.leaf 83886087 Tree.leaf)) 83886088 (Tree.node (Tree.node Tree.leaf 84934656 Tree.leaf) 84934657 (Tree.node Tree.leaf 85983232 Tree.leaf)))) 87031808 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 88080384 Tree.leaf) 90177536 Tree.leaf) 91226112 (Tree.node Tree.leaf 92274688 Tree.leaf)) 93323264 (Tree.node (Tree.node Tree.leaf 93323265 Tree.leaf) 94371840 (Tree.node Tree.leaf 95420416 Tree.leaf))) 96468992 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 96468993 Tree.leaf) 96468994 Tree.leaf) 99614720 (Tree.node Tree.leaf 100663296 Tree.leaf)) 101711872 (Tree.node (Tree.node Tree.leaf 102760448 Tree.leaf) 103809024 (Tree.node Tree.leaf 104857600 Tree.leaf))))) 105906176 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 105906177 Tree.leaf) 105906178 Tree.leaf) 122683392 (Tree.node Tree.leaf 123731968 Tree.leaf)) 123731969 (Tree.node (Tree.node Tree.leaf 123731970 Tree.leaf) 124780544 (Tree.node Tree.leaf 124780545 Tree.leaf))) 124780546 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 124780547 Tree.leaf) 124780548 Tree.leaf) 124780549 (Tree.node Tree.leaf 124780550 Tree.leaf)) 124780551 (Tree.node (Tree.node Tree.leaf 124780552 Tree.leaf) 124780553 (Tree.node Tree.leaf 124780554 Tree.leaf)))) 124780555 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 124780556 Tree.leaf) 124780557 Tree.leaf) 124780558 (Tree.node Tree.leaf 124780559 Tree.leaf)) 124780560 (Tree.node (Tree.node Tree.leaf 124780561 Tree.leaf) 124780562 (Tree.node Tree.leaf 124780563 Tree.leaf))) 124780564 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 124780565 Tree.leaf) 124780566 Tree.leaf) 124780567 (Tree.node Tree.leaf 124780568 Tree.leaf)) 124780569 (Tree.node (Tree.node Tree.leaf 125829120 Tree.leaf) 125829121 (Tree.node Tree.leaf 126877696 Tree.leaf)))))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 6", "19", " und zum Anschluss an die Fernwärme ist bei Neubauten gemäß § 19 Z 1 oder § 20 Z 1 zugleich mit der Baub"⟩,
⟨"§ 6", "20", "luss an die Fernwärme ist bei Neubauten gemäß § 19 Z 1 oder § 20 Z 1 zugleich mit der Baubewilligung, un"⟩,
⟨"§ 11a", "21", "gen (ausgenommen Werbe- und Ankündigungseinrichtungen gemäß § 21 Abs. 1 Z 6) zum Schutz des Straßen‐, Or"⟩,
⟨"§ 13", "82", "aus brandschutztechnischen Gründen aus der Verordnung gemäß § 82 allfällig ergebende Erfordernis der Ein"⟩,
⟨"§ 14", "18", "bauungsplan festgelegt ist oder sich ihr Ausmaß nicht gemäß § 18 ergibt und den Zeitpunkt der Übergabe d"⟩,
⟨"§ 19", "20", "Vorhaben sind baubewilligungspflichtig, sofern sich aus den §§ 20 und 21 nichts anderes ergibt: Neu-, Zu- oder U"⟩,
⟨"§ 19", "21", "Vorhaben sind baubewilligungspflichtig, sofern sich aus den §§ 20 und 21 nichts anderes ergibt: Neu-, Zu- oder U"⟩,
⟨"§ 19", "4", "Umbauten von baulichen Anlagen sowie größere Renovierungen (§ 4 Z 34a); Nutzungsänderungen, die auf die"⟩,
⟨"§ 20", "33", " gelten die Bestimmungen des vereinfachten Verfahrens gemäß § 33, soweit sich aus §§ 19 und 21 nichts an"⟩,
⟨"§ 20", "19", "en des vereinfachten Verfahrens gemäß § 33, soweit sich aus §§ 19 und 21 nichts anderes ergibt: Neu-, Zu- oder U"⟩,
⟨"§ 20", "21", "en des vereinfachten Verfahrens gemäß § 33, soweit sich aus §§ 19 und 21 nichts anderes ergibt: Neu-, Zu- oder U"⟩,
⟨"§ 20", "88", "ern die Geländeveränderungen im Freiland Auswirkungen gemäß § 88 im Bauland verursachen könnten; die ort"⟩,
⟨"§ 20", "40", "lt wurde oder ein vergleichbarer rechtmäßiger Bestand gemäß § 40 vorliegt; Batterieanlagen mit einem Ene"⟩,
⟨"§ 20", "21", " Energieinhalt von mehr als 20 kWh, wenn ein Nachweis gemäß § 21 Abs. 2 Z 2a lit. b nicht vorliegt, oder"⟩,
⟨"§ 20", "4", "r als 100 kWh; die Durchführung von größeren Renovierungen (§ 4 Z 34a) bei bestehenden Kleinhäusern; de"⟩,
⟨"§ 21", "26", "und Forstwirtschaft, sofern keine Nachbarrechte im Sinn des § 26 Abs. 1 Z 1 und 2 berührt werden; kleine"⟩,
⟨"§ 21", "4", "en seitlichen Umschließungen, die keine Gebäudeeigenschaft (§ 4 Z 29) bewirken; Skulpturen und Zierbrun"⟩,
⟨"§ 21", "11a", "mt höchstens 2,0 m² aufweisen, sofern keine Verordnung nach § 11a Abs. 2 besteht; bauliche Anlagen für Pa"⟩,
⟨"§ 21", "20", "agerung von Heizöl bis 300 l; der Abbruch aller nicht unter § 20 Z 6 fallenden baulichen Anlagen; die wä"⟩,
⟨"§ 21", "40", "lt wurde oder ein vergleichbarer rechtmäßiger Bestand gemäß § 40 vorliegt; bei meldepflichtigen Vorhaben"⟩,
⟨"§ 21", "80b", "tzes von hocheffizienten alternativen Systemen im Sinne des § 80b Abs. 1, sofern die neue Feuerungsanlage"⟩,
⟨"§ 22", "19", "vorhaben, das aus baubewilligungspflichtigen Vorhaben gemäß § 19 und baubewilligungspflichtigen Vorhaben"⟩,
⟨"§ 22", "20", "igungspflichtigen Vorhaben im vereinfachten Verfahren gemäß § 20 besteht, als baubewilligungspflichtiges"⟩,
⟨"§ 22", "19", "§ 20 besteht, als baubewilligungspflichtiges Vorhaben gemäß § 19 Z 8 einzureichen. Hinsichtlich der dem "⟩,
⟨"§ 23", "92a", "ngabe der Raumnutzung und der Nutzflächen sowie im Fall des § 92a die Darstellung der Abstellplätze, die "⟩,
⟨"§ 23", "92b", "ktur für Elektrofahrzeuge auszustatten sind und im Fall des § 92b die Darstellung des Zugangspunktes zum "⟩,
⟨"§ 23", "8", "berprüfbarer Form; die Angabe des Bodenversiegelungsgrades (§ 8 Abs. 3 oder 4) in überprüfbarer Form; d"⟩,
⟨"§ 23", "4", "r geplanten Geländeveränderungen (natürliches Gelände gemäß § 4 Z 46 und geplantes neues Gelände mit je"⟩,
⟨"§ 23", "81", "Energieeinsparung und Wärmeschutz: den Energieausweis gemäß § 81; den Nachweis der Erfüllung der Anforde"⟩,
⟨"§ 23", "82", "rderungen gemäß § 80 in Verbindung mit der Verordnung gemäß § 82, soweit diese Anforderungen im Energiea"⟩,
⟨"§ 23", "80b", "achgebiet erbrachten Nachweis, dass die Anforderungen gemäß § 80b Abs. 1 berücksichtigt werden; die Berec"⟩,
⟨"§ 23", "80b", "äß § 80b Abs. 1 berücksichtigt werden; die Berechnung gemäß § 80b Abs. 2 Z 1 bis 3 in überprüfbarer Form;"⟩,
⟨"§ 24", "19", "en. (4) Benötigt ein bewilligungspflichtiges Vorhaben gemäß § 19 eine Genehmigung nach den gewerberechtl"⟩,
⟨"§ 25", "22", "ständigkeit und Richtigkeit hin überprüfte Verzeichnis nach § 22 Abs. 2 Z 4 bekannt geworden sind, die G"⟩,
⟨"§ 25", "27", "r Bauverhandlung einschließlich des Hinweises auf die gemäß § 27 Abs. 1 eintretenden Folgen (Verlust der"⟩,
⟨"§ 26", "13", "weit damit ein Immissionsschutz verbunden ist die Abstände (§ 13); den Schallschutz (§ 77 Abs. 1) die br"⟩,
⟨"§ 26", "77", "schutz verbunden ist die Abstände (§ 13); den Schallschutz (§ 77 Abs. 1) die brandschutztechnische Ausfü"⟩,
⟨"§ 26", "52", "sführung der Außenwände von Bauwerken an der Nachbargrenze (§ 52 Abs. 2) die Vermeidung einer sonstigen "⟩,
⟨"§ 26", "57", "nzumutbaren Belästigung bzw. unzumutbaren Beeinträchtigung (§ 57 Abs. 2, § 58, § 60 Abs. 1, § 66 zweiter"⟩,
⟨"§ 26", "58", "elästigung bzw. unzumutbaren Beeinträchtigung (§ 57 Abs. 2, § 58, § 60 Abs. 1, § 66 zweiter Satz und § 8"⟩,
⟨"§ 26", "60", "gung bzw. unzumutbaren Beeinträchtigung (§ 57 Abs. 2, § 58, § 60 Abs. 1, § 66 zweiter Satz und § 88) die"⟩,
⟨"§ 26", "66", "umutbaren Beeinträchtigung (§ 57 Abs. 2, § 58, § 60 Abs. 1, § 66 zweiter Satz und § 88) die Baueinstellu"⟩,
⟨"§ 26", "88", "gung (§ 57 Abs. 2, § 58, § 60 Abs. 1, § 66 zweiter Satz und § 88) die Baueinstellung und die Beseitigung"⟩,
⟨"§ 26", "41", "iter Satz und § 88) die Baueinstellung und die Beseitigung (§ 41 Abs. 6). (2) (Anm: derogiert durch § 82"⟩,
⟨"§ 26", "26", ", die dem Wohnen dienen, sind auch Einwendungen im Sinn des § 26 Abs. 1 Z 1 zu berücksichtigen, mit dene"⟩,
⟨"§ 27", "25", "(1) Wurde eine Bauverhandlung gemäß § 25 Abs. 1 letzter Satz und zusätzlich in g"⟩,
⟨"§ 27", "26", "örde oder während der Verhandlung Einwendungen im Sinne des § 26 Abs. 1 erhebt. Eine Kundmachungsform is"⟩,
⟨"§ 27", "26", "ignis verhindert war, rechtzeitig Einwendungen im Sinne des § 26 Abs. 1 zu erheben, und den kein Verschu"⟩,
⟨"§ 28a", "28", "(1) In Verfahren nach § 28 Abs. 2 und 3 gilt die Genehmigung eines"⟩,
⟨"§ 29a", "95", "hr als zehn Jahre vergangen und werden die Interessen gemäß § 95 Abs. 1 durch eine aufrechte baubehördli"⟩,
⟨"§ 30", "41", "uliche Anlage und die Nutzungsänderung als nicht bewilligt (§ 41). (4) Eine Verlängerung der Frist ist b"⟩,
⟨"§ 33", "20", "ragen. (2) Dem Antrag sind anzuschließen: für Vorhaben nach § 20 Z 1, 1a, 2 lit. a bis d und Z 3 die Unt"⟩,
⟨"§ 33", "22", "h § 20 Z 1, 1a, 2 lit. a bis d und Z 3 die Unterlagen gemäß § 22 und § 23 sowie zusätzlich der Nachweis "⟩,
⟨"§ 33", "23", "1, 1a, 2 lit. a bis d und Z 3 die Unterlagen gemäß § 22 und § 23 sowie zusätzlich der Nachweis der Zusti"⟩,
⟨"§ 33", "20", "erfertigung der Baupläne zu erfolgen hat; für Vorhaben nach § 20 Z 2 lit. e bis g sowie lit. i bis l, Z "⟩,
⟨"§ 33", "22", "eigentumsgesetz 2002, erforderlichenfalls der Nachweis nach § 22 Abs. 2 Z 3, die gegebenenfalls erforder"⟩,
⟨"§ 33", "20", "raßenverwaltungsrechtlichen Bestimmungen, für Vorhaben nach § 20 Z 2 lit. h die erforderlichen Grundriss"⟩,
⟨"§ 33", "20", " Heizungs- und Klimaanlagengesetzes 2021; für Vorhaben nach § 20 Z 5 zusätzlich die Unterlagen gemäß § 2"⟩,
⟨"§ 33", "23", " für Vorhaben nach § 20 Z 5 zusätzlich die Unterlagen gemäß § 23 Abs. 1 Z 8 betreffend Energieeinsparung"⟩,
⟨"§ 33", "20", "effend Energieeinsparung und Wärmeschutz; für Vorhaben nach § 20 Z 6 die Unterlagen gemäß § 32; für Vorh"⟩,
⟨"§ 33", "32", "ärmeschutz; für Vorhaben nach § 20 Z 6 die Unterlagen gemäß § 32; für Vorhaben nach § 20 Z 4 und 4a ein "⟩,
⟨"§ 33", "20", " nach § 20 Z 6 die Unterlagen gemäß § 32; für Vorhaben nach § 20 Z 4 und 4a ein Lageplan im Maßstab 1:10"⟩,
⟨"§ 33", "20", "eichern mit Darlegung des Energieinhalts, für Vorhaben nach § 20 Z 4 zusätzlich Angaben zum Schallleistu"⟩,
⟨"§ 33", "26", "iften steht, die subjektiv-öffentlichen Nachbarrechte gemäß § 26 eingehalten werden. (5) Liegen nicht sä"⟩,
⟨"§ 33", "24", "en nach den Bestimmungen des II. Abschnittes dieses Teiles (§§ 24 ff) einzuleiten und den Bauwerber hievo"⟩,
⟨"§ 33", "20", " den Bauwerber hievon zu verständigen. (6) Bauvorhaben nach § 20 Z 2 lit. i hat die Behörde durch Anschl"⟩,
⟨"§ 33", "29", "en ab Vorlage der vollständigen Unterlagen nach Maßgabe des § 29 bescheidmäßig zu entscheiden. §§ 30 und"⟩,
⟨"§ 34", "19", "(1) Der Bauherr hat zur Durchführung von Vorhaben gemäß § 19 Z 1 (ausgenommen Nebengebäude) und § 20"⟩,
⟨"§ 34", "20", " von Vorhaben gemäß § 19 Z 1 (ausgenommen Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z "⟩,
⟨"§ 34", "19", " Z 1 (ausgenommen Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z 2 lit. b, größeren Renov"⟩,
⟨"§ 34", "20", "mmen Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z 2 lit. b, größeren Renovierungen gemä"⟩,
⟨"§ 34", "20", " § 19 Z 3 und § 20 Z 2 lit. b, größeren Renovierungen gemäß § 20 Z 5 und Vorhaben gemäß § 19 Z 8, soweit"⟩,
⟨"§ 34", "19", "b, größeren Renovierungen gemäß § 20 Z 5 und Vorhaben gemäß § 19 Z 8, soweit sie aus Vorhaben gemäß Z 1 "⟩,
⟨"§ 35", "41", " die Behörde diese Bauarbeiten in sinngemäßer Anwendung des § 41 einstellen. Für die Sicherstellung der "⟩,
⟨"§ 35", "42", "stellen. Für die Sicherstellung der Funktionsfähigkeit gilt § 42 sinngemäß. (6) Mehr als geringfügige Ab"⟩,
⟨"§ 35", "4", "ilt § 42 sinngemäß. (6) Mehr als geringfügige Abweichungen (§ 4 Z 4) von den genehmigten Projektsunterl"⟩,
⟨"§ 37", "19", "uprodukte verlangen. (3) Der Bauherr hat bei Vorhaben gemäß § 19 Z 1 (ausgenommen größere Renovierungen "⟩,
⟨"§ 37", "20", " 1 (ausgenommen größere Renovierungen und Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z "⟩,
⟨"§ 37", "19", "Renovierungen und Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z 2 lit. b und Vorhaben ge"⟩,
⟨"§ 37", "20", " und Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z 2 lit. b und Vorhaben gemäß § 19 Z 8,"⟩,
⟨"§ 37", "19", "ragen gemäß § 19 Z 3 und § 20 Z 2 lit. b und Vorhaben gemäß § 19 Z 8, soweit sie aus Vorhaben gemäß Z 1 "⟩,
⟨"§ 38", "19", "(1) Der Bauherr hat nach Vollendung von Vorhaben gemäß § 19 Z 1 (ausgenommen Nebengebäude) und § 20"⟩,
⟨"§ 38", "20", " von Vorhaben gemäß § 19 Z 1 (ausgenommen Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z "⟩,
⟨"§ 38", "19", " Z 1 (ausgenommen Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z 2 lit. b, größeren Renov"⟩,
⟨"§ 38", "20", "mmen Nebengebäude) und § 20 Z 1, Garagen gemäß § 19 Z 3 und § 20 Z 2 lit. b, größeren Renovierungen gemä"⟩,
⟨"§ 38", "20", " § 19 Z 3 und § 20 Z 2 lit. b, größeren Renovierungen gemäß § 20 Z 5, Vorhaben gemäß § 19 Z 8, soweit si"⟩,
⟨"§ 38", "19", "t. b, größeren Renovierungen gemäß § 20 Z 5, Vorhaben gemäß § 19 Z 8, soweit sie aus Vorhaben gemäß Z 1 "⟩,
⟨"§ 42", "41", "ofort angeordnet und vollstreckt werden. (2) Abweichend von § 41 Abs. 3 können Werbe- und Ankündigungsei"⟩,
⟨"§ 48", "43", " sonst die Erfüllung der bautechnischen Anforderungen gemäß § 43 beeinträchtigt werden, Beschädigungen v"⟩,
⟨"§ 80c", "80b", "der Einsatz von hocheffizienten alternativen Systemen gemäß § 80b Abs. 1 zu prüfen. Diese sind einzusetze"⟩,
⟨"§ 80f", "89", "(1) Gebäude im Sinn des § 89 Abs. 3 Z 2 bis 11 mit einer Heizungsanl"⟩,
⟨"§ 80f", "89", "tliche Zweckmäßigkeit gegeben sind. (2) Gebäude im Sinn des § 89 Abs. 3 Z 2 bis 11 mit einer Klimaanlage"⟩,
⟨"§ 80h", "80g", "regierung hat aufgrund der Daten in der Fernwärmedatenbank (§ 80g) festzustellen, ob ein Fernwärmesystem "⟩,
⟨"§ 80h", "4", "system die Anforderungen für qualitätsgesicherte Fernwärme (§ 4 Z 53b) erfüllt. Die Feststellung erfolg"⟩,
⟨"§ 80h", "80g", " das Ergebnis der Prüfung mitzuteilen und die Angaben gemäß § 80g Abs. 1 Z 1 und 2 in gesammelter Form im"⟩,
⟨"§ 81", "82", "(1) Ein Energieausweis nach Maßgabe der Verordnung gemäß § 82 ist zu erstellen: bei Neubauten von Geb"⟩,
⟨"§ 81", "4", "en: bei Neubauten von Gebäuden; bei größeren Renovierungen (§ 4 Z 34a) von Gebäuden; bei Abweichungen v"⟩,
⟨"§ 81", "35", ") von Gebäuden; bei Abweichungen von genehmigten Bauplänen (§ 35 Abs. 6) in den Fällen der Z 1 und 2, we"⟩,
⟨"§ 81", "82", "n die Bestimmungen dieses Gesetzes und der Verordnung gemäß § 82 sinngemäß. (2) Ein Energieausweis ist n"⟩,
⟨"§ 81", "80a", " Ein Energieausweis ist nicht zu erstellen für Gebäude nach § 80a Abs. 2 Z 1 bis 6. (3) Der Energieauswei"⟩,
⟨"§ 81a", "81", " Zu diesem Zweck hat der Aussteller eines Energieausweises (§ 81 Abs. 4) die Daten des Energieausweises "⟩,
⟨"§ 82", "80b", "mmungen über Umfang und Inhalt der Alternativenprüfung nach § 80b Abs. 1 und zu den Kriterien zur Abgrenz"⟩,
⟨"§ 82", "80d", "r Abgrenzung der Anwendbarkeit der Systemanforderungen nach § 80d Abs. 1 sowie weitere Anforderungen an d"⟩,
⟨"§ 82", "80f", "Systemen für die Gebäudeautomatisierung und -steuerung nach § 80f Abs. 3 festlegen. (4) Die Behörde hat a"⟩,
⟨"§ 88", "20", "Bei Veränderungen des Geländes gemäß § 20 dürfen damit verbundene Änderungen der "⟩,
⟨"§ 92a", "89", "ubauten und größeren Renovierungen von Gebäuden im Sinn des § 89 Abs. 3 Z 2 bis 11 sowie bei der Erricht"⟩,
⟨"§ 92b", "4", "(1) Bei Neubauten und größeren Renovierungen von Gebäuden (§ 4 Z 34a) sind glasfaserfähige gebäudeinte"⟩,
⟨"§ 95", "40", "echtmäßiger Bestand für Gebäude mit Aufenthaltsräumen gemäß § 40 vorliegt oder so genutzt werden, dass b"⟩,
⟨"§ 99", "96", "Die Erfüllung der Voraussetzungen gemäß den §§ 96 bis 98 ist von der Antragstellerin/vom Antrags"⟩,
⟨"§ 99", "97", "Die Erfüllung der Voraussetzungen gemäß den §§ 96 bis 98 ist von der Antragstellerin/vom Antrags"⟩,
⟨"§ 99", "98", "Die Erfüllung der Voraussetzungen gemäß den §§ 96 bis 98 ist von der Antragstellerin/vom Antrags"⟩,
⟨"§ 101a", "19", "erneuerbaren Quellen bedürfen nach Maßgabe dieses Gesetzes (§ 19 und § 20) einer Bewilligung. Die nachfo"⟩,
⟨"§ 101a", "20", "ren Quellen bedürfen nach Maßgabe dieses Gesetzes (§ 19 und § 20) einer Bewilligung. Die nachfolgenden R"⟩,
⟨"§ 101a", "22", "rde elektronisch eingebracht werden und hat in Ergänzung zu § 22 und § 23 bzw. § 33 folgende zusätzliche"⟩,
⟨"§ 101a", "23", "ronisch eingebracht werden und hat in Ergänzung zu § 22 und § 23 bzw. § 33 folgende zusätzliche Unterlag"⟩,
⟨"§ 101a", "33", "ngebracht werden und hat in Ergänzung zu § 22 und § 23 bzw. § 33 folgende zusätzliche Unterlagen zu umfa"⟩,
⟨"§ 101a", "101b", "heimnisse befinden und falls ja, welche; bei Anträgen gemäß § 101b Abs. 2 im Falle der Einspeisung elektri"⟩,
⟨"§ 101b", "101a", " Monaten ab Erteilung der Vollständigkeitsbestätigung gemäß § 101a Abs. 4 zu entscheiden. Dies gilt nicht "⟩,
⟨"§ 101b", "20", "olarthermischen Anlagen mit einer Höhe von mehr als 3,50 m (§ 20 Z 2 lit. l) mit einer Leistung bis zu 1"⟩,
⟨"§ 101b", "101a", "em Monat ab Erteilung der Vollständigkeitsbestätigung gemäß § 101a Abs. 4 zu entscheiden. Solche Photovolt"⟩,
⟨"§ 118", "19", "n von Gebäuden ohne erforderliche Baubewilligung errichtet (§ 19 Z 1 und § 20 Z 1); Nutzungsänderungen o"⟩,
⟨"§ 118", "20", "n ohne erforderliche Baubewilligung errichtet (§ 19 Z 1 und § 20 Z 1); Nutzungsänderungen ohne die erfor"⟩,
⟨"§ 118", "19", "nderungen ohne die erforderliche Baubewilligung durchführt (§ 19 Z 2 oder § 20 Z 1a); Gebäude (ausgenomm"⟩,
⟨"§ 118", "20", " die erforderliche Baubewilligung durchführt (§ 19 Z 2 oder § 20 Z 1a); Gebäude (ausgenommen Nebengebäud"⟩,
⟨"§ 118", "20", "de (ausgenommen Nebengebäude) ohne Baubewilligung abbricht (§ 20 Z 6); baubewilligungspflichtige Vorhabe"⟩,
⟨"§ 118", "19", "bbricht (§ 20 Z 6); baubewilligungspflichtige Vorhaben nach § 19 Z 1 (ausgenommen Nebengebäude), § 20 Z "⟩,
⟨"§ 118", "20", "lichtige Vorhaben nach § 19 Z 1 (ausgenommen Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b, § 20 Z "⟩,
⟨"§ 118", "19", "orhaben nach § 19 Z 1 (ausgenommen Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b, § 20 Z 5 und Vorh"⟩,
⟨"§ 118", "20", "ch § 19 Z 1 (ausgenommen Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b, § 20 Z 5 und Vorhaben nach "⟩,
⟨"§ 118", "20", "enommen Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b, § 20 Z 5 und Vorhaben nach § 19 Z 8, soweit "⟩,
⟨"§ 118", "19", " Z 1, § 19 Z 3, § 20 Z 2 lit. b, § 20 Z 5 und Vorhaben nach § 19 Z 8, soweit letztere aus den zuvor ange"⟩,
⟨"§ 118", "34", "zu gesetzlich berechtigten Bauführer herangezogen zu haben (§ 34 Abs. 1); bei Durchführung von Bauarbeit"⟩,
⟨"§ 118", "35", "ichen Einrichtungen funktionsfähig hergestellt worden sind (§ 35 Abs. 5); als Eigentümer bauliche Anlage"⟩,
⟨"§ 118", "7", "r Gemeinde oder dem zuständigen Versorgungsbetrieb anzeigt (§ 7 Abs. 2); Vorhaben gemäß § 19 und § 20 o"⟩,
⟨"§ 118", "19", "gen Versorgungsbetrieb anzeigt (§ 7 Abs. 2); Vorhaben gemäß § 19 und § 20 ohne die erforderliche Baubewi"⟩,
⟨"§ 118", "20", "rgungsbetrieb anzeigt (§ 7 Abs. 2); Vorhaben gemäß § 19 und § 20 ohne die erforderliche Baubewilligung a"⟩,
⟨"§ 118", "21", "und 3 zu bestrafen sind; bei meldepflichtige Vorhaben gemäß § 21 Abs. 2 Z 1 und 3 der Mitteilung die Bes"⟩,
⟨"§ 118", "21", "nhaltung der bautechnischen Anforderungen nicht anschließt (§ 21 Abs. 3); bei meldepflichtigen Vorhaben "⟩,
⟨"§ 118", "21", "schließt (§ 21 Abs. 3); bei meldepflichtigen Vorhaben gemäß § 21 Abs. 2 Z 2 der Mitteilung den Nachweis "⟩,
⟨"§ 118", "21", "gspegels durch ein technisches Datenblatt nicht anschließt (§ 21 Abs. 3); nach Fertigstellung der meldep"⟩,
⟨"§ 118", "21", "3); nach Fertigstellung der meldepflichtigen Vorhaben gemäß § 21 Abs. 2 Z 3 der Gemeinde keine Dichtheit"⟩,
⟨"§ 118", "21", " eines Sachverständigen oder befugten Unternehmers vorlegt (§ 21 Abs. 3); bei meldepflichtigen Vorhaben "⟩,
⟨"§ 118", "21", " vorlegt (§ 21 Abs. 3); bei meldepflichtigen Vorhaben gemäß § 21 Abs. 2 Z 2a der Mitteilung den Nachweis"⟩,
⟨"§ 118", "21", "m Brandausbruch der Batterieanlage führt, nicht anschließt (§ 21 Abs. 3); bei meldepflichtigen Vorhaben "⟩,
⟨"§ 118", "21", "schließt (§ 21 Abs. 3); bei meldepflichtigen Vorhaben gemäß § 21 Abs. 2 Z 2b der Mitteilung die Bestätig"⟩,
⟨"§ 118", "21", "basispegels an der relevanten Grundgrenze nicht anschließt (§ 21 Abs. 3); den Zeitpunkt des Baubeginns d"⟩,
⟨"§ 118", "34", "3); den Zeitpunkt des Baubeginns der Behörde nicht anzeigt (§ 34 Abs. 2); die bauliche Anlage nicht fach"⟩,
⟨"§ 118", "34", "ligungsgemäß und den Bauvorschriften entsprechend ausführt (§ 34 Abs. 3); nicht dafür sorgt, daß alle er"⟩,
⟨"§ 118", "34", "llfälligen Überprüfung durch die Behörde aufbewahrt werden (§ 34 Abs. 4); nicht unverzüglich der Behörde"⟩,
⟨"§ 118", "34", "hrung zurückgelegt hat oder ihm der Auftrag entzogen wurde (§ 34 Abs. 5); bei baubewilligungspflichtigen"⟩,
⟨"§ 118", "19", "(§ 34 Abs. 5); bei baubewilligungspflichtigen Vorhaben nach § 19 Z 1 (ausgenommen größere Renovierungen "⟩,
⟨"§ 118", "20", "9 Z 1 (ausgenommen größere Renovierungen und Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b und Vorh"⟩,
⟨"§ 118", "19", "genommen größere Renovierungen und Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b und Vorhaben nach "⟩,
⟨"§ 118", "20", "rößere Renovierungen und Nebengebäude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b und Vorhaben nach § 19 Z 8, "⟩,
⟨"§ 118", "19", "ude), § 20 Z 1, § 19 Z 3, § 20 Z 2 lit. b und Vorhaben nach § 19 Z 8, soweit letztere aus den zuvor ange"⟩,
⟨"§ 118", "37", " die Fertigstellung des Rohbaues nicht schriftlich anzeigt (§ 37 Abs. 3); bei Bauführungen Bauprodukte e"⟩,
⟨"§ 118", "80f", "erwachungsgesetzes 2013 entsprechen; der Verpflichtung nach § 80f Abs. 1 oder Abs. 2 jeweils in Verbindun"⟩,
⟨"§ 118", "81a", "es Landes Steiermark in elektronischer Form zu übermitteln (§ 81a Abs. 1); als Aussteller eines Energieau"⟩,
⟨"§ 118", "81a", "erforderlich sind, nicht oder nicht fristgerecht nachkommt (§ 81a Abs. 4); Feuerungsanlagen errichtet und"⟩,
⟨"§ 118", "84", "ischen Heizungs- und Klimaanlagengesetzes 2021 entsprechen (§ 84); als BetreiberIn der Garage die Feuerl"⟩,
⟨"§ 118", "119s", "t oder nicht fristgerecht nachkommt; der Verpflichtung nach § 119s Abs. 3 Z 1 oder Z 2 nicht oder nicht fr"⟩,
⟨"§ 118b", "28", "ren eines Verzeichnisses für nichtamtliche Sachverständige (§ 28, § 28a); zur Umsetzung eines unabhängig"⟩,
⟨"§ 118b", "28a", "nes Verzeichnisses für nichtamtliche Sachverständige (§ 28, § 28a); zur Umsetzung eines unabhängigen Kont"⟩,
⟨"§ 118b", "81a", "ung eines unabhängigen Kontrollsystems für Energieausweise (§ 81a), einschließlich der Verarbeitung in de"⟩,
⟨"§ 119", "22", "den ist. (4) Wird um die Erteilung der Baubewilligung gemäß § 22 zu einem Zeitpunkt angesucht, in welche"⟩,
⟨"§ 119", "22", "Ansuchen angeschlossene Widmungsbewilligungsbescheid die im § 22 Abs. 2 Z 5 geforderten Angaben über die"⟩,
⟨"§ 119", "14", "wurde, so ist im Verfahren zur Erteilung der Baubewilligung § 14 nicht anzuwenden. (7) Weicht ein vollen"⟩,
⟨"§ 119s", "89", "31. Dezember 2024 zu erfüllen. (3) Bei Gebäuden im Sinn des § 89 Abs. 3 Z 2 bis 11 sowie Garagen und Par"⟩,
⟨"§ 119t", "29a", "hen Maßnahmen zu setzen. (3) Die erstmalige Berechnung nach § 29a Abs. 7 hat rückwirkend ab dem Tag der E"⟩,
⟨"§ 119v", "38", "§ 38 Abs. 2a gilt nicht für Neu- und Zubaute"⟩]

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

end AustrianLegalLean.Refs.StmkBauG
