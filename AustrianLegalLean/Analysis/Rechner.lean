import AustrianLegalLean.Analysis.Report

/-!
Daten für den Schwellenwert-Rechner der Website.

Der Rechner im Browser sucht nur den Zeitraum des Stichtags und vergleicht den Wert mit den
Beträgen, die Lean hier für jede Auftragslage ausgibt. Zwei Sätze rechtfertigen das:
`candidates_constant` zeigt, dass die in Betracht kommenden Schwellenwerte eines Stichtags die
seines Zeitraums sind, `labelled_amounts`, dass die Bezeichnung nach Ziffern keinen Betrag ändert.
Die Umsetzung in JavaScript ist nicht bewiesen; der Gesamtlauf vergleicht sie an den Prüffällen
(`probes`) mit `assess`.
-/

namespace AustrianLegalLean.Rechner

open AustrianLegalLean AustrianLegalLean.BVergG2018 AustrianLegalLean.Report AustrianLegalLean.Report.Json

/-- Beginn des Zeitraums, in den ein Stichtag fällt: letzte Änderung der Beträge oder Inkrafttreten. -/
def periodStart (on : Date) : Date :=
  (((kundmachungen.filter fun row => row.validFrom.le on).getLast?).map (·.validFrom)).getD entryIntoForce

theorem thresholds_constant (on : Date) :
    centralThreshold (periodStart on) = centralThreshold on ∧ otherThreshold (periodStart on) = otherThreshold on ∧
      worksThreshold (periodStart on) = worksThreshold on := by
  cases h20 : Date.le ⟨2020, 1, 1⟩ on <;> cases h22 : Date.le ⟨2022, 1, 1⟩ on <;>
    cases h24 : Date.le ⟨2024, 1, 1⟩ on <;> cases h26 : Date.le ⟨2026, 1, 1⟩ on <;>
    simp only [periodStart, kundmachungen, centralThreshold, otherThreshold, worksThreshold, lookup, lookupFun,
      List.map, List.filter, List.foldl, h20, h22, h24, h26] <;> decide

/-- Die Schwellenwerte eines Falls hängen vom Stichtag nur über seinen Zeitraum ab. -/
theorem candidates_constant (c : Case) :
    candidateThresholds { c with on := periodStart c.on } = candidateThresholds c := by
  obtain ⟨central, other, works⟩ := thresholds_constant c.on
  simp only [candidateThresholds, serviceCandidates, supplyCandidates, central, other, works]

/-- Ein in Betracht kommender Schwellenwert mit seiner Ziffer in § 12 Abs. 1 und seinen Quellen. -/
structure Candidate where
  ziffer : Nat
  amount : Nat
  sources : List String

def supplyLabelled (annexIII : Evidence) (on : Date) : List Candidate :=
  let z1 := { ziffer := 1, amount := centralThreshold on, sources := Statement.z1Central :: thresholdSources 0 on }
  let z3 := { ziffer := 3, amount := otherThreshold on, sources := Statement.z3Other :: thresholdSources 1 on }
  match annexIII with
  | .yes => [z1]
  | .no => [z3]
  | .unknown | .disputed => [z1, z3]

def labelled (c : Case) : List Candidate :=
  let z2 := { ziffer := 2, amount := socialServicesThreshold, sources := [Statement.z2Social] }
  match c.kind with
  | .works => [{ ziffer := 4, amount := worksThreshold c.on, sources := Statement.z4Works :: thresholdSources 2 c.on }]
  | .supplies => supplyLabelled c.listedInAnnexIII c.on
  | .services =>
    match c.socialServices with
    | .yes => [z2]
    | .no => supplyLabelled c.listedInAnnexIII c.on
    | .unknown | .disputed => z2 :: supplyLabelled c.listedInAnnexIII c.on

theorem labelled_amounts (c : Case) : (labelled c).map (·.amount) = candidateThresholds c := by
  cases hk : c.kind <;> cases h3 : c.listedInAnnexIII <;> cases h16 : c.socialServices <;>
    simp [labelled, supplyLabelled, candidateThresholds, serviceCandidates, supplyCandidates, hk, h3, h16]

def evidences : List Evidence := [.yes, .no, .unknown, .disputed]

/-- Auftragslagen: Auftragsart, Einstufung nach Anhang XVI, Auftraggeber nach Anhang III. -/
def situations : List (ContractKind × Evidence × Evidence) :=
  [(.works, .no, .no)] ++ evidences.map (fun a => (.supplies, .no, a)) ++
  evidences.flatMap fun x => evidences.map fun a => (.services, x, a)

def caseOf (s : ContractKind × Evidence × Evidence) (on : Date) (low high : Nat) : Case :=
  { id := "", description := "", kind := s.1, socialServices := s.2.1, listedInAnnexIII := s.2.2, on := on,
    value := ⟨low, high⟩ }

def periods : List Date := entryIntoForce :: kundmachungen.map (·.validFrom)

def situationFields (s : ContractKind × Evidence × Evidence) : List (String × String) :=
  [("kind", str (tagKind s.1)), ("annexXVI", str (tagEvidence s.2.1)), ("annexIII", str (tagEvidence s.2.2))]

def dataJson : String :=
  obj [("fassungVom", str pinnedFassungVom),
    ("periods", arrayOf (fun on => obj [("from", str on.render),
      ("situations", arrayOf (fun s => obj (situationFields s ++
        [("candidates", arrayOf (fun k => obj [("ziffer", num k.ziffer), ("amount", num k.amount),
          ("sources", strings k.sources)]) (labelled (caseOf s on 0 0)))])) situations)]) periods)]

/-- Stichtage der Prüffälle: Anfang und Ende jedes Zeitraums, Tage dazwischen und unbrauchbare Angaben. -/
def probeDates : List Date :=
  [⟨2018, 8, 20⟩, ⟨2018, 8, 21⟩, ⟨2019, 12, 31⟩, ⟨2020, 1, 1⟩, ⟨2020, 2, 29⟩, ⟨2021, 12, 31⟩, ⟨2022, 1, 1⟩,
    ⟨2023, 12, 31⟩, ⟨2024, 1, 1⟩, ⟨2025, 2, 29⟩, ⟨2025, 12, 31⟩, ⟨2026, 1, 1⟩, ⟨2026, 9, 31⟩, ⟨2026, 12, 10⟩]

/-- Werte an jeder Grenze: einen Euro darunter, genau, Intervalle über die Grenze, vertauschte Grenzen. -/
def probeValues (on : Date) : List (Nat × Nat) :=
  [centralThreshold on, otherThreshold on, worksThreshold on, socialServicesThreshold].flatMap
    (fun t => [(t - 1, t - 1), (t, t), (t - 1, t), (t, t + 1), (t, t - 1)]) ++ [(0, 0), (0, 10000000)]

def probes : List Case :=
  situations.flatMap fun s => probeDates.flatMap fun on => (probeValues on).map fun v => caseOf s on v.1 v.2

def probeJson (c : Case) : String :=
  obj (situationFields (c.kind, c.socialServices, c.listedInAnnexIII) ++
    [("on", str c.on.render), ("low", num c.value.low), ("high", num c.value.high),
      ("expected", str (match assess c with
        | .certain .ober => "ober"
        | .certain .unter => "unter"
        | .open _ => if c.wellFormed then "open" else "invalid"))])

def json : String := obj [("data", dataJson), ("probes", arrayOf probeJson probes)]

end AustrianLegalLean.Rechner
