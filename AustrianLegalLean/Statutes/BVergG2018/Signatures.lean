import AustrianLegalLean.Statutes.BVergG2018.Certificates

/-!
§§ 46, 47, 48, 80, 126, 127, 141 und 165 BVergG 2018 – Signatur und Unterschrift.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026. § 48 Abs. 12 lautete bis
28.2.2026 gleich.

Beantwortet werden drei Fragen: Verlangt das Gesetz für eine Unterlage eine Signatur oder
Unterschrift? Ist sie eingehalten? Welche Folge hat ein Mangel? Ob eine Signatur technisch
gültig ist und wer unterschrieben hat, sind Angaben des Falls.

Ob eine Erklärung den Bieter bindet, richtet sich nach Zivilrecht und ist ebenfalls Angabe des
Falls. Dass es darauf und nicht auf die Eintragung im Firmenbuch ankommt, folgt aus VwGH
15.12.2006, 2005/04/0091, und 23.5.2007, 2005/04/0214 (Review-Bogen L22).
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Signatures

open Certificates (Procedure)

inductive Document where
  /-- Ausschreibungs- und Wettbewerbsunterlagen des Auftraggebers. -/
  | tenderDocuments
  | request
  | offer
  | contestEntry
  | orderConfirmation
  /-- Korrektur oder Ergänzung in einem Papierangebot. -/
  | correction
  /-- Dokumentation des Preisgerichts. -/
  | juryRecord
  /-- Eignungsnachweis oder andere Beilage. -/
  | evidence
  deriving DecidableEq, Repr

inductive Channel where
  | electronic
  | paper
  deriving DecidableEq, Repr

/-- Was auf der Unterlage zu finden ist. -/
inductive Mark where
  | qualifiedSignature
  | qualifiedSeal
  | officialSignature
  /-- Einfache oder fortgeschrittene elektronische Signatur. -/
  | simpleElectronic
  /-- Eingescannte Unterschrift. -/
  | scanned
  | handwritten
  | unsigned
  deriving DecidableEq, Repr

/-- Die drei Formen, die § 48 Abs. 12 nennt.

    Wortlaut [bvergg2018.48.12.qualified]: „sind diese mit einer qualifizierten elektronischen
      Signatur, einem qualifizierten elektronischen Siegel oder einer Amtssignatur gemäß § 19
      Abs. 1“ -/
def Mark.qualified : Mark → Bool
  | .qualifiedSignature | .qualifiedSeal | .officialSignature => true
  | _ => false

def Procedure.contest : Procedure → Bool
  | .openContest | .restrictedContest | .invitedContest => true
  | _ => false

inductive FormRule where
  /-- Qualifizierte Signatur, qualifiziertes Siegel, Amtssignatur oder gleichwertige Übermittlung. -/
  | qualified
  /-- Eigenhändige Unterschrift. -/
  | handwritten
  /-- Eigenhändige Unterschrift mit Datum. -/
  | handwrittenDated
  deriving DecidableEq, Repr

/-- Gesetzliche Form einer Unterlage; `none`, wenn das Gesetz keine Signatur verlangt.

    Wortlaut [bvergg2018.48.2.electronic]: „Soweit die Kommunikation zwischen öffentlichem
      Auftraggeber und Unternehmer in einem Vergabeverfahren elektronisch erfolgt oder zu
      erfolgen hat, gelten die folgenden Absätze.“
    Wortlaut [bvergg2018.48.12.documents]: „Bei Übermittlung von Ausschreibungs- und
      Wettbewerbsunterlagen, Teilnahmeanträgen, Angeboten, Wettbewerbsarbeiten sowie
      Auftragsbestätigungen“
    Wortlaut [bvergg2018.126.6.correction]: „Sie müssen unter Angabe des Datums durch
      rechtsgültige Unterschrift bestätigt werden.“
    Wortlaut [bvergg2018.127.1.z9.paper-offer]: „bei Angeboten in Papierform Datum und
      rechtsgültige Unterfertigung des Bieters“
    Wortlaut [bvergg2018.165.6.jury]: „Diese Dokumentation ist, falls sie nicht in
      elektronischer Form erstellt wird, von den Preisrichtern zu unterfertigen.“
    Wortlaut [bvergg2018.165.8.below-threshold]: „Abweichend zu § 163 gilt § 48 Abs. 11 und 12
      nicht im Unterschwellenbereich.“ -/
