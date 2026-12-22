import AustrianLegalLean.Core
import AustrianLegalLean.Statutes.BVergG2018.Thresholds
import AustrianLegalLean.Statutes.BVergG2018.Scope
import AustrianLegalLean.Statutes.BVergG2018.Estimation
import AustrianLegalLean.Statutes.BVergG2018.Lots

/-!
Fälle zu §§ 12 bis 16 BVergG 2018.

Ein Fall nennt die Auftragsart, die Auftraggeberkategorie mit ihrer Beleglage,
den Stichtag und den geschätzten Auftragswert als Intervall. Die Auswertung
liefert den Bereich nur dann als sicher, wenn er für jeden in Betracht
kommenden Schwellenwert und jeden Wert des Intervalls gleich lautet.
Andernfalls bleibt er offen; die offenen Schwellenwerte und die ungeklärte
Auftraggeberkategorie werden genannt.
-/

namespace AustrianLegalLean.BVergG2018

/-- Auftragsart nach § 12 Abs. 1. -/
inductive ContractKind where
  | supplies | services | works
  deriving BEq, DecidableEq, Repr

/-! Aussagen des Quellenmanifests (sources/manifest.json), Abschnitt BVergG 2018. -/

namespace Statement
  def z1Central := "bvergg2018.12.1.z1.central-supply-and-service-threshold"
  def z1Defence := "bvergg2018.12.1.z1.defence-ministry-restriction"
  def z2Social := "bvergg2018.12.1.z2.social-services-threshold"
  def z3Other := "bvergg2018.12.1.z3.other-supply-and-service-threshold"
  def z4Works := "bvergg2018.12.1.z4.works-threshold"
  def above := "bvergg2018.12.1.1.above-threshold-is-ober"
  def below := "bvergg2018.12.3.below-threshold-is-unter"
  def anm1_2020 := "bvergg2018.12.fn.anm1-2020"
  def anm1_2022 := "bvergg2018.12.fn.anm1-2022"
  def anm1_2024 := "bvergg2018.12.fn.anm1-2024"
  def anm1_2026 := "bvergg2018.12.fn.anm1-2026"
  def anm2_2020 := "bvergg2018.12.fn.anm2-2020"
  def anm2_2022 := "bvergg2018.12.fn.anm2-2022"
  def anm2_2024 := "bvergg2018.12.fn.anm2-2024"
  def anm2_2026 := "bvergg2018.12.fn.anm2-2026"
  def anm3_2020 := "bvergg2018.12.fn.anm3-2020"
  def anm3_2022 := "bvergg2018.12.fn.anm3-2022"
  def anm3_2024 := "bvergg2018.12.fn.anm3-2024"
  def anm3_2026 := "bvergg2018.12.fn.anm3-2026"
  def competitionCentral := "bvergg2018.12.2.z1.competitions-central-threshold"
  def competitionOther := "bvergg2018.12.2.z2.competitions-other-threshold"
  def totalWithoutVat := "bvergg2018.13.1.total-without-vat"
  def optionsExtensions := "bvergg2018.13.1.options-and-extensions"
  def relevantMoment := "bvergg2018.13.3.relevant-moment"
  def priorNotice := "bvergg2018.13.3.prior-notice"
  def noPriorNotice := "bvergg2018.13.3.no-prior-notice"
  def rentalShort := "bvergg2018.15.1.z1.short-term"
  def rentalLong := "bvergg2018.15.1.z2.long-term"
  def rentalOpen := "bvergg2018.15.1.z3.open-ended"
  def serviceShort := "bvergg2018.16.2.z1.short-term"
  def serviceLong := "bvergg2018.16.2.z2.long-term"
  def worksLotsAbove := "bvergg2018.14.3.works-lots-above"
  def worksLotException := "bvergg2018.14.3.works-small-lot-exception"
  def worksLotsBelow := "bvergg2018.14.4.works-lots-below"
  def supplyLotsAbove := "bvergg2018.15.4.supply-lots-above"
  def supplyLotException := "bvergg2018.15.4.supply-small-lot-exception"
  def supplyLotsBelow := "bvergg2018.15.5.supply-lots-below"
  def serviceLotsAbove := "bvergg2018.16.5.service-lots-above"
  def serviceLotException := "bvergg2018.16.5.service-small-lot-exception"
  def serviceLotsBelow := "bvergg2018.16.6.service-lots-below"
  def worksSmallUnter := "bvergg2018.14.3.works-small-lot-unter"
  def supplySmallUnter := "bvergg2018.15.4.supply-small-lot-unter"

  def lotSources : List String :=
    [worksLotsAbove, worksLotException, worksSmallUnter, worksLotsBelow, supplyLotsAbove,
      supplyLotException, supplySmallUnter, supplyLotsBelow, serviceLotsAbove, serviceLotException,
      serviceLotsBelow]

  def footnoteSources : List String :=
    [anm1_2020, anm1_2022, anm1_2024, anm1_2026, anm2_2020, anm2_2022, anm2_2024, anm2_2026,
      anm3_2020, anm3_2022, anm3_2024, anm3_2026]
