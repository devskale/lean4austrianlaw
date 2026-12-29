import Lean.Data.Json
import AustrianLegalLean.Analysis.Lesarten

/-!
Eingabe beliebiger Tatsachen zum Datum eines Eignungsnachweises als JSON.

Die Rechtsfolge kommt aus `Certificates.assess`; `assess_sound` und `assess_open_witness` gelten
für jeden Fall, also auch für eingelesene. Nicht bewiesen, sondern getestet ist das Einlesen
(`scripts/check_eingabe.py`).

Fehlendes wird nie ergänzt: Tage, Verfahren und Höchstalter müssen genannt sein, notfalls als
`null`. Fehlt eine Beleglage, gilt sie als ungeklärt. Unbekannte Felder werden abgelehnt, damit
kein Tippfehler eine Angabe verschluckt.
-/

namespace AustrianLegalLean.Eingabe

open Lean (Json)
open AustrianLegalLean.BVergG2018 AustrianLegalLean.BVergG2018.Certificates

def kindOfTag (tag : String) : Option Kind := allKinds.find? (Report.tagKindOfCertificate · == tag)

def procedureOfTag (tag : String) : Option Procedure := allProcedures.find? (Report.tagProcedure · == tag)

def evidenceOfTag (tag : String) : Option Evidence :=
  [Evidence.yes, .no, .unknown, .disputed].find? (Report.tagEvidence · == tag)

/-- Jede Nachweisart ist über ihre Kennung erreichbar und wird mit keiner anderen verwechselt. -/
theorem kindOfTag_tag (kind : Kind) : kindOfTag (Report.tagKindOfCertificate kind) = some kind := by
  cases kind <;> decide

theorem procedureOfTag_tag (procedure : Procedure) :
    procedureOfTag (Report.tagProcedure procedure) = some procedure := by
  cases procedure <;> decide

theorem evidenceOfTag_tag (evidence : Evidence) : evidenceOfTag (Report.tagEvidence evidence) = some evidence := by
  cases evidence <;> decide

/-- Tag im Format JJJJ-MM-TT. Ob es ihn im Kalender gibt, prüft das Modell (`CertificateCase.defects`). -/
def parseDate (text : String) : Option Date :=
  match text.splitOn "-" with
  | [year, month, day] =>
    if year.length == 4 && month.length == 2 && day.length == 2 && [year, month, day].all (·.all Char.isDigit) then do
      return ⟨← year.toNat?, ← month.toNat?, ← day.toNat?⟩
    else none
  | _ => none

/-- Größtes angenommenes Höchstalter in Monaten; mehr ist ein Eingabefehler. -/
def maxLimit : Nat := 1200

def fieldNames : List String :=
  ["id", "description", "kind", "procedure", "initiatedOn", "eventOn", "laterOn", "checkedOn", "awardOn", "issued",
   "limitMonths", "limitOn", "covers", "newest", "accurate"]

private def field (json : Json) (key : String) : Option Json := (json.getObjVal? key).toOption

private def required (json : Json) (key : String) : Except String Json :=
  match field json key with
  | some value => .ok value
  | none => .error s!"{key} fehlt"

private def text (key : String) : Json → Except String String
  | .str value => .ok value
  | _ => .error s!"{key} muss eine Zeichenkette sein"

private def tagged (key : String) (find : String → Option α) (all : List String) (json : Json) : Except String α := do
  match find (← text key json) with
  | some value => return value
  | none => throw s!"{key}: erlaubt sind {String.intercalate ", " all}"

private def date (key : String) (json : Json) : Except String Date := do
  match parseDate (← text key json) with
  | some day => return day
  | none => throw s!"{key}: Tag im Format JJJJ-MM-TT erwartet"

private def nullable (read : Json → Except String α) : Json → Except String (Option α)
  | .null => .ok none
  | json => some <$> read json

private def optionalText (json : Json) (key default : String) : Except String String :=
  match field json key with
  | some value => text key value
  | none => .ok default

private def optionalDate (json : Json) (key : String) : Except String (Option Date) :=
  match field json key with
  | some value => nullable (date key) value
  | none => .ok none

private def evidence (json : Json) (key : String) : Except String Evidence :=
  match field json key with
  | some .null | none => .ok .unknown
  | some value => tagged key evidenceOfTag ["yes", "no", "unknown", "disputed"] value

private def limit (json : Json) : Except String (Option Nat) := do
  nullable (fun value => match value.getNat? with
    | .ok months => if months ≤ maxLimit then .ok months else .error s!"limitMonths: höchstens {maxLimit}"
    | .error _ => .error "limitMonths: ganze Zahl oder null erwartet") (← required json "limitMonths")

/-- Der Bezugstag muss genannt sein, sobald die Ausschreibung ein Höchstalter verlangt; `null`
    heißt dann, dass sie keinen nennt und der maßgebliche Tag gilt. -/
private def limitDay (json : Json) : Except String (Option Date) :=
  match field json "limitOn", field json "limitMonths" with
  | none, some .null | none, none => .ok none
  | none, some _ => .error "limitOn fehlt (null, wenn die Ausschreibung keinen Bezugstag nennt)"
  | some value, _ => nullable (date "limitOn") value

private def errorOf : Except String α → List String
  | .error message => [message]
  | .ok _ => []

private def keys : Json → List String
  | .obj fields => fields.fold (fun names name _ => names ++ [name]) []
  | _ => []

