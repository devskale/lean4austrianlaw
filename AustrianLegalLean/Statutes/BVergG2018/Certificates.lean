import AustrianLegalLean.Core

/-!
§§ 46, 47, 79, 81, 82 und 376 BVergG 2018 – Datum von Eignungsnachweisen.

Quelle: RIS, Bundesrecht konsolidiert, Fassung vom 10.12.2026, für vor dem 1.3.2026
eingeleitete Verfahren die früheren Fassungen der §§ 79 und 82.

Beantwortet wird eine Frage: Ist ein Nachweis nach seinem Datum verwendbar? Ob er
inhaltlich genügt, ob er unterschrieben oder echt ist, prüft das Modell nicht.

Das Gesetz nennt ein Höchstalter nur für Auskünfte, die der Auftraggeber selbst einholt.
Für Nachweise der Bieter nennt es keines; gilt eines, steht es in der Ausschreibung und
ist hier eine Angabe des Falls.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Certificates

/-- § 376 Abs. 6 (zu BGBl. I Nr. 8/2026) Z 5 lit. a: Es gilt das Recht am Tag der Einleitung.

    Wortlaut [bvergg2018.376.6.z5.a.initiated]: „Bereits eingeleitete Vergabeverfahren sind nach
      der zum Zeitpunkt der Einleitung des jeweiligen Vergabeverfahrens geltenden Rechtslage zu
      Ende zu führen.“ -/
def amendmentDate : Date := ⟨2026, 3, 1⟩

/-- Seit diesem Tag gilt § 81 in der codierten Fassung. -/
def coveredFrom : Date := ⟨2020, 1, 1⟩

def newLaw (initiatedOn : Date) : Bool := amendmentDate.le initiatedOn

/-- Ereignis, zu dem die Eignung spätestens vorliegen muss. -/
inductive Event where
  | opening
  | requestDeadline
  | invitation
  | contestSubmission
  | contestInvitation
  | award
  deriving BEq, DecidableEq, Repr

inductive Procedure where
  /-- § 79 Abs. 1 Z 1 (bis 28.2.2026 § 79 Z 1).

    Wortlaut [bvergg2018.79.1.z1.open]: „beim offenen Verfahren zum Zeitpunkt der
      Angebotsöffnung“
    Wortlaut [bvergg2018alt.79.z1.open]: „beim offenen Verfahren zum Zeitpunkt der
      Angebotsöffnung“ -/
  | openProcedure
  /-- § 79 Abs. 1 Z 2 (bis 28.2.2026 § 79 Z 2).

    Wortlaut [bvergg2018.79.1.z2.restricted-notice]: „beim nicht offenen Verfahren mit
      vorheriger Bekanntmachung zum Zeitpunkt des Ablaufes der Teilnahmeantragsfrist“
    Wortlaut [bvergg2018alt.79.z2.restricted-notice]: „beim nicht offenen Verfahren mit
      vorheriger Bekanntmachung zum Zeitpunkt des Ablaufes der Teilnahmeantragsfrist“ -/
  | restrictedWithNotice
  /-- § 79 Abs. 1 Z 3 (bis 28.2.2026 § 79 Z 3).

    Wortlaut [bvergg2018.79.1.z3.restricted-no-notice]: „beim nicht offenen Verfahren ohne
      vorherige Bekanntmachung zum Zeitpunkt der Aufforderung zur Angebotsabgabe“
    Wortlaut [bvergg2018alt.79.z3.restricted-no-notice]: „beim nicht offenen Verfahren ohne
      vorherige Bekanntmachung zum Zeitpunkt der Aufforderung zur Angebotsabgabe“ -/
  | restrictedWithoutNotice
  /-- § 79 Abs. 1 Z 4 (bis 28.2.2026 § 79 Z 4).

    Wortlaut [bvergg2018.79.1.z4.negotiated-notice]: „beim Verhandlungsverfahren mit vorheriger
      Bekanntmachung, beim wettbewerblichen Dialog und bei der Innovationspartnerschaft
      grundsätzlich zum Zeitpunkt des Ablaufes der Teilnahmeantragsfrist“
    Wortlaut [bvergg2018alt.79.z4.negotiated-notice]: „beim Verhandlungsverfahren mit vorheriger
      Bekanntmachung, beim wettbewerblichen Dialog und bei der Innovationspartnerschaft
      grundsätzlich zum Zeitpunkt des Ablaufes der Teilnahmeantragsfrist“ -/
  | negotiatedWithNotice
  /-- § 79 Abs. 1 Z 5 (bis 28.2.2026 § 79 Z 5).

    Wortlaut [bvergg2018.79.1.z5.negotiated-no-notice]: „beim Verhandlungsverfahren ohne
      vorherige Bekanntmachung grundsätzlich zum Zeitpunkt der Aufforderung zur Angebotsabgabe“
    Wortlaut [bvergg2018alt.79.z5.negotiated-no-notice]: „beim Verhandlungsverfahren ohne
      vorherige Bekanntmachung grundsätzlich zum Zeitpunkt der Aufforderung zur Angebotsabgabe“ -/
  | negotiatedWithoutNotice
  /-- § 79 Abs. 1 Z 6 (bis 28.2.2026 § 79 Z 6).

    Wortlaut [bvergg2018.79.1.z6.open-contest]: „beim offenen Wettbewerb zum Zeitpunkt der
      Vorlage der Wettbewerbsarbeiten“
    Wortlaut [bvergg2018alt.79.z6.open-contest]: „beim offenen Wettbewerb zum Zeitpunkt der
      Vorlage der Wettbewerbsarbeiten“ -/
  | openContest
  /-- § 79 Abs. 1 Z 7 (bis 28.2.2026 § 79 Z 7).

    Wortlaut [bvergg2018.79.1.z7.restricted-contest]: „beim nicht offenen Wettbewerb zum
      Zeitpunkt des Ablaufes der Teilnahmeantragsfrist“
    Wortlaut [bvergg2018alt.79.z7.restricted-contest]: „beim nicht offenen Wettbewerb zum
      Zeitpunkt des Ablaufes der Teilnahmeantragsfrist“ -/
  | restrictedContest
  /-- § 79 Abs. 1 Z 8 (bis 28.2.2026 § 79 Z 8).

    Wortlaut [bvergg2018.79.1.z8.invited-contest]: „beim geladenen Wettbewerb zum Zeitpunkt der
      Aufforderung zur Vorlage von Wettbewerbsarbeiten“
    Wortlaut [bvergg2018alt.79.z8.invited-contest]: „beim geladenen Wettbewerb zum Zeitpunkt der
      Aufforderung zur Vorlage von Wettbewerbsarbeiten“ -/
  | invitedContest
  /-- Direktvergabe, § 46 Abs. 3.

    Wortlaut [bvergg2018.46.3.award]: „Die Eignung des erfolgreichen Bieters muss spätestens zum
      Zeitpunkt des Zuschlages vorliegen.“ -/
  | directAward
  /-- Direktvergabe mit vorheriger Bekanntmachung, § 47 Abs. 6.

    Wortlaut [bvergg2018.47.6.award]: „Die Eignung des erfolgreichen Bieters muss spätestens zum
      Zeitpunkt des Zuschlages vorliegen.“ -/
  | directAwardWithNotice
  deriving BEq, DecidableEq, Repr