def statutoryForm (document : Document) (channel : Channel) (procedure : Procedure) (below : Bool) : Option FormRule :=
  if procedure.direct then none
  else match channel, document with
    | .electronic, .tenderDocuments | .electronic, .request | .electronic, .offer | .electronic, .contestEntry
    | .electronic, .orderConfirmation => if Procedure.contest procedure && below then none else some .qualified
    | .paper, .offer | .paper, .correction => some .handwrittenDated
    | .paper, .juryRecord => some .handwritten
    | _, _ => none

/-- Für Eignungsnachweise und Beilagen verlangt das Gesetz in keinem Verfahren eine Signatur. -/
theorem evidence_no_statutory_form (channel : Channel) (procedure : Procedure) (below : Bool) :
    statutoryForm .evidence channel procedure below = none := by
  cases channel <;> cases h : procedure.direct <;> simp [statutoryForm, h]

/-- Für Direktvergaben gelten die §§ 48, 126 und 127 nicht (§ 46 Abs. 1, § 47 Abs. 1). -/
theorem direct_award_no_statutory_form (document : Document) (channel : Channel) (procedure : Procedure)
    (below : Bool) (direct : procedure.direct = true) : statutoryForm document channel procedure below = none := by
  simp [statutoryForm, direct]

/-- Elektronische Angebote brauchen außerhalb von Direktvergaben und Wettbewerben immer die
    qualifizierte Form, auch im Unterschwellenbereich. -/
theorem electronic_offer_qualified (procedure : Procedure) (below : Bool) (direct : procedure.direct = false)
    (contest : Procedure.contest procedure = false) :
    statutoryForm .offer .electronic procedure below = some .qualified := by
  simp [statutoryForm, direct, contest]

/-- Verlangt die Ausschreibung einen Nachweis der Vertretungsmacht, wenn die unterzeichnende
    Person sie nicht laut Firmenbuch hat? -/
inductive ProofRule where
  | notRequired
  | required
  /-- Verlangt mit dem Angebot, bei sonstigem Ausscheiden. -/
  | requiredOrExcluded
  deriving DecidableEq, Repr

/-- Geklärter Sachverhalt. -/
structure Facts where
  document : Document
  channel : Channel
  procedure : Procedure
  below : Bool
  mark : Mark
  /-- Die Übermittlung gewährleistet Vollständigkeit, Echtheit und Unverfälschtheit mit
      vergleichbarer Qualität (§ 48 Abs. 12). -/
  comparable : Bool
  dated : Bool
  /-- Die Erklärung bindet den Unternehmer zivilrechtlich: abgegeben von einem Organ in der
      nötigen Zahl oder von einer wirksam bevollmächtigten Person. -/
  binding : Bool
  /-- Die Vertretungsmacht ist aus dem Firmenbuch ersichtlich. -/
  registered : Bool
  proofAttached : Bool
  proofRule : ProofRule
  /-- Die Ausschreibung verlangt für diesen Nachweis eine Unterschrift. -/
  signatureRequested : Bool
  deriving DecidableEq, Repr

/-- Die gesetzliche Form ist eingehalten.

    Wortlaut [bvergg2018.48.12.comparable]: „hat die Übermittlung so zu erfolgen, dass die
      Vollständigkeit, Echtheit und Unverfälschtheit der Datensätze mit einer Qualität
      gewährleistet ist, die mit der Qualität einer qualifizierten elektronischen Signatur bzw.
      eines qualifizierten elektronischen Siegels vergleichbar ist“ -/
