import AustrianLegalLean.Core

/-!
Tagesrechnung: Folgetag, Tage vor und zurück, Wochentag, Ostern, Feiertage und das
Verschieben eines Fristendes auf den nächsten offenen Tag.

Zwei Regeln für Tage, an denen eine Frist nicht enden kann:

* Verordnung (EWG, Euratom) Nr. 1182/71, Art. 3 Abs. 4: Feiertag, Sonntag, Sonnabend.
* § 33 Abs. 2 AVG (`NOR40254631`): Samstag, Sonntag, gesetzlicher Feiertag, Karfreitag oder
  24. Dezember.

Die gesetzlichen Feiertage stehen in Art. I § 1 Abs. 1 Feiertagsruhegesetz 1957
(`NOR40213432`). Die drei Texte sind im Manifest als `origin_evidence` verzeichnet;
`scripts/gegenprobe.py` liest die Tage daraus und rechnet sie unabhängig nach.
-/

namespace AustrianLegalLean

namespace Date

def next (a : Date) : Date :=
  if a.day < daysInMonth a.year a.month then ⟨a.year, a.month, a.day + 1⟩
  else if a.month < 12 then ⟨a.year, a.month + 1, 1⟩
  else ⟨a.year + 1, 1, 1⟩

def prev (a : Date) : Date :=
  if 1 < a.day then ⟨a.year, a.month, a.day - 1⟩
  else if 1 < a.month then ⟨a.year, a.month - 1, daysInMonth a.year (a.month - 1)⟩
  else ⟨a.year - 1, 12, 31⟩

def addDays (a : Date) : Nat → Date
  | 0 => a
  | n + 1 => (a.addDays n).next

def subDays (a : Date) : Nat → Date
  | 0 => a
  | n + 1 => (a.subDays n).prev

/-- Fortlaufende Tageszahl: Julianisches Datum plus 32045. -/
def serial (a : Date) : Nat :=
  let early := (14 - a.month) / 12
  let y := a.year + 4800 - early
  let m := a.month + 12 * early - 3
  a.day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400

def saturday (a : Date) : Bool := a.serial % 7 == 4
def sunday (a : Date) : Bool := a.serial % 7 == 5

/-- Ostersonntag im gregorianischen Kalender (Meeus, Jones, Butcher). -/
def easter (year : Nat) : Date :=
  let a := year % 19
  let b := year / 100
  let c := year % 100
  let g := (b + 1 - (b + 8) / 25) / 3
  let h := (19 * a + b + 15 - b / 4 - g) % 30
  let l := (32 + 2 * (b % 4) + 2 * (c / 4) - h - c % 4) % 7
  let m := (a + 11 * h + 22 * l) / 451
  let n := h + l + 114 - 7 * m
  ⟨year, n / 31, n % 31 + 1⟩

/-- Gesetzlicher Feiertag nach Art. I § 1 Abs. 1 Feiertagsruhegesetz 1957. -/
def holiday (a : Date) : Bool :=
  [(1, 1), (1, 6), (5, 1), (8, 15), (10, 26), (11, 1), (12, 8), (12, 25), (12, 26)].contains (a.month, a.day) ||
  -- Ostermontag, Christi Himmelfahrt, Pfingstmontag, Fronleichnam
  [1, 39, 50, 60].any fun n => a.serial == (easter a.year).serial + n

def goodFriday (a : Date) : Bool := a.serial + 2 == (easter a.year).serial

/-- Tage, an denen eine Frist nach Art. 3 Abs. 4 der Verordnung 1182/71 nicht endet. -/
def closedEu (a : Date) : Bool := a.saturday || a.sunday || a.holiday

/-- Tage, an denen eine Frist nach § 33 Abs. 2 AVG nicht endet. -/
def closedAvg (a : Date) : Bool := a.closedEu || a.goodFriday || (a.month == 12 && a.day == 24)

/-- Der erste Tag ab `a`, der nicht geschlossen ist, gesucht über höchstens `n` Tage. -/
def shift (closed : Date → Bool) : Nat → Date → Date
  | 0, a => a
  | n + 1, a => if closed a then shift closed n a.next else a

/-- Höchstens fünf geschlossene Tage folgen aufeinander (24. bis 28. Dezember, wenn der 24. ein
    Mittwoch ist). `scripts/check_fristen.py` rechnet das für jeden Tag von 2018 bis 2040 nach. -/
def nextOpen (closed : Date → Bool) (a : Date) : Date := shift closed 7 a

theorem next_calendar {a : Date} (h : a.calendar = true) : a.next.calendar = true := by
  have b := calendar_bounds h
  have d := daysInMonth_bounds a.year (a.month + 1)
  unfold next
  split
  · simp only [calendar, valid, Bool.and_eq_true, decide_eq_true_eq]
    have := daysInMonth_bounds a.year a.month
    omega
  · split
    · simp only [calendar, valid, Bool.and_eq_true, decide_eq_true_eq]
      omega
    · simp [calendar, valid, daysInMonth]