def Procedure.event : Procedure → Event
  | .openProcedure => .opening
  | .restrictedWithNotice => .requestDeadline
  | .restrictedWithoutNotice => .invitation
  | .negotiatedWithNotice => .requestDeadline
  | .negotiatedWithoutNotice => .invitation
  | .openContest => .contestSubmission
  | .restrictedContest => .requestDeadline
  | .invitedContest => .contestInvitation
  | .directAward | .directAwardWithNotice => .award

/-- Für Direktvergaben gelten nur die in § 46 Abs. 1 und § 47 Abs. 1 genannten Vorschriften.
    Die §§ 78 bis 87 über die Eignungsnachweise sind nicht darunter.

    Wortlaut [bvergg2018.46.1.exclusive]: „gelten ausschließlich der 1. Teil, die §§ 4 Abs. 1, 5
      bis 10, 13 bis 16, 19 Abs. 1, 20 Abs. 1 bis 4 und 9, 26, 27, 30, 31 Abs. 11, 66, 100, 111,
      der 4. Teil, die §§ 358, 360 Abs. 1 und 5, 361, 362, 364, 366 Z 2, 369, 370, 372, 373 und
      der 6. Teil sowie die Vorschriften der Abs. 2 bis 4“
    Wortlaut [bvergg2018.47.1.exclusive]: „gelten ausschließlich der 1. Teil mit Ausnahme des §
      2 Z 22, die §§ 4 Abs. 1, 5 bis 10, 13 bis 16, 19 Abs. 1, 20 Abs. 1 bis 4 und 9, 26, 27,
      30, 31 Abs. 12, 66, 100, 111, 146 Abs. 1, 150 Abs. 9, der 4. Teil, die §§ 358, 360 Abs. 1
      und 5, 361, 362, 364, 365 Abs. 1, 366 Z 2, 369, 370, 372, 373 und der 6. Teil sowie die
      Vorschriften der Abs. 2 bis 8“ -/
def Procedure.direct : Procedure → Bool
  | .directAward | .directAwardWithNotice => true
  | _ => false

/-- Art des Nachweises. -/
inductive Kind where
  /-- Berufs- oder Handelsregister, § 81 Abs. 1: Befugnis. -/
  | authorization
  /-- Auskunft nach § 35 LSD-BG, § 81 Abs. 2; der Auftraggeber holt sie ein. -/
  | wageRecord
  /-- Auskünfte nach § 28b AuslBG und § 35 LSD-BG, § 82 Abs. 3; der Auftraggeber holt sie ein. -/
  | penaltyRecord
  /-- Strafregisterbescheinigung oder Registerauskunft für Verbände, § 82 Abs. 2 Z 1. -/
  | criminalRecord
  /-- Insolvenzdatei, § 82 Abs. 2 Z 2. -/
  | insolvencyFile
  /-- Firmenbuchauszug und GISA-Auskunft, § 82 Abs. 2 Z 3. -/
  | companyRegister
  /-- Kontobestätigung oder Unbedenklichkeitsbescheinigung, § 82 Abs. 2 Z 4. -/
  | socialInsurance
  /-- Rückstandsbescheinigung nach § 229a BAO, § 82 Abs. 2 Z 4. -/
  | taxArrears
  /-- Finanzielle, wirtschaftliche oder technische Leistungsfähigkeit, § 80 Abs. 1 Z 3 und 4. -/
  | capacity
  deriving BEq, DecidableEq, Repr

/-- Gesetzliches Höchstalter in Monaten.

    Wortlaut [bvergg2018.81.2.six-months]: „Diese Auskunft darf nicht älter als sechs Monate
      sein.“
    Wortlaut [bvergg2018.82.3.six-months]: „Diese Auskünfte dürfen nicht älter als sechs Monate
      sein.“
    Wortlaut [bvergg2018alt.82.3.six-months]: „Diese Auskünfte dürfen nicht älter als sechs
      Monate sein.“ -/
