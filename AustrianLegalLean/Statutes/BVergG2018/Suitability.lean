import AustrianLegalLean.Statutes.BVergG2018.Certificates

/-!
§§ 78, 80, 87 und 109 BVergG 2018 – strittige Punkte der Eignungsprüfung.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026. Die herangezogenen Stellen der
§§ 78 und 80 lauteten bis 28.2.2026 gleich; die §§ 87 und 109 gelten seit 21.8.2018 unverändert.

Sieben Fragen, die bei der Prüfung von Angeboten strittig sind, jede mit Ja oder Nein zu
beantworten. Zu jeder werden alle Antworten gesammelt, die nach Beleglage und Lesart möglich
sind. Stimmen sie überein, ist das Ergebnis sicher, sonst offen.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Suitability

open Certificates (CertificateCase withinMonths)

/-! ### Nachweis mit zwei Daten -/

/-- Alle Ergebnisse der Datumsprüfung; leer, wenn der Fall nicht auswertbar ist. -/
def dateAnswers (c : CertificateCase) : List Bool :=
  if c.usable then (Certificates.situations c).map fun s => Certificates.fits s.1 s.2 else []

/-- Trägt ein Nachweis ein Ausstellungsdatum und eine spätere Signatur, sagt das Gesetz nicht,
    welches Datum zählt (Review-Bogen L23). Beide werden geprüft. -/
def evidenceAnswers (c : CertificateCase) : Option Date → List Bool
  | none => dateAnswers c
  | some signed =>
    let bySignature := dateAnswers { c with issued := some signed }
    if (dateAnswers c).isEmpty || bySignature.isEmpty then [] else dateAnswers c ++ bySignature

/-! ### Für wen ein Strafregisterauszug nötig ist -/

inductive Role where
  /-- Geschäftsführung, Vorstand. -/
  | manager
  | supervisoryBoard
  /-- Prokura. -/
  | procuration
  /-- Handlungsvollmacht oder andere rechtsgeschäftliche Vollmacht. -/
  | otherAttorney
  /-- Gesellschafter mit beherrschendem Einfluss, ohne Organstellung. -/
  | controllingOwner
  /-- Am maßgeblichen Tag nicht mehr in einer dieser Funktionen. -/
  | former
  deriving DecidableEq, Repr

/-- Für wen die Ausschreibung den Nachweis verlangt. -/
inductive Demand where
  /-- Verweis auf § 78 oder Wortlaut des Gesetzes. -/
  | statutory
  /-- „in der Geschäftsführung tätige Personen“. -/
  | activeInManagement
  /-- Ausdrücklich nur die Geschäftsführung. -/
  | managersOnly
  deriving DecidableEq, Repr

/-- Ist für die Person ein Nachweis vorzulegen? `wide` legt offene Begriffe weit aus: Vollmacht
    und Beteiligung geben „Befugnisse“ im Unternehmen, und „in der Geschäftsführung tätig“ meint
    denselben Kreis wie § 78 Abs. 2 Z 1 (Review-Bogen L24).

    Wortlaut [bvergg2018.78.2.z1.persons]: „die Voraussetzung des Abs. 1 Z 1 in Bezug auf eine
      Person erfüllt ist, die Mitglied im Verwaltungs-, Leitungs- oder Aufsichtsorgan des
      Unternehmers ist oder die darin Vertretungs-, Entscheidungs- oder Kontrollbefugnisse hat“ -/
def certificateNeeded (demand : Demand) (wide : Bool) : Role → Bool
  | .manager => true
  | .former => false
  | .procuration => demand != .managersOnly
  | .supervisoryBoard => demand == .statutory || (demand == .activeInManagement && wide)
  | .otherAttorney | .controllingOwner => demand != .managersOnly && wide

/-- Für Prokuristen ist der Nachweis nur dann nicht nötig, wenn die Ausschreibung ihn
    ausdrücklich auf die Geschäftsführung beschränkt (VwGH 12.9.2016, Ra 2015/04/0081, zu „in der
    Geschäftsführung tätig“). -/
theorem procuration_iff (demand : Demand) (wide : Bool) :
    certificateNeeded demand wide .procuration = true ↔ demand ≠ .managersOnly := by
  cases demand <;> simp [certificateNeeded]

theorem former_never_needed (demand : Demand) (wide : Bool) : certificateNeeded demand wide .former = false := rfl

/-! ### Rückstände bei Abgaben und Beiträgen -/

