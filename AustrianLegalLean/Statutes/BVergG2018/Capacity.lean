import AustrianLegalLean.Statutes.BVergG2018.Certificates

/-!
§§ 2, 80, 85, 86 und Anhänge X und XI BVergG 2018 – Leistungsfähigkeit.

Zwei Seiten: Was darf der Auftraggeber verlangen, und erfüllt der Bieter es?

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026. Entscheidungen und Erläuterungen
sind gelesen; ihre Grenzen stehen im Review-Bogen L33 und L34.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Suitability

open Certificates (withinMonths)

private def bools : List Bool := [false, true]

/-! ### Angemessenheit der verlangten Versicherungssumme -/

/-- Beträge in Euro. -/
structure SumDemand where
  /-- Verlangte Summe; `none`, wenn die Ausschreibung keine nennt. -/
  demanded : Option Nat
  /-- Das versicherte Risiko gehört zur ausgeschriebenen Leistung. -/
  related : Evidence := .yes
  /-- Vernünftigerweise denkbarer Schaden bei der Ausführung: Schätzung von … bis …. -/
  damageLow : Nat
  damageHigh : Nat
  /-- Gesetzliche Pflichtsumme für den Beruf, 0 wenn es keine gibt. -/
  statutory : Nat := 0
  /-- Geschätzter Auftragswert. Er entscheidet nicht. -/
  contractValue : Nat
  deriving DecidableEq, Repr

/-- Sachlich gerechtfertigt ist die Summe, wenn sie genannt ist, zur Leistung gehört und nicht
    über den denkbaren Schaden oder die Pflichtsumme hinausgeht. Maßstab ist das Risiko, nicht der
    Preis: VKS Wien 6.6.2012, VKS-4016/12 (1,5 Millionen Euro trotz kleiner Aufträge, weil in
    bewohnten Anlagen Menschen gefährdet sind); VwG Wien 9.10.2019, VGW-123/077/10956/2019.

    Wortlaut [bvergg2018.2.z22.c.criteria]: „Eignungskriterien sind die vom Auftraggeber
      festgelegten, nicht diskriminierenden, mit dem Auftragsgegenstand in Verbindung stehenden und
      zu diesem verhältnismäßigen Mindestanforderungen“
    Wortlaut [bvergg2018.anl10.1.z2.insurance]: „den Nachweis einer entsprechenden
      Berufshaftpflichtversicherung in geeigneter Höhe“ -/
def sumJustified (d : SumDemand) (related : Bool) (damage : Nat) : Bool :=
  related && d.demanded.any fun sum => decide (sum ≤ max d.statutory damage)

def sumJustifiedAnswers (d : SumDemand) : List Bool :=
  d.related.options.flatMap fun r => [sumJustified d r d.damageLow, sumJustified d r d.damageHigh]

/-- Eine nicht rechtzeitig angefochtene Festlegung gilt auch dann, wenn sie überzogen ist (VKS Wien
    15.7.2005, VKS-2127/05). Ob rechtzeitig angefochten wurde (§ 343), ist Angabe des Falls. -/
def sumBinding (d : SumDemand) (challenged related : Bool) (damage : Nat) : Bool :=
  d.demanded.isSome && (!challenged || sumJustified d related damage)

def sumBindingAnswers (d : SumDemand) (challenged : Bool) : List Bool :=
  d.related.options.flatMap fun r => [sumBinding d challenged r d.damageLow, sumBinding d challenged r d.damageHigh]

/-- Der Auftragswert ändert am Ergebnis nichts. -/
theorem contract_value_irrelevant (d : SumDemand) (value : Nat) :
    sumJustifiedAnswers { d with contractValue := value } = sumJustifiedAnswers d := rfl

/-- Eine Schadensschätzung von … bis … genügt: Sind beide Ränder gleich beurteilt, gilt das für
    jeden Wert dazwischen. -/
theorem damage_range_covered (d : SumDemand) (r b : Bool) (damage : Nat) (h1 : d.damageLow ≤ damage)
    (h2 : damage ≤ d.damageHigh) (low : sumJustified d r d.damageLow = b) (high : sumJustified d r d.damageHigh = b) :
    sumJustified d r damage = b := by
  cases h : d.demanded with
  | none => simp [sumJustified, h] at low ⊢; exact low
  | some sum =>
    cases r <;> cases b <;> simp [sumJustified, h] at low high ⊢ <;> omega

