extends GutTest

## Testes de integração do Ciclo 5 (Issue #7) em MainScene:
## - Boot em DUSK (Noite 1), aplicação da Matriz 2×2 reutilizando 1 único WorldEnvironment (0 órfãos).
## - WorldHUD na segunda linha (offset_top = 56, sem colisão), botões FOCUS_NONE, troca de idioma
##   em tempo real (GameHUD + WorldHUD) e limpeza de feedback ao fechar.
## - Exclusividade de modais ([L] bloqueado em combate/diálogo e bloqueando captura de cursor ESC).
## - Integração com systems/roguelike/ (Distrito 6 CORRUPTED -> ala procedural preservando test_room).
## - Quick-save / quick-load v4 estritamente transacional (fail-closed sem mutar estado vivo).

const TEST_SAVE_DIR: String = "user://gut_integration_cycle5_saves"

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	add_child_autofree(_main)
	_main.save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_saves()


func after_each() -> void:
	if _main != null and _main.localization_manager != null:
		_main.localization_manager.unregister_from_translation_server()
	_clean_saves()
	await get_tree().process_frame


func test_boot_dusk_2x2_atmosphere_reuses_single_world_environment_and_hud_layout() -> void:
	# Confirmação #1: boot em DUSK (Noite 1) no Distrito 1 (NORMAL -> quadrante night_normal, fog 10m).
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_1")

	var room_node: Node = _main.scene_router.get_current_scene_node()
	assert_not_null(room_node)
	assert_eq(WorldAtmosphereApplier.count_world_environments(room_node), 1, "Deve existir exatamente 1 WorldEnvironment na sala.")
	assert_eq(str(room_node.get_meta("visual_quadrant", "")), "night_normal")
	assert_almost_eq(float(room_node.get_meta("fog_depth_end", 0.0)), 10.0, 0.01)

	# Viaja para Distrito 6 (CORRUPTED à Noite -> night_corrupted, fog 6m) e verifica reutilização do WorldEnvironment!
	assert_true(bool(_main.world_state_manager.travel_to_district("district_6")["ok"]))
	assert_eq(WorldAtmosphereApplier.count_world_environments(room_node), 1, "Trocar atmosfera não pode empilhar WorldEnvironment.")
	assert_eq(str(room_node.get_meta("visual_quadrant", "")), "night_corrupted")
	assert_almost_eq(float(room_node.get_meta("fog_depth_end", 0.0)), 6.0, 0.01)

	# Ressalva 1: WorldHUD posicionado na segunda linha (offset_top == 56.0) com todos os botões FOCUS_NONE.
	var wh_state: Dictionary = _main.world_hud.get_displayed_state()
	assert_almost_eq(float(wh_state["toggle_offset_top"]), 56.0, 0.01)
	assert_almost_eq(float(wh_state["banner_offset_top"]), 56.0, 0.01)
	assert_true(bool(wh_state["all_buttons_focus_none"]), "Todos os botões do WorldHUD devem usar FOCUS_NONE.")