end Statement

/-- Ein Vergabevorgang mit den festgestellten Tatsachen. -/
structure Case where
  id : String
  description : String
  kind : ContractKind
  /-- Beleglage zur Einstufung als Dienstleistung gemäß Anhang XVI (nur bei Dienstleistungen von Belang). -/
  socialServices : Evidence
  listedInAnnexIII : Evidence
  on : Date
  value : Interval
  deriving BEq, DecidableEq, Repr

/-- Schwellenwerte für Liefer- und Dienstleistungsaufträge nach der Beleglage
    zur Auftraggeberkategorie (§ 12 Abs. 1 Z 1 oder Z 3). -/
def supplyCandidates (annexIII : Evidence) (on : Date) : List Nat :=
  match annexIII with
  | .yes => [centralThreshold on]
  | .no => [otherThreshold on]
  | .unknown | .disputed => [centralThreshold on, otherThreshold on]

/-- Schwellenwerte für Dienstleistungsaufträge: Z 2 bei Anhang XVI, sonst Z 1 oder Z 3.
    Ist die Einstufung ungeklärt oder strittig, bleiben alle in Betracht. -/
def serviceCandidates (annexXVI annexIII : Evidence) (on : Date) : List Nat :=
  match annexXVI with
  | .yes => [socialServicesThreshold]
  | .no => supplyCandidates annexIII on
  | .unknown | .disputed => socialServicesThreshold :: supplyCandidates annexIII on

/-- Alle nach der Beleglage in Betracht kommenden Schwellenwerte eines Falls. -/
def candidateThresholds (c : Case) : List Nat :=
  match c.kind with
  | .works => [worksThreshold c.on]
  | .services => serviceCandidates c.socialServices c.listedInAnnexIII c.on
  | .supplies => supplyCandidates c.listedInAnnexIII c.on

/-- Auswertbar ist ein Fall mit einem Kalendertag ab dem Inkrafttreten des
    Gesetzes und einem Intervall, dessen Untergrenze die Obergrenze nicht übersteigt. -/
def Case.wellFormed (c : Case) : Bool := dateUsable c.on && c.value.valid

/-- Benennung der Mängel eines nicht auswertbaren Falls. -/
def Case.defects (c : Case) : List String :=
  dateDefects c.on ++
  (if c.value.valid then [] else ["Untergrenze des geschätzten Werts liegt über der Obergrenze"])

theorem candidates_nonempty (c : Case) : (candidateThresholds c).isEmpty = false := by
  simp only [candidateThresholds, serviceCandidates, supplyCandidates]
  cases c.kind <;> cases c.listedInAnnexIII <;> cases c.socialServices <;> simp

/-- Jeder in Betracht kommende Schwellenwert wird von der Untergrenze erreicht. -/
def allBelow (thresholds : List Nat) (value : Interval) : Bool :=
  thresholds.all fun t => t ≤ value.low

/-- Keiner der in Betracht kommenden Schwellenwerte wird von der Obergrenze erreicht. -/
def allAbove (thresholds : List Nat) (value : Interval) : Bool :=
  thresholds.all fun t => value.high < t

/-- Die Auftraggeberkategorie ist von Belang, wenn sie die in Betracht kommenden Schwellenwerte
    ändert: nicht bei Bauaufträgen und nicht bei Dienstleistungen gemäß Anhang XVI. -/
def annexIIIMatters (c : Case) : Bool :=
  candidateThresholds { c with listedInAnnexIII := .yes } != candidateThresholds { c with listedInAnnexIII := .no }

