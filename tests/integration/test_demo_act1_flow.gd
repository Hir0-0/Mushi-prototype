extends GutTest

## Testes de integração ponta-a-ponta da Demo MVP Frente A (Issue #9):
## - Boot nativo em ashpine_main_street + Tab abre Diário (sem teleporte para test_room).
## - Lanterna [F] + headbob (±0.035m andando, desligado na mira FPS .38).
## - Ajuste 4: portas desativadas e bloqueadas durante combate/VICTORY/DEFEAT + pushback físico seguro.
## - Arco completo Ato 1: Hub -> Bar (0 blocos, Martha/Clara/Xerife -> coop_keys) -> Descanso Bar/Motel
##   (Ajuste 2) + Delgado's aberto de Dia (Ajuste 3) -> Cooperativa (+1 bloco, district_2) ->
##   Puzzle 84-07-TK (Fichas + Mapa Rural + district_2 WARNING) -> Trilha (+1 bloco, district_4 Ajuste 1) ->
##   1º Trabalhador Mutado (billboard NEAREST) -> Barreira de Miasma (-5 Sanidade + Fim Ato 1) + Save v4.

const TEST_SAVE_DIR: String = "user://gut_demo_act1_saves"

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


func test_native_demo_boot_tab_opens_journal_flashlight_headbob_and_door_combat_safety() -> void:
	# 1) Boot nativo na Rua Principal de Ashpine (DUSK, Noite 1) preservando test_room/secondary_room no roteador.
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))
	assert_eq(_main.investigables_container.find_children("*", "Label3D", true, false).size(), 0)

	# 2) Nas 4 salas Demo, Tab (switch_room_pressed) abre/fecha o DetectiveNotebookUI e NÃO teleporta para test_room.
	_main.unified_input.switch_room_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)
	assert_true(_main.notebook_ui.is_open(), "Tab na Demo deve abrir o Caderno Unificado.")
	_main.unified_input.switch_room_pressed.emit()
	assert_false(_main.notebook_ui.is_open())

	# 3) Lanterna [F] liga/desliga e dispara hook silencioso de áudio.
	assert_false(_main.player.is_flashlight_enabled())
	_main.unified_input.flashlight_toggle_pressed.emit()
	assert_true(_main.player.is_flashlight_enabled())
	assert_eq(str(_main.audio_hooks.get_last_event().get("sfx_id", "")), "flashlight_click")

	# 4) Headbob ativo andando (<= 0.035m) e zerado imediatamente em combate FPS (.38).
	_main.unified_input.inject_move_vector(Vector2(0.0, -1.0))
	for _i: int in range(10):
		_main.player.step_movement(0.05)
	var bob_walking: Vector3 = _main.player.get_camera_bob_offset()
	assert_gt(absf(bob_walking.y), 0.001, "Headbob deve oscilar levemente durante caminhada.")
	assert_lte(absf(bob_walking.y), PlayerController.HEADBOB_AMPLITUDE_Y + 0.001)
	_main.unified_input.clear_injected_input()

	# 5) Ajuste 4: combate ativo desabilita todas as InteractiveDoor3D e bloqueia interação de porta.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_true(_main.player.is_aiming_fps(), "Combate FPS deve ativar aiming_fps e desligar headbob.")
	assert_eq(_main.player.get_camera_bob_offset(), Vector3.ZERO)

	var bar_door: InteractiveDoor3D = _main.find_door_in_current_room("door_bar")
	assert_not_null(bar_door)
	assert_false(bar_door.is_interaction_enabled(), "Colisão da porta deve ser desligada durante combate (Ajuste 4).")
	var blocked: Dictionary = _main.interact_with_door(bar_door)
	assert_false(bool(blocked["ok"]))
	assert_eq(str(blocked["error"]), "BLOCKED_BY_ACTIVE_STATE")

	# Encerra combate e confirma reativação da porta.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_true(bar_door.is_interaction_enabled())


