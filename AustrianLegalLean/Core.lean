import Std
/-!
Gemeinsame Grundlagen: Belege, Kalenderdaten und Wertintervalle.

Nur ausdrücklich festgestellte Tatsachen gehen als Prämissen ein. Eine
unbekannte oder strittige Feststellung bleibt sichtbar und wird nicht durch
Annahme ersetzt. Kalenderdaten werden direkt verglichen; ein Stichtag ist der
Tag, an dem eine Vorschrift gilt (einschließlich der Grenztage).
-/

namespace AustrianLegalLean

/-- Beleglage einer Fallfeststellung. -/
inductive Evidence where
  | yes | no | unknown | disputed
  deriving BEq, DecidableEq, Repr, Inhabited

/-- Wahrheitswerte, die nach der Beleglage in Betracht kommen. -/
def Evidence.options : Evidence → List Bool
  | .yes => [true]
  | .no => [false]
  | .unknown | .disputed => [true, false]

def Evidence.settled : Evidence → Bool
  | .yes | .no => true
  | .unknown | .disputed => false

/-- Ein Kalenderdatum. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving BEq, DecidableEq, Repr

namespace Date

/-- Laufende Nummer im Kalender: Jahr, Monat und Tag gehen ordnungstreu ein. -/
def ordinal (a : Date) : Nat := (a.year * 12 + (a.month - 1)) * 31 + a.day

/-- `a` liegt vor oder an `b`. -/
def le (a b : Date) : Bool := a.ordinal ≤ b.ordinal

/-- Ein gültiges Kalenderdatum. -/
def valid (a : Date) : Bool :=
  1 ≤ a.month && a.month ≤ 12 && 1 ≤ a.day && a.day ≤ 31

/-- Zahl der Tage eines Monats im gregorianischen Kalender. -/
def daysInMonth (year month : Nat) : Nat :=
  if month == 2 then (if year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) then 29 else 28)
  else if month == 4 || month == 6 || month == 9 || month == 11 then 30 else 31

/-- Ein Tag, den es im Kalender gibt (Monatslängen und Schaltjahre). -/
def calendar (a : Date) : Bool := a.valid && a.day ≤ daysInMonth a.year a.month

theorem valid_of_calendar {a : Date} (h : a.calendar = true) : a.valid = true := by
  simp only [calendar, Bool.and_eq_true] at h
  exact h.1

/-- Tag im Format JJJJ-MM-TT. -/
def render (a : Date) : String :=
  s!"{a.year}-{if a.month < 10 then "0" else ""}{a.month}-{if a.day < 10 then "0" else ""}{a.day}"

/-- Kurzform wie im Gesetzestext: 1.1.2026. -/
def short (a : Date) : String := s!"{a.day}.{a.month}.{a.year}"

theorem le_refl (a : Date) : a.le a = true := by
  simp [le]

theorem le_antisymm {a b : Date} (am1 : 1 ≤ a.month) (am2 : a.month ≤ 12) (ad1 : 1 ≤ a.day)
    (ad2 : a.day ≤ 31) (bm1 : 1 ≤ b.month) (bm2 : b.month ≤ 12) (bd1 : 1 ≤ b.day) (bd2 : b.day ≤ 31)
    (h1 : a.le b = true) (h2 : b.le a = true) : a = b := by
  simp only [le, decide_eq_true_eq] at h1 h2
  simp only [ordinal] at h1 h2
  have key : a.year = b.year ∧ a.month = b.month ∧ a.day = b.day := by omega
  obtain ⟨y, m, d⟩ := key
  cases a
  cases b
  simp only [Date.mk.injEq]
  exact ⟨y, m, d⟩

theorem le_antisymm_of_valid {a b : Date} (ha : a.valid = true) (hb : b.valid = true)
    (h1 : a.le b = true) (h2 : b.le a = true) : a = b := by
  have a1 : ((1 ≤ a.month ∧ a.month ≤ 12) ∧ 1 ≤ a.day) ∧ a.day ≤ 31 := by
    simpa [valid] using ha
  have b1 : ((1 ≤ b.month ∧ b.month ≤ 12) ∧ 1 ≤ b.day) ∧ b.day ≤ 31 := by
    simpa [valid] using hb
  exact le_antisymm a1.1.1.1 a1.1.1.2 a1.1.2 a1.2 b1.1.1.1 b1.1.1.2 b1.1.2 b1.2 h1 h2

theorem le_trans {a b c : Date} (h1 : a.le b = true) (h2 : b.le c = true) : a.le c = true := by
  simp only [le, decide_eq_true_eq] at h1 h2 ⊢
  exact Nat.le_trans h1 h2