/-- Benennung der Lücken eines offenen Ergebnisses. -/
def openReason (c : Case) : List String :=
  ((candidateThresholds c).filter fun t => c.value.low < t).map
    (fun t => s!"Schwellenwert {t} Euro von der Untergrenze {c.value.low} Euro nicht sicher erreicht") ++
  (if c.value.low < c.value.high then
    [s!"Geschätzter Auftragswert nur zwischen {c.value.low} und {c.value.high} Euro belegt"] else []) ++
  (if annexIIIMatters c then
    match c.listedInAnnexIII with
    | .unknown => ["Auftraggeberkategorie nach Anhang III ungeklärt"]
    | .disputed => ["Auftraggeberkategorie nach Anhang III strittig"]
    | _ => []
  else []) ++
  (if c.kind == .services then
    match c.socialServices with
    | .unknown => ["Einstufung als Dienstleistung gemäß Anhang XVI ungeklärt"]
    | .disputed => ["Einstufung als Dienstleistung gemäß Anhang XVI strittig"]
    | _ => []
  else [])

/-- Auswertung: sicher oder offen mit benannten Lücken. Ein nicht auswertbarer
    Fall bleibt offen und nennt seine Mängel. -/
def assess (c : Case) : Finding Range :=
  if c.wellFormed = false then .open (String.intercalate "; " c.defects)
  else if (candidateThresholds c).isEmpty then .open "Kein Schwellenwert ermittelbar"
  else if allBelow (candidateThresholds c) c.value then .certain .ober
  else if allAbove (candidateThresholds c) c.value then .certain .unter
  else .open (String.intercalate "; " (openReason c))

theorem exists_not_of_all_false {α : Type} {p : α → Bool} : ∀ (l : List α),
    l.all p = false → ∃ x ∈ l, p x = false
  | [], h => by simp at h
  | a :: l, h => by
    by_cases pa : p a = true
    · obtain ⟨x, mem, px⟩ := exists_not_of_all_false l (by
        rw [List.all_cons, pa, Bool.true_and] at h
        exact h)
      exact ⟨x, List.mem_cons_of_mem _ mem, px⟩
    · exact ⟨a, List.mem_cons_self, by simpa using pa⟩

theorem allBelow_sound {thresholds value} (below : allBelow thresholds value = true)
    {t} (mem : t ∈ thresholds) {v} (low : value.low ≤ v) : range t v = .ober := by
  have := (List.all_eq_true.mp below) t mem
  simp only [allBelow, decide_eq_true_eq] at this
  rw [range_ober_iff]
  omega

theorem allAbove_sound {thresholds value} (above : allAbove thresholds value = true)
    {t} (mem : t ∈ thresholds) {v} (high : v ≤ value.high) : range t v = .unter := by
  have := (List.all_eq_true.mp above) t mem
  simp only [allAbove, decide_eq_true_eq] at this
  rw [range_unter_iff]
  omega

/-- Ein sicheres "Oberschwellenbereich" gilt für jeden in Betracht kommenden
    Schwellenwert und jeden Wert des Intervalls. -/
theorem assess_certain_ober_sound (c : Case) (assessed : assess c = .certain .ober)
    (t : Nat) (mem : t ∈ candidateThresholds c) (v : Nat) (low : c.value.low ≤ v) :
    range t v = .ober := by
  simp only [assess] at assessed
  split at assessed
  · simp at assessed
  split at assessed
  · simp at assessed
  split at assessed
  · rename_i below
    exact allBelow_sound below mem low
  split at assessed
  · simp at assessed
  · simp at assessed

/-- Ein sicheres "Unterschwellenbereich" gilt für jeden in Betracht kommenden
    Schwellenwert und jeden Wert des Intervalls. -/
theorem assess_certain_unter_sound (c : Case) (assessed : assess c = .certain .unter)
    (t : Nat) (mem : t ∈ candidateThresholds c) (v : Nat) (high : v ≤ c.value.high) :
    range t v = .unter := by
  simp only [assess] at assessed
  split at assessed
  · simp at assessed
  split at assessed
  · simp at assessed
  split at assessed
  · simp at assessed
  split at assessed
  · rename_i above
    exact allAbove_sound above mem high
  · simp at assessed