def formMet (f : Facts) : Bool :=
  match statutoryForm f.document f.channel f.procedure f.below with
  | none => true
  | some .qualified => f.mark.qualified || f.comparable
  | some .handwritten => f.mark == .handwritten
  | some .handwrittenDated => f.mark == .handwritten && f.dated

inductive Ground where
  /-- Die Erklärung bindet den Unternehmer nicht. -/
  | notBinding
  /-- Die gesetzliche Form fehlt. -/
  | formMissing
  /-- Der in der Ausschreibung verlangte Nachweis der Vertretungsmacht fehlt. -/
  | proofMissing
  /-- Die in der Ausschreibung verlangte Unterschrift auf einem Nachweis fehlt. -/
  | evidenceUnsigned
  deriving DecidableEq, Repr

def grounds (f : Facts) : List Ground :=
  if f.document == .evidence then
    if f.signatureRequested && f.mark == .unsigned then [.evidenceUnsigned] else []
  else
    (if f.binding then [] else [.notBinding]) ++
    (if formMet f then [] else [.formMissing]) ++
    (if f.proofRule != .notRequired && !f.registered && !f.proofAttached then [.proofMissing] else [])

/-- Auslegung, die der Gesetzestext offen lässt: Kann bei einer bindenden Erklärung die fehlende
    Form nachgeholt werden? Das Gesetz unterscheidet behebbare und nicht behebbare Mängel, ohne
    die fehlende Signatur zuzuordnen (Review-Bogen L21). -/
structure Reading where
  formRepairable : Bool
  deriving DecidableEq, Repr

def readings : List Reading := [⟨false⟩, ⟨true⟩]

theorem readings_complete (r : Reading) : r ∈ readings := by
  rcases r with ⟨_ | _⟩ <;> decide

inductive Outcome where
  /-- Kein Mangel. -/
  | satisfied
  /-- Mangel, der behoben werden kann; ohne Behebung ist auszuscheiden. -/
  | repairable
  /-- Nicht behebbarer Mangel. -/
  | excluded
  deriving DecidableEq, Repr

/-- Kann der Mangel behoben werden?

    Wortlaut [bvergg2018.141.1.z7.defects]: „fehlerhafte oder unvollständige Angebote, wenn
      deren Mängel nicht behoben wurden oder nicht behebbar sind“
    Wortlaut [bvergg2018.80.3.completion]: „Der öffentliche Auftraggeber kann die Vorlage,
      Vervollständigung bzw. Erläuterung bestimmter Nachweise binnen einer angemessenen Frist
      von bestimmten Bewerbern oder Bietern“ -/
def Ground.repairable (r : Reading) (proofRule : ProofRule) : Ground → Bool
  | .notBinding => false
  | .formMissing => r.formRepairable
  | .proofMissing => proofRule != .requiredOrExcluded
  | .evidenceUnsigned => true

def outcome (f : Facts) (r : Reading) : Outcome :=
  if (grounds f).isEmpty then .satisfied
  else if (grounds f).all (·.repairable r f.proofRule) then .repairable
  else .excluded

/-- Bindet das Angebot den Bieter nicht, hilft auch eine qualifizierte Signatur nicht. -/
theorem not_binding_excluded (f : Facts) (r : Reading) (kind : f.document ≠ .evidence) (h : f.binding = false) :
    outcome f r = .excluded := by
  have mem : .notBinding ∈ grounds f := by simp [grounds, kind, h]
  have full : (grounds f).isEmpty = false := by
    cases eq : grounds f with
    | nil => simp [eq] at mem
    | cons => rfl
  have bad : (grounds f).all (·.repairable r f.proofRule) = false := by
    rw [List.all_eq_false]
    exact ⟨_, mem, by simp [Ground.repairable]⟩
  simp [outcome, full, bad]

/-- Verlangt die Ausschreibung keinen Nachweis der Vertretungsmacht, kommt es auf das Firmenbuch
    nicht an: Es genügt, dass die Erklärung bindet. -/