structure Arrears where
  /-- Fälliger Rückstand in Cent. -/
  cents : Nat
  /-- Der Rückstand ist der des Bieters, nicht der eines anderen Unternehmens. -/
  own : Bool
  /-- Rechtskräftig festgestellt oder auf andere geeignete Weise nachgewiesen. -/
  established : Bool
  /-- Bezahlt oder verbindlich vereinbart. -/
  settled : Bool
  /-- Geringfügig nach den Umständen des Unternehmens. -/
  minor : Bool
  /-- Ausschluss aus anderen Gründen offensichtlich unverhältnismäßig. -/
  disproportionate : Bool
  deriving DecidableEq, Repr

/-- Muss wegen eines Rückstands ausgeschlossen werden? Die Ausnahme nach § 78 Abs. 5 bleibt außer
    Betracht.

    Wortlaut [bvergg2018.78.1.z6.arrears]: „der Unternehmer seine Verpflichtungen zur Entrichtung
      der Sozialversicherungsbeiträge oder der Steuern und Abgaben in Österreich oder nach den
      Vorschriften des Landes, in dem er seinen Sitz hat, nicht erfüllt hat“
    Wortlaut [bvergg2018.78.4.refrain]: „Der öffentliche Auftraggeber hat von einem Ausschluss
      gemäß Abs. 1 Z 6 Abstand zu nehmen, wenn“
    Wortlaut [bvergg2018.78.4.z1.settled]: „er festgestellt hat, dass der Unternehmer seinen
      Verpflichtungen zur Entrichtung der Sozialversicherungsbeiträge oder der Steuern und Abgaben
      dadurch nachgekommen ist, dass er die Zahlung vorgenommen oder eine verbindliche
      Vereinbarung im Hinblick auf die Entrichtung“
    Wortlaut [bvergg2018.78.4.z2.minor]: „nur ein geringfügiger Rückstand hinsichtlich der
      Sozialversicherungsbeiträge oder der Steuern und Abgaben besteht“
    Wortlaut [bvergg2018.78.4.z3.disproportionate]: „der Ausschluss aus anderen Gründen
      offensichtlich unverhältnismäßig wäre“ -/
def mustExclude (a : Arrears) : Bool :=
  0 < a.cents && a.own && a.established && !(a.settled || a.minor || a.disproportionate)

/-- Kein fester Betrag gibt § 78 Abs. 4 wieder: Zu jeder Regel, die nur auf die Höhe schaut, gibt
    es einen Rückstand, den sie falsch beurteilt. -/
theorem no_fixed_amount (rule : Nat → Bool) : ∃ a : Arrears, 0 < a.cents ∧ mustExclude a ≠ rule a.cents := by
  refine ⟨⟨10000, true, true, false, rule 10000, false⟩, Nat.succ_pos _, ?_⟩
  cases h : rule 10000 <;> simp [mustExclude, h]

theorem settled_never_excluded (a : Arrears) (h : a.settled = true) : mustExclude a = false := by
  simp [mustExclude, h]

theorem minor_never_excluded (a : Arrears) (h : a.minor = true) : mustExclude a = false := by
  simp [mustExclude, h]

theorem foreign_never_excluded (a : Arrears) (h : a.own = false) : mustExclude a = false := by
  simp [mustExclude, h]

/-! ### Nachweis aus einer Datenbank -/

/-- Muss der Bieter den Nachweis selbst vorlegen?

    Wortlaut [bvergg2018.80.5.database]: „Der Unternehmer muss jene Nachweise nicht vorlegen, die
      der öffentliche Auftraggeber direkt über eine für den öffentlichen Auftraggeber kostenlos
      zugängliche Datenbank erhalten kann.“
    Wortlaut [bvergg2018.80.5.consent]: „Enthält ein auf diese Weise verfügbarer Nachweis
      personenbezogene Daten, muss der Unternehmer der Verwendung seiner Daten zugestimmt haben.“ -/
def mustSubmit (free personal consent : Bool) : Bool := !(free && (!personal || consent))

theorem free_database_waives : mustSubmit true false false = false := rfl

theorem no_access_must_submit (personal consent : Bool) : mustSubmit false personal consent = true := rfl

/-! ### Datenblätter und Zertifikate -/

structure ProductDocument where
  issued : Date
  /-- Letzter Tag der Gültigkeit laut Zertifikat; `none`, wenn unbefristet (Datenblatt). -/
  validUntil : Option Date := none
  /-- Tag, an dem die Unterlage gelten muss, etwa die Angebotsöffnung. -/
  day : Date
  /-- Die Unterlage beschreibt genau die angebotene Leistung oder das zertifizierte Unternehmen
      in der angebotenen Ausführung. -/
  matching : Evidence := .yes
  /-- Höchstalter in Monaten, das die Ausschreibung für „Nachweise“ festlegt. -/
  limit : Option Nat := none
  /-- Dieses Höchstalter gilt auch für diese Unterlage. -/
  limitApplies : Evidence := .yes
  deriving DecidableEq, Repr

