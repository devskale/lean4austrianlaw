import AustrianLegalLean.Analysis.Report
import AustrianLegalLean.Statutes.Inventory

/-!
Axiomprüfung aller Nachweise der Schwellenwert-Auswertung. Zulässig sind nur
die Standardaxiome `propext`, `Quot.sound` und `Classical.choice`.
-/

open AustrianLegalLean AustrianLegalLean.BVergG2018

#print axioms Date.le_refl
#print axioms Date.le_antisymm
#print axioms Date.le_trans
#print axioms Date.le_total
#print axioms kundmachungen_ascending
#print axioms lookup_ineligible
#print axioms lookup_all_eligible
#print axioms lookup_later_entry
#print axioms lookup_later_not_yet
#print axioms central_le_other
#print axioms central_2019
#print axioms central_2020
#print axioms central_2025
#print axioms central_2026
#print axioms other_2024
#print axioms other_2026
#print axioms works_2024
#print axioms works_2026
#print axioms range_ober_iff
#print axioms range_unter_iff
#print axioms range_decides
#print axioms range_exclusive
#print axioms range_at_threshold
#print axioms range_one_below
#print axioms range_monotone
#print axioms rental_twelve_months
#print axioms rental_thirteen_months
#print axioms rental_open_ended
#print axioms rental_residual
#print axioms rental_without_residual_iff
#print axioms service_term_value
#print axioms service_term_value_iff
#print axioms relevantDate_with_notice
#print axioms relevantDate_without_notice
#print axioms central_at_relevant_date
#print axioms lotRange_below_threshold
#print axioms lotRange_reaches_threshold
#print axioms lotRange_reaches_threshold_ober
#print axioms lotRange_at_limit_not_excepted
#print axioms selectionAdmissible_at_twenty_percent
#print axioms selectedTotal_ignores_limit
#print axioms lotRange_selection_too_large
#print axioms lotRange_unselected
#print axioms lotRange_excepted
#print axioms candidates_nonempty
#print axioms exists_not_of_all_false
#print axioms allBelow_sound
#print axioms allAbove_sound
#print axioms assess_certain_ober_sound
#print axioms assess_certain_unter_sound
#print axioms assess_open_witness
#print axioms cases_checked
#print axioms cases_mixed
#print axioms cases_ids_unique
#print axioms lotFinding_sound
#print axioms lot_cases_checked
#print axioms lot_cases_mixed
#print axioms lot_cases_ids_unique
#print axioms AustrianLegalLean.Inventory.coversFrom_iff
#print axioms AustrianLegalLean.Inventory.coversRange_iff
#print axioms AustrianLegalLean.Inventory.coversRange_complete
#print axioms AustrianLegalLean.Inventory.paragraphKey_examples
#print axioms AustrianLegalLean.Inventory.provisionLabel_examples
#print axioms AustrianLegalLean.Inventory.boundParagraphHasText
#print axioms AustrianLegalLean.Inventory.lapsedParagraphHasLeftForce
