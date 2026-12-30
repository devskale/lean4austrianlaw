/-!
Ergebnis je Antwort auf die offenen Fragen eines Falls, unabhängig vom Rechtsgebiet.

`σ` ist eine Lage, also ein vereinbarer Sachverhalt in einer Lesart; `out` ist die Regel, die für
sie das Ergebnis liefert. `sound` und `cover` sagen: Jede Zeile gilt für alle Lagen, die sie nennt,
und keine Lage fehlt.
-/

namespace AustrianLegalLean.Varianten

/-- Eine Antwort auf eine offene Rechts- oder Tatfrage. -/
structure Choice (σ : Type) where
  key : String
  value : String
  /-- Bedingung, in einen Satz mit „wenn“ einsetzbar. -/
  text : String
  holds : σ → Bool

variable {σ : Type}

/-- Antworten, die in mindestens einer Lage zutreffen. -/
def possible (all : List σ) (q : List (Choice σ)) : List (Choice σ) :=
  q.filter fun choice => all.any choice.holds

/-- Hängt das Ergebnis von der Frage ab? Die Listen haben je Antwort dieselbe Reihenfolge. -/
def matters (all : List σ) (out : σ → Bool) (q : List (Choice σ)) : Bool :=
  let outcomes := (possible all q).map fun choice => (all.filter choice.holds).map out
  outcomes.any (some · != outcomes.head?)

def combine : List (List (Choice σ)) → List (List (Choice σ))
  | [] => [[]]
  | q :: rest => q.flatMap fun choice => (combine rest).map (choice :: ·)

theorem combine_cover (qs : List (List (Choice σ))) (s : σ)
    (h : ∀ q ∈ qs, ∃ choice ∈ q, choice.holds s = true) : ∃ row ∈ combine qs, row.all (·.holds s) = true := by
  induction qs with
  | nil => exact ⟨[], by simp [combine], rfl⟩
  | cons q rest ih =>
    obtain ⟨choice, mem, holds⟩ := h q (by simp)
    obtain ⟨row, memRow, all⟩ := ih fun q hq => h q (by simp [hq])
    exact ⟨choice :: row, List.mem_flatMap.mpr ⟨choice, mem, List.mem_map.mpr ⟨row, memRow, rfl⟩⟩, by simp [holds, all]⟩

/-- Ergebnis unter den genannten Antworten, falls es unter ihnen einheitlich ist. -/
def verdict (all : List σ) (out : σ → Bool) (row : List (Choice σ)) : Option Bool :=
  let hit := all.filter fun s => row.all (·.holds s)
  if hit.all out then some true
  else if hit.all fun s => !out s then some false
  else none

/-- Alle Verbindungen der Antworten, von denen das Ergebnis abhängt. -/
def alternatives (all : List σ) (out : σ → Bool) (qs : List (List (Choice σ))) : List (List (Choice σ)) :=
  combine ((qs.map (possible all)).filter (matters all out))

/-- Das Ergebnis einer Zeile gilt in jeder Lage, auf die ihre Bedingungen zutreffen. -/
theorem sound (all : List σ) (out : σ → Bool) (row : List (Choice σ)) {b : Bool} (h : verdict all out row = some b)
    (s : σ) (mem : s ∈ all) (holds : row.all (·.holds s) = true) : out s = b := by
  have hit : s ∈ all.filter fun s => row.all (·.holds s) := List.mem_filter.mpr ⟨mem, holds⟩
  simp only [verdict] at h
  split at h
  · rename_i every
    cases h
    exact (List.all_eq_true.mp every) s hit
  split at h
  · rename_i every
    cases h
    simpa using (List.all_eq_true.mp every) s hit
  · simp at h

/-- Keine mögliche Lage bleibt ohne Zeile, wenn jede Frage in jeder Lage eine Antwort zulässt. -/
theorem cover (all : List σ) (out : σ → Bool) (qs : List (List (Choice σ))) (s : σ) (mem : s ∈ all)
    (h : ∀ q ∈ qs, ∃ choice ∈ q, choice.holds s = true) :
    ∃ row ∈ alternatives all out qs, row.all (·.holds s) = true := by
  apply combine_cover
  intro q hq
  obtain ⟨q', memQ, rfl⟩ := List.mem_map.mp (List.mem_filter.mp hq).1
  obtain ⟨choice, memC, holds⟩ := h q' memQ
  exact ⟨choice, List.mem_filter.mpr ⟨memC, List.any_eq_true.mpr ⟨s, mem, holds⟩⟩, holds⟩

end AustrianLegalLean.Varianten
