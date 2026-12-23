import AustrianLegalLean.Core

/-!
§ 80 BVergG 2018 – andere Nachweiswege: Eigenerklärung, Datenbank, früheres Verfahren.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026. Die Wege sind keine eigene
Anforderung; geprüft wird je Nachweis, ob einer von ihnen genügt (Review-Bogen L38). Für vor dem
1.3.2026 eingeleitete Verfahren lautet Abs. 2 anders; diese Fassung ist nicht codiert.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Suitability

structure Declaration where
  /-- Einheitliche Europäische Eigenerklärung statt der einfachen. -/
  european : Bool := false
  aboveThreshold : Bool
  /-- Die Ausschreibung lässt die einfache Eigenerklärung zu. -/
  admitted : Evidence := .no
  /-- Sie betrifft dieses Verfahren und seine Kriterien und sagt zu, die Nachweise unverzüglich
      beizubringen. -/
  specific : Evidence := .yes
  /-- Es geht um den Nachweis der Befugnis. -/
  forLicence : Bool := false
  licencesNamed : Bool := true
  deriving DecidableEq, Repr

/-- Fehlen die Befugnisse, genügt die einfache Eigenerklärung für die Befugnis nicht. Ob sie dann
    auch für die übrigen Nachweise ausfällt, sagt das Gesetz nicht; beide Lesarten sind codiert.

    Wortlaut [bvergg2018.80.2.european]: „Der Bewerber oder Bieter kann seine Eignung sowie
      gegebenenfalls die Erfüllung der Auswahlkriterien auch durch die Vorlage einer Einheitlichen
      Europäischen Eigenerklärung“
    Wortlaut [bvergg2018.80.2.below]: „Im Unterschwellenbereich ist der Bewerber oder Bieter
      jedenfalls auch zur Vorlage einer Erklärung darüber, dass er die vom öffentlichen
      Auftraggeber verlangten Eignungskriterien erfüllt und die festgelegten Nachweise auf
      Aufforderung unverzüglich beibringen kann (Eigenerklärung), berechtigt“
    Wortlaut [bvergg2018.80.2.above]: „im Oberschwellenbereich bedarf es dazu einer Festlegung des
      öffentlichen Auftraggebers“
    Wortlaut [bvergg2018.80.2.licences]: „In einer solchen Eigenerklärung sind die Befugnisse
      anzugeben, über die der Unternehmer konkret verfügt.“ -/
def Declaration.answers (d : Declaration) : List Bool :=
  let allowed := if d.european || !d.aboveThreshold then [true] else d.admitted.options
  let licences := if d.european || d.licencesNamed then [true] else if d.forLicence then [false] else [false, true]
  allowed.flatMap fun a => d.specific.options.flatMap fun s => licences.map fun l => a && s && l

structure RegisterEntry where
  /-- Der Auftraggeber kann direkt und kostenlos zugreifen. -/
  reachable : Evidence := .yes
  /-- Der Nachweis liegt dort mit verlangtem Inhalt und Alter. -/
  stored : Evidence := .yes
  personal : Bool := false
  consent : Evidence := .yes
  /-- Der Eintrag ist eindeutig zuzuordnen, durch Firmencode oder auf andere Weise. -/
  found : Evidence := .yes
  /-- Der Bieter führt den Nachweis über den Eintrag; der Firmencode allein in einer
      Eigenerklärung heißt das nicht (BVwG 12.10.2018, W139 2200549-1). -/
  referred : Bool := true
  deriving DecidableEq, Repr

def RegisterEntry.answers (r : RegisterEntry) : List Bool :=
  r.reachable.options.flatMap fun a => r.stored.options.flatMap fun s => r.found.options.flatMap fun f =>
    (if r.personal then r.consent.options else [true]).map fun c => a && s && f && c

structure EarlierProof where
  /-- Das jetzige und das frühere Verfahren liegen im Oberschwellenbereich. -/
  aboveNow : Bool := true
  aboveThen : Bool := true
  sameAuthority : Evidence := .yes
  /-- Inhalt und Alter entsprechen der jetzigen Ausschreibung. -/
  fitting : Evidence := .yes
  /-- Der Bieter nennt das frühere Verfahren und den Nachweis. -/
  named : Bool := true
  deriving DecidableEq, Repr

/-- Dass der Bieter das frühere Verfahren nennen muss, steht nur in den Erläuterungen. Fehlt die
    Angabe, bleibt das Ergebnis deshalb offen.

    Wortlaut [bvergg2018.80.6.earlier]: „Ein Unternehmer muss im Oberschwellenbereich jene Nachweise
      nicht vorlegen, die dem öffentlichen Auftraggeber bereits in einem früheren Vergabeverfahren
      im Oberschwellenbereich vorgelegt wurden und geeignet sind, die Eignung nachzuweisen.“ -/