theorem register_irrelevant (f : Facts) (r : Reading) (h : f.proofRule = .notRequired) (entry : Bool) :
    outcome { f with registered := entry } r = outcome f r := by
  have same : grounds { f with registered := entry } = grounds f := by
    simp only [grounds, h, bne_self_eq_false, Bool.false_and]
    rfl
  unfold outcome
  rw [same]

/-- Ein bindendes, qualifiziert signiertes elektronisches Angebot ist ohne Mangel, wenn die
    Ausschreibung nichts weiter verlangt. -/
theorem qualified_offer_satisfied (f : Facts) (r : Reading) (kind : f.document = .offer)
    (electronic : f.channel = .electronic) (mark : f.mark.qualified = true) (bound : f.binding = true)
    (proof : f.proofRule = .notRequired) : outcome f r = .satisfied := by
  have form : formMet f = true := by
    have rule : statutoryForm .offer .electronic f.procedure f.below = none ∨
        statutoryForm .offer .electronic f.procedure f.below = some .qualified := by
      cases a : f.procedure.direct <;> cases b : Procedure.contest f.procedure <;> cases c : f.below <;>
        simp [statutoryForm, a, b, c]
    unfold formMet
    rw [kind, electronic]
    rcases rule with h | h <;> simp [h, mark]
  have none : grounds f = [] := by simp [grounds, kind, bound, proof, form]
  simp [outcome, none]

/-- Bei eingehaltener Form ist die offene Rechtsfrage ohne Belang. -/
theorem reading_irrelevant_if_form_met (f : Facts) (form : formMet f = true) (r s : Reading) :
    outcome f r = outcome f s := by
  have same : (grounds f).all (·.repairable r f.proofRule) = (grounds f).all (·.repairable s f.proofRule) := by
    unfold grounds
    rw [form]
    cases f.document == .evidence <;> cases f.signatureRequested && f.mark == .unsigned <;> cases f.binding <;>
      cases f.proofRule != .notRequired && !f.registered && !f.proofAttached <;> rfl
  simp [outcome, same]

/-- Ein Eignungsnachweis führt wegen fehlender Unterschrift nie unmittelbar zum Ausscheiden. -/
theorem evidence_never_excluded (f : Facts) (r : Reading) (kind : f.document = .evidence) :
    outcome f r ≠ .excluded := by
  unfold outcome grounds
  rw [kind]
  cases f.signatureRequested && f.mark == .unsigned <;> simp [Ground.repairable]

/-- Ein Fall mit Beleglage. -/
structure SignatureCase where
  id : String
  description : String
  document : Document := .offer
  channel : Channel := .electronic
  procedure : Procedure := .openProcedure
  /-- Unterschwellenbereich. -/
  below : Bool := false
  /-- `none`, wenn die Unterlage noch nicht auf Signaturen geprüft ist. -/
  mark : Option Mark
  comparable : Evidence := .no
  dated : Evidence := .yes
  binding : Evidence := .yes
  registered : Evidence := .yes
  proofAttached : Bool := false
  proofRule : ProofRule := .notRequired
  signatureRequested : Bool := false
  deriving DecidableEq, Repr

/-- Die Folge eines Mangels ist nur für Angebote, Teilnahmeanträge und Nachweise codiert. -/
def Document.assessable : Document → Bool
  | .offer | .request | .evidence => true
  | _ => false

def SignatureCase.defects (c : SignatureCase) : List String :=
  (if c.mark.isNone then ["Unterlage ist noch nicht auf Signaturen geprüft"] else []) ++
  (if !c.document.assessable then ["Folge eines Mangels ist für diese Unterlage nicht codiert"] else []) ++
  (if c.channel == .paper && !c.below && !c.procedure.direct && c.document != .evidence then
    ["Papierform ist im Oberschwellenbereich nur ausnahmsweise zulässig (§ 48 Abs. 6, § 126 Abs. 2)"] else [])

