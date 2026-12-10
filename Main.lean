import AustrianLegalLean.Statutes.Inventory

open AustrianLegalLean.Inventory

private def usage : String :=
  "Verwendung: lake exe legal-demo --inventory QUELL-ID DATEI"

private def checkInventory (sourceId path : String) : IO UInt32 := do
  let data ← IO.FS.readFile path
  match checkText sourceId data with
  | .ok inventory =>
    IO.println (summaryTsv inventory)
    return 0
  | .error message =>
    IO.eprintln ("Inventar abgelehnt: " ++ message)
    return 2

def main (args : List String) : IO UInt32 := do
  match args with
  | ["--inventory", sourceId, path] => return ← checkInventory sourceId path
  | ["--help"] =>
    IO.println usage
    return 0
  | _ =>
    IO.eprintln usage
    return 2
