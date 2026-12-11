import AustrianLegalLean.Core

/-!
§ 12 BVergG 2018 – Schwellenwerte.

Quelle: RIS, Bundesrecht konsolidiert, Dokument `NOR40206713` (Fassung vom
10.12.2026). Der Gesetzestext nennt in Abs. 1 die Beträge von 2018. Die
Fußnoten "Anm. 1" bis "Anm. 3" führen die geänderten Beträge mit dem Tag des
Inkrafttretens an. Welcher Betrag gilt, hängt daher vom Stichtag ab.

Modelliert werden die Schwellenwerte für Aufträge nach Abs. 1. Für die
Wettbewerbe nach Abs. 2 und die Einschränkung für das Bundesministerium für
Landesverteidigung (Anhang IV) gelten eigene Voraussetzungen; sie sind nicht
Teil dieses Modells.
-/

namespace AustrianLegalLean.BVergG2018

/-- Tag des Inkrafttretens des BVergG 2018 (BGBl. I Nr. 65/2018). -/
def entryIntoForce : Date := ⟨2018, 8, 21⟩

/-- Mängel eines Stichtags, die eine Auswertung ausschließen. -/
def dateDefects (on : Date) : List String :=
  (if on.calendar then [] else ["Stichtag ist kein Kalendertag"]) ++
  (if entryIntoForce.le on then []
    else ["Stichtag liegt vor dem Inkrafttreten des BVergG 2018 am 21.8.2018"])

/-- Der Stichtag ist ein Kalendertag ab dem Inkrafttreten des Gesetzes. -/
def dateUsable (on : Date) : Bool := on.calendar && entryIntoForce.le on

/-- Eine Fußnote zu § 12 Abs. 1 mit den Beträgen ab einem Stichtag. -/
structure ThresholdRow where
  validFrom : Date
  central : Nat
  other : Nat
  works : Nat
  deriving BEq, DecidableEq, Repr

/-- Beträge in Euro laut der Fußnoten Anm. 1 bis 3 zu § 12 Abs. 1. 

    Wortlaut [bvergg2018.12.fn.anm1-2020]: „Anm. 1: gemäß K, BGBl. II Nr. 358/2019, ab 1.1.2020:
      139 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm1-2022]: „gemäß K, BGBl. II Nr. 560/2021, ab 1.1.2022: 140 000
      Euro“
    Wortlaut [bvergg2018.12.fn.anm1-2024]: „gemäß K, BGBl. II Nr. 374/2023, ab 1.1.2024: 143 000
      Euro“
    Wortlaut [bvergg2018.12.fn.anm1-2026]: „gemäß K, BGBl. II Nr. 214/2026, ab 1.1.2026: 140 000
      Euro“
    Wortlaut [bvergg2018.12.fn.anm2-2020]: „Anm. 2: ab 1.1.2020: 214 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm2-2022]: „ab 1.1.2022: 215 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm2-2024]: „ab 1.1.2024: 221 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm2-2026]: „ab 1.1.2026: 216 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm3-2020]: „Anm. 3: ab 1.1.2020: 5 350 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm3-2022]: „ab 1.1.2022: 5 382 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm3-2024]: „ab 1.1.2024: 5 538 000 Euro“
    Wortlaut [bvergg2018.12.fn.anm3-2026]: „ab 1.1.2026: 5 404 000 Euro“
    Wortlaut [kschw2019.1.1.z1-amount]: „139 000 Euro“
    Wortlaut [kschw2019.1.1.z3-amount]: „214 000 Euro“
    Wortlaut [kschw2019.1.1.z4-amount]: „5 350 000 Euro“
    Wortlaut [kschw2019.1.2.applicable-from]: „ab 1. Jänner 2020 anzuwenden“
    Wortlaut [kschw2021.1.1.z1-amount]: „140 000 Euro“
    Wortlaut [kschw2021.1.1.z3-amount]: „215 000 Euro“
    Wortlaut [kschw2021.1.1.z4-amount]: „5 382 000 Euro“
    Wortlaut [kschw2021.1.2.applicable-from]: „ab 1. Jänner 2022 anzuwenden“
    Wortlaut [kschw2023.1.1.z1-amount]: „143 000 Euro“
    Wortlaut [kschw2023.1.1.z3-amount]: „221 000 Euro“
    Wortlaut [kschw2023.1.1.z4-amount]: „5 538 000 Euro“
    Wortlaut [kschw2023.1.2.applicable-from]: „ab 1. Jänner 2024 anzuwenden“
    Wortlaut [kschw2026.1.1.z1-amount]: „140 000 Euro“
    Wortlaut [kschw2026.1.1.z3-amount]: „216 000 Euro“
    Wortlaut [kschw2026.1.1.z4-amount]: „5 404 000 Euro“
    Wortlaut [kschw2026.1.2.applicable-from]: „ab 1. Jänner 2026 anzuwenden“ -/
