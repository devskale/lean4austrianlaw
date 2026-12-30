import AustrianLegalLean.Calendar

/-!
§§ 143, 144, 343, 344 und 354 BVergG 2018 – Stillhaltefrist, Zuschlag und Antragsfristen.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026; § 343 gilt seit 21.8.2018
unverändert.

Beantwortet werden zwei Fragen: Wurde der Zuschlag erst nach Ablauf der Stillhaltefrist erteilt?
Ist ein Antrag rechtzeitig? Wann eine Entscheidung zuging, wann sie bekannt sein konnte und wann
der Antrag einlangte, sind Angaben des Falls.

Zwei Regeln bestimmen, an welchen Tagen eine Frist nicht enden kann (`Calendar.lean`). Für
Anträge gelten die §§ 32 und 33 AVG. Für die Stillhaltefrist führt § 67 zur Verordnung 1182/71;
das Bundesverwaltungsgericht hat sie auch schon nach dem AVG berechnet (Review-Bogen L40).
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Deadlines

inductive Question where
  /-- Wurde der Zuschlag nach Ablauf der Stillhaltefrist erteilt? -/
  | award
  /-- Nachprüfungsantrag gegen eine übermittelte, bereitgestellte oder bekanntgemachte Entscheidung. -/
  | review
  /-- Nachprüfungsantrag bei einer Direktvergabe. -/
  | directAward
  /-- Nachprüfungsantrag gegen die Ausschreibung. -/
  | tender
  /-- Feststellungsantrag nach dem Zuschlag oder Widerruf. -/
  | declaration
  deriving DecidableEq, Repr

/-- Gründe, aus denen keine Stillhaltefrist läuft.

    Wortlaut [bvergg2018.143.1.notice]: „Der öffentliche Auftraggeber hat den im Vergabeverfahren
      verbliebenen Bietern mitzuteilen, welchem Bieter der Zuschlag erteilt werden soll.“
    Wortlaut [bvergg2018.143.2.z1.single-bidder]: „der Zuschlag dem einzigen bzw. dem einzigen im
      Vergabeverfahren verbliebenen Bieter erteilt werden soll“
    Wortlaut [bvergg2018.143.2.z2.negotiated]: „ein Verhandlungsverfahren gemäß den §§ 35 Abs. 1
      Z 4, 36 Abs. 1 Z 4, 7 oder 8, 37 Abs. 1 Z 4 oder 5 oder 44 Abs. 2 Z 2 durchgeführt wurde“
    Wortlaut [bvergg2018.144.1.no-standstill]: „Keine Stillhaltefrist besteht, wenn eine Leistung
      aufgrund einer Rahmenvereinbarung oder eines dynamischen Beschaffungssystems vergeben werden
      soll.“
    Wortlaut [bvergg2018alt.143.2.z3.call-off]: „eine Leistung aufgrund einer Rahmenvereinbarung
      oder eines dynamischen Beschaffungssystems vergeben werden soll“ -/
inductive Exemption where
  | none
  | singleBidder
  | negotiated
  /-- Abruf aus einer Rahmenvereinbarung oder einem dynamischen Beschaffungssystem. -/
  | callOff
  deriving DecidableEq, Repr

/-- Wie „bis spätestens 7 Tage vor Ablauf“ zu zählen ist (Review-Bogen L41). -/
inductive Backward where
  /-- Bloßer Endzeitpunkt: der siebte Tag vor dem Ablauftag (Erläuterungen, 69 BlgNR XXVI. GP). -/
  | endpoint
  /-- Verfahrensrechtliche Frist: sieben volle Tage müssen dazwischen liegen (VwSlg. 17.299 A/2007). -/
  | fullDays
  /-- Wie zuvor; ein geschlossener Tag verschiebt das Ende auf den nächsten offenen. -/
  | fullDaysShifted
  deriving DecidableEq, Repr

structure Reading where
  /-- Die Stillhaltefrist endet wie die Antragsfrist nach § 33 Abs. 2 AVG. -/
  standstillAvg : Bool
  backward : Backward
  deriving DecidableEq, Repr

def readings : List Reading :=
  [false, true].flatMap fun standstillAvg => [Backward.endpoint, .fullDays, .fullDaysShifted].map fun backward =>
    { standstillAvg, backward }

theorem readings_complete (r : Reading) : r ∈ readings := by
  rcases r with ⟨_ | _, _ | _ | _⟩ <;> decide

