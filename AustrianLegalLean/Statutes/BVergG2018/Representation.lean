import AustrianLegalLean.Statutes.BVergG2018.Signatures

/-!
§§ 127, 138 und 141 BVergG 2018 – wer das Angebot für den Bieter unterschreiben kann.

`Signatures.lean` nimmt als gegeben an, ob die Erklärung den Bieter bindet. Hier wird das aus
Firmenbuch, weiteren Unterschriften und Vollmacht abgeleitet. Das Gesetz sagt dazu nur
„rechtsgültige Unterfertigung“; die Regeln folgen VwGH 15.12.2006, 2005/04/0091 (BVergG 1997), und
22.4.2010, 2008/04/0077 (BVergG 2006). Dass sie nach dem BVergG 2018 weiter gelten, ist unsere
Lesart (Review-Bogen L39).

Zeitpunkte sind Sekunden gegenüber dem Ende der Angebotsfrist: 0 ist das Fristende, −3600 eine
Stunde davor.
-/

namespace AustrianLegalLean

namespace BVergG2018

namespace Suitability

/-- Vertretungsmacht der unterzeichnenden Person laut Firmenbuch. -/
inductive Registered where
  | sole
  /-- Nur gemeinsam mit einer weiteren Person. -/
  | joint
  | none
  deriving DecidableEq, Repr

/-- Zeitraum, in dem die Vollmacht nach den Belegen erteilt wurde. Mit `span := 0` steht der
    Zeitpunkt fest; trägt die Vollmacht nur ein Datum, umfasst er den ganzen Tag. -/
structure Granted where
  earliest : Int
  span : Nat := 0
  deriving DecidableEq, Repr

def Granted.latest (g : Granted) : Int := g.earliest + g.span

/-- War die Vollmacht spätestens zum Zeitpunkt `limit` erteilt? -/
def Granted.by (g : Granted) (limit : Int) : List Bool :=
  if g.latest ≤ limit then [true] else if limit < g.earliest then [false] else [false, true]

inductive Authority where
  /-- Es gibt keine Vollmacht. -/
  | none
  /-- Es liegt keine vor, und der Bieter wurde dazu nicht gefragt. -/
  | unasked
  /-- `valid`: erteilt von den Personen, deren Mitwirkung sonst fehlt, und für dieses Angebot. -/
  | granted (valid : Evidence) (time : Granted)
  deriving DecidableEq, Repr

def Authority.answers : Authority → List Bool
  | .none => [false]
  | .unasked => [false, true]
  | .granted valid time => valid.options.flatMap fun v => (time.by 0).map fun t => v && t

structure Signing where
  registered : Registered
  /-- Eine Person, mit der gemeinsam vertreten wird, hat bis zum Fristende auch unterschrieben. -/
  cosigned : Evidence := .no
  authority : Authority := .unasked
  /-- Die Vollmacht lag dem Angebot bei. -/
  attached : Bool := false
  deriving DecidableEq, Repr

/-- Ist das Angebot für den Bieter rechtsgültig unterfertigt?

    Wortlaut [bvergg2018.127.1.z9.paper-offer]: „bei Angeboten in Papierform Datum und
      rechtsgültige Unterfertigung des Bieters“ -/
def Signing.answers (s : Signing) : List Bool :=
  match s.registered with
  | .sole => [true]
  | .joint => s.cosigned.options.flatMap fun c => if c then [true] else s.authority.answers
  | .none => s.authority.answers

/-- Muss der Auftraggeber die Vertretungsmacht klären, bevor er ausscheidet?

    Wortlaut [bvergg2018.138.1.clarification]: „werden Mängel festgestellt, so ist, sofern die
      Unklarheiten für die Beurteilung der Angebote von Bedeutung sind, vom Bieter eine
      verbindliche Aufklärung zu verlangen“ -/
def Signing.clarify (s : Signing) : List Bool := [s.answers.contains true && s.answers.contains false]

/-- Beleglage zur Bindung, wie `Signatures.SignatureCase` sie als Angabe braucht. -/
def Signing.binding (s : Signing) : Evidence :=
  if s.answers.contains true then if s.answers.contains false then .unknown else .yes else .no

/-- Zeitliche Vorgabe der Ausschreibung für die Vollmacht: Sie muss vor der Unterfertigung des
    Angebots unterschrieben sein. -/
structure PowerDemand where
  /-- Die Vorgabe erfasst diesen Fall. Offen ist das etwa, wenn sie nur für Personen gilt, die im
      Firmenbuch nicht als vertretungsbefugt stehen, und die Person dort als gemeinsam
      vertretungsbefugt steht. -/
  applies : Evidence
  signedAt : Int
  time : Granted
  deriving DecidableEq, Repr

def PowerDemand.answers (p : PowerDemand) : List Bool :=
  p.applies.options.flatMap fun a => p.time.by (if a then p.signedAt - 1 else 0)

theorem Granted.by_in_time {g : Granted} {limit : Int} (h : g.latest ≤ limit) : g.by limit = [true] := by
  simp [Granted.by, h]

theorem Granted.by_late {g : Granted} {limit : Int} (h : limit < g.earliest) : g.by limit = [false] := by
  have : ¬ g.latest ≤ limit := by unfold Granted.latest; omega
  simp [Granted.by, this, h]