/-- Eine Summe bis zur gesetzlichen Pflichtsumme darf immer verlangt werden. -/
theorem statutory_sum_justified (d : SumDemand) (sum : Nat) (h : d.demanded = some sum) (le : sum ≤ d.statutory)
    (damage : Nat) : sumJustified d true damage = true := by
  simp [sumJustified, h]; omega

theorem unstated_sum_never_justified (d : SumDemand) (h : d.demanded = none) (r : Bool) (damage : Nat) :
    sumJustified d r damage = false := by
  simp [sumJustified, h]

/-- Wer nicht rechtzeitig anficht, muss jede genannte Summe erreichen. -/
theorem unchallenged_binds (d : SumDemand) (h : d.demanded.isSome = true) (r : Bool) (damage : Nat) :
    sumBinding d false r damage = true := by
  simp [sumBinding, h]

/-! ### Obergrenze für den verlangten Mindestumsatz -/

/-- Woran die Obergrenze zu messen ist. -/
inductive TurnoverBasis where
  /-- Geschätzter Auftragswert. -/
  | contract (value : Nat)
  /-- Rahmenvereinbarung: größter Einzelauftrag, Summe der gleichzeitig ausgeführten Aufträge,
      Wert der ganzen Vereinbarung. -/
  | framework (largest simultaneous : Option Nat) (total : Nat)
  deriving DecidableEq, Repr

/-- Kennt der Auftraggeber beide Werte, sagt das Gesetz nicht, welcher vorgeht; beide werden
    gerechnet (Review-Bogen L34).

    Wortlaut [bvergg2018.anl10.4.framework]: „Bei einer Rahmenvereinbarung ist der
      höchstzulässige Gesamtjahresumsatz gemäß Abs. 2 auf Grundlage“
    Wortlaut [bvergg2018.anl10.4.unknown]: „so ist als Grundlage der geschätzte Wert der
      Rahmenvereinbarung heranzuziehen“ -/
def TurnoverBasis.values : TurnoverBasis → List Nat
  | .contract value => [value]
  | .framework none none total => [total]
  | .framework largest simultaneous _ => largest.toList ++ simultaneous.toList

structure TurnoverDemand where
  demanded : Nat
  basis : TurnoverBasis
  /-- Besondere Risiken aus der Wesensart der Leistung. -/
  specialRisk : Evidence := .no
  /-- Die wichtigsten Gründe stehen in der Ausschreibung oder im Vergabevermerk. -/
  reasonsStated : Bool := false
  deriving DecidableEq, Repr

/-- Hält der verlangte Mindestumsatz die Obergrenze ein? Ob er darunter sachlich gerechtfertigt
    ist, ist damit nicht gesagt.

    Wortlaut [bvergg2018.anl10.2.cap]: „Der gemäß Abs. 1 Z 7 verlangte Mindestgesamtjahresumsatz
      darf nicht das Zweifache des geschätzten Auftragswertes überschreiten, außer in hinreichend
      begründeten Fällen, die mit den speziellen Risiken zusammenhängen, die die Wesensart der
      Leistung betreffen.“
    Wortlaut [bvergg2018.anl10.2.reasons]: „Der Auftraggeber hat die wichtigsten Gründe für eine
      solche Überschreitung in der Ausschreibung oder im Vergabevermerk anzugeben.“ -/
def turnoverWithinCap (t : TurnoverDemand) (value : Nat) (risk : Bool) : Bool :=
  decide (t.demanded ≤ 2 * value) || (risk && t.reasonsStated)

def turnoverAnswers (t : TurnoverDemand) : List Bool :=
  t.basis.values.flatMap fun value => t.specialRisk.options.map (turnoverWithinCap t value)

/-- Ohne angegebene Gründe gilt das Zweifache ausnahmslos. -/
theorem cap_without_reasons (t : TurnoverDemand) (h : t.reasonsStated = false) (value : Nat) (risk : Bool) :
    turnoverWithinCap t value risk = true ↔ t.demanded ≤ 2 * value := by
  simp [turnoverWithinCap, h]

theorem values_nonempty (b : TurnoverBasis) : b.values ≠ [] := by
  cases b with
  | contract => simp [TurnoverBasis.values]
  | framework l s t => cases l <;> cases s <;> simp [TurnoverBasis.values]

/-! ### Verlangter Mindestwert und Mittel anderer Unternehmen -/

/-- Etwa Mindestumsatz oder Zahl der Beschäftigten. -/
structure CapacityProof where
  demanded : Nat
  own : Nat
  /-- Werte anderer Unternehmen oder Mitglieder der Bietergemeinschaft, je mit der Angabe, ob
      ihre Mittel nachweislich zur Verfügung stehen, etwa durch verbindliche Zusage. -/
  others : List (Nat × Evidence) := []
  deriving DecidableEq, Repr

