import AustrianLegalLean.Statutes.BVergG2018.LotCases
import AustrianLegalLean.Statutes.MRG.Lease
import AustrianLegalLean.Statutes.BVergG2018.Certificates
import AustrianLegalLean.Statutes.BVergG2018.Signatures
import AustrianLegalLean.Statutes.BVergG2018.Deadlines
import AustrianLegalLean.Statutes.BVergG2018.Suitability
import AustrianLegalLean.Statutes.Generated.BVergG2018References
import AustrianLegalLean.Statutes.Generated.BVergGKonz2018References
import AustrianLegalLean.Statutes.Generated.BVergGVS2012References
import AustrianLegalLean.Statutes.Generated.ABGBReferences
import AustrianLegalLean.Statutes.Generated.BVergG2018Fine
import AustrianLegalLean.Statutes.Generated.BVergGKonz2018Fine
import AustrianLegalLean.Statutes.Generated.BVergGVS2012Fine
import AustrianLegalLean.Statutes.Generated.ABGBFine
import AustrianLegalLean.Statutes.Generated.MRGReferences
import AustrianLegalLean.Statutes.Generated.BOfuerWienReferences
import AustrianLegalLean.Statutes.Generated.NOeBO2014References
import AustrianLegalLean.Statutes.Generated.OoeBauO1994References
import AustrianLegalLean.Statutes.Generated.StmkBauGReferences
import AustrianLegalLean.Statutes.Generated.TBO2022References
import AustrianLegalLean.Statutes.Generated.KBO1996References
import AustrianLegalLean.Statutes.Generated.SbgBauPolGReferences
import AustrianLegalLean.Statutes.Generated.SbgBauTG2015References
import AustrianLegalLean.Statutes.Generated.VbgBauGReferences
import AustrianLegalLean.Statutes.Generated.BgldBauGReferences
import AustrianLegalLean.Statutes.Generated.MRGFine

/-!
Bericht der Fallauswertung als Text und JSON. Die Rechtsfolgen stammen aus
der geprüften Auswertung; dieser Teil formatiert und zitiert nur.
-/

namespace AustrianLegalLean.Report

open AustrianLegalLean AustrianLegalLean.BVergG2018

/-- Normenstand der Fallauswertung (sources/manifest.json). -/
def pinnedNormSet := "ris-brkons-bvergg2018-20261210"
def pinnedFassungVom := "2026-12-10"
def pinnedAggregate := "760c6bf9b93559b172119ae06d4596765c8ebd0bf15a7cd05ff61c340fffac29"

/-- RIS-Dokumentnummern der herangezogenen Paragraphen. -/
def documents : List (String × String) :=
  [("2", "NOR40276078"), ("12", "NOR40206713"), ("13", "NOR40206714"), ("14", "NOR40206715"), ("15", "NOR40276039"),
    ("16", "NOR40276040"), ("46", "NOR40276048"), ("47", "NOR40276049"), ("48", "NOR40276050"),
    ("78", "NOR40276063"), ("79", "NOR40276064"), ("80", "NOR40276065"), ("81", "NOR40215340"), ("82", "NOR40276066"),
    ("85", "NOR40206786"), ("86", "NOR40206787"), ("87", "NOR40206788"), ("106", "NOR40206807"), ("109", "NOR40206810"), ("125", "NOR40206826"), ("126", "NOR40207190"),
    ("127", "NOR40206828"), ("135", "NOR40206836"), ("141", "NOR40206842"), ("165", "NOR40206866"), ("143", "NOR40276076"), ("144", "NOR40276077"), ("333", "NOR40207034"), ("343", "NOR40207044"), ("344", "NOR40276136"),
    ("354", "NOR40276144"), ("376", "NOR40276156"),
    ("Anl. 10", "NOR40276165"), ("Anl. 11", "NOR40207094")]

namespace Json

def hexDigit (n : Nat) : Char := Char.ofNat (if n < 10 then 48 + n else 87 + n)

def escapeChar (c : Char) : String :=
  match c with
  | '"' => "\\\""
  | '\\' => "\\\\"
  | '\n' => "\\n"
  | '\r' => "\\r"
  | '\t' => "\\t"
  | _ =>
    let n := c.toNat
    if n < 32 then "\\u00" ++ String.mk [hexDigit (n / 16), hexDigit (n % 16)]
    else String.singleton c

def str (s : String) : String := "\"" ++ String.join (s.toList.map escapeChar) ++ "\""

def num (n : Nat) : String := toString n

def flag (b : Bool) : String := if b then "true" else "false"

def array (elements : List String) : String := "[" ++ String.intercalate "," elements ++ "]"

def arrayOf (encode : α → String) (elements : List α) : String := array (elements.map encode)

def strings := arrayOf str

def obj (fields : List (String × String)) : String :=
  "{" ++ String.intercalate "," (fields.map fun (name, value) => str name ++ ":" ++ value) ++ "}"

end Json

open Json

/-- Betrag in Euro mit Tausendergruppen wie im Gesetzestext. -/
def euro (amount : Nat) : String :=
  match euro.groups amount with
  | [] => "0"
  | [group] => toString group
  | group :: rest => toString group ++ " " ++ String.intercalate " " (rest.map euro.pad)
where
  /-- Dreiergruppen von links, die letzte Gruppe ohne führende Nullen. -/
  groups : Nat → List Nat
    | n => if n ≤ 999 then [n] else groups (n / 1000) ++ [n % 1000]
  termination_by n => n
  decreasing_by omega
  /-- Nachfolgende Gruppen stehen mit drei Stellen im Text. -/
  pad (group : Nat) : String :=
    if group < 10 then "00" ++ toString group else if group < 100 then "0" ++ toString group else toString group

def tagRange : Range → String
  | .ober => "ober"
  | .unter => "unter"

def tagKind : ContractKind → String
  | .supplies => "supplies"
  | .services => "services"
  | .works => "works"

def tagEvidence : Evidence → String
  | .yes => "yes"
  | .no => "no"
  | .unknown => "unknown"
  | .disputed => "disputed"

def footnoteSource (column : Nat) (year : Nat) : String :=
  match column, year with
  | 0, 2020 => Statement.anm1_2020 | 0, 2022 => Statement.anm1_2022 | 0, 2024 => Statement.anm1_2024
  | 0, 2026 => Statement.anm1_2026
  | 1, 2020 => Statement.anm2_2020 | 1, 2022 => Statement.anm2_2022 | 1, 2024 => Statement.anm2_2024
  | 1, 2026 => Statement.anm2_2026
  | 2, 2020 => Statement.anm3_2020 | 2, 2022 => Statement.anm3_2022 | 2, 2024 => Statement.anm3_2024
  | 2, 2026 => Statement.anm3_2026
  | _, _ => ""

/-- Kennungen der Aussagen der Schwellenwert-Kundmachungen: der Betrag in der
    Tabelle (Abs. 1) und der Tag der Anwendung (Abs. 2). Das Jahr der Kundmachung
    (BGBl. II Nr. 358/2019, 560/2021, 374/2023, 214/2026) liegt vor dem Jahr der Anwendung. -/
def kundmachungYear (applicable : Nat) : Nat :=
  match applicable with | 2020 => 2019 | 2022 => 2021 | 2024 => 2023 | y => y

def kundmachungAmount (column : Nat) (applicable : Nat) : String :=
  let ziffer := match column with | 0 => "z1" | 1 => "z3" | _ => "z4"
  s!"kschw{kundmachungYear applicable}.1.1.{ziffer}-amount"

def kundmachungApplicable (applicable : Nat) : String :=
  s!"kschw{kundmachungYear applicable}.1.2.applicable-from"

/-- Quellen, auf denen der Schwellenwert einer Auftragsart am Stichtag beruht:
    die Fußnote in § 12 und die Kundmachung mit Betrag und Anwendungstag. -/
def thresholdSources (column : Nat) (on : Date) : List String :=
  match (kundmachungen.filter fun row => row.validFrom.le on).getLast? with
  | some row => [footnoteSource column row.validFrom.year, kundmachungAmount column row.validFrom.year,
      kundmachungApplicable row.validFrom.year]
  | none => []

/-- Alle Aussagen der vier Schwellenwert-Kundmachungen zu § 12 BVergG 2018. -/
def kundmachungSources : List String :=
  kundmachungen.flatMap fun row =>
    [kundmachungAmount 0 row.validFrom.year, kundmachungAmount 1 row.validFrom.year,
      kundmachungAmount 2 row.validFrom.year, kundmachungApplicable row.validFrom.year]

/-- Quellen der Schwellenwerte nach der Beleglage zur Auftraggeberkategorie. -/
def annexSources (on : Date) : Evidence → List String
  | .yes => [Statement.z1Central] ++ thresholdSources 0 on
  | .no => [Statement.z3Other] ++ thresholdSources 1 on
  | .unknown | .disputed =>
    [Statement.z1Central, Statement.z3Other] ++ thresholdSources 0 on ++ thresholdSources 1 on

def rangeText : Range → String
  | .ober => "Oberschwellenbereich"
  | .unter => "Unterschwellenbereich"

def kindText : ContractKind → String
  | .supplies => "Lieferauftrag"
  | .services => "Dienstleistungsauftrag"
  | .works => "Bauauftrag"

def evidenceText : Evidence → String
  | .yes => "in Anhang III genannt"
  | .no => "übriger Auftraggeber"
  | .unknown => "ungeklärt"
  | .disputed => "strittig"

def findingJson (finding : Finding Range) : String :=
  match finding with
  | .certain outcome => obj [("status", str "certain"), ("range", str (tagRange outcome)), ("reasons", array [])]
  | .open reason => obj [("status", str "open"), ("range", "null"),
    ("reasons", if reason.isEmpty then array [] else arrayOf str (reason.splitOn "; "))]

def findingText (finding : Finding Range) : String :=
  match finding with
  | .certain outcome => rangeText outcome
  | .open reason => "offen" ++ (if reason.isEmpty then "" else " · " ++ reason)

/-- Quellen der Schwellenwerte für Dienstleistungen nach der Beleglage zu Anhang XVI. -/
def serviceSources (on : Date) (annexXVI annexIII : Evidence) : List String :=
  match annexXVI with
  | .yes => [Statement.z2Social]
  | .no => annexSources on annexIII
  | .unknown | .disputed => [Statement.z2Social] ++ annexSources on annexIII

/-- Quellen der in Betracht kommenden Schwellenwerte eines Falls. -/
def candidateSources (c : Case) : List String :=
  (match c.kind with
    | .works => [Statement.z4Works] ++ thresholdSources 2 c.on
    | .services => serviceSources c.on c.socialServices c.listedInAnnexIII
    | .supplies => annexSources c.on c.listedInAnnexIII) ++
  [Statement.above, Statement.below]

/-- Quellen eines Losfalls: die Schwellenwerte und die Losregel der eigenen Auftragsart. -/
def lotCandidateSources (c : LotCase) : List String :=
  match c.kind with
  | .works => [Statement.z4Works] ++ thresholdSources 2 c.on ++
    [Statement.worksLotsAbove, Statement.worksLotException, Statement.worksSmallUnter, Statement.worksLotsBelow]
  | .supplies => annexSources c.on c.listedInAnnexIII ++
    [Statement.supplyLotsAbove, Statement.supplyLotException, Statement.supplySmallUnter, Statement.supplyLotsBelow]
  | .services => serviceSources c.on c.socialServices c.listedInAnnexIII ++
    [Statement.serviceLotsAbove, Statement.serviceLotException, Statement.serviceLotsBelow]

def caseJson (c : Case) : String :=
  let finding := assess c
  obj [
    ("id", str c.id), ("description", str c.description), ("kind", str (tagKind c.kind)),
    ("kindText", str (kindText c.kind)), ("socialServices", flag (c.socialServices == .yes)),
    ("annexXVI", str (tagEvidence c.socialServices)),
    ("annexIII", str (tagEvidence c.listedInAnnexIII)),
    ("annexIIIText", str (evidenceText c.listedInAnnexIII)),
    ("on", str c.on.render), ("valueLow", num c.value.low), ("valueHigh", num c.value.high),
    ("candidates", arrayOf (fun t => obj [("amount", num t), ("text", str (euro t ++ " Euro"))])
      (candidateThresholds c)),
    ("sources", strings ((candidateSources c).eraseDups)),
    ("finding", findingJson finding),
    ("categoryOpen",
      flag (c.listedInAnnexIII == .unknown || c.listedInAnnexIII == .disputed))]

def lotJson (c : LotCase) (lot : Lot) : String :=
  obj [
    ("value", num lot.value), ("valueText", str (euro lot.value ++ " Euro")),
    ("selected", flag lot.selected), ("total", num (total c.lots)),
    ("selectedTotal", num (selectedTotal c.works c.lots)),
    ("limit", num (lotLimit c.works)),
    ("selectionAdmissible", flag (selectionAdmissible c.works c.lots)),
    ("finding", findingJson (lotFinding c lot))]

def lotCaseJson (c : LotCase) : String :=
  obj [
    ("id", str c.id), ("description", str c.description), ("kind", str (tagKind c.kind)),
    ("kindText", str (kindText c.kind)), ("works", flag c.works),
    ("socialServices", flag (c.socialServices == .yes)),
    ("annexXVI", str (tagEvidence c.socialServices)),
    ("annexIII", str (tagEvidence c.listedInAnnexIII)), ("on", str c.on.render),
    ("candidates", arrayOf (fun t => obj [("amount", num t), ("text", str (euro t ++ " Euro"))])
      (lotCandidates c)),
    ("sources", strings ((lotCandidateSources c).eraseDups)), ("lots", arrayOf (lotJson c) c.lots)]

/-- Ein Schwellenwert mit Stichtag und Quellen: Fußnote in § 12, Betrag und
    Anwendungstag der Kundmachung; beim Gesetzestext die Stelle selbst. -/
structure ThresholdFact where
  name : String
  validFrom : Date
  amount : Nat
  sources : List String
  statutory : Bool

def thresholdFacts : List ThresholdFact :=
  kundmachungen.flatMap (fun row =>
    [{ name := "central", validFrom := row.validFrom, amount := row.central,
       sources := thresholdSources 0 row.validFrom, statutory := false },
     { name := "other", validFrom := row.validFrom, amount := row.other,
       sources := thresholdSources 1 row.validFrom, statutory := false },
     { name := "works", validFrom := row.validFrom, amount := row.works,
       sources := thresholdSources 2 row.validFrom, statutory := false }]) ++
  [{ name := "central", validFrom := entryIntoForce, amount := statutoryCentral,
     sources := [Statement.z1Central], statutory := true },
   { name := "other", validFrom := entryIntoForce, amount := statutoryOther,
     sources := [Statement.z3Other], statutory := true },
   { name := "works", validFrom := entryIntoForce, amount := statutoryWorks,
     sources := [Statement.z4Works], statutory := true },
   { name := "socialServices", validFrom := entryIntoForce, amount := socialServicesThreshold,
     sources := [Statement.z2Social], statutory := true }]

def factJson (fact : ThresholdFact) : String :=
  obj [("name", str fact.name), ("validFrom", str fact.validFrom.render),
    ("amount", num fact.amount), ("text", str (euro fact.amount ++ " Euro")),
    ("sources", strings fact.sources), ("statutory", flag fact.statutory)]

structure Rule where
  ruleId : String
  sources : List String
  theorems : List String