func test_live_language_switch_modal_exclusivity_cursor_guard_and_cleanup() -> void:
	# Abre WorldHUD (L): trava movimento/câmera e bloqueia captura de cursor via ESC (d70522c).
	_main.unified_input.world_panel_toggle_pressed.emit()
	assert_true(bool(_main.world_hud.get_displayed_state()["world_panel_visible"]))
	assert_true(_main.player.is_movement_locked())
	assert_true(_main.player.is_look_locked())
	assert_false(_main._can_capture_cursor(), "WorldHUD aberto deve bloquear recaptura do cursor.")

	# Troca idioma para Inglês via botão do WorldHUD -> atualiza GameHUD e WorldHUD em tempo real!
	assert_true(_main.world_hud.press_locale_button("en"))
	assert_eq(_main.localization_manager.get_locale(), "en")
	assert_eq(str(_main.hud.get_displayed_values()["sanity_text"]), "Sanity: 100 / 100")
	assert_string_contains(str(_main.world_hud.get_displayed_state()["banner_text"]), "Day 1")
	assert_ne(str(_main.world_hud.get_displayed_state()["feedback_text"]), "")

	# Abrir Diário (J) fecha WorldHUD automaticamente e limpa feedback obsoleto (7bec73c).
	_main.unified_input.journal_toggle_pressed.emit()
	assert_true(bool(_main.investigation_hud.get_displayed_state()["journal_visible"]))
	assert_false(bool(_main.world_hud.get_displayed_state()["world_panel_visible"]))
	assert_eq(str(_main.world_hud.get_displayed_state()["feedback_text"]), "", "Fechar WorldHUD deve limpar feedback.")
	assert_false(_main.world_hud.press_locale_button("fr"), "Botões do WorldHUD fechado não podem disparar.")

	# Fecha Diário e entra em combate: WorldHUD deve ser bloqueado e suprimido (69ac109).
	_main.unified_input.journal_toggle_pressed.emit()
	_main.unified_input.combat_toggle_pressed.emit()
	assert_false(bool(_main.world_hud.get_displayed_state()["toggle_visible"]))
	_main.unified_input.world_panel_toggle_pressed.emit()
	assert_false(bool(_main.world_hud.get_displayed_state()["world_panel_visible"]), "WorldHUD não pode abrir durante combate.")


func test_corrupted_district_enters_procedural_wing_advances_clock_and_preserves_fixed_rooms() -> void:
	# Distrito 1 (NORMAL) não possui ala procedural -> falha fail-closed.
	var d1_fail: Dictionary = _main.enter_district_procedural_wing("district_1")
	assert_false(bool(d1_fail["ok"]))
	assert_string_starts_with(str(d1_fail["error"]), "DISTRICT_NOT_PROCEDURAL_OR_NOT_CORRUPTED:")

	# Distrito 6 (sempre CORRUPTED) abre ala procedural determinística e avança +1 bloco!
	var block_before: int = _main.world_state_manager.get_clock().get_block()
	var d6_ok: Dictionary = _main.enter_district_procedural_wing("district_6")
	assert_true(bool(d6_ok["ok"]))
	assert_true(DungeonTypes.is_procedural_room_id(_main.scene_router.get_current_scene_id()))
	assert_eq(_main.world_state_manager.get_clock().get_block(), block_before + 1)

	# Salas fixas test_room e secondary_room continuam preservadas.
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))


func test_transactional_v4_quick_save_and_quick_load_fail_closed() -> void:
	# Altera idioma, viaja para Distrito 2 (+1 bloco -> LATE_NIGHT) e salva v4 (F5).
	assert_true(bool(_main.localization_manager.set_locale("fr")["ok"]))
	assert_true(bool(_main.world_state_manager.travel_to_district("district_2")["ok"]))
	assert_true(bool(_main.world_state_manager.trigger_district_warning("district_2")["ok"]))
	_main.unified_input.quick_save_pressed.emit()

	# Muda o estado vivo para valores totalmente diferentes.
	assert_true(bool(_main.localization_manager.set_locale("es")["ok"]))
	assert_true(bool(_main.world_state_manager.travel_to_district("district_4")["ok"]))
	assert_eq(_main.localization_manager.get_locale(), "es")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_4")

	# Quick-load (F6) restaura 100% idioma, relógio, distrito ativo e estado WARNING!
	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.localization_manager.get_locale(), "fr")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_2")
	assert_eq(_main.world_state_manager.get_district_state("district_2"), WorldTypes.DistrictState.WARNING)
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.LATE_NIGHT)

	# Ressalva 3: grava payload v4 corrompido (locale inválido) no disco e valida fail-closed sem mutar estado vivo!
	var bad_path: String = _main.save_manager.get_slot_path(MainScene.QUICK_SAVE_SLOT)
	var file: FileAccess = FileAccess.open(bad_path, FileAccess.WRITE)
	file.store_string(
		'{"schema_version":4,"slot_id":1,"saved_at_unix":1700000999,"scene_id":"test_room","player_position":{"x":0.0,"y":0.1,"z":3.0},"stats":{},"skills":{},"clues":[],"deductions":[],"dialogue_flags":{},"inventory":{},"roguelike_state":{"seed":0,"room_count":6,"step_counter":0,"visited_rooms":[],"looted_rooms":[],"cleared_rooms":[]},"locale":"xx-INVALID","world_state":{"day_number":9,"time_block":0,"active_district_id":"district_1","districts":{"district_1":0,"district_2":0,"district_3":0,"district_4":0,"district_5":0,"district_6":2}}}'
	)
	file.close()

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.localization_manager.get_locale(), "fr", "Quick-load falho não pode sobrescrever o idioma ativo.")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_2", "Quick-load falho não pode sobrescrever o distrito ativo.")
	assert_eq(_main.world_state_manager.get_clock().get_day_number(), 1, "Quick-load falho não pode sobrescrever o relógio.")