theorem le_total (a b : Date) : a.le b = true ∨ b.le a = true := by
  simp only [le, decide_eq_true_eq]
  exact Nat.le_total a.ordinal b.ordinal

/-! ### Monatsrechnung

Regel für das Monatsende: Fehlt der Tag im Zielmonat, gilt dessen letzter Tag
(Art. 3 Abs. 2 lit. c Unterabs. 2 der Verordnung 1182/71 und § 902 Abs. 2 ABGB,
beide für Fristen, die vorwärts laufen). -/

/-- Laufende Nummer des Monats. -/
def monthIndex (a : Date) : Nat := a.year * 12 + (a.month - 1)

/-- Der Tag `day` im Monat mit der laufenden Nummer `index`, höchstens dessen letzter Tag. -/
def inMonth (index day : Nat) : Date :=
  ⟨index / 12, index % 12 + 1, min day (daysInMonth (index / 12) (index % 12 + 1))⟩

def plusMonths (a : Date) (n : Nat) : Date := inMonth (a.monthIndex + n) a.day

def minusMonths (a : Date) (n : Nat) : Date := inMonth (a.monthIndex - n) a.day

theorem daysInMonth_bounds (year month : Nat) :
    28 ≤ daysInMonth year month ∧ daysInMonth year month ≤ 31 := by
  simp only [daysInMonth]
  repeat' split
  all_goals omega

theorem ordinal_inMonth (index day : Nat) :
    (inMonth index day).ordinal =
      index * 31 + min day (daysInMonth (index / 12) (index % 12 + 1)) := by
  simp only [inMonth, ordinal]
  have : index / 12 * 12 + (index % 12 + 1 - 1) = index := by omega
  rw [this]

theorem ordinal_eq (a : Date) : a.ordinal = a.monthIndex * 31 + a.day := rfl

theorem monthIndex_div {a : Date} (h1 : 1 ≤ a.month) (h2 : a.month ≤ 12) :
    a.monthIndex / 12 = a.year ∧ a.monthIndex % 12 + 1 = a.month := by
  simp only [monthIndex]
  omega

