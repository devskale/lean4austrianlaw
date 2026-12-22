import AustrianLegalLean.Core

/-!
Kommunalsteuer in der Eignungsprüfung: Für welche Gemeinde braucht es eine Bestätigung?

§ 82 Abs. 2 Z 4 BVergG 2018 nennt für Abgaben nur die Rückstandsbescheinigung des Finanzamts nach
§ 229a BAO. Die Kommunalsteuer geht an die Gemeinde (§ 11 Abs. 2 KommStG 1993) und steht dort nicht.
Eine Bestätigung der Gemeinde ist deshalb nur vorzulegen, wenn die Ausschreibung sie verlangt.

Das KommStG 1993 und die §§ 29 und 229a BAO sind im RIS gelesen, aber nicht archiviert; die
Annahmen stehen im Review-Bogen L35.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Suitability

/-- Was die Ausschreibung zur Kommunalsteuer verlangt. -/
inductive TaxDemand where
  /-- Nichts. -/
  | nothing
  /-- Bestätigung der Sitzgemeinde. -/
  | seatOnly
  /-- Bestätigungen für alle Betriebsstätten im Inland. -/
  | allSites
  /-- Eine Bestätigung, ohne zu sagen, welcher Gemeinden. -/
  | unspecified
  deriving DecidableEq, Repr

/-- Was das Unternehmen in der Gemeinde hat. -/
inductive Presence where
  | seat
  /-- Zweigniederlassung, Lager, Büro oder andere feste Einrichtung. -/
  | branch
  /-- Baustelle; Dauer in Monaten, bisher oder voraussichtlich. -/
  | construction (months : Nat)
  /-- Eigene Leute, die einem anderen Betrieb dort überlassen sind; Dauer in Kalendermonaten. -/
  | leasedStaff (months : Nat)
  /-- Homeoffice; `right`: Der Arbeitgeber hat ein Verfügungs- oder Nutzungsrecht an den Räumen. -/
  | homeOffice (right : Evidence)
  /-- Standort im Ausland. -/
  | abroad
  deriving DecidableEq, Repr

structure TaxSite where
  presence : Presence
  /-- Dort fällt Kommunalsteuer an, weil Löhne gezahlt werden und keine Befreiung gilt. -/
  taxed : Evidence := .yes
  deriving DecidableEq, Repr

/-- Entsteht dort eine Steuerpflicht gegenüber der Gemeinde? Baustellen zählen ab mehr als sechs
    Monaten (§ 4 Abs. 1 KommStG, § 29 Abs. 2 lit. c BAO), überlassene Leute ebenso (§ 7 Abs. 1). -/
def Presence.establishment : Presence → List Bool
  | .seat | .branch => [true]
  | .construction months | .leasedStaff months => [decide (6 < months)]
  | .homeOffice right => right.options
  | .abroad => [false]

/-- Lesarten der Forderung: Verlangt sie auch andere Gemeinden als die des Sitzes? -/
def TaxDemand.covers (site : Presence) : TaxDemand → List Bool
  | .nothing => [false]
  | .seatOnly => [decide (site = .seat)]
  | .allSites => [true]
  | .unspecified => [decide (site = .seat), true]

def municipalAnswers (d : TaxDemand) (s : TaxSite) : List Bool :=
  (d.covers s.presence).flatMap fun c => s.presence.establishment.flatMap fun e => s.taxed.options.map fun t => c && e && t

/-- Ohne Festlegung in der Ausschreibung ist keine Bestätigung einer Gemeinde nötig. -/
theorem undemanded_never_needed (s : TaxSite) : ∀ x ∈ municipalAnswers .nothing s, x = false := by
  intro x hx
  simp only [municipalAnswers, TaxDemand.covers, List.mem_flatMap, List.mem_map, List.mem_singleton] at hx
  obtain ⟨c, rfl, e, -, t, -, rfl⟩ := hx
  simp

/-- Wo keine Kommunalsteuer anfällt, etwa ohne Beschäftigte, gibt es nichts zu bestätigen. -/
theorem untaxed_never_needed (d : TaxDemand) (s : TaxSite) (h : s.taxed = .no) :
    ∀ x ∈ municipalAnswers d s, x = false := by
  intro x hx
  simp only [municipalAnswers, List.mem_flatMap, List.mem_map, h, Evidence.options, List.mem_singleton] at hx
  obtain ⟨c, -, e, -, t, rfl, rfl⟩ := hx
  simp

/-- Sind alle Standorte verlangt, zählt eine Baustelle genau dann, wenn sie über sechs Monate dauert. -/
theorem construction_needed_iff (months : Nat) :
    municipalAnswers .allSites { presence := .construction months } = [true] ↔ 6 < months := by
  simp [municipalAnswers, TaxDemand.covers, Presence.establishment, Evidence.options]

/-- Der Sitz ist von jeder Forderung erfasst, auch von einer ungenauen. -/
theorem seat_always_covered (d : TaxDemand) (h : d ≠ .nothing) :
    ∀ x ∈ municipalAnswers d { presence := .seat }, x = true := by
  cases d <;> first | exact absurd rfl h | decide

/-- Eine ungenaue Forderung lässt bei Zweigstellen beide Antworten zu. -/
theorem vague_demand_ambiguous :
    municipalAnswers .unspecified { presence := .branch } = [false, true] := by decide

end Suitability

end BVergG2018
end AustrianLegalLean
