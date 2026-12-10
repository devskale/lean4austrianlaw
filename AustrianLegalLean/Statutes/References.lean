import Std

/-!
Querverweise einer Vorschrift.

Ein innerer Verweis nennt eine Stelle derselben Vorschrift. `Ref.ok` prüft
gegen die Liste der geltenden Schlüssel, ob das Ziel in Kraft steht. Die
Sammlung und Einordnung der Verweise trifft ein Skript; dieser Teil beweist
nur die Aussage über die ausgewählten Verweise.
-/

namespace AustrianLegalLean.Refs

/-- Ein Querverweis: Quelle, Ziel als Paragraphenschlüssel und Fundstelle. -/
structure Ref where
  source : String
  target : String
  quote : String
  deriving BEq, DecidableEq, Repr

/-- Der Verweis nennt eine geltende Stelle derselben Vorschrift. -/
def Ref.ok (inForce : List String) (ref : Ref) : Bool := inForce.contains ref.target

/-- Verweise ohne geltendes Ziel, in Reihenfolge ihres Auftretens. -/
def dangling (inForce : List String) (refs : List Ref) : List Ref :=
  refs.filter fun ref => !ref.ok inForce

theorem Ref.ok_iff (inForce : List String) (ref : Ref) :
    Ref.ok inForce ref = true ↔ ref.target ∈ inForce := by
  simp [Ref.ok, List.contains_iff_mem]

theorem mem_dangling_iff (inForce : List String) (refs : List Ref) (ref : Ref) :
    ref ∈ dangling inForce refs ↔ ref ∈ refs ∧ ref.target ∉ inForce := by
  simp only [dangling, List.mem_filter, Bool.not_eq_true', Bool.eq_false_iff, ne_eq, Ref.ok_iff,
    List.contains_iff_mem]

/-- Alle Verweise lösen sich auf genau dann, wenn keiner ohne Ziel ist. -/
theorem allResolve_iff_no_dangling (inForce : List String) (refs : List Ref) :
    refs.all (Ref.ok inForce) = true ↔ dangling inForce refs = [] := by
  simp [dangling, Ref.ok_iff, List.all_eq_true]

/-- Löst sich jeder Verweis auf, liegt jedes genannte Ziel in der Liste der geltenden Stellen. -/
theorem targets_in_force (inForce : List String) (refs : List Ref)
    (resolved : refs.all (Ref.ok inForce) = true) (ref : Ref) (mem : ref ∈ refs) :
    ref.target ∈ inForce :=
  (Ref.ok_iff inForce ref).mp ((List.all_eq_true.mp resolved) ref mem)

/-- Ein Verweis ohne Ziel ist bewiesen: Sein Ziel liegt nicht in der Liste. -/
theorem dangling_not_in_force (inForce : List String) (refs : List Ref) (ref : Ref)
    (mem : ref ∈ dangling inForce refs) : ref.target ∉ inForce :=
  (mem_dangling_iff inForce refs ref).mp mem |>.2

private def sample : List Ref :=
  [⟨"870", "55", "… (§ 55) …"⟩, ⟨"24", "170", "… § 170 …"⟩, ⟨"904", "704", "… (§§ 704 – 706) …"⟩]

#guard Ref.ok ["170", "704"] ⟨"24", "170", ""⟩
#guard !(Ref.ok ["170", "704"] ⟨"24", "171", ""⟩)
#guard (dangling ["170", "704"] sample).map Ref.target == ["55"]
#guard ((sample.filter fun r => !(Ref.ok ["170"] r)).map Ref.target) == ["55", "704"]
#guard (sample.all (Ref.ok ["55", "170", "704"])) == true
#guard (dangling ["55", "170", "704"] sample) == []

theorem sample_all_iff :
    (sample.all (Ref.ok ["55", "170", "704"]) = true ↔ dangling ["55", "170", "704"] sample = []) :=
  allResolve_iff_no_dangling _ _

end AustrianLegalLean.Refs