def statutoryMonths (kind : Kind) (procedure : Procedure) : Option Nat :=
  if procedure.direct then none
  else match kind with
    | .wageRecord | .penaltyRecord => some 6
    | _ => none

/-- Nachweise, die nach § 82 Abs. 2 Z 4 „letztgültig“ sein müssen. Was das heißt, sagt das
    Gesetz nicht; beide Lesarten stehen in `Reading`.

    Wortlaut [bvergg2018.82.2.z4.latest-social-insurance]: „die letztgültige Kontobestätigung
      bzw. Unbedenklichkeitsbescheinigung des zuständigen Sozialversicherungsträgers“
    Wortlaut [bvergg2018.82.2.z4.latest-tax-arrears]: „die letztgültige Rückstandsbescheinigung
      gemäß § 229a der Bundesabgabenordnung“
    Wortlaut [bvergg2018alt.82.2.z4.latest-social-insurance]: „die letztgültige Kontobestätigung
      bzw. Unbedenklichkeitsbescheinigung des zuständigen Sozialversicherungsträgers“
    Wortlaut [bvergg2018alt.82.2.z4.latest-tax-arrears]: „die letztgültige
      Rückstandsbescheinigung gemäß § 229a der Bundesabgabenordnung“ -/
def requiresLatest (kind : Kind) (procedure : Procedure) : Bool :=
  !procedure.direct && (kind == .socialInsurance || kind == .taxArrears)

/-- § 79 Abs. 2 erfasst Zuverlässigkeit und Leistungsfähigkeit, nicht die Befugnis.

    Wortlaut [bvergg2018.79.2.reliability-and-capacity]: „Abweichend von Abs. 1 muss die Eignung
      hinsichtlich der Zuverlässigkeit und Leistungsfähigkeit gemäß § 80 Abs. 1 Z 2 bis 4“ -/
def deferrable : Kind → Bool
  | .authorization | .wageRecord => false
  | _ => true

/-- Tag, an dem die Eignung spätestens vorliegen muss. `event` ist der Tag des Ereignisses nach
    § 79 Abs. 1, `later` der Tag nach § 79 Abs. 2, falls einer der drei Fälle eingetreten ist.

    Wortlaut [bvergg2018.79.2.z1.submission-period]: „spätestens zum Zeitpunkt des Ablaufes der
      für die Vorlage oder Vervollständigung von Nachweisen gemäß § 80 Abs. 3 gesetzten Frist“
    Wortlaut [bvergg2018.79.2.z2.database-access]: „spätestens zum Zeitpunkt des Zugriffes des
      öffentlichen Auftraggebers auf eine Datenbank gemäß § 80 Abs. 5“
    Wortlaut [bvergg2018.79.2.z3.defect-period]: „spätestens zum Zeitpunkt des Ablaufes der für
      die Mängelbehebung betreffend die Eignung gesetzten Frist“ -/
def decisiveDay (kind : Kind) (procedure : Procedure) (initiatedOn event : Date) (later : Option Date) : Date :=
  if newLaw initiatedOn && deferrable kind && !procedure.direct then later.getD event else event

/-- Die Befugnis muss immer schon am Tag nach § 79 Abs. 1 vorliegen. -/
theorem authorization_never_deferred (procedure : Procedure) (initiatedOn event : Date) (later : Option Date) :
    decisiveDay .authorization procedure initiatedOn event later = event := by
  simp [decisiveDay, deferrable]

/-- In vor dem 1.3.2026 eingeleiteten Verfahren gibt es keinen späteren Tag. -/
theorem old_law_never_deferred {initiatedOn : Date} (old : newLaw initiatedOn = false) (kind : Kind)
    (procedure : Procedure) (event : Date) (later : Option Date) :
    decisiveDay kind procedure initiatedOn event later = event := by
  simp [decisiveDay, old]

theorem deferred_day {initiatedOn : Date} (new : newLaw initiatedOn = true) {kind : Kind}
    (hk : deferrable kind = true) {procedure : Procedure} (hp : procedure.direct = false) (event later : Date) :
    decisiveDay kind procedure initiatedOn event (some later) = later := by
  simp [decisiveDay, new, hk, hp]

/-- Ein gesetzliches Höchstalter gibt es genau für die Auskünfte, die der Auftraggeber
    einholt, und auch für sie nicht bei Direktvergaben. -/
theorem statutory_limit_iff (kind : Kind) (procedure : Procedure) :
    (statutoryMonths kind procedure).isSome = true ↔
      procedure.direct = false ∧ (kind = .wageRecord ∨ kind = .penaltyRecord) := by
  cases kind <;> cases h : procedure.direct <;> simp [statutoryMonths, h]

/-- „Nicht älter als `months` Monate“ am Tag `day`, rückwärts vom Bezugstag oder vorwärts vom
    Ausstellungstag gerechnet. Genau `months` Monate sind nicht „älter als“. -/
def withinMonths (forward : Bool) (months : Nat) (day issued : Date) : Bool :=
  if forward then day.le (issued.plusMonths months) else (day.minusMonths months).le issued