/-- Anrechenbare Werte anderer; `judge` entscheidet je Unternehmen über die Verfügbarkeit. -/
def credited (judge : Nat × Evidence → Bool) : List (Nat × Evidence) → Nat
  | [] => 0
  | o :: rest => (if judge o then o.1 else 0) + credited judge rest

/-- Untergrenze: nur Nachgewiesenes. Obergrenze: alles außer dem Ausgeschlossenen.

    Wortlaut [bvergg2018.86.others]: „kann sich ein Unternehmer für einen bestimmten Auftrag auf
      die Kapazitäten anderer Unternehmer ungeachtet des rechtlichen Charakters der zwischen ihm
      und diesen Unternehmern bestehenden Verbindungen stützen“
    Wortlaut [bvergg2018.86.available]: „Der Unternehmer kann mit allen geeigneten Mitteln den
      Nachweis erbringen, dass ihm für die Ausführung des Auftrages die bei den anderen
      Unternehmern im erforderlichen Ausmaß vorhandenen Mittel auch tatsächlich zur Verfügung
      stehen.“ -/
def capacityAnswers (c : CapacityProof) : List Bool :=
  [decide (c.demanded ≤ c.own + credited (fun o => decide (o.2 = .yes)) c.others),
   decide (c.demanded ≤ c.own + credited (fun o => decide (o.2 ≠ .no)) c.others)]

/-- Jede Beurteilung, die Nachgewiesenes anrechnet und Ausgeschlossenes nicht, liegt zwischen den
    beiden gerechneten Grenzen. -/
theorem credited_between (judge : Nat × Evidence → Bool) (others : List (Nat × Evidence))
    (yes : ∀ o ∈ others, o.2 = .yes → judge o = true) (no : ∀ o ∈ others, o.2 = .no → judge o = false) :
    credited (fun o => decide (o.2 = .yes)) others ≤ credited judge others ∧
      credited judge others ≤ credited (fun o => decide (o.2 ≠ .no)) others := by
  induction others with
  | nil => simp [credited]
  | cons o rest ih =>
    have ih := ih (fun x hx => yes x (List.mem_cons_of_mem _ hx)) (fun x hx => no x (List.mem_cons_of_mem _ hx))
    have hy := yes o (List.mem_cons_self ..)
    have hn := no o (List.mem_cons_self ..)
    obtain ⟨amount, evidence⟩ := o
    simp only [credited]
    cases evidence <;> cases h : judge (amount, _) <;> simp_all <;> omega

