import AustrianLegalLean.Core
import AustrianLegalLean.Statutes.BVergG2018.Scope

/-!
§ 14 Abs. 3 und 4, § 15 Abs. 4 und 5 sowie § 16 Abs. 5 und 6 BVergG 2018 – Lose.

Erreicht der kumulierte Wert aller Lose den Schwellenwert, gelten die
Bestimmungen für den Oberschwellenbereich für alle Lose. Ausgenommen sind die
vom Auftraggeber ausgewählten Lose unter der Losgrenze, sofern ihr
kumulierter Wert 20 % des Gesamtwerts nicht übersteigt. Die Losgrenze ist bei
Bauaufträgen eine Million Euro, bei Liefer- und Dienstleistungsaufträgen
80 000 Euro. Der Vergleich "20 % nicht übersteigt" wird ohne Rundung als
fünffacher ausgewählter Wert höchstens gleich dem Gesamtwert gerechnet.
-/

namespace AustrianLegalLean.BVergG2018

/-- Ein Los mit seinem geschätzten Auftragswert und der Auswahl durch den Auftraggeber. -/
structure Lot where
  value : Nat
  selected : Bool
  deriving BEq, DecidableEq, Repr

/-- Grenze für die Ausnahme nach § 14 Abs. 3, § 15 Abs. 4 und § 16 Abs. 5. -/
def lotLimit (works : Bool) : Nat := if works then 1000000 else 80000

def total (lots : List Lot) : Nat := lots.foldl (fun sum lot => sum + lot.value) 0

/-- Die ausgewählten Lose unter der Losgrenze: Nur sie kommen für den
    Unterschwellenbereich in Betracht und zählen gegen die 20-%-Grenze. -/
def selectedLots (works : Bool) (lots : List Lot) : List Lot :=
  lots.filter fun lot => lot.selected && lot.value < lotLimit works

def selectedTotal (works : Bool) (lots : List Lot) : Nat :=
  (selectedLots works lots).foldl (fun sum lot => sum + lot.value) 0

/-- Die Ausnahmevorschrift greift: Die ausgewählten Lose unter der Losgrenze
    erreichen zusammen höchstens 20 % des Gesamtwerts. -/
def selectionAdmissible (works : Bool) (lots : List Lot) : Bool :=
  5 * selectedTotal works lots ≤ total lots

/-- Das einzelne Los fällt unter die Ausnahme der Absätze über Lose. -/
def lotRangeException (works : Bool) (lots : List Lot) (lot : Lot) : Bool :=
  lot.selected && lot.value < lotLimit works && selectionAdmissible works lots

/-- Vergaberechtlicher Bereich eines einzelnen Loses nach den Absätzen über Lose. -/
def lotRange (threshold : Nat) (works : Bool) (lots : List Lot) (lot : Lot) : Range :=
  if total lots < threshold then .unter
  else if lotRangeException works lots lot then .unter
  else .ober

/-- § 14 Abs. 4, § 15 Abs. 5, § 16 Abs. 6: Unter dem Schwellenwert bleiben alle
    Lose im Unterschwellenbereich, unabhängig von einer Auswahl. -/
theorem lotRange_below_threshold {threshold works lots lot}
    (below : total lots < threshold) : lotRange threshold works lots lot = .unter := by
  simp [lotRange, below]

theorem lotRange_reaches_threshold {threshold works lots lot}
    (reached : threshold ≤ total lots) :
    lotRange threshold works lots lot = .unter ↔ lotRangeException works lots lot = true := by
  simp [lotRange, Nat.not_lt.mpr reached]

theorem lotRange_reaches_threshold_ober {threshold works lots lot}
    (reached : threshold ≤ total lots) :
    lotRange threshold works lots lot = .ober ↔ lotRangeException works lots lot = false := by
  simp [lotRange, Nat.not_lt.mpr reached]

/-- Ein Los in Höhe der Losgrenze fällt nicht unter die Ausnahme. -/
theorem lotRange_at_limit_not_excepted {threshold works lots lot}
    (reached : threshold ≤ total lots) (atLimit : lot.value = lotLimit works) :
    lotRange threshold works lots lot = .ober := by
  rw [lotRange_reaches_threshold_ober reached]
  simp [lotRangeException, atLimit]

/-- Genau 20 % übersteigt den Gesamtwert nicht: Ein ausgewähltes Los von
    20 000 Euro neben einem nicht ausgewählten von 80 000 Euro ist zulässig. -/
theorem selectionAdmissible_at_twenty_percent (works : Bool) :
    selectionAdmissible works [{ value := 20000, selected := true }, { value := 80000, selected := false }]
      = true := by
  cases works <;> simp [selectionAdmissible, selectedTotal, selectedLots, total, lotLimit]

/-- Ein ausgewähltes Los in Höhe der Losgrenze zählt nicht zur Auswahl und
    verhindert die Ausnahme für die übrigen ausgewählten Lose nicht. -/
theorem selectedTotal_ignores_limit {works : Bool} (small large : Nat) (below : small < lotLimit works)
    (atLimit : lotLimit works ≤ large) :
    selectedTotal works [{ value := large, selected := true }, { value := small, selected := true }] = small := by
  cases works
  · have bl : small < 80000 := by simpa [lotLimit] using below
    have al : ¬ large < 80000 := by simpa [lotLimit] using atLimit
    simp [selectedTotal, selectedLots, lotLimit, al, bl]
  · have bl : small < 1000000 := by simpa [lotLimit] using below
    have al : ¬ large < 1000000 := by simpa [lotLimit] using atLimit
    simp [selectedTotal, selectedLots, lotLimit, al, bl]

/-- Mehr als 20 % übersteigt den Gesamtwert; kein ausgewähltes Los bleibt im
    Unterschwellenbereich, solange der Gesamtwert den Schwellenwert erreicht. -/
theorem lotRange_selection_too_large {threshold works lots lot}
    (reached : threshold ≤ total lots) (tooLarge : total lots < 5 * selectedTotal works lots) :
    lotRange threshold works lots lot = .ober := by
  have notAdmissible : selectionAdmissible works lots = false := by
    cases status : selectionAdmissible works lots with
    | false => rfl
    | true =>
      simp only [selectionAdmissible, decide_eq_true_eq] at status
      exact absurd status (by omega)
  rw [lotRange_reaches_threshold_ober reached]
  simp [lotRangeException, notAdmissible]

/-- Ein nicht ausgewähltes Los bleibt im Oberschwellenbereich, sobald der
    Gesamtwert den Schwellenwert erreicht. -/
theorem lotRange_unselected {threshold works lots lot}
    (reached : threshold ≤ total lots) (unselected : lot.selected = false) :
    lotRange threshold works lots lot = .ober := by
  rw [lotRange_reaches_threshold_ober reached]
  simp [lotRangeException, unselected]

/-- Ein ausgewähltes Los unter der Losgrenze mit höchstens 20 % Anteil wird im
    Unterschwellenbereich vergeben. -/
theorem lotRange_excepted {threshold works lots lot}
    (reached : threshold ≤ total lots) (admissible : selectionAdmissible works lots = true)
    (belowLimit : lot.value < lotLimit works) (selected : lot.selected = true) :
    lotRange threshold works lots lot = .unter := by
  rw [lotRange_reaches_threshold reached]
  simp [lotRangeException, admissible, belowLimit, selected]

end AustrianLegalLean.BVergG2018