/-- Weder § 87 noch § 109 nennt ein Alter. Es zählt, ob die Unterlage zutrifft und noch gilt; ein
    Höchstalter kommt nur aus der Ausschreibung.

    Wortlaut [bvergg2018.87.1.quality]: „so hat er auf Qualitätssicherungssysteme Bezug zu nehmen,
      die den einschlägigen europäischen Normen genügen und von akkreditierten Stellen
      zertifiziert sind“
    Wortlaut [bvergg2018.109.1.certificates]: „die Vorlage eines Testberichtes einer
      Konformitätsbewertungsstelle oder einer von dieser ausgegebenen Zertifizierung als Nachweis
      für die Übereinstimmung mit den technischen Spezifikationen“ -/
def documentCurrent (d : ProductDocument) (matching limitApplies forward : Bool) : Bool :=
  matching && d.validUntil.all d.day.le &&
    (!limitApplies || d.limit.all fun months => withinMonths forward months d.day d.issued)

/-- Ein abgelaufenes Zertifikat genügt nie. -/
theorem expired_never_current (d : ProductDocument) (until_ : Date) (h : d.validUntil = some until_)
    (expired : d.day.le until_ = false) (m l f : Bool) : documentCurrent d m l f = false := by
  simp [documentCurrent, h, expired]

/-- Ohne Höchstalter in der Ausschreibung ist das Ausstellungsdatum ohne Belang. -/
theorem age_irrelevant_without_limit (d : ProductDocument) (h : d.limit = none) (other : Date) (m l f : Bool) :
    documentCurrent { d with issued := other } m l f = documentCurrent d m l f := by
  simp [documentCurrent, h]

/-! ### Aufrechte Versicherung -/

/-- Besteht am Tag `day` Versicherungsschutz? Dass eine Prämie offen ist, beendet ihn noch nicht:
    `released` heißt, der Versicherer ist wegen Zahlungsverzugs leistungsfrei. Bei Folgeprämien
    setzt das eine schriftliche Mahnung mit mindestens zwei Wochen Frist und Rechtsfolgenbelehrung
    voraus (§ 39 VersVG), bei der ersten Prämie den Ablauf der Frist des § 38 VersVG
    (Review-Bogen L29; das VersVG ist gelesen, aber nicht archiviert). -/
def insured (start : Date) (end_ : Option Date) (day : Date) (released : Bool) : Bool :=
  start.le day && end_.all day.le && !released

theorem expired_never_insured (start end_ day : Date) (h : day.le end_ = false) (released : Bool) :
    insured start (some end_) day released = false := by
  simp [insured, h]

/-- Innerhalb der Laufzeit kommt es nur noch auf die Leistungsfreiheit an. -/
theorem insured_within_term (start end_ day : Date) (h1 : start.le day = true) (h2 : day.le end_ = true)
    (released : Bool) : insured start (some end_) day released = !released := by
  simp [insured, h1, h2]

/-! ### Fragen und Auswertung -/

inductive Question where
  /-- Ist der Nachweis nach seinem Datum verwendbar? -/
  | evidence (c : CertificateCase) (signedOn : Option Date)
  /-- Ist für diese Person ein Strafregisterauszug nötig? -/
  | person (role : Role) (demand : Demand)
  /-- Muss wegen eines Rückstands ausgeschlossen werden? -/
  | arrears (cents : Nat) (own established settled minor disproportionate : Evidence)
  /-- Ist die Mindestsumme erreicht? Nennt die Ausschreibung mehrere, zählt jede als Lesart
      (Review-Bogen L26). -/
  | minimum (demanded : List Nat) (offered : Nat)
  /-- Muss der Bieter den Nachweis selbst vorlegen? -/
  | database (free : Evidence) (personal : Bool) (consent : Evidence)
  /-- Ist das Datenblatt oder Zertifikat aktuell? -/
  | product (d : ProductDocument)
  /-- Ist nachgewiesen, dass die Versicherung am maßgeblichen Tag aufrecht ist? -/
  | insurance (start : Date) (end_ : Option Date) (day : Date) (released : Evidence)
  deriving DecidableEq, Repr

private def both : List Bool := [false, true]

