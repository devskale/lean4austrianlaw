import AustrianLegalLean.Statutes.References

/-!
ERZEUGT durch scripts/references.py aus ris-lrkons-sbgbautg2015-20261210 – nicht von Hand ändern.
Innere Verweise (31), geprüft gegen die 64 geltenden Stellen der Fassung.
Die Auswahl der Verweise und ihre Einordnung als innerlich trifft das Skript; die
Zahlen und den Baum setzt das Skript, die Prüfungen trifft Lean.
-/
namespace AustrianLegalLean.Refs.SbgBauTG2015

open AustrianLegalLean.Refs

set_option maxRecDepth 65536
set_option maxHeartbeats 4000000

/-- Geltende Paragraphen der Fassung nach Schlüssel. -/
def inForceKeys : List String :=
  ["1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23", "24", "25", "26", "27", "28", "29", "30", "31", "32", "33", "33a", "33b", "34", "35", "35a", "36", "37", "37a", "38", "39", "40", "40a", "41", "42", "43", "44", "45", "46", "47", "48", "49", "49a", "50", "51", "52", "52a", "53", "54", "55", "56", "57"]

/-- Ihre Zahlen als Suchbaum. -/
def inForceTree : Tree := (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 1048576 Tree.leaf) 2097152 Tree.leaf) 3145728 (Tree.node Tree.leaf 4194304 Tree.leaf)) 5242880 (Tree.node (Tree.node Tree.leaf 6291456 Tree.leaf) 7340032 (Tree.node Tree.leaf 8388608 Tree.leaf))) 9437184 (Tree.node (Tree.node (Tree.node Tree.leaf 10485760 Tree.leaf) 11534336 (Tree.node Tree.leaf 12582912 Tree.leaf)) 13631488 (Tree.node (Tree.node Tree.leaf 14680064 Tree.leaf) 15728640 (Tree.node Tree.leaf 16777216 Tree.leaf)))) 17825792 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 18874368 Tree.leaf) 19922944 (Tree.node Tree.leaf 20971520 Tree.leaf)) 22020096 (Tree.node (Tree.node Tree.leaf 23068672 Tree.leaf) 24117248 (Tree.node Tree.leaf 25165824 Tree.leaf))) 26214400 (Tree.node (Tree.node (Tree.node Tree.leaf 27262976 Tree.leaf) 28311552 (Tree.node Tree.leaf 29360128 Tree.leaf)) 30408704 (Tree.node (Tree.node Tree.leaf 31457280 Tree.leaf) 32505856 (Tree.node Tree.leaf 33554432 Tree.leaf))))) 34603008 (Tree.node (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 34603009 Tree.leaf) 34603010 (Tree.node Tree.leaf 35651584 Tree.leaf)) 36700160 (Tree.node (Tree.node Tree.leaf 36700161 Tree.leaf) 37748736 (Tree.node Tree.leaf 38797312 Tree.leaf))) 38797313 (Tree.node (Tree.node (Tree.node Tree.leaf 39845888 Tree.leaf) 40894464 (Tree.node Tree.leaf 41943040 Tree.leaf)) 41943041 (Tree.node (Tree.node Tree.leaf 42991616 Tree.leaf) 44040192 (Tree.node Tree.leaf 45088768 Tree.leaf)))) 46137344 (Tree.node (Tree.node (Tree.node (Tree.node Tree.leaf 47185920 Tree.leaf) 48234496 (Tree.node Tree.leaf 49283072 Tree.leaf)) 50331648 (Tree.node (Tree.node Tree.leaf 51380224 Tree.leaf) 51380225 (Tree.node Tree.leaf 52428800 Tree.leaf))) 53477376 (Tree.node (Tree.node (Tree.node Tree.leaf 54525952 Tree.leaf) 54525953 (Tree.node Tree.leaf 55574528 Tree.leaf)) 56623104 (Tree.node (Tree.node Tree.leaf 57671680 Tree.leaf) 58720256 (Tree.node Tree.leaf 59768832 Tree.leaf))))))

