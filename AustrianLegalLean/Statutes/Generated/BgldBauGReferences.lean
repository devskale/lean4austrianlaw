import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-lrkons-bgldbaug-20261210 – nicht von Hand ändern.
Innere Verweise (43), geprüft gegen die 43 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.BgldBauG

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "3a", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15", "16", "17", "18", "18a", "18b", "18c", "18d", "19", "20", "21", "22", "23", "23a", "24", "24a", "25", "26", "27", "28", "29", "30", "31", "32", "33", "34", "35", "36"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 Tree.leaf) 3145728 (Tree.node (Tree.node Tree.leaf 3145729 Tree.leaf) 4194304 Tree.leaf)) 5242880 (Tree.node (Tree.node (Tree.node Tree.leaf 6291456 Tree.leaf) 7340032 Tree.leaf) 8388608 (Tree.node Tree.leaf 9437184 Tree.leaf))) 10485760 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 11534336 Tree.leaf) 12582912 Tree.leaf) 13631488 (Tree.node (Tree.node Tree.leaf 14680064 Tree.leaf) 15728640 Tree.leaf)) 16777216 (Tree.node (Tree.node (Tree.node Tree.leaf 17825792 Tree.leaf) 18874368 Tree.leaf) 18874369 (Tree.node Tree.leaf 18874370 Tree.leaf)))) 18874371 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 18874372 Tree.leaf) 19922944 Tree.leaf) 20971520 (Tree.node (Tree.node Tree.leaf 22020096 Tree.leaf) 23068672 Tree.leaf)) 24117248 (Tree.node (Tree.node (Tree.node Tree.leaf 24117249 Tree.leaf) 25165824 Tree.leaf) 25165825 (Tree.node Tree.leaf 26214400 Tree.leaf))) 27262976 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 28311552 Tree.leaf) 29360128 Tree.leaf) 30408704 (Tree.node (Tree.node Tree.leaf 31457280 Tree.leaf) 32505856 Tree.leaf)) 33554432 (Tree.node (Tree.node (Tree.node Tree.leaf 34603008 Tree.leaf) 35651584 Tree.leaf) 36700160 (Tree.node Tree.leaf 37748736 Tree.leaf)))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 2", "16", "undeigentümer des Baugrundstückes dann ist für Anträge nach §§ 16 und 17 die Zustimmung des Grundeigentümers erf"⟩,
⟨"§ 2", "17", "undeigentümer des Baugrundstückes dann ist für Anträge nach §§ 16 und 17 die Zustimmung des Grundeigentümers erf"⟩,
⟨"§ 2", "3", "ist. (8) Unter Beeinträchtigungen der Nachbarn im Sinne des § 3 Z 5 sind Einwirkungen durch Lärm, Geruc"⟩,
⟨"§ 3a", "13", "hutz stehenden Bauten sowie von Kellergebäuden im Sinne des § 13 Abs. 2 zweiter und dritter Satz sowie §"⟩,
⟨"§ 4", "3", "(1) Die Landesregierung hat nach Maßgabe der im § 3 Z 3 bis 6 festgelegten Kriterien die nä"⟩,
⟨"§ 10", "9", "en fertiggestellt sind. Das Recht, die Kostenbeiträge gemäß § 9 vorzuschreiben, verjährt binnen fünf Ja"⟩,
⟨"§ 15", "16", "en von Bauvorhaben unterschieden: geringfügige Bauvorhaben (§ 16), bewilligungspflichtige Bauvorhaben (§"⟩,
⟨"§ 15", "17", "ige Bauvorhaben (§ 16), bewilligungspflichtige Bauvorhaben (§ 17)."⟩,
⟨"§ 16", "3", "nstige Bauvorhaben, bei welchen baupolizeiliche Interessen (§ 3) nicht wesentlich beeinträchtigt werden"⟩,
⟨"§ 16", "21", "ren ist. Diese Feststellung hat auf Verlangen einer Partei (§ 21) in Bescheidform zu ergehen. Dieses Ver"⟩,
⟨"§ 16", "21", " Erlassung eines Feststellungsbescheides kann vom Nachbarn (§ 21 Abs. 1 Z 3) dann nicht mehr gestellt we"⟩,
⟨"§ 17", "16", "wendungszweckänderungen, sofern sie nicht geringfügig sind (§ 16), ist vor Baubeginn bei der Baubehörde "⟩,
⟨"§ 17", "21", "e von den Fronten des Baues weniger als 15 m entfernt sind (§ 21 Abs. 1 Z 3), und die für die baupolizei"⟩,
⟨"§ 17", "3", "auch, daß durch das Bauvorhaben baupolizeiliche Interessen (§ 3) nicht verletzt werden. (3a) Die Bauwer"⟩,
⟨"§ 17", "17", "rberin oder der Bauwerber kann den Einreichunterlagen gemäß § 17 Abs. 2 die allgemeine Bestätigung einer"⟩,
⟨"§ 17", "21", "es Gesetz eingeräumten öffentlichrechtlichen Nachbarrechte (§ 21 Abs. 4) gewahrt werden und das Bauvorha"⟩,
⟨"§ 17", "3", "echte (§ 21 Abs. 4) gewahrt werden und das Bauvorhaben nach § 3 zulässig ist. Die Baubehörde ist berech"⟩,
⟨"§ 17", "3", ", die nach Art bzw. Verwendungszweck des Bauvorhabens gemäß § 3 maßgeblichen baupolizeilichen Interesse"⟩,
⟨"§ 18", "21", "e von den Fronten des Baues weniger als 15 m entfernt sind (§ 21 Abs. 1 Z 3) oder liegen sonstige Gründe"⟩,
⟨"§ 18", "21", "handlung vorzunehmen. Zur Bauverhandlung sind die Parteien (§ 21) sowie die zur baupolizeilichen Beurtei"⟩,
⟨"§ 18", "21", "e von den Fronten des Baues weniger als 15 m entfernt sind (§ 21 Abs. 1 Z 3), zu erstrecken hat. (5) Erg"⟩,
⟨"§ 18", "3", "en. (7) Ergibt die Prüfung des Bauvorhabens, dass die gemäß § 3 maßgeblichen baupolizeilichen Interesse"⟩,
⟨"§ 18a", "21", " Bedacht zu nehmen. Zusätzlich zu den Parteien im Sinne des § 21 Abs. 1 kommt den potentiell betroffenen"⟩,
⟨"§ 18a", "18a", " die Umweltorganisation im anderen Staat am Verfahren gemäß § 18a beteiligen könnte, wenn dieses Vorhaben"⟩,
⟨"§ 18a", "21", ". Sofern den Parteien gemäß Z 3 nicht bereits auf Grund des § 21 Abs. 1 Parteistellung zukommt, können s"⟩,
⟨"§ 18b", "17", "eitsbestätigung nach Abs. 2, das Bewilligungsverfahren nach § 17. (2) Die Behörde hat innerhalb von 45 T"⟩,
⟨"§ 18b", "17", "ler entweder mitzuteilen, dass das Ansuchen im Hinblick auf § 17 vollständig ist, oder ihm nach § 13 Abs"⟩,
⟨"§ 18b", "17", "ngsauftrages mitzuteilen, dass das Ansuchen im Hinblick auf § 17 vollständig ist. Mit Zustellung der Mit"⟩,
⟨"§ 18b", "18c", "ikanlagen mit einer Engpassleistung von bis 100 kWpeak nach § 18c sowie über Wärmepumpen mit einer Leistu"⟩,
⟨"§ 18b", "18c", "zur Umwandlung von Sonnenenergie in thermische Energie nach § 18c mit einer Leistung von jeweils mehr als"⟩,
⟨"§ 18c", "18b", "rgie in Beschleunigungsgebieten finden die Bestimmungen des § 18b Abs. 1, 2 und 6 sinngemäß Anwendung, ab"⟩,
⟨"§ 18d", "27", "zeige von Photovoltaikanlagen und Solarenergieanlagen gemäß § 27 ist der Behörde unverzüglich mitzuteile"⟩,
⟨"§ 20", "17", "rgenommen werden. Für das Abbruchbewilligungsverfahren sind §§ 17 und 18 sinngemäß anzuwenden."⟩,
⟨"§ 20", "18", "rgenommen werden. Für das Abbruchbewilligungsverfahren sind §§ 17 und 18 sinngemäß anzuwenden."⟩,
⟨"§ 22", "34", "(1) Bescheiden nach diesem Gesetz - ausgenommen jenen nach § 34 - kommt insoferne dingliche Wirkung zu,"⟩,
⟨"§ 27", "26", "e Abweichungen von der Baubewilligung oder Baufreigabe vor (§ 26), hat die die Schlussüberprüfung vorneh"⟩,
⟨"§ 28", "3", "n und Mängel, durch welche die baupolizeilichen Interessen (§ 3) beeinträchtigt werden, beheben zu lass"⟩,
⟨"§ 31", "8", " ihre in diesem Gesetz geregelten Aufgaben mit Ausnahme des § 8 Abs. 7 und 8 und des § 12 Abs. 4 im eig"⟩,
⟨"§ 31", "12", "regelten Aufgaben mit Ausnahme des § 8 Abs. 7 und 8 und des § 12 Abs. 4 im eigenen Wirkungsbereich zu be"⟩,
⟨"§ 32", "25", " zur Sicherung der Ausübung der Überwachungsbefugnisse nach § 25 Abs. 2 und zur Durchsetzung von Sicheru"⟩,
⟨"§ 32", "28", "25 Abs. 2 und zur Durchsetzung von Sicherungsmaßnahmen nach § 28 Abs. 5 im Rahmen ihres gesetzlichen Wir"⟩,
⟨"§ 33", "17", "Bescheide, die gegen § 17 Abs. 3, § 18 Abs. 3 oder 5 dieses Geset"⟩,
⟨"§ 34", "26", "stücken oder Bauten trotz Aufforderung der Baubehörde gemäß § 26 Abs. 2 ein bewilligungspflichtiges Bauv"⟩]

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

end AustrianLegalLean.Refs.BgldBauG