/-- Alle Antworten, die nach Beleglage und Lesart möglich sind. -/
def answers : Question → List Bool
  | .evidence c signedOn => evidenceAnswers c signedOn
  | .person role demand => both.map fun wide => certificateNeeded demand wide role
  | .arrears cents own established settled minor disproportionate =>
    own.options.flatMap fun o => established.options.flatMap fun e => settled.options.flatMap fun s =>
      minor.options.flatMap fun m => disproportionate.options.map fun d => mustExclude ⟨cents, o, e, s, m, d⟩
  | .minimum demanded offered => demanded.map fun least => decide (least ≤ offered)
  | .database free personal consent =>
    free.options.flatMap fun f => consent.options.map fun c => mustSubmit f personal c
  | .product d =>
    d.matching.options.flatMap fun m => d.limitApplies.options.flatMap fun l => both.map fun f => documentCurrent d m l f
  | .insurance start end_ day released => released.options.map fun x => insured start end_ day x

private def doubt (e : Evidence) (text : String) : List String := if e.settled then [] else [text]

/-- Worauf es bei einem offenen Ergebnis ankommt. -/
def openPoints : Question → List String
  | .evidence c none => if c.usable then Certificates.openPoints c else c.defects
  | .evidence c (some signed) =>
    let other := { c with issued := some signed }
    if !c.usable then c.defects else if !other.usable then other.defects
    else (if dateAnswers c != dateAnswers other then ["ob das Datum der Ausstellung oder der Signatur zählt"] else []) ++
      (Certificates.openPoints c ++ Certificates.openPoints other).eraseDups
  | .person _ .activeInManagement => ["ob „in der Geschäftsführung tätig“ so weit reicht wie § 78 Abs. 2 Z 1"]
  | .person _ _ => ["ob Vollmacht oder Beteiligung „Vertretungs-, Entscheidungs- oder Kontrollbefugnisse“ gibt"]
  | .arrears _ own established settled minor disproportionate =>
    doubt own "ob der Rückstand den Bieter betrifft" ++ doubt established "ob der Rückstand nachgewiesen ist" ++
    doubt settled "ob bezahlt oder eine Vereinbarung geschlossen wurde" ++
    doubt minor "ob der Rückstand für dieses Unternehmen geringfügig ist" ++
    doubt disproportionate "ob der Ausschluss offensichtlich unverhältnismäßig wäre"
  | .minimum _ _ => ["welche der widersprüchlichen Mindestsummen gilt"]
  | .database free personal consent =>
    doubt free "ob der Auftraggeber die Datenbank direkt und kostenlos abfragen kann" ++
    (if personal then doubt consent "ob der Verwendung personenbezogener Daten zugestimmt wurde" else [])
  | .product d =>
    doubt d.matching "ob die Unterlage die angebotene Ausführung beschreibt" ++
    doubt d.limitApplies "ob das Höchstalter der Ausschreibung auch für diese Unterlage gilt"
  | .insurance _ _ _ released => doubt released "ob der Versicherer wegen offener Prämien leistungsfrei ist"

def assess (q : Question) : Finding Bool :=
  if (answers q).isEmpty then .open (String.intercalate "; " (openPoints q))
  else if (answers q).all (· == true) then .certain true
  else if (answers q).all (· == false) then .certain false
  else .open (String.intercalate "; " (openPoints q))

/-- Ein sicheres Ergebnis gilt nach jeder Beleglage und jeder Lesart. -/
theorem assess_sound (q : Question) {b : Bool} (finding : assess q = .certain b) : ∀ x ∈ answers q, x = b := by
  intro x hx
  simp only [assess] at finding
  split at finding
  · simp at finding
  split at finding
  · rename_i all
    cases finding
    simpa using (List.all_eq_true.mp all) x hx
  split at finding
  · rename_i all
    cases finding
    simpa using (List.all_eq_true.mp all) x hx
  · simp at finding

/-- „Offen“ ist nie zu vorsichtig: Beide Antworten sind möglich. -/
theorem assess_open_witness (q : Question) (some : answers q ≠ []) {reason : String}
    (finding : assess q = .open reason) : true ∈ answers q ∧ false ∈ answers q := by
  simp only [assess] at finding
  split at finding
  · simp_all
  split at finding
  · simp at finding
  rename_i notAll
  split at finding
  · simp at finding
  rename_i notNone
  simp only [List.all_eq_true, Classical.not_forall] at notAll notNone
  obtain ⟨s, hs, es⟩ := notAll
  obtain ⟨t, ht, et⟩ := notNone
  have hs' : s = false := by simpa using es
  have ht' : t = true := by simpa using et
  exact ⟨ht' ▸ ht, hs' ▸ hs⟩