/-- Ein offenes Ergebnis hat einen Zeugen in jeder Richtung: einen
    Schwellenwert, den die Untergrenze nicht erreicht, und einen, den die
    Obergrenze erreicht. -/
theorem assess_open_witness (c : Case) (wellFormed : c.wellFormed = true)
    (assessed : assess c = .open reason) :
    ∃ t1 ∈ candidateThresholds c, ∃ t2 ∈ candidateThresholds c,
      range t1 c.value.low = .unter ∧ range t2 c.value.high = .ober := by
  simp only [assess] at assessed
  split at assessed
  · rename_i bad
    simp [wellFormed] at bad
  split at assessed
  · rename_i empty
    rw [candidates_nonempty c] at empty
    simp at empty
  split at assessed
  · simp at assessed
  split at assessed
  · simp at assessed
  rename_i notBelow notAbove
  have belowFalse : allBelow (candidateThresholds c) c.value = false := by
    simpa using notBelow
  have aboveFalse : allAbove (candidateThresholds c) c.value = false := by
    simpa using notAbove
  obtain ⟨t1, mem1, h1⟩ :=
    exists_not_of_all_false (p := fun t => t ≤ c.value.low) _ belowFalse
  obtain ⟨t2, mem2, h2⟩ :=
    exists_not_of_all_false (p := fun t => c.value.high < t) _ aboveFalse
  have low : ¬ t1 ≤ c.value.low := by simpa using h1
  have high : ¬ c.value.high < t2 := by simpa using h2
  refine ⟨t1, mem1, t2, mem2, ?_, ?_⟩
  · rw [range_unter_iff]
    omega
  · rw [range_ober_iff]
    omega

/-- Ein sicheres Ergebnis setzt einen auswertbaren Fall voraus: Kalendertag ab
    dem Inkrafttreten des Gesetzes und gültiges Intervall. -/
theorem assess_certain_wellFormed (c : Case) {r : Range} (assessed : assess c = .certain r) :
    c.wellFormed = true := by
  cases wf : c.wellFormed with
  | true => rfl
  | false => simp [assess, wf] at assessed

/-- Ein nicht auswertbarer Fall bleibt offen. -/
theorem assess_not_wellFormed (c : Case) (bad : c.wellFormed = false) : (assess c).isOpen = true := by
  simp [assess, bad, Finding.isOpen]

/-- Vollständigkeit der Auswertung, Oberschwellenbereich: "sicher ober" genau
    dann, wenn der Fall auswertbar ist und jeder in Betracht kommende
    Schwellenwert von jedem Wert des Intervalls erreicht wird. -/
theorem assess_certain_ober_iff (c : Case) :
    assess c = .certain .ober ↔
      c.wellFormed = true ∧ ∀ t ∈ candidateThresholds c, ∀ v, c.value.low ≤ v → v ≤ c.value.high →
        range t v = .ober := by
  constructor
  · intro assessed
    exact ⟨assess_certain_wellFormed c assessed,
      fun t mem v low _ => assess_certain_ober_sound c assessed t mem v low⟩
  · intro ⟨wf, all⟩
    have valid : c.value.low ≤ c.value.high := by
      simp only [Case.wellFormed, Bool.and_eq_true, Interval.valid, decide_eq_true_eq] at wf
      exact wf.2
    have below : allBelow (candidateThresholds c) c.value = true := by
      simp only [allBelow, List.all_eq_true, decide_eq_true_eq]
      intro t mem
      exact range_ober_iff.mp (all t mem c.value.low (Nat.le_refl _) valid)
    simp [assess, wf, candidates_nonempty c, below]

