import AustrianLegalLean.Statutes.BVergG2018.Capacity
import AustrianLegalLean.Statutes.BVergG2018.MunicipalTax
import AustrianLegalLean.Statutes.BVergG2018.Products
import AustrianLegalLean.Statutes.BVergG2018.ProofRoutes
import AustrianLegalLean.Statutes.BVergG2018.Representation

/-!
§§ 2, 20, 78, 80, 85, 86, 87, 106, 109, 125, 127, 135, 138 und 141 sowie Anhänge X und XI BVergG 2018 – strittige Punkte der
Eignungs- und Produktprüfung. Angemessenheit und Leistungsfähigkeit stehen in `Capacity.lean`,
angebotene Produkte in `Products.lean`, andere Nachweiswege in `ProofRoutes.lean`,
die Vertretung bei der Unterschrift in `Representation.lean`.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026. Die herangezogenen Stellen der
§§ 78 und 80 lauteten bis 28.2.2026 gleich; die §§ 87 und 109 gelten seit 21.8.2018 unverändert.

Siebenundzwanzig Fragen, die bei der Prüfung von Angeboten strittig sind, jede mit Ja oder Nein zu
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

/-! ### Wann ein Rückstand geringfügig ist

Das Gesetz nennt keine Grenze. Statt eine zu erfinden, stehen hier drei Maßstäbe aus Quellen
nebeneinander (Review-Bogen L30). Keiner davon ist für § 78 Abs. 4 Z 2 verbindlich. Die
Entscheidungen und § 67b ASVG sind im RIS und auf EUR-Lex gelesen, aber nicht archiviert. -/

/-- Höhe eines Rückstands im Verhältnis zu dem, was das Unternehmen laufend schuldet. -/
structure ArrearsSize where
  /-- Fälliger Rückstand in Cent. -/
  cents : Nat
  /-- Durchschnittlich je Monat geschuldete Beiträge oder Abgaben derselben Art in Cent. -/
  month : Nat
  deriving DecidableEq, Repr

inductive Scale where
  /-- Bis 100 Euro oder bis 5 % des im Zeitraum Geschuldeten: italienische Regel, die der EuGH
      gebilligt hat (10.7.2014, C-358/12). Sie gilt in Österreich nicht unmittelbar; das BVwG hat
      sich daran orientiert (25.7.2014, W187 2008585-2). Zeitraum ist hier der Monat. -/
  | european
  /-- Bis 10 % der Beiträge eines Monats: Bagatellgrenze des § 67b Abs. 1 ASVG für die Liste der
      haftungsfreistellenden Unternehmen, also für einen anderen Zweck. -/
  | socialInsurance
  /-- Alles unter der kleinsten Quote, die ein Gericht als nicht geringfügig beurteilt hat: 9,1 %
      eines Jahres (LVwG Niederösterreich 25.7.2020, LVwG-VG-6/001-2020). Das ist der
      großzügigste Maßstab, der mit dieser Entscheidung noch vereinbar ist. -/
  | decided
  deriving DecidableEq, Repr

def Scale.all : List Scale := [.european, .socialInsurance, .decided]

/-- 9,1 % von zwölf Monaten sind 109,2 % eines Monats. -/
def Scale.within (s : ArrearsSize) : Scale → Bool
  | .european => decide (s.cents ≤ 10000) || decide (20 * s.cents ≤ s.month)
  | .socialInsurance => decide (10 * s.cents ≤ s.month)
  | .decided => decide (1000 * s.cents < 1092 * s.month)

/-- Nach den Erläuterungen zählt auch, ob der Rückstand aus einem laufenden oder eben beendeten
    Zeitraum stammt (`running`). Ob ein alter kleiner Rückstand deshalb nicht mehr geringfügig
    ist, bleibt offen: `periodMatters` ist die strenge Lesart. -/
def minorUnder (size : ArrearsSize) (running : Bool) (scale : Scale) (periodMatters : Bool) : Bool :=
  scale.within size && (!periodMatters || running)

/-- Wird der Rückstand kleiner oder das laufend Geschuldete größer, wird das Urteil nach keinem
    Maßstab strenger. -/
theorem minor_monotone (a b : ArrearsSize) (running : Bool) (scale : Scale) (strict : Bool)
    (h1 : b.cents ≤ a.cents) (h2 : a.month ≤ b.month) (h : minorUnder a running scale strict = true) :
    minorUnder b running scale strict = true := by
  simp only [minorUnder, Bool.and_eq_true] at h ⊢
  refine ⟨?_, h.2⟩
  cases scale <;> simp only [Scale.within, Bool.or_eq_true, decide_eq_true_eq] at h ⊢ <;> omega

/-- Ist der Rückstand der eigene, nachgewiesen, unbezahlt und der Ausschluss sonst
    verhältnismäßig, hängt alles an der Geringfügigkeit. -/
theorem exclusion_iff_not_minor (cents : Nat) (h : 0 < cents) (minor : Bool) :
    mustExclude ⟨cents, true, true, false, minor, false⟩ = !minor := by
  simp [mustExclude, h]

/-- Alle Urteile über die Geringfügigkeit, die nach Beleglage und Maßstab möglich sind. -/
def minorOptions (size : ArrearsSize) (running : Evidence) : List Bool :=
  running.options.flatMap fun r => Scale.all.flatMap fun scale => [false, true].map (minorUnder size r scale)

/-! ### Entscheidung des Prüfers über einen Rückstand

Der Prüfer entscheidet nicht frei. Geprüft werden vier Fehler; ob eine begründete Beurteilung im
offenen Bereich vor Gericht hält, sagt das Modell nicht (Review-Bogen L31). -/

structure Review where
  size : ArrearsSize
  /-- Frage 1 der Erläuterungen: laufender oder eben beendeter Zeitraum? -/
  running : Evidence
  /-- Frage 2 ist in der Begründung beantwortet: wann der Rückstand entstanden ist. -/
  originStated : Bool
  /-- Frage 3 ist in der Begründung beantwortet: Höhe im Verhältnis zum Unternehmen. -/
  proportionStated : Bool
  /-- Die Begründung nennt einen sachlichen Unterschied zu anders beurteilten Bietern. -/
  distinguished : Bool := false
  /-- Urteil des Prüfers: geringfügig? -/
  minor : Bool
  /-- Bezahlt oder verbindlich vereinbart. -/
  settled : Bool := false
  /-- Ausschluss aus anderen Gründen offensichtlich unverhältnismäßig. -/
  disproportionate : Bool := false
  /-- Entscheidung des Prüfers. -/
  excluded : Bool
  deriving DecidableEq, Repr

/-- Alle drei Fragen der Erläuterungen sind beantwortet. -/
def Review.reasoned (r : Review) : Bool := r.running.settled && r.originStated && r.proportionStated

/-- Das Urteil widerspricht jedem Maßstab. -/
def Review.contradicts (r : Review) : Bool := (minorOptions r.size r.running).all (· != r.minor)

/-- Die Maßstäbe lassen beide Urteile zu. -/
def Review.undecided (r : Review) : Bool :=
  (minorOptions r.size r.running).contains true && (minorOptions r.size r.running).contains false

/-- Bei eigenem, nachgewiesenem Rückstand folgt der Ausschluss aus dem Urteil. -/
def Review.consequence (r : Review) : Bool :=
  mustExclude ⟨r.size.cents, true, true, r.settled, r.minor, r.disproportionate⟩

/-- `a` steht nicht schlechter als `b`: Anteil am Monat nicht höher, Zeitraum nicht älter. Der
    Betrag zählt nur bis 100 Euro. -/
def noWorse (a b : Review) : Bool :=
  decide (0 < a.size.month) && decide (a.size.cents * b.size.month ≤ b.size.cents * a.size.month) &&
    (decide (a.size.cents ≤ b.size.cents) || decide (10000 < b.size.cents)) &&
    (a.running == .yes || b.running == .no)

/-- Ein nicht schlechter stehender Bieter ist strenger beurteilt.

    Wortlaut [bvergg2018.20.1.equal-treatment]: „unter Beachtung der unionsrechtlichen Grundsätze
      wie insbesondere der Gleichbehandlung aller Bewerber und Bieter“ -/
def unequal (a b : Review) : Bool :=
  !a.distinguished && ((noWorse a b && b.minor && !a.minor) || (noWorse b a && a.minor && !b.minor))

inductive ReviewDefect where
  | contradictsScales
  | reasonsMissing
  | wrongConsequence
  | unequalTreatment
  deriving DecidableEq, Repr

/-- Fehler einer Entscheidung, verglichen mit den Entscheidungen über andere Bieter desselben
    Verfahrens. Dass der Grund anzugeben ist, sagt das Gesetz für das Ausscheiden; für die
    Annahme verlangen wir ihn ebenso, weil sie sonst nicht nachprüfbar ist.

    Wortlaut [bvergg2018.141.3.reasons]: „Der öffentliche Auftraggeber hat den Bieter vom
      Ausscheiden seines Angebotes unter Angabe des Grundes zu verständigen.“ -/
def reviewDefects (r : Review) (others : List Review) : List ReviewDefect :=
  (if r.contradicts then [.contradictsScales] else []) ++
  (if r.undecided && !r.reasoned then [.reasonsMissing] else []) ++
  (if r.excluded != r.consequence then [.wrongConsequence] else []) ++
  (if others.any (unequal r) then [.unequalTreatment] else [])

theorem reviewDefects_nil {r : Review} {others : List Review} (h : reviewDefects r others = []) :
    r.contradicts = false ∧ (r.undecided = true → r.reasoned = true) ∧ r.excluded = r.consequence ∧
      ∀ o ∈ others, unequal r o = false := by
  simp only [reviewDefects, List.append_eq_nil_iff] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  refine ⟨?_, ?_, ?_, ?_⟩
  · simpa using h1
  · simpa using h2
  · simpa using h3
  · simpa using h4

/-- Kein Ermessen bei der Folge: Eine fehlerfreie Entscheidung schließt genau dann aus, wenn das
    Gesetz es nach dem Urteil verlangt. -/
theorem consequence_bound {r : Review} {others : List Review} (h : reviewDefects r others = []) :
    r.excluded = r.consequence := (reviewDefects_nil h).2.2.1

/-- Wer als geringfügig beurteilt ist, darf nicht ausgeschlossen werden. -/
theorem minor_bars_exclusion {r : Review} {others : List Review} (h : reviewDefects r others = [])
    (minor : r.minor = true) : r.excluded = false := by
  rw [consequence_bound h]
  simp [Review.consequence, mustExclude, minor]

/-- Lassen die Maßstäbe beide Urteile zu, braucht es eine Begründung zu allen drei Fragen. -/
theorem reasons_required {r : Review} {others : List Review} (h : reviewDefects r others = [])
    (open_ : r.undecided = true) : r.reasoned = true := (reviewDefects_nil h).2.1 open_