def SignatureCase.usable (c : SignatureCase) : Bool := c.defects.isEmpty

/-- Alle Sachverhalte, die mit der Beleglage vereinbar sind. -/
def completions (c : SignatureCase) : List Facts :=
  c.mark.toList.flatMap fun mark => c.comparable.options.flatMap fun comparable =>
    c.dated.options.flatMap fun dated => c.binding.options.flatMap fun binding =>
      c.registered.options.map fun registered =>
        { document := c.document, channel := c.channel, procedure := c.procedure, below := c.below, mark, comparable,
          dated, binding, registered, proofAttached := c.proofAttached, proofRule := c.proofRule,
          signatureRequested := c.signatureRequested }

def situations (c : SignatureCase) : List (Facts × Reading) :=
  (completions c).flatMap fun f => readings.map fun r => (f, r)

def results (c : SignatureCase) (keep : Reading → Bool) : List Outcome :=
  (completions c).flatMap fun f => (readings.filter keep).map (outcome f)

private def differs (a b : SignatureCase) : Bool := results a (fun _ => true) != results b (fun _ => true)

/-- Offene Rechts- und Tatfragen, von denen das Ergebnis abhängt. -/
def openPoints (c : SignatureCase) : List String :=
  (if results c (!·.formRepairable) != results c (·.formRepairable) then
    ["ob die fehlende Form nachgeholt werden kann"] else []) ++
  (if !c.comparable.settled && differs { c with comparable := .yes } { c with comparable := .no } then
    ["ob die Übermittlung einer qualifizierten Signatur gleichwertig ist"] else []) ++
  (if !c.dated.settled && differs { c with dated := .yes } { c with dated := .no } then
    ["ob ein Datum angegeben ist"] else []) ++
  (if !c.binding.settled && differs { c with binding := .yes } { c with binding := .no } then
    ["ob die unterzeichnende Person den Unternehmer binden kann"] else []) ++
  (if !c.registered.settled && differs { c with registered := .yes } { c with registered := .no } then
    ["ob die Vertretungsmacht aus dem Firmenbuch hervorgeht"] else [])

/-- Mängel, die in irgendeinem vereinbaren Sachverhalt auftreten. -/
def possibleGrounds (c : SignatureCase) : List Ground := ((completions c).flatMap grounds).eraseDups

def assess (c : SignatureCase) : Finding Outcome :=
  if c.usable = false then .open (String.intercalate "; " c.defects)
  else match situations c with
    | [] => .open "kein Sachverhalt"
    | first :: rest =>
      if rest.all fun s => outcome s.1 s.2 == outcome first.1 first.2 then .certain (outcome first.1 first.2)
      else .open (String.intercalate "; " (openPoints c))

theorem mem_situations {c : SignatureCase} {f : Facts} (mem : f ∈ completions c) (r : Reading) :
    (f, r) ∈ situations c :=
  List.mem_flatMap.mpr ⟨f, mem, List.mem_map.mpr ⟨r, readings_complete r, rfl⟩⟩

theorem outcome_beq {a b : Outcome} (h : (a == b) = true) : a = b := by
  cases a <;> cases b <;> first | rfl | exact absurd h (by decide)

/-- Ein sicheres Ergebnis gilt für jeden vereinbaren Sachverhalt und jede Lesart. -/
theorem assess_sound (c : SignatureCase) {o : Outcome} (finding : assess c = .certain o) (f : Facts)
    (mem : f ∈ completions c) (r : Reading) : outcome f r = o := by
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
    · exact outcome_beq ((List.all_eq_true.mp all) _ h)
  · simp at finding

theorem assess_usable (c : SignatureCase) {o : Outcome} (finding : assess c = .certain o) : c.usable = true := by
  cases h : c.usable with
  | true => rfl
  | false => simp [assess, h] at finding

/-- „Offen“ ist bei einem auswertbaren Fall nie zu vorsichtig: Es gibt zwei vereinbare
    Sachverhalte oder Lesarten mit verschiedenem Ergebnis. -/
