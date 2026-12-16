extends GutTest

## Testes de integração do Ciclo 5 + Caderno Unificado (DetectiveNotebookUI Aba Mapa & Idioma):
## - Boot em DUSK (Noite 1), aplicação da Matriz 2×2 reutilizando 1 único WorldEnvironment (0 órfãos).
## - Troca de idioma em tempo real via DetectiveNotebookUI (GameHUD + Caderno) e botões FOCUS_NONE.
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


func test_boot_afternoon_1745_2x2_atmosphere_reuses_single_world_environment_and_hud_banner() -> void:
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.AFTERNOON)
	assert_eq(_main.world_state_manager.get_clock().get_formatted_time(), "17:45")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_1")

	var room_node: Node = _main.scene_router.get_current_scene_node()
	assert_not_null(room_node)
	assert_eq(WorldAtmosphereApplier.count_world_environments(room_node), 1)
	assert_eq(str(room_node.get_meta("visual_quadrant", "")), "day_normal")
	assert_almost_eq(float(room_node.get_meta("fog_depth_end", 0.0)), 18.0, 0.01)

	assert_true(bool(_main.world_state_manager.travel_to_district("district_6")["ok"]))
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(WorldAtmosphereApplier.count_world_environments(room_node), 1)
	assert_eq(str(room_node.get_meta("visual_quadrant", "")), "night_corrupted")
	assert_almost_eq(float(room_node.get_meta("fog_depth_end", 0.0)), 6.0, 0.01)
	assert_true(bool(_main.hud.get_displayed_values()["filter_badge_visible"]), "Área corrompida deve exibir indicador de Hiperoxigenação/Filtro.")
	assert_true(bool(_main.notebook_ui.get_displayed_state()["all_buttons_focus_none"]))


func test_live_language_switch_via_unified_notebook_and_combat_guard() -> void:
	# Abre Aba Mapa & Idioma [M] no Caderno Unificado: trava movimento/câmera e bloqueia captura cursor.
	_main.unified_input.map_toggle_pressed.emit()
	assert_true(_main.notebook_ui.is_open())
	assert_eq(_main.notebook_ui.get_active_tab(), DetectiveNotebookUI.Tab.MAP)
	assert_true(_main.player.is_movement_locked())
	assert_true(_main.player.is_look_locked())
	assert_false(_main._can_capture_cursor())

	# Troca idioma para Inglês via botão da Aba Mapa -> atualiza GameHUD e Caderno em tempo real!
	assert_true(_main.notebook_ui.press_locale_button("en"))
	assert_eq(_main.localization_manager.get_locale(), "en")
	assert_eq(str(_main.hud.get_displayed_values()["sanity_text"]), "Sanity: 100 / 100")
	assert_ne(str(_main.notebook_ui.get_displayed_state()["map_feedback"]), "")

	# Fecha o Caderno -> feedback limpo e botão fechado não dispara.
	_main.unified_input.map_toggle_pressed.emit()
	assert_false(_main.notebook_ui.is_open())
	assert_eq(str(_main.notebook_ui.get_displayed_state()["map_feedback"]), "")
	assert_false(_main.notebook_ui.press_locale_button("fr"))

	# Em combate ACTIVE: abrir Aba Mapa/Mundo é bloqueado.
	_main.unified_input.combat_toggle_pressed.emit()
	_main.unified_input.map_toggle_pressed.emit()
	assert_false(_main.notebook_ui.is_open())


func test_corrupted_district_enters_procedural_wing_advances_clock_and_preserves_fixed_rooms() -> void:
	var d1_fail: Dictionary = _main.enter_district_procedural_wing("district_1")
	assert_false(bool(d1_fail["ok"]))
	assert_string_starts_with(str(d1_fail["error"]), "DISTRICT_NOT_PROCEDURAL_OR_NOT_CORRUPTED:")

	var block_before: int = _main.world_state_manager.get_clock().get_block()
	var d6_ok: Dictionary = _main.enter_district_procedural_wing("district_6")
	assert_true(bool(d6_ok["ok"]))
	assert_true(DungeonTypes.is_procedural_room_id(_main.scene_router.get_current_scene_id()))
	assert_eq(_main.world_state_manager.get_clock().get_block(), block_before + 1)
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))