func test_full_act1_vertical_slice_hub_bar_coop_puzzle_trail_worker_miasma_and_save_v4() -> void:
	# 1) Hub -> Bar (OPEN_INTRA: 0 blocos, corte yohaku 0.35s, piso wood).
	var block_initial: int = _main.world_state_manager.get_clock().get_block()
	var bar_door: InteractiveDoor3D = _main.find_door_in_current_room("door_bar")
	var enter_bar: Dictionary = _main.interact_with_door(bar_door)
	assert_true(bool(enter_bar["ok"]))
	assert_almost_eq(float(enter_bar["fade_duration"]), 0.35, 0.001)
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_RUSTY_LANTERN_BAR)
	assert_eq(_main.world_state_manager.get_clock().get_block(), block_initial, "Entrada no Bar é intra-distrito (0 blocos).")
	assert_eq(_main.player.current_surface_type, "wood")

	# Valida billboards reais de Martha, Clara e Xerife com TEXTURE_FILTER_NEAREST.
	var martha: InvestigableObject3D = _main.investigables_container.find_child("Investigable_npc_martha_bar", true, false) as InvestigableObject3D
	assert_not_null(martha)
	assert_not_null(martha.get_billboard_sprite())
	assert_eq(martha.get_billboard_sprite().texture_filter, BaseMaterial3D.TEXTURE_FILTER_NEAREST)

	# 2) Diálogo Noir Martha/Clara/Xerife -> retrato por_martha.png NEAREST + zoom FOV 75°->62° + recebe coop_keys!
	_main.dialogue_engine.start_dialogue(Act1DemoData.build_bar_arrival_dialogue())
	var dlg_state: Dictionary = _main.investigation_hud.get_displayed_state()
	assert_true(bool(dlg_state["portrait_has_texture"]), "Diálogo Noir deve carregar retrato por_martha.png.")
	assert_string_contains(str(dlg_state["portrait_path"]), "por_martha.png")
	assert_true(_main.player.is_dialogue_zoom_active(), "Diálogo Noir deve ativar zoom FOV 75° -> 62°.")
	_main.dialogue_engine.choose_option(0) # Tom conciliador -> Clara entrega coop_keys
	assert_true(_main.inventory_manager.has_item("coop_keys", 1), "Clara deve entregar coop_keys no diálogo do Bar.")
	_main.dialogue_engine.choose_option(0) # Encerra diálogo
	assert_false(_main.player.is_dialogue_zoom_active())

	# 3) Descanso no Bar via rest_at_hub(REST_LOCATION_BAR) vira Dia (AFTERNOON) -> Noite (DUSK).
	_main.player_stats.set_hp(60)
	var rest_bed: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_bar_rest_bed", true, false) as InvestigableObject3D
	assert_not_null(rest_bed)
	_main._execute_custom_investigable_action(rest_bed)
	assert_eq(_main.world_state_manager.get_clock().get_period(), WorldTypes.DayPeriod.NIGHT)
	assert_gt(_main.player_stats.hp, 60)

	# 4) Sai do Bar -> Rua Principal -> entra no Pinecrest Motel (motel_hub) -> descansa no Quarto 4 (Noite -> Dia).
	var exit_bar_door: InteractiveDoor3D = _main.find_door_in_current_room("door_bar_exit")
	assert_true(bool(_main.interact_with_door(exit_bar_door)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)

	var motel_door: InteractiveDoor3D = _main.find_door_in_current_room("door_motel")
	var motel_res: Dictionary = _main.interact_with_door(motel_door)
	assert_true(bool(motel_res["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_MOTEL_HUB)

	var motel_bed: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_motel_room4_bed", true, false) as InvestigableObject3D
	assert_not_null(motel_bed)
	_main._execute_custom_investigable_action(motel_bed)
	assert_eq(_main.world_state_manager.get_clock().get_period(), WorldTypes.DayPeriod.DAY)

	var motel_exit: InteractiveDoor3D = _main.find_door_in_current_room("door_motel_exit")
	assert_true(bool(_main.interact_with_door(motel_exit)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)

	# De Dia, Delgado's General Store abre (Ajuste 3)!
	var store_door: InteractiveDoor3D = _main.find_door_in_current_room("door_store")
	var shop_day_res: Dictionary = _main.interact_with_door(store_door)
	assert_true(bool(shop_day_res["ok"]), "Delgado's General Store deve abrir durante o Dia (Ajuste 3).")
	assert_eq(str(shop_day_res["action"]), "day_shop")
	_main.dialogue_engine.end_dialogue()

	# 5) Portão da Cooperativa destranca com coop_keys e entra (+1 bloco, district_2, fade 0.45s).
	var block_before_coop: int = _main.world_state_manager.get_clock().get_block()
	var coop_gate: InteractiveDoor3D = _main.find_door_in_current_room("door_coop_gate")
	var enter_coop: Dictionary = _main.interact_with_door(coop_gate)
	assert_true(bool(enter_coop["ok"]))
	assert_almost_eq(float(enter_coop["fade_duration"]), 0.45, 0.001)
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_COOP_ARCHIVE_SHED)
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_2")
	assert_ne(_main.world_state_manager.get_clock().get_block(), block_before_coop)

	# 6) Resolve puzzle 74-09-13 -> erro aplica -3 Sanidade sem travar (Confirmação 1); sucesso concede Fichas + Mapa Rural + district_2 WARNING!
	assert_not_null(_main.investigables_container.find_child("Investigable_obj_coop_newspaper", true, false))
	assert_not_null(_main.investigables_container.find_child("Investigable_obj_coop_manifest", true, false))
	assert_not_null(_main.investigables_container.find_child("Investigable_obj_coop_ledger", true, false))
	var san_before_pad_err: int = _main.player_stats.sanity
	var pad_fail: Dictionary = _main.try_solve_coop_padlock("76", "09", "13")
	assert_false(bool(pad_fail["ok"]))
	assert_eq(_main.player_stats.sanity, san_before_pad_err - 3, "Erro no cadeado 74-09-13 deve aplicar -3 Sanidade sem travar.")
	var pad_ok: Dictionary = _main.try_solve_coop_padlock("74", "09", "13")
	assert_true(bool(pad_ok["ok"]))
	assert_true(_main.inventory_manager.has_item("missing_persons_files", 1))
	assert_true(_main.inventory_manager.has_item("rural_map", 1))
	assert_eq(_main.world_state_manager.get_district_state("district_2"), WorldTypes.DistrictState.WARNING)

	# Ressalva 1: uso de whiskey_flask pelo inventário no mundo aplica efeito Letes fail-safe e grava mancha no Caderno.
	_main.investigation_journal.add_clue_by_id("clue_emily_letter")
	_main.investigation_journal.add_clue_by_id("clue_precinct_truck_permits")
	var ded3_res: Dictionary = _main.investigation_journal.combine_clue_list([
		"clue_emily_letter",
		"clue_precinct_truck_permits",
		"clue_missing_persons_files",
	])
	assert_true(bool(ded3_res["ok"]))
	assert_true(_main.investigation_journal.has_deduction("deduction_mines_origin"))
	_main.inventory_manager.add_item("whiskey_flask", 2)
	_main._on_use_inventory_item_requested("whiskey_flask")
	assert_false(_main.investigation_journal.has_deduction("deduction_mines_origin"), "Uísque pelo inventário no mundo deve aplicar Letes.")
	assert_gt((_main.notebook_ui.get_displayed_state()["lethe_smudges"] as Array).size(), 0, "Mancha Letes deve aparecer no Caderno Unificado.")
	_main._on_use_inventory_item_requested("whiskey_flask")
	assert_eq(_main.investigation_journal.get_unlocked_deduction_ids().size(), 0)
	var rebuild_res: Dictionary = _main.investigation_journal.combine_clue_list([
		"clue_missing_persons_files",
		"clue_emily_letter",
		"clue_precinct_truck_permits",
	])
	assert_true(bool(rebuild_res["ok"]))
	assert_true(_main.investigation_journal.has_deduction("deduction_mines_origin"))

	# 7) Retorna ao Hub e destranca Trilha da Encosta com rural_map -> entra em district_4 (Ajuste 1!).
	var coop_exit: InteractiveDoor3D = _main.find_door_in_current_room("door_coop_exit")
	assert_true(bool(_main.interact_with_door(coop_exit)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_ASHPINE_MAIN_STREET)

	var trail_door: InteractiveDoor3D = _main.find_door_in_current_room("door_trail_east")
	var enter_trail: Dictionary = _main.interact_with_door(trail_door)
	assert_true(bool(enter_trail["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_HILLSIDE_TRAIL)
	assert_eq(_main.world_state_manager.get_active_district_id(), "district_4", "Trilha da Encosta deve ser district_4 (Ajuste 1).")
	assert_eq(_main.player.current_surface_type, "mud")

	# 8) Combate em tempo real Sulfur com 1º Trabalhador Mutado (Estágio 3) usando spr_enemy_worker_stage3.png NEAREST.
	var start_worker: Dictionary = _main.start_trail_worker_encounter()
	assert_true(bool(start_worker["ok"]))
	var worker_target: EnemyTarget3D = _main.combat_targets_container.find_child("EnemyTarget_trail_worker_stage3", true, false) as EnemyTarget3D
	assert_not_null(worker_target)
	assert_not_null(worker_target.get_billboard_sprite())
	assert_eq(worker_target.get_billboard_sprite().texture_filter, BaseMaterial3D.TEXTURE_FILTER_NEAREST)
	assert_eq(worker_target.find_children("*", "Label3D", true, false).size(), 0)

	# Derrota o Trabalhador Mutado em tempo real via disparo primário (.38) e sai da tela de vitória.
	var worker_data: CombatEnemy = _main.combat_manager.get_enemy_by_id("trail_worker_stage3")
	worker_data.hp = 1
	_main.player.get_camera().look_at(worker_target.get_body_world_center(), Vector3.UP)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_main.unified_input.primary_fire_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.VICTORY)
	assert_true(bool(_main.dialogue_engine.get_flag("trail_worker_defeated", false)))
	_main.unified_input.combat_toggle_pressed.emit() # Fecha tela de VICTORY

	# 9) Barreira de Miasma no topo (+4.0m): -5 Sanidade + pushback físico seguro + Fim do Ato 1.
	var barrier: InteractiveDoor3D = _main.find_door_in_current_room("door_miasma_barrier")
	assert_not_null(barrier)
	_main.player.set_spawn_position(Vector3(barrier.position.x, 4.15, barrier.position.z + 1.4), 0.0)
	var san_before_miasma: int = _main.player_stats.sanity
	var z_before_push: float = _main.player.global_position.z
	var miasma_res: Dictionary = _main.interact_with_door(barrier)
	assert_false(bool(miasma_res["ok"]))
	assert_eq(str(miasma_res["action"]), "locked_miasma")
	assert_eq(_main.player_stats.sanity, san_before_miasma - 5)
	assert_gt(_main.player.global_position.z, z_before_push, "Pushback físico deve recuar o jogador para longe da barreira.")
	assert_true(_main.demo_ending_overlay.is_modal_open(), "Barreira de Miasma deve exibir o encerramento da Demo MVP.")

	# Ajuste 4: pushback físico contra o limite traseiro da trilha nunca atravessa o backstop (-28.4m).
	_main.player.set_spawn_position(Vector3(barrier.position.x, 4.15, -27.2), 0.0)
	_main.player.apply_pushback(Vector3(0.0, 0.0, -1.0), 2.5)
	assert_gt(_main.player.global_position.z, -28.2, "Pushback físico deve respeitar colisão sólida e nunca atravessar paredes.")

	# Valida FOCUS_NONE nos overlays da Frente A.
	for btn: Node in _main.padlock_overlay.find_children("*", "Button", true, false):
		assert_eq((btn as Button).focus_mode, Control.FOCUS_NONE)
	for btn: Node in _main.demo_ending_overlay.find_children("*", "Button", true, false):
		assert_eq((btn as Button).focus_mode, Control.FOCUS_NONE)

	# 10) Round-trip Save/Load v4 preserva progresso da Demo (flags, cadeado resolvido, dedução 3 pistas, cena).
	_main.demo_ending_overlay.close_modal()
	_main.unified_input.quick_save_pressed.emit()
	_main.coop_padlock.reset()
	assert_false(_main.coop_padlock.is_unlocked())
	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_HILLSIDE_TRAIL)
	assert_true(_main.coop_padlock.is_unlocked(), "Quick-load v4 deve restaurar estado resolvido do cadeado 74-09-13.")
	assert_true(bool(_main.dialogue_engine.get_flag("trail_worker_defeated", false)))
	assert_true(_main.investigation_journal.has_deduction("deduction_mines_origin"))


func test_padlock_cabinet_raycast_exposes_custom_action_and_shows_lock_reticle_frame() -> void:
	_main.inventory_manager.add_item("coop_keys", 1)
	var coop_gate: InteractiveDoor3D = _main.find_door_in_current_room("door_coop_gate")
	assert_true(bool(_main.interact_with_door(coop_gate)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_COOP_ARCHIVE_SHED)

	var cabinet: InvestigableObject3D = _main.investigables_container.find_child("Investigable_obj_coop_locked_cabinet", true, false) as InvestigableObject3D
	assert_not_null(cabinet)
	var center: Vector3 = cabinet.get_world_center()
	_main.player.set_spawn_position(Vector3(center.x, 0.1, center.z + 2.0), 0.0)
	_main.player.get_camera().look_at(center, Vector3.UP)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var cast_res: Dictionary = InteractionCaster.cast_from_camera(
		_main.player.get_camera(),
		InteractionCaster.DEFAULT_MAX_RANGE,
		[_main.player.get_rid()]
	)
	assert_true(bool(cast_res["hit"]))
	assert_eq(str(cast_res["investigable_id"]), "obj_coop_locked_cabinet")
	assert_eq(str(cast_res["custom_action"]), "open_padlock")

	_main.hud.update_reticle_and_prompt(cast_res, false, {}, false)
	assert_eq(
		int(_main.hud.get_displayed_values()["reticle_frame"]),
		GameHUD.ReticleFrame.LOCK,
		"Mirar no armário 74-09-13 deve ativar a célula LOCK (frame 2) de ui_reticle_sheet.png."
	)


func _clean_saves() -> void:
	for i: int in range(1, 4):
		var path: String = "%s/slot_%d.json" % [TEST_SAVE_DIR, i]
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