theorem le_next {a : Date} (h : a.calendar = true) : a.le a.next = true := by
  have b := calendar_bounds h
  have d := daysInMonth_bounds a.year a.month
  simp only [le, decide_eq_true_eq, next]
  split
  · simp only [ordinal]; omega
  · split <;> simp only [ordinal] <;> omega

/-- Außerhalb des Februars hängt die Monatslänge nicht vom Jahr ab. -/
theorem daysInMonth_fixed (year : Nat) {month : Nat} (feb : month ≠ 2) :
    daysInMonth year month = daysInMonth 2001 month := by
  simp [daysInMonth, feb]

private theorem month_table : ∀ k : Fin 12, k.val ≠ 0 → k.val ≠ 2 →
    (14 - (k.val + 1)) / 12 = (14 - k.val) / 12 ∧
    (153 * (k.val + 1 + 12 * ((14 - k.val) / 12) - 3) + 2) / 5 =
      (153 * (k.val + 12 * ((14 - k.val) / 12) - 3) + 2) / 5 + daysInMonth 2001 k.val := by
  decide

/-- Der Jahreszähler von `serial` wächst zum 1. März um 365 Tage, nach einem Schalttag um 366. -/
private theorem year_step (y : Nat) (len : Nat)
    (h : len = if y % 4 = 0 ∧ (y % 100 = 0 → y % 400 = 0) then 366 else 365) :
    365 * (y + 4800) + (y + 4800) / 4 - (y + 4800) / 100 + (y + 4800) / 400 =
      365 * (y + 4799) + (y + 4799) / 4 - (y + 4799) / 100 + (y + 4799) / 400 + len := by
  have four : (y + 4800) / 4 = (y + 4799) / 4 + if y % 4 = 0 then 1 else 0 := by split <;> omega
  have hundred : (y + 4800) / 100 = (y + 4799) / 100 + if y % 100 = 0 then 1 else 0 := by split <;> omega
  have fourHundred : (y + 4800) / 400 = (y + 4799) / 400 + if y % 400 = 0 then 1 else 0 := by split <;> omega
  have small : (y + 4799) / 100 ≤ y + 4799 := Nat.div_le_self _ _
  have a : y % 100 = 0 → y % 4 = 0 := by omega
  have b : y % 400 = 0 → y % 100 = 0 := by omega
  rw [four, hundred, fourHundred, h]
  generalize (y + 4799) / 4 = q at *
  generalize (y + 4799) / 100 = r at *
  generalize (y + 4799) / 400 = s at *
  by_cases h4 : y % 4 = 0 <;> by_cases h100 : y % 100 = 0 <;> by_cases h400 : y % 400 = 0 <;>
    simp [h4, h100, h400] at a b ⊢ <;> omega

/-- Der Folgetag hat die nächste Tageszahl, auch über Monats-, Jahres- und Schalttage hinweg. -/
theorem serial_next {a : Date} (h : a.calendar = true) : a.next.serial = a.serial + 1 := by
  have b := calendar_bounds h
  obtain ⟨y, m, d⟩ := a
  simp only at b
  by_cases hd : d < daysInMonth y m
  · simp only [next, hd, if_true, serial]
    omega
  have last : d = daysInMonth y m := by omega
  by_cases feb : m = 2
  · subst feb
    by_cases leap : y % 4 = 0 ∧ (y % 100 = 0 → y % 400 = 0)
    · have days : daysInMonth y 2 = 29 := by simpa [daysInMonth, Decidable.or_iff_not_imp_left] using leap
      rw [days] at last
      subst last
      have step := year_step y 366 (by rw [if_pos leap])
      have less1 : (y + 4799) / 100 ≤ y + 4799 := Nat.div_le_self _ _
      have less2 : (y + 4800) / 100 ≤ y + 4800 := Nat.div_le_self _ _
      simp [next, days, serial]
      generalize (y + 4800) / 4 = a1 at *; generalize (y + 4800) / 100 = a2 at *; generalize (y + 4800) / 400 = a3 at *
      generalize (y + 4799) / 4 = b1 at *; generalize (y + 4799) / 100 = b2 at *; generalize (y + 4799) / 400 = b3 at *
      omega
    · have days : daysInMonth y 2 = 28 := by
        simpa [daysInMonth, Decidable.or_iff_not_imp_left] using leap
      rw [days] at last
      subst last
      have step := year_step y 365 (by rw [if_neg leap])
      have less1 : (y + 4799) / 100 ≤ y + 4799 := Nat.div_le_self _ _
      have less2 : (y + 4800) / 100 ≤ y + 4800 := Nat.div_le_self _ _
      simp [next, days, serial]
      generalize (y + 4800) / 4 = a1 at *; generalize (y + 4800) / 100 = a2 at *; generalize (y + 4800) / 400 = a3 at *
      generalize (y + 4799) / 4 = b1 at *; generalize (y + 4799) / 100 = b2 at *; generalize (y + 4799) / 400 = b3 at *
      omega
  by_cases december : m = 12
  · subst december
    have days : daysInMonth y 12 = 31 := rfl
    rw [days] at last
    subst last
    simp [next, days, serial]
    omega
  · have small : m < 12 := by omega
    obtain ⟨early, offset⟩ := month_table ⟨m, small⟩ (by simp; omega) feb
    simp only at early offset
    subst last
    simp only [next, hd, if_false, small, if_true, serial, early, offset, daysInMonth_fixed y feb, Nat.lt_irrefl]
    omega