/-- Fristlänge nach dem Übermittlungsweg.

    Wortlaut [bvergg2018.144.1.length]: „Sie beträgt bei einer Übermittlung bzw. Bereitstellung
      auf elektronischem Weg 10 Tage, bei einer Übermittlung über den Postweg oder einen anderen
      geeigneten Weg 15 Tage.“
    Wortlaut [bvergg2018.343.1.period]: „Anträge auf Nachprüfung einer gesondert anfechtbaren
      Entscheidung sind bei einer Übermittlung bzw. Bereitstellung der Entscheidung auf
      elektronischem Weg sowie bei einer Bekanntmachung der Entscheidung binnen 10 Tagen
      einzubringen, bei einer Übermittlung über den Postweg oder einen anderen geeigneten Weg
      binnen 15 Tagen.“ -/
def days (electronic : Bool) : Nat := if electronic then 10 else 15

/-- Letzter Tag der Stillhaltefrist.

    Wortlaut [bvergg2018.67.regulation-1182-71]: „findet auf Fristen die Verordnung (EWG, EURATOM)
      Nr. 1182/71 zur Festlegung der Regeln für die Fristen, Daten und Termine, ABl. Nr. L 124 vom
      08.06.1971 S. 1, Anwendung“
    Wortlaut [bvergg2018.144.1.start]: „Die Stillhaltefrist beginnt mit der Übermittlung bzw.
      Bereitstellung der Mitteilung der Zuschlagsentscheidung.“ -/
def standstillEnd (r : Reading) (electronic : Bool) (notice : Date) : Date :=
  Date.nextOpen (if r.standstillAvg then Date.closedAvg else Date.closedEu) (notice.addDays (days electronic))

/-- Letzter Tag für den Nachprüfungsantrag.

    Wortlaut [bvergg2018.333.avg]: „sind die Bestimmungen des AVG mit Ausnahme der §§ 1 bis 5 sowie
      des IV. Teiles in den Verfahren vor dem Bundesverwaltungsgericht nach diesem Bundesgesetz
      sinngemäß anzuwenden“
    Wortlaut [bvergg2018.343.1.start]: „Die Frist beginnt mit der Übermittlung bzw. Bereitstellung
      der Entscheidung bzw. der erstmaligen Verfügbarkeit der Bekanntmachung.“
    Wortlaut [bvergg2018.343.2.direct-award]: „Bei der Durchführung einer Direktvergabe beträgt die
      Frist 10 Tage ab dem Zeitpunkt, in dem der Antragsteller von der gesondert anfechtbaren
      Entscheidung Kenntnis erlangt hat oder erlangen hätte können.“ -/
def reviewEnd (electronic : Bool) (event : Date) : Date :=
  Date.nextOpen Date.closedAvg (event.addDays (days electronic))

/-- Letzter Tag nach § 343 Abs. 3, vom Ende der Angebots- oder Teilnahmefrist zurückgerechnet. -/
def backwardEnd (b : Backward) (n : Nat) (deadline : Date) : Date :=
  match b with
  | .endpoint => deadline.subDays n
  | .fullDays => deadline.subDays (n + 1)
  | .fullDaysShifted => Date.nextOpen Date.closedAvg (deadline.subDays (n + 1))

/-- Letzter Tag für den Antrag gegen die Ausschreibung.

    Wortlaut [bvergg2018.343.3.extension]: „können über den in Abs. 1 genannten Zeitraum hinaus bis
      spätestens 7 Tage vor Ablauf der Angebotsfrist, der Frist zur Vorlage der Wettbewerbsarbeiten
      oder der Teilnahmeantragsfrist eingebracht werden, sofern diese Frist mehr als 17 Tage
      beträgt“
    Wortlaut [bvergg2018.343.3.not-electronic]: „tritt die Verlängerung der Nachprüfungsfrist erst
      ein, wenn die Angebotsfrist, die Frist zur Vorlage der Wettbewerbsarbeiten oder die
      Teilnahmeantragsfrist mehr als 22 Tage beträgt“ -/
def tenderEnd (b : Backward) (electronic : Bool) (published deadline : Date) : Date :=
  let first := reviewEnd electronic published
  let extended := backwardEnd b 7 deadline
  if published.serial + (if electronic then 17 else 22) < deadline.serial && first.le extended then extended else first

/-- Letzter Tag für den Feststellungsantrag.

    Wortlaut [bvergg2018.354.2.six-months]: „Anträge gemäß § 353 Abs. 1 sind binnen sechs Monaten ab
      dem Zeitpunkt einzubringen, in dem der Antragsteller vom Zuschlag bzw. vom Widerruf Kenntnis
      erlangt hat oder Kenntnis erlangen hätte können.“ -/
