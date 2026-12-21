import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-lrkons-kbo1996-20261210 – nicht von Hand ändern.
Innere Verweise (234), geprüft gegen die 59 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.KBO1996

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23", "24", "24a", "25", "26", "27", "28", "29", "30", "31", "32", "33", "34", "35", "36", "37", "38", "39", "40", "41", "41a", "42", "43", "44", "45", "46", "47", "48", "49", "50", "51", "52", "53", "54", "55", "55a", "56"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 (Tree.node Tree.leaf 3145728 Tree.leaf)) 4194304 (Tree.node (Tree.node Tree.leaf 5242880 Tree.leaf) 6291456 (Tree.node Tree.leaf 7340032 Tree.leaf))) 8388608 (Tree.node (Tree.node (Tree.node Tree.leaf 9437184 Tree.leaf) 10485760 (Tree.node Tree.leaf 11534336 Tree.leaf)) 12582912 (Tree.node (Tree.node Tree.leaf 13631488 Tree.leaf) 14680064 Tree.leaf))) 15728640 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 16777216 Tree.leaf) 17825792 (Tree.node Tree.leaf 18874368 Tree.leaf)) 19922944 (Tree.node (Tree.node Tree.leaf 20971520 Tree.leaf) 22020096 (Tree.node Tree.leaf 23068672 Tree.leaf))) 24117248 (Tree.node (Tree.node (Tree.node Tree.leaf 25165824 Tree.leaf) 25165825 (Tree.node Tree.leaf 26214400 Tree.leaf)) 27262976 (Tree.node (Tree.node Tree.leaf 28311552 Tree.leaf) 29360128 Tree.leaf)))) 30408704 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 31457280 Tree.leaf) 32505856 (Tree.node Tree.leaf 33554432 Tree.leaf)) 34603008 (Tree.node (Tree.node Tree.leaf 35651584 Tree.leaf) 36700160 (Tree.node Tree.leaf 37748736 Tree.leaf))) 38797312 (Tree.node (Tree.node (Tree.node Tree.leaf 39845888 Tree.leaf) 40894464 (Tree.node Tree.leaf 41943040 Tree.leaf)) 42991616 (Tree.node (Tree.node Tree.leaf 42991617 Tree.leaf) 44040192 Tree.leaf))) 45088768 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 46137344 Tree.leaf) 47185920 (Tree.node Tree.leaf 48234496 Tree.leaf)) 49283072 (Tree.node (Tree.node Tree.leaf 50331648 Tree.leaf) 51380224 (Tree.node Tree.leaf 52428800 Tree.leaf))) 53477376 (Tree.node (Tree.node (Tree.node Tree.leaf 54525952 Tree.leaf) 55574528 (Tree.node Tree.leaf 56623104 Tree.leaf)) 57671680 (Tree.node (Tree.node Tree.leaf 57671681 Tree.leaf) 58720256 Tree.leaf)))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 4", "34", " Sicherung der Ausübung der Überwachungsbefugnisse nach den §§ 34, 35, 46 und 51 im Rahmen ihres gesetzmäßigen Wirkungsb"⟩,
⟨"§ 4", "35", " Sicherung der Ausübung der Überwachungsbefugnisse nach den §§ 34, 35, 46 und 51 im Rahmen ihres gesetzmäßigen Wirkungsb"⟩,
⟨"§ 4", "46", " Sicherung der Ausübung der Überwachungsbefugnisse nach den §§ 34, 35, 46 und 51 im Rahmen ihres gesetzmäßigen Wirkungsb"⟩,
⟨"§ 4", "51", " Sicherung der Ausübung der Überwachungsbefugnisse nach den §§ 34, 35, 46 und 51 im Rahmen ihres gesetzmäßigen Wirkungsb"⟩,
⟨"§ 5", "10", "interessenten unentgeltlich ein Merkblatt über die nach den §§ 10 bis 12 beizubringenden Belege auszuhändigen. B"⟩,
⟨"§ 5", "11", "interessenten unentgeltlich ein Merkblatt über die nach den §§ 10 bis 12 beizubringenden Belege auszuhändigen. B"⟩,
⟨"§ 5", "12", "interessenten unentgeltlich ein Merkblatt über die nach den §§ 10 bis 12 beizubringenden Belege auszuhändigen. B"⟩,
⟨"§ 6", "7", "n es sich nicht um ein mitteilungspflichtiges Vorhaben nach § 7 handelt, bedarf einer Baubewilligung: d"⟩,
⟨"§ 7", "6", "r einer sonstigen baulichen Anlage bestehen, bedürfen gemäß § 6 einer Baubewilligung, wenn durch die Än"⟩,
⟨"§ 7", "13", "ben nach Abs. 1 lit. a bis i müssen den Anforderungen gemäß § 13 Abs. 2 lit. a, b und d, § 17 Abs. 2 lit"⟩,
⟨"§ 7", "17", "müssen den Anforderungen gemäß § 13 Abs. 2 lit. a, b und d, § 17 Abs. 2 lit. a bis c, §§ 26 und 27 entsp"⟩,
⟨"§ 7", "26", "emäß § 13 Abs. 2 lit. a, b und d, § 17 Abs. 2 lit. a bis c, §§ 26 und 27 entsprechen. Vorhaben nach Abs. 1 lit. "⟩,
⟨"§ 7", "27", "emäß § 13 Abs. 2 lit. a, b und d, § 17 Abs. 2 lit. a bis c, §§ 26 und 27 entsprechen. Vorhaben nach Abs. 1 lit. "⟩,
⟨"§ 7", "7b", ", die einem überörtlichen Entwicklungsprogramm im Sinne von § 7b oder dem überörtlichen Entwicklungsprog"⟩,
⟨"§ 7", "13", "ngsprogramms sowie den Anforderungen gemäß § 7c K-ROG 2021, § 13 Abs. 2 lit. d, § 17 Abs. 2 lit. a bis c"⟩,
⟨"§ 7", "17", "en Anforderungen gemäß § 7c K-ROG 2021, § 13 Abs. 2 lit. d, § 17 Abs. 2 lit. a bis c, § 26 und § 27 ents"⟩,
⟨"§ 7", "26", "c K-ROG 2021, § 13 Abs. 2 lit. d, § 17 Abs. 2 lit. a bis c, § 26 und § 27 entsprechen. Vorhaben nach Abs"⟩,
⟨"§ 7", "27", "021, § 13 Abs. 2 lit. d, § 17 Abs. 2 lit. a bis c, § 26 und § 27 entsprechen. Vorhaben nach Abs. 1 lit. "⟩,
⟨"§ 7", "26", "n. Vorhaben nach Abs. 1 lit. j müssen den Anforderungen der §§ 26 und 27 entsprechen. (4) Vorhaben nach Abs. 1 s"⟩,
⟨"§ 7", "27", "n. Vorhaben nach Abs. 1 lit. j müssen den Anforderungen der §§ 26 und 27 entsprechen. (4) Vorhaben nach Abs. 1 s"⟩,
⟨"§ 7", "26", "e Vorhaben müssen der Bewilligung und den Anforderungen der §§ 26 und 27 entsprechen."⟩,
⟨"§ 7", "27", "e Vorhaben müssen der Bewilligung und den Anforderungen der §§ 26 und 27 entsprechen."⟩,
⟨"§ 9", "9", "§ 9 Antrag (1) Die Erteilung der Baubewilli"⟩,
⟨"§ 9", "6", "(2) Der Antrag hat Art, Lage und Umfang - bei Vorhaben nach § 6 lit a bis c auch die Verwendung - des V"⟩,
⟨"§ 9", "6", "chtet, bei Anträgen auf Erteilung einer Baubewilligung nach § 6 lit a bis d den Namen des Bewilligungsw"⟩,
⟨"§ 11", "6", "(1) Bei Vorhaben nach § 6 lit. a bis c sind dem Antrag nur die Be"⟩,
⟨"§ 11", "10", "n nach § 6 lit. a bis c sind dem Antrag nur die Belege nach § 10 Abs. 1 lit. a bis c anzuschließen. (2) "⟩,
⟨"§ 11", "6", "10 Abs. 1 lit. a bis c anzuschließen. (2) Bei Vorhaben nach § 6 lit. a und b sind dem Antrag als Belege"⟩,
⟨"§ 11", "6", "eurteilung des Vorhabens ermöglichen. (3) Bei Vorhaben nach § 6 lit. a bis c sind der Antrag, die Besch"⟩,
⟨"§ 12", "6", "(1) Die Behörde hat für den Fall, dass ein Vorhaben nach § 6 lit. a bis c auf einer Fläche ausgeführ"⟩,
⟨"§ 12", "6", "17, Denkmalschutzgesetz) eine Bewilligung für Vorhaben nach § 6 lit. a bis c vorsieht, dem Bewilligungs"⟩,
⟨"§ 12", "6", "en. (2) Die Behörde hat für den Fall, daß ein Vorhaben nach § 6 lit. a bis c auf Waldboden im Sinn des "⟩,
⟨"§ 12", "6", ". 1 und 2 dürfen nur erteilt werden, wenn ein Vorhaben nach § 6 lit. a bis c nicht schon deshalb abzuwe"⟩,
⟨"§ 12", "15", "n nach § 6 lit. a bis c nicht schon deshalb abzuweisen ist (§ 15 Abs. 1), weil ihm der Flächenwidmungspl"⟩,
⟨"§ 12", "6", "t. (4) Die Behörde hat für den Fall, dass ein Vorhaben nach § 6 lit. a gemäß § 5 Abs. 1 oder gemäß § 10"⟩,
⟨"§ 13", "6", "(1) Bei Vorhaben nach § 6 lit. a bis c hat eine Vorprüfung stattz"⟩,
⟨"§ 13", "6", "r Abwasserbeseitigung entgegenstehen. (3) Bei Vorhaben nach § 6 lit. a bis c, die wegen ihrer außergewö"⟩,
⟨"§ 15", "13", "(1) Steht dem Vorhaben einer der Gründe des § 13 Abs. 2 entgegen, hat die Behörde den An"⟩,
⟨"§ 15", "10", "t, die nicht kürzer als ein Jahr sein darf, die Belege nach § 10 Abs. 1 lit. f beizubringen, sofern dies"⟩,
⟨"§ 15", "10", ". f beizubringen, sofern diese nicht bereits vorliegen. Auf § 10 Abs. 3 bis 5 ist Bedacht zu nehmen. (3)"⟩,
⟨"§ 16", "6", "(1) Wird der Antrag auf Erteilung einer Baubewilligung nach § 6 lit. a oder b weder zurückgewiesen noch"⟩,
⟨"§ 16", "15", "gung nach § 6 lit. a oder b weder zurückgewiesen noch gemäß § 15 Abs. 1 abgewiesen, hat die Behörde – au"⟩,
⟨"§ 16", "24", "abgewiesen, hat die Behörde – ausgenommen in den Fällen des § 24 – eine mit einem Augenschein verbundene"⟩,
⟨"§ 16", "10", "undeigentümer (Miteigentümer), sofern seine Zustimmung nach § 10 Abs. 1 lit. b erforderlich ist; der Eig"⟩,
⟨"§ 16", "23", "s Superädifikates bei Bauführungen an diesem; die Anrainer (§ 23 Abs. 2); der Planverfasser (§ 10 Abs. 4"⟩,
⟨"§ 16", "10", "n an diesem; die Anrainer (§ 23 Abs. 2); der Planverfasser (§ 10 Abs. 4); der Bauleiter (§ 30), sofern e"⟩,
⟨"§ 16", "30", "23 Abs. 2); der Planverfasser (§ 10 Abs. 4); der Bauleiter (§ 30), sofern er bereits bestimmt ist. (3) W"⟩,
⟨"§ 17", "3", "gegenstehen. Die Baubewilligung darf durch die Behörden des § 3 nur mit schriftlichem Bescheid erteilt "⟩,
⟨"§ 17", "6", "s solchen Unfalls verschlimmern kann. (2) Bei Vorhaben nach § 6 lit. a bis c darf die Baubewilligung da"⟩,
⟨"§ 17", "13", "ung darüber hinaus nur erteilt werden, wenn kein Grund nach § 13 Abs. 2 entgegensteht und eine der Art, "⟩,
⟨"§ 17", "6", "gung hat das Vorhaben nach Art und Lage - bei Vorhaben nach § 6 lit. a bis c auch nach der Verwendung -"⟩,
⟨"§ 17", "6", "ie ihr zugrundeliegen, zu bezeichnen. (4) Bei Vorhaben nach § 6 lit. a bis c im Rahmen der Land- und Fo"⟩,
⟨"§ 18", "17", "(1) Entspricht das Vorhaben den Voraussetzungen des § 17 Abs. 1 und 1a nicht, sind diese durch A"⟩,
⟨"§ 18", "6", "aben ausgeführt werden müssen. Beziehen sich Vorhaben gemäß § 6 lit.b und c auf bestehende Gebäude oder"⟩,
⟨"§ 18", "6", "hutz des Ortsbildes erforderlich ist. (5) Bei Vorhaben nach § 6 lit. a bis c hat die Behörde die Schaff"⟩,
⟨"§ 18", "6", "spolizeiliche Interessen, hat die Behörde bei Vorhaben nach § 6 lit. a bis c die im Hinblick auf die Ar"⟩,
⟨"§ 19", "18", "ewilligung nicht gegeben und können sie durch Auflagen nach § 18 Abs. 1 nicht hergestellt oder können di"⟩,
⟨"§ 19", "18", "§ 18 Abs. 1 nicht hergestellt oder können die Auflagen nach § 18 Abs. 3 und 5 nicht erfüllt werden, ist "⟩,
⟨"§ 19", "23", "rsagen. (2) Öffentlichrechtliche Einwendungen der Parteien (§ 23 Abs. 1 bis 6) stehen der Erteilung der "⟩,
⟨"§ 20", "6", "(1) Mit der Ausführung eines Vorhabens nach § 6 darf erst mit dem Eintritt der Rechtskr"⟩,
⟨"§ 21", "18", "rung darf die Baubewilligung hinsichtlich der Auflagen nach § 18 Abs. 8 in jeder Richtung abgeändert wer"⟩,
⟨"§ 22", "10", "ntümer), wenn der Antragsteller nicht Alleineigentümer ist; § 10 Abs. 1 lit. b gilt in gleicher Weise; e"⟩,
⟨"§ 22", "9", "Superädifikates ist. Im übrigen gelten die Bestimmungen der §§ 9, 17 bis 19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhabe"⟩,
⟨"§ 22", "17", "Superädifikates ist. Im übrigen gelten die Bestimmungen der §§ 9, 17 bis 19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhabe"⟩,
⟨"§ 22", "18", "Superädifikates ist. Im übrigen gelten die Bestimmungen der §§ 9, 17 bis 19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhabe"⟩,
⟨"§ 22", "19", "Superädifikates ist. Im übrigen gelten die Bestimmungen der §§ 9, 17 bis 19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhabe"⟩,
⟨"§ 22", "23", "Superädifikates ist. Im übrigen gelten die Bestimmungen der §§ 9, 17 bis 19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhabe"⟩,
⟨"§ 22", "24", "Superädifikates ist. Im übrigen gelten die Bestimmungen der §§ 9, 17 bis 19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhabe"⟩,
⟨"§ 22", "6", "19, 23 und 24 sinngemäß. (3) Bezieht sich bei Vorhaben nach § 6 lit. a bis c die Änderung auf Größe, Fo"⟩,
⟨"§ 22", "13", " sonstigen baulichen Anlage, sind auch die Bestimmungen der §§ 13 bis 15 sinngemäß anzuwenden. (4) Werden die Be"⟩,
⟨"§ 22", "14", " sonstigen baulichen Anlage, sind auch die Bestimmungen der §§ 13 bis 15 sinngemäß anzuwenden. (4) Werden die Be"⟩,
⟨"§ 22", "15", " sonstigen baulichen Anlage, sind auch die Bestimmungen der §§ 13 bis 15 sinngemäß anzuwenden. (4) Werden die Be"⟩,
⟨"§ 23", "10", "ie Miteigentümer des Baugrundstückes, deren Zustimmung nach § 10 Abs. 1 lit. b erforderlich ist; der Eig"⟩,
⟨"§ 23", "10", "igentümer gemäß § 2 Abs. 5 WEG 2002, deren Zustimmung gemäß § 10 Abs. 1 lit. b nicht erforderlich ist, s"⟩,
⟨"§ 23", "6", "iner gemäß Abs. 2 lit. a und b sind bei einem Vorhaben nach § 6 lit. a, b, d und e, das sich auf ein Ge"⟩,
⟨"§ 23", "6", " gemäß Abs. 2 lit. c und d sind nur bei einem Vorhaben nach § 6 lit. a und c zu Wohnzwecken auf bisher "⟩,
⟨"§ 24", "6", "(1) Für Anträge auf Erteilung einer Baubewilligung nach § 6 lit. a, b, d und e gelten abweichend vo"⟩,
⟨"§ 24", "23", "iehen. (2) Parteien des Verfahrens sind: die Parteien gemäß § 23 Abs. 1 lit. a bis d; die Anrainer gemäß"⟩,
⟨"§ 24", "23", "grundstück höchstens 15 m entfernt sind; die Anrainer gemäß § 23 Abs. 2 lit. c und d. (4) Anrainer in Ve"⟩,
⟨"§ 24", "23", "3 lit. a und Abs. 4 sind nur berechtigt, Einwendungen gemäß § 23 Abs. 3 lit. b bis g zu erheben. (6) Die"⟩,
⟨"§ 24", "23", "gemäß Abs. 3 lit. b sind nur berechtigt, Einwendungen gemäß § 23 Abs. 6 zu erheben; die Rechte als Anrai"⟩,
⟨"§ 24", "4", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "5", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "6", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "7", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "8", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "9", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "10", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Siche"⟩,
⟨"§ 24", "17", "Ortsbildes; die Wahrung der Interessen der Sicherheit gemäß § 17 Abs. 1a; die Wahrung der subjektiv-öffe"⟩,
⟨"§ 24", "4", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "5", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "6", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "7", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "8", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "9", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "10", " Bebauungsplan; die Einhaltung der Abstandsvorschriften der §§ 4 bis 10 der Kärntner Bauvorschriften; die Wahru"⟩,
⟨"§ 24", "17", "Ortsbildes; die Wahrung der Interessen der Sicherheit gemäß § 17 Abs. 1; die Wahrung der subjektiv-öffen"⟩,
⟨"§ 24", "9", "innen vier Monaten ab Einlangen des vollständigen Antrages (§§ 9 bis 12) zu entscheiden. (10) § 40 ist nicht an"⟩,
⟨"§ 24", "10", "innen vier Monaten ab Einlangen des vollständigen Antrages (§§ 9 bis 12) zu entscheiden. (10) § 40 ist nicht an"⟩,
⟨"§ 24", "11", "innen vier Monaten ab Einlangen des vollständigen Antrages (§§ 9 bis 12) zu entscheiden. (10) § 40 ist nicht an"⟩,
⟨"§ 24", "12", "innen vier Monaten ab Einlangen des vollständigen Antrages (§§ 9 bis 12) zu entscheiden. (10) § 40 ist nicht an"⟩,
⟨"§ 24", "40", "s vollständigen Antrages (§§ 9 bis 12) zu entscheiden. (10) § 40 ist nicht anzuwenden. Die Belege nach §"⟩,
⟨"§ 24", "39", "ntscheiden. (10) § 40 ist nicht anzuwenden. Die Belege nach § 39 Abs. 2 sind vom Inhaber der Baubewillig"⟩,
⟨"§ 25", "19", "Baubewilligungsbescheide sind mit Nichtigkeit bedroht, wenn § 19 nicht eingehalten wurde durch eine Verl"⟩,
⟨"§ 25", "13", "wenn § 19 nicht eingehalten wurde durch eine Verletzung des § 13 Abs. 2 lit. a bis d; den Mangel einer e"⟩,
⟨"§ 25", "17", "entsprechenden Verbindung zu einer öffentlichen Fahrstraße (§ 17 Abs. 2 lit. a); den Mangel einer entspr"⟩,
⟨"§ 25", "17", "r entsprechenden Wasserversorgung oder Abwasserbeseitigung (§ 17 Abs. 2 lit. b und c); die Festlegung vo"⟩,
⟨"§ 27", "7", "gungswerber oder der Eigentümer einer baulichen Anlage nach § 7 den Nachweis zu erbringen, dass die ver"⟩,
⟨"§ 29", "6", "(1) Vorhaben nach § 6 lit. a, b, d und e sowie Vorhaben nach "⟩,
⟨"§ 29", "7", "1) Vorhaben nach § 6 lit. a, b, d und e sowie Vorhaben nach § 7 Abs. 5 dürfen nur von befugten Unterneh"⟩,
⟨"§ 29", "28", "es Vorhabens und in seiner Umgebung vermieden wird und nach § 28 getroffene Anordnungen eingehalten werd"⟩,
⟨"§ 29", "18", "t. (5) Die Unternehmer sind verpflichtet, die Auflagen nach § 18 Abs. 1, 5, 8, 10 und 12 einzuhalten, di"⟩,
⟨"§ 29", "18", "gen nach § 18 Abs. 1, 5, 8, 10 und 12 einzuhalten, die nach § 18 Abs. 7 verlangten Überprüfungen durchzu"⟩,
⟨"§ 29", "39", " (6) Die Unternehmer sind verpflichtet, Bestätigungen gemäß § 39 Abs. 2 auszustellen. (7) Besteht das au"⟩,
⟨"§ 30", "6", "r Koordination und Leitung der Ausführung von Vorhaben nach § 6 lit. a, b, d und e sowie § 7 Abs. 5 ein"⟩,
⟨"§ 30", "7", "r Ausführung von Vorhaben nach § 6 lit. a, b, d und e sowie § 7 Abs. 5 einen Bauleiter zu bestellen. De"⟩,
⟨"§ 30", "29", "uleiter muss gleichzeitig befugter Unternehmer im Sinne des § 29 Abs. 1 oder Sachverständiger sein und s"⟩,
⟨"§ 30", "29", "r Behörde gegenüber für die Einhaltung der Vorschriften des § 29 Abs. 1 und dafür verantwortlich, daß sä"⟩,
⟨"§ 30", "39", " und dafür verantwortlich, daß sämtliche Bestätigungen nach § 39 Abs. 2 vorgelegt werden. Er hat dafür z"⟩,
⟨"§ 31", "6", "(1) Der Beginn der Ausführung von Vorhaben nach § 6 ist längstens binnen einer Woche der Be"⟩,
⟨"§ 31", "6", "Auftrag das Vorhaben ausgeführt wird. (3) Bei Vorhaben nach § 6 lit a, b, d und e ist gleichzeitig der "⟩,
⟨"§ 33", "26", "kt der Ausführung auf die Erfüllung der Anforderungen gemäß §§ 26 und 27 überprüfen zu lassen. (2) Der Rauchfang"⟩,
⟨"§ 33", "27", "kt der Ausführung auf die Erfüllung der Anforderungen gemäß §§ 26 und 27 überprüfen zu lassen. (2) Der Rauchfang"⟩,
⟨"§ 34", "6", "nkreten, begründeten Verdachtes zu prüfen, ob Vorhaben nach § 6 ohne Baubewilligung oder abweichend von"⟩,
⟨"§ 34", "7", "nden Plänen, Berechnungen und Beschreibungen; Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5, ausgeführt "⟩,
⟨"§ 34", "7", "Berechnungen und Beschreibungen; Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5, ausgeführt werden oder v"⟩,
⟨"§ 34", "23", "in subjektiv-öffentliches Recht eines Anrainers im Sinn des § 23 Abs. 3 lit. a bis g, des § 23 Abs. 4 bi"⟩,
⟨"§ 34", "23", "t eines Anrainers im Sinn des § 23 Abs. 3 lit. a bis g, des § 23 Abs. 4 bis 6 oder des § 24 Abs. 5 und 6"⟩,
⟨"§ 34", "24", "es § 23 Abs. 3 lit. a bis g, des § 23 Abs. 4 bis 6 oder des § 24 Abs. 5 und 6 verletzt, so hat dieser in"⟩,
⟨"§ 34", "35", "Recht der Antragstellung auf behördliche Maßnahmen nach den §§ 35 und 36 und anschließend Parteistellung in dies"⟩,
⟨"§ 34", "36", "Recht der Antragstellung auf behördliche Maßnahmen nach den §§ 35 und 36 und anschließend Parteistellung in dies"⟩,
⟨"§ 34", "7", "n. (4) Abs. 3 gilt sinngemäß für Anrainer von Vorhaben nach § 7, die entgegen § 7 Abs. 3 oder 5 ausgefü"⟩,
⟨"§ 34", "7", " sinngemäß für Anrainer von Vorhaben nach § 7, die entgegen § 7 Abs. 3 oder 5 ausgeführt werden oder vo"⟩,
⟨"§ 34", "7", "hrt werden oder vollendet wurden, ausgenommen Vorhaben nach § 7 Abs. 1 lit. f."⟩,
⟨"§ 35", "6", "(1) Stellt die Behörde fest, daß Vorhaben nach § 6 lit. a, b, d oder e ohne Baubewilligung"⟩,
⟨"§ 35", "7", "hnungen und Beschreibungen ausgeführt werden; Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5 ausgeführt w"⟩,
⟨"§ 35", "7", "eschreibungen ausgeführt werden; Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5 ausgeführt werden; Baupro"⟩,
⟨"§ 35", "27", "en; Bauprodukte verwendet werden, die den Anforderungen des § 27 Abs. 1 nicht entsprechen; Vorhaben nach"⟩,
⟨"§ 35", "6", "orderungen des § 27 Abs. 1 nicht entsprechen; Vorhaben nach § 6 lit. a, b, d oder e sowie nach § 7 Abs."⟩,
⟨"§ 35", "7", "tsprechen; Vorhaben nach § 6 lit. a, b, d oder e sowie nach § 7 Abs. 5 nicht von befugten Unternehmern "⟩,
⟨"§ 36", "6", "(1) Stellt die Behörde fest, dass Vorhaben nach § 6 ohne Baubewilligung oder abweichend von"⟩,
⟨"§ 36", "35", " werden oder vollendet wurden, so hat sie – unbeschadet des § 35 – dem Inhaber der Baubewilligung, bei B"⟩,
⟨"§ 36", "18", "on Abstandsflächen oder von projektsändernden Auflagen nach § 18 sowie eine Überschreitung der Geschossf"⟩,
⟨"§ 36", "7", "ngsantrages. (3) Stellt die Behörde fest, daß Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5 ausgeführt w"⟩,
⟨"§ 36", "7", "(3) Stellt die Behörde fest, daß Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5 ausgeführt werden oder vo"⟩,
⟨"§ 36", "35", "emessen festzusetzenden Frist mit Bescheid aufzutragen. (4) § 35 Abs. 6 gilt in gleicher Weise."⟩,
⟨"§ 37", "7", "gegenüber dem Inhaber der Baubewilligung, bei Vorhaben nach § 7 gegenüber dem Grundeigentümer, die weit"⟩,
⟨"§ 37", "35", " Schutzes des Ortbildes erfordern. (2) Die Bestimmungen des § 35 Abs. 5 und 6 gelten sinngemäß."⟩,
⟨"§ 38", "7", "gegenüber dem Inhaber der Baubewilligung, bei Vorhaben nach § 7 gegenüber dem Grundeigentümer, die Durc"⟩,
⟨"§ 38", "35", "Arbeiten nach Abs. 1 binnen angemessener Frist aufzutragen. § 35 Abs. 6 gilt in gleicher Weise."⟩,
⟨"§ 39", "6", "(1) Die Vollendung von Vorhaben nach § 6 lit. a, b, d und e ist der Behörde binn"⟩,
⟨"§ 39", "29", "ler mit der Ausführung des Vorhabens betrauten Unternehmer (§ 29 Abs. 1) vorzulegen, aus denen jeweils h"⟩,
⟨"§ 39", "29", "läne, Berechnungen und Beschreibungen, den Bestimmungen des § 29 Abs. 1 und § 27 Abs. 1 sowie den Bestim"⟩,
⟨"§ 39", "27", "en und Beschreibungen, den Bestimmungen des § 29 Abs. 1 und § 27 Abs. 1 sowie den Bestimmungen der Kärnt"⟩,
⟨"§ 39", "7", "uholen und vorzulegen. (4) Die Vollendung von Vorhaben nach § 7 Abs. 1 lit. a Z 20 ist der Behörde binn"⟩,
⟨"§ 40", "6", "(1) Die Behörde hat bei Vorhaben nach § 6 lit. a, b, d und e zu prüfen, ob bei Ab"⟩,
⟨"§ 40", "26", ", ob bei Abgasanlagen die Erfüllung der Anforderungen gemäß §§ 26 und 27 durch Befunde nach § 33 Abs. 2 nachgewi"⟩,
⟨"§ 40", "27", ", ob bei Abgasanlagen die Erfüllung der Anforderungen gemäß §§ 26 und 27 durch Befunde nach § 33 Abs. 2 nachgewi"⟩,
⟨"§ 40", "33", "ung der Anforderungen gemäß §§ 26 und 27 durch Befunde nach § 33 Abs. 2 nachgewiesen ist; bei Anlagen od"⟩,
⟨"§ 40", "18", "ist; bei Anlagen oder Anlagenteilen, deren Überprüfung nach § 18 Abs. 7 angeordnet wurde, die Eignung du"⟩,
⟨"§ 40", "29", " 18 Abs. 7 angeordnet wurde, die Eignung durch Befunde nach § 29 Abs. 5 nachgewiesen ist; alle Bestätigu"⟩,
⟨"§ 40", "39", "5 nachgewiesen ist; alle Bestätigungen der Unternehmer nach § 39 Abs. 2 vorliegen. (2) Werden die Belege"⟩,
⟨"§ 40", "39", "- nach Ablauf von einer Woche ab Einlangen der Meldung nach § 39 Abs. 1 benützt werden, sofern den Bestä"⟩,
⟨"§ 40", "39", "h § 39 Abs. 1 benützt werden, sofern den Bestätigungen nach § 39 Abs. 2 die Qualität öffentlicher Urkund"⟩,
⟨"§ 40", "39", "der Belege nach Abs. 1 lit. a bis c ist auf Antrag des nach § 39 Abs. 1 zur Meldung Verpflichteten durch"⟩,
⟨"§ 43", "43", "§ 43 Erhaltungspflicht (1) Die Eigentümer vo"⟩,
⟨"§ 43", "18", "bewilligung notwendig ist, oder die auf Grund von Auflagen (§ 18 Abs 4 und 5) hergestellt worden sind, m"⟩,
⟨"§ 43", "26", " diese in einem Zustand erhalten, der den Anforderungen des § 26 unter Bedachtnahme auf ihre Verwendung "⟩,
⟨"§ 43", "7", "dung entspricht. (2) Abs 1 gilt sinngemäß für Vorhaben nach § 7."⟩,
⟨"§ 44", "43", "Behörde fest, daß der Eigentümer der Erhaltungspflicht nach § 43 nicht nachkommt, so hat sie die Herstel"⟩,
⟨"§ 44", "18", "ne angemessene Frist festzusetzen. (3) Die Bestimmungen der §§ 18 Abs. 8, 26 bis 36 und 38 bis 40 gelten "⟩,
⟨"§ 45", "27", "von solchen oder den Austausch von verbotenen Bauprodukten (§ 27 Abs. 1) zu verfügen. (2) Die Bestimmung"⟩,
⟨"§ 45", "18", "odukten (§ 27 Abs. 1) zu verfügen. (2) Die Bestimmungen der §§ 18 Abs. 8, 29 bis 31, 34, 36, 38 bis 40 un"⟩,
⟨"§ 47", "44", "(1) Im Verfahren nach §§ 44 und 45 ist den Eigentümern und den Anrainern G"⟩,
⟨"§ 47", "45", "(1) Im Verfahren nach §§ 44 und 45 ist den Eigentümern und den Anrainern G"⟩,
⟨"§ 48", "48", "§ 48 Benützung (1) Die Grundeigentümer haben"⟩,
⟨"§ 50", "35", "hne Baubewilligung ausführt oder ausführen lässt oder gemäß § 35 Abs. 1 und 2 eingestellte Arbeiten fort"⟩,
⟨"§ 50", "29", "sie erstellt zu haben; als Unternehmer die Bestimmungen des § 29 Abs. 4, ausgenommen unwesentliche Abwei"⟩,
⟨"§ 50", "36", "Abs. 4, ausgenommen unwesentliche Abweichungen im Sinne des § 36 Abs. 1a, oder des § 29 Abs. 5 übertritt"⟩,
⟨"§ 50", "29", "esentliche Abweichungen im Sinne des § 36 Abs. 1a, oder des § 29 Abs. 5 übertritt oder unrichtige Bestät"⟩,
⟨"§ 50", "29", "es § 29 Abs. 5 übertritt oder unrichtige Bestätigungen nach § 29 Abs. 6 ausstellt; als Bauleiter die Bes"⟩,
⟨"§ 50", "30", "h § 29 Abs. 6 ausstellt; als Bauleiter die Bestimmungen des § 30 Abs. 2 oder des § 39 Abs. 2 übertritt; "⟩,
⟨"§ 50", "39", "lt; als Bauleiter die Bestimmungen des § 30 Abs. 2 oder des § 39 Abs. 2 übertritt; als Sachverständiger "⟩,
⟨"§ 50", "29", "ertritt; als Sachverständiger unrichtige Bestätigungen nach § 29 Abs. 7 oder § 39 Abs. 3 ausstellt; mit "⟩,
⟨"§ 50", "39", "verständiger unrichtige Bestätigungen nach § 29 Abs. 7 oder § 39 Abs. 3 ausstellt; mit Geldstrafe bis zu"⟩,
⟨"§ 50", "36", " lässt, ausgenommen unwesentliche Abweichungen im Sinne des § 36 Abs. 1a; gemäß § 35 Abs. 1 und 2 einges"⟩,
⟨"§ 50", "35", "unwesentliche Abweichungen im Sinne des § 36 Abs. 1a; gemäß § 35 Abs. 1 und 2 eingestellte Arbeiten fort"⟩,
⟨"§ 50", "27", "e verwendet oder verwenden lässt, die den Anforderungen des § 27 Abs. 1 nicht entsprechen. mit Geldstraf"⟩,
⟨"§ 50", "29", " mit Geldstrafe bis zu 3.000 Euro, wer die Bestimmungen der § 29 Abs. 3, § 30 Abs. 1, §§ 31, §§ 33, 39 A"⟩,
⟨"§ 50", "30", "fe bis zu 3.000 Euro, wer die Bestimmungen der § 29 Abs. 3, § 30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs"⟩,
⟨"§ 50", "31", "00 Euro, wer die Bestimmungen der § 29 Abs. 3, § 30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs."⟩,
⟨"§ 50", "33", ", wer die Bestimmungen der § 29 Abs. 3, § 30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs. 3, §§ 41a,"⟩,
⟨"§ 50", "39", ", wer die Bestimmungen der § 29 Abs. 3, § 30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs. 3, §§ 41a,"⟩,
⟨"§ 50", "41", "29 Abs. 3, § 30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs. 3, §§ 41a, 42 und 51 übertritt; Ar"⟩,
⟨"§ 50", "41a", "30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs. 3, §§ 41a, 42 und 51 übertritt; Arbeiten entgegen den Auflag"⟩,
⟨"§ 50", "42", "30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs. 3, §§ 41a, 42 und 51 übertritt; Arbeiten entgegen den Auflag"⟩,
⟨"§ 50", "51", "30 Abs. 1, §§ 31, §§ 33, 39 Abs. 1 und Abs. 4, § 41 Abs. 3, §§ 41a, 42 und 51 übertritt; Arbeiten entgegen den Auflag"⟩,
⟨"§ 50", "18", "a, 42 und 51 übertritt; Arbeiten entgegen den Auflagen nach § 18 durchführt oder durchführen lässt; Vorh"⟩,
⟨"§ 50", "6", " nach § 18 durchführt oder durchführen lässt; Vorhaben nach § 6 lit. a und b unbefugt ausführt oder dur"⟩,
⟨"§ 50", "40", "he Anlagen oder Teile von solchen vor Ablauf der Frist nach § 40 Abs. 2 oder entgegen einer behördlichen"⟩,
⟨"§ 50", "40", "40 Abs. 2 oder entgegen einer behördlichen Untersagung nach § 40 Abs. 4 benützt oder benützen lässt; das"⟩,
⟨"§ 50", "34", "on strafbaren Niveauveränderungen sind die Bestimmungen der §§ 34 bis 36 sinngemäß anzuwenden; Vorhaben nach § 6"⟩,
⟨"§ 50", "35", "on strafbaren Niveauveränderungen sind die Bestimmungen der §§ 34 bis 36 sinngemäß anzuwenden; Vorhaben nach § 6"⟩,
⟨"§ 50", "36", "on strafbaren Niveauveränderungen sind die Bestimmungen der §§ 34 bis 36 sinngemäß anzuwenden; Vorhaben nach § 6"⟩,
⟨"§ 50", "6", "mungen der §§ 34 bis 36 sinngemäß anzuwenden; Vorhaben nach § 6 lit. b bis e ohne Baubewilligung ausfüh"⟩,
⟨"§ 50", "7", "Baubewilligung ausführt oder ausführen lässt; Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5 ausführt ode"⟩,
⟨"§ 50", "7", "g ausführt oder ausführen lässt; Vorhaben nach § 7 entgegen § 7 Abs. 3 oder 5 ausführt oder ausführen l"⟩,
⟨"§ 50", "7", ". 3 oder 5 ausführt oder ausführen lässt oder Vorhaben nach § 7 entgegen § 7 Abs. 4 oder 5 nicht mittei"⟩,
⟨"§ 50", "7", "sführt oder ausführen lässt oder Vorhaben nach § 7 entgegen § 7 Abs. 4 oder 5 nicht mitteilt; Gebäude o"⟩,
⟨"§ 50", "35", "he Baubewilligung oder abweichend von dieser benützt; gemäß § 35 Abs. 1 und 2 eingestellte Arbeiten fort"⟩,
⟨"§ 50", "38", "ach Z 6, 7 oder 8 bezieht; Baustelleneinrichtungen entgegen § 38 Abs. 1 letzter Satz nicht unverzüglich "⟩,
⟨"§ 50", "24", "ich nach Vollendung des Vorhabens entfernt; Belege entgegen § 24 Abs. 10 nicht aufbewahrt oder bei Auffo"⟩,
⟨"§ 50", "37", "er Behörde nicht vorlegt; einer Verfügung der Behörde gemäß § 37 Abs. 1 zur weiteren Ausführung des Vorh"⟩,
⟨"§ 52", "17", "rkshauptmannschaft zu. Der Bürgermeister hat Bescheide nach § 17 und § 22, mit denen die Baubewilligung "⟩,
⟨"§ 52", "22", "annschaft zu. Der Bürgermeister hat Bescheide nach § 17 und § 22, mit denen die Baubewilligung für die E"⟩,
⟨"§ 55a", "36", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "37", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "38", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "41", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "42", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "43", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "44", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "45", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "46", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"§ 55a", "47", "gemäß § 2 Abs. 5 WEG 2002 Berechtigte und Verpflichtete der §§ 36 bis 38 und 41 bis 47. Dies gilt nur insofern, als die Eigent"⟩,
⟨"Anl. 1", "4", "ehmigungsverfahren für bewilligungspflichtige Vorhaben nach § 4 lit. a, die am 1. April 1992 anhängig w"⟩,
⟨"Anl. 1", "48", "Strafverfahren nach § 48 Abs. 1 Z 1 lit. a und b sowie nach § 48 Abs. 1 Z 2 lit. a und c sind einzustell"⟩,
⟨"Anl. 1", "50", "Strafverfahren nach § 50 Abs. 1 lit. a K-BO 1996 sowie nach § 50 Abs. 1 lit. c Z 1 bis 3 K-BO 1996 sind "⟩,
⟨"Anl. 1", "8", "Dezember 2013 ist gegen Bescheide der Registrierungsstelle (§ 8 Abs. 4) und gegen Bescheide des Österre"⟩,
⟨"Anl. 1", "16", "ezember 2018, S 82. (1) Art. II dieses Gesetzes (betreffend § 16 Abs. 1 lit. d sowie § 24 lit. b und d K"⟩,
⟨"Anl. 1", "13", "ts durch Auflage zur allgemeinen Einsicht gemäß § 2 Abs. 4, § 13 Abs. 1 iVm. § 26 Abs. 1 sowie § 31b Abs"⟩,
⟨"Anl. 1", "6", "ationen auszustatten: bei einer Änderung des Gebäudes gemäß § 6 lit. b K-BO 1996; wenn keine Änderung d"⟩,
⟨"Anl. 1", "24", "996 sind nach den jeweils bisher geltenden Bestimmungen des § 24 K-BO 1996 weiterzuführen. (5) Art. IV Z"⟩,
⟨"Anl. 1", "7", "igt würden. (5) Mitteilungspflichtige Windkraftanlagen nach § 7 Abs. 1 lit. a Z 20 K-BO 1996 müssen auc"⟩]