/-- Regelkatalog: Regelkennung, gestützte Aussagen und Nachweise. -/
def rules : List Rule :=
  [ { ruleId := "range", sources := [Statement.above, Statement.z1Central, Statement.z2Social, Statement.z3Other,
        Statement.z4Works, Statement.below],
      theorems := ["AustrianLegalLean.BVergG2018.range_ober_iff", "AustrianLegalLean.BVergG2018.range_unter_iff",
        "AustrianLegalLean.BVergG2018.range_decides", "AustrianLegalLean.BVergG2018.range_exclusive",
        "AustrianLegalLean.BVergG2018.range_at_threshold", "AustrianLegalLean.BVergG2018.range_one_below",
        "AustrianLegalLean.BVergG2018.range_monotone"] },
    { ruleId := "thresholds", sources := [Statement.z1Central, Statement.z2Social, Statement.z3Other,
        Statement.z4Works] ++ Statement.footnoteSources ++ kundmachungSources,
      theorems := ["AustrianLegalLean.BVergG2018.kundmachungen_ascending",
        "AustrianLegalLean.BVergG2018.lookup_ineligible", "AustrianLegalLean.BVergG2018.lookup_all_eligible",
        "AustrianLegalLean.BVergG2018.lookup_later_entry", "AustrianLegalLean.BVergG2018.lookup_later_not_yet",
        "AustrianLegalLean.BVergG2018.central_le_other", "AustrianLegalLean.BVergG2018.central_2019",
        "AustrianLegalLean.BVergG2018.central_2020", "AustrianLegalLean.BVergG2018.central_2025",
        "AustrianLegalLean.BVergG2018.central_2026", "AustrianLegalLean.BVergG2018.other_2024",
        "AustrianLegalLean.BVergG2018.other_2026", "AustrianLegalLean.BVergG2018.works_2024",
        "AustrianLegalLean.BVergG2018.works_2026",
        "AustrianLegalLean.BVergG2018.Wortlaut.kundmachungen_from_footnotes",
        "AustrianLegalLean.BVergG2018.Wortlaut.kundmachungen_from_notices",
        "AustrianLegalLean.BVergG2018.Wortlaut.footnotes_agree_with_notices",
        "AustrianLegalLean.BVergG2018.Wortlaut.statutory_from_text",
        "AustrianLegalLean.BVergG2018.Wortlaut.newYear_le_iff",
        "AustrianLegalLean.BVergG2018.Wortlaut.central_eq_byYear",
        "AustrianLegalLean.BVergG2018.Wortlaut.other_eq_byYear",
        "AustrianLegalLean.BVergG2018.Wortlaut.works_eq_byYear"] },
    { ruleId := "assessment", sources := [Statement.above, Statement.z1Central, Statement.z2Social, Statement.z3Other,
        Statement.z4Works, Statement.below],
      theorems := ["AustrianLegalLean.BVergG2018.candidates_nonempty",
        "AustrianLegalLean.BVergG2018.assess_certain_ober_sound",
        "AustrianLegalLean.BVergG2018.assess_certain_unter_sound",
        "AustrianLegalLean.BVergG2018.assess_open_witness",
        "AustrianLegalLean.BVergG2018.assess_certain_wellFormed",
        "AustrianLegalLean.BVergG2018.assess_not_wellFormed", "AustrianLegalLean.BVergG2018.cases_wellFormed",
        "AustrianLegalLean.BVergG2018.assess_certain_ober_iff", "AustrianLegalLean.BVergG2018.assess_certain_unter_iff",
        "AustrianLegalLean.BVergG2018.cases_checked",
        "AustrianLegalLean.BVergG2018.cases_mixed", "AustrianLegalLean.BVergG2018.cases_ids_unique"] },
    { ruleId := "lots", sources := Statement.lotSources,
      theorems := ["AustrianLegalLean.BVergG2018.lotRange_below_threshold",
        "AustrianLegalLean.BVergG2018.lotRange_reaches_threshold",
        "AustrianLegalLean.BVergG2018.lotRange_reaches_threshold_ober",
        "AustrianLegalLean.BVergG2018.lotRange_at_limit_not_excepted",
        "AustrianLegalLean.BVergG2018.selectionAdmissible_at_twenty_percent",
        "AustrianLegalLean.BVergG2018.selectedTotal_ignores_limit",
        "AustrianLegalLean.BVergG2018.lotRange_selection_too_large",
        "AustrianLegalLean.BVergG2018.lotRange_unselected", "AustrianLegalLean.BVergG2018.lotRange_excepted",
        "AustrianLegalLean.BVergG2018.selectedTotal_le_strict", "AustrianLegalLean.BVergG2018.lotRange_unter_of_strict",
        "AustrianLegalLean.BVergG2018.selectedTotal_eq_strict", "AustrianLegalLean.BVergG2018.lot_readings_differ",
        "AustrianLegalLean.BVergG2018.lotFinding_sound", "AustrianLegalLean.BVergG2018.lotCandidates_social",
        "AustrianLegalLean.BVergG2018.lotFinding_wellFormed",
        "AustrianLegalLean.BVergG2018.lot_cases_wellFormed", "AustrianLegalLean.BVergG2018.lot_cases_checked",
        "AustrianLegalLean.BVergG2018.lot_cases_mixed", "AustrianLegalLean.BVergG2018.lot_cases_ids_unique"] },
    { ruleId := "estimation", sources := [Statement.totalWithoutVat, Statement.optionsExtensions,
        Statement.relevantMoment, Statement.priorNotice, Statement.noPriorNotice, Statement.rentalShort,
        Statement.rentalLong, Statement.rentalOpen, Statement.serviceShort, Statement.serviceLong],
      theorems := ["AustrianLegalLean.BVergG2018.rental_twelve_months",
        "AustrianLegalLean.BVergG2018.rental_thirteen_months", "AustrianLegalLean.BVergG2018.rental_open_ended",
        "AustrianLegalLean.BVergG2018.rental_residual", "AustrianLegalLean.BVergG2018.rental_without_residual_iff",
        "AustrianLegalLean.BVergG2018.service_term_value", "AustrianLegalLean.BVergG2018.service_term_value_iff",
        "AustrianLegalLean.BVergG2018.relevantDate_with_notice",
        "AustrianLegalLean.BVergG2018.relevantDate_without_notice",
        "AustrianLegalLean.BVergG2018.central_at_relevant_date"] },
    { ruleId := "leaseTerm", sources := [MRG.Statement.expiry, MRG.Statement.written, MRG.Statement.minimum,
        MRG.Statement.oldMinimum, MRG.Statement.indefinite, MRG.Statement.renewal, MRG.Statement.newLaw,
        MRG.Statement.oldLaw],
      theorems := ["AustrianLegalLean.MRG.effect_expires_iff",
        "AustrianLegalLean.MRG.effect_indefinite_iff",
        "AustrianLegalLean.MRG.old_law_three_years",
        "AustrianLegalLean.MRG.new_law_minimum",
        "AustrianLegalLean.MRG.transition_exact",
        "AustrianLegalLean.MRG.five_years_suffice",
        "AustrianLegalLean.MRG.under_three_years_never",
        "AustrianLegalLean.MRG.entrepreneur_decisive_iff",
        "AustrianLegalLean.MRG.assessLease_sound",
        "AustrianLegalLean.MRG.assessLease_usable",
        "AustrianLegalLean.MRG.assessLease_open_witness",
        "AustrianLegalLean.MRG.lease_cases_checked",
        "AustrianLegalLean.MRG.lease_cases_ids_unique"] },
    { ruleId := "leaseStatutoryRenewal", sources := [MRG.Statement.statutoryRenewal,
        MRG.Statement.oldStatutoryRenewal, MRG.Statement.newLaw],
      theorems := ["AustrianLegalLean.MRG.statutory_renewal_eq_minimum"] },
    { ruleId := "certificateDate", sources := Certificates.allStatements,
      theorems := ["AustrianLegalLean.BVergG2018.Certificates.authorization_never_deferred",
        "AustrianLegalLean.BVergG2018.Certificates.old_law_never_deferred",
        "AustrianLegalLean.BVergG2018.Certificates.deferred_day",
        "AustrianLegalLean.BVergG2018.Certificates.statutory_limit_iff",
        "AustrianLegalLean.BVergG2018.Certificates.younger_never_worse",
        "AustrianLegalLean.BVergG2018.Certificates.counting_irrelevant",
        "AustrianLegalLean.BVergG2018.Certificates.readings_complete",
        "AustrianLegalLean.BVergG2018.Certificates.no_limit_never_too_old",
        "AustrianLegalLean.BVergG2018.Certificates.timely_never_too_late",
        "AustrianLegalLean.BVergG2018.Certificates.late_without_content_fails",
        "AustrianLegalLean.BVergG2018.Certificates.mem_situations",
        "AustrianLegalLean.BVergG2018.Certificates.assess_sound",
        "AustrianLegalLean.BVergG2018.Certificates.assess_usable",
        "AustrianLegalLean.BVergG2018.Certificates.assess_open_witness",
        "AustrianLegalLean.BVergG2018.Certificates.certificate_cases_checked",
        "AustrianLegalLean.BVergG2018.Certificates.certificate_cases_ids_unique",
        "AustrianLegalLean.BVergG2018.Certificates.counting_differs",
        "AustrianLegalLean.Date.daysInMonth_bounds",
        "AustrianLegalLean.Date.ordinal_inMonth",
        "AustrianLegalLean.Date.inMonth_calendar",
        "AustrianLegalLean.Date.plusMonths_mono",
        "AustrianLegalLean.Date.minusMonths_le_of_le_plusMonths",
        "AustrianLegalLean.Date.le_plusMonths_iff"] },
    { ruleId := "deadlines", sources := Deadlines.allStatements,
      theorems := ["AustrianLegalLean.Date.next_calendar",
        "AustrianLegalLean.Date.le_next",
        "AustrianLegalLean.Date.daysInMonth_fixed",
        "AustrianLegalLean.Date.serial_next",
        "AustrianLegalLean.Date.addDays_calendar",
        "AustrianLegalLean.Date.serial_addDays",
        "AustrianLegalLean.Date.prev_calendar",
        "AustrianLegalLean.Date.next_prev",
        "AustrianLegalLean.Date.subDays_facts",
        "AustrianLegalLean.Date.shift_calendar",
        "AustrianLegalLean.Date.le_shift",
        "AustrianLegalLean.Date.nextOpen_of_open",
        "AustrianLegalLean.Date.shift_mono",
        "AustrianLegalLean.Date.closedAvg_of_closedEu",
        "AustrianLegalLean.BVergG2018.Deadlines.readings_complete",
        "AustrianLegalLean.BVergG2018.Deadlines.standstill_never_after_review",
        "AustrianLegalLean.BVergG2018.Deadlines.same_end_on_open_day",
        "AustrianLegalLean.BVergG2018.Deadlines.avg_same_end",
        "AustrianLegalLean.BVergG2018.Deadlines.award_while_review_open",
        "AustrianLegalLean.BVergG2018.Deadlines.event_day_not_counted",
        "AustrianLegalLean.BVergG2018.Deadlines.last_day_counts",
        "AustrianLegalLean.BVergG2018.Deadlines.exempt_never_void",
        "AustrianLegalLean.BVergG2018.Deadlines.extension_never_shortens",
        "AustrianLegalLean.BVergG2018.Deadlines.full_days_one_earlier",
        "AustrianLegalLean.BVergG2018.Deadlines.seventeen_days",
        "AustrianLegalLean.BVergG2018.Deadlines.vwgh_2007_example",
        "AustrianLegalLean.BVergG2018.Deadlines.mem_situations",
        "AustrianLegalLean.BVergG2018.Deadlines.assess_sound",
        "AustrianLegalLean.BVergG2018.Deadlines.assess_usable",
        "AustrianLegalLean.BVergG2018.Deadlines.assess_open_witness",
        "AustrianLegalLean.BVergG2018.Deadlines.deadline_cases_checked",
        "AustrianLegalLean.BVergG2018.Deadlines.decided_cases_agree",
        "AustrianLegalLean.BVergG2018.Deadlines.deadline_cases_ids_unique"] },
    { ruleId := "signatureForm", sources := Signatures.allStatements,
      theorems := ["AustrianLegalLean.BVergG2018.Signatures.evidence_no_statutory_form",
        "AustrianLegalLean.BVergG2018.Signatures.direct_award_no_statutory_form",
        "AustrianLegalLean.BVergG2018.Signatures.electronic_offer_qualified",
        "AustrianLegalLean.BVergG2018.Signatures.readings_complete",
        "AustrianLegalLean.BVergG2018.Signatures.not_binding_excluded",
        "AustrianLegalLean.BVergG2018.Signatures.register_irrelevant",
        "AustrianLegalLean.BVergG2018.Signatures.qualified_offer_satisfied",
        "AustrianLegalLean.BVergG2018.Signatures.reading_irrelevant_if_form_met",
        "AustrianLegalLean.BVergG2018.Signatures.evidence_never_excluded",
        "AustrianLegalLean.BVergG2018.Signatures.mem_situations",
        "AustrianLegalLean.BVergG2018.Signatures.outcome_beq",
        "AustrianLegalLean.BVergG2018.Signatures.assess_sound",
        "AustrianLegalLean.BVergG2018.Signatures.assess_usable",
        "AustrianLegalLean.BVergG2018.Signatures.assess_open_witness",
        "AustrianLegalLean.BVergG2018.Signatures.signature_cases_checked",
        "AustrianLegalLean.BVergG2018.Signatures.signature_cases_ids_unique"] },
    { ruleId := "suitability", sources := Suitability.allStatements,
      theorems := ["AustrianLegalLean.BVergG2018.Suitability.procuration_iff",
        "AustrianLegalLean.BVergG2018.Suitability.former_never_needed",
        "AustrianLegalLean.BVergG2018.Suitability.no_fixed_amount",
        "AustrianLegalLean.BVergG2018.Suitability.settled_never_excluded",
        "AustrianLegalLean.BVergG2018.Suitability.minor_never_excluded",
        "AustrianLegalLean.BVergG2018.Suitability.foreign_never_excluded",
        "AustrianLegalLean.BVergG2018.Suitability.minor_monotone",
        "AustrianLegalLean.BVergG2018.Suitability.exclusion_iff_not_minor",
        "AustrianLegalLean.BVergG2018.Suitability.mem_minor_answers",
        "AustrianLegalLean.BVergG2018.Suitability.certainly_minor_iff",
        "AustrianLegalLean.BVergG2018.Suitability.certainly_not_minor_iff",
        "AustrianLegalLean.BVergG2018.Suitability.above_any_limit_minor",
        "AustrianLegalLean.BVergG2018.Suitability.below_limit_not_minor",
        "AustrianLegalLean.BVergG2018.Suitability.hundred_euro_never_certainly_not_minor",
        "AustrianLegalLean.BVergG2018.Suitability.reviewDefects_nil",
        "AustrianLegalLean.BVergG2018.Suitability.consequence_bound",
        "AustrianLegalLean.BVergG2018.Suitability.minor_bars_exclusion",
        "AustrianLegalLean.BVergG2018.Suitability.reasons_required",
        "AustrianLegalLean.BVergG2018.Suitability.both_judgements_possible",
        "AustrianLegalLean.BVergG2018.Suitability.equal_treatment",
        "AustrianLegalLean.BVergG2018.Suitability.noWorse_within",
        "AustrianLegalLean.BVergG2018.Suitability.free_database_waives",
        "AustrianLegalLean.BVergG2018.Suitability.no_access_must_submit",
        "AustrianLegalLean.BVergG2018.Suitability.expired_never_current",
        "AustrianLegalLean.BVergG2018.Suitability.age_irrelevant_without_limit",
        "AustrianLegalLean.BVergG2018.Suitability.expired_never_insured",
        "AustrianLegalLean.BVergG2018.Suitability.insured_within_term",
        "AustrianLegalLean.BVergG2018.Suitability.lapsed_policy_never_proves",
        "AustrianLegalLean.BVergG2018.Suitability.low_sum_never_proves",
        "AustrianLegalLean.BVergG2018.Suitability.late_commitment_never_helps",
        "AustrianLegalLean.BVergG2018.Suitability.commitment_suffices",
        "AustrianLegalLean.BVergG2018.Suitability.higher_sum_never_hurts",
        "AustrianLegalLean.BVergG2018.Suitability.unclear_after_clarification_fails",
        "AustrianLegalLean.BVergG2018.Suitability.contract_value_irrelevant",
        "AustrianLegalLean.BVergG2018.Suitability.damage_range_covered",
        "AustrianLegalLean.BVergG2018.Suitability.statutory_sum_justified",
        "AustrianLegalLean.BVergG2018.Suitability.unstated_sum_never_justified",
        "AustrianLegalLean.BVergG2018.Suitability.unchallenged_binds",
        "AustrianLegalLean.BVergG2018.Suitability.cap_without_reasons",
        "AustrianLegalLean.BVergG2018.Suitability.values_nonempty",
        "AustrianLegalLean.BVergG2018.Suitability.credited_between",
        "AustrianLegalLean.BVergG2018.Suitability.unavailable_never_counts",
        "AustrianLegalLean.BVergG2018.Suitability.works_longer",
        "AustrianLegalLean.BVergG2018.Suitability.borrowed_paper_never_counts",
        "AustrianLegalLean.BVergG2018.Suitability.more_references_never_hurt",
        "AustrianLegalLean.BVergG2018.Suitability.undemanded_never_needed",
        "AustrianLegalLean.BVergG2018.Suitability.untaxed_never_needed",
        "AustrianLegalLean.BVergG2018.Suitability.construction_needed_iff",
        "AustrianLegalLean.BVergG2018.Suitability.seat_always_covered",
        "AustrianLegalLean.BVergG2018.Suitability.vague_demand_ambiguous",
        "AustrianLegalLean.BVergG2018.Suitability.blank_offers_example",
        "AustrianLegalLean.BVergG2018.Suitability.vague_entry_never_certain",
        "AustrianLegalLean.BVergG2018.Suitability.assurance_irrelevant",
        "AustrianLegalLean.BVergG2018.Suitability.one_failure_fails",
        "AustrianLegalLean.BVergG2018.Suitability.missing_value_never_certain",
        "AustrianLegalLean.BVergG2018.Suitability.unstated_criterion_ignored",
        "AustrianLegalLean.BVergG2018.Suitability.fallback_saves_position",
        "AustrianLegalLean.BVergG2018.Suitability.changed_offer_never_accepted",
        "AustrianLegalLean.BVergG2018.Suitability.threatened_sheet_never_accepted",
        "AustrianLegalLean.BVergG2018.Suitability.german_always_allowed",
        "AustrianLegalLean.BVergG2018.Suitability.changed_revision_open",
        "AustrianLegalLean.BVergG2018.Suitability.predecessor_sheet_only_for_predecessor",
        "AustrianLegalLean.BVergG2018.Suitability.anyOf_all_true",
        "AustrianLegalLean.BVergG2018.Suitability.fitting_document_suffices",
        "AustrianLegalLean.BVergG2018.Suitability.nothing_never_suffices",
        "AustrianLegalLean.BVergG2018.Suitability.declaration_never_enough_before_award",
        "AustrianLegalLean.BVergG2018.Suitability.declaration_beside_document_irrelevant",
        "AustrianLegalLean.BVergG2018.Suitability.european_declaration_always_allowed",
        "AustrianLegalLean.BVergG2018.Suitability.simple_declaration_needs_admission",
        "AustrianLegalLean.BVergG2018.Suitability.earlier_proof_only_above",
        "AustrianLegalLean.BVergG2018.Suitability.first_request_after_declaration",
        "AustrianLegalLean.BVergG2018.Suitability.proof_leaves_one_call",
        "AustrianLegalLean.BVergG2018.Suitability.bare_code_is_no_proof",
        "AustrianLegalLean.BVergG2018.Suitability.sole_signature_binds",
        "AustrianLegalLean.BVergG2018.Suitability.joint_alone_never_binds",
        "AustrianLegalLean.BVergG2018.Suitability.power_in_time_binds",
        "AustrianLegalLean.BVergG2018.Suitability.late_power_never_binds",
        "AustrianLegalLean.BVergG2018.Suitability.attachment_irrelevant",
        "AustrianLegalLean.BVergG2018.Suitability.clarify_iff",
        "AustrianLegalLean.BVergG2018.Suitability.unasked_joint_needs_clarification",
        "AustrianLegalLean.BVergG2018.Suitability.date_only_stays_open",
        "AustrianLegalLean.BVergG2018.Suitability.before_signing_is_in_time",
        "AustrianLegalLean.BVergG2018.Suitability.before_signing_is_stricter",
        "AustrianLegalLean.BVergG2018.Suitability.not_binding_not_repairable",
        "AustrianLegalLean.BVergG2018.Suitability.Granted.by_in_time",
        "AustrianLegalLean.BVergG2018.Suitability.Granted.by_late",
        "AustrianLegalLean.BVergG2018.Suitability.assess_sound",
        "AustrianLegalLean.BVergG2018.Suitability.assess_open_witness",
        "AustrianLegalLean.BVergG2018.Suitability.not_certain_of_mem",
        "AustrianLegalLean.BVergG2018.Suitability.late_old_law_never_certain",
        "AustrianLegalLean.BVergG2018.Suitability.signature_never_cures",
        "AustrianLegalLean.BVergG2018.Suitability.between_demands_open",
        "AustrianLegalLean.BVergG2018.Suitability.all_demands_met",
        "AustrianLegalLean.BVergG2018.Suitability.suitability_cases_checked",
        "AustrianLegalLean.BVergG2018.Suitability.suitability_cases_ids_unique"] },
    { ruleId := "dates", sources := [],
      theorems := ["AustrianLegalLean.Dates.citedDates_calendar", "AustrianLegalLean.Dates.september31_rejected"] },
    { ruleId := "fineReferences", sources := [],
      theorems := ["AustrianLegalLean.Refs.resolved_or_dangling",
        "AustrianLegalLean.FineRefs.BVergG2018.units_sorted",
        "AustrianLegalLean.FineRefs.BVergG2018.dangling_exact",
        "AustrianLegalLean.FineRefs.BVergG2018.everyReference",
        "AustrianLegalLean.FineRefs.BVergGKonz2018.units_sorted",
        "AustrianLegalLean.FineRefs.BVergGKonz2018.dangling_exact",
        "AustrianLegalLean.FineRefs.BVergGKonz2018.everyReference",
        "AustrianLegalLean.FineRefs.BVergGVS2012.units_sorted",
        "AustrianLegalLean.FineRefs.BVergGVS2012.dangling_exact",
        "AustrianLegalLean.FineRefs.BVergGVS2012.everyReference",
        "AustrianLegalLean.FineRefs.ABGB.units_sorted",
        "AustrianLegalLean.FineRefs.ABGB.dangling_exact",
        "AustrianLegalLean.FineRefs.ABGB.everyReference",
        "AustrianLegalLean.FineRefs.MRG.units_sorted",
        "AustrianLegalLean.FineRefs.MRG.dangling_exact",
        "AustrianLegalLean.FineRefs.MRG.everyReference"] },
    { ruleId := "references", sources := [],
      theorems := ["AustrianLegalLean.Refs.Tree.ok_lt", "AustrianLegalLean.Refs.Tree.ok_gt",
        "AustrianLegalLean.Refs.Tree.contains_iff", "AustrianLegalLean.Refs.Tree.keys_eq",
        "AustrianLegalLean.Refs.keyOf_injective_on", "AustrianLegalLean.Refs.resolved_of_contains",
        "AustrianLegalLean.Refs.dangling_of_filter", "AustrianLegalLean.Refs.every_reference",
        "AustrianLegalLean.Refs.all_resolve",
        "AustrianLegalLean.Refs.BVergG2018.inForce_sorted", "AustrianLegalLean.Refs.BVergG2018.inForce_keys",
        "AustrianLegalLean.Refs.BVergG2018.keys_distinct", "AustrianLegalLean.Refs.BVergG2018.dangling_refs",
        "AustrianLegalLean.Refs.BVergG2018.dangling_targets", "AustrianLegalLean.Refs.BVergG2018.dangling_sources",
        "AustrianLegalLean.Refs.BVergG2018.allResolve",
        "AustrianLegalLean.Refs.BVergGKonz2018.inForce_sorted", "AustrianLegalLean.Refs.BVergGKonz2018.inForce_keys",
        "AustrianLegalLean.Refs.BVergGKonz2018.keys_distinct", "AustrianLegalLean.Refs.BVergGKonz2018.dangling_refs",
        "AustrianLegalLean.Refs.BVergGKonz2018.dangling_targets", "AustrianLegalLean.Refs.BVergGKonz2018.dangling_sources",
        "AustrianLegalLean.Refs.BVergGKonz2018.allResolve",
        "AustrianLegalLean.Refs.BVergGVS2012.inForce_sorted", "AustrianLegalLean.Refs.BVergGVS2012.inForce_keys",
        "AustrianLegalLean.Refs.BVergGVS2012.keys_distinct", "AustrianLegalLean.Refs.BVergGVS2012.dangling_refs",
        "AustrianLegalLean.Refs.BVergGVS2012.dangling_targets", "AustrianLegalLean.Refs.BVergGVS2012.dangling_sources",
        "AustrianLegalLean.Refs.BVergGVS2012.allResolve",
        "AustrianLegalLean.Refs.ABGB.inForce_sorted", "AustrianLegalLean.Refs.ABGB.inForce_keys",
        "AustrianLegalLean.Refs.ABGB.keys_distinct", "AustrianLegalLean.Refs.ABGB.dangling_refs",
        "AustrianLegalLean.Refs.ABGB.dangling_targets", "AustrianLegalLean.Refs.ABGB.dangling_sources",
        "AustrianLegalLean.Refs.ABGB.everyReference",
        "AustrianLegalLean.Refs.MRG.inForce_sorted",
        "AustrianLegalLean.Refs.MRG.inForce_keys",
        "AustrianLegalLean.Refs.MRG.keys_distinct",
        "AustrianLegalLean.Refs.MRG.dangling_refs",
        "AustrianLegalLean.Refs.MRG.dangling_targets",
        "AustrianLegalLean.Refs.MRG.dangling_sources",
        "AustrianLegalLean.Refs.MRG.everyReference",
        "AustrianLegalLean.Refs.BOfuerWien.inForce_sorted",
        "AustrianLegalLean.Refs.BOfuerWien.inForce_keys",
        "AustrianLegalLean.Refs.BOfuerWien.keys_distinct",
        "AustrianLegalLean.Refs.BOfuerWien.dangling_refs",
        "AustrianLegalLean.Refs.BOfuerWien.dangling_targets",
        "AustrianLegalLean.Refs.BOfuerWien.dangling_sources",
        "AustrianLegalLean.Refs.BOfuerWien.allResolve",
        "AustrianLegalLean.Refs.NOeBO2014.inForce_sorted",
        "AustrianLegalLean.Refs.NOeBO2014.inForce_keys",
        "AustrianLegalLean.Refs.NOeBO2014.keys_distinct",
        "AustrianLegalLean.Refs.NOeBO2014.dangling_refs",
        "AustrianLegalLean.Refs.NOeBO2014.dangling_targets",
        "AustrianLegalLean.Refs.NOeBO2014.dangling_sources",
        "AustrianLegalLean.Refs.NOeBO2014.allResolve",
        "AustrianLegalLean.Refs.OoeBauO1994.inForce_sorted",
        "AustrianLegalLean.Refs.OoeBauO1994.inForce_keys",
        "AustrianLegalLean.Refs.OoeBauO1994.keys_distinct",
        "AustrianLegalLean.Refs.OoeBauO1994.dangling_refs",
        "AustrianLegalLean.Refs.OoeBauO1994.dangling_targets",
        "AustrianLegalLean.Refs.OoeBauO1994.dangling_sources",
        "AustrianLegalLean.Refs.OoeBauO1994.allResolve",
        "AustrianLegalLean.Refs.StmkBauG.inForce_sorted",
        "AustrianLegalLean.Refs.StmkBauG.inForce_keys",
        "AustrianLegalLean.Refs.StmkBauG.keys_distinct",
        "AustrianLegalLean.Refs.StmkBauG.dangling_refs",
        "AustrianLegalLean.Refs.StmkBauG.dangling_targets",
        "AustrianLegalLean.Refs.StmkBauG.dangling_sources",
        "AustrianLegalLean.Refs.StmkBauG.allResolve",
        "AustrianLegalLean.Refs.TBO2022.inForce_sorted",
        "AustrianLegalLean.Refs.TBO2022.inForce_keys",
        "AustrianLegalLean.Refs.TBO2022.keys_distinct",
        "AustrianLegalLean.Refs.TBO2022.dangling_refs",
        "AustrianLegalLean.Refs.TBO2022.dangling_targets",
        "AustrianLegalLean.Refs.TBO2022.dangling_sources",
        "AustrianLegalLean.Refs.TBO2022.allResolve",
        "AustrianLegalLean.Refs.KBO1996.inForce_sorted",
        "AustrianLegalLean.Refs.KBO1996.inForce_keys",
        "AustrianLegalLean.Refs.KBO1996.keys_distinct",
        "AustrianLegalLean.Refs.KBO1996.dangling_refs",
        "AustrianLegalLean.Refs.KBO1996.dangling_targets",
        "AustrianLegalLean.Refs.KBO1996.dangling_sources",
        "AustrianLegalLean.Refs.KBO1996.everyReference",
        "AustrianLegalLean.Refs.SbgBauPolG.inForce_sorted",
        "AustrianLegalLean.Refs.SbgBauPolG.inForce_keys",
        "AustrianLegalLean.Refs.SbgBauPolG.keys_distinct",
        "AustrianLegalLean.Refs.SbgBauPolG.dangling_refs",
        "AustrianLegalLean.Refs.SbgBauPolG.dangling_targets",
        "AustrianLegalLean.Refs.SbgBauPolG.dangling_sources",
        "AustrianLegalLean.Refs.SbgBauPolG.allResolve",
        "AustrianLegalLean.Refs.SbgBauTG2015.inForce_sorted",
        "AustrianLegalLean.Refs.SbgBauTG2015.inForce_keys",
        "AustrianLegalLean.Refs.SbgBauTG2015.keys_distinct",
        "AustrianLegalLean.Refs.SbgBauTG2015.dangling_refs",
        "AustrianLegalLean.Refs.SbgBauTG2015.dangling_targets",
        "AustrianLegalLean.Refs.SbgBauTG2015.dangling_sources",
        "AustrianLegalLean.Refs.SbgBauTG2015.allResolve",
        "AustrianLegalLean.Refs.VbgBauG.inForce_sorted",
        "AustrianLegalLean.Refs.VbgBauG.inForce_keys",
        "AustrianLegalLean.Refs.VbgBauG.keys_distinct",
        "AustrianLegalLean.Refs.VbgBauG.dangling_refs",
        "AustrianLegalLean.Refs.VbgBauG.dangling_targets",
        "AustrianLegalLean.Refs.VbgBauG.dangling_sources",
        "AustrianLegalLean.Refs.VbgBauG.allResolve",
        "AustrianLegalLean.Refs.BgldBauG.inForce_sorted",
        "AustrianLegalLean.Refs.BgldBauG.inForce_keys",
        "AustrianLegalLean.Refs.BgldBauG.keys_distinct",
        "AustrianLegalLean.Refs.BgldBauG.dangling_refs",
        "AustrianLegalLean.Refs.BgldBauG.dangling_targets",
        "AustrianLegalLean.Refs.BgldBauG.dangling_sources",
        "AustrianLegalLean.Refs.BgldBauG.allResolve"] } ]

