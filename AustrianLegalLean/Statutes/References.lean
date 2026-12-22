import Std
import AustrianLegalLean.Statutes.Inventory

/-!
Querverweise einer Vorschrift.

Ein innerer Verweis nennt eine Stelle derselben Vorschrift. Die Sammlung und
Einordnung der Verweise trifft ein Skript; dieser Teil stellt die Prüfung bereit:

* `keyOf` übersetzt einen Paragraphenschlüssel (Stamm mit bis zu vier Buchstaben)
  in eine Zahl, `nameOf` ist die Umkehrung. Ist sie auf einer Liste von Schlüsseln
  die Identität, ist `keyOf` dort injektiv (`keyOf_injective_on`).
* `Tree` ist ein Suchbaum über Zahlen; `Tree.contains` braucht einen Weg von der
  Wurzel, `Tree.contains_iff` bindet ihn an die geordneten Schlüssel des Baums.
  Der Kernel geht Listen nur mit wenigen Schritten pro Millisekunde durch; ein
  Suchbaum hält die Prüfung auch für das ABGB kurz.
* `every_reference` überträgt die Prüfung an den Zahlen auf die Schlüssel der
  Verweise: Jeder Verweis nennt eine geltende Stelle oder steht in der Liste
  ohne Ziel.
-/

namespace AustrianLegalLean.Refs

open AustrianLegalLean.Inventory (digitsValue)

/-- Ein Querverweis: Quelle, Ziel als Paragraphenschlüssel und Fundstelle. -/
structure Ref where
  source : String
  target : String
  quote : String
  deriving BEq, DecidableEq, Repr

/-! ### Schlüssel als Zahlen -/

/-- Buchstabensuffix eines Schlüssels als Zahl (a = 1, …, z = 26), erste Stelle am höchsten. -/
def suffixCode (suffix : List Char) : Nat :=
  suffix.foldl (fun code c => code * 27 + (c.toNat - 'a'.toNat + 1)) 0

/-- Ein Paragraphenschlüssel als Zahl: Stamm mal 2^20 plus Buchstabencode.
    Bis zu vier Buchstaben bleiben eindeutig (27^4 < 2^20). -/
def keyOf (key : String) : Nat :=
  let split := key.toList.span Char.isDigit
  (digitsValue split.1).getD 0 * 1048576 + suffixCode split.2

theorem suffixCode_examples : suffixCode [] = 0 ∧ suffixCode ['a'] = 1 ∧ suffixCode ['a', 'b'] = 29 := by
  decide

theorem keyOf_examples :
    keyOf "55" = 55 * 1048576 ∧ keyOf "17a" = 17 * 1048576 + 1 ∧ keyOf "2ab" = 2 * 1048576 + 29 ∧
    keyOf "1503" > keyOf "1502" := by decide

/-- Die Ziffern und die Buchstaben als Listen: der Kernel wählt daraus schneller,
    als `Char.ofNat` den Wertbereich prüft. -/
def digitChars : List Char := ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']
def letterChars : List Char := ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm',
  'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z']

/-- Ziffern einer Zahl von hinten; die Zahl selbst dient als Brennstoff der Rekursion. -/
def digitsAux : Nat → Nat → List Char
  | 0, _ => []
  | _ + 1, 0 => []
  | fuel + 1, n + 1 => digitChars[(n + 1) % 10]! :: digitsAux fuel ((n + 1) / 10)

/-- Dezimalschreibung einer Zahl ohne führende Null. -/
def digitsRepr (n : Nat) : String :=
  if n = 0 then "0" else String.mk ((digitsAux n n).reverse)

/-- Buchstaben eines Suffixcodes von hinten; der Code dient als Brennstoff der Rekursion. -/
def lettersAux : Nat → Nat → List Char
  | 0, _ => []
  | _ + 1, 0 => []
  | fuel + 1, code + 1 =>
    let digit := (code + 1) % 27
    if digit = 0 then [] else
      letterChars[digit - 1]! :: lettersAux fuel ((code + 1) / 27)

/-- Der Schlüssel zu einer Zahl aus `keyOf`. -/
def nameOf (n : Nat) : String :=
  digitsRepr (n / 1048576) ++ String.mk (lettersAux (n % 1048576) (n % 1048576)).reverse

#guard digitsRepr 0 == "0"
#guard digitsRepr 1503 == "1503"
#guard nameOf 0 == "0"
#guard nameOf (keyOf "55") == "55"
#guard nameOf (keyOf "17a") == "17a"
#guard nameOf (keyOf "2ab") == "2ab"
#guard nameOf (keyOf "1ab") == "1ab"
#guard nameOf (keyOf "1ba") == "1ba"
#guard keyOf "1ab" < keyOf "1ba"
#guard nameOf (keyOf "1295b") == "1295b"
#guard nameOf (keyOf "1234abcd") == "1234abcd"

