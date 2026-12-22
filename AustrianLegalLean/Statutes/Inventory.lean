import Std
import AustrianLegalLean.Core

namespace AustrianLegalLean.Inventory

/-!
Prüfung eines Inventars aus dem RIS (Bundes- und Landesrecht konsolidiert). Jede Zeile ist
eine Dokumentationseinheit der Fassung vom Stichtag oder ein außer Kraft
getretener Paragraph aus dem Fassungsverlauf.

Die Datei wird von `scripts/normset_inventory.py prepare` aus den archivierten
RIS-XML-Dokumenten geschrieben. Dieser Prüfer kontrolliert die Struktur:
eindeutige Dokument- und Paragraphenschlüssel, aufsteigende Nummerierung,
lückenlose Stammnummern, konsistente Statusangaben und Prüfsummenformate.
XML-Abgleich und zeitliche Anwendbarkeit sind eigene Prüfaufgaben.
-/

inductive Kind where
  | document | paragraph | annex | provision | lapsed
  deriving BEq, Repr, DecidableEq

instance : ToString Kind where
  toString
    | .document => "document"
    | .paragraph => "paragraph"
    | .annex => "annex"
    | .provision => "provision"
    | .lapsed => "lapsed"

inductive Status where
  | structure | text | empty | repealed | historic
  deriving BEq, Repr

inductive Coverage where
  | structure | source | mvp | dependency | interface
  deriving BEq, Repr

structure Header where
  sourceId : String
  fassungVom : String
  aggregate : String
  count : Nat
  deriving Repr

structure Record where
  ordinal : Nat
  documentId : String
  kind : Kind
  key : String
  label : String
  heading : String
  inForceFrom : String
  inForceTo : String
  status : Status
  textLength : Nat
  textSha256 : String
  noteCount : Nat
  fileSha256 : String
  coverage : Coverage
  structureTrail : String
  deriving Repr

/-- Geprüfte Struktur eines Inventars. -/
structure CheckedInventory where
  private mk ::
  header : Header
  records : Array Record

private def allDigits (s : String) : Bool :=
  not (s.isEmpty) && s.toList.all Char.isDigit

/-- Kennungen der RIS-Dokumentnummern: Bundesrecht und das Landesrecht der neun Länder. -/
def documentPrefixes : List String :=
  ["NOR", "LBG", "LKT", "LNO", "LOO", "LSB", "LST", "LTI", "LVB", "LWI"]

private def hex64 (s : String) : Bool :=
  s.length == 64 && s.toList.all fun c => c.isDigit || ('a' ≤ c && c ≤ 'f')

/-- Dezimalwert einer Liste von Ziffern. -/
def decimal (digits : List Char) : Nat :=
  digits.foldl (fun value digit => value * 10 + (digit.toNat - '0'.toNat)) 0

/-- Ein Kalendertag der Form JJJJ-MM-TT; Monatslängen und Schaltjahre prüft `Date.calendar`. -/
def isoDate (s : String) : Bool :=
  match s.toList with
  | [a, b, c, d, '-', e, f, '-', g, h] =>
    [a, b, c, d, e, f, g, h].all Char.isDigit &&
      Date.calendar ⟨decimal [a, b, c, d], decimal [e, f], decimal [g, h]⟩
  | _ => false

private def parseKind : String → Option Kind
  | "document" => some .document
  | "paragraph" => some .paragraph
  | "annex" => some .annex
  | "provision" => some .provision
  | "lapsed" => some .lapsed
  | _ => none

private def parseStatus : String → Option Status
  | "structure" => some .structure
  | "text" => some .text
  | "empty" => some .empty
  | "repealed" => some .repealed
  | "historic" => some .historic
  | _ => none

private def parseCoverage : String → Option Coverage
  | "structure" => some .structure
  | "source" => some .source
  | "mvp" => some .mvp
  | "dependency" => some .dependency
  | "interface" => some .interface
  | _ => none

private def rowError (expected : Nat) (message : String) : String :=
  s!"Datensatz {expected} · {message}"