/-- Vollständigkeit der Auswertung, Unterschwellenbereich. -/
theorem assess_certain_unter_iff (c : Case) :
    assess c = .certain .unter ↔
      c.wellFormed = true ∧ ∀ t ∈ candidateThresholds c, ∀ v, c.value.low ≤ v → v ≤ c.value.high →
        range t v = .unter := by
  constructor
  · intro assessed
    exact ⟨assess_certain_wellFormed c assessed,
      fun t mem v _ high => assess_certain_unter_sound c assessed t mem v high⟩
  · intro ⟨wf, all⟩
    have valid : c.value.low ≤ c.value.high := by
      simp only [Case.wellFormed, Bool.and_eq_true, Interval.valid, decide_eq_true_eq] at wf
      exact wf.2
    have above : allAbove (candidateThresholds c) c.value = true := by
      simp only [allAbove, List.all_eq_true, decide_eq_true_eq]
      intro t mem
      exact range_unter_iff.mp (all t mem c.value.high valid (Nat.le_refl _))
    have notBelow : allBelow (candidateThresholds c) c.value = false := by
      cases h : allBelow (candidateThresholds c) c.value with
      | false => rfl
      | true =>
        have nonempty := candidates_nonempty c
        cases cands : candidateThresholds c with
        | nil => simp [cands] at nonempty
        | cons t rest =>
          have mem : t ∈ candidateThresholds c := by simp [cands]
          have ober := allBelow_sound h mem (Nat.le_refl c.value.low)
          have unter := all t mem c.value.low (Nat.le_refl _) valid
          exact absurd unter (by rw [ober]; decide)
    simp [assess, wf, candidates_nonempty c, above, notBelow]

/-- Stichtage der Fälle. -/
def today : Date := ⟨2026, 12, 10⟩
def mid2024 : Date := ⟨2024, 7, 1⟩
def in2019 : Date := ⟨2019, 6, 1⟩
def end2025 : Date := ⟨2025, 12, 31⟩
def start2026 : Date := ⟨2026, 1, 1⟩
def first2020 : Date := ⟨2020, 1, 1⟩
def end2021 : Date := ⟨2021, 12, 31⟩
def first2022 : Date := ⟨2022, 1, 1⟩

def exactly (v : Nat) : Interval := ⟨v, v⟩
def between (low high : Nat) : Interval := ⟨low, high⟩

def supplyCase (id description : String) (annexIII : Evidence) (on : Date) (value : Interval) : Case :=
  { id, description, kind := .supplies, socialServices := .no, listedInAnnexIII := annexIII, on, value }

def worksCase (id description : String) (on : Date) (value : Interval) : Case :=
  { id, description, kind := .works, socialServices := .no, listedInAnnexIII := .yes, on, value }

def serviceCase (id description : String) (annexIII : Evidence) (social : Evidence) (on : Date)
    (value : Interval) : Case :=
  { id, description, kind := .services, socialServices := social, listedInAnnexIII := annexIII, on, value }