/-- Ist `nameOf ∘ keyOf` auf einer Liste die Identität, ist `keyOf` dort injektiv. -/
theorem keyOf_injective_on (keys : List String)
    (roundtrip : keys.all (fun key => decide (nameOf (keyOf key) = key)) = true)
    {a b : String} (ha : a ∈ keys) (hb : b ∈ keys) (e : keyOf a = keyOf b) : a = b := by
  have ra := of_decide_eq_true ((List.all_eq_true.mp roundtrip) a ha)
  have rb := of_decide_eq_true ((List.all_eq_true.mp roundtrip) b hb)
  rw [← ra, ← rb, e]

/-! ### Suchbaum -/

/-- Binärer Suchbaum über Zahlen: jeder Schlüssel liegt oberhalb der Schlüssel
    des linken und unterhalb der des rechten Teilbaums. -/
inductive Tree where
  | leaf
  | node (left : Tree) (key : Nat) (right : Tree)
  deriving Repr

/-- `x` liegt strikt zwischen den Schranken; eine fehlende Schranke schränkt nicht ein. -/
def within (lo hi : Option Nat) (x : Nat) : Bool :=
  lo.all (fun l => decide (l < x)) && hi.all (fun h => decide (x < h))

/-- Suchweg von der Wurzel: links bei kleinem, rechts bei großem Ziel, gefunden bei Gleichheit. -/
def Tree.contains (a : Nat) : Tree → Bool
  | leaf => false
  | node left key right =>
    if decide (a < key) then left.contains a
    else if decide (a = key) then true else right.contains a

/-- Die Schlüssel in aufsteigender Reihenfolge. -/
def Tree.toList : Tree → List Nat
  | leaf => []
  | node left key right => left.toList ++ [key] ++ right.toList

/-- Jeder Schlüssel liegt zwischen den Schranken; dasselbe gilt in beiden Teilbäumen
    mit der Wurzel als Schranke. -/
def Tree.ok (lo hi : Option Nat) : Tree → Bool
  | leaf => true
  | node left key right => within lo hi key && left.ok lo (some key) && right.ok (some key) hi

/-- Dasselbe über einen Akkumulator: die rechte Seite wird nicht neu durchlaufen. -/
def Tree.keysAux (acc : List Nat) : Tree → List Nat
  | leaf => acc
  | node left key right => left.keysAux (key :: right.keysAux acc)

/-- Die Schlüssel in aufsteigender Reihenfolge, wie der Kernel sie schnell erhält. -/
def Tree.keys (tree : Tree) : List Nat := tree.keysAux []

theorem Tree.keysAux_eq (tree : Tree) : ∀ (acc : List Nat), tree.keysAux acc = tree.toList ++ acc := by
  induction tree with
  | leaf => intro acc; rfl
  | node left key right ihl ihr =>
    intro acc
    simp only [Tree.keysAux, Tree.toList, ihl, ihr, List.append_assoc, List.singleton_append, List.cons_append,
      List.nil_append, List.append_nil]

theorem Tree.keys_eq (tree : Tree) : tree.keys = tree.toList := by
  rw [Tree.keys, Tree.keysAux_eq, List.append_nil]

theorem Tree.contains_leaf (a : Nat) : Tree.leaf.contains a = false := rfl

theorem Tree.toList_leaf : Tree.leaf.toList = [] := rfl

theorem Tree.contains_node (a : Nat) (left key right) :
    (Tree.node left key right).contains a =
      (if decide (a < key) then left.contains a
        else if decide (a = key) then true else right.contains a) := rfl

theorem Tree.mem_toList_iff (a : Nat) (left key right) :
    a ∈ (Tree.node left key right).toList ↔ a ∈ left.toList ∨ a = key ∨ a ∈ right.toList := by
  simp [Tree.toList]

/-- Aus der unteren Schranke: der Wert liegt über ihr. -/
theorem within_lower {hi : Option Nat} {lo x : Nat} (h : within (some lo) hi x = true) :
    decide (lo < x) = true := by
  unfold within at h
  simp only [Option.all_some, Bool.and_eq_true] at h
  exact h.1

/-- Aus der oberen Schranke: der Wert liegt unter ihr. -/
theorem within_upper {lo : Option Nat} {hi x : Nat} (h : within lo (some hi) x = true) :
    decide (x < hi) = true := by
  unfold within at h
  simp only [Option.all_some, Bool.and_eq_true] at h
  exact h.2