def declarationEnd (known : Date) : Date := Date.nextOpen Date.closedAvg (known.plusMonths 6)

/-- Geklärter Sachverhalt. -/
structure Facts where
  question : Question
  exemption : Exemption
  /-- Die Zuschlagsentscheidung wurde mitgeteilt. -/
  noticed : Bool
  electronic : Bool
  /-- Mitteilung, Entscheidung, Bekanntmachung oder Tag der möglichen Kenntnis. -/
  event : Date
  /-- Ende der Angebots- oder Teilnahmefrist. -/
  deadline : Date
  /-- Tag des Zuschlags oder des Einlangens des Antrags. -/
  act : Date
  deriving DecidableEq, Repr

def lastDay (f : Facts) (r : Reading) : Date :=
  match f.question with
  | .award => standstillEnd r f.electronic f.event
  | .review => reviewEnd f.electronic f.event
  | .directAward => reviewEnd true f.event
  | .tender => tenderEnd r.backward f.electronic f.event f.deadline
  | .declaration => declarationEnd f.event

/-- Läuft überhaupt eine Frist? Ohne Mitteilung beginnt keine Stillhaltefrist; eine pflichtwidrig
    unterlassene Mitteilung macht den Vertrag nicht von selbst nichtig (VwGH 3.7.2025,
    Ro 2023/04/0039). -/
def runs (f : Facts) : Bool := f.question != .award || (f.exemption == .none && f.noticed)

/-- Beim Zuschlag: nicht wegen der Stillhaltefrist nichtig. Bei Anträgen: rechtzeitig.

    Wortlaut [bvergg2018.144.1.void]: „Der öffentliche Auftraggeber darf den Zuschlag bei sonstiger
      absoluter Nichtigkeit nicht vor Ablauf der Stillhaltefrist erteilen.“
    Wortlaut [bvergg2018.344.2.z2.late]: „er nicht innerhalb der in § 343 genannten Fristen gestellt
      wird“ -/
def answer (f : Facts) (r : Reading) : Bool :=
  match f.question with
  | .award => !runs f || !f.act.le (lastDay f r)
  | _ => f.act.le (lastDay f r)

/-- Bei derselben Mitteilung endet die Stillhaltefrist in keiner Lesart nach der Antragsfrist. -/
theorem standstill_never_after_review (r : Reading) (electronic : Bool) {notice : Date}
    (h : notice.calendar = true) : (standstillEnd r electronic notice).le (reviewEnd electronic notice) = true := by
  have c := Date.addDays_calendar h (days electronic)
  unfold standstillEnd reviewEnd
  cases r.standstillAvg
  · exact Date.shift_mono Date.closedAvg_of_closedEu 7 c
  · exact Date.le_refl _

/-- Ist der letzte gezählte Tag ein gewöhnlicher Arbeitstag, enden beide Fristen am selben Tag. -/
theorem same_end_on_open_day (r : Reading) (electronic : Bool) (notice : Date)
    (openDay : (notice.addDays (days electronic)).closedAvg = false) :
    standstillEnd r electronic notice = reviewEnd electronic notice := by
  have eu : (notice.addDays (days electronic)).closedEu = false := by
    cases k : (notice.addDays (days electronic)).closedEu with
    | false => rfl
    | true => rw [Date.closedAvg_of_closedEu _ k] at openDay; cases openDay
  unfold standstillEnd reviewEnd
  rw [Date.nextOpen_of_open openDay]
  cases r.standstillAvg
  · exact Date.nextOpen_of_open eu
  · exact Date.nextOpen_of_open openDay

/-- Nach dem AVG gerechnet enden beide Fristen immer gemeinsam. -/
theorem avg_same_end (r : Reading) (avg : r.standstillAvg = true) (electronic : Bool) (notice : Date) :
    standstillEnd r electronic notice = reviewEnd electronic notice := by
  simp [standstillEnd, reviewEnd, avg]

set_option maxRecDepth 8000 in
/-- Nach der Verordnung gerechnet kann der Zuschlag wirksam sein, während ein Antrag noch
    rechtzeitig wäre: Mitteilung am 14.12.2026, Ende der Stillhaltefrist am 24.12., Ende der
    Antragsfrist am 28.12. -/
