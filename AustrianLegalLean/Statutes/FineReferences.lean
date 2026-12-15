import AustrianLegalLean.Statutes.References

/-!
Querverweise auf Absätze, Ziffern und Buchstaben.

Eine `Stelle` wird zu einer Zahl (`Stelle.code`) und im Suchbaum der geltenden Stellen gesucht.
Sammlung, Einordnung und die Zahlen des Baums stammen aus scripts/fine_references.py. Dass
verschiedene Stellen verschiedene Zahlen haben, prüft das Skript, nicht Lean.
-/

namespace AustrianLegalLean.Refs

/-- Paragraph, Absatz, Ziffer und Buchstabe; ein leerer Text heißt: nicht genannt. -/
structure Stelle where
  paragraph : String
  absatz : String
  ziffer : String
  buchstabe : String
  deriving DecidableEq, Repr

/-- Eine Stelle als Zahl: die vier Schlüssel (`keyOf`) zu je 32 Bit. -/
def Stelle.code (s : Stelle) : Nat :=
  ((keyOf s.paragraph * 4294967296 + keyOf s.absatz) * 4294967296 + keyOf s.ziffer) * 4294967296 + keyOf s.buchstabe

/-- Ein Verweis: die Fundstelle als Text und das Ziel. -/
structure FineRef where
  source : String
  target : Stelle
  deriving DecidableEq, Repr

/-- Was der Suchweg findet, steht im Baum; was er nicht findet, steht in der Liste ohne Ziel. -/
theorem resolved_or_dangling (units : Tree) (references dangling : List FineRef)
    (sorted : units.ok none none = true)
    (exact_ : references.filter (fun r => !units.contains r.target.code) = dangling) :
    ∀ r ∈ references, r.target.code ∈ units.toList ∨ r ∈ dangling := by
  intro r mem
  cases found : units.contains r.target.code with
  | true => exact Or.inl ((Tree.contains_iff _ _ none none sorted).mp found)
  | false =>
    refine Or.inr ?_
    rw [← exact_, List.mem_filter]
    exact ⟨mem, by simp [found]⟩

end AustrianLegalLean.Refs