/-- Einen Fall lesen; bei Fehlern werden alle auf einmal genannt. -/
def readCase (position : Nat) (json : Json) : Except (List String) CertificateCase :=
  match json with
  | .obj _ =>
    let id := optionalText json "id" (toString position)
    let description := optionalText json "description" ""
    let kind := required json "kind" >>= tagged "kind" kindOfTag (allKinds.map Report.tagKindOfCertificate)
    let procedure := required json "procedure" >>=
      tagged "procedure" procedureOfTag (allProcedures.map Report.tagProcedure)
    let initiatedOn := required json "initiatedOn" >>= date "initiatedOn"
    let eventOn := required json "eventOn" >>= date "eventOn"
    let laterOn := required json "laterOn" >>= nullable (date "laterOn")
    let issued := required json "issued" >>= nullable (date "issued")
    let checkedOn := optionalDate json "checkedOn"
    let awardOn := optionalDate json "awardOn"
    let months := limit json
    let limitOn := limitDay json
    let covers := evidence json "covers"
    let newest := evidence json "newest"
    let accurate := evidence json "accurate"
    let errors := ((keys json).filter (!fieldNames.contains ·)).map (s!"unbekanntes Feld {·}") ++
      errorOf id ++ errorOf description ++ errorOf kind ++ errorOf procedure ++ errorOf initiatedOn ++
      errorOf eventOn ++ errorOf laterOn ++ errorOf checkedOn ++ errorOf awardOn ++ errorOf issued ++
      errorOf months ++ errorOf limitOn ++ errorOf covers ++ errorOf newest ++ errorOf accurate
    let result : Except String CertificateCase := do
      return { id := ← id, description := ← description, kind := ← kind, procedure := ← procedure,
               initiatedOn := ← initiatedOn, eventOn := ← eventOn, laterOn := ← laterOn,
               checkedOn := ← checkedOn, awardOn := ← awardOn, issued := ← issued, limit := ← months,
               limitOn := ← limitOn, covers := ← covers, newest := ← newest, accurate := ← accurate }
    match errors, result with
    | [], .ok c => .ok c
    | _, _ => .error errors
  | _ => .error ["Fall muss ein JSON-Objekt sein"]

/-- Fundstelle aus der Kennung einer Aussage, etwa `bvergg2018.79.1.z1.open`: § 79 Abs. 1 Z 1.
    Der letzte Teil ist nur ein Stichwort. -/
def citation (source : String) : String :=
  match source.splitOn "." with
  | law :: paragraph :: rest =>
    let part (p : String) : String :=
      if p.all Char.isDigit then s!" Abs. {p}"
      else if p.startsWith "z" && (p.drop 1).all Char.isDigit then s!" Z {p.drop 1}"
      else s!" lit. {p}"
    s!"§ {paragraph}" ++ String.join (rest.dropLast.map part) ++ " BVergG 2018" ++
      (if law == "bvergg2018alt" then " (Fassung bis 28.2.2026)" else "")
  | _ => source

/-- Hinweise, die das Ergebnis nicht ändern, aber gelesen werden müssen. -/
def warnings (c : CertificateCase) : List String :=
  (if Report.pinnedFassungVom < c.initiatedOn.render then
    [s!"Verfahren nach dem {Report.pinnedFassungVom} eingeleitet: Spätere Gesetzesänderungen kennt das Modell nicht."] else []) ++
  (if c.limit.isSome && (statutoryMonths c.kind c.procedure).isSome then
    ["Das Höchstalter laut Ausschreibung bleibt unberücksichtigt; für diese Auskunft gilt das gesetzliche."] else [])

def resultJson (position : Nat) (json : Json) : String × Bool :=
  match readCase position json with
  | .ok c => (Report.Json.obj [("ok", Report.Json.flag true), ("sentence", Report.Json.str (Lesarten.sentence c)),
      ("case", Report.certificateCaseJson c), ("alternatives", Lesarten.alternativesJson c),
      ("citations", Report.Json.strings ((certificateSources c).map citation).eraseDups),
      ("warnings", Report.Json.strings (warnings c))], true)
  | .error errors => (Report.Json.obj [("ok", Report.Json.flag false), ("position", Report.Json.num position),
      ("errors", Report.Json.strings errors)], false)

/-- Steht außerhalb von Zeichenketten eine Zahl mit Exponent? Der JSON-Leser rechnet `1e999999999`
    aus und bliebe hängen; gebraucht wird die Schreibweise hier nicht. -/
def hasExponent (input : String) : Bool :=
  let step := fun ((found, inside, escaped, digit) : Bool × Bool × Bool × Bool) (c : Char) =>
    if inside then (found, escaped || c != '"', !escaped && c == '\\', false)
    else (found || (digit && (c == 'e' || c == 'E')), c == '"', false, c.isDigit)
  (input.foldl step (false, false, false, false)).1

/-- Ein Fall oder eine Liste von Fällen. Der zweite Wert sagt, ob alle gelesen werden konnten. -/
def certificates (input : String) : Except String (String × Bool) := do
  if hasExponent input then throw "Zahlen mit Exponent sind nicht zugelassen"
  let json ← Json.parse input
  let cases := match json with
    | .arr values => values.toList
    | single => [single]
  let results := cases.zipIdx.map fun (single, index) => resultJson (index + 1) single
  return (Report.Json.obj [
    ("schemaVersion", Report.Json.num 1), ("sourceId", Report.Json.str Report.pinnedNormSet),
    ("fassungVom", Report.Json.str Report.pinnedFassungVom), ("scope", Report.Json.str Report.certificateScope),
    ("results", Report.Json.array (results.map (·.1)))], results.all (·.2))

end AustrianLegalLean.Eingabe
