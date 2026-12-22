import AustrianLegalLean.Core

/-!
§§ 106, 125 und 135 BVergG 2018 – angebotene Produkte und ihre Datenblätter.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026. Entscheidungen sind gelesen; ihre
Grenzen und unsere Annahmen stehen im Review-Bogen L36 und L37.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Suitability

/-! ### Ist ein bestimmtes Produkt angeboten? -/

/-- Was der Bieter in das freie Feld (Bieterlücke) einträgt. -/
inductive Entry where
  | blank
  /-- Hersteller und Type; `clear`: Das Produkt ist damit eindeutig bezeichnet. -/
  | named (clear : Evidence)
  /-- Nur Hersteller oder Produktfamilie. -/
  | makerOnly
  /-- Ein Produkt mit dem Zusatz „oder gleichwertig“. -/
  | openChoice
  deriving DecidableEq, Repr

structure GapEntry where
  /-- Die Ausschreibung nennt ein Beispiel mit dem Zusatz „oder gleichwertig“. -/
  exampleNamed : Bool
  entry : Entry
  /-- Gesonderte Erklärung: Im Zweifel ist das ausgeschriebene Erzeugnis angeboten. -/
  fallback : Bool := false
  deriving DecidableEq, Repr

/-- Ein leeres Feld bedeutet das Beispiel der Ausschreibung. Nennt der Bieter nur den Hersteller
    (BVwG 28.8.2026, W187 2347808-2) oder lässt er sich die Wahl offen (BVwG 10.12.2021,
    W139 2246070-1), ist kein Produkt angeboten. Ob die gesonderte Erklärung auch dann hilft, sagt
    das Gesetz nicht; beide Antworten sind codiert.

    Wortlaut [bvergg2018.125.7.example]: „Die in der Ausschreibung als Beispiele genannten
      Erzeugnisse gelten als angeboten, wenn vom Bieter keine anderen Erzeugnisse in die frei
      befüllbaren Felder des Leistungsverzeichnisses eingesetzt wurden.“
    Wortlaut [bvergg2018.106.6.details]: „Angaben über Fabrikat und Type der von ihm gewählten
      gleichwertigen Produkte“ -/
def offeredAnswers (g : GapEntry) : List Bool :=
  match g.entry with
  | .blank => [g.exampleNamed]
  | .named clear => clear.options
  | .makerOnly | .openChoice => false :: (if g.exampleNamed && g.fallback then [true] else [])

theorem blank_offers_example (g : GapEntry) (h : g.entry = .blank) (named : g.exampleNamed = true) :
    offeredAnswers g = [true] := by
  simp [offeredAnswers, h, named]

/-- Hersteller allein oder „oder gleichwertig“ ergibt nie sicher ein bestimmtes Produkt. -/
theorem vague_entry_never_certain (g : GapEntry) (h : g.entry = .makerOnly ∨ g.entry = .openChoice) :
    false ∈ offeredAnswers g := by
  rcases h with h | h <;> simp [offeredAnswers, h]

/-! ### Muss-Anforderungen nach dem Datenblatt -/

structure SheetValue where
  /-- Der Wert im Datenblatt erfüllt die Anforderung; `unknown`, wenn er fehlt. -/
  met : Evidence
  /-- Die verlangte Prüfnorm ist erkennbar, oder es ist keine verlangt. -/
  standardShown : Bool := true
  deriving DecidableEq, Repr

/-- Ohne erkennbare Norm belegt ein passender Wert nichts. -/
def SheetValue.shown (v : SheetValue) : Evidence :=
  if v.met = .yes ∧ v.standardShown = false then .unknown else v.met

structure SheetCheck where
  /-- Das Datenblatt gehört zur angebotenen Type und Ausführung. -/
  matching : Evidence := .yes
  values : List SheetValue
  /-- Der Bieter sichert im Formular zu, alles zu erfüllen. Das entscheidet nicht. -/
  assured : Bool := true
  deriving DecidableEq, Repr

/-- Strenge und großzügige Grenze: Fehlendes zählt als nicht erfüllt oder als erfüllt. Fehlende
    Werte darf der Prüfer nicht aus anderen ableiten (BVwG 23.1.2025, W139 2302754-5); eine
    Zusicherung hilft gegen das Datenblatt nicht (BVwG 16.12.2020, W187 2236898-2).

    Wortlaut [bvergg2018.135.1.criteria]: „Die Prüfung der Angebote erfolgt in technischer und
      wirtschaftlicher Hinsicht nach den in der Ausschreibung festgelegten Kriterien.“ -/
