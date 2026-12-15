import AustrianLegalLean.Analysis.Report
import AustrianLegalLean.Analysis.Rechner
import AustrianLegalLean.Statutes.Inventory
import AustrianLegalLean.Statutes.BVergG2018.Wortlaut
import AustrianLegalLean.Statutes.Generated.Dates

/-!
Axiomprüfung aller Nachweise: Schwellenwert-Auswertung, Inventar und Querverweise.
Zulässig sind nur die Standardaxiome `propext`, `Quot.sound` und `Classical.choice`.
-/

open AustrianLegalLean AustrianLegalLean.BVergG2018

#print axioms Date.le_refl
#print axioms Date.valid_of_calendar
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
#print axioms Wortlaut.kundmachungen_from_footnotes
#print axioms Wortlaut.kundmachungen_from_notices
#print axioms Wortlaut.footnotes_agree_with_notices
#print axioms Wortlaut.statutory_from_text
#print axioms Wortlaut.newYear_le_iff
#print axioms Wortlaut.central_eq_byYear
#print axioms Wortlaut.other_eq_byYear
#print axioms Wortlaut.works_eq_byYear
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
#print axioms foldl_value_shift
#print axioms selectedTotal_le_strict
#print axioms lotRange_unter_of_strict
#print axioms selectedTotal_eq_strict
#print axioms lot_readings_differ
#print axioms candidates_nonempty
#print axioms exists_not_of_all_false
#print axioms allBelow_sound
#print axioms allAbove_sound
#print axioms assess_certain_ober_sound
#print axioms assess_certain_unter_sound
#print axioms assess_open_witness
#print axioms assess_certain_wellFormed
#print axioms assess_not_wellFormed
#print axioms assess_certain_ober_iff
#print axioms assess_certain_unter_iff
#print axioms cases_wellFormed
#print axioms cases_checked
#print axioms cases_mixed
#print axioms cases_ids_unique
#print axioms lotFinding_sound
#print axioms lotCandidates_social
#print axioms lotFinding_wellFormed
#print axioms lot_cases_wellFormed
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
-- Querverweise: Suchbaum, Schlüssel und Übertragung auf die Verweise, dann je Vorschrift.
#print axioms AustrianLegalLean.Refs.Tree.ok_lt
#print axioms AustrianLegalLean.Refs.Tree.ok_gt
#print axioms AustrianLegalLean.Refs.Tree.contains_iff
#print axioms AustrianLegalLean.Refs.Tree.keys_eq
#print axioms AustrianLegalLean.Refs.keyOf_injective_on
#print axioms AustrianLegalLean.Refs.resolved_of_contains
#print axioms AustrianLegalLean.Refs.dangling_of_filter
#print axioms AustrianLegalLean.Refs.every_reference
#print axioms AustrianLegalLean.Refs.all_resolve
#print axioms AustrianLegalLean.Refs.BVergG2018.inForce_sorted
#print axioms AustrianLegalLean.Refs.BVergG2018.inForce_keys
#print axioms AustrianLegalLean.Refs.BVergG2018.keys_distinct
#print axioms AustrianLegalLean.Refs.BVergG2018.dangling_refs
#print axioms AustrianLegalLean.Refs.BVergG2018.dangling_targets
#print axioms AustrianLegalLean.Refs.BVergG2018.dangling_sources
#print axioms AustrianLegalLean.Refs.BVergG2018.allResolve
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.inForce_sorted
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.inForce_keys
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.keys_distinct
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.dangling_refs
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.dangling_targets
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.dangling_sources
#print axioms AustrianLegalLean.Refs.BVergGKonz2018.allResolve
#print axioms AustrianLegalLean.Refs.BVergGVS2012.inForce_sorted
#print axioms AustrianLegalLean.Refs.BVergGVS2012.inForce_keys
#print axioms AustrianLegalLean.Refs.BVergGVS2012.keys_distinct
#print axioms AustrianLegalLean.Refs.BVergGVS2012.dangling_refs
#print axioms AustrianLegalLean.Refs.BVergGVS2012.dangling_targets
#print axioms AustrianLegalLean.Refs.BVergGVS2012.dangling_sources
#print axioms AustrianLegalLean.Refs.BVergGVS2012.allResolve
#print axioms AustrianLegalLean.Refs.ABGB.inForce_sorted
#print axioms AustrianLegalLean.Refs.ABGB.inForce_keys
#print axioms AustrianLegalLean.Refs.ABGB.keys_distinct
#print axioms AustrianLegalLean.Refs.ABGB.dangling_refs
#print axioms AustrianLegalLean.Refs.ABGB.dangling_targets
#print axioms AustrianLegalLean.Refs.ABGB.dangling_sources
#print axioms AustrianLegalLean.Refs.ABGB.everyReference
#print axioms AustrianLegalLean.Dates.citedDates_calendar
#print axioms AustrianLegalLean.Dates.september31_rejected
-- Querverweise auf Absätze, Ziffern und Buchstaben.
#print axioms AustrianLegalLean.Refs.resolved_or_dangling
#print axioms AustrianLegalLean.FineRefs.BVergG2018.units_sorted
#print axioms AustrianLegalLean.FineRefs.BVergG2018.dangling_exact
#print axioms AustrianLegalLean.FineRefs.BVergG2018.everyReference
#print axioms AustrianLegalLean.FineRefs.BVergGKonz2018.units_sorted
#print axioms AustrianLegalLean.FineRefs.BVergGKonz2018.dangling_exact
#print axioms AustrianLegalLean.FineRefs.BVergGKonz2018.everyReference
#print axioms AustrianLegalLean.FineRefs.BVergGVS2012.units_sorted
#print axioms AustrianLegalLean.FineRefs.BVergGVS2012.dangling_exact
#print axioms AustrianLegalLean.FineRefs.BVergGVS2012.everyReference
#print axioms AustrianLegalLean.FineRefs.ABGB.units_sorted
#print axioms AustrianLegalLean.FineRefs.ABGB.dangling_exact
#print axioms AustrianLegalLean.FineRefs.ABGB.everyReference
-- Daten des Rechners auf der Website.
#print axioms AustrianLegalLean.Rechner.thresholds_constant
#print axioms AustrianLegalLean.Rechner.candidates_constant
#print axioms AustrianLegalLean.Rechner.labelled_amounts