def kundmachungen : List ThresholdRow :=
  [ ⟨⟨2020, 1, 1⟩, 139000, 214000, 5350000⟩,
    ⟨⟨2022, 1, 1⟩, 140000, 215000, 5382000⟩,
    ⟨⟨2024, 1, 1⟩, 143000, 221000, 5538000⟩,
    ⟨⟨2026, 1, 1⟩, 140000, 216000, 5404000⟩ ]

/-- § 12 Abs. 1 Z 1: Betrag des Gesetzestextes für die in Anhang III genannten Auftraggeber. 

    Wortlaut [bvergg2018.12.1.z1.central-supply-and-service-threshold]: „bei Liefer- und
      Dienstleistungsaufträgen, die von in Anhang III genannten öffentlichen Auftraggebern
      vergeben werden, mindestens 144 000 Euro“ -/
def statutoryCentral : Nat := 144000

/-- § 12 Abs. 1 Z 3: Betrag des Gesetzestextes für die übrigen Liefer- und Dienstleistungsaufträge. 

    Wortlaut [bvergg2018.12.1.z3.other-supply-and-service-threshold]: „bei allen übrigen Liefer-
      und Dienstleistungsaufträgen mindestens 221 000 Euro“ -/
def statutoryOther : Nat := 221000

/-- § 12 Abs. 1 Z 4: Betrag des Gesetzestextes für Bauaufträge. 

    Wortlaut [bvergg2018.12.1.z4.works-threshold]: „bei Bauaufträgen mindestens 5 548 000 Euro“ -/
def statutoryWorks : Nat := 5548000

/-- § 12 Abs. 1 Z 2: Dienstleistungsaufträge gemäß Anhang XVI. 

    Wortlaut [bvergg2018.12.1.z2.social-services-threshold]: „bei Dienstleistungsaufträgen gemäß
      Anhang XVI mindestens 750 000 Euro beträgt“ -/
def socialServicesThreshold : Nat := 750000

/-- Der Betrag eines Eintrags gilt ab seinem Stichtag. -/
def lookupFun (on : Date) : Nat → Date × Nat → Nat :=
  fun best entry => if entry.1.le on then entry.2 else best

/-- Letzter in Kraft getretener Betrag der Folge, sonst der Betrag des Gesetzestextes.
    Die Folge ist nach Stichtagen aufsteigend geordnet. -/
def lookup (statutory : Nat) (schedule : List (Date × Nat)) (on : Date) : Nat :=
  schedule.foldl (lookupFun on) statutory

/-- § 12 Abs. 1 Z 1 mit Anm. 1. -/
def centralThreshold (on : Date) : Nat :=
  lookup statutoryCentral (kundmachungen.map (fun row => (row.validFrom, row.central))) on

/-- § 12 Abs. 1 Z 3 mit Anm. 2. -/
def otherThreshold (on : Date) : Nat :=
  lookup statutoryOther (kundmachungen.map (fun row => (row.validFrom, row.other))) on

/-- § 12 Abs. 1 Z 4 mit Anm. 3. -/
def worksThreshold (on : Date) : Nat :=
  lookup statutoryWorks (kundmachungen.map (fun row => (row.validFrom, row.works))) on