theorem calendar_bounds {a : Date} (h : a.calendar = true) :
    1 ≤ a.month ∧ a.month ≤ 12 ∧ 1 ≤ a.day ∧ a.day ≤ daysInMonth a.year a.month := by
  simp only [calendar, valid, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Die Monatsrechnung liefert immer einen Tag, den es gibt. -/
theorem inMonth_calendar (index : Nat) {day : Nat} (h : 1 ≤ day) : (inMonth index day).calendar = true := by
  have b := daysInMonth_bounds (index / 12) (index % 12 + 1)
  simp only [calendar, valid, inMonth, Bool.and_eq_true, decide_eq_true_eq]
  omega

private theorem backward_of_forward {t i dt di x y n : Nat} (hn : n ≤ t)
    (h : t * 31 + dt ≤ (i + n) * 31 + min di x) : (t - n) * 31 + min dt y ≤ i * 31 + di := by
  have a := Nat.min_le_left di x
  have c := Nat.min_le_left dt y
  omega

/-- Vorwärts gerechnet ist nie milder: Reicht die Frist ab dem Ausstellungstag bis zum
    Bezugstag, liegt die Ausstellung auch nicht vor dem rückwärts gerechneten Grenztag. -/
theorem minusMonths_le_of_le_plusMonths {day issued : Date} {n : Nat} (hn : n ≤ day.monthIndex)
    (h : day.le (issued.plusMonths n) = true) : (day.minusMonths n).le issued = true := by
  simp only [le, decide_eq_true_eq, plusMonths, minusMonths, ordinal_inMonth] at h ⊢
  rw [ordinal_eq] at h ⊢
  exact backward_of_forward hn h

/-- Gibt es den Tag des Bezugstags auch im Zielmonat, führen beide Rechenwege zum selben
    Ergebnis. Sie können nur am Monatsende auseinandergehen. -/
theorem le_plusMonths_iff {day issued : Date} {n : Nat} (hd : day.calendar = true)
    (hi : issued.calendar = true) (hn : n ≤ day.monthIndex)
    (sameDay : day.day ≤ daysInMonth ((day.monthIndex - n) / 12) ((day.monthIndex - n) % 12 + 1)) :
    day.le (issued.plusMonths n) = true ↔ (day.minusMonths n).le issued = true := by
  refine ⟨minusMonths_le_of_le_plusMonths hn, fun h => ?_⟩
  have bi := calendar_bounds hi
  have bd := calendar_bounds hd
  have md := monthIndex_div bd.1 bd.2.1
  simp only [le, decide_eq_true_eq, plusMonths, minusMonths, ordinal_inMonth] at h ⊢
  rw [ordinal_eq] at h ⊢
  rw [Nat.min_eq_left sameDay] at h
  have b1 := daysInMonth_bounds ((issued.monthIndex + n) / 12) ((issued.monthIndex + n) % 12 + 1)
  have b3 := daysInMonth_bounds day.year day.month
  have b4 := daysInMonth_bounds issued.year issued.month
  by_cases same : issued.monthIndex + n = day.monthIndex
  · rw [same, md.1, md.2]
    have : day.day ≤ min issued.day (daysInMonth day.year day.month) := Nat.le_min.mpr ⟨by omega, bd.2.2.2⟩
    omega
  · have : 1 ≤ min issued.day (daysInMonth ((issued.monthIndex + n) / 12) ((issued.monthIndex + n) % 12 + 1)) :=
      Nat.le_min.mpr ⟨bi.2.2.1, by omega⟩
    omega

/-- Wer später beginnt, endet nicht früher. -/
theorem plusMonths_mono {a b : Date} (n : Nat) (ha : a.calendar = true) (hb : b.calendar = true)
    (h : a.le b = true) : (a.plusMonths n).le (b.plusMonths n) = true := by
  have ba := calendar_bounds ha
  have bb := calendar_bounds hb
  have da := daysInMonth_bounds a.year a.month
  have db := daysInMonth_bounds b.year b.month
  simp only [le, decide_eq_true_eq, plusMonths, ordinal_inMonth] at h ⊢
  rw [ordinal_eq, ordinal_eq] at h
  by_cases same : a.monthIndex = b.monthIndex
  · rw [same] at h ⊢
    have : min a.day (daysInMonth ((b.monthIndex + n) / 12) ((b.monthIndex + n) % 12 + 1)) ≤
        min b.day (daysInMonth ((b.monthIndex + n) / 12) ((b.monthIndex + n) % 12 + 1)) :=
      Nat.le_min.mpr ⟨Nat.le_trans (Nat.min_le_left _ _) (by omega), Nat.min_le_right _ _⟩
    omega
  · have m1 := daysInMonth_bounds ((a.monthIndex + n) / 12) ((a.monthIndex + n) % 12 + 1)
    have m2 := daysInMonth_bounds ((b.monthIndex + n) / 12) ((b.monthIndex + n) % 12 + 1)
    have h1 := Nat.min_le_right a.day (daysInMonth ((a.monthIndex + n) / 12) ((a.monthIndex + n) % 12 + 1))
    have : 1 ≤ min b.day (daysInMonth ((b.monthIndex + n) / 12) ((b.monthIndex + n) % 12 + 1)) :=
      Nat.le_min.mpr ⟨bb.2.2.1, by omega⟩
    omega

example : (Date.mk 2026 8 31).minusMonths 6 = ⟨2026, 2, 28⟩ := by decide
example : (Date.mk 2024 8 31).minusMonths 6 = ⟨2024, 2, 29⟩ := by decide
example : (Date.mk 2026 1 15).minusMonths 3 = ⟨2025, 10, 15⟩ := by decide
example : (Date.mk 2026 8 31).plusMonths 6 = ⟨2027, 2, 28⟩ := by decide

end Date

/-- Abgeschlossenes Intervall geschätzter Werte in Euro ohne Umsatzsteuer. -/
structure Interval where
  low : Nat
  high : Nat
  deriving BEq, DecidableEq, Repr

def Interval.valid (i : Interval) : Bool := i.low ≤ i.high

/-- Für jeden Wert des Intervalls ggf. dieselbe Rechtsfolge. -/
inductive Finding (α : Type) where
  | certain (outcome : α)
  | open (reason : String)
  deriving BEq, DecidableEq, Repr

def Finding.certain? [BEq α] (f : Finding α) (outcome : α) : Bool :=
  match f with
  | .certain outcome' => outcome' == outcome
  | .open _ => false

def Finding.isOpen (f : Finding α) : Bool :=
  match f with
  | .open _ => true
  | .certain _ => false

/-- Ersetzt die Benennung einer offenen Stelle durch einen leeren Text. -/
def Finding.replaceOpen [BEq α] (f : Finding α) : Finding α :=
  match f with
  | .open _ => .open ""
  | .certain outcome => .certain outcome

end AustrianLegalLean
