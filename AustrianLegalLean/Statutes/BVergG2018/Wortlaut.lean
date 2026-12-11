import AustrianLegalLean.Core
import AustrianLegalLean.Statutes.BVergG2018.Thresholds

/-!
§ 12 Abs. 1 BVergG 2018 – Herleitung der Beträge aus dem Wortlaut und Gegenprobe.

Die Tabelle `kundmachungen` in `Thresholds.lean` ist von Hand geschrieben. Diese
Datei enthält den Wortlaut der Fußnoten, der Kundmachungen und des Gesetzestextes
als Zeichenketten und liest Stichtag und Betrag daraus. Sätze zeigen, dass die so
gelesenen Zeilen der Tabelle gleichen. Dass die Zeichenketten dem archivierten
Text entsprechen, prüft `scripts/check_wortlaut.py` gegen das Quellenmanifest.

Dazu kommt eine zweite, unabhängig geschriebene Schwellenwert-Funktion, die nur
auf das Jahr des Stichtags sieht, mit Übereinstimmungssatz.

Das Lesen deckt die hier vorkommenden Schreibweisen ab: Beträge in Dreiergruppen
vor dem Wort "Euro", Stichtage als "ab 1.1.2020:" oder "ab 1. Jänner 2020".
Welche Fußnote zu welcher Ziffer gehört, steht nicht im Zitat; diese Zuordnung
bleibt eine Lesart.
-/

namespace AustrianLegalLean.BVergG2018.Wortlaut

/-- Ein Zitat: Aussage des Quellenmanifests und ihr Wortlaut. -/
abbrev Quote := String × String

/-- Zerlegt eine Zeichenfolge am Trennzeichen; leere Teile entfallen. -/
def splitAux (sep : Char) : List Char → List Char → List (List Char)
  | [], current => if current.isEmpty then [] else [current.reverse]
  | c :: rest, current =>
    if c = sep then
      (if current.isEmpty then splitAux sep rest [] else current.reverse :: splitAux sep rest [])
    else splitAux sep rest (c :: current)

def split (sep : Char) (text : List Char) : List (List Char) := splitAux sep text []

def isDigit (c : Char) : Bool := 48 ≤ c.toNat && c.toNat ≤ 57

def isNumber (word : List Char) : Bool := !word.isEmpty && word.all isDigit

def number (digits : List Char) : Nat := digits.foldl (fun n c => n * 10 + (c.toNat - 48)) 0

/-- Die Zifferngruppen unmittelbar vor dem Wort "Euro". -/
def amountAux : List (List Char) → List Char → Option Nat
  | [], _ => none
  | word :: rest, digits =>
    if word = ['E', 'u', 'r', 'o'] then (if digits.isEmpty then none else some (number digits))
    else if isNumber word then amountAux rest (digits ++ word)
    else amountAux rest []

/-- Betrag in Euro, wie er im Wortlaut vor "Euro" steht. -/
def amount (text : String) : Option Nat := amountAux (split ' ' text.toList) []

def monthNumber (name : List Char) : Option Nat :=
  if name = "Jänner".toList then some 1 else if name = "Februar".toList then some 2
  else if name = "März".toList then some 3 else if name = "April".toList then some 4
  else if name = "Mai".toList then some 5 else if name = "Juni".toList then some 6
  else if name = "Juli".toList then some 7 else if name = "August".toList then some 8
  else if name = "September".toList then some 9 else if name = "Oktober".toList then some 10
  else if name = "November".toList then some 11 else if name = "Dezember".toList then some 12
  else none

/-- Stichtag in der Schreibweise "1.1.2020:" der Fußnoten. -/
def shortDate (word : List Char) : Option Date :=
  match split '.' (word.filter fun c => c != ':') with
  | [day, month, year] =>
    if isNumber day && isNumber month && isNumber year then
      some ⟨number year, number month, number day⟩
    else none
  | _ => none

