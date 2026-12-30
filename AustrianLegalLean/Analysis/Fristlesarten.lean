import AustrianLegalLean.Analysis.Lesarten

/-!
Fristen für eingegebene Tatsachen: Ergebnis je Lesart, sicherer Tag und das Ergebnis als Satz.

Der Tag des Zuschlags oder Antrags darf fehlen (`pending`). Dann nennt der Bericht nur das Ende der
Frist und den sicheren Tag: ab dem die Stillhaltefrist in jeder Lage abgelaufen ist oder bis zu dem
ein Antrag in jeder Lage rechtzeitig ist.
-/

namespace AustrianLegalLean.Fristlesarten

open AustrianLegalLean.BVergG2018.Deadlines
open AustrianLegalLean.Lesarten (dayText)

abbrev Situation := Facts × Reading
abbrev Choice := Varianten.Choice Situation

def outcome (s : Situation) : Bool := answer s.1 s.2

def questions : List (List Choice) :=
  [ [ ⟨"standstill", "regulation", "die Stillhaltefrist nach der Verordnung 1182/71 endet", fun s => !s.2.standstillAvg⟩,
      ⟨"standstill", "avg", "die Stillhaltefrist nach § 33 Abs. 2 AVG endet", fun s => s.2.standstillAvg⟩ ],
    [ ⟨"backward", "endpoint", "der siebte Tag vor dem Ablauf der Angebotsfrist noch genügt",
        fun s => s.2.backward == .endpoint⟩,
      ⟨"backward", "fullDays", "sieben volle Tage dazwischenliegen müssen und sich ein Fristende an einem geschlossenen Tag nicht verschiebt",
        fun s => s.2.backward == .fullDays⟩,
      ⟨"backward", "fullDaysShifted", "sieben volle Tage dazwischenliegen müssen, ein Fristende an einem geschlossenen Tag sich aber auf den nächsten offenen Tag verschiebt",
        fun s => s.2.backward == .fullDaysShifted⟩ ],
    [ ⟨"electronic", "yes", "elektronisch übermittelt, bereitgestellt oder bekanntgemacht wurde", fun s => s.1.electronic⟩,
      ⟨"electronic", "no", "auf anderem Weg übermittelt wurde", fun s => !s.1.electronic⟩ ] ]

/-- Jede Frage lässt in jeder Lage mindestens eine ihrer Antworten zu. -/
theorem questions_cover (s : Situation) : ∀ q ∈ questions, ∃ choice ∈ q, choice.holds s = true := by
  rcases s with ⟨f, r⟩
  intro q hq
  simp only [questions, List.mem_cons, List.not_mem_nil, or_false] at hq
  rcases hq with rfl | rfl | rfl
  · cases h : r.standstillAvg <;> simp [h]
  · cases h : r.backward <;> simp [h] <;> decide
  · cases h : f.electronic <;> simp [h]

def verdict (c : DeadlineCase) (row : List Choice) : Option Bool := Varianten.verdict (situations c) outcome row

def alternatives (c : DeadlineCase) : List (List Choice) := Varianten.alternatives (situations c) outcome questions

/-- Das Ergebnis einer Zeile gilt in jeder Lage, auf die ihre Bedingungen zutreffen. -/
theorem alternatives_sound (c : DeadlineCase) (row : List Choice) {b : Bool} (h : verdict c row = some b)
    (s : Situation) (mem : s ∈ situations c) (holds : row.all (·.holds s) = true) : answer s.1 s.2 = b :=
  Varianten.sound _ outcome row h s mem holds

/-- Keine mögliche Lage bleibt ohne Zeile. -/
theorem alternatives_cover (c : DeadlineCase) (s : Situation) (mem : s ∈ situations c) :
    ∃ row ∈ alternatives c, row.all (·.holds s) = true :=
  Varianten.cover _ outcome questions s mem (questions_cover s)

def openRows (c : DeadlineCase) : List (List Choice) :=
  match assess c with
  | .open _ => if c.usable then alternatives c else []
  | .certain _ => []

private def latest (days : List Date) : Option Date :=
  days.head?.map fun first => days.foldl (fun a b => if a.le b then b else a) first

private def earliest (days : List Date) : Option Date :=
  days.head?.map fun first => days.foldl (fun a b => if a.le b then a else b) first

/-- Beim Zuschlag der Tag nach dem spätesten, sonst der früheste mögliche letzte Tag; `none`, wenn
    keine Frist läuft oder das Ergebnis an diesem Tag nicht in jeder Lage günstig ist. -/