private def parseHeader (expected : String) (line : String) : Except String Header := do
  match line.splitOn "\t" with
  | ["all-ris-v1", sourceId, fassungVom, aggregate, countText] =>
    if !expected.isEmpty && sourceId != expected then
      throw "Abweichende Quellen-ID im Inventarkopf"
    if not (isoDate fassungVom) then
      throw "Ungültiger Fassungsstichtag im Inventarkopf"
    if not (hex64 aggregate) then
      throw "Ungültiger Sammelhash im Inventarkopf"
    let some count := countText.toNat? | throw "Ungültige Datensatzanzahl im Inventarkopf"
    return ⟨sourceId, fassungVom, aggregate, count⟩
  | _ => throw "Ungültiger Inventarkopf"

private def parseRecord (expected : Nat) (line : String) : Except String Record := do
  match line.splitOn "\t" with
  | [ordinal, documentId, rawKind, key, label, heading, inForceFrom, inForceTo, rawStatus,
      textLength, textSha256, noteCount, fileSha256, rawCoverage, structureTrail] =>
    if ordinal.toNat? != some expected then
      throw (rowError expected "Falscher Datensatzindex")
    if !(documentPrefixes.contains (documentId.take 3) && documentId.length == 11
        && allDigits (documentId.drop 3)) then
      throw (rowError expected "Ungültige RIS-Dokumentnummer")
    let some kind := parseKind rawKind | throw (rowError expected "Unbekannte Datensatzart")
    let some status := parseStatus rawStatus | throw (rowError expected "Unbekannter Quellenstatus")
    let some coverage := parseCoverage rawCoverage | throw (rowError expected "Unbekannte Abdeckung")
    let some length := textLength.toNat? | throw (rowError expected "Ungültige Textlänge")
    let some notes := noteCount.toNat? | throw (rowError expected "Ungültige Anmerkungszahl")
    if not (hex64 textSha256) then throw (rowError expected "Ungültige Textprüfsumme")
    if not (hex64 fileSha256) then throw (rowError expected "Ungültige Dateiprüfsumme")
    return ⟨expected, documentId, kind, key, label, heading, inForceFrom, inForceTo, status,
      length, textSha256, notes, fileSha256, coverage, structureTrail⟩
  | _ => throw (rowError expected "Erwartet werden fünfzehn durch Tabs getrennte Felder")

/-- Stammnummer und Suffix eines Paragraphenschlüssels wie `12` oder `137a`. -/
def paragraphKey (key : String) : Option (Nat × String) :=
  let split := key.toList.span Char.isDigit
  let digits := split.1
  let suffix := split.2
  match digits with
  | [] => none
  | '0' :: _ => none
  | _ :: _ =>
    if suffix.all fun c => 'a' ≤ c && c ≤ 'z' then
      some (decimal digits, String.mk suffix)
    else none

/-- Zerlegt eine Zeichenfolge an einem Zeichen. -/
def splitChars (sep : Char) : List Char → List (List Char)
  | [] => [[]]
  | c :: rest =>
    if c == sep then [] :: splitChars sep rest
    else match splitChars sep rest with
      | first :: others => (c :: first) :: others
      | [] => [[c]]

/-- Wert einer Ziffernfolge ohne führende Null und mit mindestens einer Ziffer. -/
def digitsValue (digits : List Char) : Option Nat :=
  match digits with
  | [] | '0' :: _ => none
  | _ => if digits.all Char.isDigit then some (decimal digits) else none

/-- Artikelnummer mit höchstens einem Buchstabenzusatz, etwa `5a`. -/
def articleNumber (text : List Char) : Option String :=
  let split := text.span Char.isDigit
  match digitsValue split.1, split.2 with
  | some number, [] => some (toString number)
  | some number, [suffix] =>
    if 'a' ≤ suffix && suffix ≤ 'z' then some (toString number ++ String.singleton suffix) else none
  | _, _ => none

def provisionName (article : String) (paragraph : Option Nat) : String :=
  "Art. " ++ article ++
    match paragraph with
    | some number => " § " ++ toString number
    | none => ""

/-- Bezeichnung einer angefügten Bestimmung zu ihrem Schlüssel, etwa
    `bgbl/i/2000/135/A18P3` zu `Art. 18 § 3`. -/
def provisionLabel (key : String) : Option String :=
  match (splitChars '/' key.toList).getLast?.map (splitChars 'P') with
  | some (('A' :: digits) :: tail) =>
    match articleNumber digits with
    | some article =>
      match tail with
      | [number] => (digitsValue number).map fun paragraph => provisionName article (some paragraph)
      | [] => some (provisionName article none)
      | _ => none
    | none => none
  | _ => none