def sheetAnswers (s : SheetCheck) : List Bool :=
  [decide (s.matching = .yes) && s.values.all fun v => decide (v.shown = .yes),
   decide (s.matching ≠ .no) && s.values.all fun v => decide (v.shown ≠ .no)]

theorem assurance_irrelevant (s : SheetCheck) (assured : Bool) :
    sheetAnswers { s with assured := assured } = sheetAnswers s := rfl

/-- Ein einziger verfehlter Wert genügt, gleich was sonst im Datenblatt steht. -/
theorem one_failure_fails (s : SheetCheck) (v : SheetValue) (mem : v ∈ s.values) (h : v.met = .no) :
    ∀ x ∈ sheetAnswers s, x = false := by
  have shown : v.shown = .no := by simp [SheetValue.shown, h]
  have strict : (s.values.all fun v => decide (v.shown = .yes)) = false :=
    List.all_eq_false.mpr ⟨v, mem, by simp [shown]⟩
  have lenient : (s.values.all fun v => decide (v.shown ≠ .no)) = false :=
    List.all_eq_false.mpr ⟨v, mem, by simp [shown]⟩
  intro x hx
  simp only [sheetAnswers, strict, lenient, Bool.and_false, List.mem_cons, List.not_mem_nil, or_false, or_self] at hx
  exact hx

/-- Fehlt ein Wert, ist das Produkt nie sicher in Ordnung. -/
theorem missing_value_never_certain (s : SheetCheck) (v : SheetValue) (mem : v ∈ s.values) (h : v.met = .unknown) :
    false ∈ sheetAnswers s := by
  have strict : (s.values.all fun v => decide (v.shown = .yes)) = false :=
    List.all_eq_false.mpr ⟨v, mem, by simp [SheetValue.shown, h]⟩
  simp only [sheetAnswers, strict, Bool.and_false]
  exact List.mem_cons_self ..

/-! ### Gleichwertigkeit -/

structure Criterion where
  /-- Das Kriterium steht in der Ausschreibung. -/
  stated : Bool := true
  met : Evidence
  deriving DecidableEq, Repr

structure EquivalenceCheck where
  criteria : List Criterion
  /-- Gesonderte Erklärung für den Fall, dass das Produkt nicht gleichwertig ist. -/
  fallback : Bool := false
  deriving DecidableEq, Repr

def EquivalenceCheck.relevant (e : EquivalenceCheck) : List Criterion := e.criteria.filter (·.stated)

/-- Ist die Position ausschreibungsgemäß angeboten? Entweder ist das Produkt nach den genannten
    Kriterien gleichwertig, oder das ausgeschriebene gilt aufgrund der Erklärung als angeboten.
    Nennt die Ausschreibung keine Kriterien, fehlt der Maßstab, und das Ergebnis bleibt offen.

    Wortlaut [bvergg2018.106.6.criteria]: „Die maßgeblichen Kriterien für die Beurteilung der
      Gleichwertigkeit sind in der Leistungsbeschreibung anzugeben.“
    Wortlaut [bvergg2018.125.7.proof]: „Die Gleichwertigkeit ist vom Bieter nachzuweisen.“
    Wortlaut [bvergg2018.125.7.fallback]: „Wenn die vom Bieter genannten Erzeugnisse nach
      sachverständiger Prüfung den in der Ausschreibung angeführten Kriterien der Gleichwertigkeit
      nicht entsprechen, gilt das ausgeschriebene Erzeugnis nur dann als angeboten, wenn der Bieter
      dies in einer zu seinem Angebot gesonderten Erklärung erklärt hat.“ -/
def equivalenceAnswers (e : EquivalenceCheck) : List Bool :=
  let relevant := e.relevant
  [e.fallback || (!relevant.isEmpty && relevant.all fun c => decide (c.met = .yes)),
   e.fallback || relevant.all fun c => decide (c.met ≠ .no)]

/-- Eine Abweichung, die die Ausschreibung nicht als Kriterium nennt, schadet nie. -/
theorem unstated_criterion_ignored (e : EquivalenceCheck) (met : Evidence) :
    equivalenceAnswers { e with criteria := { stated := false, met := met } :: e.criteria } = equivalenceAnswers e := by
  simp [equivalenceAnswers, EquivalenceCheck.relevant]