def EarlierProof.answers (e : EarlierProof) : List Bool :=
  (if e.named then [] else [false]) ++
    e.sameAuthority.options.flatMap fun s => e.fitting.options.map fun f => e.aboveNow && e.aboveThen && s && f

inductive Route where
  /-- Nachweis vorgelegt; `fitting`: Er entspricht der Ausschreibung. -/
  | document (fitting : Evidence)
  | declaration (d : Declaration)
  | register (r : RegisterEntry)
  | earlier (e : EarlierProof)
  deriving DecidableEq, Repr

/-- Die Eigenerklärung verschiebt den Nachweis nur, alle anderen Wege führen ihn schon
    (VwGH 12.9.2016, Ra 2015/04/0081, zum BVergG 2006). -/
def Route.proves : Route → Bool
  | .declaration _ => false
  | .register r => r.referred
  | .document _ | .earlier _ => true

def Route.declares : Route → Bool
  | .declaration _ => true
  | _ => false

def Route.answers : Route → List Bool
  | .document fitting => fitting.options
  | .declaration d => d.answers
  | .register r => r.answers
  | .earlier e => e.answers

/-- Ein einzelner verlangter Nachweis eines Unternehmens und die Wege, die der Bieter nutzt. -/
structure ProofFile where
  routes : List Route
  /-- Für dasselbe Unternehmen hat der Bieter andere Nachweise schon vorgelegt. -/
  othersSubmitted : Bool := false
  /-- Der Auftraggeber hat diesen Nachweis schon verlangt und nicht oder unvollständig bekommen. -/
  asked : Bool := false
  /-- Oberschwellenbereich, vor dem Zuschlag an diesen Bieter. -/
  beforeAward : Bool := false
  deriving DecidableEq, Repr

/-- Neben einer Nachweisführung zählt die Eigenerklärung für diesen Nachweis nicht mehr, ebenso
    vor dem Zuschlag im Oberschwellenbereich.

    Wortlaut [bvergg2018.80.3.evidence-before-award]: „hat der öffentliche Auftraggeber vor
      Zuschlagserteilung die Vorlage der festgelegten Nachweise vom Zuschlagsempfänger bzw. von
      der bzw. den Parteien der Rahmenvereinbarung jedenfalls zu verlangen“ -/
def ProofFile.counted (p : ProofFile) : List Route :=
  if p.routes.any (·.proves) || p.asked || p.beforeAward then p.routes.filter (!·.declares) else p.routes

/-- Alle Verknüpfungen: Es genügt, wenn ein Weg trägt. -/
def anyOf : List (List Bool) → List Bool
  | [] => [false]
  | first :: rest => first.flatMap fun x => (anyOf rest).map fun y => x || y

/-- Genügt derzeit einer der gewählten Wege? Hat der Bieter für das Unternehmen andere Nachweise
    vorgelegt, ist offen, ob die Eigenerklärung für den fehlenden noch trägt
    (dagegen BVwG 25.9.2026, W139 2338627-2). -/
def routeAnswers (p : ProofFile) : List Bool :=
  (if p.othersSubmitted && p.counted.any (·.declares) then [false] else []) ++ anyOf (p.counted.map (·.answers))

/-- Ist die nächste Aufforderung schon die Mängelbehebung und damit die letzte? -/
def lastCallAnswers (p : ProofFile) : List Bool :=
  if p.routes.any (·.proves) || !p.routes.any (·.declares) || p.asked then [true]
  else if p.othersSubmitted then [false, true] else [false]

theorem anyOf_all_true : ∀ {lists : List (List Bool)} {l : List Bool}, l ∈ lists → (∀ x ∈ l, x = true) →
    ∀ x ∈ anyOf lists, x = true
  | first :: rest, l, mem, all, x, hx => by
    simp only [anyOf, List.mem_flatMap, List.mem_map] at hx
    obtain ⟨a, ha, b, hb, rfl⟩ := hx
    rcases List.mem_cons.mp mem with rfl | mem
    · simp [all a ha]
    · simp [anyOf_all_true mem all b hb]

/-- Die anderen Wege sind keine eigene Anforderung: Liegt der passende Nachweis vor, genügt das,
    gleich welche Wege der Bieter sonst nutzt oder nicht nutzt. -/
