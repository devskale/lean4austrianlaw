import AustrianLegalLean.Core

/-!
§ 29 Abs. 1 Z 3, Abs. 3 und Abs. 4 sowie § 49k Abs. 4 MRG – Mindestbefristung.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026 (`NOR40273695` zu § 29,
`NOR40273697` zu § 49k) und die bis 31.12.2025 geltende Fassung des § 29 (`NOR40105102`).

Beantwortet wird eine Frage: Endet der Mietvertrag mit Ablauf der vereinbarten Zeit,
oder gilt er als auf unbestimmte Zeit abgeschlossen? Dass § 29 MRG auf den Vertrag
anzuwenden ist (§ 1 MRG), ist eine Fallfeststellung.
-/

namespace AustrianLegalLean

/-- Wahrheitswerte, die nach der Beleglage in Betracht kommen. -/
def Evidence.options : Evidence → List Bool
  | .yes => [true]
  | .no => [false]
  | .unknown | .disputed => [true, false]

def Evidence.settled : Evidence → Bool
  | .yes | .no => true
  | .unknown | .disputed => false

namespace MRG

/-- § 49k Abs. 4: erster Tag, für dessen Vereinbarungen die neue Fassung des § 29 gilt.

    Wortlaut [mrg.49k.4.new-law]: „ist auf Mietverträge anzuwenden, die nach dem 31. Dezember
      2025 geschlossen oder vertraglich oder gesetzlich erneuert werden“
    Wortlaut [mrg.49k.4.old-law]: „für vor dem 1. Jänner 2026 vereinbarte Befristungen bleibt
      die bisherige Rechtslage weiter anwendbar“ -/
def reformDate : Date := ⟨2026, 1, 1⟩

/-- Beginn der älteren codierten Fassung des § 29; davor liegende Vereinbarungen sind nicht codiert. -/
def coveredFrom : Date := ⟨2009, 4, 1⟩

def newLaw (agreedOn : Date) : Bool := reformDate.le agreedOn

/-- Mindestdauer bei Wohnungen in vollen Monaten, für die erste Befristung und jede
    vertragliche Verlängerung.

    Wortlaut [mrg.29.1.z3.b.minimum]: „bei Wohnungen die ursprünglich vereinbarte Vertragsdauer
      oder die Verlängerung der Vertragsdauer (Abs. 4) jeweils mindestens fünf Jahre oder, sofern
      der Vermieter zum Zeitpunkt der Befristung kein Unternehmer im Sinn des
      Konsumentenschutzgesetzes, BGBl. Nr. 140/1979, in der jeweils geltenden Fassung war,
      mindestens drei Jahre beträgt“
    Wortlaut [mrg2009.29.1.z3.b.minimum]: „bei Wohnungen die ursprünglich vereinbarte
      Vertragsdauer oder die Verlängerung der Vertragsdauer (Abs. 4) jeweils mindestens drei Jahre
      beträgt“
    Wortlaut [mrg.29.4.renewal]: „Nach Abs. 1 Z 3 befristete Mietverträge können schriftlich
      beliebig oft um jede – bei Wohnungen jedoch fünf Jahre oder, sofern der Vermieter kein
      Unternehmer im Sinn des Konsumentenschutzgesetzes ist, drei Jahre jeweils nicht
      unterschreitende – Vertragsdauer erneuert werden.“ -/
def minimumMonths (agreedOn : Date) (entrepreneur : Bool) : Nat :=
  if newLaw agreedOn && entrepreneur then 60 else 36

/-- Schicksal des Vertrags am Ende der vereinbarten Zeit. -/
inductive TermEffect where
  /-- Die Befristung ist durchsetzbar, der Vertrag endet durch Zeitablauf. -/
  | expires
  /-- Der Vertrag gilt als auf unbestimmte Zeit abgeschlossen oder erneuert. -/
  | indefinite
  deriving BEq, DecidableEq, Repr

/-- Geklärter Sachverhalt. -/
structure LeaseFacts where
  /-- Schriftlich vereinbart, dass der Vertrag durch Zeitablauf erlischt. -/
  written : Bool
  dwelling : Bool
  /-- Vermieter bei Vereinbarung der Befristung Unternehmer im Sinn des KSchG. -/
  entrepreneur : Bool
  agreedOn : Date
  months : Nat
  deriving BEq, DecidableEq, Repr