/-- Fälle mit den aus dem Gesetzestext abgeleiteten Erwartungen. -/
def cases : List Case :=
  [
    supplyCase "Z1-2026-150k"
      "Lieferauftrag eines in Anhang III genannten Auftraggebers, geschätzter Wert 150 000 Euro, Stichtag 10.12.2026."
      .yes today (exactly 150000),
    supplyCase "Z1-2026-139999"
      "Dieselbe Auftragsart, 139 999 Euro: Ein Euro unter dem Schwellenwert von 140 000 Euro."
      .yes today (exactly 139999),
    supplyCase "Z1-2026-140k"
      "Genau 140 000 Euro: Der Schwellenwert wird mindestens erreicht."
      .yes today (exactly 140000),
    supplyCase "Z3-2026-216k"
      "Lieferauftrag eines übrigen Auftraggebers, genau 216 000 Euro."
      .no today (exactly 216000),
    supplyCase "Z3-2026-215999"
      "Lieferauftrag eines übrigen Auftraggebers, 215 999 Euro."
      .no today (exactly 215999),
    worksCase "B-2026-5404k"
      "Bauauftrag, genau 5 404 000 Euro am 10.12.2026." today (exactly 5404000),
    worksCase "B-2026-5403999"
      "Bauauftrag, 5 403 999 Euro am 10.12.2026." today (exactly 5403999),
    serviceCase "S-2026-750k" "Dienstleistungsauftrag gemäß Anhang XVI, genau 750 000 Euro." .unknown .yes today
      (exactly 750000),
    serviceCase "S-2026-749999" "Dienstleistungsauftrag gemäß Anhang XVI, 749 999 Euro." .unknown .yes today
      (exactly 749999),
    supplyCase "Z1-2024-141k"
      "Lieferauftrag eines in Anhang III genannten Auftraggebers, 141 000 Euro, Stichtag 1.7.2024 (Schwellenwert 143 000 Euro)."
      .yes mid2024 (exactly 141000),
    supplyCase "Z1-2026-141k"
      "Derselbe Auftrag am 10.12.2026: Der Schwellenwert beträgt nun 140 000 Euro."
      .yes today (exactly 141000),
    supplyCase "Z3-2024-217k"
      "Lieferauftrag eines übrigen Auftraggebers, 217 000 Euro, Stichtag 1.7.2024 (Schwellenwert 221 000 Euro)."
      .no mid2024 (exactly 217000),
    supplyCase "Z3-2026-217k"
      "Derselbe Auftrag am 10.12.2026: Der Schwellenwert beträgt nun 216 000 Euro."
      .no today (exactly 217000),
    supplyCase "Z1-2019-143500"
      "Lieferauftrag eines in Anhang III genannten Auftraggebers, 143 500 Euro, Stichtag 1.6.2019: Es gilt der Gesetzestext mit 144 000 Euro."
      .yes in2019 (exactly 143500),
    supplyCase "Z1-2019-144k"
      "Lieferauftrag eines in Anhang III genannten Auftraggebers, genau 144 000 Euro, Stichtag 1.6.2019."
      .yes in2019 (exactly 144000),
    supplyCase "Z1-2025-143k"
      "Genau 143 000 Euro am 31.12.2025: letzter Tag des Schwellenwerts von 143 000 Euro."
      .yes end2025 (exactly 143000),
    supplyCase "Z1-2026-143k"
      "Genau 143 000 Euro am 1.1.2026: neuer Schwellenwert 140 000 Euro."
      .yes start2026 (exactly 143000),
    supplyCase "Z?-2026-150k"
      "Lieferauftrag, 150 000 Euro, Auftraggeberkategorie nach Anhang III ungeklärt."
      .unknown today (exactly 150000),
    supplyCase "Z?-2026-220k"
      "Lieferauftrag, 220 000 Euro: Beide in Betracht kommenden Schwellenwerte sind erreicht."
      .unknown today (exactly 220000),
    supplyCase "Z?-2026-100k"
      "Lieferauftrag, 100 000 Euro: Keiner der in Betracht kommenden Schwellenwerte ist erreicht."
      .unknown today (exactly 100000),
    supplyCase "Z!-2026-150k"
      "Lieferauftrag, 150 000 Euro, Auftraggeberkategorie nach Anhang III strittig."
      .disputed today (exactly 150000),
    supplyCase "Z1-2026-135-145k"
      "Lieferauftrag eines in Anhang III genannten Auftraggebers, Wert nur zwischen 135 000 und 145 000 Euro geschätzt."
      .yes today (between 135000 145000),
    supplyCase "Z1-2026-150-160k"
      "Lieferauftrag eines in Anhang III genannten Auftraggebers, Wert zwischen 150 000 und 160 000 Euro geschätzt."
      .yes today (between 150000 160000),
    worksCase "B-2024-5538k" "Bauauftrag, genau 5 538 000 Euro am 1.7.2024." mid2024 (exactly 5538000),
    worksCase "B-2026-5300-5400k"
      "Bauauftrag am 10.12.2026, Wert zwischen 5 300 000 und 5 400 000 Euro geschätzt: unter 5 404 000 Euro."
      today (between 5300000 5400000),
    serviceCase "S?-2026-800k"
      "Dienstleistung gemäß Anhang XVI, 800 000 Euro: Für sie gilt unabhängig von der Auftraggeberkategorie 750 000 Euro."
      .disputed .yes today (exactly 800000),
    serviceCase "D?-2026-150k"
      "Übriger Dienstleistungsauftrag, 150 000 Euro, Auftraggeberkategorie nach Anhang III ungeklärt."
      .unknown .no today (exactly 150000),
    supplyCase "Z1-2020-139k"
      "Genau 139 000 Euro am 1.1.2020: erster Tag des Schwellenwerts gemäß BGBl. II Nr. 358/2019."
      .yes first2020 (exactly 139000),
    supplyCase "Z3-2020-214k"
      "Lieferauftrag eines übrigen Auftraggebers, genau 214 000 Euro am 1.1.2020."
      .no first2020 (exactly 214000),
    worksCase "B-2020-5350k" "Bauauftrag, genau 5 350 000 Euro am 1.1.2020." first2020 (exactly 5350000),
    supplyCase "Z1-2021-139500"
      "Genau 139 500 Euro am 31.12.2021: über dem Schwellenwert von 139 000 Euro (BGBl. II Nr. 358/2019)."
      .yes end2021 (exactly 139500),
    supplyCase "Z1-2022-140k"
      "Genau 140 000 Euro am 1.1.2022: erster Tag des Schwellenwerts gemäß BGBl. II Nr. 560/2021."
      .yes first2022 (exactly 140000),
    supplyCase "Z1-2022-139500"
      "Derselbe Auftrag mit 139 500 Euro am 1.1.2022: unter dem neuen Schwellenwert von 140 000 Euro."
      .yes first2022 (exactly 139500),
    supplyCase "Z3-2022-215k"
      "Lieferauftrag eines übrigen Auftraggebers, genau 215 000 Euro am 1.1.2022."
      .no first2022 (exactly 215000),
    worksCase "B-2022-5382k" "Bauauftrag, genau 5 382 000 Euro am 1.1.2022." first2022 (exactly 5382000),
    serviceCase "SXVI?-2026-300k"
      "Dienstleistungsauftrag eines übrigen Auftraggebers, 300 000 Euro, Einstufung gemäß Anhang XVI ungeklärt: 216 000 Euro sind erreicht, 750 000 Euro nicht."
      .no .unknown today (exactly 300000)
  ]