theorem kundmachungen_ascending :
    (kundmachungen.zip kundmachungen.tail).all (fun (a, b) => a.validFrom.le b.validFrom) = true :=
  by decide

theorem statutory_order : statutoryCentral ≤ statutoryOther ∧ statutoryOther ≤ statutoryWorks := by
  decide

/-- Ist kein Eintrag in Kraft, gilt der Betrag des Gesetzestextes. -/
theorem lookup_ineligible {statutory : Nat} {on : Date} {schedule : List (Date × Nat)}
    (none : ∀ entry ∈ schedule, entry.1.le on = false) : lookup statutory schedule on = statutory := by
  induction schedule with
  | nil => rfl
  | cons entry rest ih =>
    have head : lookupFun on statutory entry = statutory := by
      simp [lookupFun, none entry List.mem_cons_self]
    show List.foldl (lookupFun on) (lookupFun on statutory entry) rest = statutory
    rw [head]
    exact ih fun e mem => none e (List.mem_cons_of_mem _ mem)

/-- Bei nicht leerer, vollständig in Kraft getretener Folge hängt das Ergebnis
    nicht vom Ausgangswert ab. -/
theorem foldl_lookupFun_init {on : Date} : ∀ (schedule : List (Date × Nat)),
    (∀ entry ∈ schedule, entry.1.le on = true) → schedule ≠ [] → ∀ x y : Nat,
      schedule.foldl (lookupFun on) x = schedule.foldl (lookupFun on) y
  | [], _, nonempty, _, _ => absurd rfl nonempty
  | [entry], all, _, x, y => by simp [lookupFun, all entry List.mem_cons_self]
  | entry :: next :: tail, all, nonempty, x, y => by
    have hx : lookupFun on x entry = entry.2 := by
      simp [lookupFun, all entry List.mem_cons_self]
    have hy : lookupFun on y entry = entry.2 := by
      simp [lookupFun, all entry List.mem_cons_self]
    have rest := foldl_lookupFun_init (next :: tail) (fun e mem => all e (List.mem_cons_of_mem _ mem))
      (fun h => List.noConfusion h) entry.2 y
    show List.foldl (lookupFun on) (lookupFun on x entry) (next :: tail) =
      List.foldl (lookupFun on) (lookupFun on y entry) (next :: tail)
    rw [hx, hy, rest]

/-- Sind alle Einträge in Kraft, gilt der Betrag des letzten Eintrags. -/
theorem lookup_all_eligible {statutory : Nat} {on : Date} {schedule : List (Date × Nat)}
    (all : ∀ entry ∈ schedule, entry.1.le on = true) {last : Date × Nat}
    (isLast : schedule.getLast? = some last) : lookup statutory schedule on = last.2 := by
  induction schedule with
  | nil => simp at isLast
  | cons entry rest ih =>
    cases rest with
    | nil =>
      simp only [List.getLast?_singleton, Option.some.injEq] at isLast
      subst isLast
      simp [lookup, lookupFun, all entry List.mem_cons_self]
    | cons next tail =>
      have lastRest : (next :: tail).getLast? = some last := by
        simpa using isLast
      have head : lookupFun on statutory entry = entry.2 := by
        simp [lookupFun, all entry List.mem_cons_self]
      have tailInit := foldl_lookupFun_init (next :: tail)
        (fun e mem => all e (List.mem_cons_of_mem _ mem)) (fun h => List.noConfusion h) entry.2 statutory
      show List.foldl (lookupFun on) (lookupFun on statutory entry) (next :: tail) = last.2
      rw [head, tailInit]
      exact ih (fun e mem => all e (List.mem_cons_of_mem _ mem)) lastRest

/-- Ein später in Kraft getretener Eintrag ersetzt den früheren. -/
theorem lookup_later_entry {statutory : Nat} {on : Date} {first last : Date × Nat}
    (firstEligible : first.1.le on = true) (lastEligible : last.1.le on = true) :
    lookup statutory [first, last] on = last.2 := by
  simp [lookup, lookupFun, firstEligible, lastEligible]

