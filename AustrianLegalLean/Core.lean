import Std
/-!
Gemeinsame Grundlagen: Belege, Kalenderdaten und Wertintervalle.

Nur ausdrücklich festgestellte Tatsachen gehen als Prämissen ein. Eine
unbekannte oder strittige Feststellung bleibt sichtbar und wird nicht durch
Annahme ersetzt. Kalenderdaten werden direkt verglichen; ein Stichtag ist der
Tag, an dem eine Vorschrift gilt (einschließlich der Grenztage).
-/

namespace AustrianLegalLean

abbrev Tick := Nat

/-- Beleglage einer Fallfeststellung. -/
inductive Evidence where
  | yes | no | unknown | disputed
  deriving BEq, DecidableEq, Repr, Inhabited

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

def lt (a b : Date) : Bool := a.le b && a != b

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

end Date

/-- Abgeschlossenes Intervall geschätzter Werte in Euro ohne Umsatzsteuer. -/
structure Interval where
  low : Nat
  high : Nat
  deriving BEq, DecidableEq, Repr

def Interval.valid (i : Interval) : Bool := i.low ≤ i.high

def Interval.member (i : Interval) (value : Nat) : Bool := i.low ≤ value && value ≤ i.high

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
