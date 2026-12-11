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

/-- Das einzelne Los fällt unter die Ausnahme der Absätze über Lose. 

    Wortlaut [bvergg2018.14.3.works-small-lot-exception]: „Dies gilt nicht für jene Lose, deren
      geschätzter Auftragswert weniger als 1 Million Euro beträgt, sofern der kumulierte Wert
      der vom öffentlichen Auftraggeber ausgewählten Lose 20% des kumulierten Wertes aller Lose
      nicht übersteigt.“
    Wortlaut [bvergg2018.15.4.supply-small-lot-exception]: „Dies gilt nicht für jene Lose, deren
      geschätzter Auftragswert weniger als 80 000 Euro beträgt, sofern der kumulierte Wert der
      vom öffentlichen Auftraggeber ausgewählten Lose 20% des kumulierten Wertes aller Lose
      nicht übersteigt.“
    Wortlaut [bvergg2018.16.5.service-small-lot-exception]: „Dies gilt nicht für jene Lose,
      deren geschätzter Auftragswert weniger als 80 000 Euro beträgt, sofern der kumulierte Wert
      der vom öffentlichen Auftraggeber ausgewählten Lose 20% des kumulierten Wertes aller Lose
      nicht übersteigt.“ -/
def lotRangeException (works : Bool) (lots : List Lot) (lot : Lot) : Bool :=
  lot.selected && lot.value < lotLimit works && selectionAdmissible works lots

/-- Vergaberechtlicher Bereich eines einzelnen Loses nach den Absätzen über Lose. 

    Wortlaut [bvergg2018.14.3.works-lots-above]: „Erreicht oder übersteigt der kumulierte Wert
      der Lose den in § 12 Abs. 1 Z 4 genannten Schwellenwert, so gelten die Bestimmungen dieses
      Bundesgesetzes für die Vergabe von Bauaufträgen im Oberschwellenbereich für die Vergabe
      aller Lose.“
    Wortlaut [bvergg2018.15.4.supply-lots-above]: „Erreicht oder übersteigt der kumulierte Wert
      der Lose die in § 12 Abs. 1 Z 1 oder 3 genannten Schwellenwerte, so gelten die
      Bestimmungen dieses Bundesgesetzes für die Vergabe von Lieferaufträgen im
      Oberschwellenbereich für die Vergabe aller Lose.“
    Wortlaut [bvergg2018.16.5.service-lots-above]: „Erreicht oder übersteigt der kumulierte Wert
      der Lose die in § 12 Abs. 1 Z 1 bis 3 genannten Schwellenwerte, so gelten die Bestimmungen
      dieses Bundesgesetzes für die Vergabe von Dienstleistungsaufträgen im Oberschwellenbereich
      für die Vergabe aller Lose.“
    Wortlaut [bvergg2018.14.3.works-small-lot-unter]: „Für die Vergabe dieser Lose gelten die
      Bestimmungen dieses Bundesgesetzes für die Vergabe von Bauaufträgen im
      Unterschwellenbereich“
    Wortlaut [bvergg2018.15.4.supply-small-lot-unter]: „Für die Vergabe dieser Lose gelten die
      Bestimmungen dieses Bundesgesetzes für die Vergabe von Lieferaufträgen im
      Unterschwellenbereich“
    Wortlaut [bvergg2018.14.4.works-lots-below]: „Erreicht oder übersteigt der kumulierte Wert
      der Lose den in § 12 Abs. 1 Z 4 genannten Schwellenwert nicht, so gelten die Bestimmungen
      dieses Bundesgesetzes für die Vergabe von Bauaufträgen im Unterschwellenbereich für die
      Vergabe aller Lose.“
    Wortlaut [bvergg2018.15.5.supply-lots-below]: „Erreicht oder übersteigt der kumulierte Wert
      der Lose die in § 12 Abs. 1 Z 1 oder 3 genannten Schwellenwerte nicht, so gelten die
      Bestimmungen dieses Bundesgesetzes für die Vergabe von Lieferaufträgen im
      Unterschwellenbereich für die Vergabe aller Lose.“
    Wortlaut [bvergg2018.16.6.service-lots-below]: „Erreicht oder übersteigt der kumulierte Wert
      der Lose die in § 12 Abs. 1 Z 1 bis 3 genannten Schwellenwerte nicht, so gelten die
      Bestimmungen dieses Bundesgesetzes für die Vergabe von Dienstleistungsaufträgen im
      Unterschwellenbereich für die Vergabe aller Lose.“ -/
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

/-! Zweite Lesart der 20-%-Grenze.

Der Gesetzestext nennt "die vom öffentlichen Auftraggeber ausgewählten Lose",
ohne die Auswahl auf Lose unter der Losgrenze zu beschränken. Nach der
strengen Lesart zählt daher jedes ausgewählte Los gegen die 20-%-Grenze, auch
eines in Höhe oder über der Losgrenze. Das Modell folgt der ersten Lesart
(`selectedTotal`); die zweite ist hier codiert, damit der Unterschied
nachweisbar und nicht nur behauptet ist. -/