/-- § 29 Abs. 1 Z 3 und Abs. 3 lit. a.

    Wortlaut [mrg.29.1.z3.expiry]: „durch Ablauf der vereinbarten Vertragsdauer, jedoch nur wenn“
    Wortlaut [mrg.29.1.z3.a.written]: „im Haupt- oder Untermietvertrag schriftlich vereinbart
      wurde, dass er durch den Ablauf der bedungenen Zeit erlischt“
    Wortlaut [mrg.29.3.a.indefinite]: „Mietverträge auf bestimmte Zeit, deren Ablauf wegen eines
      Verstoßes gegen die Regelungen des Abs. 1 Z 3 oder des Abs. 4 nicht durchgesetzt werden kann,
      gelten als auf unbestimmte Zeit abgeschlossen oder erneuert.“ -/
def effect (f : LeaseFacts) : TermEffect :=
  if f.written && (!f.dwelling || decide (minimumMonths f.agreedOn f.entrepreneur ≤ f.months)) then
    .expires
  else .indefinite

theorem effect_expires_iff (f : LeaseFacts) :
    effect f = .expires ↔
      f.written = true ∧ (f.dwelling = true → minimumMonths f.agreedOn f.entrepreneur ≤ f.months) := by
  cases hw : f.written <;> cases hd : f.dwelling <;> simp [effect, hw, hd]

theorem effect_indefinite_iff (f : LeaseFacts) : effect f = .indefinite ↔ effect f ≠ .expires := by
  cases effect f <;> simp

/-- Bis 31.12.2025 kommt es nicht darauf an, ob der Vermieter Unternehmer ist. -/
theorem old_law_three_years {agreedOn : Date} (old : newLaw agreedOn = false) (entrepreneur : Bool) :
    minimumMonths agreedOn entrepreneur = 36 := by
  simp [minimumMonths, old]

theorem new_law_minimum {agreedOn : Date} (new : newLaw agreedOn = true) (entrepreneur : Bool) :
    minimumMonths agreedOn entrepreneur = if entrepreneur then 60 else 36 := by
  cases entrepreneur <;> simp [minimumMonths, new]

/-- Der Übergang hat keine Lücke: Ein gültiger Tag liegt entweder nach dem 31.12.2025
    oder nicht nach ihm, und genau im ersten Fall gilt das neue Recht. -/
