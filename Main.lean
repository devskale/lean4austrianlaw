import AustrianLegalLean.Analysis.Report
import AustrianLegalLean.Analysis.Rechner
import AustrianLegalLean.Analysis.Mietrechner
import AustrianLegalLean.Analysis.Eingabe
import AustrianLegalLean.Statutes.Inventory

open AustrianLegalLean AustrianLegalLean.Inventory

private def usage : String :=
  "Verwendung: lake exe legal-demo [--json | --rechner | --mietrechner | --case FALL-ID [--json] | --los LOSFALL-ID [--json] | --miete MIETFALL-ID [--json] | --nachweis NACHWEISFALL-ID [--json] | --nachweisregeln | --nachweispruefung DATEI | --signatur SIGNATURFALL-ID [--json] | --signaturregeln | --frist FRISTFALL-ID [--json] | --fristregeln | --fristentabelle | --fristpruefung DATEI | --eignung EIGNUNGSFALL-ID [--json] | --eignungsregeln | --inventory QUELL-ID DATEI]"

private def checkInventory (sourceId path : String) : IO UInt32 := do
  let data ← IO.FS.readFile path
  match checkText sourceId data with
  | .ok inventory =>
    IO.println (summaryTsv inventory)
    return 0
  | .error message =>
    IO.eprintln ("Inventar abgelehnt: " ++ message)
    return 2

/-- Rückgabewert 0: alle Fälle gelesen; 2: Eingabe ganz oder teilweise abgelehnt. „-“ liest die Standardeingabe. -/
private def checkInput (read : String → Except String (String × Bool)) (path : String) : IO UInt32 := do
  let input ← IO.FS.readFile (if path == "-" then "/dev/stdin" else path)
  match read input with
  | .ok (output, complete) =>
    IO.println output
    return if complete then 0 else 2
  | .error message =>
    IO.eprintln ("Eingabe nicht lesbar: " ++ message)
    return 2

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--inventory", sourceId, path] => return ← checkInventory sourceId path
  | ["--nachweispruefung", path] => return ← checkInput Eingabe.certificates path
  | ["--fristpruefung", path] => return ← checkInput Eingabe.deadlines path
  | ["--json"] =>
    IO.println Report.demoJson
    return 0
  | ["--rechner"] =>
    IO.println Rechner.json
    return 0
  | ["--mietrechner"] =>
    IO.println Mietrechner.json
    return 0
  | ["--nachweisregeln"] =>
    IO.println Report.certificateRulesJson
    return 0
  | ["--signaturregeln"] =>
    IO.println Report.signatureRulesJson
    return 0
  | ["--fristregeln"] =>
    IO.println Report.deadlineRulesJson
    return 0
  | ["--fristentabelle"] =>
    IO.println Report.deadlineTable
    return 0
  | ["--eignungsregeln"] =>
    IO.println Report.suitabilityRulesJson
    return 0
  | ["--case", id] | ["--case", id, "--json"] =>
    match BVergG2018.cases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.Json.obj [("case", Report.caseJson c)])
      else
        IO.println (Report.caseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Fall-ID: " ++ id)
      return 2
  | ["--los", id] | ["--los", id, "--json"] =>
    match BVergG2018.lotCases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.lotCaseJson c)
      else
        IO.println (Report.lotCaseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Losfall-ID: " ++ id)
      return 2
  | ["--miete", id] | ["--miete", id, "--json"] =>
    match MRG.leaseCases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.leaseCaseJson c)
      else
        IO.println (Report.leaseCaseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Mietfall-ID: " ++ id)
      return 2
  | ["--nachweis", id] | ["--nachweis", id, "--json"] =>
    match BVergG2018.Certificates.certificateCases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.certificateCaseJson c)
      else
        IO.println (Report.certificateCaseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Nachweisfall-ID: " ++ id)
      return 2
  | ["--signatur", id] | ["--signatur", id, "--json"] =>
    match BVergG2018.Signatures.signatureCases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.signatureCaseJson c)
      else
        IO.println (Report.signatureCaseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Signaturfall-ID: " ++ id)
      return 2
  | ["--frist", id] | ["--frist", id, "--json"] =>
    match BVergG2018.Deadlines.deadlineCases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.deadlineCaseJson c)
      else
        IO.println (Report.deadlineCaseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Fristfall-ID: " ++ id)
      return 2
  | ["--eignung", id] | ["--eignung", id, "--json"] =>
    match BVergG2018.Suitability.suitabilityCases.find? (·.id == id) with
    | some c =>
      if args.contains "--json" then
        IO.println (Report.suitabilityCaseJson c)
      else
        IO.println (Report.suitabilityCaseText c)
      return 0
    | none =>
      IO.eprintln ("Unbekannte Eignungsfall-ID: " ++ id)
      return 2
  | [] =>
    IO.println Report.summary
    IO.println ""
    BVergG2018.cases.forM (fun c => do IO.println (Report.caseText c); IO.println "")
    BVergG2018.lotCases.forM (fun c => do IO.println (Report.lotCaseText c); IO.println "")
    MRG.leaseCases.forM (fun c => do IO.println (Report.leaseCaseText c); IO.println "")
    BVergG2018.Certificates.certificateCases.forM (fun c => do IO.println (Report.certificateCaseText c); IO.println "")
    BVergG2018.Signatures.signatureCases.forM (fun c => do IO.println (Report.signatureCaseText c); IO.println "")
    BVergG2018.Deadlines.deadlineCases.forM (fun c => do IO.println (Report.deadlineCaseText c); IO.println "")
    BVergG2018.Suitability.suitabilityCases.forM (fun c => do IO.println (Report.suitabilityCaseText c); IO.println "")
    IO.println usage
    return 0
  | ["--help"] =>
    IO.println usage
    return 0
  | _ =>
    IO.eprintln usage
    return 2