func test_world_hud_guards_corrupted_bar_wing_atmosphere_and_v4_locale_hud_sync() -> void:
	# 1) Entrar na ala procedural do Distrito 6 a partir do Distrito 1 sincroniza distrito ativo e aplica fog 6m (0 órfãos).
	assert_true(bool(_main.enter_district_procedural_wing("district_6")["ok"]))
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_6")
	var proc_node: Node = _main.scene_router.get_current_scene_node()
	assert_eq(WorldAtmosphereApplier.count_world_environments(proc_node), 1)
	assert_eq(str(proc_node.get_meta("visual_quadrant", "")), "night_corrupted")
	assert_almost_eq(float(proc_node.get_meta("fog_depth_end", 0.0)), 6.0, 0.01)

	# 2) Salva em francês (v4), muda para espanhol e dá quick-load -> GameHUD e WorldHUD voltam imediatamente para francês!
	assert_true(bool(_main.localization_manager.set_locale("fr")["ok"]))
	_main.unified_input.quick_save_pressed.emit()
	assert_true(bool(_main.localization_manager.set_locale("es")["ok"]))
	assert_eq(str(_main.hud.get_displayed_values()["sanity_text"]), "Cordura: 100 / 100")

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.localization_manager.get_locale(), "fr")
	assert_eq(str(_main.hud.get_displayed_values()["sanity_text"]), "Santé mentale: 100 / 100")
	assert_true(str(_main.world_hud.get_displayed_state()["banner_text"]).contains("Jour"))

	# 3) Diálogo ativo e combate VICTORY/DEFEAT bloqueiam [L] e troca de idioma via WorldHUD.
	assert_true(bool(_main.dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())["ok"]))
	_main.unified_input.world_panel_toggle_pressed.emit()
	assert_false(bool(_main.world_hud.get_displayed_state()["world_panel_visible"]), "[L] deve ficar bloqueado durante diálogo.")
	_main.world_hud.locale_selected.emit("en")
	assert_eq(_main.localization_manager.get_locale(), "fr", "Troca de idioma via WorldHUD deve ser bloqueada durante diálogo.")
	_main.dialogue_engine.end_dialogue()

	# 4) Quando district_1 entra em CORRUPTED (Ato 2), botão do Bar fica desabilitado no WorldHUD e Motel segue ativo.
	_main.world_state_manager.set_act_number(2)
	assert_true(bool(_main.world_state_manager.trigger_district_warning("district_1")["ok"]))
	assert_true(bool(_main.world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, _main.player_stats)["ok"]))
	assert_eq(_main.world_state_manager.get_district_state("district_1"), WorldTypes.DistrictState.CORRUPTED)

	_main.unified_input.world_panel_toggle_pressed.emit()
	assert_false(_main.world_hud.press_rest_button(WorldTypes.REST_LOCATION_BAR), "Botão do Bar deve estar desabilitado com Hub corrompido.")
	assert_true(_main.world_hud.press_rest_button(WorldTypes.REST_LOCATION_MOTEL), "Botão do Motel deve continuar funcional com Hub corrompido.")


func _clean_saves() -> void:
	for slot_id: int in range(1, 4):
		if _main != null and _main.save_manager != null and _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