/-! ### Querverweise -/

/-- Querverweisprüfung einer Vorschrift: Die Zahlen und die Liste ohne Ziel stammen aus
    der erzeugten Datei, der Nachweis ist der Satz, der die Auflösung aller inneren
    Verweise bindet. -/
structure ReferenceAudit where
  law : String
  sourceId : String
  inForce : Nat
  references : Nat
  dangling : List Refs.Ref
  proof : String

/-- Die Prüfungen der Vorschriften in der Reihenfolge des Manifests. -/
def referenceAudits : List ReferenceAudit :=
  [ { law := "BVergG 2018", sourceId := "ris-brkons-bvergg2018-20261210",
      inForce := Refs.BVergG2018.inForceKeys.length, references := Refs.BVergG2018.references.length,
      dangling := Refs.BVergG2018.danglingRefs, proof := "AustrianLegalLean.Refs.BVergG2018.allResolve" },
    { law := "BVergGKonz 2018", sourceId := "ris-brkons-bverggkonz2018-20261210",
      inForce := Refs.BVergGKonz2018.inForceKeys.length, references := Refs.BVergGKonz2018.references.length,
      dangling := Refs.BVergGKonz2018.danglingRefs, proof := "AustrianLegalLean.Refs.BVergGKonz2018.allResolve" },
    { law := "BVergGVS 2012", sourceId := "ris-brkons-bverggvs2012-20261210",
      inForce := Refs.BVergGVS2012.inForceKeys.length, references := Refs.BVergGVS2012.references.length,
      dangling := Refs.BVergGVS2012.danglingRefs, proof := "AustrianLegalLean.Refs.BVergGVS2012.allResolve" },
    { law := "ABGB", sourceId := "ris-brkons-abgb-20261210",
      inForce := Refs.ABGB.inForceKeys.length, references := Refs.ABGB.references.length,
      dangling := Refs.ABGB.danglingRefs, proof := "AustrianLegalLean.Refs.ABGB.everyReference" },
    { law := "MRG", sourceId := "ris-brkons-mrg-20261210",
      inForce := Refs.MRG.inForceKeys.length, references := Refs.MRG.references.length,
      dangling := Refs.MRG.danglingRefs, proof := "AustrianLegalLean.Refs.MRG.everyReference" },
    { law := "BO für Wien", sourceId := "ris-lrkons-bofuerwien-20261210",
      inForce := Refs.BOfuerWien.inForceKeys.length, references := Refs.BOfuerWien.references.length,
      dangling := Refs.BOfuerWien.danglingRefs, proof := "AustrianLegalLean.Refs.BOfuerWien.allResolve" },
    { law := "NÖ BO 2014", sourceId := "ris-lrkons-noebo2014-20261210",
      inForce := Refs.NOeBO2014.inForceKeys.length, references := Refs.NOeBO2014.references.length,
      dangling := Refs.NOeBO2014.danglingRefs, proof := "AustrianLegalLean.Refs.NOeBO2014.allResolve" },
    { law := "Oö. BauO 1994", sourceId := "ris-lrkons-ooebauo1994-20261210",
      inForce := Refs.OoeBauO1994.inForceKeys.length, references := Refs.OoeBauO1994.references.length,
      dangling := Refs.OoeBauO1994.danglingRefs, proof := "AustrianLegalLean.Refs.OoeBauO1994.allResolve" },
    { law := "Stmk. BauG", sourceId := "ris-lrkons-stmkbaug-20261210",
      inForce := Refs.StmkBauG.inForceKeys.length, references := Refs.StmkBauG.references.length,
      dangling := Refs.StmkBauG.danglingRefs, proof := "AustrianLegalLean.Refs.StmkBauG.allResolve" },
    { law := "TBO 2022", sourceId := "ris-lrkons-tbo2022-20261210",
      inForce := Refs.TBO2022.inForceKeys.length, references := Refs.TBO2022.references.length,
      dangling := Refs.TBO2022.danglingRefs, proof := "AustrianLegalLean.Refs.TBO2022.allResolve" },
    { law := "K-BO 1996", sourceId := "ris-lrkons-kbo1996-20261210",
      inForce := Refs.KBO1996.inForceKeys.length, references := Refs.KBO1996.references.length,
      dangling := Refs.KBO1996.danglingRefs, proof := "AustrianLegalLean.Refs.KBO1996.everyReference" },
    { law := "Sbg. BauPolG", sourceId := "ris-lrkons-sbgbaupolg-20261210",
      inForce := Refs.SbgBauPolG.inForceKeys.length, references := Refs.SbgBauPolG.references.length,
      dangling := Refs.SbgBauPolG.danglingRefs, proof := "AustrianLegalLean.Refs.SbgBauPolG.allResolve" },
    { law := "Sbg. BauTG 2015", sourceId := "ris-lrkons-sbgbautg2015-20261210",
      inForce := Refs.SbgBauTG2015.inForceKeys.length, references := Refs.SbgBauTG2015.references.length,
      dangling := Refs.SbgBauTG2015.danglingRefs, proof := "AustrianLegalLean.Refs.SbgBauTG2015.allResolve" },
    { law := "Vbg. BauG", sourceId := "ris-lrkons-vbgbaug-20261210",
      inForce := Refs.VbgBauG.inForceKeys.length, references := Refs.VbgBauG.references.length,
      dangling := Refs.VbgBauG.danglingRefs, proof := "AustrianLegalLean.Refs.VbgBauG.allResolve" },
    { law := "Bgld. BauG", sourceId := "ris-lrkons-bgldbaug-20261210",
      inForce := Refs.BgldBauG.inForceKeys.length, references := Refs.BgldBauG.references.length,
      dangling := Refs.BgldBauG.danglingRefs, proof := "AustrianLegalLean.Refs.BgldBauG.allResolve" } ]

