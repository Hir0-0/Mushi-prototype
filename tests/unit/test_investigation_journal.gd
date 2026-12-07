extends GutTest

## Testes unitários do diário de pistas e sistema de dedução (InvestigationJournal):
## - Coleta sem duplicação, combinação independente da ordem (A+B == B+A).
## - Suporte a deduções corretas e incorretas (consequence_tag) e falhas fail-closed.

var _journal: InvestigationJournal = null


func before_each() -> void:
	_journal = InvestigationJournal.new()
	SampleCaseData.populate_journal_catalog(_journal)


func test_clue_collection_avoids_duplicates_and_combines_order_independently() -> void:
	watch_signals(_journal)

	var first: Dictionary = _journal.add_clue_by_id("mycelium_sample")
	assert_true(bool(first["ok"]))
	assert_true(bool(first["data"]["added"]))

	# Coletar a mesma pista novamente não deve duplicar nem emitir novo sinal.
	var duplicate: Dictionary = _journal.add_clue_by_id("mycelium_sample")
	assert_true(bool(duplicate["ok"]))
	assert_false(bool(duplicate["data"]["added"]))
	assert_eq(_journal.get_collected_clues().size(), 1)
	assert_signal_emit_count(_journal, "clue_added", 1)

	assert_true(bool(_journal.add_clue_by_id("torn_note")["ok"]))

	# Combinação na ordem inversa (B + A) deve encontrar a mesma receita de A + B.
	var ded_res: Dictionary = _journal.combine_clues("torn_note", "mycelium_sample")
	assert_true(bool(ded_res["ok"]))
	assert_true(bool(ded_res["data"]["newly_unlocked"]))
	assert_true(bool(ded_res["data"]["deduction"]["is_correct"]))
	assert_eq(str(ded_res["data"]["deduction"]["deduction_id"]), "thermal_vulnerability")
	assert_signal_emit_count(_journal, "deduction_unlocked", 1)


func test_incorrect_deduction_and_fail_closed_invalid_combinations() -> void:
	_journal.add_clue_by_id("mycelium_sample")
	_journal.add_clue_by_id("survivor_testimony")

	# Combinar a mesma pista consigo mesma deve falhar.
	var same_res: Dictionary = _journal.combine_clues("mycelium_sample", "mycelium_sample")
	assert_false(bool(same_res["ok"]))
	assert_eq(same_res["error"], "CANNOT_COMBINE_SAME_CLUE")

	# Combinar com pista ainda não coletada deve falhar.
	var missing_res: Dictionary = _journal.combine_clues("mycelium_sample", "torn_note")
	assert_false(bool(missing_res["ok"]))
	assert_string_starts_with(str(missing_res["error"]), "CLUE_NOT_COLLECTED:")

	# Dedução errada prevista no GDD é registrada com is_correct = false e consequence_tag.
	var wrong_ded: Dictionary = _journal.combine_clues("mycelium_sample", "survivor_testimony")
	assert_true(bool(wrong_ded["ok"]))
	assert_false(bool(wrong_ded["data"]["deduction"]["is_correct"]))
	assert_eq(str(wrong_ded["data"]["deduction"]["consequence_tag"]), "harder_encounter_risk")

	# Par sem receita registrada deve falhar com NO_DEDUCTION_MATCH.
	_journal.add_clue_by_id("torn_note")
	var no_match: Dictionary = _journal.combine_clues("torn_note", "survivor_testimony")
	assert_false(bool(no_match["ok"]))
	assert_eq(no_match["error"], "NO_DEDUCTION_MATCH")


func test_export_and_import_state_round_trip() -> void:
	_journal.add_clue_by_id("mycelium_sample")
	_journal.add_clue_by_id("torn_note")
	_journal.combine_clues("mycelium_sample", "torn_note")

	var exported: Dictionary = _journal.export_state()
	_journal.clear_progress()
	assert_eq(_journal.get_collected_clues().size(), 0)
	assert_eq(_journal.get_unlocked_deductions().size(), 0)

	_journal.import_state(exported["clues"], exported["deductions"])
	assert_true(_journal.has_clue("mycelium_sample"))
	assert_true(_journal.has_clue("torn_note"))
	assert_true(_journal.has_deduction("thermal_vulnerability"))