func test_transactional_v4_quick_save_and_quick_load_fail_closed() -> void:
	assert_true(bool(_main.localization_manager.set_locale("fr")["ok"]))
	assert_true(bool(_main.world_state_manager.travel_to_district("district_2")["ok"]))
	assert_true(bool(_main.world_state_manager.trigger_district_warning("district_2")["ok"]))
	_main.unified_input.quick_save_pressed.emit()

	assert_true(bool(_main.localization_manager.set_locale("es")["ok"]))
	assert_true(bool(_main.world_state_manager.travel_to_district("district_4")["ok"]))
	assert_eq(_main.localization_manager.get_locale(), "es")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_4")

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.localization_manager.get_locale(), "fr")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_2")
	assert_eq(_main.world_state_manager.get_district_state("district_2"), WorldTypes.DistrictState.WARNING)
	assert_eq(_main.world_state_manager.get_clock().get_block(), WorldTypes.TimeBlock.DUSK)

	var bad_path: String = _main.save_manager.get_slot_path(MainScene.QUICK_SAVE_SLOT)
	var file: FileAccess = FileAccess.open(bad_path, FileAccess.WRITE)
	file.store_string(
		'{"schema_version":4,"slot_id":1,"saved_at_unix":1700000999,"scene_id":"test_room","player_position":{"x":0.0,"y":0.1,"z":3.0},"stats":{},"skills":{},"clues":[],"deductions":[],"dialogue_flags":{},"inventory":{},"roguelike_state":{"seed":0,"room_count":6,"step_counter":0,"visited_rooms":[],"looted_rooms":[],"cleared_rooms":[]},"locale":"xx-INVALID","world_state":{"day_number":9,"time_block":0,"active_district_id":"district_1","districts":{"district_1":0,"district_2":0,"district_3":0,"district_4":0,"district_5":0,"district_6":2}}}'
	)
	file.close()

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.localization_manager.get_locale(), "fr")
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_2")
	assert_eq(_main.world_state_manager.get_clock().get_day_number(), 1)


func test_notebook_map_guards_corrupted_bar_wing_atmosphere_and_v4_locale_hud_sync() -> void:
	assert_true(bool(_main.enter_district_procedural_wing("district_6")["ok"]))
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_6")
	var proc_node: Node = _main.scene_router.get_current_scene_node()
	assert_eq(WorldAtmosphereApplier.count_world_environments(proc_node), 1)
	assert_eq(str(proc_node.get_meta("visual_quadrant", "")), "night_corrupted")
	assert_almost_eq(float(proc_node.get_meta("fog_depth_end", 0.0)), 6.0, 0.01)

	assert_true(bool(_main.localization_manager.set_locale("fr")["ok"]))
	_main.unified_input.quick_save_pressed.emit()
	assert_true(bool(_main.localization_manager.set_locale("es")["ok"]))
	assert_eq(str(_main.hud.get_displayed_values()["sanity_text"]), "Cordura: 100 / 100")

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.localization_manager.get_locale(), "fr")
	assert_eq(str(_main.hud.get_displayed_values()["sanity_text"]), "Santé mentale: 100 / 100")

	# Diálogo ativo bloqueia abertura do Caderno e troca de idioma.
	assert_true(bool(_main.dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())["ok"]))
	_main.unified_input.map_toggle_pressed.emit()
	assert_false(_main.notebook_ui.is_open())
	_main.notebook_ui.locale_selected.emit("en")
	assert_eq(_main.localization_manager.get_locale(), "fr")
	_main.dialogue_engine.end_dialogue()

	# Quando district_1 entra em CORRUPTED (Ato 2), botão do Bar fica desabilitado no Caderno e Motel segue ativo.
	_main.world_state_manager.set_act_number(2)
	assert_true(bool(_main.world_state_manager.trigger_district_warning("district_1")["ok"]))
	assert_true(bool(_main.world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, _main.player_stats)["ok"]))
	assert_eq(_main.world_state_manager.get_district_state("district_1"), WorldTypes.DistrictState.CORRUPTED)
	var nb_state: Dictionary = _main.notebook_ui.get_displayed_state()
	assert_true(bool(nb_state["rest_bar_disabled"]), "Botão do Bar deve estar desabilitado com Hub corrompido.")
	assert_false(bool(nb_state["rest_motel_disabled"]), "Botão do Motel deve continuar ativo com Hub corrompido.")


func _clean_saves() -> void:
	for slot_id: int in range(1, 4):
		if _main != null and _main.save_manager != null and _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