/-- Aus dem Gesetzestext abgeleitete Erwartungen in der Reihenfolge der Fälle. -/
def expected : List (Finding Range) :=
  [.certain .ober, .certain .unter, .certain .ober, .certain .ober, .certain .unter, .certain .ober,
    .certain .unter, .certain .ober, .certain .unter, .certain .unter, .certain .ober, .certain .unter,
    .certain .ober, .certain .unter, .certain .ober, .certain .ober, .certain .ober, .open "",
    .certain .ober, .certain .unter, .open "", .open "", .certain .ober, .certain .ober,
    .certain .unter, .certain .ober, .open "",
    .certain .ober, .certain .ober, .certain .ober, .certain .ober, .certain .ober, .certain .unter,
    .certain .ober, .certain .ober, .open ""]

/-- Ergebnisse der Fallauswertung in der Reihenfolge der Fälle. -/
def outcomes : List (Finding Range) := cases.map assess

/-- Alle Fälle liefern die aus dem Gesetzestext abgeleitete Bereichsbestimmung.
    Bei offenen Ergebnissen ist nur die Offenheit, nicht der Wortlaut der
    Benennung Teil der Erwartung. -/
theorem cases_checked : outcomes.map (·.replaceOpen) = expected := by decide

/-- 31 Fälle sind sicher entschieden, davon 21 im Oberschwellenbereich und 10 im
    Unterschwellenbereich; 5 bleiben aus Benennung der Beleglage offen. -/
theorem cases_mixed : outcomes.length = 36 ∧ (outcomes.filter Finding.isOpen).length = 5 ∧
    (outcomes.filter fun f => f.certain? .ober).length = 21 ∧
    (outcomes.filter fun f => f.certain? .unter).length = 10 := by decide

/-- Jeder Fall ist auswertbar. -/
theorem cases_wellFormed : cases.all Case.wellFormed = true := by decide

theorem cases_ids_unique : (cases.map (·.id)).eraseDups.length = cases.length := by decide

/-! Die Auftraggeberkategorie steht nur dann unter den Gründen, wenn es auf sie ankommt. -/

private def openAnnexIII (kind : ContractKind) (social : Evidence) : Case :=
  ⟨"", "", kind, social, .unknown, ⟨2026, 3, 1⟩, between 100000 6000000⟩

private def namesAnnexIII (c : Case) : Bool :=
  (openReason c).contains "Auftraggeberkategorie nach Anhang III ungeklärt"

#guard (assess (openAnnexIII .works .no)).isOpen
#guard !namesAnnexIII (openAnnexIII .works .no)
#guard !namesAnnexIII (openAnnexIII .services .yes)
#guard namesAnnexIII (openAnnexIII .services .no)
#guard namesAnnexIII (openAnnexIII .services .unknown)
#guard namesAnnexIII (openAnnexIII .supplies .no)

end AustrianLegalLean.BVergG2018
