import AustrianLegalLean.Analysis.Report

/-!
Daten für den Befristungsrechner der Website (§ 29 MRG).

Der Rechner im Browser sucht den Zeitraum, in dem die Befristung vereinbart wurde, und vergleicht
die Dauer mit den Mindestfristen, die Lean hier ausgibt. Dass es auf den Tag nur über seinen
Zeitraum ankommt, zeigt `assessLease_period`. Die Umsetzung in JavaScript ist nicht bewiesen; der
Gesamtlauf vergleicht sie samt der Begründung offener Ergebnisse an den Prüffällen (`probes`) mit
`assessLease`.
-/

namespace AustrianLegalLean.Mietrechner

open AustrianLegalLean AustrianLegalLean.MRG AustrianLegalLean.Report AustrianLegalLean.Report.Json

/-- Beginn des Zeitraums, in den der Tag der Vereinbarung fällt. -/
def periodStart (agreedOn : Date) : Date := if newLaw agreedOn then reformDate else coveredFrom

theorem newLaw_periodStart (agreedOn : Date) : newLaw (periodStart agreedOn) = newLaw agreedOn := by
  cases h : newLaw agreedOn <;> simp only [periodStart, h] <;> decide

theorem effects_period (c : LeaseCase) : effects { c with agreedOn := periodStart c.agreedOn } = effects c := by
  simp [effects, completions, effect, minimumMonths, newLaw_periodStart, List.map_flatMap,
    Function.comp_def]

theorem periodStart_usable (agreedOn : Date) :
    (periodStart agreedOn).calendar = true ∧ coveredFrom.le (periodStart agreedOn) = true := by
  cases h : newLaw agreedOn <;> simp only [periodStart, h] <;> decide

theorem all_effects (c : LeaseCase) (r : TermEffect) :
    ((completions c).all fun f => decide (effect f = r)) = (effects c).all fun e => decide (e = r) := by
  simp [effects, List.all_map, Function.comp_def]

/-- Das Ergebnis hängt vom Tag der Vereinbarung nur über seinen Zeitraum ab. -/
theorem assessLease_period (c : LeaseCase) (usable : c.usable = true) {r : TermEffect} :
    assessLease { c with agreedOn := periodStart c.agreedOn } = .certain r ↔ assessLease c = .certain r := by
  have start : LeaseCase.usable { c with agreedOn := periodStart c.agreedOn } = true := by
    obtain ⟨calendar, covered⟩ := periodStart_usable c.agreedOn
    simp only [LeaseCase.usable, LeaseCase.defects, List.isEmpty_iff, List.append_eq_nil_iff] at usable ⊢
    exact ⟨⟨usable.1.1, by simp [calendar, covered]⟩, usable.2⟩
  simp only [assessLease, start, usable, all_effects, effects_period]
  split
  · simp
  split
  · simp
  split <;> simp

def periods : List Date := [coveredFrom, reformDate]

def periodJson (start : Date) : String :=
  obj [("from", str start.render),
    ("minimumMonths", obj [("entrepreneur", num (minimumMonths start true)),
      ("other", num (minimumMonths start false))]),
    ("sources", strings (leaseSources
      { id := "", description := "", entrepreneur := .unknown, agreedOn := start, months := 1 }))]

def dataJson : String :=
  obj [("fassungVom", str pinnedFassungVom), ("periods", arrayOf periodJson periods)]

/-- Anfang und Ende beider Zeiträume, Tage dazwischen und unbrauchbare Angaben. -/
def probeDates : List Date :=
  [⟨2009, 3, 31⟩, ⟨2009, 4, 1⟩, ⟨2017, 6, 15⟩, ⟨2025, 2, 29⟩, ⟨2025, 12, 31⟩, ⟨2026, 1, 1⟩, ⟨2026, 9, 31⟩,
    ⟨2026, 12, 21⟩, ⟨2028, 2, 29⟩]

/-- Dauern um beide Mindestfristen und die Ränder. -/
def probeMonths : List Nat := [0, 1, 12, 35, 36, 37, 48, 59, 60, 61, 120]

def evidences : List Evidence := [.yes, .no, .unknown, .disputed]

def probes : List LeaseCase :=
  evidences.flatMap fun written => evidences.flatMap fun dwelling => evidences.flatMap fun entrepreneur =>
    probeDates.flatMap fun agreedOn => probeMonths.map fun months =>
      { id := "", description := "", written, dwelling, entrepreneur, agreedOn, months }

def probeJson (c : LeaseCase) : String :=
  obj ([("written", str (tagEvidence c.written)), ("dwelling", str (tagEvidence c.dwelling)),
      ("entrepreneur", str (tagEvidence c.entrepreneur)), ("agreedOn", str c.agreedOn.render),
      ("months", num c.months)] ++
    (match assessLease c with
      | .certain .expires => [("expected", str "expires")]
      | .certain .indefinite => [("expected", str "indefinite")]
      | .open reason => if c.usable then [("expected", str "open"), ("reason", str reason)]
          else [("expected", str "invalid")]))

def json : String := obj [("data", dataJson), ("probes", arrayOf probeJson probes)]

end AustrianLegalLean.Mietrechner