/-- Stichtag in der Schreibweise "1. Jänner 2020" der Kundmachungen. -/
def longDate (day month year : List Char) : Option Date :=
  match split '.' day, monthNumber month with
  | [digits], some m =>
    if isNumber digits && isNumber year then some ⟨number year, m, number digits⟩ else none
  | _, _ => none

/-- Der Stichtag nach dem Wort "ab". -/
def dateAux : List (List Char) → Option Date
  | [] => none
  | word :: rest =>
    if word = ['a', 'b'] then
      match rest with
      | day :: month :: year :: _ =>
        (match shortDate day with
          | some date => some date
          | none => longDate day month year)
      | day :: _ => shortDate day
      | [] => none
    else dateAux rest

def date (text : String) : Option Date := dateAux (split ' ' text.toList)

/-- Stichtag und Betrag einer Fußnote. -/
def entry (quote : Quote) : Option (Date × Nat) :=
  match date quote.2, amount quote.2 with
  | some d, some a => some (d, a)
  | _, _ => none

/-- Anm. 1 zu § 12 Abs. 1 Z 1. -/
def anm1 : List Quote :=
  [ ("bvergg2018.12.fn.anm1-2020", "Anm. 1: gemäß K, BGBl. II Nr. 358/2019, ab 1.1.2020: 139 000 Euro"),
    ("bvergg2018.12.fn.anm1-2022", "gemäß K, BGBl. II Nr. 560/2021, ab 1.1.2022: 140 000 Euro"),
    ("bvergg2018.12.fn.anm1-2024", "gemäß K, BGBl. II Nr. 374/2023, ab 1.1.2024: 143 000 Euro"),
    ("bvergg2018.12.fn.anm1-2026", "gemäß K, BGBl. II Nr. 214/2026, ab 1.1.2026: 140 000 Euro") ]

/-- Anm. 2 zu § 12 Abs. 1 Z 3. -/
def anm2 : List Quote :=
  [ ("bvergg2018.12.fn.anm2-2020", "Anm. 2: ab 1.1.2020: 214 000 Euro"),
    ("bvergg2018.12.fn.anm2-2022", "ab 1.1.2022: 215 000 Euro"),
    ("bvergg2018.12.fn.anm2-2024", "ab 1.1.2024: 221 000 Euro"),
    ("bvergg2018.12.fn.anm2-2026", "ab 1.1.2026: 216 000 Euro") ]

/-- Anm. 3 zu § 12 Abs. 1 Z 4. -/
def anm3 : List Quote :=
  [ ("bvergg2018.12.fn.anm3-2020", "Anm. 3: ab 1.1.2020: 5 350 000 Euro"),
    ("bvergg2018.12.fn.anm3-2022", "ab 1.1.2022: 5 382 000 Euro"),
    ("bvergg2018.12.fn.anm3-2024", "ab 1.1.2024: 5 538 000 Euro"),
    ("bvergg2018.12.fn.anm3-2026", "ab 1.1.2026: 5 404 000 Euro") ]

/-- Setzt je eine Fußnote zu Z 1, Z 3 und Z 4 zu einer Zeile zusammen. Die drei
    Fußnoten müssen denselben Stichtag nennen. -/
def footnoteRows : List Quote → List Quote → List Quote → Option (List ThresholdRow)
  | [], [], [] => some []
  | a :: as, b :: bs, c :: cs =>
    match entry a, entry b, entry c, footnoteRows as bs cs with
    | some (d1, central), some (d2, other), some (d3, works), some rows =>
      if d1 = d2 ∧ d2 = d3 then some (⟨d1, central, other, works⟩ :: rows) else none
    | _, _, _, _ => none
  | _, _, _ => none

/-- Die aus den Fußnoten gelesene Tabelle. -/
def rowsFromFootnotes : Option (List ThresholdRow) := footnoteRows anm1 anm2 anm3

/-- Eine Kundmachung der Schwellenwerte: Beträge zu Z 1, Z 3 und Z 4 und der Anwendungsbeginn. -/
structure Notice where
  z1 : Quote
  z3 : Quote
  z4 : Quote
  applicableFrom : Quote

