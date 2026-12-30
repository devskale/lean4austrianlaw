import AustrianLegalLean.Analysis.Report
import AustrianLegalLean.Analysis.Varianten

/-!
Ergebnis je Lesart, wenn das Datum eines Eignungsnachweises offen bleibt, und das Ergebnis als
fertiger Satz.

Wer nur den strittigen Punkt erfährt, muss die Folgen selbst ausrechnen. Hier rechnet sie dieselbe
Regel aus, auf der `Certificates.assess` beruht. `alternatives_sound` und `alternatives_cover`
sagen: Jede Zeile gilt für alle Sachverhalte und Lesarten, die sie nennt, und keine fehlt.
-/

namespace AustrianLegalLean.Lesarten

open AustrianLegalLean.BVergG2018 AustrianLegalLean.BVergG2018.Certificates

abbrev Situation := Facts × Reading

abbrev Choice := Varianten.Choice Situation

def outcome (s : Situation) : Bool := fits s.1 s.2

/-- Tag in der üblichen Schreibweise. -/
def dayText (day : Date) : String := s!"{day.day}.{day.month}.{day.year}"

def questions (c : CertificateCase) : List (List Choice) :=
  [ [ ⟨"counting", "backward", "die Monate vom Bezugstag zurückgerechnet werden", fun s => !s.2.forward⟩,
      ⟨"counting", "forward", "die Monate vom Ausstellungstag an gezählt werden", fun s => s.2.forward⟩ ],
    [ ⟨"ageDay", "eligibility", s!"die sechs Monate am Eignungszeitpunkt ({dayText c.decisive}) gemessen werden",
        fun s => s.2.ageDay == .eligibility⟩,
      ⟨"ageDay", "check", s!"die sechs Monate am Tag der Prüfung ({dayText (c.checkedOn.getD c.decisive)}) gemessen werden",
        fun s => s.2.ageDay == .check⟩,
      ⟨"ageDay", "award", s!"die sechs Monate am Tag des Zuschlags ({dayText (c.awardOn.getD c.decisive)}) gemessen werden",
        fun s => s.2.ageDay == .award⟩ ],
    [ ⟨"lateEvidence", "date", "schon das spätere Ausstellungsdatum schadet", fun s => !s.2.byContent⟩,
      ⟨"lateEvidence", "content", "trotz späterer Ausstellung genügt, dass der Nachweis den maßgeblichen Tag inhaltlich abdeckt",
        fun s => s.2.byContent⟩ ],
    [ ⟨"latest", "accurate", "„letztgültig“ eine Bescheinigung meint, deren Inhalt am maßgeblichen Tag noch zutrifft",
        fun s => !s.2.newest⟩,
      ⟨"latest", "newest", "„letztgültig“ die zuletzt ausgestellte Bescheinigung meint", fun s => s.2.newest⟩ ],
    [ ⟨"covers", "yes", "der Nachweis den Zustand am maßgeblichen Tag belegt", fun s => s.1.covers⟩,
      ⟨"covers", "no", "der Nachweis den Zustand am maßgeblichen Tag nicht belegt", fun s => !s.1.covers⟩ ],
    [ ⟨"newest", "yes", "es keine neuere Bescheinigung gibt", fun s => s.1.newest⟩,
      ⟨"newest", "no", "es eine neuere Bescheinigung gibt", fun s => !s.1.newest⟩ ],
    [ ⟨"accurate", "yes", "der Inhalt am maßgeblichen Tag noch zutrifft", fun s => s.1.accurate⟩,
      ⟨"accurate", "no", "der Inhalt am maßgeblichen Tag nicht mehr zutrifft", fun s => !s.1.accurate⟩ ] ]

/-- Jede Frage lässt in jeder Lage mindestens eine ihrer Antworten zu. -/
theorem questions_cover (c : CertificateCase) (s : Situation) :
    ∀ q ∈ questions c, ∃ choice ∈ q, choice.holds s = true := by
  rcases s with ⟨f, r⟩
  intro q hq
  simp only [questions, List.mem_cons, List.not_mem_nil, or_false] at hq
  rcases hq with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · cases h : r.forward <;> simp [h]
  · cases h : r.ageDay <;> simp [h] <;> decide
  · cases h : r.byContent <;> simp [h]
  · cases h : r.newest <;> simp [h]
  · cases h : f.covers <;> simp [h]
  · cases h : f.newest <;> simp [h]
  · cases h : f.accurate <;> simp [h]

def verdict (c : CertificateCase) (row : List Choice) : Option Bool := Varianten.verdict (situations c) outcome row

def alternatives (c : CertificateCase) : List (List Choice) := Varianten.alternatives (situations c) outcome (questions c)

/-- Das Ergebnis einer Zeile gilt in jeder Lage, auf die ihre Bedingungen zutreffen. -/
theorem alternatives_sound (c : CertificateCase) (row : List Choice) {b : Bool} (h : verdict c row = some b)
    (s : Situation) (mem : s ∈ situations c) (holds : row.all (·.holds s) = true) : fits s.1 s.2 = b :=
  Varianten.sound _ outcome row h s mem holds

/-- Keine mögliche Lage bleibt ohne Zeile. -/
theorem alternatives_cover (c : CertificateCase) (s : Situation) (mem : s ∈ situations c) :
    ∃ row ∈ alternatives c, row.all (·.holds s) = true :=
  Varianten.cover _ outcome (questions c) s mem (questions_cover c s)

/-- Nur ein auswertbarer, offener Fall hat Lesarten zu zeigen. -/
def openRows (c : CertificateCase) : List (List Choice) :=
  match assess c with
  | .open _ => if c.usable then alternatives c else []
  | .certain _ => []

private def conditions (c : CertificateCase) (rows : List (List Choice)) (b : Bool) : List String :=
  (rows.filter (verdict c · == some b)).map fun row => "wenn " ++ String.intercalate " und " (row.map (·.text))

/-- Das Ergebnis als fertiger Satz, zum unveränderten Übernehmen. -/
def sentence (c : CertificateCase) : String :=
  let subject := match c.issued with
    | some day => s!"Der Nachweis vom {dayText day}"
    | none => "Der undatierte Nachweis"
  match assess c with
  | .certain true => s!"{subject} ist nach seinem Datum verwendbar. Maßgeblicher Tag: {dayText c.decisive}."
  | .certain false =>
    let why := String.intercalate " und " ((possibleGrounds c).map Report.groundText)
    s!"{subject} ist nach seinem Datum nicht verwendbar: {why}. Maßgeblicher Tag: {dayText c.decisive}."
  | .open reason =>
    if c.usable then
      let rows := openRows c
      s!"Ob der Nachweis vom {(c.issued.map dayText).getD "?"} nach seinem Datum verwendbar ist, ist offen." ++
        " Verwendbar ist er, " ++ String.intercalate "; oder " (conditions c rows true) ++ "." ++
        " Nicht verwendbar ist er, " ++ String.intercalate "; oder " (conditions c rows false) ++ "."
    else s!"Das Datum des Nachweises lässt sich nicht beurteilen: {reason}."

def alternativesJson (c : CertificateCase) : String :=
  Report.Json.arrayOf (fun row => Report.Json.obj [
    ("conditions", Report.Json.arrayOf (fun (choice : Choice) => Report.Json.obj [("question", Report.Json.str choice.key),
      ("answer", Report.Json.str choice.value), ("text", Report.Json.str choice.text)]) row),
    ("fits", Report.optional Report.Json.flag (verdict c row))]) (openRows c)

end AustrianLegalLean.Lesarten