theorem sole_signature_binds (s : Signing) (h : s.registered = .sole) : s.answers = [true] := by
  simp [Signing.answers, h]

/-- Wer nur gemeinsam vertritt und allein ohne Vollmacht unterschreibt, bindet den Bieter nicht. -/
theorem joint_alone_never_binds (s : Signing) (h : s.registered = .joint) (alone : s.cosigned = .no)
    (none : s.authority = .none) : s.answers = [false] := by
  simp [Signing.answers, h, alone, none, Evidence.options, Authority.answers]

/-- Eine wirksame, bis zum Fristende erteilte Vollmacht genügt immer, gleich was im Firmenbuch
    steht. -/
theorem power_in_time_binds (s : Signing) (time : Granted) (h : s.authority = .granted .yes time)
    (inTime : time.latest ≤ 0) : ∀ x ∈ s.answers, x = true := by
  have auth : s.authority.answers = [true] := by
    simp [h, Authority.answers, Evidence.options, Granted.by_in_time inTime]
  intro x hx
  unfold Signing.answers at hx
  rw [auth] at hx
  split at hx
  · simpa using hx
  · obtain ⟨c, _, hc⟩ := List.mem_flatMap.mp hx
    cases c <;> simpa using hc
  · simpa using hx

/-- Eine erst nach dem Fristende erteilte Vollmacht hilft nie. -/
theorem late_power_never_binds (s : Signing) (valid : Evidence) (time : Granted) (h : s.authority = .granted valid time)
    (late : 0 < time.earliest) (notSole : s.registered ≠ .sole) (alone : s.cosigned = .no) :
    ∀ x ∈ s.answers, x = false := by
  have auth : ∀ x ∈ s.authority.answers, x = false := by
    simp [h, Authority.answers, Granted.by_late late]
  intro x hx
  unfold Signing.answers at hx
  split at hx
  · contradiction
  · simp only [alone, Evidence.options, List.flatMap_cons, List.flatMap_nil, List.append_nil] at hx
    exact auth x (by simpa using hx)
  · exact auth x hx

/-- Ob die Vollmacht dem Angebot beilag, ist für die Rechtsgültigkeit ohne Belang. -/
theorem attachment_irrelevant (s : Signing) (attached : Bool) :
    { s with attached := attached }.answers = s.answers := rfl

/-- Aufzuklären ist genau dann, wenn beide Ergebnisse möglich sind. -/
theorem clarify_iff (s : Signing) : s.clarify = [true] ↔ true ∈ s.answers ∧ false ∈ s.answers := by
  simp [Signing.clarify]

/-- Fehlt die Vollmacht nur in den Unterlagen, darf nicht ohne Rückfrage ausgeschieden werden. -/
theorem unasked_joint_needs_clarification (s : Signing) (h : s.registered = .joint) (alone : s.cosigned = .no)
    (open_ : s.authority = .unasked) : s.clarify = [true] := by
  simp [Signing.clarify, Signing.answers, h, alone, open_, Evidence.options, Authority.answers]

/-- Reicht der belegte Zeitraum über das Fristende hinaus, bleibt offen, ob rechtzeitig. -/
theorem date_only_stays_open (g : Granted) (before : g.earliest ≤ 0) (after : 0 < g.latest) :
    g.by 0 = [false, true] := by
  have a : ¬ g.latest ≤ 0 := by omega
  have b : ¬ 0 < g.earliest := by omega
  simp [Granted.by, a, b]

/-- Die Vorgabe „vor der Unterfertigung“ ist nie milder als das Fristende: Wer sie einhält und
    rechtzeitig unterschreibt, hat die Vollmacht auch rechtzeitig. -/
theorem before_signing_is_in_time (g : Granted) (signedAt : Int) (offer : signedAt ≤ 0)
    (h : g.by (signedAt - 1) = [true]) : g.by 0 = [true] := by
  apply Granted.by_in_time
  unfold Granted.by at h
  split at h
  · omega
  · split at h <;> simp at h

/-- Umgekehrt nicht: Eine Vollmacht zwischen Unterfertigung und Fristende bindet den Bieter,
    verfehlt aber die Vorgabe. -/
theorem before_signing_is_stricter : ∃ (g : Granted) (signedAt : Int),
    signedAt ≤ 0 ∧ g.by 0 = [true] ∧ g.by (signedAt - 1) = [false] :=
  ⟨⟨-1800, 0⟩, -3600, by decide, by decide, by decide⟩

/-- Verbindung zur Signaturprüfung: Steht fest, dass die Unterschrift den Bieter nicht bindet, ist
    der Mangel nicht behebbar, auch bei qualifizierter Signatur. -/
theorem not_binding_not_repairable (s : Signing) (h : s.binding = .no) (f : Signatures.Facts)
    (r : Signatures.Reading) (kind : f.document ≠ .evidence) (from_ : f.binding ∈ s.binding.options) :
    Signatures.outcome f r = .excluded := by
  refine Signatures.not_binding_excluded f r kind ?_
  simpa [h, Evidence.options] using from_

end Suitability

end BVergG2018
end AustrianLegalLean