theorem award_while_review_open :
    standstillEnd ⟨false, .endpoint⟩ true ⟨2026, 12, 14⟩ = ⟨2026, 12, 24⟩ ∧
    reviewEnd true ⟨2026, 12, 14⟩ = ⟨2026, 12, 28⟩ := by decide

/-- Der Tag der Mitteilung zählt nicht mit; vor dem zehnten Folgetag endet keine Frist. -/
theorem event_day_not_counted (electronic : Bool) {event : Date} (h : event.calendar = true) :
    (event.addDays (days electronic)).serial = event.serial + days electronic ∧
    (event.addDays (days electronic)).le (reviewEnd electronic event) = true :=
  ⟨Date.serial_addDays h _, Date.le_shift _ 7 (Date.addDays_calendar h _)⟩

/-- Am letzten Tag der Stillhaltefrist ist der Zuschlag noch nichtig, der Antrag noch rechtzeitig. -/
theorem last_day_counts (f : Facts) (r : Reading) (running : runs f = true) (last : f.act = lastDay f r) :
    answer f r = (f.question != .award) := by
  unfold answer
  cases q : f.question <;> simp [last, running, Date.le_refl]

/-- Bei Abrufen, einem einzigen Bieter und den genannten Verhandlungsverfahren läuft keine
    Stillhaltefrist, gleich wann der Zuschlag erteilt wird. -/
theorem exempt_never_void (f : Facts) (r : Reading) (award : f.question = .award)
    (exempt : f.exemption ≠ .none) : answer f r = true := by
  have : runs f = false := by simp [runs, award, exempt]
  simp [answer, award, this]

/-- § 343 Abs. 3 verlängert nur; früher als nach Abs. 1 endet die Frist nie. -/
theorem extension_never_shortens (b : Backward) (electronic : Bool) (published deadline : Date) :
    (reviewEnd electronic published).le (tenderEnd b electronic published deadline) = true := by
  unfold tenderEnd
  generalize reviewEnd electronic published = first
  generalize backwardEnd b 7 deadline = extended
  dsimp only
  split <;> split <;> simp_all [Date.le_refl]

/-- Die beiden Zählweisen liegen genau einen Tag auseinander. -/
theorem full_days_one_earlier {deadline : Date} (h : deadline.calendar = true) (n : Nat) (hy : n + 1 < deadline.year) :
    (backwardEnd .fullDays n deadline).serial + 1 = (backwardEnd .endpoint n deadline).serial := by
  have a := (Date.subDays_facts h n (by omega)).2.2
  have b := (Date.subDays_facts h (n + 1) hy).2.2
  simp only [backwardEnd]
  omega

/-- Bei einer Frist von genau 17 Tagen fällt der siebte Tag vor dem Ablauf auf den zehnten Tag nach
    der Bekanntmachung. Als Endzeitpunkt gelesen, bringt Abs. 3 also gerade ab „mehr als 17 Tagen“
    etwas; bei vollen Tagen erst ab 19. Das spricht für die Lesart der Erläuterungen. -/
theorem seventeen_days {published deadline : Date} (hp : published.calendar = true) (hd : deadline.calendar = true)
    (hy : 8 < deadline.year) (length : deadline.serial = published.serial + 17) :
    (backwardEnd .endpoint 7 deadline).serial = (published.addDays 10).serial := by
  have a := (Date.subDays_facts hd 7 (by omega)).2.2
  have b := Date.serial_addDays hp 10
  simp only [backwardEnd]
  omega

set_option maxRecDepth 8000 in
/-- VwSlg. 17.299 A/2007 zur dreitägigen Frist des BVergG 2006: Angebotsfrist bis 19.5.2006,
    letzter Tag für den Antrag 15.5.2006. -/
theorem vwgh_2007_example : backwardEnd .fullDays 3 ⟨2006, 5, 19⟩ = ⟨2006, 5, 15⟩ := by decide

/-- Was ein Gericht im selben Fall festgestellt hat. -/
structure Decided where
  /-- Letzter Tag der Frist, wenn die Entscheidung ihn nennt. -/
  lastDay : Option Date
  answer : Bool
  source : String
  deriving DecidableEq, Repr

/-- Ein Fall mit Beleglage. -/
structure DeadlineCase where
  id : String
  description : String
  question : Question
  exemption : Exemption := .none
  noticed : Bool := true
  /-- Elektronisch übermittelt, bereitgestellt oder bekanntgemacht. -/
  electronic : Evidence := .yes
  event : Date
  /-- Nur beim Antrag gegen die Ausschreibung. -/
  deadline : Option Date := none
  act : Date
  decided : Option Decided := none
  deriving DecidableEq, Repr