def notices : List Notice :=
  [ { z1 := ("kschw2019.1.1.z1-amount", "139 000 Euro"),
      z3 := ("kschw2019.1.1.z3-amount", "214 000 Euro"),
      z4 := ("kschw2019.1.1.z4-amount", "5 350 000 Euro"),
      applicableFrom := ("kschw2019.1.2.applicable-from", "ab 1. Jänner 2020 anzuwenden") },
    { z1 := ("kschw2021.1.1.z1-amount", "140 000 Euro"),
      z3 := ("kschw2021.1.1.z3-amount", "215 000 Euro"),
      z4 := ("kschw2021.1.1.z4-amount", "5 382 000 Euro"),
      applicableFrom := ("kschw2021.1.2.applicable-from", "ab 1. Jänner 2022 anzuwenden") },
    { z1 := ("kschw2023.1.1.z1-amount", "143 000 Euro"),
      z3 := ("kschw2023.1.1.z3-amount", "221 000 Euro"),
      z4 := ("kschw2023.1.1.z4-amount", "5 538 000 Euro"),
      applicableFrom := ("kschw2023.1.2.applicable-from", "ab 1. Jänner 2024 anzuwenden") },
    { z1 := ("kschw2026.1.1.z1-amount", "140 000 Euro"),
      z3 := ("kschw2026.1.1.z3-amount", "216 000 Euro"),
      z4 := ("kschw2026.1.1.z4-amount", "5 404 000 Euro"),
      applicableFrom := ("kschw2026.1.2.applicable-from", "ab 1. Jänner 2026 anzuwenden") } ]

def noticeRow (notice : Notice) : Option ThresholdRow :=
  match date notice.applicableFrom.2, amount notice.z1.2, amount notice.z3.2, amount notice.z4.2 with
  | some d, some central, some other, some works => some ⟨d, central, other, works⟩
  | _, _, _, _ => none

def noticeRows : List Notice → Option (List ThresholdRow)
  | [] => some []
  | notice :: rest =>
    match noticeRow notice, noticeRows rest with
    | some row, some rows => some (row :: rows)
    | _, _ => none

/-- Die aus den Kundmachungen gelesene Tabelle. -/
def rowsFromNotices : Option (List ThresholdRow) := noticeRows notices

/-- Wortlaut der Ziffern des § 12 Abs. 1 mit den Beträgen von 2018. -/
def z1 : Quote :=
  ("bvergg2018.12.1.z1.central-supply-and-service-threshold",
    "bei Liefer- und Dienstleistungsaufträgen, die von in Anhang III genannten öffentlichen Auftraggebern vergeben werden, mindestens 144 000 Euro")
def z2 : Quote :=
  ("bvergg2018.12.1.z2.social-services-threshold",
    "bei Dienstleistungsaufträgen gemäß Anhang XVI mindestens 750 000 Euro beträgt")
def z3 : Quote :=
  ("bvergg2018.12.1.z3.other-supply-and-service-threshold",
    "bei allen übrigen Liefer- und Dienstleistungsaufträgen mindestens 221 000 Euro")
def z4 : Quote :=
  ("bvergg2018.12.1.z4.works-threshold", "bei Bauaufträgen mindestens 5 548 000 Euro")

/-- Die von Hand geschriebene Tabelle gleicht den aus den Fußnoten gelesenen Zeilen. -/
theorem kundmachungen_from_footnotes : rowsFromFootnotes = some kundmachungen := by decide

/-- Die von Hand geschriebene Tabelle gleicht den aus den Kundmachungen gelesenen Zeilen. -/
theorem kundmachungen_from_notices : rowsFromNotices = some kundmachungen := by decide

/-- Fußnoten des konsolidierten Gesetzestextes und Kundmachungen im Bundesgesetzblatt
    nennen dieselben Stichtage und Beträge. -/
theorem footnotes_agree_with_notices : rowsFromFootnotes = rowsFromNotices := by
  rw [kundmachungen_from_footnotes, kundmachungen_from_notices]