/-- Eine Zeile je Vorschrift: innere Verweise, geltende Stellen, Verweise ohne Ziel. -/
def referenceText (audit : ReferenceAudit) : String :=
  s!"{audit.law}: {audit.references} innere Verweise gegen {audit.inForce} geltende Stellen, " ++
  (if audit.dangling.isEmpty then "alle lösen sich auf."
  else String.intercalate "; " (audit.dangling.map fun ref => s!"{ref.source} → § {ref.target} ohne geltende Stelle") ++ ".")

/-- Dieselbe Prüfung auf Absatz-, Ziffern- und Buchstabenebene. -/
structure FineAudit where
  law : String
  references : Nat
  dangling : List Refs.FineRef
  proof : String

def fineAudits : List FineAudit :=
  [ { law := "BVergG 2018", references := FineRefs.BVergG2018.references.length, dangling := FineRefs.BVergG2018.dangling,
      proof := "AustrianLegalLean.FineRefs.BVergG2018.everyReference" },
    { law := "BVergGKonz 2018", references := FineRefs.BVergGKonz2018.references.length, dangling := FineRefs.BVergGKonz2018.dangling,
      proof := "AustrianLegalLean.FineRefs.BVergGKonz2018.everyReference" },
    { law := "BVergGVS 2012", references := FineRefs.BVergGVS2012.references.length, dangling := FineRefs.BVergGVS2012.dangling,
      proof := "AustrianLegalLean.FineRefs.BVergGVS2012.everyReference" },
    { law := "ABGB", references := FineRefs.ABGB.references.length, dangling := FineRefs.ABGB.dangling,
      proof := "AustrianLegalLean.FineRefs.ABGB.everyReference" },
    { law := "MRG", references := FineRefs.MRG.references.length, dangling := FineRefs.MRG.dangling,
      proof := "AustrianLegalLean.FineRefs.MRG.everyReference" } ]

def stelleText (s : Refs.Stelle) : String :=
  "§ " ++ s.paragraph ++ (if s.absatz.isEmpty then "" else " Abs. " ++ s.absatz) ++
    (if s.ziffer.isEmpty then "" else " Z " ++ s.ziffer) ++ (if s.buchstabe.isEmpty then "" else " lit. " ++ s.buchstabe)

structure Estimation where
  id : String
  description : String
  value : Nat
  sources : List String

/-- Rechenbeispiele zum geschätzten Auftragswert. -/
def estimations : List Estimation :=
  [ { id := "total", description := "Grundwert 100 000, Optionen 20 000, Verlängerungen 5 000 Euro ohne Umsatzsteuer.",
      value := estimatedTotal 100000 20000 5000, sources := [Statement.totalWithoutVat, Statement.optionsExtensions] },
    { id := "rental-12", description := "Miete zwölf Monate, Entgelte 12 000, Restwert 5 000, Monatsentgelt 1 000 Euro.",
      value := rentalValue (.fixed 12) 12000 5000 1000, sources := [Statement.rentalShort] },
    { id := "rental-13", description := "Miete 13 Monate, Entgelte 13 000, Restwert 5 000, Monatsentgelt 1 000 Euro.",
      value := rentalValue (.fixed 13) 13000 5000 1000, sources := [Statement.rentalLong] },
    { id := "rental-open", description := "Unbefristetes Leasing, Monatsentgelt 1 000 Euro.",
      value := rentalValue .openEnded 0 0 1000, sources := [Statement.rentalOpen] },
    { id := "service-48", description := "Dienstleistung ohne Gesamtpreis, 48 Monate, Laufzeitwert 96 000, Monatsentgelt 2 000 Euro.",
      value := serviceValue (.fixed 48) 96000 2000, sources := [Statement.serviceShort] },
    { id := "service-49", description := "Dienstleistung ohne Gesamtpreis, 49 Monate, Laufzeitwert 98 000, Monatsentgelt 2 000 Euro.",
      value := serviceValue (.fixed 49) 98000 2000, sources := [Statement.serviceLong] } ]

def estimationJson (e : Estimation) : String :=
  obj [("id", str e.id), ("description", str e.description), ("value", num e.value),
    ("text", str (euro e.value ++ " Euro")), ("sources", strings e.sources)]

def refJson (ref : Refs.Ref) : String :=
  obj [("source", str ref.source), ("target", str ref.target), ("quote", str ref.quote)]

def referenceAuditJson (audit : ReferenceAudit) : String :=
  obj [("law", str audit.law), ("sourceId", str audit.sourceId), ("inForce", num audit.inForce),
    ("references", num audit.references), ("dangling", arrayOf refJson audit.dangling),
    ("proof", str audit.proof)]

def fineAuditJson (audit : FineAudit) : String :=
  obj [("law", str audit.law), ("references", num audit.references),
    ("dangling", arrayOf (fun r => obj [("source", str r.source), ("target", str (stelleText r.target))]) audit.dangling),
    ("proof", str audit.proof)]

/-- Ein Befund: eine Auffälligkeit in den Quellen mit ihrer Grundlage.
    `basis` ist "proved" (Lean-Kernel), "mechanical" (Skript) oder "reading" (nur gelesen). -/
structure Observation where
  id : String
  /-- Familie und Art nach dem Standards-Entwurf 0.1 von lexifina/awesome-formal-law, ergänzt um eigene Arten. -/
  family : String
  kind : String
  /-- "fault": mutmaßlicher Fehler im Gesetzestext; "observation": Auffälligkeit ohne diese Behauptung. -/
  claim : String
  text : String
  /-- "proved", "mechanical" oder "reading". -/
  basis : String
  evidence : String
  citation : String
  /-- RIS-Dokument, in dem `words` wörtlich steht. -/
  document : String
  words : String
  targetCitation : String := ""
  theorems : List String := []
  sources : List String := []

/-- Befundverzeichnis. Bewiesene Befunde nennen ihre Sätze; der Gesamtlauf prüft,
    dass diese im Axiomaudit stehen und dass `words` im Dokument steht. Ob ein
    Befund ein Fehler im Gesetz ist, entscheidet die fachjuristische Prüfung. -/