/-- Mittel, die nicht zur Verfügung stehen, zählen nicht. -/
theorem unavailable_never_counts (c : CapacityProof) (h : ∀ o ∈ c.others, o.2 = .no) (short : c.own < c.demanded) :
    ∀ x ∈ capacityAnswers c, x = false := by
  have zero : ∀ l : List (Nat × Evidence), (∀ o ∈ l, o.2 = .no) →
      credited (fun o => decide (o.2 = .yes)) l = 0 ∧ credited (fun o => decide (o.2 ≠ .no)) l = 0 := by
    intro l
    induction l with
    | nil => simp [credited]
    | cons o rest ih =>
      intro hl
      have ho := hl o (List.mem_cons_self ..)
      have hr := ih fun x hx => hl x (List.mem_cons_of_mem _ hx)
      have h2 := hr.2
      simp only [ne_eq, decide_not] at h2
      constructor <;> simp [credited, ho, hr.1, h2]
  obtain ⟨z1, z2⟩ := zero c.others h
  intro x hx
  simp only [capacityAnswers, z1, z2, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl <;> simp <;> omega

/-! ### Referenzen -/

/-- Von wem die Leistung stammt. -/
inductive Performer where
  /-- Vom Bieter selbst. -/
  | bidder
  /-- Eigener Anteil an der Leistung einer Arbeitsgemeinschaft. -/
  | ownShare
  /-- Anteil anderer Mitglieder einer früheren Arbeitsgemeinschaft. -/
  | partnersShare
  /-- Von einem anderen Unternehmen, das die Leistung auch jetzt tatsächlich erbringen wird. -/
  | performingOther
  /-- Von einem anderen Unternehmen, das bei der Ausführung nicht mitwirkt. -/
  | idleOther
  deriving DecidableEq, Repr

/-- Fremde Erfahrung zählt nur, wenn das andere Unternehmen die Leistung erbringt; fremde Anteile
    einer Arbeitsgemeinschaft zählen nicht (EuGH C-387/14, Esaprojekt, nach den Erläuterungen zu § 85).

    Wortlaut [bvergg2018.86.experience]: „nur auf die Kapazitäten jener Unternehmer stützen, die
      die Leistung tatsächlich erbringen werden, für die diese Kapazitäten benötigt werden“
    Wortlaut [bvergg2018.85.3.own-share]: „Werden Nachweise über Leistungen vorgelegt, die der
      Unternehmer in Arbeitsgemeinschaften erbracht hat, ist der vom Unternehmer erbrachte
      Leistungsteil anzugeben.“ -/
def Performer.counts : Performer → Bool
  | .bidder | .ownShare | .performingOther => true
  | .partnersShare | .idleOther => false

structure Reference where
  /-- Tag der Fertigstellung. -/
  completed : Date
  performer : Performer := .bidder
  /-- Vergleichbar im Sinn der Ausschreibung. -/
  comparable : Evidence := .yes
  /-- Leistungsempfänger mit Auskunftsperson, Wert, Zeit und Ort, ordnungsgemäße Ausführung. -/
  complete : Bool := true
  deriving DecidableEq, Repr

inductive ContractType where
  | supplies | works | services
  deriving DecidableEq, Repr

/-- Gesetzlicher Zeitraum in Jahren.

    Wortlaut [bvergg2018.anl11.1.z1.supplies]: „Referenzen über die wesentlichen, in den letzten
      drei Jahren erbrachten Lieferungen“
    Wortlaut [bvergg2018.anl11.2.z1.works]: „Referenzen über die wesentlichen, in den letzten
      fünf Jahren erbrachten Bauleistungen“
    Wortlaut [bvergg2018.anl11.3.z1.services]: „Referenzen über die wesentlichen, in den letzten
      drei Jahren erbrachten Dienstleistungen“ -/
def ContractType.years : ContractType → Nat
  | .works => 5
  | .supplies | .services => 3

structure ReferenceProof where
  type : ContractType
  /-- Längerer Zeitraum in Jahren, den die Ausschreibung zulässt. -/
  extended : Option Nat := none
  /-- Tag, von dem zurückgerechnet wird, etwa die Angebotsöffnung. -/
  day : Date
  required : Nat
  references : List Reference
  deriving DecidableEq, Repr

def ReferenceProof.months (p : ReferenceProof) : Nat := 12 * max p.type.years (p.extended.getD 0)

/-- Zählt die Referenz? Maßgeblich ist die Fertigstellung (so BVwG 21.8.2026, W279 2339150-2, zu
    einer Ausschreibung, die das festlegt).

    Wortlaut [bvergg2018.85.2.details]: „Nachweise über erbrachte Leistungen (Referenzen) müssen
      jedenfalls folgende Angaben enthalten“ -/
def referenceCounts (p : ReferenceProof) (forward : Bool) (comparable : Bool) (r : Reference) : Bool :=
  r.complete && comparable && r.performer.counts && r.completed.le p.day && withinMonths forward p.months p.day r.completed

def referenceTotal (p : ReferenceProof) (forward generous : Bool) : Nat :=
  p.references.countP fun r => referenceCounts p forward (if generous then decide (r.comparable ≠ .no) else decide (r.comparable = .yes)) r

def referenceAnswers (p : ReferenceProof) : List Bool :=
  bools.flatMap fun forward => bools.map fun generous => decide (p.required ≤ referenceTotal p forward generous)

theorem works_longer : ContractType.services.years < ContractType.works.years := by decide

/-- Erfahrung aus fremder Hand zählt nie, gleich wie jung und vergleichbar sie ist. -/
theorem borrowed_paper_never_counts (p : ReferenceProof) (r : Reference)
    (h : r.performer = .partnersShare ∨ r.performer = .idleOther) (forward comparable : Bool) :
    referenceCounts p forward comparable r = false := by
  rcases h with h | h <;> simp [referenceCounts, h, Performer.counts]

/-- Mehr Referenzen vorzulegen schadet nie. -/
theorem more_references_never_hurt (p : ReferenceProof) (extra : Reference) (forward generous : Bool) :
    referenceTotal p forward generous ≤ referenceTotal { p with references := extra :: p.references } forward generous := by
  simp only [referenceTotal, List.countP_cons]
  exact Nat.le_add_right _ _

end Suitability

end BVergG2018
end AustrianLegalLean