/-- Eine einzige verneinende Antwort schließt ein sicheres Ja aus. -/
theorem not_certain_of_mem {q : Question} (h : false ∈ answers q) : assess q ≠ .certain true :=
  fun finding => Bool.noConfusion (assess_sound q finding false h)

/-- In vor dem 1.3.2026 eingeleiteten Verfahren ist ein nach dem maßgeblichen Ereignis
    ausgestellter Nachweis des Bieters nie sicher verwendbar, auch nicht nach Aufforderung zur
    Nachreichung: Die strenge Lesart lehnt ihn immer ab (Review-Bogen L19). -/
theorem late_old_law_never_certain (c : CertificateCase) (issued : Date) (hi : c.issued = some issued)
    (old : Certificates.newLaw c.initiatedOn = false)
    (bidder : Certificates.statutoryMonths c.kind c.procedure = none)
    (late : issued.le c.eventOn = false) : assess (.evidence c none) ≠ .certain true := by
  intro finding
  have usable : c.usable = true := by
    cases h : c.usable with
    | true => rfl
    | false => simp [assess, answers, evidenceAnswers, dateAnswers, h] at finding
  have opts : ∀ e : Evidence, ∃ b, b ∈ e.options := by
    intro e
    cases e <;> simp [Evidence.options]
  obtain ⟨a, ha⟩ := opts c.covers
  obtain ⟨n, hn⟩ := opts c.newest
  obtain ⟨t, ht⟩ := opts c.accurate
  have decisive : c.decisive = c.eventOn := Certificates.old_law_never_deferred old _ _ _ _
  let r : Certificates.Reading := ⟨false, .eligibility, false, false⟩
  let f : Certificates.Facts :=
    { kind := c.kind, procedure := c.procedure, issued, decisive := c.decisive,
      checkedOn := c.checkedOn.getD c.decisive, awardOn := c.awardOn.getD c.decisive,
      limit := c.limit, limitOn := c.limitOn.getD c.decisive, covers := a, newest := n, accurate := t }
  have mem : f ∈ Certificates.completions c := by
    simp only [Certificates.completions, List.mem_flatMap, List.mem_map]
    exact ⟨issued, by simp [hi], a, ha, n, hn, t, ht, rfl⟩
  have fails : Certificates.fits f r = false := by
    have l : f.issued.le f.decisive = false := by rw [show f.decisive = c.eventOn from decisive]; exact late
    have b : Certificates.statutoryMonths f.kind f.procedure = none := bidder
    simp [Certificates.fits, Certificates.grounds, b, l, r]
  refine not_certain_of_mem ?_ finding
  simp only [answers, evidenceAnswers, dateAnswers, usable, if_true, List.mem_map]
  exact ⟨(f, r), Certificates.mem_situations mem r, fails⟩

/-- Eine spätere Signatur heilt nichts mit Sicherheit: Ist der Nachweis nach seinem
    Ausstellungsdatum nicht sicher verwendbar, ist er es auch mit der Signatur nicht. -/
theorem signature_never_cures (c : CertificateCase) (signedOn : Date) (h : false ∈ dateAnswers c) :
    assess (.evidence c (some signedOn)) ≠ .certain true := by
  intro finding
  cases e : (dateAnswers { c with issued := some signedOn }).isEmpty with
  | true => simp [assess, answers, evidenceAnswers, e] at finding
  | false =>
    refine not_certain_of_mem ?_ finding
    have full : (dateAnswers c).isEmpty = false := by
      cases l : dateAnswers c with
      | nil => simp [l] at h
      | cons => rfl
    simp only [answers, evidenceAnswers, full, e, Bool.or_self, Bool.false_eq_true, if_false]
    exact List.mem_append_left _ h

/-- Zwischen zwei widersprüchlichen Mindestsummen bleibt das Ergebnis offen. -/
theorem between_demands_open (low high offered : Nat) (h1 : low ≤ offered) (h2 : offered < high) :
    assess (.minimum [low, high] offered) = .open "welche der widersprüchlichen Mindestsummen gilt" := by
  have : ¬ high ≤ offered := by omega
  simp [assess, answers, openPoints, h1, this, String.intercalate, String.intercalate.go]

/-- Wer jede genannte Mindestsumme erreicht, erfüllt die Anforderung nach jeder Lesart. -/
theorem all_demands_met (demanded : List Nat) (offered : Nat) (h : ∀ d ∈ demanded, d ≤ offered) :
    ∀ x ∈ answers (.minimum demanded offered), x = true := by
  intro x hx
  simp only [answers, List.mem_map] at hx
  obtain ⟨d, hd, rfl⟩ := hx
  simpa using h d hd