/-- Ein jüngerer Nachweis ist nie schlechter, gleich wie gerechnet wird. -/
theorem younger_never_worse (forward : Bool) (months : Nat) (day : Date) {older younger : Date}
    (ho : older.calendar = true) (hy : younger.calendar = true) (h : older.le younger = true)
    (ok : withinMonths forward months day older = true) : withinMonths forward months day younger = true := by
  cases forward with
  | false =>
    simp only [withinMonths, Date.le, Bool.false_eq_true, if_false, decide_eq_true_eq] at *
    exact Nat.le_trans ok h
  | true =>
    have mono := Date.plusMonths_mono months ho hy h
    simp only [withinMonths, Date.le, if_true, decide_eq_true_eq] at *
    exact Nat.le_trans ok mono

/-- Die Zählweise ist ohne Belang, wenn es den Tag des Bezugstags auch im Zielmonat gibt. -/
theorem counting_irrelevant {months : Nat} {day issued : Date} (hd : day.calendar = true)
    (hi : issued.calendar = true) (hn : months ≤ day.monthIndex)
    (sameDay : day.day ≤ Date.daysInMonth ((day.monthIndex - months) / 12) ((day.monthIndex - months) % 12 + 1)) :
    withinMonths true months day issued = withinMonths false months day issued := by
  have h := Date.le_plusMonths_iff hd hi hn sameDay
  simp only [withinMonths, if_true]
  exact Bool.eq_iff_iff.mpr h

/-- Tag, an dem die sechs Monate der §§ 81 und 82 gemessen werden. Das Gesetz nennt keinen. -/
inductive AgeDay where
  | eligibility
  | check
  | award
  deriving BEq, DecidableEq, Repr

/-- Auslegungen, die der Gesetzestext offen lässt. -/
structure Reading where
  /-- Vorwärts vom Ausstellungstag statt rückwärts vom Bezugstag gerechnet. -/
  forward : Bool
  ageDay : AgeDay
  /-- Ein nach dem maßgeblichen Tag ausgestellter Nachweis genügt, wenn er nach seinem Inhalt
      den Zustand an diesem Tag belegt; sonst schadet schon das Datum. -/
  byContent : Bool
  /-- „Letztgültig“ heißt: die zuletzt ausgestellte Bescheinigung; sonst: eine, deren Inhalt
      am maßgeblichen Tag noch zutrifft. -/
  newest : Bool
  deriving BEq, DecidableEq, Repr

def readings : List Reading :=
  [false, true].flatMap fun forward => [AgeDay.eligibility, .check, .award].flatMap fun ageDay =>
    [false, true].flatMap fun byContent => [false, true].map fun newest => { forward, ageDay, byContent, newest }

theorem readings_complete (r : Reading) : r ∈ readings := by
  rcases r with ⟨a, b, c, d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> simp [readings]

/-- Geklärter Sachverhalt. -/
structure Facts where
  kind : Kind
  procedure : Procedure
  issued : Date
  /-- Maßgeblicher Tag nach `decisiveDay`. -/
  decisive : Date
  /-- Tag, an dem der Auftraggeber die Eignung prüft. -/
  checkedOn : Date
  awardOn : Date
  /-- Höchstalter in Monaten laut Ausschreibung. -/
  limit : Option Nat
  /-- Tag, auf den die Ausschreibung das Höchstalter bezieht. -/
  limitOn : Date
  /-- Der Nachweis belegt nach seinem Inhalt den Zustand am maßgeblichen Tag. -/
  covers : Bool
  /-- Zuletzt ausgestellte Bescheinigung ihrer Art. -/
  newest : Bool
  /-- Der Inhalt trifft am maßgeblichen Tag noch zu. -/
  accurate : Bool
  deriving BEq, DecidableEq, Repr

def Facts.ageDay (f : Facts) : AgeDay → Date
  | .eligibility => f.decisive
  | .check => f.checkedOn
  | .award => f.awardOn

/-- Warum ein Nachweis nach seinem Datum ausscheidet. -/
inductive Ground where
  | tooOld
  | tooLate
  | notLatest
  deriving BEq, DecidableEq, Repr

/-- Hinderungsgründe bei festgelegtem Sachverhalt und festgelegter Lesart. Auskünfte, die der
    Auftraggeber einholt, betreffen Bieter, die für den Zuschlag noch in Betracht kommen; sie
    dürfen daher nach dem maßgeblichen Tag, aber nicht nach dem Zuschlag ausgestellt sein. -/
def grounds (f : Facts) (r : Reading) : List Ground :=
  match statutoryMonths f.kind f.procedure with
  | some months =>
    (if withinMonths r.forward months (f.ageDay r.ageDay) f.issued then [] else [.tooOld]) ++
    (if f.issued.le f.awardOn then [] else [.tooLate])
  | none =>
    (match f.limit with
      | some months => if withinMonths r.forward months f.limitOn f.issued then [] else [.tooOld]
      | none => []) ++
    (if f.issued.le f.decisive || (r.byContent && f.covers) then [] else [.tooLate]) ++
    (if requiresLatest f.kind f.procedure && !(if r.newest then f.newest else f.accurate) then [.notLatest] else [])

/-- Der Nachweis ist nach seinem Datum verwendbar. -/
def fits (f : Facts) (r : Reading) : Bool := (grounds f r).isEmpty

/-- Ohne Höchstalter in Gesetz oder Ausschreibung ist kein Nachweis zu alt. -/
theorem no_limit_never_too_old (f : Facts) (r : Reading) (law : statutoryMonths f.kind f.procedure = none)
    (tender : f.limit = none) : .tooOld ∉ grounds f r := by
  simp only [grounds, law, tender]
  repeat' split
  all_goals simp