def observations : List Observation :=
  [ { id := "abgb-870-dead-reference", family := "reference", kind := "refToInactive", claim := "fault",
      basis := "proved",
      text := "ABGB § 870 verweist auf § 55, der 1938 außer Kraft getreten ist.",
      evidence := "Querverweisprüfung in Lean",
      citation := "ABGB § 870", document := "NOR12018593",
      words := "durch List oder durch ungerechte und gegründete Furcht (§ 55) zu einem Vertrage veranlaßt worden",
      targetCitation := "ABGB § 55",
      theorems := ["AustrianLegalLean.Refs.ABGB.dangling_refs", "AustrianLegalLean.Refs.ABGB.everyReference"] },
    { id := "abgb-904-dead-reference", family := "reference", kind := "refToInactive", claim := "fault",
      basis := "proved",
      text := "ABGB § 904 verweist auf die §§ 704 bis 706; § 704 ist außer Kraft getreten.",
      evidence := "Querverweisprüfung in Lean; §§ 705 und 706 gelten",
      citation := "ABGB § 904", document := "NOR12018628",
      words := "welche oben (§§ 704 – 706) in Rücksicht",
      targetCitation := "ABGB § 704",
      theorems := ["AustrianLegalLean.Refs.ABGB.dangling_refs", "AustrianLegalLean.Refs.ABGB.everyReference"] },
    { id := "abgb-953-dead-reference", family := "reference", kind := "refToInactive", claim := "observation",
      basis := "proved",
      text := "ABGB § 953 verweist auf § 952, der seit 1.1.2017 außer Kraft ist. Laut Anmerkung im RIS ist die Anfechtung durch Gläubiger nach § 953 selbst durch § 29 IO und § 3 der Anfechtungsordnung überholt.",
      evidence := "Querverweisprüfung in Lean; die Anmerkung ist gelesen",
      citation := "ABGB § 953", document := "NOR12018679",
      words := "Unter eben dieser (§. 952) Beschränkung",
      targetCitation := "ABGB § 952",
      theorems := ["AustrianLegalLean.Refs.ABGB.dangling_refs", "AustrianLegalLean.Refs.ABGB.everyReference"] },
    { id := "bvergg-44-2-z-2-removed", family := "reference", kind := "refToInactive", claim := "fault", basis := "proved",
      text := "BVergG 2018 § 64 Abs. 4, § 131 Abs. 3 und § 143 Abs. 2 Z 2 verweisen auf § 44 Abs. 2 Z 2. Seit 1.3.2026 hat § 44 Abs. 2 keine Ziffern mehr; der Inhalt der früheren Z 2 steht jetzt im Absatz selbst.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; frühere Fassung NOR40206745. Zuerst verzeichnet in austrian-law-lean (13.12.2026)",
      citation := "BVergG 2018 § 143 Abs. 2 Z 2", document := "NOR40276076",
      words := "37 Abs. 1 Z 4 oder 5 oder 44 Abs. 2 Z 2 durchgeführt wurde", targetCitation := "BVergG 2018 § 44 Abs. 2 Z 2",
      theorems := ["AustrianLegalLean.FineRefs.BVergG2018.dangling_exact", "AustrianLegalLean.FineRefs.BVergG2018.everyReference"] },
    { id := "bvergg-64-6-removed", family := "reference", kind := "refToInactive", claim := "fault", basis := "proved",
      text := "BVergG 2018 § 151 Abs. 8 erklärt § 64 Abs. 6 für sinngemäß anwendbar; dieser Absatz ist seit 1.10.2026 aufgehoben.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; frühere Fassung NOR40207189",
      citation := "BVergG 2018 § 151 Abs. 8", document := "NOR40276081",
      words := "gelten die §§ 58 und 64 Abs. 6 sinngemäß", targetCitation := "BVergG 2018 § 64 Abs. 6",
      theorems := ["AustrianLegalLean.FineRefs.BVergG2018.dangling_exact", "AustrianLegalLean.FineRefs.BVergG2018.everyReference"] },
    { id := "bvergg-234-6-removed", family := "reference", kind := "refToInactive", claim := "fault", basis := "proved",
      text := "BVergG 2018 § 312 Abs. 8 erklärt § 234 Abs. 6 für sinngemäß anwendbar; dieser Absatz ist seit 1.10.2026 aufgehoben.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; frühere Fassung NOR40207195",
      citation := "BVergG 2018 § 312 Abs. 8", document := "NOR40276126",
      words := "gelten die §§ 227 und 234 Abs. 6 sinngemäß", targetCitation := "BVergG 2018 § 234 Abs. 6",
      theorems := ["AustrianLegalLean.FineRefs.BVergG2018.dangling_exact", "AustrianLegalLean.FineRefs.BVergG2018.everyReference"] },
    { id := "bvergg-340-1-z-2-removed", family := "reference", kind := "refToInactive", claim := "fault", basis := "proved",
      text := "Die Vollzugsklausel BVergG 2018 § 380 Abs. 1 Z 7 nennt § 340 Abs. 1 Z 2. § 340 ist seit 1.3.2026 neu gefasst, sein Abs. 1 hat keine Ziffern mehr.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; frühere Fassung NOR40207041",
      citation := "BVergG 2018 § 380 Abs. 1 Z 7", document := "NOR40276157",
      words := "309 Abs. 2, 340 Abs. 1 Z 2, 360 Abs. 2", targetCitation := "BVergG 2018 § 340 Abs. 1 Z 2",
      theorems := ["AustrianLegalLean.FineRefs.BVergG2018.dangling_exact", "AustrianLegalLean.FineRefs.BVergG2018.everyReference"] },
    { id := "bverggvs-30-9-removed", family := "reference", kind := "refToInactive", claim := "fault", basis := "proved",
      text := "BVergGVS 2012 § 30 Abs. 2 nennt die Vorschriften der Abs. 3 bis 9. Seit 1.10.2026 endet § 30 mit Abs. 8; der frühere Abs. 9 (Vergabevermerk) ist jetzt Abs. 8.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; frühere Fassung NOR40275255",
      citation := "BVergGVS 2012 § 30 Abs. 2", document := "NOR40275256",
      words := "sowie die Vorschriften der Abs. 3 bis 9", targetCitation := "BVergGVS 2012 § 30 Abs. 9",
      theorems := ["AustrianLegalLean.FineRefs.BVergGVS2012.dangling_exact", "AustrianLegalLean.FineRefs.BVergGVS2012.everyReference"] },
    { id := "bverggvs-112-4-framework", family := "reference", kind := "danglingRef", claim := "fault", basis := "proved",
      text := "BVergGVS 2012 § 112 Abs. 4 spricht von Rahmenvereinbarungen gemäß § 30 Abs. 3 oder 4 Z 1. § 30 Abs. 4 hat keine Ziffern und hatte in keiner Fassung welche. Gemeint ist vermutlich § 130: Er regelt die Vergabe auf Grund von Rahmenvereinbarungen und hat Abs. 3 und Abs. 4 Z 1.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; dass § 130 gemeint ist, ist gelesen",
      citation := "BVergGVS 2012 § 112 Abs. 4", document := "NOR40275287",
      words := "auf Grundlage von Rahmenvereinbarungen gemäß § 30 Abs. 3 oder 4 Z 1 vergeben wurden", targetCitation := "BVergGVS 2012 § 30 Abs. 4 Z 1",
      theorems := ["AustrianLegalLean.FineRefs.BVergGVS2012.dangling_exact", "AustrianLegalLean.FineRefs.BVergGVS2012.everyReference"] },
    { id := "bverggvs-95-3-numbers", family := "reference", kind := "danglingRef", claim := "fault", basis := "proved",
      text := "BVergGVS 2012 § 95 Abs. 3 nennt § 31 Abs. 1 Z 3 und 4; § 31 Abs. 1 hat nur Z 1 und 2, in jeder Fassung seit 2012. Ebenso nennt er § 25 Abs. 1 Z 3, 4, 9 und 10, obwohl § 25 keine Absätze hat.",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; alle Fassungen der §§ 25 und 31 im Archiv",
      citation := "BVergGVS 2012 § 95 Abs. 3", document := "NOR40136447",
      words := "25 Abs. 1 Z 3, 4, 9 und 10, 31 Abs. 1 Z 3 und 4", targetCitation := "BVergGVS 2012 § 31 Abs. 1 Z 3 und 4",
      theorems := ["AustrianLegalLean.FineRefs.BVergGVS2012.dangling_exact", "AustrianLegalLean.FineRefs.BVergGVS2012.everyReference"] },
    { id := "bverggvs-paragraph-labels", family := "reference", kind := "danglingRef", claim := "observation", basis := "proved",
      text := "Drei Verweise im BVergGVS 2012 bezeichnen den Absatz falsch, die gemeinte Ziffer ist erkennbar: § 3 Z 45 nennt § 1 Abs. 1 Z 1 (§ 1 hat seit 2013 keine Absätze), § 25 Z 6 nennt § 9 Z 15 (richtig: Abs. 1 Z 15), § 57 Abs. 2 nennt § 25 Abs. 1 Z 10 (§ 25 hat keine Absätze).",
      evidence := "Querverweisprüfung auf Absatz- und Ziffernebene in Lean; welche Ziffer gemeint ist, ist gelesen",
      citation := "BVergGVS 2012 § 3 Z 45", document := "NOR40275246",
      words := "andere als die in § 1 Abs. 1 Z 1 genannten Leistungsgegenstände", targetCitation := "BVergGVS 2012 § 1 Z 1",
      theorems := ["AustrianLegalLean.FineRefs.BVergGVS2012.dangling_exact", "AustrianLegalLean.FineRefs.BVergGVS2012.everyReference"] },
    { id := "mrg-59-29a-repealed", family := "reference", kind := "refToInactive", claim := "fault", basis := "proved",
      text := "Die Vollzugsklausel MRG § 59 weist den Landesregierungen den § 29a zu. § 29a ist seit der Novelle BGBl. I Nr. 36/2000 außer Kraft.",
      evidence := "Querverweisprüfung in Lean; letzte Fassung des § 29a im Verlauf: NOR12037222, bis 30.6.2000",
      citation := "MRG § 59", document := "NOR12039919",
      words := "die Landesregierungen hinsichtlich des § 29a und des § 54", targetCitation := "MRG § 29a",
      theorems := ["AustrianLegalLean.Refs.MRG.dangling_refs", "AustrianLegalLean.Refs.MRG.everyReference"] },
    { id := "mrg-37-44-repealed", family := "reference", kind := "refToInactive", claim := "observation", basis := "proved",
      text := "MRG § 37 zählt bei der Angemessenheit des Hauptmietzinses auch § 44 auf. § 44 ist seit der Novelle BGBl. I Nr. 36/2000 außer Kraft, § 37 wurde zuletzt mit 1.1.2026 geändert. Die Nennung kann Altfällen dienen; ob sie überholt ist, ist nicht geprüft.",
      evidence := "Querverweisprüfung in Lean; letzte Fassung des § 44 im Verlauf: NOR12040723, bis 30.6.2000",
      citation := "MRG § 37", document := "NOR40273696",
      words := "(§§ 12a, 16, 43, 44, 45, 46, 46a, 46c)", targetCitation := "MRG § 44",
      theorems := ["AustrianLegalLean.Refs.MRG.dangling_refs", "AustrianLegalLean.Refs.MRG.everyReference"] },
    { id := "kbo-7-7b-unnamed-law", family := "reference", kind := "danglingRef", claim := "observation", basis := "proved",
      text := "K-BO 1996 § 7 Abs. 3 spricht von einem überörtlichen Entwicklungsprogramm im Sinne von § 7b. Die Kärntner Bauordnung hat keinen § 7b, auch nicht im Fassungsverlauf des RIS. Gemeint ist vermutlich das K-ROG 2021, das der Satz erst danach nennt; dieses Gesetz ist hier nicht archiviert.",
      evidence := "Querverweisprüfung in Lean; dass das K-ROG 2021 gemeint ist, ist gelesen",
      citation := "K-BO 1996 § 7 Abs. 3", document := "LKT40020954",
      words := "überörtlichen Entwicklungsprogramm im Sinne von § 7b", targetCitation := "K-BO 1996 § 7b",
      theorems := ["AustrianLegalLean.Refs.KBO1996.dangling_refs", "AustrianLegalLean.Refs.KBO1996.everyReference"] },
    { id := "lots-twenty-percent-readings", family := "logic", kind := "ambiguousScope", claim := "observation",
      basis := "reading",
      text := "Die 20-%-Grenze bei Losen (§ 14 Abs. 3, § 15 Abs. 4, § 16 Abs. 5) lässt zwei Lesarten zu: ob ein " ++
        "ausgewähltes Los ab der Losgrenze mitzählt. Sie führen an einem Grenzfall zu verschiedenen Ergebnissen.",
      evidence := "Dass der Text beide Lesarten zulässt, ist gelesen; dass sie abweichen, beweist lot_readings_differ",
      citation := "BVergG 2018 § 14 Abs. 3", document := "NOR40206715",
      words := "sofern der kumulierte Wert der vom öffentlichen Auftraggeber ausgewählten Lose 20% des kumulierten " ++
        "Wertes aller Lose nicht übersteigt",
      theorems := ["AustrianLegalLean.BVergG2018.lot_readings_differ",
        "AustrianLegalLean.BVergG2018.lotRange_unter_of_strict"],
      sources := [Statement.worksLotException, Statement.supplyLotException, Statement.serviceLotException] },
    { id := "kschw2026b-numbering", family := "numbering", kind := "designationGap", claim := "observation",
      basis := "mechanical",
      text := "BGBl. II Nr. 215/2026 führt im RIS nur § 3; §§ 1 und 2 kommen dort nicht vor.",
      evidence := "Inventarprüfung lehnt die Nummernfolge erwartungsgemäß ab",
      citation := "BGBl. II Nr. 215/2026 § 3", document := "NOR40279966",
      words := "§ 3. (1) Die Schwellenwerte in § 10 Abs. 1 und § 117" },
    { id := "bvergg-12-amounts-in-footnotes", family := "outdated", kind := "supersededFigure", claim := "observation",
      basis := "mechanical",
      text := "§ 12 Abs. 1 BVergG 2018 nennt im Gesetzestext die Beträge von 2018; die geltenden stehen nur in den Fußnoten.",
      evidence := "Fußnoten Anm. 1 bis 3 des RIS; das Skript vergleicht die Beträge",
      citation := "BVergG 2018 § 12 Abs. 1 Z 1, 3 und 4", document := "NOR40206713",
      words := "mindestens 144 000 Euro", targetCitation := "BVergG 2018 § 12 Anm. 1 bis 3",
      sources := [Statement.z1Central, Statement.z3Other, Statement.z4Works] ++ Statement.footnoteSources },
    { id := "kschw2026-retroactive-application", family := "logic", kind := "retroactiveApplication",
      claim := "observation", basis := "mechanical",
      text := "BGBl. II Nr. 214/2026 ist am 21.7.2026 kundgemacht und ab 1.1.2026 anzuwenden; der Schwellenwert der Z 1 " ++
        "sinkt dabei von 143 000 auf 140 000 Euro.",
      evidence := "Inkrafttretensdatum im RIS gegen den Wortlaut der Kundmachung; das Modell rechnet ab 1.1.2026",
      citation := "BGBl. II Nr. 214/2026 § 1 Abs. 2", document := "NOR40279933",
      words := "ab 1. Jänner 2026 anzuwenden",
      sources := ["kschw2026.1.1.z1-amount", "kschw2026.1.2.applicable-from"] } ]

def observationJson (o : Observation) : String :=
  obj [("id", str o.id), ("family", str o.family), ("kind", str o.kind), ("claim", str o.claim), ("text", str o.text),
    ("basis", str o.basis), ("evidence", str o.evidence), ("citation", str o.citation), ("document", str o.document),
    ("words", str o.words), ("targetCitation", str o.targetCitation), ("theorems", strings o.theorems),
    ("sources", strings o.sources)]

def ruleJson (rule : Rule) : String :=
  obj [("ruleId", str rule.ruleId), ("sources", strings rule.sources),
    ("theorems", strings rule.theorems)]

def sourceJson : String :=
  obj [("sourceId", str pinnedNormSet), ("fassungVom", str pinnedFassungVom),
    ("fassungAggregateSha256", str pinnedAggregate), ("manifest", str "sources/manifest.json"),
    ("documents", obj (documents.map fun (paragraph, id) => (paragraph, str id))),
    ("temporalApplicability", str "Schwellenwerte nach Stichtag; Übergangsrecht der Novellen ist nicht Gegenstand")]

def scope := "Geprüft werden die Schwellenwerte und die Bereichsbestimmung nach §§ 12 bis 16 BVergG 2018. " ++
  "Die Auftragsart, der Stichtag und der geschätzte Auftragswert sind Fallprämissen; " ++
  "Auftraggeberkategorie und Einstufung nach Anhang XVI können ungeklärt oder strittig bleiben. " ++
  "Vorausgesetzt ist ein öffentlicher Auftraggeber nach dem 2. Teil des Gesetzes (keine Sektorenauftraggeber, " ++
  "keine Konzessionen, keine Aufträge nach dem BVergGVS 2012). Wettbewerbe (§ 12 Abs. 2), die Einschränkung für das " ++
  "Bundesministerium für Landesverteidigung und das Übergangsrecht der Novellen sind nicht Teil des Modells."

def tagTermEffect : MRG.TermEffect → String
  | .expires => "expires"
  | .indefinite => "indefinite"

def termEffectText : MRG.TermEffect → String
  | .expires => "endet durch Zeitablauf"
  | .indefinite => "gilt als unbefristet"

def leaseScope := "Geprüft wird, ob eine Befristung nach § 29 Abs. 1 Z 3 MRG durchsetzbar ist (Schriftform, " ++
  "Mindestdauer bei Wohnungen, Übergangsrecht des § 49k Abs. 4). Dass § 29 MRG gilt (§ 1 MRG), die Schriftform, die " ++
  "Eigenschaft als Wohnung und die Unternehmereigenschaft des Vermieters sind Fallfeststellungen. Nicht modelliert " ++
  "sind Vereinbarungen vor dem 1.4.2009, das Kündigungsrecht des Mieters, Mietzins und Wertsicherung."

def leaseCaseJson (c : MRG.LeaseCase) : String :=
  let finding := MRG.assessLease c
  obj [
    ("id", str c.id), ("description", str c.description), ("applies", str (tagEvidence c.applies)),
    ("written", str (tagEvidence c.written)), ("dwelling", str (tagEvidence c.dwelling)),
    ("entrepreneur", str (tagEvidence c.entrepreneur)), ("agreedOn", str c.agreedOn.render),
    ("months", num c.months),
    ("sources", strings (MRG.leaseSources c)),
    ("finding", match finding with
      | .certain outcome => obj [("status", str "certain"), ("effect", str (tagTermEffect outcome)),
          ("text", str (termEffectText outcome)), ("reasons", array [])]
      | .open reason => obj [("status", str "open"), ("effect", "null"), ("text", str "offen"),
          ("reasons", strings (reason.splitOn "; "))])]

def leaseCaseText (c : MRG.LeaseCase) : String :=
  s!"{c.id} · {c.agreedOn.short} · {c.months} Monate\n  {c.description}\n  → " ++
    match MRG.assessLease c with
    | .certain outcome => termEffectText outcome
    | .open reason => "offen · " ++ reason

def tagKindOfCertificate : Certificates.Kind → String
  | .authorization => "authorization"
  | .wageRecord => "wageRecord"
  | .penaltyRecord => "penaltyRecord"
  | .criminalRecord => "criminalRecord"
  | .insolvencyFile => "insolvencyFile"
  | .companyRegister => "companyRegister"
  | .socialInsurance => "socialInsurance"
  | .taxArrears => "taxArrears"
  | .capacity => "capacity"

/-- Bezeichnung und Fundstelle im BVergG 2018. -/
def certificateLabel : Certificates.Kind → String × String
  | .authorization => ("Nachweis der Befugnis (Berufs- oder Handelsregister)", "§ 81 Abs. 1")
  | .wageRecord => ("Auskunft aus der Verwaltungsstrafevidenz nach § 35 LSD-BG", "§ 81 Abs. 2")
  | .penaltyRecord => ("Auskünfte aus den Verwaltungsstrafevidenzen nach § 28b AuslBG und § 35 LSD-BG", "§ 82 Abs. 3")
  | .criminalRecord => ("Strafregisterbescheinigung oder Registerauskunft für Verbände", "§ 82 Abs. 2 Z 1")
  | .insolvencyFile => ("Insolvenzdatei", "§ 82 Abs. 2 Z 2")
  | .companyRegister => ("Firmenbuchauszug und GISA-Auskunft", "§ 82 Abs. 2 Z 3")
  | .socialInsurance => ("Kontobestätigung oder Unbedenklichkeitsbescheinigung der Sozialversicherung", "§ 82 Abs. 2 Z 4")
  | .taxArrears => ("Rückstandsbescheinigung nach § 229a BAO", "§ 82 Abs. 2 Z 4")
  | .capacity => ("Nachweis der Leistungsfähigkeit", "§ 80 Abs. 1 Z 3 und 4")