def annexNumber (key : String) : Option Nat :=
  if key.toList.take 5 == ['A', 'n', 'l', '.', ' '] then digitsValue (key.toList.drop 5) else none

def earlier (left right : Nat × String) : Bool :=
  left.1 < right.1 || (left.1 == right.1 && left.2 < right.2)

/-- Aufsteigende Schlüssel in einem Listenabschnitt. -/
def strictlyIncreasing (keys : List (Nat × String)) : Bool :=
  match keys with
  | [] | [_] => true
  | a :: b :: rest => earlier a b && strictlyIncreasing (b :: rest)

/-- Abdeckungsarten mit Regelbindung an die Fallauswertung. -/
def Coverage.bound : Coverage → Bool
  | .mvp | .dependency | .interface => true
  | _ => false

def Coverage.isSource : Coverage → Bool
  | .source => true
  | _ => false

def Coverage.isStructure : Coverage → Bool
  | .structure => true
  | _ => false

def Status.isText : Status → Bool
  | .text => true
  | _ => false

def Status.isEmpty : Status → Bool
  | .empty => true
  | _ => false

def Status.hasLeftForce : Status → Bool
  | .repealed | .historic => true
  | _ => false

private def consistentClass (row : Record) : Bool :=
  match row.kind with
  | .document => row.key == "0" && row.label == "§ 0" && row.coverage.isStructure && row.status == .structure
  | .paragraph =>
    (paragraphKey row.key).isSome && row.label == "§ " ++ row.key &&
    isoDate row.inForceFrom && not (row.coverage.isStructure) &&
    (row.inForceTo.isEmpty || isoDate row.inForceTo && row.inForceFrom ≤ row.inForceTo) &&
    match row.status with
    | .text => row.textLength > 0 && (row.coverage.isSource || row.coverage.bound)
    | .empty => row.textLength == 0 && not (row.coverage.bound)
    | _ => false
  | .annex =>
    (annexNumber row.key).isSome && row.label == row.key && isoDate row.inForceFrom &&
    match row.status with
    | .text => row.textLength > 0 && (row.coverage.isSource || row.coverage.bound)
    | .empty => row.textLength == 0 && row.coverage.isSource
    | _ => false
  | .provision =>
    provisionLabel row.key == some row.label && row.coverage.isSource &&
    isoDate row.inForceFrom && row.status.isText && row.textLength > 0
  | .lapsed =>
    (paragraphKey row.key).isSome && row.label == "§ " ++ row.key && row.coverage.isStructure &&
    isoDate row.inForceFrom && isoDate row.inForceTo && row.inForceFrom ≤ row.inForceTo &&
    row.status.hasLeftForce

/-- `count` aufeinanderfolgende Stammnummern ab `start` sind im Bestand. -/
def coversFrom (stems : List Nat) : Nat → Nat → Bool
  | 0, _ => true
  | count + 1, start => stems.contains start && coversFrom stems count (start + 1)

/-- Deckt der Bestand die Stammnummern von `start` bis `last` lückenlos ab? -/
def coversRange (stems : List Nat) (start last : Nat) : Bool :=
  coversFrom stems (last + 1 - start) start

theorem coversFrom_iff (stems : List Nat) : ∀ (count start : Nat),
    (coversFrom stems count start = true ↔ ∀ k, start ≤ k → k < start + count → k ∈ stems) := by
  intro count
  induction count with
  | zero =>
    intro start
    simp only [coversFrom]
    constructor
    · intro _ k lower upper
      omega
    · intro _
      trivial
  | succ count ih =>
    intro start
    simp only [coversFrom, Bool.and_eq_true, ih]
    constructor
    · rintro ⟨head, tail⟩ k lower upper
      by_cases first : k = start
      · exact first ▸ (List.contains_iff_mem).mp (by simpa using head)
      · exact tail k (by omega) (by omega)
    · intro complete
      exact ⟨(List.contains_iff_mem).mpr (complete start (Nat.le_refl start) (by omega)),
        fun k _ upper => complete k (by omega) (by omega)⟩

