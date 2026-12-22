import AustrianLegalLean.Statutes.BVergG2018.Cases

/-!
Lose zu § 14 Abs. 3 und 4, § 15 Abs. 4 und 5 sowie § 16 Abs. 5 und 6 BVergG 2018.

Ein Losfall nennt alle Lose mit ihrem geschätzten Wert und die vom
Auftraggeber für den Unterschwellenbereich ausgewählten Lose. Ausgewertet wird
jedes Los für jeden in Betracht kommenden Schwellenwert.
-/

namespace AustrianLegalLean.BVergG2018

/-- Ein Vergabevorgang mit Losen. -/
structure LotCase where
  id : String
  description : String
  kind : ContractKind
  /-- Dienstleistungsauftrag gemäß Anhang XVI (§ 16 Abs. 5 verweist auf § 12 Abs. 1 Z 1 bis 3). -/
  socialServices : Evidence := .no
  listedInAnnexIII : Evidence
  on : Date
  lots : List Lot
  deriving BEq, DecidableEq, Repr

/-- Losgrenze und Ausnahme unterscheiden nur Bauaufträge von den übrigen (§ 14 Abs. 3; § 15 Abs. 4, § 16 Abs. 5). -/
def LotCase.works (c : LotCase) : Bool := c.kind == .works

/-- Bei Bauaufträgen gilt § 12 Abs. 1 Z 4, bei Dienstleistungen gemäß Anhang XVI
    Z 2 (§ 16 Abs. 5 und 6: "Z 1 bis 3"), sonst die Schwellenwerte der Liefer- und
    Dienstleistungsaufträge nach der Beleglage zur Auftraggeberkategorie. -/
def lotCandidates (c : LotCase) : List Nat :=
  match c.kind with
  | .works => [worksThreshold c.on]
  | .services => serviceCandidates c.socialServices c.listedInAnnexIII c.on
  | .supplies => supplyCandidates c.listedInAnnexIII c.on

/-- Auswertbar ist ein Losfall mit einem Kalendertag ab dem Inkrafttreten des Gesetzes. -/
def LotCase.wellFormed (c : LotCase) : Bool := dateUsable c.on

/-- Für Lose einer Dienstleistung gemäß Anhang XVI kommt nur der Schwellenwert
    der Z 2 in Betracht, unabhängig von der Auftraggeberkategorie. -/
theorem lotCandidates_social (c : LotCase) (service : c.kind = .services)
    (social : c.socialServices = .yes) : lotCandidates c = [socialServicesThreshold] := by
  simp [lotCandidates, serviceCandidates, service, social]

/-- Auswertung eines Loses: sicher, wenn jeder in Betracht kommende
    Schwellenwert denselben Bereich ergibt, sonst offen. -/
def lotFinding (c : LotCase) (lot : Lot) : Finding Range :=
  if c.wellFormed = false then .open (String.intercalate "; " (dateDefects c.on))
  else if ((lotCandidates c).map fun t => lotRange t c.works c.lots lot).all fun x => decide (x = .ober) then
    .certain .ober
  else if ((lotCandidates c).map fun t => lotRange t c.works c.lots lot).all fun x => decide (x = .unter) then
    .certain .unter
  else .open "Schwellenwert hängt von der ungeklärten oder strittigen Auftraggeberkategorie oder Einstufung gemäß Anhang XVI ab"

/-- Ein sicheres Ergebnis eines Loses gilt für jeden in Betracht kommenden Schwellenwert. -/
theorem lotFinding_sound (c : LotCase) (lot : Lot) (finding : lotFinding c lot = .certain r)
    (t : Nat) (mem : t ∈ lotCandidates c) : lotRange t c.works c.lots lot = r := by
  simp only [lotFinding] at finding
  split at finding
  · simp at finding
  split at finding
  · rename_i allOber
    have member := (List.all_eq_true.mp allOber) _ (List.mem_map_of_mem mem)
    simp only [decide_eq_true_eq] at member
    cases finding
    exact member
  split at finding
  · rename_i allUnter
    have member := (List.all_eq_true.mp allUnter) _ (List.mem_map_of_mem mem)
    simp only [decide_eq_true_eq] at member
    cases finding
    exact member
  · simp at finding

/-- Ein sicheres Ergebnis eines Loses setzt einen auswertbaren Stichtag voraus. -/
theorem lotFinding_wellFormed (c : LotCase) (lot : Lot) {r : Range}
    (finding : lotFinding c lot = .certain r) : c.wellFormed = true := by
  cases wf : c.wellFormed with
  | true => rfl
  | false => simp [lotFinding, wf] at finding

/-- Lose der Fälle. -/
def lotA : Lot := { value := 3000000, selected := false }
def lotB : Lot := { value := 2500000, selected := false }
def lotC : Lot := { value := 900000, selected := true }
def lotD : Lot := { value := 400000, selected := true }
def lotE : Lot := { value := 500000, selected := true }
def lotAtLimit : Lot := { value := 1000000, selected := true }
def lotMid : Lot := { value := 4000000, selected := false }
def lotThird : Lot := { value := 300000, selected := true }