def tagProcedure : Certificates.Procedure → String
  | .openProcedure => "open"
  | .restrictedWithNotice => "restrictedWithNotice"
  | .restrictedWithoutNotice => "restrictedWithoutNotice"
  | .negotiatedWithNotice => "negotiatedWithNotice"
  | .negotiatedWithoutNotice => "negotiatedWithoutNotice"
  | .openContest => "openContest"
  | .restrictedContest => "restrictedContest"
  | .invitedContest => "invitedContest"
  | .directAward => "directAward"
  | .directAwardWithNotice => "directAwardWithNotice"

def procedureLabel : Certificates.Procedure → String
  | .openProcedure => "offenes Verfahren"
  | .restrictedWithNotice => "nicht offenes Verfahren mit vorheriger Bekanntmachung"
  | .restrictedWithoutNotice => "nicht offenes Verfahren ohne vorherige Bekanntmachung"
  | .negotiatedWithNotice => "Verhandlungsverfahren mit vorheriger Bekanntmachung, wettbewerblicher Dialog, Innovationspartnerschaft"
  | .negotiatedWithoutNotice => "Verhandlungsverfahren ohne vorherige Bekanntmachung"
  | .openContest => "offener Wettbewerb"
  | .restrictedContest => "nicht offener Wettbewerb"
  | .invitedContest => "geladener Wettbewerb"
  | .directAward => "Direktvergabe"
  | .directAwardWithNotice => "Direktvergabe mit vorheriger Bekanntmachung"

def eventLabel : Certificates.Event → String
  | .opening => "Angebotsöffnung"
  | .requestDeadline => "Ablauf der Teilnahmeantragsfrist"
  | .invitation => "Aufforderung zur Angebotsabgabe"
  | .contestSubmission => "Vorlage der Wettbewerbsarbeiten"
  | .contestInvitation => "Aufforderung zur Vorlage von Wettbewerbsarbeiten"
  | .award => "Zuschlag"

def groundText : Certificates.Ground → String
  | .tooOld => "zu alt"
  | .tooLate => "nach dem maßgeblichen Tag ausgestellt"
  | .notLatest => "nicht letztgültig"

def tagGround : Certificates.Ground → String
  | .tooOld => "tooOld"
  | .tooLate => "tooLate"
  | .notLatest => "notLatest"

def certificateScope := "Geprüft wird nur, ob ein Eignungsnachweis nach seinem Datum verwendbar ist (§§ 46, 47, 79, 81, 82 " ++
  "BVergG 2018, für öffentliche Auftraggeber nach dem 2. Teil). Das Gesetz nennt ein Höchstalter nur für Auskünfte, die der " ++
  "Auftraggeber selbst einholt; für Nachweise der Bieter kommt es aus der Ausschreibung und ist Angabe des Falls. " ++
  "Verfahrensart, Tage und Inhalt des Nachweises sind Fallfeststellungen. Nicht modelliert sind Rahmenvereinbarungen und " ++
  "dynamische Beschaffungssysteme, der spätere Verlust der Eignung, die Nachforderung fehlender Nachweise, Form und Unterschrift, Verfahren vor 2020."

def optional (encode : α → String) : Option α → String
  | some value => encode value
  | none => "null"

def dateJson (day : Option Date) : String := optional (fun d => str d.render) day

def certificateText (fits : Bool) : String := if fits then "nach Datum verwendbar" else "nicht verwendbar"

def certificateCaseJson (c : Certificates.CertificateCase) : String :=
  let finding := Certificates.assess c
  obj [
    ("id", str c.id), ("description", str c.description), ("kind", str (tagKindOfCertificate c.kind)),
    ("kindText", str (certificateLabel c.kind).1), ("procedure", str (tagProcedure c.procedure)),
    ("event", str (eventLabel c.procedure.event)),
    ("initiatedOn", str c.initiatedOn.render), ("eventOn", str c.eventOn.render), ("laterOn", dateJson c.laterOn),
    ("checkedOn", dateJson c.checkedOn), ("awardOn", dateJson c.awardOn), ("issued", dateJson c.issued),
    ("limitMonths", optional num c.limit), ("limitOn", dateJson c.limitOn),
    ("covers", str (tagEvidence c.covers)), ("newest", str (tagEvidence c.newest)),
    ("accurate", str (tagEvidence c.accurate)),
    ("decisiveDay", str c.decisive.render),
    ("statutoryMonths", optional num (Certificates.statutoryMonths c.kind c.procedure)),
    ("sources", strings (Certificates.certificateSources c)),
    ("finding", match finding with
      | .certain fits => obj [("status", str "certain"), ("fits", flag fits), ("text", str (certificateText fits)),
          ("grounds", strings ((Certificates.possibleGrounds c).map tagGround)),
          ("reasons", strings ((Certificates.possibleGrounds c).map groundText))]
      | .open reason => obj [("status", str "open"), ("fits", "null"), ("text", str "offen"),
          ("grounds", strings ((Certificates.possibleGrounds c).map tagGround)),
          ("reasons", strings (reason.splitOn "; "))])]

def certificateCaseText (c : Certificates.CertificateCase) : String :=
  s!"{c.id} · {(certificateLabel c.kind).1} · " ++
    (match c.issued with | some day => s!"ausgestellt {day.short}" | none => "undatiert") ++
    s!" · maßgeblich {c.decisive.short}\n  {c.description}\n  → " ++
    match Certificates.assess c with
    | .certain fits => certificateText fits ++
        (if fits then "" else " · " ++ String.intercalate ", " ((Certificates.possibleGrounds c).map groundText))
    | .open reason => "offen · " ++ reason

/-- Regeltabelle für andere Programme: was das Gesetz je Nachweis und Verfahrensart sagt. -/
def certificateRulesJson : String :=
  obj [
    ("schemaVersion", num 1), ("sourceId", str pinnedNormSet), ("fassungVom", str pinnedFassungVom),
    ("fassungAggregateSha256", str pinnedAggregate), ("scope", str certificateScope),
    ("newLawFrom", str Certificates.amendmentDate.render), ("coveredFrom", str Certificates.coveredFrom.render),
    ("evidence", arrayOf (fun kind => obj [
      ("kind", str (tagKindOfCertificate kind)), ("text", str (certificateLabel kind).1),
      ("citation", str ("BVergG 2018 " ++ (certificateLabel kind).2)),
      ("statutoryMaxAgeMonths", optional num (Certificates.statutoryMonths kind .openProcedure)),
      ("obtainedBy", str (if (Certificates.statutoryMonths kind .openProcedure).isSome then "authority" else "bidder")),
      ("maxAgeFromTender", flag (Certificates.statutoryMonths kind .openProcedure).isNone),
      ("mustBeLatest", flag (Certificates.requiresLatest kind .openProcedure)),
      ("laterDayPossible", flag (Certificates.deferrable kind)),
      ("sources", strings (Certificates.kindSources kind .openProcedure true)),
      ("sourcesBeforeNewLaw", strings (Certificates.kindSources kind .openProcedure false))]) Certificates.allKinds),
    ("procedures", arrayOf (fun p : Certificates.Procedure => obj [
      ("procedure", str (tagProcedure p)), ("text", str (procedureLabel p)), ("decisiveEvent", str (eventLabel p.event)),
      ("evidenceRulesApply", flag !p.direct), ("source", str p.statements.2),
      ("sourceBeforeNewLaw", str p.statements.1)]) Certificates.allProcedures),
    ("openReadings", arrayOf (fun (id, text, sheet) => obj [("id", str id), ("text", str text), ("review", str sheet)])
      [("counting", "Zählweise am Monatsende: rückwärts vom Bezugstag oder vorwärts vom Ausstellungstag", "L17"),
       ("ageDay", "Bezugstag der sechs Monate: Eignungszeitpunkt, Prüfung oder Zuschlag", "L18"),
       ("laterDated", "Nachweis nach dem maßgeblichen Tag ausgestellt: schadet das Datum oder entscheidet der Inhalt", "L19"),
       ("latest", "„letztgültig“: zuletzt ausgestellt oder am maßgeblichen Tag noch zutreffend", "L20")]),
    ("cases", arrayOf certificateCaseJson Certificates.certificateCases)]

def tagDocument : Signatures.Document → String
  | .tenderDocuments => "tenderDocuments"
  | .request => "request"
  | .offer => "offer"
  | .contestEntry => "contestEntry"
  | .orderConfirmation => "orderConfirmation"
  | .correction => "correction"
  | .juryRecord => "juryRecord"
  | .evidence => "evidence"

def documentLabel : Signatures.Document → String
  | .tenderDocuments => "Ausschreibungs- und Wettbewerbsunterlagen"
  | .request => "Teilnahmeantrag"
  | .offer => "Angebot"
  | .contestEntry => "Wettbewerbsarbeit"
  | .orderConfirmation => "Auftragsbestätigung"
  | .correction => "Korrektur oder Ergänzung eines Papierangebots"
  | .juryRecord => "Dokumentation des Preisgerichts"
  | .evidence => "Eignungsnachweis oder andere Beilage"

def tagChannel : Signatures.Channel → String
  | .electronic => "electronic"
  | .paper => "paper"

def tagMark : Signatures.Mark → String
  | .qualifiedSignature => "qualifiedSignature"
  | .qualifiedSeal => "qualifiedSeal"
  | .officialSignature => "officialSignature"
  | .simpleElectronic => "simpleElectronic"
  | .scanned => "scanned"
  | .handwritten => "handwritten"
  | .unsigned => "unsigned"

def tagFormRule : Signatures.FormRule → String
  | .qualified => "qualified"
  | .handwritten => "handwritten"
  | .handwrittenDated => "handwrittenDated"

def formRuleText : Option Signatures.FormRule → String
  | some .qualified => "qualifizierte Signatur, qualifiziertes Siegel, Amtssignatur oder gleichwertig gesicherte Übermittlung"
  | some .handwritten => "Unterschrift"
  | some .handwrittenDated => "Datum und rechtsgültige Unterschrift"
  | none => "keine Signatur im Gesetz verlangt"

def tagProofRule : Signatures.ProofRule → String
  | .notRequired => "notRequired"
  | .required => "required"
  | .requiredOrExcluded => "requiredOrExcluded"

def tagOutcome : Signatures.Outcome → String
  | .satisfied => "satisfied"
  | .repairable => "repairable"
  | .excluded => "excluded"

def outcomeText : Signatures.Outcome → String
  | .satisfied => "kein Mangel"
  | .repairable => "behebbarer Mangel"
  | .excluded => "nicht behebbarer Mangel"

def tagSignatureGround : Signatures.Ground → String
  | .notBinding => "notBinding"
  | .formMissing => "formMissing"
  | .proofMissing => "proofMissing"
  | .evidenceUnsigned => "evidenceUnsigned"

def signatureGroundText : Signatures.Ground → String
  | .notBinding => "bindet das Unternehmen nicht"
  | .formMissing => "gesetzliche Form fehlt"
  | .proofMissing => "verlangter Nachweis der Vertretungsmacht fehlt"
  | .evidenceUnsigned => "verlangte Unterschrift auf dem Nachweis fehlt"

def signatureScope := "Geprüft wird, ob eine Unterlage die Signatur oder Unterschrift trägt, die das BVergG 2018 oder die " ++
  "Ausschreibung verlangt (§§ 48, 80, 126, 127, 141, 165, für öffentliche Auftraggeber nach dem 2. Teil). Ob eine Signatur " ++
  "technisch gültig ist, wer unterschrieben hat und ob er das Unternehmen zivilrechtlich binden kann, sind Fallfeststellungen. " ++
  "Nicht modelliert sind die Prüfung von Zertifikaten, Vertretungsregeln im Einzelnen, Bietergemeinschaften, Subunternehmer, " ++
  "Vorgaben der Ausschreibung zur Form der Vollmacht, Papierangebote im Oberschwellenbereich und Sektorenauftraggeber."

def signatureCaseJson (c : Signatures.SignatureCase) : String :=
  let grounds := Signatures.possibleGrounds c
  obj [
    ("id", str c.id), ("description", str c.description), ("document", str (tagDocument c.document)),
    ("documentText", str (documentLabel c.document)), ("channel", str (tagChannel c.channel)),
    ("procedure", str (tagProcedure c.procedure)), ("belowThreshold", flag c.below),
    ("mark", optional (fun m => str (tagMark m)) c.mark), ("comparable", str (tagEvidence c.comparable)),
    ("dated", str (tagEvidence c.dated)), ("binding", str (tagEvidence c.binding)),
    ("registered", str (tagEvidence c.registered)), ("proofAttached", flag c.proofAttached),
    ("proofRule", str (tagProofRule c.proofRule)), ("signatureRequested", flag c.signatureRequested),
    ("statutoryForm", optional (fun r => str (tagFormRule r)) (Signatures.statutoryForm c.document c.channel c.procedure c.below)),
    ("sources", strings (Signatures.signatureSources c)),
    ("finding", match Signatures.assess c with
      | .certain o => obj [("status", str "certain"), ("outcome", str (tagOutcome o)), ("text", str (outcomeText o)),
          ("grounds", strings (grounds.map tagSignatureGround)), ("reasons", strings (grounds.map signatureGroundText))]
      | .open reason => obj [("status", str "open"), ("outcome", "null"), ("text", str "offen"),
          ("grounds", strings (grounds.map tagSignatureGround)), ("reasons", strings (reason.splitOn "; "))])]

def signatureCaseText (c : Signatures.SignatureCase) : String :=
  s!"{c.id} · {documentLabel c.document} · " ++
    formRuleText (Signatures.statutoryForm c.document c.channel c.procedure c.below) ++ s!"\n  {c.description}\n  → " ++
    match Signatures.assess c with
    | .certain o => String.intercalate " · " (outcomeText o :: (Signatures.possibleGrounds c).map signatureGroundText)
    | .open reason => "offen · " ++ reason

/-- Regeltabelle für andere Programme: gesetzliche Form je Unterlage und Übermittlungsweg. -/
def signatureRulesJson : String :=
  let row := fun (document : Signatures.Document) (channel : Signatures.Channel) (procedure : Certificates.Procedure) (below : Bool) =>
    let rule := Signatures.statutoryForm document channel procedure below
    obj [("document", str (tagDocument document)), ("text", str (documentLabel document)),
      ("channel", str (tagChannel channel)), ("procedure", str (tagProcedure procedure)), ("belowThreshold", flag below),
      ("form", optional (fun r => str (tagFormRule r)) rule), ("formText", str (formRuleText rule)),
      ("sources", strings (Signatures.formSources document channel procedure below))]
  obj [
    ("schemaVersion", num 1), ("sourceId", str pinnedNormSet), ("fassungVom", str pinnedFassungVom),
    ("fassungAggregateSha256", str pinnedAggregate), ("scope", str signatureScope),
    ("rules", arrayOf id (Certificates.allProcedures.flatMap fun procedure => [false, true].flatMap fun below =>
      [Signatures.Channel.electronic, .paper].flatMap fun channel => Signatures.allDocuments.map fun document =>
        row document channel procedure below)),
    ("openReadings", arrayOf (fun (id, text, sheet) => obj [("id", str id), ("text", str text), ("review", str sheet)])
      [("formRepairable", "Fehlende gesetzliche Form bei einer bindenden Erklärung: behebbar oder nicht", "L21")]),
    ("cases", arrayOf signatureCaseJson Signatures.signatureCases)]

def tagRole : Suitability.Role → String
  | .manager => "manager"
  | .supervisoryBoard => "supervisoryBoard"
  | .procuration => "procuration"
  | .otherAttorney => "otherAttorney"
  | .controllingOwner => "controllingOwner"
  | .former => "former"

def roleLabel : Suitability.Role → String
  | .manager => "Geschäftsführung, Vorstand"
  | .supervisoryBoard => "Aufsichtsrat"
  | .procuration => "Prokura"
  | .otherAttorney => "Handlungsvollmacht oder andere Vollmacht"
  | .controllingOwner => "beherrschende Beteiligung ohne Organstellung"
  | .former => "ausgeschieden"

