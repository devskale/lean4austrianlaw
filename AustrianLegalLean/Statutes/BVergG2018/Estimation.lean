import AustrianLegalLean.Core
import AustrianLegalLean.Statutes.BVergG2018.Thresholds

/-!
§ 13 Abs. 1 und 3, § 15 Abs. 1 und § 16 Abs. 2 BVergG 2018 – Geschätzter Auftragswert.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026 (Dokumente
`NOR40206714` zu § 13, `NOR40276039` zu § 15 und `NOR40276040` zu § 16).
Beträge sind Euro ohne Umsatzsteuer.
-/

namespace AustrianLegalLean.BVergG2018

/-- § 13 Abs. 1: Gesamtwert ohne Umsatzsteuer einschließlich der ausdrücklich
    vorgesehenen Optionen und Vertragsverlängerungen. 

    Wortlaut [bvergg2018.13.1.total-without-vat]: „der Gesamtwert ohne Umsatzsteuer, der vom
      öffentlichen Auftraggeber voraussichtlich zu zahlen ist“
    Wortlaut [bvergg2018.13.1.options-and-extensions]: „einschließlich aller Optionen und
      etwaiger Vertragsverlängerungen, die in der Ausschreibung ausdrücklich vorgesehen werden
      sollen, zu berücksichtigen“ -/
def estimatedTotal (base options extensions : Nat) : Nat := base + options + extensions

/-- Vertragsdauer nach § 15 Abs. 1 und § 16 Abs. 2. -/
inductive Term where
  | fixed (months : Nat)
  | openEnded
  deriving BEq, DecidableEq, Repr

/-- § 15 Abs. 1: Leasing, Miete, Pacht oder Ratenkauf. 

    Wortlaut [bvergg2018.15.1.z1.short-term]: „bei befristeten Aufträgen mit einer Laufzeit von
      höchstens zwölf Monaten der geschätzte Gesamtbetrag der während der Vertragsdauer
      voraussichtlich zu leistenden Entgelte“
    Wortlaut [bvergg2018.15.1.z2.long-term]: „bei befristeten Aufträgen mit einer Laufzeit von
      mehr als zwölf Monaten der geschätzte Gesamtbetrag der während der Vertragsdauer
      voraussichtlich zu leistenden Entgelte einschließlich des geschätzten Restwertes“
    Wortlaut [bvergg2018.15.1.z3.open-ended]: „bei unbefristeten Aufträgen oder bei unklarer
      Vertragsdauer das 48fache des voraussichtlich zu leistenden Monatsentgeltes“ -/
def rentalValue (term : Term) (payments residual monthly : Nat) : Nat :=
  match term with
  | .fixed months => if months ≤ 12 then payments else payments + residual
  | .openEnded => 48 * monthly

/-- § 16 Abs. 2: Dienstleistungsaufträge ohne Gesamtpreis. 

    Wortlaut [bvergg2018.16.2.z1.short-term]: „bei befristeten Aufträgen mit einer Laufzeit von
      höchstens 48 Monaten der geschätzte Gesamtwert für die Laufzeit des Vertrages“
    Wortlaut [bvergg2018.16.2.z2.long-term]: „bei unbefristeten Aufträgen oder Aufträgen mit
      einer Laufzeit von mehr als 48 Monaten das 48fache des zu leistenden Monatsentgeltes“ -/
def serviceValue (term : Term) (termValue monthly : Nat) : Nat :=
  match term with
  | .fixed months => if months ≤ 48 then termValue else 48 * monthly
  | .openEnded => 48 * monthly

theorem rental_twelve_months (p r m : Nat) : rentalValue (.fixed 12) p r m = p := by
  simp [rentalValue]

theorem rental_thirteen_months (p r m : Nat) : rentalValue (.fixed 13) p r m = p + r := by
  simp [rentalValue]

theorem rental_open_ended (p r m : Nat) : rentalValue .openEnded p r m = 48 * m := rfl

/-- Der Restwert geht erst bei einer Laufzeit von mehr als zwölf Monaten ein. -/
theorem rental_residual {months p r m : Nat} :
    rentalValue (.fixed months) p r m = p + (if 13 ≤ months then r else 0) := by
  simp only [rentalValue]
  by_cases h : months ≤ 12
  · have : ¬ 13 ≤ months := by omega
    simp [h, this]
  · have : 13 ≤ months := by omega
    rw [if_neg h, if_pos this]

/-- Bei einem Restwert über null zeigt der geschätzte Wert die Laufzeitgrenze. -/
theorem rental_without_residual_iff {months p r m : Nat} (residual : 0 < r) :
    rentalValue (.fixed months) p r m = p ↔ months ≤ 12 := by
  rw [rental_residual]
  by_cases h : 13 ≤ months
  · simp only [if_pos h, Nat.add_right_cancel_iff]
    constructor <;> intro h'
    · omega
    · have : ¬ 13 ≤ months := by omega
      omega
  · have upper : months ≤ 12 := by omega
    simp [h, upper]

/-- Der Gesamtwert für die Laufzeit gilt bis einschließlich 48 Monaten. -/
theorem service_term_value {months v m : Nat} :
    serviceValue (.fixed months) v m = (if months ≤ 48 then v else 48 * m) := rfl

theorem service_term_value_iff {months v m : Nat} (differs : v ≠ 48 * m) :
    serviceValue (.fixed months) v m = v ↔ months ≤ 48 := by
  rw [service_term_value]
  by_cases h : months ≤ 48
  · simp [h]
  · have upper : ¬ months ≤ 48 := by omega
    rw [if_neg upper]
    constructor
    · intro (equal : 48 * m = v)
      exact absurd equal.symm differs
    · intro le
      exact absurd le upper

/-- § 13 Abs. 3: Maßgeblicher Zeitpunkt der Schätzung. 

    Wortlaut [bvergg2018.13.3.relevant-moment]: „Maßgeblicher Zeitpunkt für die Ermittlung ist
      der Zeitpunkt der Einleitung des Vergabeverfahrens durch den öffentlichen Auftraggeber.“
    Wortlaut [bvergg2018.13.3.prior-notice]: „Bei Vergabeverfahren mit vorheriger Bekanntmachung
      ist dies der Zeitpunkt der Absendung der Bekanntmachung“
    Wortlaut [bvergg2018.13.3.no-prior-notice]: „bei Vergabeverfahren ohne vorherige
      Bekanntmachung die erste nach außen in Erscheinung tretende Entscheidung“ -/
def relevantDate (priorNotice : Bool) (noticeSent firstVisibleDecision : Date) : Date :=
  if priorNotice then noticeSent else firstVisibleDecision

theorem relevantDate_with_notice (sent decision : Date) :
    relevantDate true sent decision = sent := by simp [relevantDate]

theorem relevantDate_without_notice (sent decision : Date) :
    relevantDate false sent decision = decision := by simp [relevantDate]

/-- Der für die Schätzung maßgebliche Stichtag bestimmt den Schwellenwert. -/
theorem central_at_relevant_date (priorNotice : Bool) (sent decision : Date) :
    centralThreshold (relevantDate priorNotice sent decision) =
      if priorNotice then centralThreshold sent else centralThreshold decision := by
  cases priorNotice <;> simp [relevantDate]

end AustrianLegalLean.BVergG2018