/-- Inkrafttreten des BVergG 2018. -/
def coveredFrom : Date := ⟨2018, 8, 21⟩

def DeadlineCase.defects (c : DeadlineCase) : List String :=
  (if !([c.event, c.act] ++ c.deadline.toList).all Date.calendar then ["ein Tag ist kein Kalendertag"] else []) ++
  (if !coveredFrom.le c.event then ["Vorgänge vor dem 21.8.2018 sind nicht codiert"] else []) ++
  (if !c.event.le c.act then ["Zuschlag oder Antrag liegt vor dem Beginn der Frist"] else []) ++
  (if c.question == .tender && c.deadline.isNone then ["Ende der Angebots- oder Teilnahmefrist fehlt"] else []) ++
  (if c.deadline.any fun day => !c.event.le day then ["Angebotsfrist endet vor der Bekanntmachung"] else [])

def DeadlineCase.usable (c : DeadlineCase) : Bool := c.defects.isEmpty

/-- Alle Sachverhalte, die mit der Beleglage vereinbar sind. -/
def completions (c : DeadlineCase) : List Facts :=
  c.electronic.options.map fun electronic =>
    { question := c.question, exemption := c.exemption, noticed := c.noticed, electronic, event := c.event,
      deadline := c.deadline.getD c.event, act := c.act }

def situations (c : DeadlineCase) : List (Facts × Reading) :=
  (completions c).flatMap fun f => readings.map fun r => (f, r)

def results (c : DeadlineCase) (keep : Reading → Bool) : List Bool :=
  (completions c).flatMap fun f => (readings.filter keep).map (answer f)

/-- Mögliche letzte Tage der Frist, ohne Wiederholung. -/
def lastDays (c : DeadlineCase) : List Date :=
  ((situations c).filter fun s => runs s.1).map (fun s => lastDay s.1 s.2) |>.eraseDups

/-- Offene Rechts- und Tatfragen, von denen das Ergebnis abhängt. -/
def openPoints (c : DeadlineCase) : List String :=
  (if results c (!·.standstillAvg) != results c (·.standstillAvg) then
    ["ob die Stillhaltefrist nach der Verordnung 1182/71 oder nach dem AVG endet"] else []) ++
  (if results c (·.backward == .endpoint) != results c (·.backward == .fullDays) then
    ["ob zwischen Antrag und Ablauf der Angebotsfrist sieben volle Tage liegen müssen"] else []) ++
  (if results c (·.backward == .fullDays) != results c (·.backward == .fullDaysShifted) then
    ["ob sich ein zurückgerechnetes Fristende am Wochenende verschiebt"] else []) ++
  (if !c.electronic.settled &&
      results { c with electronic := .yes } (fun _ => true) != results { c with electronic := .no } (fun _ => true) then
    ["ob elektronisch übermittelt wurde"] else [])

def assess (c : DeadlineCase) : Finding Bool :=
  if c.usable = false then .open (String.intercalate "; " c.defects)
  else match situations c with
    | [] => .open "kein Sachverhalt"
    | first :: rest =>
      if rest.all fun s => answer s.1 s.2 == answer first.1 first.2 then .certain (answer first.1 first.2)
      else .open (String.intercalate "; " (openPoints c))

theorem mem_situations {c : DeadlineCase} {f : Facts} (mem : f ∈ completions c) (r : Reading) :
    (f, r) ∈ situations c :=
  List.mem_flatMap.mpr ⟨f, mem, List.mem_map.mpr ⟨r, readings_complete r, rfl⟩⟩

/-- Ein sicheres Ergebnis gilt für jeden vereinbaren Sachverhalt und jede Lesart. -/
theorem assess_sound (c : DeadlineCase) {b : Bool} (finding : assess c = .certain b) (f : Facts)
    (mem : f ∈ completions c) (r : Reading) : answer f r = b := by
  have hs := mem_situations mem r
  simp only [assess] at finding
  split at finding
  · simp at finding
  split at finding
  · simp at finding
  rename_i first rest eq
  split at finding
  · rename_i all
    cases finding
    rw [eq] at hs
    rcases List.mem_cons.mp hs with h | h
    · rw [← h]
    · exact eq_of_beq ((List.all_eq_true.mp all) _ h)
  · simp at finding