def tagDemand : Suitability.Demand → String
  | .statutory => "statutory"
  | .activeInManagement => "activeInManagement"
  | .managersOnly => "managersOnly"

def demandLabel : Suitability.Demand → String
  | .statutory => "Verweis auf § 78"
  | .activeInManagement => "„in der Geschäftsführung tätige“ Personen"
  | .managersOnly => "ausdrücklich nur die Geschäftsführung"

/-- Kennung, Frage und Antworttexte für Ja und Nein. -/
def questionLabel : Suitability.Question → String × String × String × String
  | .evidence .. => ("evidence", "Ist der Nachweis nach seinem Datum verwendbar?", "verwendbar", "nicht verwendbar")
  | .person .. => ("person", "Ist ein Strafregisterauszug nötig?", "nötig", "nicht nötig")
  | .arrears .. => ("arrears", "Ist wegen des Rückstands auszuschließen?", "auszuschließen", "kein Ausschluss")
  | .minor .. => ("minor", "Ist der Rückstand geringfügig?", "geringfügig", "nicht geringfügig")
  | .review .. => ("review", "Ist die Entscheidung des Prüfers über einen Rückstand fehlerhaft?", "fehlerhaft", "kein Fehler erkennbar")
  | .minimum .. => ("minimum", "Ist die Mindestsumme erreicht?", "erreicht", "nicht erreicht")
  | .database .. => ("database", "Muss der Bieter den Nachweis selbst vorlegen?", "vorzulegen", "nicht vorzulegen")
  | .product _ => ("product", "Ist das Datenblatt oder Zertifikat aktuell?", "aktuell", "nicht aktuell")
  | .insurance .. => ("insurance", "Ist die Versicherung am maßgeblichen Tag aufrecht?", "aufrecht", "nicht aufrecht")
  | .liability _ => ("liability", "Ist die verlangte Haftpflichtversicherung nachgewiesen?", "nachgewiesen", "nicht nachgewiesen")
  | .demandedSum _ => ("demandedSum", "Ist die verlangte Versicherungssumme angemessen?", "angemessen", "nicht angemessen")
  | .sumBinding .. => ("sumBinding", "Muss der Bieter die verlangte Summe erreichen?", "muss erreicht werden", "gilt nicht")
  | .turnover _ => ("turnover", "Hält der verlangte Mindestumsatz die gesetzliche Obergrenze ein?", "eingehalten", "überschritten")
  | .capacity _ => ("capacity", "Ist der verlangte Mindestwert erreicht?", "erreicht", "nicht erreicht")
  | .references _ => ("references", "Genügen die vorgelegten Referenzen?", "genügen", "genügen nicht")
  | .municipal .. => ("municipal", "Braucht es für diese Gemeinde eine Kommunalsteuerbestätigung?", "nötig", "nicht nötig")
  | .offered _ => ("offered", "Ist ein bestimmtes Produkt angeboten?", "bestimmt", "kein bestimmtes Produkt")
  | .sheet _ => ("sheet", "Belegt das Datenblatt alle Muss-Anforderungen?", "belegt", "nicht erfüllt")
  | .equivalence _ => ("equivalence", "Ist ein gleichwertiges oder das ausgeschriebene Produkt angeboten?", "ausschreibungsgemäß", "nicht gleichwertig")
  | .late _ => ("late", "Darf die Unterlage nach der Angebotsöffnung nachgereicht werden?", "zulässig", "nicht zulässig")
  | .language .. => ("language", "Ist die Unterlage in einer zulässigen Sprache?", "zulässig", "Übersetzung nötig")
  | .revision _ => ("revision", "Beschreibt das Datenblatt das angebotene Modell in der geltenden Fassung?", "aktuell", "nicht aktuell")
  | .route _ => ("route", "Genügt derzeit einer der gewählten Nachweiswege?", "genügt", "genügt nicht")
  | .lastCall _ => ("lastCall", "Ist die nächste Aufforderung schon die letzte?", "letzte Aufforderung", "noch keine Mängelbehebung")
  | .signing _ => ("signing", "Ist das Angebot für den Bieter rechtsgültig unterfertigt?", "rechtsgültig", "nicht rechtsgültig")
  | .clarify _ => ("clarify", "Muss die Vertretungsmacht vor dem Ausscheiden geklärt werden?", "Aufklärung nötig", "nichts mehr zu klären")
  | .powerTime _ => ("powerTime", "Entspricht die Vollmacht der zeitlichen Vorgabe der Ausschreibung?", "entspricht", "zu spät")

def tagDefect : Suitability.ReviewDefect → String
  | .contradictsScales => "contradictsScales"
  | .reasonsMissing => "reasonsMissing"
  | .wrongConsequence => "wrongConsequence"
  | .unequalTreatment => "unequalTreatment"

def defectLabel : Suitability.ReviewDefect → String
  | .contradictsScales => "widerspricht allen Maßstäben für „geringfügig“"
  | .reasonsMissing => "Begründung zu Zeitraum, Entstehung oder Verhältnis fehlt"
  | .wrongConsequence => "die Folge passt nicht zum Urteil oder zu Zahlung, Vereinbarung oder Unverhältnismäßigkeit"
  | .unequalTreatment => "ein anderer Bieter in gleicher oder schlechterer Lage ist milder beurteilt oder umgekehrt"

/-- Fehler einer Prüferentscheidung; bei anderen Fragen leer. -/
def questionDefects : Suitability.Question → List Suitability.ReviewDefect
  | .review r others => Suitability.reviewDefects r others
  | _ => []

def tagPerformer : Suitability.Performer → String
  | .bidder => "bidder"
  | .ownShare => "ownShare"
  | .partnersShare => "partnersShare"
  | .performingOther => "performingOther"
  | .idleOther => "idleOther"

def tagContractType : Suitability.ContractType → String
  | .supplies => "supplies"
  | .works => "works"
  | .services => "services"

def sumFacts (d : Suitability.SumDemand) : List (String × String) := [
  ("demanded", optional num d.demanded), ("related", str (tagEvidence d.related)), ("damageLow", num d.damageLow),
  ("damageHigh", num d.damageHigh), ("statutory", num d.statutory), ("contractValue", num d.contractValue)]

def basisFacts : Suitability.TurnoverBasis → List (String × String)
  | .contract value => [("contractValue", num value)]
  | .framework largest simultaneous total => [
      ("largestOrder", optional num largest), ("simultaneousOrders", optional num simultaneous), ("frameworkValue", num total)]

def entryFacts : Suitability.Entry → List (String × String)
  | .blank => [("entry", str "blank")]
  | .named clear => [("entry", str "named"), ("clear", str (tagEvidence clear))]
  | .makerOnly => [("entry", str "makerOnly")]
  | .openChoice => [("entry", str "openChoice")]

def tagLateKind : Suitability.LateKind → String
  | .missingSheet => "missingSheet"
  | .translation => "translation"
  | .changedValues => "changedValues"
  | .otherProduct => "otherProduct"

def revisionFacts : Suitability.Revision → List (String × String)
  | .only => [("revision", str "only")]
  | .newerSame => [("revision", str "newerSame")]
  | .newerChanged => [("revision", str "newerChanged")]
  | .predecessorSheet => [("revision", str "predecessorSheet")]
  | .olderModelOffered deliverable => [("revision", str "olderModelOffered"), ("deliverable", str (tagEvidence deliverable))]

def routeJson : Suitability.Route → String
  | .document fitting => obj [("way", str "document"), ("fitting", str (tagEvidence fitting))]
  | .declaration d => obj [("way", str "declaration"), ("european", flag d.european), ("aboveThreshold", flag d.aboveThreshold),
      ("admitted", str (tagEvidence d.admitted)), ("specific", str (tagEvidence d.specific)),
      ("forLicence", flag d.forLicence), ("licencesNamed", flag d.licencesNamed)]
  | .register r => obj [("way", str "register"), ("reachable", str (tagEvidence r.reachable)), ("stored", str (tagEvidence r.stored)),
      ("personal", flag r.personal), ("consent", str (tagEvidence r.consent)), ("found", str (tagEvidence r.found)),
      ("referred", flag r.referred)]
  | .earlier e => obj [("way", str "earlier"), ("aboveNow", flag e.aboveNow), ("aboveThen", flag e.aboveThen),
      ("sameAuthority", str (tagEvidence e.sameAuthority)), ("fitting", str (tagEvidence e.fitting)), ("named", flag e.named)]

def proofFacts (p : Suitability.ProofFile) : List (String × String) :=
  [("routes", arrayOf routeJson p.routes), ("othersSubmitted", flag p.othersSubmitted), ("asked", flag p.asked),
   ("beforeAward", flag p.beforeAward)]

def grantedJson (g : Suitability.Granted) : String := obj [("earliest", toString g.earliest), ("span", toString g.span)]

def signingFacts (s : Suitability.Signing) : List (String × String) :=
  [("registered", str (match s.registered with | .sole => "sole" | .joint => "joint" | .none => "none")),
   ("cosigned", str (tagEvidence s.cosigned)), ("attached", flag s.attached)] ++
  match s.authority with
  | .none => [("authority", str "none")]
  | .unasked => [("authority", str "unasked")]
  | .granted valid time => [("authority", str "granted"), ("valid", str (tagEvidence valid)), ("time", grantedJson time)]

def tagTaxDemand : Suitability.TaxDemand → String
  | .nothing => "nothing"
  | .seatOnly => "seatOnly"
  | .allSites => "allSites"
  | .unspecified => "unspecified"

def presenceFacts : Suitability.Presence → List (String × String)
  | .seat => [("presence", str "seat")]
  | .branch => [("presence", str "branch")]
  | .construction months => [("presence", str "construction"), ("months", num months)]
  | .leasedStaff months => [("presence", str "leasedStaff"), ("months", num months)]
  | .homeOffice right => [("presence", str "homeOffice"), ("right", str (tagEvidence right))]
  | .abroad => [("presence", str "abroad")]

def reviewJson (r : Suitability.Review) : String := obj [
  ("cents", num r.size.cents), ("monthlyDueCents", num r.size.month), ("running", str (tagEvidence r.running)),
  ("originStated", flag r.originStated), ("proportionStated", flag r.proportionStated), ("distinguished", flag r.distinguished),
  ("minor", flag r.minor), ("settled", flag r.settled), ("disproportionate", flag r.disproportionate), ("excluded", flag r.excluded)]

def questionFacts : Suitability.Question → String
  | .evidence c signedOn => obj [
      ("certificate", certificateCaseJson c), ("signedOn", dateJson signedOn)]
  | .person role demand => obj [("role", str (tagRole role)), ("demand", str (tagDemand demand))]
  | .arrears cents own established settled minor disproportionate => obj [
      ("cents", num cents), ("own", str (tagEvidence own)), ("established", str (tagEvidence established)),
      ("settled", str (tagEvidence settled)), ("minor", str (tagEvidence minor)),
      ("disproportionate", str (tagEvidence disproportionate))]
  | .minor size running => obj [("cents", num size.cents), ("monthlyDueCents", num size.month), ("running", str (tagEvidence running))]
  | .review r others => obj [("review", reviewJson r), ("others", arrayOf reviewJson others),
      ("defects", strings ((Suitability.reviewDefects r others).map tagDefect))]
  | .minimum demanded offered => obj [("demanded", arrayOf num demanded), ("offered", num offered)]
  | .database free personal consent => obj [
      ("free", str (tagEvidence free)), ("personal", flag personal), ("consent", str (tagEvidence consent))]
  | .product d => obj [
      ("issued", str d.issued.render), ("validUntil", dateJson d.validUntil), ("day", str d.day.render),
      ("matching", str (tagEvidence d.matching)), ("limitMonths", optional num d.limit),
      ("limitApplies", str (tagEvidence d.limitApplies))]
  | .insurance start end_ day released => obj [
      ("start", str start.render), ("end", dateJson end_), ("day", str day.render), ("released", str (tagEvidence released))]
  | .liability p => obj [
      ("start", str p.start.render), ("end", dateJson p.end_), ("day", str p.day.render), ("sum", num p.sum), ("demanded", num p.demanded),
      ("released", str (tagEvidence p.released)), ("covers", str (tagEvidence p.covers)), ("undivided", str (tagEvidence p.undivided)),
      ("commitmentOn", dateJson (p.commitment.map (·.1))), ("commitmentSum", optional num (p.commitment.map (·.2))),
      ("commitmentAllowed", str (tagEvidence p.commitmentAllowed)), ("clarified", flag p.clarified)]
  | .demandedSum d => obj (sumFacts d)
  | .sumBinding d challenged => obj (sumFacts d ++ [("challenged", flag challenged)])
  | .turnover t => obj ([("demanded", num t.demanded)] ++ basisFacts t.basis ++ [
      ("specialRisk", str (tagEvidence t.specialRisk)), ("reasonsStated", flag t.reasonsStated)])
  | .capacity c => obj [("demanded", num c.demanded), ("own", num c.own),
      ("others", arrayOf (fun o => obj [("amount", num o.1), ("available", str (tagEvidence o.2))]) c.others)]
  | .references p => obj [
      ("type", str (tagContractType p.type)), ("extendedYears", optional num p.extended), ("day", str p.day.render),
      ("required", num p.required), ("references", arrayOf (fun r => obj [
        ("completed", str r.completed.render), ("performer", str (tagPerformer r.performer)),
        ("comparable", str (tagEvidence r.comparable)), ("complete", flag r.complete)]) p.references)]
  | .municipal demand site => obj ([("demand", str (tagTaxDemand demand))] ++ presenceFacts site.presence ++
      [("taxed", str (tagEvidence site.taxed))])
  | .offered g => obj ([("exampleNamed", flag g.exampleNamed)] ++ entryFacts g.entry ++ [("fallback", flag g.fallback)])
  | .sheet s => obj [("matching", str (tagEvidence s.matching)), ("assured", flag s.assured),
      ("values", arrayOf (fun v => obj [("met", str (tagEvidence v.met)), ("standardShown", flag v.standardShown)]) s.values)]
  | .equivalence e => obj [("fallback", flag e.fallback),
      ("criteria", arrayOf (fun c => obj [("stated", flag c.stated), ("met", str (tagEvidence c.met))]) e.criteria)]
  | .late l => obj [("document", str (tagLateKind l.kind)), ("productClear", str (tagEvidence l.productClear)),
      ("exclusionThreatened", flag l.exclusionThreatened), ("negotiating", flag l.negotiating)]
  | .language german permitted => obj [("german", flag german), ("permitted", str (tagEvidence permitted))]
  | .revision r => obj (revisionFacts r)
  | .route p | .lastCall p => obj (proofFacts p)
  | .signing s | .clarify s => obj (signingFacts s)
  | .powerTime p => obj [("applies", str (tagEvidence p.applies)), ("signedAt", toString p.signedAt), ("time", grantedJson p.time)]

def suitabilityScope := "Siebenundzwanzig Streitfragen aus der Prüfung von Angeboten, jede mit Ja oder Nein zu beantworten (§§ 2, 20, 78, 79, 80, 82, 85, 86, 87, " ++
  "106, 109, 125, 127, 135, 138 und 141 sowie Anhänge X und XI BVergG 2018). Für „geringfügig“ nennt das Gesetz keine Grenze; drei Maßstäbe aus Rechtsprechung und ASVG stehen nebeneinander. Wie hoch ein denkbarer Schaden ist, ob ein Datenblatt das angebotene Modell beschreibt, ob ein Zugriff kostenlos ist " ++
  "und ob ein Versicherer leistungsfrei ist, sind Fallfeststellungen. Nicht modelliert sind die übrigen Ausschlussgründe, die Ausnahme nach " ++
  "§ 78 Abs. 5, Selbstreinigung (§ 83), Subunternehmer und produktrechtliche Vorgaben außerhalb des Vergaberechts. Die Beispiele sind erfunden, " ++
  "nur E-G-BVwG hat Zahlen aus einer veröffentlichten Entscheidung."