theorem lt_trans_decide {a b c : Nat} (h1 : decide (a < b) = true) (h2 : decide (b < c) = true) :
    decide (a < c) = true :=
  decide_eq_true (Nat.lt_trans (of_decide_eq_true h1) (of_decide_eq_true h2))

/-- In einem korrekten Baum liegt jeder Schlüssel des linken Teilbaums unter der Wurzel. -/
theorem Tree.ok_lt (t : Tree) : ∀ (lo : Option Nat) (key : Nat), t.ok lo (some key) = true →
    ∀ x ∈ t.toList, decide (x < key) = true := by
  induction t with
  | leaf => intro lo key _ x mem; simp [Tree.toList] at mem
  | node left k right ihl ihr =>
    intro lo key sorted x mem
    have parts : (within lo (some key) k = true ∧ left.ok lo (some k) = true) ∧ right.ok (some k) (some key) = true := by
      simpa only [Tree.ok, Bool.and_eq_true] using sorted
    obtain ⟨⟨within_key, okl⟩, okr⟩ := parts
    have k_lt : decide (k < key) = true := within_upper within_key
    rw [Tree.mem_toList_iff] at mem
    rcases mem with mem | eq | mem
    · exact lt_trans_decide (ihl lo k okl x mem) k_lt
    · rw [eq]
      exact k_lt
    · exact ihr k key okr x mem

/-- In einem korrekten Baum liegt jeder Schlüssel des rechten Teilbaums über der Wurzel. -/
theorem Tree.ok_gt (t : Tree) : ∀ (key : Nat) (hi : Option Nat), t.ok (some key) hi = true →
    ∀ x ∈ t.toList, decide (key < x) = true := by
  induction t with
  | leaf => intro key hi _ x mem; simp [Tree.toList] at mem
  | node left k right ihl ihr =>
    intro key hi sorted x mem
    have parts : (within (some key) hi k = true ∧ left.ok (some key) (some k) = true) ∧ right.ok (some k) hi = true := by
      simpa only [Tree.ok, Bool.and_eq_true] using sorted
    obtain ⟨⟨within_key, okl⟩, okr⟩ := parts
    have key_lt : decide (key < k) = true := within_lower within_key
    rw [Tree.mem_toList_iff] at mem
    rcases mem with mem | eq | mem
    · exact ihl key k okl x mem
    · rw [eq]
      exact key_lt
    · exact lt_trans_decide key_lt (ihr k hi okr x mem)

/-- Der Suchweg findet genau die Schlüssel des Baums. -/
theorem Tree.contains_iff (a : Nat) (t : Tree) (lo hi : Option Nat) (sorted : t.ok lo hi = true) :
    t.contains a = true ↔ a ∈ t.toList := by
  induction t generalizing lo hi with
  | leaf => simp [Tree.contains, Tree.toList]
  | node left key right ihl ihr =>
    have parts : (within lo hi key = true ∧ left.ok lo (some key) = true) ∧ right.ok (some key) hi = true := by
      simpa only [Tree.ok, Bool.and_eq_true] using sorted
    obtain ⟨⟨_, okl⟩, okr⟩ := parts
    rw [Tree.contains_node]
    by_cases lt : decide (a < key) = true
    · rw [if_pos lt]
      constructor
      · intro found
        exact (Tree.mem_toList_iff a left key right).mpr (Or.inl ((ihl lo (some key) okl).mp found))
      · intro mem
        rw [Tree.mem_toList_iff] at mem
        rcases mem with mem | eq | mem
        · exact (ihl lo (some key) okl).mpr mem
        · exact absurd (of_decide_eq_true lt) (by rw [eq]; exact Nat.lt_irrefl key)
        · exact absurd (of_decide_eq_true (ok_gt right key hi okr a mem))
            (Nat.lt_asymm (of_decide_eq_true lt))
    · rw [if_neg lt]
      by_cases eq : decide (a = key) = true
      · rw [if_pos eq]
        constructor
        · intro _
          rw [Tree.mem_toList_iff]
          exact Or.inr (Or.inl (of_decide_eq_true eq))
        · intro _
          rfl
      · rw [if_neg eq]
        constructor
        · intro found
          exact (Tree.mem_toList_iff a left key right).mpr (Or.inr (Or.inr ((ihr (some key) hi okr).mp found)))
        · intro mem
          rw [Tree.mem_toList_iff] at mem
          rcases mem with mem | is_key | mem
          · exact absurd (ok_lt left lo key okl a mem) lt
          · exact absurd (by rw [is_key]; exact decide_eq_true (rfl : key = key)) eq
          · exact (ihr (some key) hi okr).mpr mem

/-! ### Von Zahlen auf Schlüssel -/

/-- Findet der Suchweg das Ziel, ist der Zielschlüssel unter den geltenden Stellen,
    sofern `keyOf` auf diesen und auf den Zielen injektiv ist. -/
