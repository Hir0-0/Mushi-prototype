extends GutTest

## Testes unitários da Frente B / Redesign UI/UX v2.0 (Issue #10):
## - DetectiveNotebookUI (4 abas, ui_notebook_paper.png NEAREST, por_john_mercer.png NEAREST,
##   20 locais, Confiança Comunitária, manchas Letes, 12 Vozes Actéon < 50%, 100% FOCUS_NONE).
## - Diálogo Noir (InvestigationHUD) com todos os 4 retratos por_*.png NEAREST e coluna passiva [ACTÉON].
## - PauseMenuOverlay (ESC) e RetroPostProcessOverlay (Bayer 4x4 + vinheta + gore #6B1D24 headless-safe).


func after_each() -> void:
	await get_tree().process_frame


func test_detective_notebook_four_tabs_paper_nearest_lethe_smudges_20_locations_and_focus_none() -> void:
	var nb: DetectiveNotebookUI = DetectiveNotebookUI.new()
	add_child_autofree(nb)

	var skills: MentalSkills = MentalSkills.new()
	var journal: InvestigationJournal = InvestigationJournal.new()
	Act1DemoData.populate_journal_catalog(journal)
	journal.add_clue_by_id("clue_emily_letter")
	journal.add_clue_by_id("clue_precinct_truck_permits")
	journal.add_clue_by_id("clue_missing_persons_files")

	var inv: InventoryManager = InventoryManager.new()
	LootTable.populate_default_catalog(inv)
	inv.add_item("corrosive_chitin_serum", 1)
	inv.add_item("resonance_lure", 2)
	inv.add_item("whiskey_flask", 1)

	var ws: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.DUSK, 1)
	var loc: LocalizationManager = LocalizationManager.new(false)
	loc.load_all()

	nb.open_tab(DetectiveNotebookUI.Tab.DEDUCTION)
	nb.update_investigation_and_voices(skills, journal, 40, 100) # Actéon (< 50%)
	nb.update_inventory(inv, "corrosive_chitin_serum")
	nb.update_world_and_map(ws.get_snapshot(), loc, {}, "", [], [], {"bar_motel": 70, "precinct": 45})
	nb.record_lethe_smudge("deduction_mines_origin")

	var st: Dictionary = nb.get_displayed_state()
	assert_true(bool(st["open"]))
	assert_true(bool(st["paper_has_texture"]), "Caderno deve carregar ui_notebook_paper.png.")
	assert_eq(int(st["paper_filter"]), CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_true(bool(st["mercer_portrait_has_texture"]), "Aba 12 Vozes deve carregar por_john_mercer.png.")
	assert_eq(int(st["mercer_portrait_filter"]), CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_eq(int(st["locations_count"]), 20, "Mapa de Ashpine deve listar os 20 locais oficiais.")
	assert_eq((st["lethe_smudges"] as Array).size(), 1, "Manchas Letes devem ficar visíveis no Quadro de Dedução.")
	assert_string_contains(str(st["voices_header"]), "ACTÉON")
	assert_eq((st["voices_lines"] as Array).size(), 12, "Aba 4 deve listar todas as 12 vozes canônicas.")
	assert_true(bool(st["all_buttons_focus_none"]), "100% dos botões do Caderno devem usar FOCUS_NONE.")

	# Valida troca entre as 4 abas e seleção de 3 pistas para dedução.
	nb.select_tab(DetectiveNotebookUI.Tab.INVENTORY)
	assert_eq(nb.get_active_tab(), DetectiveNotebookUI.Tab.INVENTORY)
	nb.select_tab(DetectiveNotebookUI.Tab.MAP)
	assert_eq(nb.get_active_tab(), DetectiveNotebookUI.Tab.MAP)
	nb.select_tab(DetectiveNotebookUI.Tab.VOICES)
	assert_eq(nb.get_active_tab(), DetectiveNotebookUI.Tab.VOICES)
	nb.select_tab(DetectiveNotebookUI.Tab.DEDUCTION)

	watch_signals(nb)
	assert_true(nb.select_clue_for_deduction("clue_emily_letter"))
	assert_true(nb.select_clue_for_deduction("clue_precinct_truck_permits"))
	assert_true(nb.select_clue_for_deduction("clue_missing_persons_files"))
	assert_true(nb.press_combine_clues_button())
	assert_signal_emitted(nb, "deduction_combine_many_requested")


func test_noir_dialogue_loads_all_four_portraits_nearest_and_passive_acteon_column() -> void:
	var dlg_hud: InvestigationHUD = InvestigationHUD.new()
	add_child_autofree(dlg_hud)

	var cases: Array[Array] = [
		["John Mercer", "por_john_mercer.png"],
		["Martha Kowalski", "por_martha.png"],
		["Clara Kowalski", "por_clara.png"],
		["Xerife Arthur Graves", "por_sheriff_graves.png"],
	]
	for pair: Array in cases:
		dlg_hud.update_dialogue_from_snapshot({
			"active": true,
			"speaker": str(pair[0]),
			"text": "Teste de fala noir.",
			"interjections": [
				{"skill_label": "Zumbido de Colmeia", "text": "A colmeia chama.", "unreliable": true},
			],
			"choices": [
				{"index": 0, "text": "[PTSD: 15→0] Respirar"},
				{"index": 1, "text": "[UÍSQUE] Beber"},
			],
		})
		var st: Dictionary = dlg_hud.get_displayed_state()
		assert_true(bool(st["dialogue_visible"]))
		assert_true(bool(st["portrait_has_texture"]), "Retrato deve carregar para %s." % str(pair[0]))
		assert_string_contains(str(st["portrait_path"]), str(pair[1]))
		assert_eq(int(st["portrait_filter"]), CanvasItem.TEXTURE_FILTER_NEAREST)
		assert_string_contains(str((st["interjections"] as Array)[0]), "[ACTÉON]")
		assert_true(bool(st["all_buttons_focus_none"]))


func test_pause_menu_and_retro_post_process_bayer_sanity_gore_yohaku_headless_safe() -> void:
	var pause: PauseMenuOverlay = PauseMenuOverlay.new()
	add_child_autofree(pause)
	pause.set_pause_visible(true, false, true)
	var p_demo: Dictionary = pause.get_displayed_state()
	assert_true(bool(p_demo["visible"]))
	assert_false(bool(p_demo["sandbox_button_visible"]), "Botão de combate sandbox só deve aparecer em test_room/secondary_room.")
	assert_true(bool(p_demo["all_buttons_focus_none"]))

	pause.set_pause_visible(true, true, true)
	assert_true(bool(pause.get_displayed_state()["sandbox_button_visible"]))

	var post: RetroPostProcessOverlay = RetroPostProcessOverlay.new()
	add_child_autofree(post)
	post.update_from_sanity(100, 100, false)
	var lucid: Dictionary = post.get_effect_state()
	assert_true(bool(lucid["has_shader"]))
	assert_gt(float(lucid["bayer_strength"]), 0.0)
	assert_almost_eq(float(lucid["pulse_amount"]), 0.0, 0.001)

	post.update_from_sanity(20, 100, false) # Colapso (< 30%)
	var collapse: Dictionary = post.get_effect_state()
	assert_gt(float(collapse["grain_strength"]), float(lucid["grain_strength"]))
	assert_gt(float(collapse["vignette_strength"]), float(lucid["vignette_strength"]))
	assert_almost_eq(float(collapse["pulse_amount"]), 1.0, 0.001)

	post.trigger_gore_flash(0.85)
	assert_almost_eq(float(post.get_effect_state()["gore_flash"]), 0.85, 0.01)
	post.step_effects(1.0)
	assert_almost_eq(float(post.get_effect_state()["gore_flash"]), 0.0, 0.01, "Flash de gore #6B1D24 deve decair suavemente.")

	post.update_from_sanity(20, 100, true) # Yohaku PTSD 15->0
	assert_almost_eq(float(post.get_effect_state()["yohaku_calm"]), 1.0, 0.001)