theorem assess_open_witness (c : SignatureCase) (usable : c.usable = true) {reason : String}
    (finding : assess c = .open reason) (some : situations c ≠ []) :
    ∃ s ∈ situations c, ∃ t ∈ situations c, outcome s.1 s.2 ≠ outcome t.1 t.2 := by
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
  cases outcome first.1 first.2 <;> decide

/-- Grenzfälle zu Form, Vertretungsmacht, Vorgaben der Ausschreibung und zur offenen Lesart. -/
def signatureCases : List SignatureCase :=
  [ { id := "S-A-QES", mark := some .qualifiedSignature,
      description := "Elektronisches Angebot, qualifiziert signiert von der Geschäftsführerin mit Einzelvertretung." },
    { id := "S-A-Siegel", mark := some .qualifiedSeal,
      description := "Elektronisches Angebot mit qualifiziertem elektronischem Siegel des Unternehmens." },
    { id := "S-A-Plattform", mark := some .unsigned, comparable := .yes,
      description := "Angebot ohne Signatur; die Vergabeplattform sichert Echtheit und Unverfälschtheit nachweislich gleichwertig." },
    { id := "S-A-Plattform?", mark := some .unsigned, comparable := .unknown,
      description := "Wie zuvor, ob die Plattform gleichwertig sichert, ist ungeklärt." },
    { id := "S-A-Scan", mark := some .scanned,
      description := "Elektronisches Angebot mit eingescannter Unterschrift einer vertretungsbefugten Person." },
    { id := "S-A-Scan-unbefugt", mark := some .scanned, binding := .no, registered := .no,
      description := "Wie zuvor, unterschrieben hat eine Person ohne jede Vollmacht." },
    { id := "S-A-Prokura", mark := some .qualifiedSignature, registered := .no,
      description := "Qualifiziert signiert von einem Prokuristen, laut Firmenbuch nur gemeinsam vertretungsbefugt, aber wirksam zur Alleinzeichnung bevollmächtigt; die Ausschreibung verlangt keinen Nachweis." },
    { id := "S-A-Prokura-Nachweis", mark := some .qualifiedSignature, registered := .no, proofRule := .required,
      description := "Wie zuvor; die Ausschreibung verlangt die Vollmacht, sie liegt nicht bei." },
    { id := "S-A-Prokura-Ausscheiden", mark := some .qualifiedSignature, registered := .no,
      proofRule := .requiredOrExcluded,
      description := "Wie zuvor; laut Ausschreibung ist die Vollmacht bei sonstigem Ausscheiden mit dem Angebot vorzulegen." },
    { id := "S-A-Prokura?", mark := some .qualifiedSignature, registered := .no, binding := .unknown,
      description := "Signiert von einem nur gemeinsam vertretungsbefugten Prokuristen; ob er bevollmächtigt war, ist ungeklärt." },
    { id := "S-A-Papier", channel := .paper, below := true, mark := some .handwritten,
      description := "Papierangebot im Unterschwellenbereich, datiert und rechtsgültig unterschrieben." },
    { id := "S-A-Papier-Datum", channel := .paper, below := true, mark := some .handwritten, dated := .no,
      description := "Wie zuvor, ohne Datum." },
    { id := "S-A-Papier-ohne", channel := .paper, below := true, mark := some .unsigned, binding := .no,
      description := "Papierangebot ohne Unterschrift; auch sonst bindet nichts den Bieter." },
    { id := "S-A-Papier-oben", channel := .paper, mark := some .handwritten,
      description := "Unterschriebenes Papierangebot im Oberschwellenbereich." },
    { id := "S-T-ohne", document := .request, procedure := .restrictedWithNotice, mark := some .simpleElectronic,
      description := "Teilnahmeantrag mit nur einfacher elektronischer Signatur." },
    { id := "S-N-ohne", document := .evidence, mark := some .unsigned,
      description := "Firmenbuchauszug ohne Unterschrift; die Ausschreibung verlangt keine." },
    { id := "S-N-verlangt", document := .evidence, mark := some .unsigned, signatureRequested := true,
      description := "Formblatt ohne Unterschrift, die Ausschreibung verlangt sie auf diesem Blatt." },
    { id := "S-W-unten", document := .request, procedure := .restrictedContest, below := true, mark := some .unsigned,
      description := "Teilnahmeantrag bei einem Wettbewerb im Unterschwellenbereich, elektronisch ohne Signatur." },
    { id := "S-D-Mail", procedure := .directAward, below := true, mark := some .unsigned,
      description := "Angebot bei einer Direktvergabe per E-Mail ohne Signatur; der Absender bindet das Unternehmen." },
    { id := "S-A-ungeprüft", mark := none,
      description := "Elektronisches Angebot, dessen Signatur noch nicht geprüft wurde." } ]