/-- Spielraum gibt es nur dort: Dann ist mit Begründung und richtiger Folge jedes der beiden
    Urteile ohne erkennbaren Fehler. -/
theorem both_judgements_possible (r : Review) (open_ : r.undecided = true) (reasoned : r.reasoned = true)
    (minor : Bool) :
    reviewDefects { r with minor, excluded := ({ r with minor } : Review).consequence } [] = [] := by
  have o : ({ r with minor, excluded := ({ r with minor } : Review).consequence } : Review).undecided = true := open_
  have q : ({ r with minor, excluded := ({ r with minor } : Review).consequence } : Review).reasoned = true := reasoned
  have c : ({ r with minor, excluded := ({ r with minor } : Review).consequence } : Review).contradicts = false := by
    simp only [Review.undecided, Bool.and_eq_true, List.contains_iff_mem] at open_
    simp only [Review.contradicts, List.all_eq_false]
    cases minor
    · exact ⟨false, open_.2, by simp⟩
    · exact ⟨true, open_.1, by simp⟩
  simp only [reviewDefects, c, q, List.any_nil]
  simp [Review.consequence]

/-- Gleichbehandlung: Ist ein Bieter als geringfügig beurteilt, dann auch jeder, der nicht
    schlechter steht, wenn kein sachlicher Unterschied genannt ist. -/
theorem equal_treatment {r o : Review} {others : List Review} (h : reviewDefects r others = [])
    (mem : o ∈ others) (same : r.distinguished = false) (better : noWorse r o = true) (minor : o.minor = true) :
    r.minor = true := by
  have := (reviewDefects_nil h).2.2.2 o mem
  simp only [unequal, same, better, minor] at this
  simpa using this

private theorem share_transfer {k n a b c d : Nat} (h : k * b ≤ n * d) (r : a * d ≤ b * c) (pos : 0 < d) :
    k * a ≤ n * c := by
  apply Nat.le_of_mul_le_mul_right _ pos
  calc k * a * d = k * (a * d) := Nat.mul_assoc ..
    _ ≤ k * (b * c) := Nat.mul_le_mul_left k r
    _ = k * b * c := (Nat.mul_assoc ..).symm
    _ ≤ n * d * c := Nat.mul_le_mul_right c h
    _ = n * c * d := Nat.mul_right_comm ..

private theorem share_transfer_lt {k n a b c d : Nat} (h : k * b < n * d) (r : a * d ≤ b * c) (pos : 0 < c) :
    k * a < n * c := by
  apply Nat.lt_of_mul_lt_mul_right (a := d)
  calc k * a * d = k * (a * d) := Nat.mul_assoc ..
    _ ≤ k * (b * c) := Nat.mul_le_mul_left k r
    _ = k * b * c := (Nat.mul_assoc ..).symm
    _ < n * d * c := Nat.mul_lt_mul_of_pos_right h pos
    _ = n * c * d := Nat.mul_right_comm ..

/-- Der Vergleich passt zu den Maßstäben: Wer nicht schlechter steht, hält jeden Maßstab ein, den
    der andere einhält. -/