structure SuitabilityCase where
  id : String
  description : String
  question : Question
  deriving DecidableEq, Repr

private def evidenceCase (kind : Certificates.Kind) (initiatedOn eventOn : Date) (later : Option Date) (issued : Date)
    (covers : Evidence) (limit : Option Nat := some 3) : CertificateCase :=
  { id := "", description := "", kind, initiatedOn, eventOn, laterOn := later, issued := some issued, limit, covers }

private def d2025 : Date := ⟨2025, 8, 1⟩
private def open2025 : Date := ⟨2025, 10, 15⟩

/-- Erfundene Beispiele zu Streitfragen aus der Prüfpraxis. -/
def suitabilityCases : List SuitabilityCase :=
  [ { id := "E-N-spät", description := "Verfahren aus 2025. Strafregisterbescheinigung sechs Tage nach der Angebotsöffnung ausgestellt und fristgerecht nachgereicht; was sie über den Tag der Öffnung aussagt, ist ungeklärt.",
      question := .evidence (evidenceCase .criminalRecord d2025 open2025 none ⟨2025, 10, 21⟩ .unknown) none },
    { id := "E-N-spät-ohne", description := "Wie zuvor, eine Bankerklärung, die über den Tag der Öffnung nichts aussagt.",
      question := .evidence (evidenceCase .capacity d2025 open2025 none ⟨2025, 10, 21⟩ .no) none },
    { id := "E-N-spät-Inhalt", description := "Wie zuvor, eine Versicherungsbestätigung, die Deckung seit Jahresbeginn bestätigt.",
      question := .evidence (evidenceCase .capacity d2025 open2025 none ⟨2025, 10, 21⟩ .yes) none },
    { id := "E-N-spät-neu", description := "Derselbe Ablauf in einem ab 1.3.2026 eingeleiteten Verfahren, ausgestellt innerhalb der gesetzten Frist.",
      question := .evidence (evidenceCase .criminalRecord ⟨2026, 8, 3⟩ ⟨2026, 10, 15⟩ (some ⟨2026, 10, 28⟩) ⟨2026, 10, 21⟩ .unknown) none },
    { id := "E-N-Signatur-nach", description := "Verfahren aus 2025, Höchstalter drei Monate. Bestätigung vom 5.8.2024, elektronisch signiert erst nach der Angebotsöffnung; ihr Inhalt deckt den Tag der Öffnung ab.",
      question := .evidence (evidenceCase .capacity d2025 open2025 none ⟨2024, 8, 5⟩ .yes) (some ⟨2025, 10, 20⟩) },
    { id := "E-N-Signatur-nach-ohne", description := "Wie zuvor, ohne Aussage über den Tag der Öffnung.",
      question := .evidence (evidenceCase .capacity d2025 open2025 none ⟨2024, 8, 5⟩ .no) (some ⟨2025, 10, 20⟩) },
    { id := "E-N-Signatur-vor", description := "Wie zuvor, signiert zwei Wochen vor der Angebotsöffnung.",
      question := .evidence (evidenceCase .capacity d2025 open2025 none ⟨2024, 8, 5⟩ .no) (some ⟨2025, 10, 1⟩) },
    { id := "E-P-Geschäftsführung", description := "Geschäftsführerin; die Ausschreibung verweist auf § 78.",
      question := .person .manager .statutory },
    { id := "E-P-Prokura", description := "Prokurist; die Ausschreibung verweist auf § 78.",
      question := .person .procuration .statutory },
    { id := "E-P-Prokura-tätig", description := "Prokurist; die Ausschreibung verlangt den Nachweis für alle „in der Geschäftsführung tätigen“ Personen.",
      question := .person .procuration .activeInManagement },
    { id := "E-P-Prokura-nur", description := "Prokurist; die Ausschreibung verlangt den Nachweis ausdrücklich nur für die Geschäftsführung.",
      question := .person .procuration .managersOnly },
    { id := "E-P-ausgeschieden", description := "Frühere Geschäftsführerin, vor Jahren im Firmenbuch gelöscht.",
      question := .person .former .statutory },
    { id := "E-P-Aufsichtsrat", description := "Mitglied des Aufsichtsrats; die Ausschreibung verweist auf § 78.",
      question := .person .supervisoryBoard .statutory },
    { id := "E-P-Aufsichtsrat-tätig", description := "Mitglied des Aufsichtsrats; verlangt ist der Nachweis für alle „in der Geschäftsführung tätigen“ Personen.",
      question := .person .supervisoryBoard .activeInManagement },
    { id := "E-P-Vollmacht", description := "Angestellte mit Handlungsvollmacht; die Ausschreibung verweist auf § 78.",
      question := .person .otherAttorney .statutory },
    { id := "E-R-null", description := "Das Abgabenkonto ist ausgeglichen.",
      question := .arrears 0 .yes .yes .no .no .no },
    { id := "E-R-Cent", description := "Rückstand von zwei Cent, als geringfügig beurteilt.",
      question := .arrears 2 .yes .yes .no .yes .no },
    { id := "E-R-klein", description := "Rückstand von 95 Euro; ob er geringfügig ist, hat noch niemand beurteilt.",
      question := .arrears 9500 .yes .yes .no .unknown .no },
    { id := "E-R-Raten", description := "Rückstand von 40.000 Euro, das Finanzamt hat Raten bewilligt.",
      question := .arrears 4000000 .yes .yes .yes .no .no },
    { id := "E-R-hoch", description := "Rückstand von 40.000 Euro ohne Vereinbarung, für dieses Unternehmen nicht geringfügig.",
      question := .arrears 4000000 .yes .yes .no .no .no },
    { id := "E-R-fremd", description := "Der Rückstand auf dem vorgelegten Kontoauszug betrifft ein anderes Unternehmen.",
      question := .arrears 9500 .no .yes .no .no .no },
    { id := "E-M-unter", description := "Die Ausschreibung nennt als Deckungssumme an einer Stelle 500.000, an einer anderen 1.500.000 Euro; versichert sind 400.000 Euro.",
      question := .minimum [500000, 1500000] 400000 },
    { id := "E-M-zwischen", description := "Wie zuvor, versichert ist 1.000.000 Euro.",
      question := .minimum [500000, 1500000] 1000000 },
    { id := "E-M-über", description := "Wie zuvor, versichert sind 1.500.000 Euro.",
      question := .minimum [500000, 1500000] 1500000 },
    { id := "E-D-Insolvenz", description := "Eine GmbH legt keinen Auszug aus der Insolvenzdatei vor; die Datei ist für den Auftraggeber kostenlos abrufbar.",
      question := .database .yes false .no },
    { id := "E-D-Insolvenz-Person", description := "Wie zuvor, der Bieter ist eine natürliche Person; ob sie der Abfrage zugestimmt hat, ist ungeklärt.",
      question := .database .yes true .unknown },
    { id := "E-D-Firmenbuch", description := "Eine GmbH legt keinen Firmenbuchauszug vor; ob der Auftraggeber das Firmenbuch kostenlos abfragen kann, ist ungeklärt.",
      question := .database .unknown false .no },
    { id := "E-D-Strafregister", description := "Es fehlt eine Strafregisterbescheinigung; der Auftraggeber hat keinen direkten Zugriff.",
      question := .database .no true .yes },
    { id := "E-Z-Datenblatt", description := "Produktdatenblatt, zwei Jahre alt, beschreibt das angebotene Modell; die Ausschreibung nennt kein Höchstalter.",
      question := .product { issued := ⟨2024, 10, 1⟩, day := ⟨2026, 10, 15⟩ } },
    { id := "E-Z-Datenblatt-Klausel", description := "Wie zuvor; im Kapitel über die Eignung steht, „sämtliche geforderten Nachweise“ dürften nicht älter als drei Monate sein.",
      question := .product { issued := ⟨2024, 10, 1⟩, day := ⟨2026, 10, 15⟩, limit := some 3, limitApplies := .unknown } },
    { id := "E-Z-Datenblatt-Modell", description := "Datenblatt vom Vormonat, beschreibt aber das Vorgängermodell.",
      question := .product { issued := ⟨2026, 9, 15⟩, day := ⟨2026, 10, 15⟩, matching := .no } },
    { id := "E-Z-Zertifikat", description := "Zertifikat über ein Qualitätsmanagementsystem, vor zweieinhalb Jahren ausgestellt, am Tag der Öffnung noch gültig.",
      question := .product { issued := ⟨2024, 4, 15⟩, validUntil := some ⟨2027, 4, 14⟩, day := ⟨2026, 10, 15⟩ } },
    { id := "E-Z-Zertifikat-letzter", description := "Wie zuvor, der Tag der Öffnung ist der letzte Tag der Gültigkeit.",
      question := .product { issued := ⟨2023, 10, 16⟩, validUntil := some ⟨2026, 10, 15⟩, day := ⟨2026, 10, 15⟩ } },
    { id := "E-Z-Zertifikat-abgelaufen", description := "Wie zuvor, am Tag vor der Öffnung abgelaufen.",
      question := .product { issued := ⟨2023, 10, 15⟩, validUntil := some ⟨2026, 10, 14⟩, day := ⟨2026, 10, 15⟩ } },
    { id := "E-V-Bestätigung", description := "Bestätigung des Versicherers: aufrechter Schutz am Tag der Angebotsöffnung, keine Prämie offen.",
      question := .insurance ⟨2026, 1, 1⟩ (some ⟨2026, 12, 31⟩) ⟨2026, 10, 15⟩ .no },
    { id := "E-V-Polizze", description := "Nur die Polizze liegt vor, ihre Laufzeit umfasst den Tag; über die Prämien ist nichts bekannt.",
      question := .insurance ⟨2026, 1, 1⟩ (some ⟨2026, 12, 31⟩) ⟨2026, 10, 15⟩ .unknown },
    { id := "E-V-Folgeprämie", description := "Polizze wie zuvor; eine Folgeprämie ist offen, der Versicherer hat noch nicht gemahnt.",
      question := .insurance ⟨2026, 1, 1⟩ (some ⟨2026, 12, 31⟩) ⟨2026, 10, 15⟩ .no },
    { id := "E-V-gemahnt", description := "Wie zuvor, wirksam gemahnt; die Frist ist vor der Angebotsöffnung ohne Zahlung abgelaufen.",
      question := .insurance ⟨2026, 1, 1⟩ (some ⟨2026, 12, 31⟩) ⟨2026, 10, 15⟩ .yes },
    { id := "E-V-abgelaufen", description := "Bezahlte Polizze, deren Laufzeit einen Tag vor der Angebotsöffnung geendet hat.",
      question := .insurance ⟨2025, 10, 15⟩ (some ⟨2026, 10, 14⟩) ⟨2026, 10, 15⟩ .no } ]

