import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-brkons-bverggkonz2018-20261210 – nicht von Hand ändern.
Innere Verweise (206), geprüft gegen die 124 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.BVergGKonz2018

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23", "24", "25", "26", "27", "28", "29", "30", "31", "32", "33", "34", "35", "36", "37", "38", "39", "40", "41", "42", "43", "44", "45", "46", "47", "48", "49", "50", "51", "52", "53", "54", "55", "56", "56a", "57", "58", "59", "60", "61", "62", "63", "64", "65", "66", "67", "68", "69", "70", "71", "72", "73", "74", "75", "76", "77", "78", "79", "80", "81", "82", "83", "84", "85", "86", "87", "88", "89", "90", "91", "92", "93", "94", "95", "96", "97", "98", "99", "100", "101", "102", "103", "104", "105", "106", "107", "108", "109", "110", "111", "112", "113", "114", "115", "116", "117", "118", "119", "120", "121", "122", "123"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 (Tree.node Tree.leaf 3145728 Tree.leaf)) 4194304 (Tree.node (Tree.node Tree.leaf 5242880 Tree.leaf) 6291456 (Tree.node Tree.leaf 7340032 Tree.leaf))) 8388608 (Tree.node (Tree.node (Tree.node Tree.leaf 9437184 Tree.leaf) 10485760 (Tree.node Tree.leaf 11534336 Tree.leaf)) 12582912 (Tree.node (Tree.node Tree.leaf 13631488 Tree.leaf) 14680064 (Tree.node Tree.leaf 15728640 Tree.leaf)))) 16777216 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 17825792 Tree.leaf) 18874368 (Tree.node Tree.leaf 19922944 Tree.leaf)) 20971520 (Tree.node (Tree.node Tree.leaf 22020096 Tree.leaf) 23068672 (Tree.node Tree.leaf 24117248 Tree.leaf))) 25165824 (Tree.node (Tree.node (Tree.node Tree.leaf 26214400 Tree.leaf) 27262976 (Tree.node Tree.leaf 28311552 Tree.leaf)) 29360128 (Tree.node (Tree.node Tree.leaf 30408704 Tree.leaf) 31457280 (Tree.node Tree.leaf 32505856 Tree.leaf))))) 33554432 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 34603008 Tree.leaf) 35651584 (Tree.node Tree.leaf 36700160 Tree.leaf)) 37748736 (Tree.node (Tree.node Tree.leaf 38797312 Tree.leaf) 39845888 (Tree.node Tree.leaf 40894464 Tree.leaf))) 41943040 (Tree.node (Tree.node (Tree.node Tree.leaf 42991616 Tree.leaf) 44040192 (Tree.node Tree.leaf 45088768 Tree.leaf)) 46137344 (Tree.node (Tree.node Tree.leaf 47185920 Tree.leaf) 48234496 (Tree.node Tree.leaf 49283072 Tree.leaf)))) 50331648 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 51380224 Tree.leaf) 52428800 (Tree.node Tree.leaf 53477376 Tree.leaf)) 54525952 (Tree.node (Tree.node Tree.leaf 55574528 Tree.leaf) 56623104 (Tree.node Tree.leaf 57671680 Tree.leaf))) 58720256 (Tree.node (Tree.node (Tree.node Tree.leaf 58720257 Tree.leaf) 59768832 (Tree.node Tree.leaf 60817408 Tree.leaf)) 61865984 (Tree.node (Tree.node Tree.leaf 62914560 Tree.leaf) 63963136 Tree.leaf))))) 65011712 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 66060288 Tree.leaf) 67108864 (Tree.node Tree.leaf 68157440 Tree.leaf)) 69206016 (Tree.node (Tree.node Tree.leaf 70254592 Tree.leaf) 71303168 (Tree.node Tree.leaf 72351744 Tree.leaf))) 73400320 (Tree.node (Tree.node (Tree.node Tree.leaf 74448896 Tree.leaf) 75497472 (Tree.node Tree.leaf 76546048 Tree.leaf)) 77594624 (Tree.node (Tree.node Tree.leaf 78643200 Tree.leaf) 79691776 (Tree.node Tree.leaf 80740352 Tree.leaf)))) 81788928 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 82837504 Tree.leaf) 83886080 (Tree.node Tree.leaf 84934656 Tree.leaf)) 85983232 (Tree.node (Tree.node Tree.leaf 87031808 Tree.leaf) 88080384 (Tree.node Tree.leaf 89128960 Tree.leaf))) 90177536 (Tree.node (Tree.node (Tree.node Tree.leaf 91226112 Tree.leaf) 92274688 (Tree.node Tree.leaf 93323264 Tree.leaf)) 94371840 (Tree.node (Tree.node Tree.leaf 95420416 Tree.leaf) 96468992 Tree.leaf)))) 97517568 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 98566144 Tree.leaf) 99614720 (Tree.node Tree.leaf 100663296 Tree.leaf)) 101711872 (Tree.node (Tree.node Tree.leaf 102760448 Tree.leaf) 103809024 (Tree.node Tree.leaf 104857600 Tree.leaf))) 105906176 (Tree.node (Tree.node (Tree.node Tree.leaf 106954752 Tree.leaf) 108003328 (Tree.node Tree.leaf 109051904 Tree.leaf)) 110100480 (Tree.node (Tree.node Tree.leaf 111149056 Tree.leaf) 112197632 (Tree.node Tree.leaf 113246208 Tree.leaf)))) 114294784 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 115343360 Tree.leaf) 116391936 (Tree.node Tree.leaf 117440512 Tree.leaf)) 118489088 (Tree.node (Tree.node Tree.leaf 119537664 Tree.leaf) 120586240 (Tree.node Tree.leaf 121634816 Tree.leaf))) 122683392 (Tree.node (Tree.node (Tree.node Tree.leaf 123731968 Tree.leaf) 124780544 (Tree.node Tree.leaf 125829120 Tree.leaf)) 126877696 (Tree.node (Tree.node Tree.leaf 127926272 Tree.leaf) 128974848 Tree.leaf))))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 6", "5", "führung von Dienstleistungen, die keine Bauleistungen gemäß § 5 sind, betrauen, wobei die Gegenleistung"⟩,
⟨"§ 8", "108", "igen Änderung von Konzessionen während ihrer Laufzeit gemäß § 108. (2) Der Auftraggeber hat die für die A"⟩,
⟨"§ 8", "34", "all des Abs. 1 Z 14 vergebene Konzessionsverträge gemäß den §§ 34 und 35 bekanntzugeben. (____________ Anm. 1: A"⟩,
⟨"§ 8", "35", "all des Abs. 1 Z 14 vergebene Konzessionsverträge gemäß den §§ 34 und 35 bekanntzugeben. (____________ Anm. 1: A"⟩,
⟨"§ 12", "11", "om Auftraggeber geschätzten Wert, so ist für die Zwecke des § 11 der Wert der Konzession zum Zeitpunkt d"⟩,
⟨"§ 12", "11", "rreicht oder übersteigt der kumulierte Wert der Lose den in § 11 Abs. 1 genannten Schwellenwert, so gelt"⟩,
⟨"§ 12", "11", "rreicht oder übersteigt der kumulierte Wert der Lose den in § 11 Abs. 1 genannten Schwellenwert nicht, s"⟩,
⟨"§ 22", "4", "ng aufgrund des Schutzes von ausschließlichen Rechten gemäß § 4 Abs. 4 nur von einem bestimmten Unterne"⟩,
⟨"§ 25", "1", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "2", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "3", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "4", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "6", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "7", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "8", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "9", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "10", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "11", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "12", "tungskonzessionen gemäß Anhang IV gelten ausschließlich die §§ 1 bis 4, 6 bis 11, 12 Abs. 1, 2, 5 und 6, 14 Abs. 1 bis 4 und"⟩,
⟨"§ 25", "110", "6, 57, 70 bis 75, der 2. Teil, der 3. Teil mit Ausnahme des § 110, der 4. Teil sowie die Abs. 3 bis 7. (2"⟩,
⟨"§ 25", "1", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "2", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "3", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "4", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "6", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "7", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "11", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "12", "der Verordnung (EG) Nr. 1370/2007 gelten ausschließlich die §§ 1 bis 4, 6, 7, 11, 12 Abs. 1, 2 und 6, 14 Abs. 1 bis 4 und 9,"⟩,
⟨"§ 25", "1", "ns gemäß den genannten Bestimmungen sind ausschließlich die §§ 1, 2, 34, 35 und 37, der 2. Teil sowie die §§ 102 und 109 d"⟩,
⟨"§ 25", "2", "ns gemäß den genannten Bestimmungen sind ausschließlich die §§ 1, 2, 34, 35 und 37, der 2. Teil sowie die §§ 102 und 109 d"⟩,
⟨"§ 25", "34", "ns gemäß den genannten Bestimmungen sind ausschließlich die §§ 1, 2, 34, 35 und 37, der 2. Teil sowie die §§ 102 und 109 d"⟩,
⟨"§ 25", "35", "ns gemäß den genannten Bestimmungen sind ausschließlich die §§ 1, 2, 34, 35 und 37, der 2. Teil sowie die §§ 102 und 109 d"⟩,
⟨"§ 25", "37", "ns gemäß den genannten Bestimmungen sind ausschließlich die §§ 1, 2, 34, 35 und 37, der 2. Teil sowie die §§ 102 und 109 d"⟩,
⟨"§ 25", "22", "ndere Dienstleistungskonzessionen, sofern nicht eine der in § 22 Abs. 3 genannten Voraussetzungen erfüll"⟩,
⟨"§ 25", "22", " Dienstleistungskonzessionen, ausgenommen in den Fällen des § 22 Abs. 3 Z 2 und 3, und Dienstleistungsko"⟩,
⟨"§ 25", "22", "fahren mit einem Unternehmer insbesondere in den Fällen des § 22 Abs. 3 Z 2 und 3 zulässig. (7) Der Auft"⟩,
⟨"§ 26", "53", "twaigen Verpflichtung, auch die Konzessionsunterlagen gemäß § 53 auf der Kommunikationsplattform zur Ver"⟩,
⟨"§ 28", "15", "r Tätigkeit in Österreich sowie auf die Verpflichtung gemäß § 15 Abs. 1 ausdrücklich hinzuweisen. (3) De"⟩,
⟨"§ 32", "31", "kann der Auftraggeber eine freiwillige Bekanntmachung gemäß § 31 bekanntmachen und darin die Entscheidun"⟩,
⟨"§ 34", "31", "eröffentlichungen jeden vergebenen Konzessionsvertrag gemäß § 31 bekannt zu geben. Die Bekanntgabe ist d"⟩,
⟨"§ 42", "53", " zu verlängern, falls die Konzessionsunterlagen nicht gemäß § 53 Abs. 1 elektronisch zur Verfügung geste"⟩,
⟨"§ 43", "40", " wenn zusätzliche Auskünfte nicht innerhalb der Frist gemäß § 40 Abs. 1 erteilt worden sind, obwohl das "⟩,
⟨"§ 44", "19", "Weise nachgewiesen wurde, oder ein Interessenkonflikt gemäß § 19 nicht durch andere, weniger einschneide"⟩,
⟨"§ 44", "18", " an der Vorbereitung des Konzessionsvergabeverfahrens gemäß § 18 der faire und lautere Wettbewerb unter "⟩,
⟨"§ 44", "4", " verzichtet werden kann. (6) Der Sektorenauftraggeber gemäß § 4 Abs. 3 Z 2 oder 3 hat einen Unternehmer"⟩,
⟨"§ 44", "4", "gemäß Abs. 1 Z 2 bis 11 kann der Sektorenauftraggeber gemäß § 4 Abs. 3 Z 2 oder 3 einen Unternehmer jed"⟩,
⟨"§ 45", "15", "§ 45. (1) Unbeschadet des § 15 Abs. 1 muss die Eignung spätestens bei "⟩,
⟨"§ 45", "46", "nsichtlich der Zuverlässigkeit und Leistungsfähigkeit gemäß § 46 Abs. 1 Z 2 bis 4 spätestens zum Zeitpun"⟩,
⟨"§ 45", "46", "für die Vorlage oder Vervollständigung von Nachweisen gemäß § 46 Abs. 3 gesetzten Frist, spätestens zum "⟩,
⟨"§ 45", "46", "kt des Zugriffes des Auftraggebers auf eine Datenbank gemäß § 46 Abs. 5, oder spätestens zum Zeitpunkt d"⟩,
⟨"§ 47", "46", "achweise für das Vorliegen der einschlägigen Befugnis gemäß § 46 Abs. 1 Z 1 festzulegen. (2) Der Auftrag"⟩,
⟨"§ 48", "46", "ise für die Darlegung der beruflichen Zuverlässigkeit gemäß § 46 Abs. 1 Z 2 festzulegen, die belegen, da"⟩,
⟨"§ 48", "44", "ass in Bezug auf den Unternehmer kein Ausschlussgrund gemäß § 44 Abs. 1 vorliegt. (2) Der Auftraggeber h"⟩,
⟨"§ 49", "48", "hen Zuverlässigkeit des Unternehmers insbesondere die gemäß § 48 Abs. 1 verlangten Nachweise bzw. die vo"⟩,
⟨"§ 49", "48", " Nachweise bzw. die vorgelegte Eigenerklärung und die gemäß § 48 Abs. 2 eingeholten Auskünfte zugrunde z"⟩,
⟨"§ 49", "44", "räftige Gerichts- oder Verwaltungsentscheidung im Sinne des § 44 Abs. 1 Z 1 oder 6 lit. a vorliegt oder "⟩,
⟨"§ 49", "44", "Verfehlung oder vom Vorliegen eines Ausschlussgrundes gemäß § 44 Abs. 1 oder 2 nachweislich Kenntnis, so"⟩,
⟨"§ 49", "44", "svergabeverfahren auszuschließen bzw. kann nach Maßgabe des § 44 Abs. 6 ausgeschlossen werden, es sei de"⟩,
⟨"§ 49", "44", "ausgeschlossen werden, es sei denn, die Voraussetzungen des § 44 Abs. 3 bis 5 liegen vor oder der Untern"⟩,
⟨"§ 49", "44", " (2a) Liegt bei einem Unternehmer der Ausschlussgrund gemäß § 44 Abs. 1 Z 4 vor, ohne dass bereits eine "⟩,
⟨"§ 49", "44", "Anhaltspunkte für das Vorliegen des Ausschlussgrundes gemäß § 44 Abs. 1 Z 4 nicht für einen Ausschluss g"⟩,
⟨"§ 49", "44", "ndes gemäß § 44 Abs. 1 Z 4 nicht für einen Ausschluss gemäß § 44 Abs. 1 Z 5 berücksichtigt werden. (3) D"⟩,
⟨"§ 49", "44", " (5) Hat ein Unternehmer, bei dem ein Ausschlussgrund gemäß § 44 Abs. 1 oder 2 vorliegt, keine oder nur "⟩,
⟨"§ 49", "44", "et des Abs. 4 – bei Vorliegen eines Ausschlussgrundes gemäß § 44 Abs. 1 Z 1 höchstens für den Zeitraum v"⟩,
⟨"§ 49", "44", "rurteilung oder bei Vorliegen eines Ausschlussgrundes gemäß § 44 Abs. 1 Z 2 bis 5 und 7 bis 11 höchstens"⟩,
⟨"§ 54", "20", "ngen zum Schutz der Vertraulichkeit von Informationen gemäß § 20 Abs. 1 vorgeschrieben werden oder sowei"⟩,
⟨"§ 55", "15", "r Tätigkeit in Österreich sowie auf die Verpflichtung gemäß § 15 Abs. 1, die als erforderlich erachteten"⟩,
⟨"§ 55", "46", "Abs. 1, die als erforderlich erachteten Nachweise gemäß den §§ 46 bis 48 und 50, soweit sie nicht bereits in der Bekann"⟩,
⟨"§ 55", "47", "Abs. 1, die als erforderlich erachteten Nachweise gemäß den §§ 46 bis 48 und 50, soweit sie nicht bereits in der Bekann"⟩,
⟨"§ 55", "48", "Abs. 1, die als erforderlich erachteten Nachweise gemäß den §§ 46 bis 48 und 50, soweit sie nicht bereits in der Bekann"⟩,
⟨"§ 55", "50", "Abs. 1, die als erforderlich erachteten Nachweise gemäß den §§ 46 bis 48 und 50, soweit sie nicht bereits in der Bekann"⟩,
⟨"§ 57", "46", "ternehmer kann seine erforderliche Eignung nach Maßgabe des § 46 nachweisen. (4) Der Auftraggeber kann d"⟩,
⟨"§ 61", "58", "uftraggeber hat erforderlichenfalls eine Berichtigung gemäß § 58 durchzuführen. (6) Erfolgt ausnahmsweis"⟩,
⟨"§ 61", "59", "g gemäß § 58 durchzuführen. (6) Erfolgt ausnahmsweise gemäß § 59 Abs. 4 die Ausschreibung eines bestimmt"⟩,
⟨"§ 63", "15", "assen. (3) Hat ein Bewerber oder Bieter ein Verfahren gemäß § 15 Abs. 1 vor Ablauf der Angebotsfrist ein"⟩,
⟨"§ 67", "14", "g in Betracht kommen, ist im Einzelnen zu prüfen: ob den in § 14 Abs. 1 angeführten Grundsätzen entsproc"⟩,
⟨"§ 67", "46", "angeführten Grundsätzen entsprochen wurde; nach Maßgabe der §§ 46 bis 51 die Eignung des Bieters bzw. – bei der "⟩,
⟨"§ 67", "47", "angeführten Grundsätzen entsprochen wurde; nach Maßgabe der §§ 46 bis 51 die Eignung des Bieters bzw. – bei der "⟩,
⟨"§ 67", "48", "angeführten Grundsätzen entsprochen wurde; nach Maßgabe der §§ 46 bis 51 die Eignung des Bieters bzw. – bei der "⟩,
⟨"§ 67", "49", "angeführten Grundsätzen entsprochen wurde; nach Maßgabe der §§ 46 bis 51 die Eignung des Bieters bzw. – bei der "⟩,
⟨"§ 67", "50", "angeführten Grundsätzen entsprochen wurde; nach Maßgabe der §§ 46 bis 51 die Eignung des Bieters bzw. – bei der "⟩,
⟨"§ 67", "51", "angeführten Grundsätzen entsprochen wurde; nach Maßgabe der §§ 46 bis 51 die Eignung des Bieters bzw. – bei der "⟩,
⟨"§ 67", "55", "nn der Auftraggeber ausnahmsweise die Reihenfolge der gemäß § 55 Z 6 festgelegten Zuschlagskriterien änd"⟩,
⟨"§ 67", "42", "errichten und veröffentlicht unter Einhaltung der Frist des § 42 Abs. 1 eine neue Bekanntmachung."⟩,
⟨"§ 68", "14", "s veranlasste weitere Vorgangsweise darf die Grundsätze des § 14 Abs. 1 nicht verletzen. (3) Ergeben sic"⟩,
⟨"§ 68", "56", "zuscheiden, wenn die Prüfung ergibt, dass der Bieter die in § 56 genannten Bestimmungen nicht berücksich"⟩,
⟨"§ 69", "63", "punkt der Zuschlagsentscheidung bzw. des Ablaufes der gemäß § 63 Abs. 3 gesetzten Nachfrist keine für di"⟩,
⟨"§ 72", "22", " Bieter erteilt werden soll, oder eine Bekanntmachung gemäß § 22 Abs. 3 Z 1 oder 4 unterbleiben konnte."⟩,
⟨"§ 78", "100", "ren gemäß den Z 3 und 4 zur Verhängung von Sanktionen gemäß § 100 Abs. 9. (4) Nach Widerruf eines Konzess"⟩,
⟨"§ 78", "101", "ahren gemäß Z 1 zur Unwirksamerklärung des Widerrufes gemäß § 101. (5) Bis zur Zuschlagserteilung bzw. bi"⟩,
⟨"§ 79", "87", "lig oder aussichtslos ist. Der Antrag kann ab Beginn der in § 87 bzw. in § 98 Abs. 2 festgelegten Frist "⟩,
⟨"§ 79", "98", "ichtslos ist. Der Antrag kann ab Beginn der in § 87 bzw. in § 98 Abs. 2 festgelegten Frist für die Gelte"⟩,
⟨"§ 79", "88", "ahren erforderlichen Unterlagen diesem zugestellt sind. (3) § 88 Abs. 3 und 4 bzw. § 98 Abs. 3 sind sinn"⟩,
⟨"§ 79", "98", "terlagen diesem zugestellt sind. (3) § 88 Abs. 3 und 4 bzw. § 98 Abs. 3 sind sinngemäß auf den Antrag au"⟩,
⟨"§ 79", "88", "s bewilligt, erstreckt sich die Verfahrenshilfe im Fall des § 88 Abs. 3 bzw. des § 97 Abs. 4 auch auf da"⟩,
⟨"§ 79", "97", "t sich die Verfahrenshilfe im Fall des § 88 Abs. 3 bzw. des § 97 Abs. 4 auch auf das Feststellungsverfah"⟩,
⟨"§ 80", "86", " und fehlen dem Antragsteller die Voraussetzungen gemäß den §§ 86 Abs. 1, 94 Abs. 1 oder 97 Abs. 1 im Hin"⟩,
⟨"§ 80", "88", "4 Abs. 1 oder 97 Abs. 1 im Hinblick auf seine Angaben gemäß § 88 Abs. 1 Z 1, § 94 Abs. 2 Z 1 bzw. § 98 A"⟩,
⟨"§ 80", "94", "Abs. 1 im Hinblick auf seine Angaben gemäß § 88 Abs. 1 Z 1, § 94 Abs. 2 Z 1 bzw. § 98 Abs. 1 Z 1 nicht o"⟩,
⟨"§ 80", "98", "f seine Angaben gemäß § 88 Abs. 1 Z 1, § 94 Abs. 2 Z 1 bzw. § 98 Abs. 1 Z 1 nicht offensichtlich, hat da"⟩,
⟨"§ 80", "88", "ung über alle aufgrund der Angaben des Antragstellers gemäß § 88 Abs. 1 Z 1, § 94 Abs. 2 Z 1 bzw. § 98 A"⟩,
⟨"§ 80", "94", "grund der Angaben des Antragstellers gemäß § 88 Abs. 1 Z 1, § 94 Abs. 2 Z 1 bzw. § 98 Abs. 1 Z 1 in Betr"⟩,
⟨"§ 80", "98", " Antragstellers gemäß § 88 Abs. 1 Z 1, § 94 Abs. 2 Z 1 bzw. § 98 Abs. 1 Z 1 in Betracht kommenden Konzes"⟩,
⟨"§ 84", "86", "§ 84. (1) Für Anträge gemäß den §§ 86 Abs. 1, 94 Abs. 1 und 97 Abs. 1 und 2 h"⟩,
⟨"§ 84", "94", "ühr zu entrichten. (2) Die Pauschalgebühr für Anträge gemäß § 94 Abs. 1 beträgt 100 Euro. (3) Die Pausch"⟩,
⟨"§ 84", "86", " beträgt 100 Euro. (3) Die Pauschalgebühr für Anträge gemäß § 86 Abs. 1 sowie § 97 Abs. 1 und 2 wird dur"⟩,
⟨"§ 84", "97", " (3) Die Pauschalgebühr für Anträge gemäß § 86 Abs. 1 sowie § 97 Abs. 1 und 2 wird durch Gebührenkategor"⟩,
⟨"§ 84", "11", " 500 000 | 1 500 000 | 2 000 ; 3 | 1 500 000 | Betrag gemäß § 11 Abs. 1*) | 5 500 ; 4 | Betrag gemäß § 1"⟩,
⟨"§ 84", "11", "000 | Betrag gemäß § 11 Abs. 1*) | 5 500 ; 4 | Betrag gemäß § 11 Abs. 1*) | 15 000 000 | 15 000 ; 5 | 15"⟩,
⟨"§ 84", "86", "lben Konzessionsvergabeverfahren bereits einen Antrag gemäß § 86 Abs. 1 oder gemäß § 97 Abs. 1 oder 2 ei"⟩,
⟨"§ 84", "97", "verfahren bereits einen Antrag gemäß § 86 Abs. 1 oder gemäß § 97 Abs. 1 oder 2 eingebracht hat; um 50% w"⟩,
⟨"§ 84", "86", "1 oder 2 eingebracht hat; um 50% wenn sich der Antrag gemäß § 86 Abs. 1 gegen eine der folgenden gesonde"⟩,
⟨"§ 84", "86", "sschreibung; um 80% ab dem jeweils zweiten Antrag gemäß den §§ 86 Abs. 1 oder 97 Abs. 1 und 2, wenn sich "⟩,
⟨"§ 84", "97", " Los zu vergebühren ist; um 80% ab dem zweiten Antrag gemäß § 97 Abs. 1, wenn in einer Beschwerde mehrer"⟩,
⟨"§ 84", "97", "gemäß § 97 Abs. 1, wenn in einer Beschwerde mehrere Anträge § 97 Abs. 1 betreffend dasselbe Konzessionsv"⟩,
⟨"§ 84", "86", "3 in Verbindung mit Abs. 5 zu entrichten. Für Anträge gemäß § 86 Abs. 1 sowie § 97 Abs. 1 und 2, die ein"⟩,
⟨"§ 84", "97", "t Abs. 5 zu entrichten. Für Anträge gemäß § 86 Abs. 1 sowie § 97 Abs. 1 und 2, die eine Behauptung gemäß"⟩,
⟨"§ 84", "80", "6 Abs. 1 sowie § 97 Abs. 1 und 2, die eine Behauptung gemäß § 80 Abs. 2 enthalten, und für allfällige An"⟩,
⟨"§ 84", "80", "nthalten, und für allfällige Anträge, die infolge von gemäß § 80 Abs. 2 bis 5 erlangten Informationen in"⟩,
⟨"§ 85", "84", "siegende Antragsteller hat Anspruch auf Ersatz seiner gemäß § 84 entrichteten Gebühren durch den Auftrag"⟩,
⟨"§ 85", "84", "r Antragsteller hat ferner Anspruch auf Ersatz seiner gemäß § 84 entrichteten Gebühren, wenn er während "⟩,
⟨"§ 86", "87", "Zuschlagsentscheidung liegende Zeitspanne kürzer als die in § 87 vorgesehene Frist, ist ein Bieter berec"⟩,
⟨"§ 88", "86", "§ 88. (1) Ein Antrag gemäß § 86 Abs. 1 hat jedenfalls zu enthalten: die"⟩,
⟨"§ 88", "97", " Bundesverwaltungsgericht als Antrag auf Feststellung gemäß § 97 Abs. 1 zu behandeln, wenn der Antragste"⟩,
⟨"§ 88", "98", "iderruf nicht wissen konnte und der Antrag innerhalb der in § 98 Abs. 2 genannten Frist eingebracht wurd"⟩,
⟨"§ 88", "97", "etzten Frist näher zu bezeichnen, welche Feststellung gemäß § 97 Abs. 1 er beantragt. Wird bis zum Ablau"⟩,
⟨"§ 88", "97", ". Wird bis zum Ablauf dieser Frist keine Feststellung gemäß § 97 Abs. 1 beantragt, ist der Antrag zurück"⟩,
⟨"§ 88", "87", "ekontrollbehörde, ist der Antrag auch dann innerhalb der in § 87 genannten Fristen gestellt, wenn er bei"⟩,
⟨"§ 88", "87", "ekontrollbehörde, ist der Antrag auch dann innerhalb der in § 87 genannten Fristen gestellt, wenn er bei"⟩,
⟨"§ 88", "80", ". (5) Bei Vorlage einer Aufstellung des Auftraggebers gemäß § 80 Abs. 3 hat der Antragsteller binnen zeh"⟩,
⟨"§ 89", "88", "everfahrens entsprechend den Angaben im Nachprüfungsantrag (§ 88 Abs. 1 Z 1 und 2), die Bezeichnung der "⟩,
⟨"§ 89", "88", "ntscheidung entsprechend den Angaben im Nachprüfungsantrag (§ 88 Abs. 1 Z 1) und den Hinweis auf die Prä"⟩,
⟨"§ 89", "90", "Abs. 1 Z 1) und den Hinweis auf die Präklusionsfolgen gemäß § 90 Abs. 3. (3) Der im Nachprüfungsantrag b"⟩,
⟨"§ 89", "80", "andlung zu verständigen. (7) Im Fall einer Behauptung gemäß § 80 Abs. 2 ist die Bekanntmachung nach allf"⟩,
⟨"§ 89", "88", "e Bekanntmachung nach allfälliger Beschwerdeergänzung gemäß § 88 Abs. 5 zu aktualisieren."⟩,
⟨"§ 90", "89", " zehn Tagen ab Bekanntmachung der Verfahrenseinleitung nach § 89 Abs. 1 oder der Aktualisierung der Beka"⟩,
⟨"§ 90", "89", " 89 Abs. 1 oder der Aktualisierung der Bekanntmachung gemäß § 89 Abs. 7 erheben. Sofern eine mündliche V"⟩,
⟨"§ 92", "80", "eiden. Im Fall einer Aufforderung an den Auftraggeber gemäß § 80 Abs. 3 verlängert sich die Frist um zwe"⟩,
⟨"§ 94", "86", "rag eines Unternehmers, dem die Antragsvoraussetzungen nach § 86 Abs. 1 nicht offensichtlich fehlen, dur"⟩,
⟨"§ 94", "86", " des maßgeblichen Sachverhaltes sowie des Vorliegens der in § 86 Abs. 1 genannten Voraussetzungen, die g"⟩,
⟨"§ 94", "87", "tweiligen Verfügung nur zulässig, wenn er vor Ablauf der in § 87 genannten Fristen für die Geltendmachun"⟩,
⟨"§ 94", "87", "itig gestellt, in weiterer Folge aber bis zum Ablauf der in § 87 genannten Fristen kein Nachprüfungsantr"⟩,
⟨"§ 94", "87", "nstweilige Verfügung tritt in diesem Fall mit Ablauf der in § 87 genannten Fristen bzw. mit dem Zeitpunk"⟩,
⟨"§ 94", "80", " nicht öffnen. (7) Enthält der Antrag eine Behauptung gemäß § 80 Abs. 3, erstrecken sich die Wirkungen g"⟩,
⟨"§ 94", "94", "s. 6 auf alle aufgrund der Angaben des Antragstellers gemäß § 94 Abs. 2 Z 1 in Betracht kommenden Konzes"⟩,
⟨"§ 94", "95", "gen Verfügung auf die Rechtsfolgen der Antragstellung gemäß § 95 Abs. 2 hinzuweisen."⟩,
⟨"§ 95", "80", " zu verfügen. Hat der Auftraggeber trotz Aufforderung gemäß § 80 Abs. 3 keine Aufstellung und auch keine"⟩,
⟨"§ 96", "80", "eiden. Im Fall einer Aufforderung an den Auftraggeber gemäß § 80 Abs. 3 verlängert sich die Frist um 14 "⟩,
⟨"§ 96", "80", ". (3) Bei Vorlage einer Aufstellung des Auftraggebers gemäß § 80 Abs. 3 hat der Antragsteller binnen zeh"⟩,
⟨"§ 98", "97", "§ 98. (1) Ein Antrag gemäß § 97 Abs. 1, 2 oder 4 hat jedenfalls zu enth"⟩,
⟨"§ 98", "97", "der Antrag rechtzeitig eingebracht wurde. (2) Anträge gemäß § 97 Abs. 1 sind binnen sechs Monaten ab dem"⟩,
⟨"§ 98", "97", "de eingebracht wurde. (4) Ein Antrag auf Feststellung gemäß § 97 Abs. 1 ist unzulässig, sofern der behau"⟩,
⟨"§ 98", "80", ". (5) Bei Vorlage einer Aufstellung des Auftraggebers gemäß § 80 Abs. 3 hat der Antragsteller binnen zeh"⟩,
⟨"§ 99", "78", "§ 99. (1) Parteien eines Feststellungsverfahrens nach § 78 Abs. 3 und 4 sind der Antragsteller, de"⟩,
⟨"§ 99", "78", "hlagsempfänger. Parteien eines Feststellungsverfahrens nach § 78 Abs. 5 sind der Antragsteller, der Auft"⟩,
⟨"§ 99", "97", "ebenen Bieter. (2) Über einen Antrag auf Feststellung gemäß § 97 Abs. 1 und 2 ist unverzüglich, längsten"⟩,
⟨"§ 99", "80", "eiden. Im Fall einer Aufforderung an den Auftraggeber gemäß § 80 Abs. 3 verlängert sich die Frist um 14 "⟩,
⟨"§ 100", "78", "1) Das Bundesverwaltungsgericht hat eine Feststellung gemäß § 78 Abs. 3 Z 1 und Abs. 4 Z 1 nur dann zu t"⟩,
⟨"§ 100", "78", "bereich den Vertrag im Anschluss an eine Feststellung gemäß § 78 Abs. 3 Z 3 und 4 für absolut nichtig zu"⟩,
⟨"§ 100", "78", "bereich den Vertrag im Anschluss an eine Feststellung gemäß § 78 Abs. 3 Z 3 und 4 für absolut nichtig zu"⟩,
⟨"§ 100", "78", "altungsgericht kann im Anschluss an eine Feststellung gemäß § 78 Abs. 3 Z 3 und 4 aussprechen, dass der "⟩,
⟨"§ 100", "97", "egt. (7) Die Abs. 2 bis 6 gelten nur, wenn der Antrag gemäß § 97 Abs. 1 Z 2 oder 3 binnen sechs Monaten "⟩,
⟨"§ 100", "97", "ten Satz gelten die Abs. 2 bis 6 nur, wenn ein Antrag gemäß § 97 Abs. 1 Z 2 oder 3 – sofern es sich beim"⟩,
⟨"§ 100", "73", "g der Übermittlung bzw. Bereitstellung der Mitteilung gemäß § 73 Abs. 2 bzw. ein Antrag gemäß § 97 Abs. "⟩,
⟨"§ 100", "97", "lung der Mitteilung gemäß § 73 Abs. 2 bzw. ein Antrag gemäß § 97 Abs. 1 Z 2 – sofern es sich beim Antrag"⟩,
⟨"§ 100", "34", "rfügbarkeit einer Bekanntgabe im Oberschwellenbereich gemäß § 34 Abs. 1 oder 2 und § 35 Abs. 1 oder 2 bz"⟩,
⟨"§ 100", "35", "ntgabe im Oberschwellenbereich gemäß § 34 Abs. 1 oder 2 und § 35 Abs. 1 oder 2 bzw. im Unterschwellenber"⟩,
⟨"§ 100", "37", " und § 35 Abs. 1 oder 2 bzw. im Unterschwellenbereich gemäß § 37 Abs. 1 oder 2 bzw. eingebracht wurde. ("⟩,
⟨"§ 100", "97", ") Die Abs. 2 bis 7 gelten nicht im Fall eines Antrags gemäß § 97 Abs. 1 Z 2, sofern der Auftraggeber in "⟩,
⟨"§ 100", "32", "chend begründete Entscheidung im Oberschwellenbereich gemäß § 32 und § 33 Abs. 4 bzw. im Unterschwellenb"⟩,
⟨"§ 100", "33", "ründete Entscheidung im Oberschwellenbereich gemäß § 32 und § 33 Abs. 4 bzw. im Unterschwellenbereich ge"⟩,
⟨"§ 100", "36", "äß § 32 und § 33 Abs. 4 bzw. im Unterschwellenbereich gemäß § 36 Abs. 3 bekannt gemacht hat und der Zusc"⟩,
⟨"§ 100", "97", "ss. Dasselbe gilt für jene Fälle, in denen der Antrag gemäß § 97 Abs. 1 Z 2 bis 4 nach den in Abs. 7 gen"⟩,
⟨"§ 101", "78", "waltungsgericht hat im Anschluss an eine Feststellung gemäß § 78 Abs. 4 Z 1 den Widerruf für unwirksam z"⟩,
⟨"§ 104", "103", "n zu Bekanntmachungen bzw. zu statistischen Berichten gemäß § 103 auf Aufforderung unverzüglich zu vervol"⟩,
⟨"§ 105", "102", "§ 105. Soweit dieses Bundesgesetz, mit Ausnahme des § 102, Mitteilungs- oder Berichtspflichten an"⟩,
⟨"§ 108", "11", "en: Änderungen des Wertes der Konzession, sofern sie den in § 11 Abs. 1 genannten Schwellenwert und 10% "⟩,
⟨"§ 108", "34", "ines Konzessionsvertrages gemäß Abs. 3 Z 5 oder 6 gemäß den §§ 34 und 35 bekanntzugeben. (5) Enthält der Konzess"⟩,
⟨"§ 108", "35", "ines Konzessionsvertrages gemäß Abs. 3 Z 5 oder 6 gemäß den §§ 34 und 35 bekanntzugeben. (5) Enthält der Konzess"⟩,
⟨"§ 109", "44", "der Konzessionär zum Zeitpunkt der Zuschlagserteilung gemäß § 44 Abs. 1 Z 1 vom Konzessionsverfahren aus"⟩,
⟨"§ 113", "112", "§ 113. Der gemäß § 112 Ersatz leistende Auftraggeber kann gege"⟩,
⟨"§ 114", "108", "Durchführung eines neuen Konzessionsvergabeverfahrens gemäß § 108 Abs. 1 wesentlich geändert wurde oder a"⟩,
⟨"§ 116", "112", "§ 116. (1) Zur Entscheidung über Ansprüche gemäß den §§ 112 bis 114 ist ohne Rücksicht auf den Streitwert i"⟩,
⟨"§ 116", "113", "§ 116. (1) Zur Entscheidung über Ansprüche gemäß den §§ 112 bis 114 ist ohne Rücksicht auf den Streitwert i"⟩,
⟨"§ 116", "114", "§ 116. (1) Zur Entscheidung über Ansprüche gemäß den §§ 112 bis 114 ist ohne Rücksicht auf den Streitwert i"⟩,
⟨"§ 116", "112", "gemessener Weise fortgeführt hat. Dies gilt auch für die in § 112 Abs. 3 genannten Ansprüche. Unbeschadet"⟩,
⟨"§ 116", "97", "war zu einer Einleitung eines Feststellungsverfahrens gemäß § 97 Abs. 1 nicht berechtigt. Unbeschadet de"⟩,
⟨"§ 117", "8", "-Stellungs-, Mitteilungs- oder Auskunftspflichten gemäß den §§ 8 Abs. 2, 28, 29, 31, 33 bis 37, 53, 103 "⟩,
⟨"§ 117", "102", "telle oder betroffener Unternehmer der Vorlagepflicht gemäß § 102 nicht nachkommt, begeht eine Verwaltung"⟩,
⟨"§ 117", "109", "mt, begeht eine Verwaltungsübertretung und ist im Falle des § 109 Z 1 mit einer Geldstrafe bis zu 50 000 "⟩,
⟨"§ 117", "109", " 1 mit einer Geldstrafe bis zu 50 000 Euro und im Falle des § 109 Z 2 mit einer Geldstrafe bis zu 30% des"⟩,
⟨"§ 121", "102", "enheiten nicht Landessache ist, ist mit der Vollziehung des § 102 Abs. 2 vierter Satz der Bundeskanzler u"⟩,
⟨"§ 121", "102", " der Bundeskanzler und die Bundesministerin für Justiz, des § 102 Abs. 2 erster bis dritter Satz die Bund"⟩,
⟨"§ 121", "26", "rin für europäische und internationale Angelegenheiten, des § 26 Abs. 7 die Bundesministerin für Justiz "⟩,
⟨"§ 121", "30", "terin für Justiz im Einvernehmen mit dem Bundeskanzler, des § 30 Abs. 2 erster bis dritter Satz der Bund"⟩,
⟨"§ 121", "11", " § 30 Abs. 2 erster bis dritter Satz der Bundeskanzler, der §§ 11 Abs. 3, 33 Abs. 1, 103 Abs. 1 und 3, 10"⟩,
⟨"§ 121", "30", "05, 116 und 121 Abs. 3 die Bundesministerin für Justiz, des § 30 Abs. 1 und Abs. 2 letzter Satz die Bund"⟩,
⟨"§ 121", "84", "kmale für die Veröffentlichung zu beachten sind. (3) Die in § 84 Abs. 2 und 3 genannten Pauschalgebühren"⟩,
⟨"Anl. 1", "4", "ng der Allgemeinheit durch einen Sektorenauftraggeber gemäß § 4 Abs. 3 Z 2 oder 3 gilt nicht als Tätigk"⟩,
⟨"Anl. 1", "4", "ng der Allgemeinheit durch einen Sektorenauftraggeber gemäß § 4 Abs. 3 Z 2 oder 3 gilt nicht als Tätigk"⟩,
⟨"Anl. 5", "12", "tigen Elemente die für den Wert der Konzession im Sinne des § 12 Abs. 4 relevant sind. Angaben darüber, "⟩,
⟨"Anl. 6", "60", "e Personen vorgesehen ist, aber von der Verpflichtung gemäß § 60 Abs. 1 abgesehen wird bzw. wurde Bei ei"⟩,
⟨"Anl. 6", "36", "rdformular verwendet werden: bei einer Bekanntmachung gemäß § 36 das Standardformular E3 gemäß Tabelle 2"⟩,
⟨"Anl. 6", "37", "rungsverordnung (EU) 2019/1780; bei einer Bekanntgabe gemäß § 37 das Standardformular E4 gemäß Tabelle 2"⟩,
⟨"Anl. 6", "35", "T-161 Bekanntmachung – Wert“. Bei Kerndaten, die aus den in §§ 35 Abs. 3 bzw. § 37 Abs. 3 angeführten Grü"⟩,
⟨"Anl. 6", "37", "ng – Wert“. Bei Kerndaten, die aus den in §§ 35 Abs. 3 bzw. § 37 Abs. 3 angeführten Gründen zunächst nic"⟩]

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

end AustrianLegalLean.Refs.BVergGKonz2018