theorem fitting_document_suffices (p : ProofFile) (h : .document .yes ∈ p.routes) :
    ∀ x ∈ routeAnswers p, x = true := by
  have proves : p.routes.any (·.proves) = true := List.any_eq_true.mpr ⟨_, h, rfl⟩
  have counted : p.counted = p.routes.filter (!·.declares) := by simp [ProofFile.counted, proves]
  have none : p.counted.any (·.declares) = false := by
    rw [counted, List.any_eq_false]
    intro r hr
    simpa using (List.mem_filter.mp hr).2
  intro x hx
  simp only [routeAnswers, none, Bool.and_false, Bool.false_eq_true, if_false, List.nil_append] at hx
  refine anyOf_all_true (l := Route.answers (.document .yes)) ?_ (by simp [Route.answers, Evidence.options]) x hx
  rw [counted]
  exact List.mem_map.mpr ⟨_, List.mem_filter.mpr ⟨h, rfl⟩, rfl⟩

theorem nothing_never_suffices (p : ProofFile) (h : p.routes = []) : ∀ x ∈ routeAnswers p, x = false := by
  simp [routeAnswers, ProofFile.counted, h, anyOf]

/-- Vor dem Zuschlag im Oberschwellenbereich genügt eine Eigenerklärung allein nie. -/
theorem declaration_never_enough_before_award (p : ProofFile) (d : Declaration) (h : p.routes = [.declaration d])
    (award : p.beforeAward = true) : ∀ x ∈ routeAnswers p, x = false := by
  simp [routeAnswers, ProofFile.counted, h, award, anyOf, Route.declares]

/-- Eine Eigenerklärung neben dem vorgelegten Nachweis ändert nichts am Ergebnis. -/
theorem declaration_beside_document_irrelevant (fitting : Evidence) (d : Declaration) (o a w : Bool) :
    routeAnswers ⟨[.document fitting, .declaration d], o, a, w⟩ = routeAnswers ⟨[.document fitting], o, a, w⟩ := by
  simp [routeAnswers, ProofFile.counted, Route.proves, Route.declares]

theorem european_declaration_always_allowed (d : Declaration) (h : d.european = true) (s : d.specific = .yes) :
    d.answers = [true] := by
  simp [Declaration.answers, h, s, Evidence.options]

theorem simple_declaration_needs_admission (d : Declaration) (h : d.european = false) (above : d.aboveThreshold = true)
    (no : d.admitted = .no) : ∀ x ∈ d.answers, x = false := by
  intro x hx
  simp only [Declaration.answers, h, above, no, Evidence.options, Bool.not_true, Bool.or_self, Bool.false_eq_true, if_false,
    List.mem_flatMap, List.mem_map, List.mem_singleton] at hx
  obtain ⟨_, rfl, _, _, _, _, rfl⟩ := hx
  rfl

/-- Unterhalb des Schwellenwerts muss der Auftraggeber frühere Nachweise nie gelten lassen. -/
theorem earlier_proof_only_above (e : EarlierProof) (h : e.aboveNow = false) : ∀ x ∈ e.answers, x = false := by
  intro x hx
  simp only [EarlierProof.answers, h, Bool.false_and, List.mem_append, List.mem_flatMap, List.mem_map] at hx
  rcases hx with hx | ⟨_, _, _, _, rfl⟩
  · split at hx <;> simp_all
  · rfl

/-- Nach einer bloßen Eigenerklärung ist die erste Aufforderung keine Mängelbehebung. -/
theorem first_request_after_declaration (d : Declaration) (award : Bool) :
    lastCallAnswers { routes := [.declaration d], beforeAward := award } = [false] := by
  simp [lastCallAnswers, Route.proves, Route.declares]

/-- Wer den Nachweis schon führt, hat nur noch eine Aufforderung, auch mit Eigenerklärung. -/
theorem proof_leaves_one_call (p : ProofFile) (r : Route) (mem : r ∈ p.routes) (h : r.proves = true) :
    lastCallAnswers p = [true] := by
  have : p.routes.any (·.proves) = true := List.any_eq_true.mpr ⟨r, mem, h⟩
  simp [lastCallAnswers, this]

/-- Der Firmencode allein in der Eigenerklärung nimmt dem Bieter die erste Aufforderung nicht. -/
theorem bare_code_is_no_proof (d : Declaration) (r : RegisterEntry) :
    lastCallAnswers { routes := [.declaration d, .register { r with referred := false }] } = [false] := by
  simp [lastCallAnswers, Route.proves, Route.declares]

end Suitability

end BVergG2018
end AustrianLegalLean