theorem addDays_calendar {a : Date} (h : a.calendar = true) (n : Nat) : (a.addDays n).calendar = true := by
  induction n with
  | zero => exact h
  | succ n ih => exact next_calendar ih

theorem serial_addDays {a : Date} (h : a.calendar = true) (n : Nat) : (a.addDays n).serial = a.serial + n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have := serial_next (addDays_calendar h n)
    simp only [addDays]
    omega

theorem prev_calendar {a : Date} (h : a.calendar = true) : a.prev.calendar = true := by
  have b := calendar_bounds h
  have d := daysInMonth_bounds a.year (a.month - 1)
  unfold prev
  split
  · simp only [calendar, valid, Bool.and_eq_true, decide_eq_true_eq]
    have := daysInMonth_bounds a.year a.month
    omega
  · split
    · simp only [calendar, valid, Bool.and_eq_true, decide_eq_true_eq]
      omega
    · simp [calendar, valid, daysInMonth]

theorem next_prev {a : Date} (h : a.calendar = true) (hy : 1 ≤ a.year) : a.prev.next = a := by
  have b := calendar_bounds h
  obtain ⟨y, m, d⟩ := a
  simp only at b hy
  unfold prev
  split
  · rename_i hd
    simp only at hd
    have : d - 1 < daysInMonth y m := by omega
    have back : d - 1 + 1 = d := by omega
    simp [next, this, back]
  · split
    · rename_i hd hm
      simp only at hd hm
      have : m - 1 < 12 := by omega
      have back : m - 1 + 1 = m := by omega
      have first : d = 1 := by omega
      simp [next, this, back, first]
    · rename_i hd hm
      simp only at hd hm
      simp [next, daysInMonth]
      omega

theorem subDays_facts {a : Date} (h : a.calendar = true) (n : Nat) (hy : n < a.year) :
    (a.subDays n).calendar = true ∧ a.year ≤ (a.subDays n).year + n ∧ (a.subDays n).serial + n = a.serial := by
  induction n with
  | zero => exact ⟨h, by simp [subDays], rfl⟩
  | succ n ih =>
    obtain ⟨c, y, s⟩ := ih (by omega)
    have back := next_prev c (by omega)
    have step := serial_next (prev_calendar c)
    rw [back] at step
    refine ⟨prev_calendar c, ?_, ?_⟩
    · have : (a.subDays n).year ≤ (a.subDays n).prev.year + 1 := by
        unfold prev
        split
        · simp
        · split <;> simp <;> omega
      simp only [subDays]
      omega
    · simp only [subDays]
      omega

theorem shift_calendar (closed : Date → Bool) (n : Nat) {a : Date} (h : a.calendar = true) :
    (shift closed n a).calendar = true := by
  induction n generalizing a with
  | zero => exact h
  | succ n ih =>
    simp only [shift]
    split
    · exact ih (next_calendar h)
    · exact h

theorem le_shift (closed : Date → Bool) (n : Nat) {a : Date} (h : a.calendar = true) :
    a.le (shift closed n a) = true := by
  induction n generalizing a with
  | zero => exact le_refl a
  | succ n ih =>
    simp only [shift]
    split
    · exact le_trans (le_next h) (ih (next_calendar h))
    · exact le_refl a

theorem nextOpen_of_open {closed : Date → Bool} {a : Date} (h : closed a = false) : nextOpen closed a = a := by
  simp [nextOpen, shift, h]

/-- Sind mehr Tage geschlossen, endet die Frist nie früher. -/
theorem shift_mono {closed more : Date → Bool} (sub : ∀ a, closed a = true → more a = true) (n : Nat) {a : Date}
    (h : a.calendar = true) : (shift closed n a).le (shift more n a) = true := by
  induction n generalizing a with
  | zero => exact le_refl a
  | succ n ih =>
    by_cases c : closed a = true
    · simp only [shift, c, sub a c, if_true]
      exact ih (next_calendar h)
    · have : shift closed (n + 1) a = a := by simp [shift, c]
      rw [this]
      exact le_shift more (n + 1) h

theorem closedAvg_of_closedEu (a : Date) (h : a.closedEu = true) : a.closedAvg = true := by
  simp [closedAvg, h]

example : easter 2018 = ⟨2018, 4, 1⟩ := by decide
example : easter 2025 = ⟨2025, 4, 20⟩ := by decide
example : easter 2026 = ⟨2026, 4, 5⟩ := by decide
example : easter 2027 = ⟨2027, 3, 28⟩ := by decide
example : (Date.mk 2000 1 1).saturday = true := by decide
-- Beispiel der Erläuterungen zu § 67 (69 BlgNR XXVI. GP): 30 Tage ab 1. März 2016 enden am 31. März 2016.
set_option maxRecDepth 4000 in
example : (Date.mk 2016 3 1).addDays 30 = ⟨2016, 3, 31⟩ := by decide

end Date
end AustrianLegalLean