namespace Statement
  def persons := "bvergg2018.78.2.z1.persons"
  def arrears := "bvergg2018.78.1.z6.arrears"
  def refrain := "bvergg2018.78.4.refrain"
  def settled := "bvergg2018.78.4.z1.settled"
  def minor := "bvergg2018.78.4.z2.minor"
  def disproportionate := "bvergg2018.78.4.z3.disproportionate"
  def database := "bvergg2018.80.5.database"
  def consent := "bvergg2018.80.5.consent"
  def quality := "bvergg2018.87.1.quality"
  def certificates := "bvergg2018.109.1.certificates"
end Statement

def allStatements : List String :=
  [Statement.persons, Statement.arrears, Statement.refrain, Statement.settled, Statement.minor,
   Statement.disproportionate, Statement.database, Statement.consent, Statement.quality, Statement.certificates]

/-- Quellen einer Frage; für widersprüchliche Mindestsummen und die
    aufrechte Versicherung ist keine Stelle archiviert. -/
def Question.sources : Question → List String
  | .evidence c _ => Certificates.certificateSources c
  | .person _ _ => [Statement.persons]
  | .arrears .. => [Statement.arrears, Statement.refrain, Statement.settled, Statement.minor, Statement.disproportionate]
  | .minimum _ _ | .insurance .. => []
  | .database _ personal _ => Statement.database :: (if personal then [Statement.consent] else [])
  | .product d => [if d.validUntil.isSome then Statement.quality else Statement.certificates]

/-- Aus Gesetzestext und Lesarten abgeleitete Erwartungen, offene Ergebnisse ohne ihre Benennung. -/
def suitabilityExpected : List (Finding Bool) :=
  [.open "", .certain false, .open "", .certain true, .open "", .certain false, .open "",
   .certain true, .certain true, .certain true, .certain false, .certain false, .certain true, .open "", .open "",
   .certain false, .certain false, .open "", .certain false, .certain true, .certain false,
   .certain false, .open "", .certain true,
   .certain false, .open "", .open "", .certain true,
   .certain true, .open "", .certain false, .certain true, .certain true, .certain false,
   .certain true, .open "", .certain true, .certain false, .certain false]

theorem suitability_cases_checked :
    (suitabilityCases.map fun c => (assess c.question).replaceOpen) = suitabilityExpected := by
  decide

theorem suitability_cases_ids_unique :
    (suitabilityCases.map (·.id)).eraseDups = suitabilityCases.map (·.id) := by
  decide

end Suitability

end BVergG2018
end AustrianLegalLean