theorem fallback_saves_position (e : EquivalenceCheck) (h : e.fallback = true) :
    equivalenceAnswers e = [true, true] := by
  simp [equivalenceAnswers, h]

/-! ### Unterlagen nach der Angebotsöffnung -/

inductive LateKind where
  /-- Fehlendes Datenblatt zum angebotenen Produkt. -/
  | missingSheet
  /-- Übersetzung einer rechtzeitig vorgelegten Unterlage. -/
  | translation
  /-- Datenblatt mit anderen Werten. -/
  | changedValues
  | otherProduct
  deriving DecidableEq, Repr

structure LateDocument where
  kind : LateKind
  /-- Das Produkt war schon im Angebot eindeutig bezeichnet. -/
  productClear : Evidence := .yes
  /-- Die Ausschreibung droht für das Fehlen das Ausscheiden an. -/
  exclusionThreatened : Bool := false
  /-- Verhandlungsverfahren vor dem letzten Angebot; dort sind Änderungen nicht modelliert. -/
  negotiating : Bool := false
  deriving DecidableEq, Repr

/-- Nachreichen darf nur, was das Angebot nicht ändert (BVwG 23.7.2021, W139 2240743-1). Eine
    Übersetzung ändert den Inhalt nicht (BVwG 19.2.2020, W187 2227326-2, zu einem Eignungsnachweis). -/
def lateAnswers (l : LateDocument) : List Bool :=
  match l.kind with
  | .missingSheet => if l.exclusionThreatened then [false] else l.productClear.options
  | .translation => [!l.exclusionThreatened]
  | .changedValues | .otherProduct => if l.negotiating then [false, true] else [false]

theorem changed_offer_never_accepted (l : LateDocument) (h : l.kind = .changedValues ∨ l.kind = .otherProduct)
    (procedure : l.negotiating = false) : lateAnswers l = [false] := by
  rcases h with h | h <;> simp [lateAnswers, h, procedure]

/-- Droht die Ausschreibung das Ausscheiden an, darf das fehlende Blatt nicht nachkommen. -/
theorem threatened_sheet_never_accepted (l : LateDocument) (h : l.kind = .missingSheet)
    (threat : l.exclusionThreatened = true) : lateAnswers l = [false] := by
  simp [lateAnswers, h, threat]

/-! ### Sprache -/

/-- Ist die Unterlage in einer zulässigen Sprache? `permitted`: Die Ausschreibung lässt die andere
    Sprache ausdrücklich zu.

    Wortlaut [bvergg2018.125.2.language]: „Sofern in den Ausschreibungsunterlagen nicht
      ausdrücklich anderes festgelegt wird, ist das Angebot mit sämtlichen dazugehörenden
      Unterlagen (zB Prüfzertifikate) in deutscher Sprache und in Euro zu erstellen.“ -/
def languageAnswers (german : Bool) (permitted : Evidence) : List Bool :=
  if german then [true] else permitted.options

theorem german_always_allowed (permitted : Evidence) : languageAnswers true permitted = [true] := rfl

/-! ### Aktualität bei neuer Fassung oder neuem Modell -/

inductive Revision where
  /-- Keine neuere Fassung bekannt. -/
  | only
  /-- Neuere Fassung mit gleichen verlangten Werten. -/
  | newerSame
  /-- Neuere Fassung mit anderen verlangten Werten. -/
  | newerChanged
  /-- Das Blatt beschreibt das Vorgängermodell, angeboten ist das neue. -/
  | predecessorSheet
  /-- Blatt und Angebot betreffen das ältere Modell. -/
  | olderModelOffered (deliverable : Evidence)
  deriving DecidableEq, Repr

/-- Aktuell ist ein Blatt, das das angebotene und lieferbare Produkt beschreibt. Das Datum allein
    kommt nicht vor. -/
def currentAnswers : Revision → List Bool
  | .only | .newerSame => [true]
  | .newerChanged => [false, true]
  | .predecessorSheet => [false]
  | .olderModelOffered deliverable => deliverable.options

theorem changed_revision_open : currentAnswers .newerChanged = [false, true] := rfl

/-- Das Blatt des Vorgängers belegt das neue Modell nie; für das ältere Modell genügt es, solange
    dieses lieferbar ist. -/
theorem predecessor_sheet_only_for_predecessor :
    currentAnswers .predecessorSheet = [false] ∧ currentAnswers (.olderModelOffered .yes) = [true] := by decide

end Suitability

end BVergG2018
end AustrianLegalLean