theorem coversRange_iff (stems : List Nat) (start last : Nat) :
    coversRange stems start last = true ↔ ∀ k, start ≤ k → k ≤ last → k ∈ stems := by
  unfold coversRange
  by_cases ordered : start ≤ last + 1
  · rw [coversFrom_iff stems (last + 1 - start) start]
    constructor
    · intro complete k lower upper
      exact complete k lower (by omega)
    · intro complete k lower upper
      exact complete k lower (by omega)
  · have gap : last + 1 - start = 0 := by omega
    rw [gap]
    simp only [coversFrom]
    constructor
    · intro _ k lower upper
      omega
    · intro _
      trivial

def checkText (expectedSourceId : String) (data : String) : Except String CheckedInventory := do
  if data.contains '\r' then
    throw "Inventar muss LF-Zeilentrenner verwenden"
  let headerLine :: recordLines := data.splitOn "\n" | throw "Inventarkopf fehlt"
  let header ← parseHeader expectedSourceId headerLine
  let recordLines := if recordLines.getLast? == some "" then recordLines.dropLast else recordLines
  if recordLines.length != header.count then
    throw "Datensatzanzahl stimmt nicht mit dem Inventarkopf überein"
  let mut records : Array Record := #[]
  let mut xmlIds : Std.HashSet String := {}
  let mut keys : Std.HashSet String := {}
  let mut stage := 0
  for line in recordLines do
    let row ← parseRecord (records.size + 1) line
    if !consistentClass row then
      throw (rowError row.ordinal "Datensatzart, Schlüssel oder Quellenstatus passen nicht zusammen")
    let rowStage := match row.kind with
      | .document => 1 | .paragraph => 2 | .annex => 3 | .provision => 4 | .lapsed => 5
    if rowStage < stage then
      throw (rowError row.ordinal "Unbekannte Reihenfolge der Datensatzarten")
    stage := rowStage
    if xmlIds.contains row.documentId then
      throw (rowError row.ordinal "Doppelte RIS-Dokumentnummer")
    xmlIds := xmlIds.insert row.documentId
    if keys.contains row.key then
      throw (rowError row.ordinal "Doppelter Schlüssel " ++ row.key)
    keys := keys.insert row.key
    records := records.push row
  if (records[0]?).map (·.kind) != some .document then
    throw "Das Inventar beginnt nicht mit dem Dokumentkopf"
  let paragraphKeys := (records.filterMap fun row =>
    if row.kind == .paragraph then paragraphKey row.key else none).toList
  let lapsedKeys := (records.filterMap fun row =>
    if row.kind == .lapsed then paragraphKey row.key else none).toList
  if not (strictlyIncreasing paragraphKeys) then
    throw "Paragraphenschlüssel sind nicht aufsteigend"
  if not (strictlyIncreasing lapsedKeys) then
    throw "Außer Kraft getretene Paragraphenschlüssel sind nicht aufsteigend"
  let annexes := records.filterMap fun row => if row.kind == .annex then annexNumber row.key else none
  if not (strictlyIncreasing (annexes.toList.map (·, ""))) then
    throw "Anlagen sind nicht aufsteigend"
  let stems := (paragraphKeys ++ lapsedKeys).map (·.1)
  if stems.isEmpty then
    throw "Das Inventar enthält keinen Paragraphen"
  let last := stems.foldl max 0
  if not (coversRange stems 1 last) then
    throw s!"Stammnummern bis § {last} sind nicht lückenlos durch Paragraphen oder Wegfall belegt"
  return ⟨header, records⟩

private def count (rows : Array Record) (p : Record → Bool) : Nat := rows.countP p

private def kindSummary (inv : CheckedInventory) (kind : Kind) : String :=
  let rows := inv.records.filter (·.kind == kind)
  let stems := rows.filterMap fun row => paragraphKey row.key |>.map (·.1)
  let last := if kind == .paragraph || kind == .lapsed then some (stems.foldl max 0) else none
  let values := [rows.size, count rows (·.status == .text), count rows (·.status == .empty),
    count rows (·.status == .repealed), count rows (·.status == .historic)]
  String.intercalate "\t" ((toString kind :: values.map toString ++
    [last.getD 0, count rows (·.coverage == .source), count rows (·.coverage == .mvp),
      count rows (·.coverage == .dependency), count rows (·.coverage == .interface),
      count rows (·.coverage == .structure)].map toString))