/-- Ein noch nicht in Kraft getretener Eintrag bleibt ohne Wirkung. -/
theorem lookup_later_not_yet {statutory : Nat} {on : Date} {first last : Date × Nat}
    (firstEligible : first.1.le on = true) (notYet : last.1.le on = false) :
    lookup statutory [first, last] on = first.2 := by
  simp [lookup, lookupFun, firstEligible, notYet]

/-- Sind die Beträge der zweiten Folge nie kleiner, gilt das auch für das Ergebnis. -/
theorem foldl_le_pointwise {on : Date} {f g : ThresholdRow → Nat} {rows : List ThresholdRow}
    (pointwise : ∀ row ∈ rows, f row ≤ g row) : ∀ x y : Nat, x ≤ y →
      rows.foldl (fun best row => lookupFun on best (row.validFrom, f row)) x ≤
        rows.foldl (fun best row => lookupFun on best (row.validFrom, g row)) y := by
  induction rows with
  | nil => intro x y h; exact h
  | cons row rest ih =>
    intro x y h
    rw [List.foldl_cons, List.foldl_cons]
    by_cases eligible : row.validFrom.le on = true
    · rw [show lookupFun on x (row.validFrom, f row) = f row by simp [lookupFun, eligible],
        show lookupFun on y (row.validFrom, g row) = g row by simp [lookupFun, eligible]]
      exact ih (fun r mem => pointwise r (List.mem_cons_of_mem _ mem)) (f row) (g row)
        (pointwise row List.mem_cons_self)
    · rw [show lookupFun on x (row.validFrom, f row) = x by simp [lookupFun, eligible],
        show lookupFun on y (row.validFrom, g row) = y by simp [lookupFun, eligible]]
      exact ih (fun r mem => pointwise r (List.mem_cons_of_mem _ mem)) x y h

theorem lookup_le_of_pointwise {on : Date} {f g : ThresholdRow → Nat} {rows : List ThresholdRow}
    (pointwise : ∀ row ∈ rows, f row ≤ g row) {statutoryF statutoryG : Nat}
    (statutes : statutoryF ≤ statutoryG) :
    lookup statutoryF (rows.map fun row => (row.validFrom, f row)) on ≤
      lookup statutoryG (rows.map fun row => (row.validFrom, g row)) on := by
  simp only [lookup, List.foldl_map]
  exact foldl_le_pointwise pointwise statutoryF statutoryG statutes

/-- Der Schwellenwert für die in Anhang III genannten Auftraggeber ist an jedem
    Stichtag nicht höher als der für die übrigen Auftraggeber. -/
theorem central_le_other (on : Date) : centralThreshold on ≤ otherThreshold on := by
  unfold centralThreshold otherThreshold
  refine lookup_le_of_pointwise (fun row mem => ?_) statutory_order.1
  have membership : row ∈ kundmachungen := mem
  simp only [kundmachungen, List.mem_cons, List.not_mem_nil, or_false] at membership
  obtain ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ :=
    membership <;> simp

/-- Grenzfälle am Stichtag einer Kundmachung und vor der ersten. -/
theorem central_2019 : centralThreshold ⟨2019, 6, 1⟩ = 144000 := by decide
theorem central_2020 : centralThreshold ⟨2020, 1, 1⟩ = 139000 := by decide
theorem central_2025 : centralThreshold ⟨2025, 12, 31⟩ = 143000 := by decide
theorem central_2026 : centralThreshold ⟨2026, 1, 1⟩ = 140000 := by decide
theorem other_2024 : otherThreshold ⟨2024, 1, 1⟩ = 221000 := by decide
theorem other_2026 : otherThreshold ⟨2026, 1, 1⟩ = 216000 := by decide
theorem works_2024 : worksThreshold ⟨2024, 7, 1⟩ = 5538000 := by decide
theorem works_2026 : worksThreshold ⟨2026, 7, 1⟩ = 5404000 := by decide

end AustrianLegalLean.BVergG2018