/-- Ist ein Nachweis des Bieters nicht nach dem maßgeblichen Tag ausgestellt, kommt es auf den
    Streit über spätere Nachweise nicht an. -/
theorem timely_never_too_late (f : Facts) (r : Reading) (law : statutoryMonths f.kind f.procedure = none)
    (h : f.issued.le f.decisive = true) : .tooLate ∉ grounds f r := by
  simp only [grounds, law, h, Bool.true_or, if_true]
  repeat' split
  all_goals simp

/-- Ein Nachweis des Bieters, der nach dem maßgeblichen Tag ausgestellt ist und den Zustand an
    diesem Tag nicht belegt, scheidet nach jeder Lesart aus. -/
theorem late_without_content_fails (f : Facts) (r : Reading) (law : statutoryMonths f.kind f.procedure = none)
    (late : f.issued.le f.decisive = false) (h : f.covers = false) : fits f r = false := by
  simp [fits, grounds, law, late, h]

/-- Ein Fall mit Beleglage. -/
structure CertificateCase where
  id : String
  description : String
  kind : Kind
  procedure : Procedure := .openProcedure
  /-- Tag der Einleitung des Vergabeverfahrens (§ 13 Abs. 3 beschreibt den Zeitpunkt). -/
  initiatedOn : Date
  /-- Tag des Ereignisses nach § 79 Abs. 1, § 46 Abs. 3 oder § 47 Abs. 6. -/
  eventOn : Date
  /-- Tag nach § 79 Abs. 2, falls eine Frist gesetzt oder eine Datenbank abgefragt wurde. -/
  laterOn : Option Date := none
  checkedOn : Option Date := none
  awardOn : Option Date := none
  /-- Ausstellungstag; `none`, wenn der Nachweis undatiert ist. -/
  issued : Option Date
  limit : Option Nat := none
  /-- Bezugstag des Höchstalters laut Ausschreibung; `none` heißt: der maßgebliche Tag. -/
  limitOn : Option Date := none
  covers : Evidence := .unknown
  newest : Evidence := .yes
  accurate : Evidence := .yes
  deriving BEq, DecidableEq, Repr

def CertificateCase.decisive (c : CertificateCase) : Date :=
  decisiveDay c.kind c.procedure c.initiatedOn c.eventOn c.laterOn

private def CertificateCase.dates (c : CertificateCase) : List Date :=
  [c.initiatedOn, c.eventOn] ++ c.laterOn.toList ++ c.checkedOn.toList ++ c.awardOn.toList ++ c.issued.toList ++
    c.limitOn.toList

def CertificateCase.defects (c : CertificateCase) : List String :=
  (if c.issued.isNone then ["Nachweis ist nicht datiert"] else []) ++
  (if !c.dates.all Date.calendar then ["ein Tag ist kein Kalendertag"] else []) ++
  (if !coveredFrom.le c.initiatedOn then ["vor dem 1.1.2020 eingeleitete Verfahren sind nicht codiert"] else []) ++
  (if !c.initiatedOn.le c.eventOn then ["maßgebliches Ereignis liegt vor der Einleitung"] else []) ++
  (if c.laterOn.any fun day => !c.eventOn.le day then ["Tag nach § 79 Abs. 2 liegt vor dem Tag nach Abs. 1"] else []) ++
  (if c.awardOn.any fun day => !c.decisive.le day then ["Zuschlag liegt vor dem maßgeblichen Tag"] else []) ++
  (if (statutoryMonths c.kind c.procedure).isSome then
    (if c.checkedOn.isNone then ["Tag der Prüfung fehlt"] else []) ++
    (if c.awardOn.isNone then ["Tag des Zuschlags fehlt"] else [])
   else [])

def CertificateCase.usable (c : CertificateCase) : Bool := c.defects.isEmpty

/-- Alle Sachverhalte, die mit der Beleglage vereinbar sind. -/
def completions (c : CertificateCase) : List Facts :=
  c.issued.toList.flatMap fun issued => c.covers.options.flatMap fun covers =>
    c.newest.options.flatMap fun newest => c.accurate.options.map fun accurate =>
      { kind := c.kind, procedure := c.procedure, issued, decisive := c.decisive,
        checkedOn := c.checkedOn.getD c.decisive, awardOn := c.awardOn.getD c.decisive,
        limit := c.limit, limitOn := c.limitOn.getD c.decisive, covers, newest, accurate }

/-- Jeder vereinbare Sachverhalt in jeder Lesart. -/
def situations (c : CertificateCase) : List (Facts × Reading) :=
  (completions c).flatMap fun f => readings.map fun r => (f, r)

/-- Ergebnisse, wenn nur ein Teil der Lesarten zugelassen ist; zeigt, welche offene Frage zählt. -/
def results (c : CertificateCase) (keep : Reading → Bool) : List Bool :=
  (completions c).flatMap fun f => (readings.filter keep).map (fits f)