def summaryTsv (inv : CheckedInventory) : String :=
  let header := inv.header
  let head := String.intercalate "\t"
    ["all-ris-checked-v1", header.sourceId, header.fassungVom, header.aggregate,
     toString inv.records.size]
  String.intercalate "\n" (head :: [Kind.document, .paragraph, .annex, .provision, .lapsed].map (kindSummary inv))

/-!  Gegenproben am Prüfer und Nachweise zu den Konsistenzregeln. -/

private def zeros : String := String.mk (List.replicate 64 '0')
private def ones : String := String.mk (List.replicate 64 '1')

private def fixture : String :=
  String.intercalate "\n" [
    s!"all-ris-v1\tbeispiel\t2026-12-10\t{zeros}\t6",
    s!"1\tNOR00000001\tdocument\t0\t§ 0\t\t2026-10-01\t\tstructure\t10\t{zeros}\t0\t{ones}\tstructure\t",
    s!"2\tNOR00000002\tparagraph\t1\t§ 1\tRegelungsgegenstand\t2018-08-21\t\ttext\t100\t{zeros}\t0\t{ones}\tsource\t1. Teil",
    s!"3\tNOR00000003\tparagraph\t2a\t§ 2a\tZwei\t2018-08-21\t2028-12-31\ttext\t90\t{zeros}\t0\t{ones}\tmvp\t1. Teil",
    s!"4\tNOR00000004\tannex\tAnl. 1\tAnl. 1\t\t2018-08-21\t\ttext\t50\t{zeros}\t0\t{ones}\tsource\t",
    s!"5\tNOR00000005\tprovision\tbgbl/i/2000/135/A18P3\tArt. 18 § 3\t\t2001-07-01\t\ttext\t40\t{zeros}\t0\t{ones}\tsource\t",
    s!"6\tNOR00000006\tlapsed\t3\t§ 3\t\t2018-08-21\t2026-02-28\trepealed\t5\t{zeros}\t0\t{ones}\tstructure\t"]

private def accepted (data : String) : Option String :=
  (checkText "beispiel" data).toOption.map summaryTsv

private def rejected (data : String) : Option String :=
  match checkText "beispiel" data with
  | .error message => some message
  | .ok _ => none

private def fixtureSummary : String :=
  String.intercalate "\n" [
    s!"all-ris-checked-v1\tbeispiel\t2026-12-10\t{zeros}\t6",
    "document\t1\t0\t0\t0\t0\t0\t0\t0\t0\t0\t1",
    "paragraph\t2\t2\t0\t0\t0\t2\t1\t1\t0\t0\t0",
    "annex\t1\t1\t0\t0\t0\t0\t1\t0\t0\t0\t0",
    "provision\t1\t1\t0\t0\t0\t0\t1\t0\t0\t0\t0",
    "lapsed\t1\t0\t0\t1\t0\t3\t0\t0\t0\t0\t1"]

#guard accepted fixture == some fixtureSummary
#guard provisionLabel "lgbl/WI/1930/11/A5a" == some "Art. 5a"
#guard provisionLabel "lgbl/WI/1930/11/A5ab" == none
#guard provisionLabel "lgbl/WI/1930/11/A05" == none
#guard annexNumber "Anl. 1" == some 1
#guard annexNumber "Anl. 01" == none
#guard digitsValue ['1', '0'] == some 10
#guard digitsValue ['0'] == none
#guard isoDate "2028-02-29"
#guard !isoDate "2026-02-29"
#guard !isoDate "2026-19-99"
#guard !isoDate "2026-00-00"
#guard rejected (fixture.replace "NOR00000002" "LXX00000002") == some "Datensatz 2 · Ungültige RIS-Dokumentnummer"
#guard (accepted (fixture.replace "NOR00000002" "LWI00000002")).isSome
#guard rejected (fixture.replace "paragraph\t2a\t§ 2a" "paragraph\t1\t§ 1") ==
  some "Datensatz 3 · Doppelter Schlüssel 1"
#guard rejected (fixture.replace "\tlapsed\t3\t§ 3\t\t2018-08-21\t2026-02-28\trepealed\t5"
    "\tlapsed\t4\t§ 4\t\t2018-08-21\t2026-02-28\trepealed\t5") ==
  some "Stammnummern bis § 4 sind nicht lückenlos durch Paragraphen oder Wegfall belegt"
#guard rejected (fixture.replace "paragraph\t1\t§ 1" "paragraph\t2b\t§ 2b") ==
  some "Paragraphenschlüssel sind nicht aufsteigend"