theorem assess_usable (c : DeadlineCase) {b : Bool} (finding : assess c = .certain b) : c.usable = true := by
  cases h : c.usable with
  | true => rfl
  | false => simp [assess, h] at finding

/-- „Offen“ ist bei einem auswertbaren Fall nie zu vorsichtig: Es gibt zwei vereinbare
    Sachverhalte oder Lesarten mit verschiedenem Ergebnis. -/
theorem assess_open_witness (c : DeadlineCase) (usable : c.usable = true) {reason : String}
    (finding : assess c = .open reason) (some : situations c ≠ []) :
    ∃ s ∈ situations c, ∃ t ∈ situations c, answer s.1 s.2 ≠ answer t.1 t.2 := by
  simp only [assess, usable] at finding
  split at finding
  · simp at *
  split at finding
  · contradiction
  rename_i first rest eq
  split at finding
  · simp at finding
  rename_i notAll
  simp only [List.all_eq_true, Classical.not_forall] at notAll
  obtain ⟨s, hs, ne⟩ := notAll
  refine ⟨s, eq ▸ List.mem_cons_of_mem _ hs, first, eq ▸ List.mem_cons_self, fun h => ne ?_⟩
  rw [h]
  exact beq_self_eq_true _

/-- Fälle `F-G-…` stammen aus Entscheidungen; die übrigen sind erfunden. -/
def deadlineCases : List DeadlineCase :=
  [ { id := "F-G-Sonntag", question := .review, event := ⟨2021, 1, 14⟩, act := ⟨2021, 1, 21⟩,
      decided := some ⟨some ⟨2021, 1, 25⟩, true, "BVwG 29.1.2021, W273 2238848-1"⟩,
      description := "Zuschlagsentscheidung am Donnerstag, 14.1.2021, elektronisch mitgeteilt; der zehnte Tag ist ein Sonntag." },
    { id := "F-G-August", question := .review, event := ⟨2020, 8, 13⟩, act := ⟨2020, 8, 24⟩,
      decided := some ⟨some ⟨2020, 8, 24⟩, true, "BVwG 3.9.2020, W120 2234339-1"⟩,
      description := "Zuschlagsentscheidung vom 13.8.2020; Antrag am Montag nach dem zehnten Tag, nach Ende der Amtsstunden." },
    { id := "F-G-Ostermontag", question := .review, event := ⟨2022, 4, 8⟩, act := ⟨2022, 4, 19⟩,
      decided := some ⟨some ⟨2022, 4, 19⟩, true, "BVwG 28.4.2022, W187 2254118-1 (zur gleich lautenden Frist des § 87 BVergGKonz 2018)"⟩,
      description := "Zuschlagsentscheidung vom 8.4.2022; der zehnte Tag ist der Ostermontag." },
    { id := "F-G-zehnter-Tag", question := .review, event := ⟨2024, 11, 15⟩, act := ⟨2024, 11, 25⟩,
      decided := some ⟨none, true, "BVwG 7.1.2025, W606 2303254-2"⟩,
      description := "Zuschlagsentscheidung vom 15.11.2024, Antrag am zehnten Tag danach." },
    { id := "F-G-Präsentation", question := .review, event := ⟨2024, 9, 2⟩, act := ⟨2024, 11, 25⟩,
      decided := some ⟨none, false, "BVwG 7.1.2025, W606 2303254-2"⟩,
      description := "Einladung zur Präsentation vom 2.9.2024, erst mit der Zuschlagsentscheidung im November angefochten." },
    { id := "F-G-Samstag-Feiertag", question := .review, event := ⟨2024, 11, 27⟩, act := ⟨2024, 12, 9⟩,
      decided := some ⟨some ⟨2024, 12, 9⟩, true, "BVwG 19.12.2024, W131 2304008-1"⟩,
      description := "Ausscheidensentscheidung vom 27.11.2024; der zehnte Tag ist ein Samstag, danach folgt der 8. Dezember. Der Auftraggeber hielt den Antrag für verspätet." },
    { id := "F-G-verspätet", question := .review, event := ⟨2025, 8, 12⟩, act := ⟨2025, 8, 25⟩,
      decided := some ⟨some ⟨2025, 8, 22⟩, false, "BVwG 31.10.2025, W139 2318108-2"⟩,
      description := "Zuschlagsentscheidung vom 12.8.2025, Antrag am 25.8.; der Auftraggeber hatte das Ende der Stillhaltefrist irrtümlich mit 25.8. angegeben." },
    { id := "F-Z-gewöhnlich", question := .award, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 13⟩,
      description := "Zuschlagsentscheidung am Montag, 2.11.2026, elektronisch mitgeteilt; Zuschlag am elften Tag danach." },
    { id := "F-Z-letzter-Tag", question := .award, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 12⟩,
      description := "Wie zuvor, Zuschlag am zehnten Tag, dem letzten der Stillhaltefrist." },
    { id := "F-Z-Post", question := .award, electronic := .no, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 13⟩,
      description := "Wie der erste Zuschlagsfall, die Mitteilung ging nur per Post hinaus." },
    { id := "F-Z-Weg?", question := .award, electronic := .unknown, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 13⟩,
      description := "Wie zuvor, der Übermittlungsweg ist nicht dokumentiert." },
    { id := "F-Z-Weihnachten", question := .award, event := ⟨2026, 12, 14⟩, act := ⟨2026, 12, 28⟩,
      description := "Mitteilung am 14.12.2026; der zehnte Tag ist der 24. Dezember. Zuschlag am 28.12." },
    { id := "F-Z-Karfreitag", question := .award, event := ⟨2027, 3, 16⟩, act := ⟨2027, 3, 30⟩,
      description := "Mitteilung am 16.3.2027; der zehnte Tag ist der Karfreitag. Zuschlag am Dienstag nach Ostern." },
    { id := "F-Z-Karfreitag-später", question := .award, event := ⟨2027, 3, 16⟩, act := ⟨2027, 3, 31⟩,
      description := "Wie zuvor, Zuschlag einen Tag später." },
    { id := "F-Z-Abruf", question := .award, exemption := .callOff, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 3⟩,
      description := "Abruf aus einer Rahmenvereinbarung, beauftragt am Tag nach der Mitteilung." },
    { id := "F-Z-einziger-Bieter", question := .award, exemption := .singleBidder, noticed := false,
      event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 2⟩,
      description := "Nur ein Bieter ist verblieben; er erhält den Zuschlag ohne vorherige Mitteilung." },
    { id := "F-Z-ohne-Mitteilung", question := .award, noticed := false, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 2⟩,
      description := "Mehrere Bieter, der Zuschlag wird ohne die vorgeschriebene Mitteilung erteilt." },
    { id := "F-N-Weihnachten", question := .review, event := ⟨2026, 12, 14⟩, act := ⟨2026, 12, 28⟩,
      description := "Mitteilung am 14.12.2026, Nachprüfungsantrag am 28.12." },
    { id := "F-N-Post", question := .review, electronic := .no, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 17⟩,
      description := "Entscheidung am 2.11.2026 per Post abgesendet, Antrag am 15. Tag." },
    { id := "F-D-Kenntnis", question := .directAward, event := ⟨2026, 11, 2⟩, act := ⟨2026, 11, 13⟩,
      description := "Direktvergabe; der Antragsteller konnte ab 2.11.2026 davon wissen und beantragt die Nachprüfung am elften Tag." },
    { id := "F-A-früh", question := .tender, event := ⟨2026, 10, 1⟩, deadline := some ⟨2026, 11, 13⟩, act := ⟨2026, 11, 4⟩,
      description := "Ausschreibung vom 1.10.2026, Angebotsfrist bis Freitag, 13.11.; Antrag am neunten Tag davor." },
    { id := "F-A-siebter-Tag", question := .tender, event := ⟨2026, 10, 1⟩, deadline := some ⟨2026, 11, 13⟩, act := ⟨2026, 11, 6⟩,
      description := "Wie zuvor, Antrag am siebten Tag vor dem Ende der Angebotsfrist." },
    { id := "F-A-Sonntag", question := .tender, event := ⟨2026, 10, 1⟩, deadline := some ⟨2026, 11, 16⟩, act := ⟨2026, 11, 9⟩,
      description := "Angebotsfrist bis Montag, 16.11.; Antrag am Montag davor. Der achte Tag vor dem Ende ist ein Sonntag." },
    { id := "F-A-spät", question := .tender, event := ⟨2026, 10, 1⟩, deadline := some ⟨2026, 11, 13⟩, act := ⟨2026, 11, 9⟩,
      description := "Angebotsfrist bis 13.11.2026, Antrag am vierten Tag davor." },
    { id := "F-A-kurz", question := .tender, event := ⟨2026, 11, 2⟩, deadline := some ⟨2026, 11, 19⟩, act := ⟨2026, 11, 12⟩,
      description := "Angebotsfrist von genau 17 Tagen; Antrag am zehnten Tag nach der Bekanntmachung." },
    { id := "F-F-Monatsende", question := .declaration, event := ⟨2026, 3, 31⟩, act := ⟨2026, 9, 30⟩,
      description := "Vom Zuschlag ab 31.3.2026 zu wissen; Feststellungsantrag am 30.9.2026." },
    { id := "F-F-spät", question := .declaration, event := ⟨2026, 3, 31⟩, act := ⟨2026, 10, 1⟩,
      description := "Wie zuvor, Antrag einen Tag später." },
    { id := "F-Z-vorher", question := .award, event := ⟨2026, 11, 2⟩, act := ⟨2026, 10, 30⟩,
      description := "Der dokumentierte Zuschlag liegt vor der Mitteilung der Zuschlagsentscheidung." } ]