theorem resolved_of_contains (tree : Tree) (keys : List String) (refs : List Ref)
    (sorted : tree.ok none none = true) (keys_eq : tree.toList = keys.map keyOf)
    (roundtrip : (keys ++ refs.map Ref.target).all (fun key => decide (nameOf (keyOf key) = key)) = true)
    (ref : Ref) (mem : ref ∈ refs) (found : tree.contains (keyOf ref.target) = true) :
    ref.target ∈ keys := by
  have number_mem : keyOf ref.target ∈ keys.map keyOf := by
    rw [← keys_eq]
    exact (Tree.contains_iff _ _ _ _ sorted).mp found
  obtain ⟨k, hk, e⟩ := List.mem_map.mp number_mem
  have k_mem : k ∈ keys ++ refs.map Ref.target := List.mem_append.mpr (Or.inl hk)
  have t_mem : ref.target ∈ keys ++ refs.map Ref.target :=
    List.mem_append.mpr (Or.inr (List.mem_map_of_mem mem))
  have key_eq : ref.target = k := keyOf_injective_on _ roundtrip t_mem k_mem e.symm
  rw [key_eq]
  exact hk

/-- Findet der Suchweg das Ziel nicht, steht der Verweis in der Liste ohne Ziel. -/
theorem dangling_of_filter {tree : Tree} (refs : List Ref) (targets : List String) (ref : Ref)
    (mem : ref ∈ refs) (not_found : tree.contains (keyOf ref.target) = false)
    (filtered : (refs.filter fun r => !tree.contains (keyOf r.target)).map Ref.target = targets) :
    ref.target ∈ targets := by
  have mem_filter : ref ∈ refs.filter fun r => !tree.contains (keyOf r.target) := by
    simp only [List.mem_filter, Bool.and_eq_true, not_found, Bool.not_false, true_and]
    exact ⟨mem, trivial⟩
  have mapped : ref.target ∈ (refs.filter fun r => !tree.contains (keyOf r.target)).map Ref.target :=
    List.mem_map_of_mem mem_filter
  rw [filtered] at mapped
  exact mapped

/-- Jeder innere Verweis nennt eine geltende Stelle oder steht in der bewiesenen
    Liste ohne Ziel. -/
theorem every_reference (refs : List Ref) (targets : List String) (tree : Tree) (keys : List String)
    (sorted : tree.ok none none = true) (keys_eq : tree.toList = keys.map keyOf)
    (roundtrip : (keys ++ refs.map Ref.target).all (fun key => decide (nameOf (keyOf key) = key)) = true)
    (filtered : (refs.filter fun r => !tree.contains (keyOf r.target)).map Ref.target = targets)
    (ref : Ref) (mem : ref ∈ refs) : ref.target ∈ keys ∨ ref.target ∈ targets := by
  cases found : tree.contains (keyOf ref.target)
  · exact Or.inr (dangling_of_filter refs targets ref mem found filtered)
  · exact Or.inl (resolved_of_contains tree keys refs sorted keys_eq roundtrip ref mem found)

/-- Ohne Liste ohne Ziel nennt jeder innere Verweis eine geltende Stelle. -/
theorem all_resolve (refs : List Ref) (tree : Tree) (keys : List String)
    (sorted : tree.ok none none = true) (keys_eq : tree.toList = keys.map keyOf)
    (roundtrip : (keys ++ refs.map Ref.target).all (fun key => decide (nameOf (keyOf key) = key)) = true)
    (filtered : (refs.filter fun r => !tree.contains (keyOf r.target)).map Ref.target = [])
    (ref : Ref) (mem : ref ∈ refs) : ref.target ∈ keys := by
  rcases every_reference refs [] tree keys sorted keys_eq roundtrip filtered ref mem with resolved | dangling
  · exact resolved
  · exact absurd dangling (by simp)

private def sample : List Ref :=
  [⟨"870", "55", "… (§ 55) …"⟩, ⟨"24", "170", "… § 170 …"⟩, ⟨"904", "704", "… (§§ 704 – 706) …"⟩]

private def sampleTree : Tree :=
  Tree.node Tree.leaf (7 * 1048576) (Tree.node Tree.leaf (170 * 1048576) Tree.leaf)

example : sampleTree.ok none none = true := by decide
example : sampleTree.toList = ["7", "170"].map keyOf := by decide
example : (["7", "170"] ++ sample.map Ref.target).all (fun key => nameOf (keyOf key) = key) = true := by decide
example : (sample.filter fun r => !sampleTree.contains (keyOf r.target)).map Ref.target = ["55", "704"] := by
  decide

end AustrianLegalLean.Refs