/-- Offene Rechts- und Tatfragen, von denen das Ergebnis abhängt. -/
def openPoints (c : CertificateCase) : List String :=
  (if results c (!·.forward) != results c (·.forward) then
    ["Zählweise am Monatsende (rückwärts oder vorwärts gerechnet)"] else []) ++
  (if results c (·.ageDay == .eligibility) != results c (·.ageDay == .check) ||
      results c (·.ageDay == .check) != results c (·.ageDay == .award) then
    ["Bezugstag der sechs Monate (Eignungszeitpunkt, Prüfung oder Zuschlag)"] else []) ++
  (if results c (!·.byContent) != results c (·.byContent) then
    ["ob ein nach dem maßgeblichen Tag ausgestellter Nachweis genügt, der diesen Tag inhaltlich abdeckt"] else []) ++
  (if results c (!·.newest) != results c (·.newest) then ["Bedeutung von „letztgültig“"] else []) ++
  (if !c.covers.settled && results { c with covers := .yes } (fun _ => true) != results { c with covers := .no } (fun _ => true) then
    ["ob der Nachweis den Zustand am maßgeblichen Tag belegt"] else []) ++
  (if !c.newest.settled && results { c with newest := .yes } (fun _ => true) != results { c with newest := .no } (fun _ => true) then
    ["ob es eine neuere Bescheinigung gibt"] else []) ++
  (if !c.accurate.settled && results { c with accurate := .yes } (fun _ => true) != results { c with accurate := .no } (fun _ => true) then
    ["ob der Inhalt am maßgeblichen Tag noch zutrifft"] else [])

/-- Hinderungsgründe, die in irgendeiner Lesart auftreten. -/
def possibleGrounds (c : CertificateCase) : List Ground :=
  ((situations c).flatMap fun s => grounds s.1 s.2).eraseDups

/-- Sicher ist ein Ergebnis nur, wenn jeder vereinbare Sachverhalt in jeder Lesart dazu führt. -/
def assess (c : CertificateCase) : Finding Bool :=
  if c.usable = false then .open (String.intercalate "; " c.defects)
  else if (situations c).all fun s => fits s.1 s.2 then .certain true
  else if (situations c).all fun s => !fits s.1 s.2 then .certain false
  else .open (String.intercalate "; " (openPoints c))

theorem mem_situations {c : CertificateCase} {f : Facts} (mem : f ∈ completions c) (r : Reading) :
    (f, r) ∈ situations c :=
  List.mem_flatMap.mpr ⟨f, mem, List.mem_map.mpr ⟨r, readings_complete r, rfl⟩⟩

/-- Ein sicheres Ergebnis gilt für jeden vereinbaren Sachverhalt und jede Lesart. -/
theorem assess_sound (c : CertificateCase) {b : Bool} (finding : assess c = .certain b) (f : Facts)
    (mem : f ∈ completions c) (r : Reading) : fits f r = b := by
  have hs := mem_situations mem r
  simp only [assess] at finding
  split at finding
  · simp at finding
  split at finding
  · rename_i all
    cases finding
    exact (List.all_eq_true.mp all) _ hs
  split at finding
  · rename_i all
    cases finding
    simpa using (List.all_eq_true.mp all) _ hs
  · simp at finding

theorem assess_usable (c : CertificateCase) {b : Bool} (finding : assess c = .certain b) : c.usable = true := by
  cases h : c.usable with
  | true => rfl
  | false => simp [assess, h] at finding

/-- „Offen“ ist bei einem auswertbaren Fall nie zu vorsichtig: Beide Ergebnisse sind möglich. -/
theorem assess_open_witness (c : CertificateCase) (usable : c.usable = true) {reason : String}
    (finding : assess c = .open reason) :
    (∃ s ∈ situations c, fits s.1 s.2 = true) ∧ (∃ s ∈ situations c, fits s.1 s.2 = false) := by
  simp only [assess, usable] at finding
  split at finding
  · simp at *
  split at finding
  · simp at finding
  rename_i notAll
  split at finding
  · simp at finding
  rename_i notNone
  simp only [List.all_eq_true, Classical.not_forall] at notAll notNone
  obtain ⟨s, hs, es⟩ := notAll
  obtain ⟨t, ht, et⟩ := notNone
  exact ⟨⟨t, ht, by simpa using et⟩, ⟨s, hs, by simpa using es⟩⟩