/-- Die Beträge des Gesetzestextes gleichen den aus dem Wortlaut gelesenen. -/
theorem statutory_from_text :
    amount z1.2 = some statutoryCentral ∧ amount z2.2 = some socialServicesThreshold ∧
      amount z3.2 = some statutoryOther ∧ amount z4.2 = some statutoryWorks := by decide

/-! Gegenprobe: zweite Schwellenwert-Funktion nach dem Jahr des Stichtags. -/

/-- § 12 Abs. 1 Z 1 mit Anm. 1, nach dem Jahr des Stichtags. Alle Änderungen
    gelten ab einem 1. Jänner. -/
def centralByYear (on : Date) : Nat :=
  if on.year < 2020 then 144000 else if on.year < 2022 then 139000
  else if on.year < 2024 then 140000 else if on.year < 2026 then 143000 else 140000

/-- § 12 Abs. 1 Z 3 mit Anm. 2, nach dem Jahr des Stichtags. -/
def otherByYear (on : Date) : Nat :=
  if on.year < 2020 then 221000 else if on.year < 2022 then 214000
  else if on.year < 2024 then 215000 else if on.year < 2026 then 221000 else 216000

/-- § 12 Abs. 1 Z 4 mit Anm. 3, nach dem Jahr des Stichtags. -/
def worksByYear (on : Date) : Nat :=
  if on.year < 2020 then 5548000 else if on.year < 2022 then 5350000
  else if on.year < 2024 then 5382000 else if on.year < 2026 then 5538000 else 5404000

/-- Ein gültiger Tag liegt genau dann an oder nach dem 1. Jänner eines Jahres,
    wenn sein Jahr dieses Jahr erreicht. -/
theorem newYear_le_iff {year : Nat} {on : Date} (valid : on.valid = true) :
    Date.le ⟨year, 1, 1⟩ on = true ↔ year ≤ on.year := by
  have bounds : ((1 ≤ on.month ∧ on.month ≤ 12) ∧ 1 ≤ on.day) ∧ on.day ≤ 31 := by
    simpa [Date.valid] using valid
  simp only [Date.le, Date.ordinal, decide_eq_true_eq]
  omega

theorem central_eq_byYear {on : Date} (valid : on.valid = true) :
    centralThreshold on = centralByYear on := by
  have y20 := newYear_le_iff (year := 2020) valid
  have y22 := newYear_le_iff (year := 2022) valid
  have y24 := newYear_le_iff (year := 2024) valid
  have y26 := newYear_le_iff (year := 2026) valid
  simp only [centralThreshold, centralByYear, lookup, lookupFun, kundmachungen, List.map,
    List.foldl, statutoryCentral, y20, y22, y24, y26]
  repeat' split
  all_goals first | rfl | omega

theorem other_eq_byYear {on : Date} (valid : on.valid = true) :
    otherThreshold on = otherByYear on := by
  have y20 := newYear_le_iff (year := 2020) valid
  have y22 := newYear_le_iff (year := 2022) valid
  have y24 := newYear_le_iff (year := 2024) valid
  have y26 := newYear_le_iff (year := 2026) valid
  simp only [otherThreshold, otherByYear, lookup, lookupFun, kundmachungen, List.map,
    List.foldl, statutoryOther, y20, y22, y24, y26]
  repeat' split
  all_goals first | rfl | omega

theorem works_eq_byYear {on : Date} (valid : on.valid = true) :
    worksThreshold on = worksByYear on := by
  have y20 := newYear_le_iff (year := 2020) valid
  have y22 := newYear_le_iff (year := 2022) valid
  have y24 := newYear_le_iff (year := 2024) valid
  have y26 := newYear_le_iff (year := 2026) valid
  simp only [worksThreshold, worksByYear, lookup, lookupFun, kundmachungen, List.map,
    List.foldl, statutoryWorks, y20, y22, y24, y26]
  repeat' split
  all_goals first | rfl | omega

end AustrianLegalLean.BVergG2018.Wortlaut