/-- Innere Verweise: Quelle, Ziel und Fundstelle. -/
def references : List Ref :=
  [⟨"§ 4", "46", "icht aus öffentlichen Zwecken erforderlich sind; Ausnahmen (§ 46) davon sind nicht zulässig; Werbeanlage"⟩,
⟨"§ 16", "47", "r Siloabwässer oder im Fall einer Ausnahmebewilligung gemäß § 47 zur Sammlung anderer Abwässer sowie bei"⟩,
⟨"§ 20", "46", "essen dabei gewahrt erscheinen. Ausnahmebewilligungen gemäß § 46 kommen in Angelegenheiten gemäß den Abs"⟩,
⟨"§ 31", "28", "erpflichtung zur Errichtung eines Aufzugs richtet sich nach § 28 Abs 3."⟩,
⟨"§ 33a", "33", "agen der Einsatz von hocheffizienten alternativen Systemen (§ 33 Abs 3) zu prüfen und in der Baubeschrei"⟩,
⟨"§ 33a", "46", "n, wenn sie verfügbar sind. Ausnahmen sind in Anwendung des § 46 zu gewähren."⟩,
⟨"§ 35", "36", "euchtung des Hauseingangsbereichs udgl), Kinderspielplätze (§ 36). (2) Abstell- und Waschräume sind im B"⟩,
⟨"§ 35a", "35", "finden keine Anwendung. Abstell- und Waschräume im Sinn des § 35 Abs 1 Z 1 und 2 können auch als eingesc"⟩,
⟨"§ 35a", "28", "ge Nebenanlagen am Bauplatz errichtet werden. Abweichend zu § 28 Abs 3 letzter Satz besteht keine Verpfl"⟩,
⟨"§ 39", "51", "ätze die von der Gemeinde dafür bestimmte Ausgleichsabgabe (§ 51) zu entrichten. Die Zahl dieser Stellpl"⟩,
⟨"§ 39", "38", "t in der Baubewilligung ausdrücklich festzulegen. Die gemäß § 38 Abs 4 Z 1 notwendigen Stellplätze sind "⟩,
⟨"§ 40", "31", " Fahrradstellplätzen im Freien müssen den Anforderungen des § 31 Abs 2 Z 2 entsprechen."⟩,
⟨"§ 43", "16", "(1) Für Mist-, Dünger-, Jauche- und Güllegruben gilt § 16 Abs 4 sinngemäß. Die Errichtung solcher"⟩,
⟨"§ 46", "3", " und 2 treffen. (3) Die allgemeinen Anforderungen gemäß den §§ 3 bis 5 müssen bei der Bewilligung von Ausnahme"⟩,
⟨"§ 46", "4", " und 2 treffen. (3) Die allgemeinen Anforderungen gemäß den §§ 3 bis 5 müssen bei der Bewilligung von Ausnahme"⟩,
⟨"§ 46", "5", " und 2 treffen. (3) Die allgemeinen Anforderungen gemäß den §§ 3 bis 5 müssen bei der Bewilligung von Ausnahme"⟩,
⟨"§ 46", "47", " verbunden werden. Sie ist ausgeschlossen in den Fällen der §§ 47 bis 49a."⟩,
⟨"§ 46", "49a", " verbunden werden. Sie ist ausgeschlossen in den Fällen der §§ 47 bis 49a."⟩,
⟨"§ 47", "16", "(1) Ausnahmen von der Anschlussverpflichtung gemäß § 16 Abs 3 sind von der Gemeindevertretung ("⟩,
⟨"§ 48", "36", "ng zur Errichtung eines Kinderspielplatzes für Kleinkinder (§ 36) kann die Baubehörde über Antrag durch "⟩,
⟨"§ 49", "38", "Von der Verpflichtung zur Errichtung von Stellplätzen gemäß § 38 Abs 1 bis 3 kann die Baubehörde über An"⟩,
⟨"§ 49", "38", "n Fahrradstellplätze und -räume gemäß einer Verordnung nach § 38 Abs 5 Ausnahmen gewähren, wenn dies unt"⟩,
⟨"§ 49a", "37a", "de kann auf Antrag eine Ausnahme von der Verpflichtung nach § 37a Abs 2 gewähren, wenn die Kosten der Her"⟩,
⟨"§ 49a", "37a", "de kann auf Antrag eine Ausnahme von der Verpflichtung nach § 37a Abs 3 gewähren, wenn dies unter Berücks"⟩,
⟨"§ 50", "48", "ng zur Errichtung eines Kinderspielplatzes für Kleinkinder (§ 48) einmalig eine Ausgleichsabgabe zu erhe"⟩,
⟨"§ 50", "36", "chsabgabe ergibt sich durch Multiplikation der Fläche gemäß § 36 Abs 3 mit dem Richtwert. Die Höhe des R"⟩,
⟨"§ 51", "39", "g des Gemeinderates) für jeden Pflichtstellplatz, der gemäß § 39 Abs 2 nicht hergestellt wird oder nicht"⟩,
⟨"§ 54", "16", "ner durch Bescheid ausgesprochenen Einleitungspflicht gemäß § 16 Abs 3 nicht nachkommt; eine durch Besch"⟩,
⟨"§ 54", "16", "nende Anlage nicht ordnungsgemäß betreibt oder entgegen dem § 16 Abs 5 vorletzter und letzter Satz Abwäs"⟩,
⟨"§ 54", "20", "n die Kanalisationsanlage einleitet; ohne Bewilligung gemäß § 20 Abs 7 eine Verbindung zwischen einer öf"⟩,
⟨"§ 54", "39", "baubehördlich nicht bewilligungspflichtige Anlagen entgegen § 39 Abs 3 errichtet. (2) Verwaltungsübertre"⟩]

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

end AustrianLegalLean.Refs.SbgBauTG2015