/-- Grenzfälle zu Alter, Stichtag, Übergangsrecht und zu jeder offenen Lesart. -/
def certificateCases : List CertificateCase :=
  [ { id := "N-SR-alt", kind := .criminalRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := some ⟨2024, 10, 15⟩,
      description := "Strafregisterbescheinigung, zwei Jahre alt; die Ausschreibung nennt kein Höchstalter." },
    { id := "N-SR-3M", kind := .criminalRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := some ⟨2026, 7, 15⟩, limit := some 3,
      description := "Strafregisterbescheinigung, laut Ausschreibung bei Angebotsöffnung nicht älter als drei Monate: genau drei Monate alt." },
    { id := "N-SR-3M+1", kind := .criminalRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := some ⟨2026, 7, 14⟩, limit := some 3,
      description := "Wie zuvor, einen Tag älter." },
    { id := "N-SR-Monatsende", kind := .criminalRecord, initiatedOn := ⟨2026, 7, 1⟩, eventOn := ⟨2026, 8, 31⟩,
      issued := some ⟨2026, 2, 28⟩, limit := some 6,
      description := "Höchstalter sechs Monate, Angebotsöffnung am 31.8.2026, ausgestellt am 28.2.2026." },
    { id := "N-SR-Schaltjahr", kind := .criminalRecord, initiatedOn := ⟨2024, 7, 1⟩, eventOn := ⟨2024, 8, 29⟩,
      issued := some ⟨2024, 2, 29⟩, limit := some 6,
      description := "Höchstalter sechs Monate, Angebotsöffnung am 29.8.2024, ausgestellt am 29.2.2024: Den Tag gibt es in beiden Monaten." },
    { id := "N-SR-undatiert", kind := .criminalRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := none, limit := some 3,
      description := "Strafregisterbescheinigung ohne lesbares Datum." },
    { id := "N-SR-spät-alt", kind := .criminalRecord, initiatedOn := ⟨2026, 2, 28⟩, eventOn := ⟨2026, 4, 15⟩,
      laterOn := some ⟨2026, 5, 4⟩, issued := some ⟨2026, 4, 28⟩, covers := .yes,
      description := "Verfahren vor dem 1.3.2026 eingeleitet; Bescheinigung nach der Angebotsöffnung ausgestellt, ihr Inhalt deckt den Tag der Öffnung ab." },
    { id := "N-SR-spät-neu", kind := .criminalRecord, initiatedOn := ⟨2026, 3, 1⟩, eventOn := ⟨2026, 4, 15⟩,
      laterOn := some ⟨2026, 5, 4⟩, issued := some ⟨2026, 4, 28⟩,
      description := "Derselbe Ablauf, einen Tag später eingeleitet; ausgestellt innerhalb der Frist nach § 80 Abs. 3." },
    { id := "N-SR-spät-Frist", kind := .criminalRecord, initiatedOn := ⟨2026, 3, 1⟩, eventOn := ⟨2026, 4, 15⟩,
      laterOn := some ⟨2026, 5, 4⟩, issued := some ⟨2026, 5, 5⟩, covers := .no,
      description := "Wie zuvor, erst nach Ablauf der Frist ausgestellt; der Inhalt sagt nichts über den Fristtag." },
    { id := "N-BF-spät", kind := .authorization, initiatedOn := ⟨2026, 3, 1⟩, eventOn := ⟨2026, 4, 15⟩,
      laterOn := some ⟨2026, 5, 4⟩, issued := some ⟨2026, 4, 28⟩, covers := .no,
      description := "Nachweis der Befugnis, nach der Angebotsöffnung ausgestellt, für den Tag der Öffnung ohne Aussage: Die Frist nach § 80 Abs. 3 hilft hier nicht." },
    { id := "N-BF-spät-Inhalt", kind := .authorization, initiatedOn := ⟨2026, 3, 1⟩, eventOn := ⟨2026, 4, 15⟩,
      laterOn := some ⟨2026, 5, 4⟩, issued := some ⟨2026, 4, 28⟩, covers := .yes,
      description := "Wie zuvor, der Registerauszug weist aber den Stand am Tag der Öffnung aus." },
    { id := "N-SV-neueste", kind := .socialInsurance, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := some ⟨2026, 9, 20⟩, limit := some 3,
      description := "Kontobestätigung, zuletzt ausgestellte, Inhalt am Tag der Öffnung zutreffend." },
    { id := "N-SV-überholt", kind := .socialInsurance, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := some ⟨2026, 9, 20⟩, limit := some 3, newest := .no,
      description := "Kontobestätigung; es gibt eine neuere, der Inhalt trifft am Tag der Öffnung aber noch zu." },
    { id := "N-RB-ungeklärt", kind := .taxArrears, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      issued := some ⟨2026, 9, 1⟩, limit := some 3, accurate := .unknown,
      description := "Rückstandsbescheinigung, zuletzt ausgestellte; ob seither ein Rückstand entstanden ist, ist ungeklärt." },
    { id := "N-VS-frisch", kind := .penaltyRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      checkedOn := some ⟨2026, 11, 2⟩, awardOn := some ⟨2026, 12, 1⟩, issued := some ⟨2026, 11, 2⟩,
      description := "Auskunft aus der Verwaltungsstrafevidenz, vom Auftraggeber bei der Prüfung eingeholt." },
    { id := "N-VS-Bezugstag", kind := .penaltyRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      checkedOn := some ⟨2026, 11, 2⟩, awardOn := some ⟨2026, 12, 1⟩, issued := some ⟨2026, 5, 20⟩,
      description := "Dieselbe Auskunft vom 20.5.2026: bei Öffnung und Prüfung unter, beim Zuschlag über sechs Monate alt." },
    { id := "N-VS-alt", kind := .wageRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      checkedOn := some ⟨2026, 11, 2⟩, awardOn := some ⟨2026, 12, 1⟩, issued := some ⟨2026, 4, 14⟩,
      description := "Auskunft nach § 35 LSD-BG, schon bei der Angebotsöffnung älter als sechs Monate." },
    { id := "N-VS-offen", kind := .penaltyRecord, initiatedOn := ⟨2026, 9, 1⟩, eventOn := ⟨2026, 10, 15⟩,
      checkedOn := some ⟨2026, 11, 2⟩, issued := some ⟨2026, 11, 2⟩,
      description := "Auskunft aus der Verwaltungsstrafevidenz; der Zuschlag steht noch aus." },
    { id := "N-DV-alt", kind := .penaltyRecord, procedure := .directAward, initiatedOn := ⟨2026, 9, 1⟩,
      eventOn := ⟨2026, 10, 15⟩, issued := some ⟨2025, 10, 15⟩,
      description := "Dieselbe Art Auskunft bei einer Direktvergabe, ein Jahr alt: § 82 gilt dort nicht." },
    { id := "N-NO-Teilnahme", kind := .capacity, procedure := .restrictedWithNotice, initiatedOn := ⟨2025, 9, 1⟩,
      eventOn := ⟨2025, 10, 1⟩, issued := some ⟨2025, 10, 2⟩, covers := .no,
      description := "Nicht offenes Verfahren mit Bekanntmachung aus 2025: Nachweis der Leistungsfähigkeit, einen Tag nach Ablauf der Teilnahmeantragsfrist ausgestellt." } ]