/-- Der Baum ist sortiert. -/
theorem inForce_sorted : inForceTree.ok none none = true := by decide

/-- Er trägt genau die Zahlen der geltenden Schlüssel, aufsteigend. -/
theorem inForce_keys : inForceTree.toList = inForceKeys.map keyOf := by
  rw [← Tree.keys_eq]
  decide

/-- Die Zahlen unterscheiden die geltenden Schlüssel und die Ziele der Verweise. -/
theorem keys_distinct : (inForceKeys ++ references.map Ref.target).all (fun key => decide (nameOf (keyOf key) = key)) = true := by decide

/-- Die Verweise ohne geltendes Ziel, in der Reihenfolge ihres Auftretens. -/
def danglingRefs : List Ref := [⟨"§ 7", "7b", ", die einem überörtlichen Entwicklungsprogramm im Sinne von § 7b oder dem überörtlichen Entwicklungsprog"⟩]

/-- Der Suchweg findet genau diese Verweise nicht. -/
theorem dangling_refs : references.filter (fun r => !inForceTree.contains (keyOf r.target)) = danglingRefs := by
  decide

/-- Dieselben Verweise: ihre Ziele. -/
theorem dangling_targets : (references.filter fun r => !inForceTree.contains (keyOf r.target)).map Ref.target = ["7b"] := by
  rw [dangling_refs]
  rfl

/-- Dieselben Verweise: ihre Quellen. -/
theorem dangling_sources : (references.filter fun r => !inForceTree.contains (keyOf r.target)).map Ref.source = ["§ 7"] := by
  rw [dangling_refs]
  rfl

/-- Jeder innere Verweis nennt eine geltende Stelle oder ein Ziel aus der bewiesenen Liste ohne Ziel. -/
theorem everyReference : ∀ ref ∈ references, ref.target ∈ inForceKeys ∨ ref.target ∈ ["7b"] :=
  every_reference references _ inForceTree inForceKeys inForce_sorted inForce_keys keys_distinct dangling_targets

end AustrianLegalLean.Refs.KBO1996