/-- Strenge Lesart: kumulierter Wert aller ausgewählten Lose. -/
def selectedTotalStrict (lots : List Lot) : Nat :=
  (lots.filter fun lot => lot.selected).foldl (fun sum lot => sum + lot.value) 0

def selectionAdmissibleStrict (lots : List Lot) : Bool :=
  5 * selectedTotalStrict lots ≤ total lots

def lotRangeExceptionStrict (works : Bool) (lots : List Lot) (lot : Lot) : Bool :=
  lot.selected && lot.value < lotLimit works && selectionAdmissibleStrict lots

/-- Bereich eines Loses nach der strengen Lesart. -/
def lotRangeStrict (threshold : Nat) (works : Bool) (lots : List Lot) (lot : Lot) : Range :=
  if total lots < threshold then .unter
  else if lotRangeExceptionStrict works lots lot then .unter
  else .ober

theorem foldl_value_shift (lots : List Lot) (start : Nat) :
    lots.foldl (fun sum lot => sum + lot.value) start
      = start + lots.foldl (fun sum lot => sum + lot.value) 0 := by
  induction lots generalizing start with
  | nil => simp
  | cons head tail ih =>
    simp only [List.foldl_cons, Nat.zero_add]
    rw [ih (start + head.value), ih head.value]
    omega

/-- Die erste Lesart zählt nie mehr als die strenge. -/
theorem selectedTotal_le_strict (works : Bool) (lots : List Lot) :
    selectedTotal works lots ≤ selectedTotalStrict lots := by
  simp only [selectedTotal, selectedLots, selectedTotalStrict]
  induction lots with
  | nil => simp
  | cons head tail ih =>
    simp only [List.filter_cons]
    cases sel : head.selected <;> by_cases small : head.value < lotLimit works <;>
      simp only [small, decide_true, decide_false, Bool.and_true, Bool.and_false, Bool.false_and,
        Bool.true_and, if_true, if_false, Bool.false_eq_true, List.foldl_cons, Nat.zero_add]
    · exact ih
    · exact ih
    · rw [foldl_value_shift _ head.value, foldl_value_shift (List.filter _ tail) head.value]
      omega
    · rw [foldl_value_shift _ head.value]
      omega

/-- Was nach der strengen Lesart im Unterschwellenbereich bleibt, bleibt es
    auch nach der Lesart des Modells. Die Lesarten können nur in eine Richtung
    abweichen. -/
theorem lotRange_unter_of_strict {threshold works lots lot}
    (strict : lotRangeStrict threshold works lots lot = .unter) :
    lotRange threshold works lots lot = .unter := by
  by_cases below : total lots < threshold
  · simp [lotRange, below]
  · have le := selectedTotal_le_strict works lots
    simp only [lotRangeStrict, below, if_false, lotRangeExceptionStrict, selectionAdmissibleStrict] at strict
    simp only [lotRange, below, if_false, lotRangeException, selectionAdmissible]
    split at strict
    · rename_i h
      simp only [Bool.and_eq_true, decide_eq_true_eq] at h
      have : (lot.selected && decide (lot.value < lotLimit works)
          && decide (5 * selectedTotal works lots ≤ total lots)) = true := by
        simp only [Bool.and_eq_true, decide_eq_true_eq]
        exact ⟨h.1, by omega⟩
      simp [this]
    · simp at strict

/-- Ist kein ausgewähltes Los so groß wie die Losgrenze, stimmen beide Lesarten überein. -/
theorem selectedTotal_eq_strict {works : Bool} {lots : List Lot}
    (small : ∀ lot ∈ lots, lot.selected = true → lot.value < lotLimit works) :
    selectedTotal works lots = selectedTotalStrict lots := by
  simp only [selectedTotal, selectedLots, selectedTotalStrict]
  congr 1
  apply List.filter_congr
  intro lot mem
  cases sel : lot.selected
  · simp
  · simp [small lot mem sel]

/-- Grenzfall, an dem die Lesarten abweichen (Liefer- oder Dienstleistungsauftrag,
    Schwellenwert 140 000 Euro): Ausgewählt sind ein Los von 100 000 Euro und
    eines von 50 000 Euro, daneben steht ein nicht ausgewähltes von 350 000 Euro.
    Nach dem Modell zählt nur das kleine Los (10 % von 500 000 Euro) und bleibt
    im Unterschwellenbereich; nach der strengen Lesart zählen beide (30 %),
    und auch das kleine Los fällt in den Oberschwellenbereich. -/
def readingsExample : List Lot :=
  [{ value := 100000, selected := true }, { value := 50000, selected := true },
   { value := 350000, selected := false }]

theorem lot_readings_differ :
    lotRange 140000 false readingsExample { value := 50000, selected := true } = .unter ∧
    lotRangeStrict 140000 false readingsExample { value := 50000, selected := true } = .ober := by
  decide

end AustrianLegalLean.BVergG2018