namespace Statement
  def regulation := "bvergg2018.67.regulation-1182-71"
  def notice := "bvergg2018.143.1.notice"
  def single := "bvergg2018.143.2.z1.single-bidder"
  def negotiated := "bvergg2018.143.2.z2.negotiated"
  def oldCallOff := "bvergg2018alt.143.2.z3.call-off"
  def void := "bvergg2018.144.1.void"
  def standstillStart := "bvergg2018.144.1.start"
  def standstillLength := "bvergg2018.144.1.length"
  def noStandstill := "bvergg2018.144.1.no-standstill"
  def avg := "bvergg2018.333.avg"
  def period := "bvergg2018.343.1.period"
  def periodStart := "bvergg2018.343.1.start"
  def direct := "bvergg2018.343.2.direct-award"
  def extension := "bvergg2018.343.3.extension"
  def notElectronic := "bvergg2018.343.3.not-electronic"
  def late := "bvergg2018.344.2.z2.late"
  def sixMonths := "bvergg2018.354.2.six-months"
end Statement

def allStatements : List String :=
  [Statement.regulation, Statement.notice, Statement.single, Statement.negotiated, Statement.oldCallOff,
   Statement.void, Statement.standstillStart, Statement.standstillLength, Statement.noStandstill, Statement.avg,
   Statement.period, Statement.periodStart, Statement.direct, Statement.extension, Statement.notElectronic,
   Statement.late, Statement.sixMonths]