def lotCases : List LotCase :=
  let worksCase id description lots : LotCase :=
    { id, description, kind := .works, listedInAnnexIII := .yes, on := today, lots }
  let supplyCase id annexIII description lots : LotCase :=
    { id, description, kind := .supplies, listedInAnnexIII := annexIII, on := today, lots }
  [
    worksCase "L-B-2026" "Bauauftrag in vier Losen: 3 000 000, 2 500 000, 900 000 und 400 000 Euro.
      Die beiden kleinen Lose sind ausgewählt; ihr Wert bleibt unter 20 % von 6 800 000 Euro."
      [lotA, lotB, lotC, lotD],
    worksCase "L-B-2026-toomuch"
      "Wie L-B-2026, zusätzlich ist ein Los über 500 000 Euro ausgewählt: 1 800 000 Euro übersteigen 20 %."
      [lotA, lotB, lotC, lotD, lotE],
    worksCase "L-B-2026-limit"
      "Wie L-B-2026, das Los über 900 000 Euro hat nun genau 1 000 000 Euro. Es ist nicht unter der Losgrenze.
      Das Los über 400 000 Euro bleibt ausgewählt und unter 20 %."
      [lotA, lotB, lotAtLimit, lotD],
    worksCase "L-B-2026-below"
      "Bauauftrag in drei Losen: 4 000 000, 1 000 000 und 300 000 Euro, Gesamt 5 300 000 Euro.
      Der kumulierte Wert erreicht 5 404 000 Euro nicht."
      [lotMid, lotAtLimit, lotThird],
    supplyCase "L-L-2026" .no
      "Lieferauftrag eines übrigen Auftraggebers in drei Losen: 150 000, 90 000 und 60 000 Euro.
      Das ausgewählte Los erreicht genau 20 % von 300 000 Euro."
      [{ value := 150000, selected := false }, { value := 90000, selected := false },
        { value := 60000, selected := true }],
    supplyCase "L-L-2026-toomuch" .no
      "Lieferauftrag eines übrigen Auftraggebers: 150 000, 50 000, 50 000 und 30 000 Euro.
      Die drei ausgewählten Lose erreichen 130 000 Euro und übersteigen 20 % von 280 000 Euro."
      [{ value := 150000, selected := false }, { value := 50000, selected := true },
        { value := 50000, selected := true }, { value := 30000, selected := true }],
    supplyCase "L-L-2026-below" .no
      "Lieferauftrag eines übrigen Auftraggebers: 120 000 und 60 000 Euro, Gesamt 180 000 Euro.
      Der kumulierte Wert erreicht 216 000 Euro nicht."
      [{ value := 120000, selected := false }, { value := 60000, selected := true }],
    supplyCase "L-L?-2026" .unknown
      "Lieferauftrag mit ungeklärter Auftraggeberkategorie: 150 000, 90 000 und 60 000 Euro.
      Beide Schwellenwerte (140 000 und 216 000 Euro) sind vom Gesamtwert 300 000 Euro erreicht."
      [{ value := 150000, selected := false }, { value := 90000, selected := false },
        { value := 60000, selected := true }],
    supplyCase "L-L?-2026-mid" .unknown
      "Lieferauftrag mit ungeklärter Auftraggeberkategorie: 120 000 und 60 000 Euro, Gesamt 180 000 Euro.
      Der Gesamtwert erreicht 140 000 Euro, aber nicht 216 000 Euro."
      [{ value := 120000, selected := false }, { value := 60000, selected := true }],
    { id := "L-S-2026", kind := .services, socialServices := .yes, listedInAnnexIII := .unknown, on := today,
      description := "Dienstleistungsauftrag gemäß Anhang XVI in drei Losen: 150 000, 90 000 und 60 000 Euro.
      Der Gesamtwert 300 000 Euro erreicht 750 000 Euro nicht; die Auftraggeberkategorie ist ohne Belang.",
      lots := [{ value := 150000, selected := false }, { value := 90000, selected := false },
        { value := 60000, selected := true }] }
  ]

/-- Aus dem Gesetzestext abgeleitete Erwartungen je Los; offene Ergebnisse sind
    nur als offen, nicht mit ihrer Benennung Teil der Erwartung. -/
def lotExpected : List (List (Finding Range)) :=
  [[.certain .ober, .certain .ober, .certain .unter, .certain .unter],
   [.certain .ober, .certain .ober, .certain .ober, .certain .ober, .certain .ober],
   [.certain .ober, .certain .ober, .certain .ober, .certain .unter],
   [.certain .unter, .certain .unter, .certain .unter],
   [.certain .ober, .certain .ober, .certain .unter],
   [.certain .ober, .certain .ober, .certain .ober, .certain .ober],
   [.certain .unter, .certain .unter],
   [.certain .ober, .certain .ober, .certain .unter],
   [.open "", .open ""],
   [.certain .unter, .certain .unter, .certain .unter]]

def lotOutcomes : List (List (Finding Range)) :=
  lotCases.map fun c => c.lots.map fun lot => (lotFinding c lot).replaceOpen

/-- Alle Lose liefern die aus dem Gesetzestext abgeleitete Bereichsbestimmung. -/
theorem lot_cases_checked : lotOutcomes = lotExpected := by decide

/-- 31 Lose sind sicher entschieden, 2 bleiben offen. -/
theorem lot_cases_mixed :
    (lotCases.flatMap fun c => c.lots.map (lotFinding c)).length = 33 ∧
    ((lotCases.flatMap fun c => c.lots.map (lotFinding c)).filter Finding.isOpen).length = 2 := by
  decide

/-- Jeder Losfall ist auswertbar. -/
theorem lot_cases_wellFormed : lotCases.all LotCase.wellFormed = true := by decide

theorem lot_cases_ids_unique : (lotCases.map (·.id)).eraseDups.length = lotCases.length := by decide

end AustrianLegalLean.BVergG2018
