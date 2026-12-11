import AustrianLegalLean.Core
import AustrianLegalLean.Statutes.BVergG2018.Thresholds

/-!
§ 12 Abs. 1 und 3 BVergG 2018 – Ober- und Unterschwellenbereich.

Ein Verfahren erfolgt im Oberschwellenbereich, wenn der geschätzte
Auftragswert den Schwellenwert "mindestens" erreicht, also erreicht oder
übersteigt. Im Unterschwellenbereich erfolgt es, wenn der Wert die Beträge
"nicht erreicht". Beides ist erschöpfend und schließt sich aus.
-/

namespace AustrianLegalLean.BVergG2018

/-- Vergaberechtlicher Bereich nach § 12. -/
inductive Range where
  | ober | unter
  deriving BEq, DecidableEq, Repr

/-- § 12 Abs. 1 und Abs. 3 für einen geschätzten Auftragswert. 

    Wortlaut [bvergg2018.12.1.1.above-threshold-is-ober]: „Verfahren von öffentlichen
      Auftraggebern zur Vergabe von Aufträgen erfolgen im Oberschwellenbereich, wenn der
      geschätzte Auftragswert“
    Wortlaut [bvergg2018.12.3.below-threshold-is-unter]: „Verfahren von öffentlichen
      Auftraggebern zur Vergabe von Aufträgen erfolgen im Unterschwellenbereich, wenn der
      geschätzte Auftragswert die in Abs. 1 genannten Beträge nicht erreicht.“ -/
def range (threshold value : Nat) : Range :=
  if threshold ≤ value then .ober else .unter

theorem range_ober_iff {threshold value : Nat} : range threshold value = .ober ↔ threshold ≤ value := by
  simp [range]

theorem range_unter_iff {threshold value : Nat} : range threshold value = .unter ↔ value < threshold := by
  simp [range, Nat.not_le]

theorem range_decides (threshold value : Nat) :
    range threshold value = .ober ∨ range threshold value = .unter := by
  cases range threshold value <;> simp

theorem range_exclusive {threshold value : Nat}
    (ober : range threshold value = .ober) (unter : range threshold value = .unter) : False := by
  rw [range_ober_iff] at ober
  rw [range_unter_iff] at unter
  omega

/-- Erreicht der Wert den Schwellenwert genau, gilt der Oberschwellenbereich. -/
theorem range_at_threshold (threshold : Nat) : range threshold threshold = .ober := by
  simp [range]

/-- Ein Euro unter dem Schwellenwert genügt für den Unterschwellenbereich. -/
theorem range_one_below {threshold : Nat} (positive : 0 < threshold) :
    range threshold (threshold - 1) = .unter := by
  rw [range_unter_iff]
  omega

/-- Mit wachsendem Wert bleibt der Oberschwellenbereich erhalten. -/
theorem range_monotone {threshold value larger : Nat} (grown : value ≤ larger)
    (ober : range threshold value = .ober) : range threshold larger = .ober := by
  rw [range_ober_iff] at ober ⊢
  omega

end AustrianLegalLean.BVergG2018
