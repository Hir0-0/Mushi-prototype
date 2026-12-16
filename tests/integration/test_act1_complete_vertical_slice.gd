extends GutTest

## Teste de integração ponta-a-ponta da Vertical Slice Completa do Ato 1 (Canon v4 Patch 3 — Issue #13):
## 1) Boot em AFTERNOON (17:45) + Cena 1 no Sedã.
## 2) Pinecrest Motel (motel_hub) + Minigame 1 (Filtro de Carvão): isolamento de modal/cursor/clock,
##    +20 Confiança Motel, Filtro "Ramo de Ouro" obtido e virada para DUSK (18:00).
## 3) Bar (rusty_lantern_bar) + Minigame 2 (Triagem de Galões c/ Clara): +20 Confiança Clara,
##    coop_keys + clue_dream_buzz.
## 4) Delegacia (ashpine_precinct): falha nas Rotas A e B NUNCA dá soft-lock; Rota C (crowbar)
##    libera Sala de Evidências (-5 precinct), +4 cartuchos .38 e clue_precinct_truck_permits.
## 5) Entrada das Minas (door_trail_east): exige estritamente deduction_mines_origin (3 pistas),
##    exibe badge do Filtro "Ramo de Ouro" no GameHUD, vagonetas + Casulo -> encerramento Ato 1.

const TEST_SAVE_DIR: String = "user://gut_act1_patch3_saves"

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	add_child_autofree(_main)
	_main.save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_main.transition_fade.instant_mode = true
	_clean_saves()


func after_each() -> void:
	_clean_saves()
	await get_tree().process_frame