def safeDay (c : DeadlineCase) : Option Date :=
  let day := if c.question == .award then (latest (lastDays c)).map Date.next else earliest (lastDays c)
  day.filter fun day => (situations c).all fun s => answer { s.1 with act := day } s.2

private theorem filter_holds {α : Type} {o : Option α} {p : α → Bool} {a : α} (h : o.filter p = some a) : p a = true := by
  cases o with
  | none => simp [Option.filter] at h
  | some b =>
    simp only [Option.filter] at h
    split at h
    · rename_i good
      cases h
      exact good
    · cases h

/-- Am sicheren Tag ist die Stillhaltefrist in jeder Lage abgelaufen, ein Antrag in jeder Lage
    rechtzeitig. Andere Hindernisse, etwa eine einstweilige Verfügung, kennt das Modell nicht. -/
theorem safeDay_sound (c : DeadlineCase) {day : Date} (h : safeDay c = some day) (s : Situation)
    (mem : s ∈ situations c) : answer { s.1 with act := day } s.2 = true := by
  unfold safeDay at h
  dsimp only at h
  have good := filter_holds h
  exact List.all_eq_true.mp good s mem

private def conditions (c : DeadlineCase) (rows : List (List Choice)) (b : Bool) : String :=
  String.intercalate "; oder " ((rows.filter (verdict c · == some b)).map fun row =>
    "wenn " ++ String.intercalate " und " (row.map (·.text)))

private def periodText (c : DeadlineCase) : String :=
  let name := if c.question == .award then "Stillhaltefrist" else "Frist"
  s!"Letzter Tag der {name}: {String.intercalate " oder " (((lastDays c).mergeSort Date.le).map dayText)}"

/-- Das Ergebnis als fertiger Satz, zum unveränderten Übernehmen. -/
def sentence (c : DeadlineCase) (pending : Bool) : String :=
  let award := c.question == .award
  if !c.usable then s!"Die Frist lässt sich nicht beurteilen: {String.intercalate "; " c.defects}."
  else if award && c.exemption != .none then
    "Es läuft keine Stillhaltefrist" ++
      (if pending then "." else s!"; der Zuschlag vom {dayText c.act} ist nicht nach § 144 BVergG 2018 nichtig.")
  else if award && !c.noticed then
    if pending then "Die Stillhaltefrist hat noch nicht begonnen. Vor dem Zuschlag ist die Zuschlagsentscheidung mitzuteilen (§ 143 BVergG 2018)."
    else s!"Der Zuschlag vom {dayText c.act} ist nicht schon nach § 144 BVergG 2018 nichtig, wurde aber ohne die vorgeschriebene Mitteilung erteilt (§ 143 BVergG 2018)."
  else if pending then
    let unsure := (lastDays c).length > 1
    periodText c ++ (if unsure then ", je nach Lesart oder ungeklärter Tatsache." else ".") ++
      match safeDay c with
      | some day => if award then s!" Ab dem {dayText day} ist sie in jedem Fall abgelaufen."
          else if unsure then s!" In jedem Fall rechtzeitig ist ein Antrag bis {dayText day}." else ""
      | none => ""
  else match assess c with
    | .certain true => (if award then s!"Der Zuschlag vom {dayText c.act} wurde nach Ablauf der Stillhaltefrist erteilt."
        else s!"Der Antrag vom {dayText c.act} ist rechtzeitig.") ++ s!" {periodText c}."
    | .certain false => (if award then s!"Der Zuschlag vom {dayText c.act} wurde vor Ablauf der Stillhaltefrist erteilt und ist absolut nichtig."
        else s!"Der Antrag vom {dayText c.act} ist verspätet.") ++ s!" {periodText c}."
    | .open _ =>
      let rows := openRows c
      if award then s!"Ob der Zuschlag vom {dayText c.act} nach Ablauf der Stillhaltefrist erteilt wurde, ist offen. {periodText c}." ++
        s!" Wirksam ist er insoweit, {conditions c rows true}. Absolut nichtig ist er, {conditions c rows false}."
      else s!"Ob der Antrag vom {dayText c.act} rechtzeitig ist, ist offen. {periodText c}." ++
        s!" Rechtzeitig ist er, {conditions c rows true}. Verspätet ist er, {conditions c rows false}."

def alternativesJson (c : DeadlineCase) : String :=
  Report.Json.arrayOf (fun row => Report.Json.obj [
    ("conditions", Report.Json.arrayOf (fun (choice : Choice) => Report.Json.obj [("question", Report.Json.str choice.key),
      ("answer", Report.Json.str choice.value), ("text", Report.Json.str choice.text)]) row),
    ("result", Report.optional Report.Json.flag (verdict c row))]) (openRows c)

end AustrianLegalLean.Fristlesarten