theorem transition_exact {agreedOn : Date} (valid : agreedOn.valid = true) :
    newLaw agreedOn = true ↔ agreedOn.le ⟨2025, 12, 31⟩ = false := by
  have v : ((1 ≤ agreedOn.month ∧ agreedOn.month ≤ 12) ∧ 1 ≤ agreedOn.day) ∧ agreedOn.day ≤ 31 := by
    simpa [Date.valid] using valid
  simp only [newLaw, reformDate, Date.le, Date.ordinal, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- Fünf Jahre genügen bei Schriftform immer. -/
theorem five_years_suffice (f : LeaseFacts) (written : f.written = true) (long : 60 ≤ f.months) :
    effect f = .expires := by
  rw [effect_expires_iff]
  refine ⟨written, fun _ => ?_⟩
  simp only [minimumMonths]
  split <;> omega

/-- Unter drei Jahren ist die Befristung einer Wohnung nie durchsetzbar. -/
theorem under_three_years_never (f : LeaseFacts) (dwelling : f.dwelling = true)
    (short : f.months < 36) : effect f = .indefinite := by
  rw [effect_indefinite_iff, Ne, effect_expires_iff]
  intro h
  have := h.2 dwelling
  simp only [minimumMonths] at this
  split at this <;> omega

/-- Ob der Vermieter Unternehmer ist, entscheidet genau dann, wenn eine Wohnung nach dem
    31.12.2025 schriftlich auf mindestens drei und weniger als fünf Jahre vermietet wird. -/
theorem entrepreneur_decisive_iff (f : LeaseFacts) :
    effect { f with entrepreneur := true } ≠ effect { f with entrepreneur := false } ↔
      f.written = true ∧ f.dwelling = true ∧ newLaw f.agreedOn = true ∧ 36 ≤ f.months ∧ f.months < 60 := by
  cases hw : f.written <;> cases hd : f.dwelling <;> cases hn : newLaw f.agreedOn <;>
    simp [effect, minimumMonths, hw, hd, hn]
  by_cases h1 : 60 ≤ f.months <;> by_cases h2 : 36 ≤ f.months <;> simp [h1, h2] <;> omega

/-- § 29 Abs. 3 lit. b: Dauer der einmaligen gesetzlichen Erneuerung, wenn der wirksam
    befristete Vertrag nach Ablauf weder verlängert noch aufgelöst wird. Maßgeblich ist hier
    der Tag der Erneuerung (Lesart, siehe Review-Bogen L16).

    Wortlaut [mrg.29.3.b.statutory-renewal]: „gelten einmalig als auf fünf Jahre oder, sofern der
      Vermieter kein Unternehmer im Sinn des Konsumentenschutzgesetzes ist, als auf drei Jahre
      erneuert“
    Wortlaut [mrg2009.29.3.b.statutory-renewal]: „gelten einmalig als auf drei Jahre erneuert“ -/
def statutoryRenewalMonths (renewedOn : Date) (entrepreneur : Bool) : Nat :=
  if newLaw renewedOn then (if entrepreneur then 60 else 36) else 36

/-- Die gesetzliche Erneuerung dauert so lange wie die Mindestfrist einer am selben Tag
    vereinbarten Befristung. -/
theorem statutory_renewal_eq_minimum (on : Date) (entrepreneur : Bool) :
    statutoryRenewalMonths on entrepreneur = minimumMonths on entrepreneur := by
  cases h : newLaw on <;> cases entrepreneur <;> simp [statutoryRenewalMonths, minimumMonths, h]

/-- Ein Mietfall mit Beleglage. -/
structure LeaseCase where
  id : String
  description : String
  /-- § 29 MRG ist auf den Vertrag anzuwenden (§ 1 MRG). -/
  applies : Evidence := .yes
  written : Evidence := .yes
  dwelling : Evidence := .yes
  entrepreneur : Evidence
  /-- Tag, an dem die Befristung vereinbart wurde (Abschluss oder Verlängerung). -/
  agreedOn : Date
  /-- Vereinbarte Dauer in vollen Monaten. -/
  months : Nat
  deriving BEq, DecidableEq, Repr

def LeaseCase.defects (c : LeaseCase) : List String :=
  (if c.applies != .yes then ["Anwendbarkeit des § 29 MRG (§ 1 MRG) nicht festgestellt"] else []) ++
  (if !c.agreedOn.calendar then ["Tag der Vereinbarung ist kein Kalendertag"]
   else if !coveredFrom.le c.agreedOn then ["Vereinbarungen vor dem 1.4.2009 sind nicht codiert"] else []) ++
  (if c.months == 0 then ["vereinbarte Dauer fehlt"] else [])

def LeaseCase.usable (c : LeaseCase) : Bool := c.defects.isEmpty

/-- Alle Sachverhalte, die mit der Beleglage vereinbar sind. -/
def completions (c : LeaseCase) : List LeaseFacts :=
  c.written.options.flatMap fun written => c.dwelling.options.flatMap fun dwelling =>
    c.entrepreneur.options.map fun entrepreneur =>
      { written, dwelling, entrepreneur, agreedOn := c.agreedOn, months := c.months }

/-- Wirkungen bei festgelegter Beleglage; zeigt, welche offene Tatsache das Ergebnis ändert. -/
def effects (c : LeaseCase) : List TermEffect := (completions c).map effect

def openFacts (c : LeaseCase) : List String :=
  (if !c.written.settled && effects { c with written := .yes } != effects { c with written := .no } then
    ["Schriftform der Befristung"] else []) ++
  (if !c.dwelling.settled && effects { c with dwelling := .yes } != effects { c with dwelling := .no } then
    ["Mietgegenstand eine Wohnung oder nicht"] else []) ++
  (if !c.entrepreneur.settled &&
      effects { c with entrepreneur := .yes } != effects { c with entrepreneur := .no } then
    ["Vermieter Unternehmer im Sinn des KSchG oder nicht"] else [])

/-- Sicher ist ein Ergebnis nur, wenn jeder vereinbare Sachverhalt dazu führt. -/
def assessLease (c : LeaseCase) : Finding TermEffect :=
  if c.usable = false then .open (String.intercalate "; " c.defects)
  else if (completions c).all fun f => decide (effect f = .expires) then .certain .expires
  else if (completions c).all fun f => decide (effect f = .indefinite) then .certain .indefinite
  else .open (String.intercalate "; " (openFacts c))

/-- Ein sicheres Ergebnis gilt für jeden mit der Beleglage vereinbaren Sachverhalt. -/
theorem assessLease_sound (c : LeaseCase) {r : TermEffect} (finding : assessLease c = .certain r)
    (f : LeaseFacts) (mem : f ∈ completions c) : effect f = r := by
  simp only [assessLease] at finding
  split at finding
  · simp at finding
  split at finding
  · rename_i all
    cases finding
    simpa using (List.all_eq_true.mp all) f mem
  split at finding
  · rename_i all
    cases finding
    simpa using (List.all_eq_true.mp all) f mem
  · simp at finding

theorem assessLease_usable (c : LeaseCase) {r : TermEffect} (finding : assessLease c = .certain r) :
    c.usable = true := by
  cases h : c.usable with
  | true => rfl
  | false => simp [assessLease, h] at finding

/-- "Offen" ist bei einem auswertbaren Fall nie zu vorsichtig: Es gibt vereinbare
    Sachverhalte mit beiden Ergebnissen. -/
theorem assessLease_open_witness (c : LeaseCase) (usable : c.usable = true) {reason : String}
    (finding : assessLease c = .open reason) :
    (∃ f ∈ completions c, effect f = .expires) ∧ (∃ f ∈ completions c, effect f = .indefinite) := by
  simp only [assessLease, usable] at finding
  split at finding
  · simp at *
  split at finding
  · simp at finding
  rename_i notExpires
  split at finding
  · simp at finding
  rename_i notIndefinite
  simp only [List.all_eq_true, decide_eq_true_eq, Classical.not_forall] at notExpires notIndefinite
  obtain ⟨f, hf, ef⟩ := notExpires
  obtain ⟨g, hg, eg⟩ := notIndefinite
  refine ⟨⟨g, hg, ?_⟩, ⟨f, hf, (effect_indefinite_iff f).mpr ef⟩⟩
  cases h : effect g with
  | expires => rfl
  | indefinite => exact absurd h eg

/-- Grenzfälle um 36 und 60 Monate, um den 31.12.2025 und zu jeder offenen Tatsache. -/
def leaseCases : List LeaseCase :=
  [ { id := "M-U-2026-60", entrepreneur := .yes, agreedOn := ⟨2026, 1, 1⟩, months := 60,
      description := "Wohnung, Vermieter ist Unternehmer, am 1.1.2026 auf genau fünf Jahre befristet." },
    { id := "M-U-2026-59", entrepreneur := .yes, agreedOn := ⟨2026, 1, 1⟩, months := 59,
      description := "Wie zuvor, einen Monat kürzer." },
    { id := "M-U-2026-36", entrepreneur := .yes, agreedOn := ⟨2026, 1, 1⟩, months := 36,
      description := "Wohnung, Vermieter ist Unternehmer, am 1.1.2026 auf drei Jahre befristet." },
    { id := "M-U-2025-36", entrepreneur := .yes, agreedOn := ⟨2025, 12, 31⟩, months := 36,
      description := "Derselbe Vertrag, einen Tag früher vereinbart: Es gilt die bisherige Rechtslage." },
    { id := "M-P-2026-36", entrepreneur := .no, agreedOn := ⟨2026, 3, 15⟩, months := 36,
      description := "Wohnung, Vermieter ist kein Unternehmer, auf genau drei Jahre befristet." },
    { id := "M-P-2026-35", entrepreneur := .no, agreedOn := ⟨2026, 3, 15⟩, months := 35,
      description := "Wie zuvor, einen Monat kürzer." },
    { id := "M-U-2026-verl-36", entrepreneur := .yes, agreedOn := ⟨2026, 9, 1⟩, months := 36,
      description := "Wohnungsmiete aus 2023, am 1.9.2026 vertraglich um drei Jahre verlängert; Vermieter ist Unternehmer." },
    { id := "M-U?-2026-48", entrepreneur := .unknown, agreedOn := ⟨2026, 6, 1⟩, months := 48,
      description := "Wohnung auf vier Jahre; ob der Vermieter Unternehmer ist, ist ungeklärt." },
    { id := "M-U?-2026-60", entrepreneur := .disputed, agreedOn := ⟨2026, 6, 1⟩, months := 60,
      description := "Wohnung auf fünf Jahre; die Unternehmereigenschaft ist strittig, aber ohne Belang." },
    { id := "M-U?-2026-24", entrepreneur := .unknown, agreedOn := ⟨2026, 6, 1⟩, months := 24,
      description := "Wohnung auf zwei Jahre; die Unternehmereigenschaft ist ungeklärt, aber ohne Belang." },
    { id := "M-U?-2024-36", entrepreneur := .unknown, agreedOn := ⟨2024, 5, 1⟩, months := 36,
      description := "Wohnung, 2024 auf drei Jahre befristet; die Unternehmereigenschaft spielte damals keine Rolle." },
    { id := "M-mdl-2026-60", written := .no, entrepreneur := .no, agreedOn := ⟨2026, 6, 1⟩, months := 60,
      description := "Wohnung auf fünf Jahre, die Befristung ist nur mündlich vereinbart." },
    { id := "M-S?-2026-60", written := .disputed, entrepreneur := .no, agreedOn := ⟨2026, 6, 1⟩, months := 60,
      description := "Wohnung auf fünf Jahre, die Schriftform ist strittig." },
    { id := "M-G-2026-12", dwelling := .no, entrepreneur := .yes, agreedOn := ⟨2026, 6, 1⟩, months := 12,
      description := "Geschäftslokal auf ein Jahr: Für Geschäftsräume gibt es keine Mindestdauer." },
    { id := "M-W?-2026-24", dwelling := .disputed, entrepreneur := .yes, agreedOn := ⟨2026, 6, 1⟩, months := 24,
      description := "Zwei Jahre; strittig ist, ob eine Wohnung oder ein Geschäftsraum vermietet ist." },
    { id := "M-A?-2026-24", applies := .unknown, entrepreneur := .no, agreedOn := ⟨2026, 6, 1⟩, months := 24,
      description := "Wohnung, vielleicht in einem Haus mit nur zwei Wohnungen (§ 1 Abs. 2 Z 5): Ob § 29 gilt, ist ungeklärt." },
    { id := "M-U-2008-36", entrepreneur := .yes, agreedOn := ⟨2008, 5, 1⟩, months := 36,
      description := "Befristung aus 2008: Diese Fassung ist nicht codiert." } ]

namespace Statement
  def expiry := "mrg.29.1.z3.expiry"
  def written := "mrg.29.1.z3.a.written"
  def minimum := "mrg.29.1.z3.b.minimum"
  def oldMinimum := "mrg2009.29.1.z3.b.minimum"
  def indefinite := "mrg.29.3.a.indefinite"
  def statutoryRenewal := "mrg.29.3.b.statutory-renewal"
  def oldStatutoryRenewal := "mrg2009.29.3.b.statutory-renewal"
  def renewal := "mrg.29.4.renewal"
  def newLaw := "mrg.49k.4.new-law"
  def oldLaw := "mrg.49k.4.old-law"
end Statement

/-- Quellen eines Falls: Grundregel, Mindestdauer der anwendbaren Fassung und Übergangsrecht. -/
def leaseSources (c : LeaseCase) : List String :=
  [Statement.expiry, Statement.written, Statement.indefinite] ++
  (if newLaw c.agreedOn then [Statement.minimum, Statement.renewal, Statement.newLaw]
   else [Statement.oldMinimum, Statement.oldLaw])

/-- Aus dem Gesetzestext abgeleitete Erwartungen, offene Ergebnisse ohne ihre Benennung. -/
def leaseExpected : List (Finding TermEffect) :=
  [.certain .expires, .certain .indefinite, .certain .indefinite, .certain .expires, .certain .expires,
   .certain .indefinite, .certain .indefinite, .open "", .certain .expires, .certain .indefinite,
   .certain .expires, .certain .indefinite, .open "", .certain .expires, .open "", .open "", .open ""]

theorem lease_cases_checked : (leaseCases.map fun c => (assessLease c).replaceOpen) = leaseExpected := by
  decide

theorem lease_cases_ids_unique : (leaseCases.map (·.id)).eraseDups = leaseCases.map (·.id) := by
  decide

end MRG
end AustrianLegalLean