def suitabilityCaseJson (c : Suitability.SuitabilityCase) : String :=
  let (tag, text, yes, no) := questionLabel c.question
  obj [
    ("id", str c.id), ("description", str c.description), ("question", str tag), ("questionText", str text),
    ("facts", questionFacts c.question), ("sources", strings c.question.sources),
    ("finding", match Suitability.assess c.question with
      | .certain b => obj [("status", str "certain"), ("answer", flag b), ("text", str (if b then yes else no)),
          ("reasons", strings ((questionDefects c.question).map defectLabel))]
      | .open reason => obj [("status", str "open"), ("answer", "null"), ("text", str "offen"),
          ("reasons", strings (reason.splitOn "; "))])]

def suitabilityCaseText (c : Suitability.SuitabilityCase) : String :=
  let (_, text, yes, no) := questionLabel c.question
  s!"{c.id} · {text}\n  {c.description}\n  → " ++
    match Suitability.assess c.question with
    | .certain b => String.intercalate " · " ((if b then yes else no) :: (questionDefects c.question).map defectLabel)
    | .open reason => "offen · " ++ reason

/-- Regeltabelle für andere Programme: für wen ein Strafregisterauszug nötig ist, offene Lesarten, Fälle. -/
def suitabilityRulesJson : String :=
  obj [
    ("schemaVersion", num 1), ("sourceId", str pinnedNormSet), ("fassungVom", str pinnedFassungVom),
    ("fassungAggregateSha256", str pinnedAggregate), ("scope", str suitabilityScope),
    ("persons", arrayOf id ([Suitability.Demand.statutory, .activeInManagement, .managersOnly].flatMap fun demand =>
      [Suitability.Role.manager, .supervisoryBoard, .procuration, .otherAttorney, .controllingOwner, .former].map fun role =>
        obj [("demand", str (tagDemand demand)), ("demandText", str (demandLabel demand)), ("role", str (tagRole role)),
          ("roleText", str (roleLabel role)),
          ("needed", match Suitability.assess (.person role demand) with
            | .certain b => flag b
            | .open _ => "null"),
          ("sources", strings [Suitability.Statement.persons])])),
    ("openReadings", arrayOf (fun (id, text, sheet) => obj [("id", str id), ("text", str text), ("review", str sheet)])
      [("lateEvidence", "Nachweis nach dem maßgeblichen Tag ausgestellt: Datum oder Inhalt entscheidet", "L19"),
       ("signatureDate", "Ausstellungsdatum oder spätere Signatur zählt", "L23"),
       ("persons", "Reichweite von „Befugnisse“ und „in der Geschäftsführung tätig“", "L24"),
       ("minor", "Maßstab für „geringfügig“ und Bedeutung des Zeitraums", "L30"),
       ("review", "Reichweite der Prüfung einer Prüferentscheidung", "L31"),
       ("insurance", "Aufrechte Versicherung und ihr Nachweis", "L29"),
       ("liability", "Ungeklärtes nach Ablauf der Aufklärungsfrist geht zulasten des Bieters", "L32"),
       ("demandedSum", "Angemessen ist die Versicherungssumme bis zum denkbaren Schaden", "L33"),
       ("capacity", "Grundlage der Umsatzgrenze bei Rahmenvereinbarungen, Zeitraum und Herkunft der Referenzen", "L34"),
       ("municipal", "Für welche Gemeinden eine Bestätigung über die Kommunalsteuer nötig ist", "L35"),
       ("offered", "Produktangabe in der Bieterlücke, Gleichwertigkeit und gesonderte Erklärung", "L36"),
       ("sheet", "Werte, Sprache, Fassung und Nachreichung von Datenblättern", "L37"),
       ("route", "Eigenerklärung, Datenbank und früheres Verfahren statt des Nachweises", "L38"),
       ("signing", "Gemeinsame Vertretung: Unterschrift nur einer Person, Vollmacht und Aufklärung", "L39"),
       ("minimum", "Widersprüchliche Mindestsummen in der Ausschreibung", "L26")]),
    ("reviewDefects", arrayOf (fun d => obj [("id", str (tagDefect d)), ("text", str (defectLabel d))])
      [Suitability.ReviewDefect.contradictsScales, .reasonsMissing, .wrongConsequence, .unequalTreatment]),
    ("minorArrears", arrayOf (fun (id, text, source) => obj [("id", str id), ("minorIf", str text), ("source", str source), ("binding", flag false)])
      [("european", "höchstens 100 Euro oder höchstens 5 % des im Monat Geschuldeten", "EuGH 10.7.2014, C-358/12"),
       ("socialInsurance", "höchstens 10 % des im Monat Geschuldeten", "§ 67b Abs. 1 ASVG"),
       ("decided", "unter 9,1 % des im Jahr Geschuldeten", "LVwG Niederösterreich 25.7.2020, LVwG-VG-6/001-2020")]),
    ("cases", arrayOf suitabilityCaseJson Suitability.suitabilityCases)]

def tagQuestionOfDeadline : Deadlines.Question → String
  | .award => "award"
  | .review => "review"
  | .directAward => "directAward"
  | .tender => "tender"
  | .declaration => "declaration"

def deadlineLabel : Deadlines.Question → String
  | .award => "Zuschlag nach Ablauf der Stillhaltefrist?"
  | .review => "Nachprüfungsantrag rechtzeitig?"
  | .directAward => "Nachprüfungsantrag bei Direktvergabe rechtzeitig?"
  | .tender => "Antrag gegen die Ausschreibung rechtzeitig?"
  | .declaration => "Feststellungsantrag rechtzeitig?"

def tagExemption : Deadlines.Exemption → String
  | .none => "none"
  | .singleBidder => "singleBidder"
  | .negotiated => "negotiated"
  | .callOff => "callOff"

def deadlineText (c : Deadlines.DeadlineCase) (yes : Bool) : String :=
  match c.question, yes with
  | .award, true =>
    if c.exemption != .none then "keine Stillhaltefrist"
    else if !c.noticed then "nicht schon nach § 144 nichtig, aber § 143 verletzt"
    else "nach Ablauf der Stillhaltefrist erteilt"
  | .award, false => "vor Ablauf der Stillhaltefrist erteilt, absolut nichtig"
  | _, true => "rechtzeitig"
  | _, false => "verspätet"

def deadlineScope := "Geprüft werden Stillhaltefrist und Zuschlag (§§ 143, 144) und die Fristen für Nachprüfungs- und " ++
  "Feststellungsanträge (§§ 343, 344, 354 BVergG 2018), für öffentliche Auftraggeber nach dem 2. Teil. Gerechnet wird in " ++
  "ganzen Tagen. Wann eine Mitteilung zuging, wann Kenntnis möglich war und wann ein Antrag einlangte, sind " ++
  "Fallfeststellungen. Nicht modelliert sind Uhrzeit und Amtsstunden, der Postlauf, die gemeinsame Anfechtung nach § 342 " ++
  "Abs. 2, die Fristen der §§ 353 und 356, eine verlängerte Angebotsfrist, die übrigen Voraussetzungen eines Antrags, " ++
  "Sektorenauftraggeber und die Nachprüfungsgesetze der Länder."

/-- `pending`: Der Tag des Zuschlags oder Antrags steht noch aus. `undated`: Es gibt keine Mitteilung. -/
def deadlineCaseJson (c : Deadlines.DeadlineCase) (pending : Bool := false) (undated : Bool := false) : String :=
  obj [
    ("id", str c.id), ("description", str c.description), ("question", str (tagQuestionOfDeadline c.question)),
    ("questionText", str (deadlineLabel c.question)), ("exemption", str (tagExemption c.exemption)),
    ("noticed", flag c.noticed), ("electronic", str (tagEvidence c.electronic)), ("event", if undated then "null" else str c.event.render),
    ("deadline", dateJson c.deadline), ("act", if pending then "null" else str c.act.render),
    ("lastDays", strings ((if c.usable then Deadlines.lastDays c else []).map Date.render)),
    ("decided", optional (fun d => obj [("lastDay", dateJson d.lastDay), ("answer", flag d.answer),
      ("source", str d.source)]) c.decided),
    ("sources", strings (Deadlines.deadlineSources c.question c.exemption)),
    ("finding", if pending && c.usable then
        obj [("status", str "pending"), ("answer", "null"), ("text", str "nur Frist berechnet"), ("reasons", array [])]
      else match Deadlines.assess c with
      | .certain b => obj [("status", str "certain"), ("answer", flag b), ("text", str (deadlineText c b)), ("reasons", array [])]
      | .open reason => obj [("status", str "open"), ("answer", "null"), ("text", str "offen"),
          ("reasons", strings (reason.splitOn "; "))])]

def deadlineCaseText (c : Deadlines.DeadlineCase) : String :=
  let days := if c.usable then Deadlines.lastDays c else []
  s!"{c.id} · {deadlineLabel c.question}\n  {c.description}" ++
    (if days.isEmpty then "" else "\n  letzter Tag der Frist: " ++ String.intercalate " oder " (days.map Date.short)) ++
    (match c.decided with | some d => "\n  entschieden: " ++ d.source | none => "") ++ "\n  → " ++
    match Deadlines.assess c with
    | .certain b => deadlineText c b
    | .open reason => "offen · " ++ reason

/-- Regeltabelle für andere Programme: Fristen, geschlossene Tage, offene Lesarten, Fälle. -/
def deadlineRulesJson : String :=
  obj [
    ("schemaVersion", num 1), ("sourceId", str pinnedNormSet), ("fassungVom", str pinnedFassungVom),
    ("fassungAggregateSha256", str pinnedAggregate), ("scope", str deadlineScope),
    ("periods", arrayOf (fun (id, text, closed, sources) => obj [("id", str id), ("text", str text), ("closedDays", str closed),
        ("sources", strings sources)])
      [("award", "10 Tage ab elektronischer Mitteilung, sonst 15 Tage; Zuschlag erst danach", "regulation oder avg",
          Deadlines.deadlineSources .award .none),
       ("review", "10 Tage ab elektronischer Übermittlung oder Bekanntmachung, sonst 15 Tage", "avg",
          Deadlines.deadlineSources .review .none),
       ("directAward", "10 Tage ab möglicher Kenntnis", "avg", Deadlines.deadlineSources .directAward .none),
       ("tender", "wie bei anderen Entscheidungen; bei einer Angebotsfrist von mehr als 17 Tagen (nicht elektronisch: 22) bis 7 Tage vor deren Ablauf",
          "avg oder keine", Deadlines.deadlineSources .tender .none),
       ("declaration", "6 Monate ab möglicher Kenntnis vom Zuschlag oder Widerruf", "avg",
          Deadlines.deadlineSources .declaration .none)]),
    ("closedDays", obj [("regulation", str "Samstag, Sonntag, gesetzlicher Feiertag"),
      ("avg", str "Samstag, Sonntag, gesetzlicher Feiertag, Karfreitag, 24. Dezember")]),
    ("openReadings", arrayOf (fun (id, text, sheet) => obj [("id", str id), ("text", str text), ("review", str sheet)])
      [("standstillAvg", "Ende der Stillhaltefrist nach der Verordnung 1182/71 oder nach dem AVG", "L40"),
       ("backward", "„bis spätestens 7 Tage vor Ablauf“: Endzeitpunkt oder sieben volle Tage", "L41")]),
    ("cases", arrayOf (deadlineCaseJson ·) Deadlines.deadlineCases)]

/-- Fristenden für jeden Tag von 2018 bis 2040, eine Zeile je Tag; `scripts/check_fristen.py` rechnet sie nach. -/
def deadlineTable : String :=
  let row := fun (day : Date) => String.intercalate "\t" <| [day,
    Deadlines.standstillEnd ⟨false, .endpoint⟩ true day, Deadlines.standstillEnd ⟨false, .endpoint⟩ false day,
    Deadlines.reviewEnd true day, Deadlines.reviewEnd false day, Deadlines.declarationEnd day,
    Deadlines.backwardEnd .endpoint 7 day, Deadlines.backwardEnd .fullDays 7 day,
    Deadlines.backwardEnd .fullDaysShifted 7 day].map Date.render
  let days := (List.range 8401).foldl (fun (list, day) _ => (row day :: list, day.next)) (([] : List String), (⟨2018, 1, 1⟩ : Date))
  String.intercalate "\n" days.1.reverse

def demoJson : String :=
  obj [
    ("schemaVersion", num 1),
    ("source", sourceJson),
    ("scope", str scope),
    ("thresholds", arrayOf factJson thresholdFacts),
    ("cases", arrayOf caseJson cases),
    ("lotCases", arrayOf lotCaseJson lotCases),
    ("leaseScope", str leaseScope),
    ("leaseCases", arrayOf leaseCaseJson MRG.leaseCases),
    ("certificateScope", str certificateScope),
    ("certificateCases", arrayOf certificateCaseJson Certificates.certificateCases),
    ("signatureScope", str signatureScope),
    ("signatureCases", arrayOf signatureCaseJson Signatures.signatureCases),
    ("deadlineScope", str deadlineScope),
    ("deadlineCases", arrayOf (deadlineCaseJson ·) Deadlines.deadlineCases),
    ("suitabilityScope", str suitabilityScope),
    ("suitabilityCases", arrayOf suitabilityCaseJson Suitability.suitabilityCases),
    ("estimations", arrayOf estimationJson estimations),
    ("references", arrayOf referenceAuditJson referenceAudits),
    ("fineReferences", arrayOf fineAuditJson fineAudits),
    ("findings", arrayOf observationJson observations),
    ("rules", arrayOf ruleJson rules)]

def caseText (c : Case) : String :=
  let finding := assess c
  let candidates := String.intercalate ", " ((candidateThresholds c).map fun t => euro t ++ " Euro")
  String.intercalate "\n"
    [ s!"{c.id} · " ++ (kindText c.kind) ++
        (if c.kind == .works || (c.kind == .services && c.socialServices == .yes) then ""
        else " · " ++ evidenceText c.listedInAnnexIII) ++ s!" · Stichtag {c.on.short} · " ++
        (if c.value.low == c.value.high then euro c.value.low ++ " Euro"
        else euro c.value.low ++ " bis " ++ euro c.value.high ++ " Euro"),
      "  " ++ c.description,
      s!"  Schwellenwerte: {candidates}",
      "  → " ++ findingText finding ]

def lotCaseText (c : LotCase) : String :=
  String.intercalate "\n" ([
    s!"{c.id} · " ++ kindText c.kind ++
      (match c.kind, c.socialServices with
        | .works, _ => ""
        | .services, .yes => " gemäß Anhang XVI"
        | _, _ => " · " ++ evidenceText c.listedInAnnexIII) ++
      s!" · Stichtag {c.on.short} · " ++
      s!"Gesamt {euro (total c.lots)} Euro, ausgewählt {euro (selectedTotal c.works c.lots)} Euro, " ++
      s!"Losgrenze {euro (lotLimit c.works)} Euro",
    "  " ++ c.description ] ++
    c.lots.map fun lot =>
      s!"  Los {euro lot.value} Euro" ++ (if lot.selected then ", ausgewählt" else "") ++ " → " ++
        findingText (lotFinding c lot))

def summary : String :=
  let decided := outcomes.filter fun f => not f.isOpen
  String.intercalate "\n"
    [ "AustrianLegalLean · Schwellenwerte und Bereiche nach §§ 12 bis 16 BVergG 2018",
      s!"Normenstand {pinnedNormSet}, Fassung vom {pinnedFassungVom}",
      s!"{cases.length} Fälle: {decided.length} sicher entschieden, {(outcomes.filter Finding.isOpen).length} offen",
      s!"{lotCases.length} Losfälle mit {(lotCases.flatMap fun c => c.lots).length} Losen",
      "Fall-IDs: " ++ String.intercalate ", " (cases.map (·.id)),
      "Losfall-IDs: " ++ String.intercalate ", " (lotCases.map (·.id)),
      "Querverweise (innere Verweise, vom Skript gesammelt, von Lean geprüft):",
      "  " ++ String.intercalate "\n  " (referenceAudits.map referenceText) ]

end AustrianLegalLean.Report