namespace Statement
  def excl46 := "bvergg2018.46.1.exclusive"
  def excl47 := "bvergg2018.47.1.exclusive"
  def electronic := "bvergg2018.48.2.electronic"
  def documents := "bvergg2018.48.12.documents"
  def qualified := "bvergg2018.48.12.qualified"
  def comparable := "bvergg2018.48.12.comparable"
  def completion := "bvergg2018.80.3.completion"
  def correction := "bvergg2018.126.6.correction"
  def paperOffer := "bvergg2018.127.1.z9.paper-offer"
  def defects := "bvergg2018.141.1.z7.defects"
  def jury := "bvergg2018.165.6.jury"
  def contestBelow := "bvergg2018.165.8.below-threshold"
end Statement

def allDocuments : List Document :=
  [.tenderDocuments, .request, .offer, .contestEntry, .orderConfirmation, .correction, .juryRecord, .evidence]

def allStatements : List String :=
  [Statement.excl46, Statement.excl47, Statement.electronic, Statement.documents, Statement.qualified,
   Statement.comparable, Statement.completion, Statement.correction, Statement.paperOffer, Statement.defects,
   Statement.jury, Statement.contestBelow]

/-- Quellen der gesetzlichen Form einer Unterlage. -/
def formSources (document : Document) (channel : Channel) (procedure : Procedure) (below : Bool) : List String :=
  if procedure.direct then [if procedure == .directAward then Statement.excl46 else Statement.excl47]
  else match statutoryForm document channel procedure below with
    | some .qualified => [Statement.electronic, Statement.documents, Statement.qualified, Statement.comparable]
    | some .handwritten => [Statement.jury]
    | some .handwrittenDated => [if document == .correction then Statement.correction else Statement.paperOffer]
    | none => if channel == .electronic && document != .evidence && Procedure.contest procedure then
        [Statement.contestBelow] else []

def signatureSources (c : SignatureCase) : List String :=
  formSources c.document c.channel c.procedure c.below ++
  (if (possibleGrounds c).isEmpty then []
   else if c.document == .evidence then [Statement.completion] else [Statement.defects])

/-- Aus Gesetzestext und Lesarten abgeleitete Erwartungen, offene Ergebnisse ohne ihre Benennung. -/
def signatureExpected : List (Finding Outcome) :=
  [.certain .satisfied, .certain .satisfied, .certain .satisfied, .open "", .open "", .certain .excluded,
   .certain .satisfied, .certain .repairable, .certain .excluded, .open "", .certain .satisfied, .open "",
   .certain .excluded, .open "", .open "", .certain .satisfied, .certain .repairable, .certain .satisfied,
   .certain .satisfied, .open ""]

theorem signature_cases_checked :
    (signatureCases.map fun c => (assess c).replaceOpen) = signatureExpected := by
  decide

theorem signature_cases_ids_unique :
    (signatureCases.map (·.id)).eraseDups = signatureCases.map (·.id) := by
  decide

end Signatures

end BVergG2018
end AustrianLegalLean