#guard rejected (fixture.replace "paragraph\t2a\t§ 2a" "paragraph\t1b\t§ 1b") ==
  some "Stammnummern bis § 3 sind nicht lückenlos durch Paragraphen oder Wegfall belegt"
#guard rejected (fixture.replace "\tmvp\t1. Teil" "\tstructure\t1. Teil") ==
  some "Datensatz 3 · Datensatzart, Schlüssel oder Quellenstatus passen nicht zusammen"
#guard rejected (fixture.replace "2018-08-21\t2028-12-31" "2028-12-31\t2018-08-21") ==
  some "Datensatz 3 · Datensatzart, Schlüssel oder Quellenstatus passen nicht zusammen"
#guard rejected (fixture.replace "\ttext\t100\t" "\ttext\t0\t") ==
  some "Datensatz 2 · Datensatzart, Schlüssel oder Quellenstatus passen nicht zusammen"
#guard rejected (fixture.replace "Art. 18 § 3" "Art. 18 § 4") ==
  some "Datensatz 5 · Datensatzart, Schlüssel oder Quellenstatus passen nicht zusammen"
-- Auch ein Anhang kann an Regeln gebunden sein, aber nur mit Text.
private def boundAnnex (status : String) (length : Nat) : String :=
  fixture.replace s!"\ttext\t50\t{zeros}\t0\t{ones}\tsource" s!"\t{status}\t{length}\t{zeros}\t0\t{ones}\tmvp"
#guard (accepted (boundAnnex "text" 50)).isSome
#guard rejected (boundAnnex "empty" 0) ==
  some "Datensatz 4 · Datensatzart, Schlüssel oder Quellenstatus passen nicht zusammen"
#guard (match checkText "anders" fixture with
    | .error message => some message
    | .ok _ => none) == some "Abweichende Quellen-ID im Inventarkopf"

theorem paragraphKey_examples :
    paragraphKey "12" = some (12, "") ∧ paragraphKey "137a" = some (137, "a") ∧
    paragraphKey "012" = none ∧ paragraphKey "12B" = none ∧ paragraphKey "1aa" = some (1, "aa") := by
  decide

theorem provisionLabel_examples :
    provisionLabel "bgbl/i/2000/135/A18P3" = some "Art. 18 § 3" ∧
    provisionLabel "bgbl/1989/656/A3" = some "Art. 3" ∧ provisionLabel "bgbl/i/2000/135/B3" = none := by
  decide

theorem strictlyIncreasing_examples :
    strictlyIncreasing [(1, ""), (1, "a"), (2, ""), (2, "ab")] = true ∧
    strictlyIncreasing [(1, ""), (1, "")] = false ∧ strictlyIncreasing [(2, ""), (1, "a")] = false := by
  decide

theorem coversRange_examples :
    coversRange [3, 1, 2] 1 3 = true ∧ coversRange [1, 2] 1 3 = false ∧
    coversRange [] 5 4 = true := by decide

/-- Die Bereichsprüfung einer lückenlosen Stammnummernfolge ist genau die
    Mitgliedschaft jeder Nummer im Bestand. -/
theorem coversRange_complete {stems : List Nat} {first last : Nat}
    (covered : coversRange stems first last = true) : ∀ k, first ≤ k → k ≤ last → k ∈ stems :=
  (coversRange_iff stems first last).mp covered

theorem boundParagraphHasText (row : Record) (kind : row.kind = .paragraph)
    (consistent : consistentClass row = true) (coverage : row.coverage = .mvp) :
    row.status = .text ∧ 0 < row.textLength := by
  cases status : row.status <;>
    simp_all [consistentClass, kind, coverage, status, Coverage.bound, Coverage.isStructure,
      Coverage.isSource, Status.isText]

theorem lapsedParagraphHasLeftForce (row : Record) (kind : row.kind = .lapsed)
    (consistent : consistentClass row = true) :
    isoDate row.inForceTo = true ∧ row.inForceFrom ≤ row.inForceTo := by
  simp only [consistentClass, kind, Coverage.isStructure] at consistent
  refine ⟨?_, ?_⟩ <;>
    simp_all [Coverage.isStructure, Bool.and_eq_true, decide_eq_true_eq]

end AustrianLegalLean.Inventory