func test_complete_act1_vertical_slice_motel_bar_precinct_zero_softlock_and_mines_cocoon() -> void:
	# 1) Boot em AFTERNOON 17:45 na Rua Principal + Cena 1 no Sedã.
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.AFTERNOON)
	assert_eq(_main.world_state_manager.get_clock().get_formatted_time(), "17:45")
	assert_string_contains(str(_main.hud.get_displayed_values()["clock_banner_text"]), "17:45")

	var sedan: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_john_sedan", true, false) as InvestigableObject3D
	assert_not_null(sedan)
	_main._start_dialogue_for_investigable(sedan)
	assert_true(_main.dialogue_engine.is_active())
	_main.dialogue_engine.end_dialogue()

	# 2) Pinecrest Motel (motel_hub): abre Minigame 1, verifica isolamento estrito de modal e completa!
	var motel_door: InteractiveDoor3D = _main.find_door_in_current_room("door_motel")
	assert_true(bool(_main.interact_with_door(motel_door)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_MOTEL_HUB)

	var filter_obj: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_motel_charcoal_filter", true, false) as InvestigableObject3D
	assert_not_null(filter_obj)
	_main._execute_custom_investigable_action(filter_obj)
	assert_true(_main.charcoal_filter_overlay.is_open())
	assert_false(_main._can_capture_cursor(), "Minigame aberto deve bloquear captura de cursor.")
	assert_true(_main.player.is_movement_locked())

	# Enquanto minigame está aberto, relógio híbrido fica pausado e Caderno não abre.
	var mins_before_tick: int = _main.world_state_manager.get_clock().get_minutes_in_day()
	_main._physics_process(20.0)
	assert_eq(_main.world_state_manager.get_clock().get_minutes_in_day(), mins_before_tick)
	_main.unified_input.journal_toggle_pressed.emit()
	assert_false(_main.notebook_ui.is_open())

	# Completa Minigame 1 -> +20 bar_motel, Filtro "Ramo de Ouro" e vira para DUSK (18:00)!
	assert_true(bool(_main.charcoal_filter_minigame.place_layer("wire_mesh")["ok"]))
	assert_true(bool(_main.charcoal_filter_minigame.place_layer("mine_charcoal")["ok"]))
	assert_true(bool(_main.charcoal_filter_minigame.place_layer("thick_cloth")["ok"]))
	assert_true(bool(_main.charcoal_filter_minigame.tighten_clamp()["ok"]))
	assert_true(bool(_main.charcoal_filter_minigame.tighten_clamp()["ok"]))
	assert_eq(_main.world_state_manager.get_community_trust("bar_motel"), 70)
	assert_true(_main.inventory_manager.has_item("golden_bough_filter", 1))
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(_main.world_state_manager.get_clock().get_formatted_time(), "18:00")

	# ESC fecha o overlay do minigame com segurança.
	_main.unified_input.toggle_cursor_pressed.emit()
	assert_false(_main.charcoal_filter_overlay.is_open())
	assert_true(_main._can_capture_cursor())

	# Volta para Rua Principal -> entra no Bar -> completa Minigame 2 com Clara.
	assert_true(bool(_main.interact_with_door(_main.find_door_in_current_room("door_motel_exit"))["ok"]))
	assert_true(bool(_main.interact_with_door(_main.find_door_in_current_room("door_bar"))["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_RUSTY_LANTERN_BAR)

	var triage_obj: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_bar_gallon_triage", true, false) as InvestigableObject3D
	assert_not_null(triage_obj)
	_main._execute_custom_investigable_action(triage_obj)
	assert_true(_main.gallon_triage_overlay.is_open())
	for i: int in range(5):
		_main.gallon_triage_minigame.inspect_current_with_lantern()
		_main.gallon_triage_minigame.decide_current(bool(GallonTriageMinigame.GALLONS[i]["is_clean"]))
	assert_eq(_main.world_state_manager.get_community_trust("clara"), 70)
	assert_true(_main.inventory_manager.has_item("coop_keys", 1))
	assert_true(_main.investigation_journal.has_clue("clue_dream_buzz"))
	_main.unified_input.toggle_cursor_pressed.emit()
	assert_false(_main.gallon_triage_overlay.is_open())

	# 4) Delegacia (ashpine_precinct): zero soft-lock mesmo falhando Rotas A e B!
	assert_true(bool(_main.interact_with_door(_main.find_door_in_current_room("door_bar_exit"))["ok"]))
	assert_true(bool(_main.interact_with_door(_main.find_door_in_current_room("door_precinct"))["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_PRECINCT)
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_2")

	# Força falha determinística em Rota A (shadow_step) e Rota B (badge_voice) com roll fixo 2.
	_main.mental_skills.set_skill("shadow_step", 1)
	_main.mental_skills.set_skill("badge_voice", 1)
	_main.player.set_flashlight_enabled(true)
	var fail_a: Dictionary = _main.attempt_precinct_route("stealth", 2)
	var fail_b: Dictionary = _main.attempt_precinct_route("social", 2)
	assert_false(bool(fail_a["ok"]))
	assert_false(bool(fail_b["ok"]))
	assert_false(bool(_main.dialogue_engine.get_flag("precinct_evidence_unlocked", false)))

	# Rota C (crowbar) permanece disponível -> destranca Sala de Evidências (-5 precinct) sem soft-lock!
	_main.inventory_manager.add_item("crowbar", 1)
	var ok_c: Dictionary = _main.attempt_precinct_route("force")
	assert_true(bool(ok_c["ok"]))
	assert_true(bool(_main.dialogue_engine.get_flag("precinct_evidence_unlocked", false)))
	assert_eq(_main.world_state_manager.get_community_trust("precinct"), 45)

	var locker: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_precinct_evidence_locker", true, false) as InvestigableObject3D
	assert_not_null(locker)
	_main._execute_custom_investigable_action(locker)
	assert_eq(_main.inventory_manager.get_item_count("ammo_38_cartridge"), 4, "Delegacia deve conceder +4 cartuchos .38.")
	assert_true(_main.investigation_journal.has_clue("clue_precinct_truck_permits"))
	assert_true(_main.dialogue_engine.is_active())
	_main.dialogue_engine.end_dialogue()

	# 5) Entrada das Minas (door_trail_east): trancada mesmo com rural_map até fechar deduction_mines_origin!
	assert_true(bool(_main.interact_with_door(_main.find_door_in_current_room("door_precinct_exit"))["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)
	_main.inventory_manager.add_item("rural_map", 1)
	var trail_door: InteractiveDoor3D = _main.find_door_in_current_room("door_trail_east")
	var blocked_mines: Dictionary = _main.interact_with_door(trail_door)
	assert_false(bool(blocked_mines["ok"]), "Entrada das Minas deve exigir deduction_mines_origin (e não rural_map).")
	assert_eq(str(blocked_mines["action"]), "locked_key")

	# Fecha a dedução de 3 pistas -> destranca Entrada das Minas!
	_main.investigation_journal.add_clue_by_id("clue_emily_letter")
	_main.investigation_journal.add_clue_by_id("clue_missing_persons_files")
	var ded_res: Dictionary = _main.investigation_journal.combine_clue_list([
		"clue_emily_letter",
		"clue_precinct_truck_permits",
		"clue_missing_persons_files",
	])
	assert_true(bool(ded_res["ok"]))
	assert_true(_main.investigation_journal.has_deduction("deduction_mines_origin"))

	var enter_mines: Dictionary = _main.interact_with_door(trail_door)
	assert_true(bool(enter_mines["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_HILLSIDE_TRAIL)
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_4")

	# Verifica Filtro "Ramo de Ouro" ativo no GameHUD, vagonetas e Casulo no topo das Minas.
	var hud_vals: Dictionary = _main.hud.get_displayed_values()
	assert_true(bool(hud_vals["filter_badge_visible"]))
	assert_string_contains(str(hud_vals["filter_badge_text"]), "Ramo de Ouro")
	var mines_node: Node = _main.scene_router.get_current_scene_node()
	assert_not_null(mines_node.find_child("MinecartCoverA", true, false))
	assert_not_null(mines_node.find_child("MinecartCoverB", true, false))
	assert_not_null(mines_node.find_child("MineCocoonMesh", true, false))

	# Interagir com o Casulo dispara diálogo das Minas e abre o encerramento ao concluir!
	var cocoon_obj: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_mine_cocoon", true, false) as InvestigableObject3D
	assert_not_null(cocoon_obj)
	_main._execute_custom_investigable_action(cocoon_obj)
	assert_true(_main.dialogue_engine.is_active())
	_main.dialogue_engine.end_dialogue()
	assert_true(_main.demo_ending_overlay.is_modal_open(), "Encerrar diálogo do Casulo deve abrir DemoEndingOverlay.")


func _clean_saves() -> void:
	for i: int in range(1, 4):
		var path: String = "%s/slot_%d.json" % [TEST_SAVE_DIR, i]
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