namespace Statement
  def award46 := "bvergg2018.46.3.award"
  def award47 := "bvergg2018.47.6.award"
  def excl46 := "bvergg2018.46.1.exclusive"
  def excl47 := "bvergg2018.47.1.exclusive"
  def six81 := "bvergg2018.81.2.six-months"
  def six82 := "bvergg2018.82.3.six-months"
  def six82o := "bvergg2018alt.82.3.six-months"
  def soc := "bvergg2018.82.2.z4.latest-social-insurance"
  def tax := "bvergg2018.82.2.z4.latest-tax-arrears"
  def soco := "bvergg2018alt.82.2.z4.latest-social-insurance"
  def taxo := "bvergg2018alt.82.2.z4.latest-tax-arrears"
  def later := "bvergg2018.79.2.reliability-and-capacity"
  def later1 := "bvergg2018.79.2.z1.submission-period"
  def later2 := "bvergg2018.79.2.z2.database-access"
  def later3 := "bvergg2018.79.2.z3.defect-period"
  def trans := "bvergg2018.376.6.z5.a.initiated"
end Statement

/-- Aussagen zu § 79 Abs. 1 je Verfahrensart, frühere und geltende Fassung. -/
def Procedure.statements : Procedure → String × String
  | .openProcedure => ("bvergg2018alt.79.z1.open", "bvergg2018.79.1.z1.open")
  | .restrictedWithNotice => ("bvergg2018alt.79.z2.restricted-notice", "bvergg2018.79.1.z2.restricted-notice")
  | .restrictedWithoutNotice => ("bvergg2018alt.79.z3.restricted-no-notice", "bvergg2018.79.1.z3.restricted-no-notice")
  | .negotiatedWithNotice => ("bvergg2018alt.79.z4.negotiated-notice", "bvergg2018.79.1.z4.negotiated-notice")
  | .negotiatedWithoutNotice => ("bvergg2018alt.79.z5.negotiated-no-notice", "bvergg2018.79.1.z5.negotiated-no-notice")
  | .openContest => ("bvergg2018alt.79.z6.open-contest", "bvergg2018.79.1.z6.open-contest")
  | .restrictedContest => ("bvergg2018alt.79.z7.restricted-contest", "bvergg2018.79.1.z7.restricted-contest")
  | .invitedContest => ("bvergg2018alt.79.z8.invited-contest", "bvergg2018.79.1.z8.invited-contest")
  | .directAward => (Statement.award46, Statement.award46)
  | .directAwardWithNotice => (Statement.award47, Statement.award47)

def allKinds : List Kind :=
  [.authorization, .wageRecord, .penaltyRecord, .criminalRecord, .insolvencyFile, .companyRegister, .socialInsurance,
   .taxArrears, .capacity]

def allProcedures : List Procedure :=
  [.openProcedure, .restrictedWithNotice, .restrictedWithoutNotice, .negotiatedWithNotice, .negotiatedWithoutNotice,
   .openContest, .restrictedContest, .invitedContest, .directAward, .directAwardWithNotice]

/-- Alle Aussagen, auf denen dieses Modul beruht. -/
def allStatements : List String :=
  (allProcedures.flatMap fun p => [p.statements.1, p.statements.2]).eraseDups ++
  [Statement.excl46, Statement.excl47, Statement.six81, Statement.six82, Statement.six82o, Statement.soc, Statement.tax,
   Statement.soco, Statement.taxo, Statement.later, Statement.later1, Statement.later2, Statement.later3, Statement.trans]

/-- Quellen einer Nachweisart bei gegebener Verfahrensart und Fassung. -/
def kindSources (kind : Kind) (procedure : Procedure) (new : Bool) : List String :=
  if procedure.direct then [if procedure == .directAward then Statement.excl46 else Statement.excl47]
  else match kind with
    | .wageRecord => [Statement.six81]
    | .penaltyRecord => [if new then Statement.six82 else Statement.six82o]
    | .socialInsurance => [if new then Statement.soc else Statement.soco]
    | .taxArrears => [if new then Statement.tax else Statement.taxo]
    | _ => []

def certificateSources (c : CertificateCase) : List String :=
  let new := newLaw c.initiatedOn
  [if new then c.procedure.statements.2 else c.procedure.statements.1, Statement.trans] ++
  kindSources c.kind c.procedure new ++
  (if new && c.laterOn.isSome && !c.procedure.direct then [Statement.later, Statement.later1] else [])

/-- Aus Gesetzestext und Lesarten abgeleitete Erwartungen, offene Ergebnisse ohne ihre Benennung. -/
def certificateExpected : List (Finding Bool) :=
  [.certain true, .certain true, .certain false, .open "", .certain true, .open "", .open "", .certain true,
   .certain false, .certain false, .open "", .certain true, .open "", .open "", .certain true, .open "",
   .certain false, .open "", .certain true, .certain false]

theorem certificate_cases_checked :
    (certificateCases.map fun c => (assess c).replaceOpen) = certificateExpected := by
  decide

theorem certificate_cases_ids_unique :
    (certificateCases.map (·.id)).eraseDups = certificateCases.map (·.id) := by
  decide

/-- Die Zählweise kann entscheiden: Am 31.8.2026 ist ein Nachweis vom 28.2.2026 rückwärts
    gerechnet noch nicht älter als sechs Monate, vorwärts gerechnet schon. -/
theorem counting_differs :
    withinMonths false 6 ⟨2026, 8, 31⟩ ⟨2026, 2, 28⟩ = true ∧
      withinMonths true 6 ⟨2026, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by
  decide

end Certificates

end BVergG2018
end AustrianLegalLean