def deadlineSources (question : Question) (exemption : Exemption) : List String :=
  match question, exemption with
  | .award, .none => [Statement.notice, Statement.void, Statement.standstillStart, Statement.standstillLength, Statement.regulation]
  | .award, .singleBidder => [Statement.single]
  | .award, .negotiated => [Statement.negotiated]
  | .award, .callOff => [Statement.noStandstill, Statement.oldCallOff]
  | .review, _ => [Statement.period, Statement.periodStart, Statement.late, Statement.avg]
  | .directAward, _ => [Statement.direct, Statement.late, Statement.avg]
  | .tender, _ => [Statement.period, Statement.periodStart, Statement.extension, Statement.notElectronic, Statement.late, Statement.avg]
  | .declaration, _ => [Statement.sixMonths, Statement.avg]

/-- Aus Gesetzestext, Entscheidungen und Lesarten abgeleitete Erwartungen. -/
def deadlineExpected : List (Finding Bool) :=
  [.certain true, .certain true, .certain true, .certain true, .certain false, .certain true, .certain false,
   .certain true, .certain false, .certain false, .open "", .open "", .open "", .certain true, .certain true,
   .certain true, .certain true, .certain true, .certain true, .certain false, .certain true, .open "", .open "",
   .certain false, .certain true, .certain true, .certain false, .open ""]

theorem deadline_cases_checked :
    (deadlineCases.map fun c => (assess c).replaceOpen) = deadlineExpected := by
  decide +kernel

/-- Stimmt das Modell in jeder Lesart mit dem überein, was das Gericht festgestellt hat? -/
def agrees (c : DeadlineCase) : Bool :=
  c.decided.all fun d => assess c == .certain d.answer && d.lastDay.all fun day => lastDays c == [day]

/-- Alle sieben Fälle aus Entscheidungen: gleiches Ergebnis und, wo genannt, gleicher letzter Tag. -/
theorem decided_cases_agree :
    deadlineCases.all agrees = true ∧ (deadlineCases.filter (·.decided.isSome)).length = 7 := by
  decide +kernel

theorem deadline_cases_ids_unique :
    (deadlineCases.map (·.id)).eraseDups = deadlineCases.map (·.id) := by
  decide

end Deadlines

end BVergG2018
end AustrianLegalLean