theorem noWorse_within (a b : Review) (h : noWorse a b = true) (scale : Scale)
    (hb : scale.within b.size = true) : scale.within a.size = true := by
  simp only [noWorse, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨pos, ratio⟩, amount⟩, -⟩ := h
  have share : ∀ k, 0 < k → (k * b.size.cents ≤ b.size.month) → k * a.size.cents ≤ a.size.month := by
    intro k kpos hk
    rcases Nat.eq_zero_or_pos b.size.month with zero | bpos
    · have none : b.size.cents = 0 := by
        rcases Nat.eq_zero_or_pos b.size.cents with z | z
        · exact z
        · have := Nat.mul_pos kpos z
          omega
      have : a.size.cents = 0 := by omega
      simp [this]
    · have := share_transfer (k := k) (n := 1) (by omega) ratio bpos
      omega
  cases scale with
  | european =>
    simp only [Scale.within, Bool.or_eq_true, decide_eq_true_eq] at hb ⊢
    rcases hb with hb | hb
    · left; omega
    · right; exact share 20 (by omega) hb
  | socialInsurance =>
    simp only [Scale.within, decide_eq_true_eq] at hb ⊢
    exact share 10 (by omega) hb
  | decided =>
    simp only [Scale.within, decide_eq_true_eq] at hb ⊢
    exact share_transfer_lt hb ratio pos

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

/-! ### Nachweis der verlangten Haftpflichtversicherung -/

/-- Beträge in Euro. -/
structure LiabilityProof where
  start : Date
  /-- Letzter Tag der Laufzeit; `none`, wenn unbefristet. -/
  end_ : Option Date
  /-- Tag, an dem die Eignung vorliegen muss, etwa die Angebotsöffnung. -/
  day : Date
  /-- Versicherungssumme der vorgelegten Versicherung; 0, wenn keine besteht. -/
  sum : Nat
  /-- Von der Ausschreibung verlangte Summe. -/
  demanded : Nat
  /-- Der Versicherer ist wegen Zahlungsverzugs leistungsfrei. -/
  released : Evidence := .no
  /-- Die ausgeschriebene Tätigkeit ist versichert. -/
  covers : Evidence := .yes
  /-- Die Summe steht dem Bieter allein zu, nicht einer Gruppe mitversicherter Unternehmen. -/
  undivided : Evidence := .yes
  /-- Verbindliche Zusage, im Auftragsfall eine Versicherung abzuschließen: Tag und Summe. -/
  commitment : Option (Date × Nat) := none
  /-- Die Ausschreibung lässt eine solche Zusage genügen. -/
  commitmentAllowed : Evidence := .no
  /-- Der Bieter ist zur Aufklärung aufgefordert worden, und die Frist ist abgelaufen. -/
  clarified : Bool := false
  deriving DecidableEq, Repr

/-- Nachgewiesen ist die Versicherung, wenn sie am maßgeblichen Tag besteht, die Tätigkeit
    deckt und die verlangte Summe dem Bieter ungeteilt zusteht; oder durch eine rechtzeitige
    Zusage in dieser Höhe, wenn die Ausschreibung das zulässt (BVwG 26.5.2014, W123 2007137-1). Ob
    die verlangte Summe sachlich gerechtfertigt ist, prüft das Modell nicht.

    Wortlaut [bvergg2018.80.1.justified]: „Nachweise dürfen nur so weit festgelegt werden, wie es
      durch den Gegenstand des Auftrages sachlich gerechtfertigt ist.“ -/
def liabilityProven (p : LiabilityProof) (released covers undivided allowed : Bool) : Bool :=
  (insured p.start p.end_ p.day released && covers && undivided && decide (p.demanded ≤ p.sum)) ||
    (allowed && p.commitment.any fun c => c.1.le p.day && decide (p.demanded ≤ c.2))

/-- Was nach Ablauf der Aufklärungsfrist ungeklärt ist, geht zulasten des Bieters (BVwG 26.5.2014,
    W123 2007137-1, und 23.2.2018, W138 2182130-2; Review-Bogen L32). -/
def burden (clarified : Bool) (e : Evidence) (adverse : Bool) : List Bool :=
  if clarified && !e.settled then [adverse] else e.options

def liabilityAnswers (p : LiabilityProof) : List Bool :=
  (burden p.clarified p.released true).flatMap fun r => (burden p.clarified p.covers false).flatMap fun c =>
    (burden p.clarified p.undivided false).flatMap fun u => p.commitmentAllowed.options.map (liabilityProven p r c u)

/-- Eine abgelaufene Polizze beweist nichts, gleich was sonst vorgelegt wird, außer einer Zusage. -/
theorem lapsed_policy_never_proves (p : LiabilityProof) (until_ : Date) (h : p.end_ = some until_)
    (lapsed : p.day.le until_ = false) (none : p.commitment = none) (r c u a : Bool) :
    liabilityProven p r c u a = false := by
  simp [liabilityProven, insured, h, lapsed, none]

/-- Eine zu niedrige Summe genügt nie, wenn keine Zusage vorliegt. -/
theorem low_sum_never_proves (p : LiabilityProof) (h : p.sum < p.demanded) (none : p.commitment = none)
    (r c u a : Bool) : liabilityProven p r c u a = false := by
  have : ¬ p.demanded ≤ p.sum := by omega
  simp [liabilityProven, none, this]

/-- Eine Zusage erst nach dem maßgeblichen Tag hilft nicht. -/
theorem late_commitment_never_helps (p : LiabilityProof) (on : Date) (amount : Nat)
    (h : p.commitment = some (on, amount)) (late : on.le p.day = false) (r c u a : Bool) :
    liabilityProven p r c u a = liabilityProven { p with commitment := none } r c u a := by
  simp [liabilityProven, h, late]

/-- Lässt die Ausschreibung eine Zusage zu und liegt sie rechtzeitig in voller Höhe vor, braucht
    es noch keine Versicherung. -/
theorem commitment_suffices (p : LiabilityProof) (on : Date) (amount : Nat) (h : p.commitment = some (on, amount))
    (inTime : on.le p.day = true) (enough : p.demanded ≤ amount) (r c u : Bool) :
    liabilityProven p r c u true = true := by
  simp [liabilityProven, h, inTime, enough]

/-- Eine höhere Summe schadet nie. -/
theorem higher_sum_never_hurts (p : LiabilityProof) (more : Nat) (h : p.sum ≤ more) (r c u a : Bool)
    (proven : liabilityProven p r c u a = true) : liabilityProven { p with sum := more } r c u a = true := by
  simp only [liabilityProven, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at proven ⊢
  rcases proven with ⟨left, sum⟩ | right
  · exact .inl ⟨left, Nat.le_trans sum h⟩
  · exact .inr right

/-- Bleibt nach der Aufklärung offen, ob die Prämien bezahlt sind, ist die Versicherung nicht
    nachgewiesen. -/
theorem unclear_after_clarification_fails (p : LiabilityProof) (h : p.clarified = true)
    (unclear : p.released.settled = false) (none : p.commitment = none) :
    ∀ x ∈ liabilityAnswers p, x = false := by
  intro x hx
  simp only [liabilityAnswers, List.mem_flatMap, List.mem_map] at hx
  obtain ⟨r, hr, c, -, u, -, a, -, rfl⟩ := hx
  have : r = true := by simpa [burden, h, unclear] using hr
  simp [liabilityProven, insured, none, this]

/-! ### Fragen und Auswertung -/

inductive Question where
  /-- Ist der Nachweis nach seinem Datum verwendbar? -/
  | evidence (c : CertificateCase) (signedOn : Option Date)
  /-- Ist für diese Person ein Strafregisterauszug nötig? -/
  | person (role : Role) (demand : Demand)
  /-- Muss wegen eines Rückstands ausgeschlossen werden? -/
  | arrears (cents : Nat) (own established settled minor disproportionate : Evidence)
  /-- Ist der Rückstand geringfügig? `running`: aus einem laufenden oder eben beendeten Zeitraum. -/
  | minor (size : ArrearsSize) (running : Evidence)
  /-- Ist die Entscheidung des Prüfers über einen Rückstand fehlerhaft? -/
  | review (r : Review) (others : List Review)
  /-- Ist die Mindestsumme erreicht? Nennt die Ausschreibung mehrere, zählt jede als Lesart
      (Review-Bogen L26). -/
  | minimum (demanded : List Nat) (offered : Nat)
  /-- Muss der Bieter den Nachweis selbst vorlegen? -/
  | database (free : Evidence) (personal : Bool) (consent : Evidence)
  /-- Ist das Datenblatt oder Zertifikat aktuell? -/
  | product (d : ProductDocument)
  /-- Ist nachgewiesen, dass die Versicherung am maßgeblichen Tag aufrecht ist? -/
  | insurance (start : Date) (end_ : Option Date) (day : Date) (released : Evidence)
  /-- Ist die verlangte Haftpflichtversicherung nachgewiesen? -/
  | liability (p : LiabilityProof)
  /-- Ist die verlangte Versicherungssumme sachlich gerechtfertigt? -/
  | demandedSum (d : SumDemand)
  /-- Muss der Bieter die verlangte Summe erreichen? `challenged`: rechtzeitig angefochten. -/
  | sumBinding (d : SumDemand) (challenged : Bool)
  /-- Hält der verlangte Mindestumsatz die gesetzliche Obergrenze ein? -/
  | turnover (t : TurnoverDemand)
  /-- Ist der verlangte Mindestwert erreicht, auch mit Mitteln anderer Unternehmen? -/
  | capacity (c : CapacityProof)
  /-- Genügen die vorgelegten Referenzen? -/
  | references (p : ReferenceProof)
  /-- Braucht es für diese Gemeinde eine Bestätigung über die Kommunalsteuer? -/
  | municipal (demand : TaxDemand) (site : TaxSite)
  /-- Ist ein bestimmtes Produkt angeboten? -/
  | offered (g : GapEntry)
  /-- Belegt das Datenblatt alle Muss-Anforderungen? -/
  | sheet (s : SheetCheck)
  /-- Ist die Position mit einem gleichwertigen oder dem ausgeschriebenen Produkt angeboten? -/
  | equivalence (e : EquivalenceCheck)
  /-- Darf die Unterlage nach der Angebotsöffnung noch nachgereicht werden? -/
  | late (l : LateDocument)
  /-- Ist die Unterlage in einer zulässigen Sprache? -/
  | language (german : Bool) (permitted : Evidence)
  /-- Beschreibt das Datenblatt das angebotene Modell in der geltenden Fassung? -/
  | revision (r : Revision)
  /-- Genügt derzeit einer der gewählten Nachweiswege? -/
  | route (p : ProofFile)
  /-- Ist die nächste Aufforderung schon die Mängelbehebung und damit die letzte? -/
  | lastCall (p : ProofFile)
  /-- Ist das Angebot für den Bieter rechtsgültig unterfertigt? -/
  | signing (s : Signing)
  /-- Muss der Auftraggeber die Vertretungsmacht klären, bevor er ausscheidet? -/
  | clarify (s : Signing)
  /-- Entspricht die Vollmacht der zeitlichen Vorgabe der Ausschreibung? -/
  | powerTime (p : PowerDemand)
  deriving DecidableEq, Repr

private def both : List Bool := [false, true]

/-- Alle Antworten, die nach Beleglage und Lesart möglich sind. -/
def answers : Question → List Bool
  | .evidence c signedOn => evidenceAnswers c signedOn
  | .person role demand => both.map fun wide => certificateNeeded demand wide role
  | .arrears cents own established settled minor disproportionate =>
    own.options.flatMap fun o => established.options.flatMap fun e => settled.options.flatMap fun s =>
      minor.options.flatMap fun m => disproportionate.options.map fun d => mustExclude ⟨cents, o, e, s, m, d⟩
  | .minor size running => minorOptions size running
  | .review r others => [!(reviewDefects r others).isEmpty]
  | .minimum demanded offered => demanded.map fun least => decide (least ≤ offered)
  | .database free personal consent =>
    free.options.flatMap fun f => consent.options.map fun c => mustSubmit f personal c
  | .product d =>
    d.matching.options.flatMap fun m => d.limitApplies.options.flatMap fun l => both.map fun f => documentCurrent d m l f
  | .insurance start end_ day released => released.options.map fun x => insured start end_ day x
  | .liability p => liabilityAnswers p
  | .demandedSum d => sumJustifiedAnswers d
  | .sumBinding d challenged => sumBindingAnswers d challenged
  | .turnover t => turnoverAnswers t
  | .capacity c => capacityAnswers c
  | .references p => referenceAnswers p
  | .municipal demand site => municipalAnswers demand site
  | .offered g => offeredAnswers g
  | .sheet s => sheetAnswers s
  | .equivalence e => equivalenceAnswers e
  | .late l => lateAnswers l
  | .language german permitted => languageAnswers german permitted
  | .revision r => currentAnswers r
  | .route p => routeAnswers p
  | .lastCall p => lastCallAnswers p
  | .signing s => s.answers
  | .clarify s => s.clarify
  | .powerTime p => p.answers

private def doubt (e : Evidence) (text : String) : List String := if e.settled then [] else [text]

private def sumDoubts (d : SumDemand) : List String :=
  doubt d.related "ob das versicherte Risiko zur ausgeschriebenen Leistung gehört" ++
  (if sumJustified d true d.damageLow != sumJustified d true d.damageHigh then ["ob der denkbare Schaden die verlangte Summe erreicht"] else [])

private def othersDoubt := "ob die Eigenerklärung noch zählt, wenn andere Nachweise schon vorgelegt sind"

private def Route.doubts : Route → List String
  | .document fitting => doubt fitting "ob der vorgelegte Nachweis der Ausschreibung entspricht"
  | .declaration d =>
    (if d.european || !d.aboveThreshold then [] else doubt d.admitted "ob die Ausschreibung die einfache Eigenerklärung zulässt") ++
    doubt d.specific "ob sich die Eigenerklärung auf dieses Verfahren und seine Kriterien bezieht" ++
    (if d.european || d.licencesNamed || d.forLicence then [] else
      ["ob die Eigenerklärung ohne Angabe der Befugnisse für die übrigen Nachweise genügt"])
  | .register r =>
    doubt r.reachable "ob der Auftraggeber die Datenbank direkt und kostenlos abfragen kann" ++
    doubt r.stored "ob der Nachweis dort mit verlangtem Inhalt und Alter liegt" ++
    doubt r.found "ob der Eintrag eindeutig zu finden ist" ++
    (if r.personal then doubt r.consent "ob der Verwendung personenbezogener Daten zugestimmt wurde" else [])
  | .earlier e =>
    (if e.named then [] else ["ob der Verweis ohne Angabe des früheren Verfahrens genügt"]) ++
    doubt e.sameAuthority "ob der Nachweis demselben Auftraggeber vorgelegt wurde" ++
    doubt e.fitting "ob der frühere Nachweis nach Inhalt und Alter noch passt"

private def timeDoubt (g : Granted) (limit : Int) : List String :=
  if (g.by limit).length = 1 then [] else ["zu welcher Uhrzeit die Vollmacht erteilt wurde"]

private def Signing.doubts (s : Signing) : List String :=
  (if s.registered == .joint then doubt s.cosigned "ob eine zweite vertretungsbefugte Person bis zum Fristende unterschrieben hat" else []) ++
  (match s.authority with
    | .none => []
    | .unasked => ["ob bis zum Ende der Angebotsfrist eine Vollmacht erteilt war"]
    | .granted valid time => doubt valid "ob die Vollmacht von den richtigen Personen für dieses Angebot stammt" ++ timeDoubt time 0)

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
  | .minor size running =>
    (if (Scale.all.map (Scale.within size)).eraseDups.length != 1 then ["welcher Maßstab für „geringfügig“ gilt"] else []) ++
    (match running with
      | .yes => []
      | .no => ["ob ein älterer kleiner Rückstand noch geringfügig ist"]
      | _ => ["ob der Rückstand aus einem laufenden oder eben beendeten Zeitraum stammt"])
  | .review .. => []
  | .minimum _ _ => ["welche der widersprüchlichen Mindestsummen gilt"]
  | .database free personal consent =>
    doubt free "ob der Auftraggeber die Datenbank direkt und kostenlos abfragen kann" ++
    (if personal then doubt consent "ob der Verwendung personenbezogener Daten zugestimmt wurde" else [])
  | .product d =>
    doubt d.matching "ob die Unterlage die angebotene Ausführung beschreibt" ++
    doubt d.limitApplies "ob das Höchstalter der Ausschreibung auch für diese Unterlage gilt"
  | .insurance _ _ _ released => doubt released "ob der Versicherer wegen offener Prämien leistungsfrei ist"
  | .liability p =>
    (if p.clarified then [] else doubt p.released "ob der Versicherer wegen offener Prämien leistungsfrei ist" ++
      doubt p.covers "ob die ausgeschriebene Tätigkeit versichert ist" ++
      doubt p.undivided "ob die Summe dem Bieter ungeteilt zusteht") ++
    doubt p.commitmentAllowed "ob die Ausschreibung eine Zusage für den Auftragsfall genügen lässt"
  | .demandedSum d | .sumBinding d _ => sumDoubts d
  | .turnover t =>
    (if (t.basis.values.map fun v => decide (t.demanded ≤ 2 * v)).eraseDups.length != 1 then
      ["ob der größte Einzelauftrag oder die gleichzeitig ausgeführten Aufträge die Grundlage sind"] else []) ++
    (if t.reasonsStated then doubt t.specialRisk "ob besondere Risiken die Überschreitung rechtfertigen" else [])
  | .capacity _ => ["ob die Mittel der anderen Unternehmen tatsächlich zur Verfügung stehen"]
  | .references p =>
    (if referenceTotal p false false != referenceTotal p false true then ["ob alle Referenzen mit der Leistung vergleichbar sind"] else []) ++
    (if referenceTotal p false true != referenceTotal p true true then ["wie der Zeitraum am Monatsende zu rechnen ist"] else [])
  | .municipal demand site =>
    (if (demand.covers site.presence).eraseDups.length != 1 then ["ob die Ausschreibung auch andere Gemeinden als die des Sitzes meint"] else []) ++
    (match site.presence with
      | .homeOffice right => doubt right "ob der Arbeitgeber ein Nutzungsrecht an den Räumen hat"
      | _ => []) ++
    doubt site.taxed "ob in der Gemeinde Kommunalsteuer anfällt"
  | .offered g =>
    (match g.entry with
      | .named clear => doubt clear "ob die Angabe das Produkt eindeutig bezeichnet"
      | _ => ["ob die gesonderte Erklärung auch bei unklarer Produktangabe gilt"])
  | .sheet s =>
    doubt s.matching "ob das Datenblatt die angebotene Ausführung zeigt" ++
    (if s.values.any fun v => !v.met.settled then ["ob das Produkt den Wert erreicht, der im Datenblatt fehlt"] else []) ++
    (if s.values.any fun v => decide (v.met = .yes) && !v.standardShown then ["ob der Wert nach der verlangten Norm gemessen ist"] else [])
  | .equivalence e =>
    if e.relevant.isEmpty then ["woran die Gleichwertigkeit zu messen ist, weil die Ausschreibung keine Kriterien nennt"]
    else ["ob der Bieter jedes genannte Kriterium nachweist"]
  | .late l =>
    if l.negotiating then ["ob die Änderung im Verhandlungsverfahren zulässig ist"]
    else doubt l.productClear "ob das Produkt schon im Angebot eindeutig war"
  | .language _ permitted => doubt permitted "ob die Ausschreibung die andere Sprache zulässt"
  | .revision r =>
    (match r with
      | .olderModelOffered deliverable => doubt deliverable "ob das angebotene Modell noch lieferbar ist"
      | _ => ["welche Fassung die angebotene Ausführung beschreibt"])
  | .route p =>
    (if p.othersSubmitted && p.counted.any (·.declares) then [othersDoubt] else []) ++ p.counted.flatMap Route.doubts
  | .lastCall _ => [othersDoubt]
  | .signing s | .clarify s => s.doubts
  | .powerTime p =>
    doubt p.applies "ob die Vorgabe der Ausschreibung diese Person erfasst" ++
    (if p.applies == .no then timeDoubt p.time 0 else timeDoubt p.time (p.signedAt - 1))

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

theorem mem_minor_answers (size : ArrearsSize) (running x : Bool) (e : Evidence) (he : running ∈ e.options)
    (scale : Scale) (strict : Bool) (hx : minorUnder size running scale strict = x) : x ∈ answers (.minor size e) := by
  simp only [answers, minorOptions, List.mem_flatMap, List.mem_map]
  exact ⟨running, he, scale, by cases scale <;> simp [Scale.all], strict, by cases strict <;> simp, hx⟩

/-- Sicher geringfügig ist ein Rückstand genau dann, wenn er aus einem laufenden oder eben
    beendeten Zeitraum stammt, höchstens 10 % eines Monats ausmacht und dabei höchstens 5 %
    oder höchstens 100 Euro. -/
theorem certainly_minor_iff (size : ArrearsSize) (e : Evidence) :
    (∀ x ∈ answers (.minor size e), x = true) ↔
      e = .yes ∧ 10 * size.cents ≤ size.month ∧ (0 < size.month) ∧ (size.cents ≤ 10000 ∨ 20 * size.cents ≤ size.month) := by
  constructor
  · intro h
    have all : ∀ r ∈ e.options, ∀ scale strict, minorUnder size r scale strict = true :=
      fun r hr scale strict => h _ (mem_minor_answers size r _ e hr scale strict rfl)
    have yes : e = .yes := by
      cases e with
      | yes => rfl
      | _ =>
        have := all false (by simp [Evidence.options]) .european true
        simp [minorUnder] at this
    subst yes
    have a := all true (by simp [Evidence.options]) .european false
    have b := all true (by simp [Evidence.options]) .socialInsurance false
    have c := all true (by simp [Evidence.options]) .decided false
    simp [minorUnder, Scale.within] at a b c
    exact ⟨rfl, b, by omega, a⟩
  · rintro ⟨rfl, h1, h0, h2⟩ x hx
    simp only [answers, minorOptions, List.mem_flatMap, List.mem_map] at hx
    obtain ⟨r, hr, scale, -, strict, -, rfl⟩ := hx
    have : r = true := by simpa [Evidence.options] using hr
    subst this
    cases scale <;> simp [minorUnder, Scale.within] <;> omega

/-- Sicher nicht geringfügig ist er genau dann, wenn er über 100 Euro liegt und mindestens 9,1 %
    des in einem Jahr Geschuldeten erreicht. Das Alter spielt dann keine Rolle. -/
theorem certainly_not_minor_iff (size : ArrearsSize) (e : Evidence) :
    (∀ x ∈ answers (.minor size e), x = false) ↔
      10000 < size.cents ∧ 1092 * size.month ≤ 1000 * size.cents := by
  constructor
  · intro h
    obtain ⟨r, hr⟩ : ∃ r, r ∈ e.options := by cases e <;> simp [Evidence.options]
    have a := h _ (mem_minor_answers size r _ e hr .european false rfl)
    have c := h _ (mem_minor_answers size r _ e hr .decided false rfl)
    simp [minorUnder, Scale.within] at a c
    omega
  · rintro ⟨h1, h2⟩ x hx
    simp only [answers, minorOptions, List.mem_flatMap, List.mem_map] at hx
    obtain ⟨r, -, scale, -, strict, -, rfl⟩ := hx
    cases scale <;> simp [minorUnder, Scale.within] <;> omega

/-- Keine feste Grenze in Euro ist nötig: Über jeder gibt es einen sicher geringfügigen Rückstand. -/
theorem above_any_limit_minor (limit : Nat) :
    ∃ size : ArrearsSize, limit < size.cents ∧ ∀ x ∈ answers (.minor size .yes), x = true :=
  ⟨⟨limit + 1, 20 * (limit + 1)⟩, Nat.lt_succ_self _, (certainly_minor_iff _ _).mpr ⟨rfl, by simp only; omega, by simp only; omega, .inr (Nat.le_refl _)⟩⟩

/-- Und unter keiner Grenze über 100 Euro ist ein Rückstand immer geringfügig. -/
theorem below_limit_not_minor (limit : Nat) (h : 10000 < limit) (e : Evidence) :
    ∃ size : ArrearsSize, size.cents ≤ limit ∧ ∀ x ∈ answers (.minor size e), x = false :=
  ⟨⟨limit, 0⟩, Nat.le_refl _, (certainly_not_minor_iff _ _).mpr ⟨h, by simp only; omega⟩⟩

/-- Bis 100 Euro ist ein Rückstand nie sicher schädlich; sicher geringfügig ist er deshalb noch nicht
    (Fall `E-G-klein`). -/
theorem hundred_euro_never_certainly_not_minor (size : ArrearsSize) (h : size.cents ≤ 10000) (e : Evidence) :
    assess (.minor size e) ≠ .certain false := by
  intro finding
  have := (certainly_not_minor_iff size e).mp (assess_sound _ finding)
  omega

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

/-- Erfundene Beispiele zu Streitfragen aus der Prüfpraxis; nur `E-G-BVwG` hat Zahlen aus einer
    veröffentlichten Entscheidung. -/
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
    { id := "E-G-Rest", description := "Restbetrag von 60 Euro aus dem letzten Monat; laufend fallen 3.500 Euro Beiträge im Monat an.",
      question := .minor ⟨6000, 350000⟩ .yes },
    { id := "E-G-300", description := "Rückstand von 300 Euro aus dem letzten Monat bei 10.000 Euro Beiträgen im Monat.",
      question := .minor ⟨30000, 1000000⟩ .yes },
    { id := "E-G-klein", description := "Rückstand von 90 Euro aus dem letzten Monat bei nur 500 Euro Beiträgen im Monat.",
      question := .minor ⟨9000, 50000⟩ .yes },
    { id := "E-G-800", description := "Rückstand von 800 Euro aus dem letzten Monat bei 10.000 Euro Beiträgen im Monat.",
      question := .minor ⟨80000, 1000000⟩ .yes },
    { id := "E-G-alt", description := "Rückstand von 300 Euro bei 10.000 Euro Beiträgen im Monat, seit einem Jahr offen.",
      question := .minor ⟨30000, 1000000⟩ .no },
    { id := "E-G-Monat", description := "Ein voller Monatsbeitrag von 10.000 Euro ist seit wenigen Tagen überfällig.",
      question := .minor ⟨1000000, 1000000⟩ .yes },
    { id := "E-G-zwei", description := "Zwei volle Monatsbeiträge von je 10.000 Euro sind offen.",
      question := .minor ⟨2000000, 1000000⟩ .yes },
    { id := "E-G-BVwG", description := "Zahlen aus BVwG 25.7.2014, W187 2008585-2: Abgabenrückstand von 12.968,75 Euro bei 16.843,06 Euro Steuerschuld im Quartal, seit sechs Wochen fällig. Das Gericht sah den Betrag als hoch an.",
      question := .minor ⟨1296875, 561435⟩ .yes },
    { id := "E-U-begründet", description := "Rückstand von 800 Euro bei 10.000 Euro Beiträgen im Monat. Der Prüfer hält ihn für geringfügig, beantwortet alle drei Fragen und schließt nicht aus.",
      question := .review { size := ⟨80000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := true, excluded := false } [] },
    { id := "E-U-begründet-streng", description := "Derselbe Rückstand. Der Prüfer hält ihn mit ebenso vollständiger Begründung für nicht geringfügig und schließt aus.",
      question := .review { size := ⟨80000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := false, excluded := true } [] },
    { id := "E-U-ohne", description := "Derselbe Rückstand. Der Prüfer schließt aus und schreibt nur „Rückstand vorhanden“.",
      question := .review { size := ⟨80000, 1000000⟩, running := .yes, originStated := false, proportionStated := false, minor := false, excluded := true } [] },
    { id := "E-U-ungeklärt", description := "Derselbe Rückstand; der Prüfer hat nicht geklärt, aus welchem Zeitraum er stammt, und schließt nicht aus.",
      question := .review { size := ⟨80000, 1000000⟩, running := .unknown, originStated := true, proportionStated := true, minor := true, excluded := false } [] },
    { id := "E-U-Betrag", description := "Rückstand von 300 Euro aus dem letzten Monat bei 10.000 Euro Beiträgen im Monat. Der Prüfer schließt aus, weil der Betrag über 100 Euro liegt.",
      question := .review { size := ⟨30000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := false, excluded := true } [] },
    { id := "E-U-Folge", description := "Der Prüfer hält 800 Euro bei 10.000 Euro im Monat für geringfügig und schließt trotzdem aus.",
      question := .review { size := ⟨80000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := true, excluded := true } [] },
    { id := "E-U-Raten", description := "Zwei volle Monatsbeiträge sind offen, zu Recht nicht geringfügig; es gibt eine verbindliche Ratenvereinbarung. Der Prüfer schließt aus.",
      question := .review { size := ⟨2000000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := false, excluded := true, settled := true } [] },
    { id := "E-U-ungleich", description := "Ein Bieter mit 1.600 Euro bei 20.000 Euro im Monat gilt als geringfügig; dieser mit 800 Euro bei 10.000 Euro wird bei gleicher Lage ausgeschlossen.",
      question := .review { size := ⟨80000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := false, excluded := true } [{ size := ⟨160000, 2000000⟩, running := .yes, originStated := true, proportionStated := true, minor := true, excluded := false }] },
    { id := "E-U-Unterschied", description := "Wie zuvor; die Begründung nennt einen sachlichen Unterschied: Dieser Bieter war schon in den drei Monaten davor im Rückstand.",
      question := .review { size := ⟨80000, 1000000⟩, running := .yes, originStated := true, proportionStated := true, minor := false, excluded := true, distinguished := true } [{ size := ⟨160000, 2000000⟩, running := .yes, originStated := true, proportionStated := true, minor := true, excluded := false }] },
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
      question := .insurance ⟨2025, 10, 15⟩ (some ⟨2026, 10, 14⟩) ⟨2026, 10, 15⟩ .no },
    { id := "E-H-aufrecht", description := "Verlangt ist 1 Million Euro. Der Versicherer bestätigt aufrechten Schutz in dieser Höhe am Tag der Angebotsöffnung.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000 } },
    { id := "E-H-Polizze", description := "Wie zuvor, vorgelegt ist nur die Polizze; ob die Prämien bezahlt sind, ist unbekannt.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000, released := .unknown } },
    { id := "E-H-Polizze-Frist", description := "Wie zuvor; auf die Aufforderung zur Aufklärung kommt nichts Brauchbares.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000, released := .unknown, clarified := true } },
    { id := "E-H-alt", description := "Vorgelegt sind eine Polizze, deren Laufzeit vor Jahren geendet hat, und ein Kontoauszug über eine Prämie.",
      question := .liability { start := ⟨2022, 1, 1⟩, end_ := some ⟨2024, 1, 1⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000, clarified := true } },
    { id := "E-H-Summe", description := "Die Versicherung ist aufrecht, deckt aber nur 750.000 Euro.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 750000, demanded := 1000000 } },
    { id := "E-H-Zusage", description := "Noch keine Versicherung. Eine verbindliche Zusage über 1 Million Euro für den Auftragsfall liegt dem Angebot bei; die Ausschreibung lässt das genügen.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 0, demanded := 1000000, commitment := some (⟨2026, 10, 1⟩, 1000000), commitmentAllowed := .yes } },
    { id := "E-H-Zusage-nein", description := "Wie zuvor, die Ausschreibung verlangt aber eine bestehende Versicherung.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 0, demanded := 1000000, commitment := some (⟨2026, 10, 1⟩, 1000000) } },
    { id := "E-H-Zusage-spät", description := "Die Ausschreibung lässt eine Zusage genügen; sie wird erst nach der Angebotsöffnung ausgestellt.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 0, demanded := 1000000, commitment := some (⟨2026, 10, 20⟩, 1000000), commitmentAllowed := .yes } },
    { id := "E-H-Konzern", description := "Konzernpolizze mit mehreren mitversicherten Unternehmen; ob dem Bieter die ganze Summe zusteht, ist nicht erkennbar.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000, undivided := .unknown } },
    { id := "E-H-Konzern-Frist", description := "Wie zuvor; auf Nachfrage legt der Bieter dieselbe Bestätigung noch einmal vor.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000, undivided := .unknown, clarified := true } },
    { id := "E-H-Tätigkeit", description := "Die Versicherung ist aufrecht und hoch genug, die ausgeschriebene Tätigkeit ist aber vom Schutz ausgenommen.",
      question := .liability { start := ⟨2026, 1, 1⟩, end_ := some ⟨2026, 12, 31⟩, day := ⟨2026, 10, 15⟩, sum := 1000000, demanded := 1000000, covers := .no } },
    { id := "E-A-Wohnanlage", description := "Verlangt sind 1,5 Millionen Euro für Arbeiten in einer bewohnten Anlage. Der Auftrag ist nur 90.000 Euro wert, ein Unfall kann aber 2 bis 5 Millionen Euro kosten.",
      question := .demandedSum { demanded := some 1500000, damageLow := 2000000, damageHigh := 5000000, contractValue := 90000 } },
    { id := "E-A-Büro", description := "Verlangt sind 5 Millionen Euro für Büroarbeiten. Denkbar sind Schäden von 100.000 bis 300.000 Euro.",
      question := .demandedSum { demanded := some 5000000, damageLow := 100000, damageHigh := 300000, contractValue := 90000 } },
    { id := "E-A-Spanne", description := "Verlangt sind 3 Millionen Euro. Der denkbare Schaden wird auf 1 bis 5 Millionen Euro geschätzt.",
      question := .demandedSum { demanded := some 3000000, damageLow := 1000000, damageHigh := 5000000, contractValue := 400000 } },
    { id := "E-A-ohne-Summe", description := "Verlangt ist „eine Haftpflichtversicherung“ ohne Angabe einer Summe.",
      question := .demandedSum { demanded := none, damageLow := 1000000, damageHigh := 1000000, contractValue := 400000 } },
    { id := "E-A-fremd", description := "Verlangt ist eine Versicherung für ein Risiko, das mit der Leistung nichts zu tun hat.",
      question := .demandedSum { demanded := some 1000000, damageLow := 2000000, damageHigh := 2000000, contractValue := 400000, related := .no } },
    { id := "E-A-Pflichtsumme", description := "Verlangt ist genau die Summe, die für den Beruf ohnehin gesetzlich vorgeschrieben ist: 1 Million Euro. Der denkbare Schaden ist kleiner.",
      question := .demandedSum { demanded := some 1000000, damageLow := 200000, damageHigh := 200000, contractValue := 400000, statutory := 1000000 } },
    { id := "E-A-Bezug-unklar", description := "Die Summe passt zum denkbaren Schaden; ob das versicherte Risiko zur Leistung gehört, ist unklar.",
      question := .demandedSum { demanded := some 1000000, damageLow := 2000000, damageHigh := 2000000, contractValue := 400000, related := .unknown } },
    { id := "E-A-bindend", description := "Überzogene Summe wie bei den Büroarbeiten. Kein Bieter hat die Ausschreibung rechtzeitig angefochten.",
      question := .sumBinding { demanded := some 5000000, damageLow := 100000, damageHigh := 300000, contractValue := 90000 } false },
    { id := "E-A-angefochten", description := "Dieselbe überzogene Summe, aber rechtzeitig angefochten.",
      question := .sumBinding { demanded := some 5000000, damageLow := 100000, damageHigh := 300000, contractValue := 90000 } true },
    { id := "E-A-angefochten-angemessen", description := "Die Summe für die bewohnte Anlage wird rechtzeitig angefochten.",
      question := .sumBinding { demanded := some 1500000, damageLow := 2000000, damageHigh := 5000000, contractValue := 90000 } true },
    { id := "E-A-angefochten-Spanne", description := "Verlangt sind 3 Millionen Euro bei 1 bis 5 Millionen Euro denkbarem Schaden; rechtzeitig angefochten.",
      question := .sumBinding { demanded := some 3000000, damageLow := 1000000, damageHigh := 5000000, contractValue := 400000 } true },
    { id := "E-T-zweifach", description := "Auftragswert 1 Million Euro, verlangter Jahresumsatz 2 Millionen Euro.",
      question := .turnover { demanded := 2000000, basis := .contract 1000000 } },
    { id := "E-T-dreifach", description := "Auftragswert 1 Million Euro, verlangter Jahresumsatz 3 Millionen Euro, keine besonderen Risiken.",
      question := .turnover { demanded := 3000000, basis := .contract 1000000 } },
    { id := "E-T-Risiko", description := "Wie zuvor, es bestehen aber besondere Risiken, und die Gründe stehen im Vergabevermerk.",
      question := .turnover { demanded := 3000000, basis := .contract 1000000, specialRisk := .yes, reasonsStated := true } },
    { id := "E-T-ohne-Gründe", description := "Besondere Risiken bestehen; die Gründe stehen weder in der Ausschreibung noch im Vergabevermerk.",
      question := .turnover { demanded := 3000000, basis := .contract 1000000, specialRisk := .yes } },
    { id := "E-T-Risiko-strittig", description := "Gründe sind angegeben; strittig ist, ob es ein besonderes Risiko gibt.",
      question := .turnover { demanded := 3000000, basis := .contract 1000000, specialRisk := .disputed, reasonsStated := true } },
    { id := "E-T-Rahmen", description := "Rahmenvereinbarung: größter Einzelauftrag 500.000 Euro, gleichzeitig ausgeführte Aufträge 1,5 Millionen Euro. Verlangt sind 2 Millionen Euro.",
      question := .turnover { demanded := 2000000, basis := .framework (some 500000) (some 1500000) 10000000 } },
    { id := "E-T-Rahmen-Gesamtwert", description := "Rahmenvereinbarung über 10 Millionen Euro mit größtem Einzelauftrag von 500.000 Euro. Verlangt sind 5 Millionen Euro, gerechnet vom Gesamtwert.",
      question := .turnover { demanded := 5000000, basis := .framework (some 500000) none 10000000 } },
    { id := "E-T-Rahmen-unbekannt", description := "Rahmenvereinbarung über 1 Million Euro; Einzelaufträge sind nicht abschätzbar. Verlangt sind 2 Millionen Euro.",
      question := .turnover { demanded := 2000000, basis := .framework none none 1000000 } },
    { id := "E-L-allein", description := "Verlangt sind 2 Millionen Euro Jahresumsatz, der Bieter hat 2,5 Millionen.",
      question := .capacity { demanded := 2000000, own := 2500000, others := [] } },
    { id := "E-L-zu-wenig", description := "Der Bieter hat 1,5 Millionen Euro Umsatz und niemanden, auf den er sich stützt.",
      question := .capacity { demanded := 2000000, own := 1500000, others := [] } },
    { id := "E-L-gestützt", description := "1,5 Millionen Euro eigener Umsatz; ein anderes Unternehmen mit 1 Million Euro sagt seine Mittel verbindlich zu.",
      question := .capacity { demanded := 2000000, own := 1500000, others := [(1000000, .yes)] } },
    { id := "E-L-Zusage-fehlt", description := "Wie zuvor, die Zusage des anderen Unternehmens liegt nicht vor.",
      question := .capacity { demanded := 2000000, own := 1500000, others := [(1000000, .unknown)] } },
    { id := "E-L-Absage", description := "Das andere Unternehmen stellt seine Mittel nicht zur Verfügung.",
      question := .capacity { demanded := 2000000, own := 1500000, others := [(1000000, .no)] } },
    { id := "E-L-reicht-nie", description := "Zwei andere Unternehmen mit je 100.000 Euro, Zusagen fehlen. Auch mit beiden wäre es zu wenig.",
      question := .capacity { demanded := 2000000, own := 1500000, others := [(100000, .unknown), (100000, .unknown)] } },
    { id := "E-F-zwei", description := "Dienstleistung, verlangt sind zwei Referenzen. Beide sind in den letzten drei Jahren fertiggestellt worden.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2024, 5, 31⟩ }, { completed := ⟨2025, 3, 31⟩ }] } },
    { id := "E-F-alt", description := "Dienstleistung; eine der zwei Referenzen ist mehr als vier Jahre alt.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2022, 6, 30⟩ }, { completed := ⟨2025, 3, 31⟩ }] } },
    { id := "E-F-Bau", description := "Dieselben zwei Referenzen bei einem Bauauftrag: Hier zählen fünf Jahre.",
      question := .references { type := .works, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2022, 6, 30⟩ }, { completed := ⟨2025, 3, 31⟩ }] } },
    { id := "E-F-verlängert", description := "Dienstleistung; die Ausschreibung lässt für mehr Wettbewerb fünf Jahre zu.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2022, 6, 30⟩ }, { completed := ⟨2025, 3, 31⟩ }], extended := some 5 } },
    { id := "E-F-ARGE-Partner", description := "Eine der zwei Referenzen betrifft den Anteil eines Partners in einer früheren Arbeitsgemeinschaft.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2024, 5, 31⟩ }, { completed := ⟨2025, 3, 31⟩, performer := .partnersShare }] } },
    { id := "E-F-Dritter-wirkt-mit", description := "Eine Referenz stammt von einem anderen Unternehmen, das diese Leistung auch jetzt ausführen wird.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2024, 5, 31⟩ }, { completed := ⟨2025, 3, 31⟩, performer := .performingOther }] } },
    { id := "E-F-Dritter-nur-Papier", description := "Eine Referenz stammt von einem anderen Unternehmen, das bei der Ausführung nicht mitwirkt.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2024, 5, 31⟩ }, { completed := ⟨2025, 3, 31⟩, performer := .idleOther }] } },
    { id := "E-F-vergleichbar", description := "Ob die zweite Referenz mit der ausgeschriebenen Leistung vergleichbar ist, ist strittig.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2024, 5, 31⟩ }, { completed := ⟨2025, 3, 31⟩, comparable := .disputed }] } },
    { id := "E-F-Angaben-fehlen", description := "Bei einer Referenz fehlen Auskunftsperson und Wert der Leistung.",
      question := .references { type := .services, day := ⟨2026, 10, 15⟩, required := 2, references := [{ completed := ⟨2024, 5, 31⟩ }, { completed := ⟨2025, 3, 31⟩, complete := false }] } },
    { id := "E-K-ohne-Forderung", description := "Die Ausschreibung verlangt nichts zur Kommunalsteuer.",
      question := .municipal .nothing { presence := .seat } },
    { id := "E-K-Sitz", description := "Verlangt ist die Bestätigung der Sitzgemeinde; es geht um den Sitz.",
      question := .municipal .seatOnly { presence := .seat } },
    { id := "E-K-Sitz-Filiale", description := "Verlangt ist die Bestätigung der Sitzgemeinde; es geht um eine Filiale in einer anderen Gemeinde.",
      question := .municipal .seatOnly { presence := .branch } },
    { id := "E-K-alle-Filiale", description := "Verlangt sind Bestätigungen für alle Betriebsstätten; es geht um eine Filiale mit Beschäftigten.",
      question := .municipal .allSites { presence := .branch } },
    { id := "E-K-ungenau-Sitz", description := "Verlangt ist „eine Kommunalsteuerbestätigung“ ohne nähere Angabe; es geht um den Sitz.",
      question := .municipal .unspecified { presence := .seat } },
    { id := "E-K-ungenau-Filiale", description := "Dieselbe ungenaue Forderung; es geht um eine Filiale mit Beschäftigten.",
      question := .municipal .unspecified { presence := .branch } },
    { id := "E-K-Baustelle-kurz", description := "Alle Betriebsstätten verlangt; Baustelle in einer anderen Gemeinde für vier Monate.",
      question := .municipal .allSites { presence := .construction 4 } },
    { id := "E-K-Baustelle-sechs", description := "Dieselbe Baustelle dauert genau sechs Monate.",
      question := .municipal .allSites { presence := .construction 6 } },
    { id := "E-K-Baustelle-lang", description := "Dieselbe Baustelle dauert neun Monate.",
      question := .municipal .allSites { presence := .construction 9 } },
    { id := "E-K-überlassen-kurz", description := "Alle Betriebsstätten verlangt; eigene Leute sind seit fünf Monaten einem Betrieb in einer anderen Gemeinde überlassen.",
      question := .municipal .allSites { presence := .leasedStaff 5 } },
    { id := "E-K-überlassen-lang", description := "Dieselben Leute sind seit acht Monaten dort.",
      question := .municipal .allSites { presence := .leasedStaff 8 } },
    { id := "E-K-Homeoffice", description := "Alle Betriebsstätten verlangt; eine Beschäftigte arbeitet zu Hause, der Arbeitgeber hat kein Recht an den Räumen.",
      question := .municipal .allSites { presence := (.homeOffice .no) } },
    { id := "E-K-Homeoffice-Recht", description := "Wie zuvor, ein Nutzungsrecht des Arbeitgebers ist unklar.",
      question := .municipal .allSites { presence := (.homeOffice .unknown) } },
    { id := "E-K-Ausland", description := "Alle Betriebsstätten verlangt; es geht um ein Werk im Ausland.",
      question := .municipal .allSites { presence := .abroad } },
    { id := "E-K-ohne-Beschäftigte", description := "Alle Betriebsstätten verlangt; der Bieter hat keine Beschäftigten.",
      question := .municipal .allSites { presence := .seat, taxed := .no } },
    { id := "E-K-Löhne-unklar", description := "Filiale in einer anderen Gemeinde; ob dort jemand beschäftigt ist, ist unklar.",
      question := .municipal .allSites { presence := .branch, taxed := .unknown } },
    { id := "E-B-leer-Beispiel", description := "Die Ausschreibung nennt ein Beispielprodukt „oder gleichwertig“; der Bieter lässt das Feld leer.",
      question := .offered { exampleNamed := true, entry := .blank } },
    { id := "E-B-leer", description := "Die Ausschreibung nennt kein Produkt; der Bieter lässt das Feld leer.",
      question := .offered { exampleNamed := false, entry := .blank } },
    { id := "E-B-Type", description := "Der Bieter nennt Hersteller und Type; das Produkt ist eindeutig.",
      question := .offered { exampleNamed := false, entry := .named .yes } },
    { id := "E-B-Type-unklar", description := "Unter der angegebenen Type gibt es mehrere Ausführungen; ob sich die angebotene feststellen lässt, ist unklar.",
      question := .offered { exampleNamed := true, entry := .named .unknown } },
    { id := "E-B-Hersteller", description := "Der Bieter nennt nur den Hersteller.",
      question := .offered { exampleNamed := true, entry := .makerOnly } },
    { id := "E-B-Hersteller-Erklärung", description := "Der Bieter nennt nur den Hersteller, erklärt aber gesondert, im Zweifel das Beispielprodukt anzubieten.",
      question := .offered { exampleNamed := true, entry := .makerOnly, fallback := true } },
    { id := "E-B-gleichwertig", description := "Der Bieter trägt ein Produkt mit dem Zusatz „oder gleichwertig“ ein.",
      question := .offered { exampleNamed := true, entry := .openChoice } },
    { id := "E-W-erfüllt", description := "Das Datenblatt der angebotenen Type zeigt alle verlangten Werte, alle sind eingehalten.",
      question := .sheet { values := [{ met := .yes }, { met := .yes }] } },
    { id := "E-W-verfehlt", description := "Der Bieter sichert die Höchstbreite zu, das Datenblatt zeigt eine größere Breite.",
      question := .sheet { values := [{ met := .yes }, { met := .no }] } },
    { id := "E-W-fehlt", description := "Ein verlangter Wert steht nicht im Datenblatt.",
      question := .sheet { values := [{ met := .yes }, { met := .unknown }] } },
    { id := "E-W-Norm", description := "Der Wert passt, die verlangte Prüfnorm ist im Datenblatt nicht erkennbar.",
      question := .sheet { values := [{ met := .yes, standardShown := false }] } },
    { id := "E-W-andere-Type", description := "Die Werte passen, das Datenblatt gehört aber zu einer anderen Type.",
      question := .sheet { values := [{ met := .yes }], matching := .no } },
    { id := "E-W-Type-unklar", description := "Die Werte passen; ob das Datenblatt die angebotene Ausführung zeigt, ist unklar.",
      question := .sheet { values := [{ met := .yes }], matching := .unknown } },
    { id := "E-Q-erfüllt", description := "Das angebotene Produkt erfüllt nachweislich alle genannten Kriterien der Gleichwertigkeit.",
      question := .equivalence { criteria := [{ met := .yes }, { met := .yes }] } },
    { id := "E-Q-verfehlt", description := "Ein genanntes Kriterium ist nicht erfüllt, eine gesonderte Erklärung fehlt.",
      question := .equivalence { criteria := [{ met := .yes }, { met := .no }] } },
    { id := "E-Q-verfehlt-Erklärung", description := "Ein Kriterium ist nicht erfüllt; der Bieter hat für diesen Fall gesondert das ausgeschriebene Produkt angeboten.",
      question := .equivalence { criteria := [{ met := .yes }, { met := .no }], fallback := true } },
    { id := "E-Q-nicht-genannt", description := "Alle genannten Kriterien sind erfüllt; das Produkt weicht in einem Punkt ab, den die Ausschreibung nicht nennt.",
      question := .equivalence { criteria := [{ met := .yes }, { stated := false, met := .no }] } },
    { id := "E-Q-ohne-Kriterien", description := "Die Ausschreibung nennt keine Kriterien für die Gleichwertigkeit.",
      question := .equivalence { criteria := [] } },
    { id := "E-Q-Nachweis-fehlt", description := "Zu einem genannten Kriterium fehlt der Nachweis.",
      question := .equivalence { criteria := [{ met := .yes }, { met := .unknown }] } },
    { id := "E-O-Blatt", description := "Das Datenblatt fehlt, das Produkt ist im Angebot eindeutig bezeichnet; der Bieter reicht das Blatt nach.",
      question := .late { kind := .missingSheet } },
    { id := "E-O-Blatt-Produkt-unklar", description := "Das Datenblatt fehlt, und erst das nachgereichte Blatt legt das Produkt fest.",
      question := .late { kind := .missingSheet, productClear := .no } },
    { id := "E-O-Blatt-Ausscheiden", description := "Das Datenblatt fehlt; die Ausschreibung droht dafür das Ausscheiden an.",
      question := .late { kind := .missingSheet, exclusionThreatened := true } },
    { id := "E-O-Übersetzung", description := "Der Bieter reicht die Übersetzung eines rechtzeitig vorgelegten Datenblatts nach.",
      question := .late { kind := .translation } },
    { id := "E-O-Werte", description := "Der Bieter reicht ein Datenblatt mit besseren Werten nach.",
      question := .late { kind := .changedValues } },
    { id := "E-O-Produkt", description := "Der Bieter nennt nach der Angebotsöffnung ein anderes Produkt.",
      question := .late { kind := .otherProduct } },
    { id := "E-O-Verhandlung", description := "Verhandlungsverfahren, vor dem letzten Angebot: Der Bieter ändert die Werte.",
      question := .late { kind := .changedValues, negotiating := true } },
    { id := "E-S-deutsch", description := "Das Datenblatt ist auf Deutsch.",
      question := .language true .no },
    { id := "E-S-englisch", description := "Das Datenblatt ist auf Englisch; die Ausschreibung sagt nichts zur Sprache.",
      question := .language false .no },
    { id := "E-S-englisch-erlaubt", description := "Das Datenblatt ist auf Englisch; die Ausschreibung lässt das ausdrücklich zu.",
      question := .language false .yes },
    { id := "E-S-englisch-unklar", description := "Das Datenblatt ist auf Englisch; die Ausschreibung ist zur Sprache widersprüchlich.",
      question := .language false .unknown },
    { id := "E-Z-Fassung-gleich", description := "Es gibt eine neuere Fassung des Datenblatts mit denselben verlangten Werten.",
      question := .revision .newerSame },
    { id := "E-Z-Fassung-anders", description := "Es gibt eine neuere Fassung des Datenblatts mit anderen verlangten Werten.",
      question := .revision .newerChanged },
    { id := "E-Z-Vorgänger", description := "Das Datenblatt beschreibt das Vorgängermodell, angeboten ist das neue.",
      question := .revision .predecessorSheet },
    { id := "E-Z-Altmodell", description := "Angeboten ist das ältere, noch lieferbare Modell mit seinem Datenblatt.",
      question := .revision (.olderModelOffered .yes) },
    { id := "E-Z-ausgelaufen", description := "Das angebotene Modell wird nicht mehr hergestellt; ob es noch lieferbar ist, ist unklar.",
      question := .revision (.olderModelOffered .unknown) },
    { id := "E-X-Nachweis", description := "Der verlangte Nachweis liegt dem Angebot bei; der Bieter nutzt keinen anderen Weg.",
      question := .route { routes := [.document .yes] } },
    { id := "E-X-nichts", description := "Der Nachweis fehlt, und der Bieter nutzt keinen anderen Weg.",
      question := .route { routes := [] } },
    { id := "E-X-EEE", description := "Oberschwellenbereich: Der Bieter legt eine Einheitliche Europäische Eigenerklärung vor.",
      question := .route { routes := [.declaration { european := true, aboveThreshold := true }] } },
    { id := "E-X-Erklärung-unter", description := "Unterschwellenbereich: Der Bieter legt eine einfache Eigenerklärung vor.",
      question := .route { routes := [.declaration { aboveThreshold := false }] } },
    { id := "E-X-Erklärung-über", description := "Oberschwellenbereich: einfache Eigenerklärung, die Ausschreibung lässt sie nicht zu.",
      question := .route { routes := [.declaration { aboveThreshold := true }] } },
    { id := "E-X-Erklärung-zugelassen", description := "Oberschwellenbereich: einfache Eigenerklärung, die Ausschreibung lässt sie zu.",
      question := .route { routes := [.declaration { aboveThreshold := true, admitted := .yes }] } },
    { id := "E-X-ohne-Befugnis", description := "Eigenerklärung ohne Angabe der Befugnisse; es geht um den Nachweis der Befugnis.",
      question := .route { routes := [.declaration { aboveThreshold := false, forLicence := true, licencesNamed := false }] } },
    { id := "E-X-ohne-Befugnis-übrige", description := "Dieselbe Erklärung; es geht um einen anderen Nachweis.",
      question := .route { routes := [.declaration { aboveThreshold := false, licencesNamed := false }] } },
    { id := "E-X-pauschal", description := "Der Bieter erklärt nur, „geeignet“ zu sein, ohne Bezug auf dieses Verfahren.",
      question := .route { routes := [.declaration { aboveThreshold := false, specific := .no }] } },
    { id := "E-X-vor-Zuschlag", description := "Oberschwellenbereich, der Bieter soll den Zuschlag erhalten; bisher liegt nur die Europäische Eigenerklärung vor.",
      question := .route { routes := [.declaration { european := true, aboveThreshold := true }], beforeAward := true } },
    { id := "E-X-zu-alt-mit-Erklärung", description := "Der vorgelegte Nachweis ist zu alt; daneben gibt es eine Eigenerklärung.",
      question := .route { routes := [.document .no, .declaration { aboveThreshold := false }] } },
    { id := "E-X-andere-Nachweise", description := "Eigenerklärung und einige Nachweise liegen vor, der hier geprüfte Nachweis fehlt.",
      question := .route { routes := [.declaration { aboveThreshold := false }], othersSubmitted := true } },
    { id := "E-X-Kataster", description := "Der Bieter verweist auf den Auftragnehmerkataster; der Nachweis liegt dort aktuell und ist kostenlos abrufbar.",
      question := .route { routes := [.register {}] } },
    { id := "E-X-Kataster-alt", description := "Der Nachweis im Auftragnehmerkataster ist älter als erlaubt.",
      question := .route { routes := [.register { stored := .no }] } },
    { id := "E-X-Kataster-Entgelt", description := "Der Auftraggeber ist beim Katasterdienst nicht Mitglied und kann nicht kostenlos abfragen.",
      question := .route { routes := [.register { reachable := .no }] } },
    { id := "E-X-Kataster-ohne-Code", description := "Der Firmencode fehlt; ob der Eintrag trotzdem eindeutig zu finden ist, ist unklar.",
      question := .route { routes := [.register { found := .unknown }] } },
    { id := "E-X-Kataster-Zustimmung", description := "Der Strafregisterauszug liegt im Kataster, der Verwendung wurde nicht zugestimmt.",
      question := .route { routes := [.register { personal := true, consent := .no }] } },
    { id := "E-X-früher", description := "Oberschwellenbereich: Der Bieter nennt das frühere Verfahren desselben Auftraggebers; der Nachweis passt noch.",
      question := .route { routes := [.earlier {}] } },
    { id := "E-X-früher-ohne-Angabe", description := "Wie zuvor, der Bieter sagt aber nicht, welcher Nachweis aus welchem Verfahren gemeint ist.",
      question := .route { routes := [.earlier { named := false }] } },
    { id := "E-X-früher-unter", description := "Unterschwellenbereich: Der Bieter verweist auf ein früheres Verfahren.",
      question := .route { routes := [.earlier { aboveNow := false }] } },
    { id := "E-X-früher-alt", description := "Der früher vorgelegte Nachweis ist inzwischen älter als erlaubt.",
      question := .route { routes := [.earlier { fitting := .no }] } },
    { id := "E-Y-Erklärung", description := "Bisher liegt nur eine Eigenerklärung vor; der Auftraggeber verlangt den Nachweis zum ersten Mal.",
      question := .lastCall { routes := [.declaration { aboveThreshold := false }] } },
    { id := "E-Y-Nachweis", description := "Der vorgelegte Nachweis ist zu alt.",
      question := .lastCall { routes := [.document .no] } },
    { id := "E-Y-Kataster", description := "Eigenerklärung und ausdrücklicher Verweis auf den Auftragnehmerkataster; der Nachweis dort ist zu alt.",
      question := .lastCall { routes := [.declaration { aboveThreshold := false }, .register { stored := .no }] } },
    { id := "E-Y-nur-Code", description := "Eigenerklärung, in deren Formular nur der Firmencode steht.",
      question := .lastCall { routes := [.declaration { aboveThreshold := false }, .register { stored := .no, referred := false }] } },
    { id := "E-Y-nichts", description := "Weder Nachweis noch Eigenerklärung noch Verweis.",
      question := .lastCall { routes := [] } },
    { id := "E-Y-schon-verlangt", description := "Nach der Eigenerklärung wurde der Nachweis verlangt; er kam unvollständig.",
      question := .lastCall { routes := [.declaration { aboveThreshold := false }], asked := true } },
    { id := "E-Y-andere-Nachweise", description := "Eigenerklärung und einige Nachweise liegen vor, der hier geprüfte Nachweis fehlt.",
      question := .lastCall { routes := [.declaration { aboveThreshold := false }], othersSubmitted := true } },
    { id := "E-J-einzeln", description := "Die Geschäftsführerin mit Einzelvertretung hat allein signiert.",
      question := .signing { registered := .sole } },
    { id := "E-J-beide", description := "Zwei nur gemeinsam vertretungsbefugte Geschäftsführer haben beide signiert.",
      question := .signing { registered := .joint, cosigned := .yes } },
    { id := "E-J-ungeklärt", description := "Signiert hat nur einer von zwei gemeinsam vertretungsbefugten Geschäftsführern; eine Vollmacht liegt nicht bei, gefragt wurde nicht.",
      question := .signing { registered := .joint } },
    { id := "E-J-ohne-Vollmacht", description := "Wie zuvor; auf Nachfrage steht fest, dass es keine Vollmacht gab.",
      question := .signing { registered := .joint, authority := .none } },
    { id := "E-J-rechtzeitig", description := "Wie zuvor; der andere Geschäftsführer hatte die Vollmacht nachweislich am Tag vor dem Fristende erteilt.",
      question := .signing { registered := .joint, authority := .granted .yes { earliest := -86400 } } },
    { id := "E-J-zu-spät", description := "Wie zuvor; die Vollmacht wurde erst eine Stunde nach dem Fristende erteilt.",
      question := .signing { registered := .joint, authority := .granted .yes { earliest := 3600 } } },
    { id := "E-J-nur-Datum", description := "Die Angebotsfrist endet um 10 Uhr; die nachgereichte Vollmacht trägt nur das Datum dieses Tages.",
      question := .signing { registered := .joint, authority := .granted .yes { earliest := -36000, span := 86399 } } },
    { id := "E-J-selbst", description := "Die Vollmacht hat nur der Geschäftsführer unterschrieben, der auch das Angebot signiert hat.",
      question := .signing { registered := .joint, authority := .granted .no { earliest := -86400 } } },
    { id := "E-J-Angestellte", description := "Signiert hat eine Angestellte, die nicht im Firmenbuch steht; sie war rechtzeitig wirksam bevollmächtigt.",
      question := .signing { registered := .none, authority := .granted .yes { earliest := -86400 } } },
    { id := "E-J-klären", description := "Einer von zwei gemeinsam vertretungsbefugten Geschäftsführern hat signiert, eine Vollmacht liegt nicht bei.",
      question := .clarify { registered := .joint } },
    { id := "E-J-klären-Datum", description := "Die nachgereichte Vollmacht trägt nur das Datum des Tages, an dem die Frist um 10 Uhr endete.",
      question := .clarify { registered := .joint, authority := .granted .yes { earliest := -36000, span := 86399 } } },
    { id := "E-J-klären-erledigt", description := "Der Bieter hat auf Nachfrage bestätigt, dass es keine Vollmacht gab.",
      question := .clarify { registered := .joint, authority := .none } },
    { id := "E-J-Vorgabe-davor", description := "Laut Ausschreibung muss die Vollmacht vor der Unterfertigung des Angebots unterschrieben sein; sie ist es.",
      question := .powerTime { applies := .yes, signedAt := -3600, time := { earliest := -7200 } } },
    { id := "E-J-Vorgabe-dazwischen", description := "Dieselbe Vorgabe; die Vollmacht wurde nach der Unterfertigung, aber vor dem Fristende erteilt.",
      question := .powerTime { applies := .yes, signedAt := -3600, time := { earliest := -1800 } } },
    { id := "E-J-Vorgabe-unklar", description := "Wie zuvor; die Vorgabe gilt nur für Personen, die nicht als vertretungsbefugt im Firmenbuch stehen, signiert hat ein gemeinsam vertretungsbefugter Geschäftsführer.",
      question := .powerTime { applies := .unknown, signedAt := -3600, time := { earliest := -1800 } } },
    { id := "E-J-Vorgabe-gleich", description := "Wie zuvor; die Vollmacht wurde aber schon vor der Unterfertigung erteilt.",
      question := .powerTime { applies := .unknown, signedAt := -3600, time := { earliest := -7200 } } } ]

namespace Statement
  def equalTreatment := "bvergg2018.20.1.equal-treatment"
  def reasons := "bvergg2018.141.3.reasons"
  def persons := "bvergg2018.78.2.z1.persons"
  def arrears := "bvergg2018.78.1.z6.arrears"
  def refrain := "bvergg2018.78.4.refrain"
  def settled := "bvergg2018.78.4.z1.settled"
  def minor := "bvergg2018.78.4.z2.minor"
  def disproportionate := "bvergg2018.78.4.z3.disproportionate"
  def justified := "bvergg2018.80.1.justified"
  def database := "bvergg2018.80.5.database"
  def consent := "bvergg2018.80.5.consent"
  def quality := "bvergg2018.87.1.quality"
  def certificates := "bvergg2018.109.1.certificates"
  def taxCertificate := "bvergg2018.82.2.z4.latest-tax-arrears"
  def language := "bvergg2018.125.2.language"
  def exampleOffered := "bvergg2018.125.7.example"
  def equivalenceProof := "bvergg2018.125.7.proof"
  def equivalenceFallback := "bvergg2018.125.7.fallback"
  def productDetails := "bvergg2018.106.6.details"
  def equivalenceCriteria := "bvergg2018.106.6.criteria"
  def examination := "bvergg2018.135.1.criteria"
  def defects := "bvergg2018.141.1.z7.defects"
  def european := "bvergg2018.80.2.european"
  def declarationBelow := "bvergg2018.80.2.below"
  def declarationAbove := "bvergg2018.80.2.above"
  def licences := "bvergg2018.80.2.licences"
  def earlierProof := "bvergg2018.80.6.earlier"
  def completion := "bvergg2018.80.3.completion"
  def beforeAward := "bvergg2018.80.3.evidence-before-award"
  def signature := "bvergg2018.127.1.z9.paper-offer"
  def clarification := "bvergg2018.138.1.clarification"
  def criteria := "bvergg2018.2.z22.c.criteria"
  def insuranceProof := "bvergg2018.anl10.1.z2.insurance"
  def turnoverCap := "bvergg2018.anl10.2.cap"
  def turnoverReasons := "bvergg2018.anl10.2.reasons"
  def frameworkBasis := "bvergg2018.anl10.4.framework"
  def frameworkUnknown := "bvergg2018.anl10.4.unknown"
  def othersCapacity := "bvergg2018.86.others"
  def othersAvailable := "bvergg2018.86.available"
  def othersExperience := "bvergg2018.86.experience"
  def ownShare := "bvergg2018.85.3.own-share"
  def referenceDetails := "bvergg2018.85.2.details"
  def suppliesYears := "bvergg2018.anl11.1.z1.supplies"
  def worksYears := "bvergg2018.anl11.2.z1.works"
  def servicesYears := "bvergg2018.anl11.3.z1.services"
end Statement

def allStatements : List String :=
  [Statement.signature, Statement.clarification,
   Statement.european, Statement.declarationBelow, Statement.declarationAbove, Statement.licences, Statement.earlierProof,
   Statement.completion, Statement.beforeAward, Statement.language, Statement.exampleOffered, Statement.equivalenceProof, Statement.equivalenceFallback, Statement.productDetails,
   Statement.equivalenceCriteria, Statement.examination, Statement.defects,
   Statement.equalTreatment, Statement.reasons, Statement.persons, Statement.arrears, Statement.refrain, Statement.settled, Statement.minor,
   Statement.disproportionate, Statement.justified, Statement.database, Statement.consent, Statement.quality, Statement.certificates, Statement.taxCertificate,
   Statement.criteria, Statement.insuranceProof, Statement.turnoverCap, Statement.turnoverReasons, Statement.frameworkBasis, Statement.frameworkUnknown, Statement.othersCapacity,
   Statement.othersAvailable, Statement.othersExperience, Statement.ownShare, Statement.referenceDetails, Statement.suppliesYears, Statement.worksYears, Statement.servicesYears]

/-- Quellen einer Frage; für widersprüchliche Mindestsummen und die
    aufrechte Versicherung ist keine Stelle archiviert. -/
def Question.sources : Question → List String
  | .evidence c _ => Certificates.certificateSources c
  | .person _ _ => [Statement.persons]
  | .arrears .. => [Statement.arrears, Statement.refrain, Statement.settled, Statement.minor, Statement.disproportionate]
  | .minor .. => [Statement.refrain, Statement.minor]
  | .review .. => [Statement.refrain, Statement.settled, Statement.minor, Statement.disproportionate, Statement.equalTreatment, Statement.reasons]
  | .minimum _ _ | .insurance .. => []
  | .liability _ => [Statement.justified]
  | .demandedSum _ | .sumBinding .. => [Statement.justified, Statement.criteria, Statement.insuranceProof]
  | .turnover t => [Statement.turnoverCap, Statement.turnoverReasons] ++
      (match t.basis with
        | .contract _ => []
        | .framework .. => [Statement.frameworkBasis, Statement.frameworkUnknown])
  | .offered _ => [Statement.exampleOffered, Statement.equivalenceFallback, Statement.productDetails, Statement.defects]
  | .sheet _ => [Statement.examination, Statement.defects]
  | .equivalence _ => [Statement.equivalenceCriteria, Statement.equivalenceProof, Statement.equivalenceFallback]
  | .late _ => [Statement.defects, Statement.equalTreatment]
  | .language .. => [Statement.language]
  | .revision _ => [Statement.examination]
  | .route _ => [Statement.european, Statement.declarationBelow, Statement.declarationAbove, Statement.licences, Statement.beforeAward,
      Statement.database, Statement.consent, Statement.earlierProof]
  | .lastCall _ => [Statement.completion, Statement.european, Statement.declarationBelow, Statement.database]
  | .signing _ => [Statement.signature, Statement.defects]
  | .clarify _ => [Statement.clarification, Statement.defects]
  | .powerTime _ => [Statement.signature, Statement.clarification]
  | .municipal .. => [Statement.taxCertificate, Statement.arrears, Statement.justified]
  | .capacity _ => [Statement.othersCapacity, Statement.othersAvailable]
  | .references p => [Statement.referenceDetails, Statement.ownShare, Statement.othersExperience,
      match p.type with
        | .supplies => Statement.suppliesYears
        | .works => Statement.worksYears
        | .services => Statement.servicesYears]
  | .database _ personal _ => Statement.database :: (if personal then [Statement.consent] else [])
  | .product d => [if d.validUntil.isSome then Statement.quality else Statement.certificates]

/-- Aus Gesetzestext und Lesarten abgeleitete Erwartungen, offene Ergebnisse ohne ihre Benennung. -/
def suitabilityExpected : List (Finding Bool) :=
  [.open "", .certain false, .open "", .certain true, .open "", .certain false, .open "",
   .certain true, .certain true, .certain true, .certain false, .certain false, .certain true, .open "", .open "",
   .certain false, .certain false, .open "", .certain false, .certain true, .certain false,
   .certain true, .certain true, .open "", .open "", .open "", .open "", .certain false, .certain false,
   .certain false, .certain false, .certain true, .certain true, .certain true, .certain true, .certain true, .certain true, .certain false,
   .certain false, .open "", .certain true,
   .certain false, .open "", .open "", .certain true,
   .certain true, .open "", .certain false, .certain true, .certain true, .certain false,
   .certain true, .open "", .certain true, .certain false, .certain false,
   .certain true, .open "", .certain false, .certain false, .certain false, .certain true, .certain false, .certain false,
   .open "", .certain false, .certain false,
   .certain true, .certain false, .open "", .certain false, .certain false, .certain true, .open "", .certain true,
   .certain false, .certain true, .open "", .certain true, .certain false, .certain true, .certain false, .open "",
   .open "", .certain false, .certain true, .certain true, .certain false, .certain true, .open "", .certain false,
   .certain false, .certain true, .certain false, .certain true, .certain true, .certain false, .certain true, .certain false,
   .open "", .certain false,
   .certain false, .certain true, .certain false, .certain true, .certain true, .open "", .certain false, .certain false,
   .certain true, .certain false, .certain true, .certain false, .open "", .certain false, .certain false, .open "",
   .certain true, .certain false, .certain true, .open "", .certain false, .open "", .certain false, .certain true,
   .certain false, .open "", .open "", .certain false, .open "", .certain true, .certain false, .certain true,
   .certain true, .open "", .open "", .certain true, .certain false, .certain false, .certain true, .certain false,
   .certain false, .open "", .certain true, .certain false, .certain true, .open "", .certain true, .open "",
   .certain false, .certain true, .open "",
   .certain true, .certain false, .certain true, .certain true, .certain false, .certain true, .certain false, .open "",
   .certain false, .certain false, .certain false, .open "", .certain true, .certain false, .certain false, .open "",
   .certain false, .certain true, .open "", .certain false, .certain false, .certain false, .certain true, .certain true,
   .certain false, .certain true, .certain true, .open "",
   .certain true, .certain true, .open "", .certain false, .certain true, .certain false, .open "", .certain false,
   .certain true, .certain true, .certain true, .certain false, .certain true, .certain false, .open "", .certain true]

set_option maxRecDepth 4096 in
theorem suitability_cases_checked :
    (suitabilityCases.map fun c => (assess c.question).replaceOpen) = suitabilityExpected := by
  decide

set_option maxRecDepth 4096 in
theorem suitability_cases_ids_unique :
    (suitabilityCases.map (·.id)).eraseDups = suitabilityCases.map (·.id) := by
  decide

end Suitability

end BVergG2018
end AustrianLegalLean
