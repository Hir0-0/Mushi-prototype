extends GutTest

## Testes de regressão de integração sobre MainScene (Patch 2 Sulfur + UI v2.0 — Issue #10).
## Garante sincronização entre combate tempo real, Caderno Unificado, PauseMenuOverlay e quick-load v4.

const TEST_SAVE_DIR: String = "user://gut_regression_main_saves"

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	_main.initial_scene_id = MainScene.SCENE_TEST_ROOM
	add_child_autofree(_main)
	_main.save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_test_saves()


func after_each() -> void:
	_clean_test_saves()
	await get_tree().process_frame


func test_quick_load_stops_active_combat_resets_holds_fov_and_rejects_unknown_scene() -> void:
	var valid_slot: SaveSlotData = SaveSlotData.new()
	valid_slot.scene_id = MainScene.SCENE_SECONDARY_ROOM
	valid_slot.player_position = Vector3(1.2, 0.1, -1.5)
	valid_slot.stats = PlayerStats.new().to_dict()
	assert_true(_main.save_manager.save_slot(MainScene.QUICK_SAVE_SLOT, valid_slot)["ok"])

	# Inicia combate tempo real, ativa hold/zoom e reduz HP.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_true(_main.combat_manager.is_active())
	assert_eq(_main.combat_targets_container.get_child_count(), 2)
	_main.player.set_dialogue_zoom(true, true)
	_main.unified_input.set_injected_hold("ptsd", true)
	_main.player_stats.set_hp(30)

	# Dispara quick-load (F6/F9) durante combate ativo.
	_main.unified_input.quick_load_pressed.emit()

	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_SECONDARY_ROOM)
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_eq(_main.combat_targets_container.get_child_count(), 0)
	assert_false(bool(_main.combat_hud.get_displayed_combat_state()["combat_visible"]))
	assert_false(_main.unified_input.is_ptsd_held(), "Ressalva 1: quick-load deve zerar holds ativos.")
	assert_almost_eq(_main.player.get_camera().fov, PlayerController.DEFAULT_FOV, 0.05, "Ressalva 1: quick-load deve restaurar FOV 75°.")
	assert_eq(_main.player_stats.hp, 100)

	# Save com scene_id inexistente deve falhar fail-closed preservando estado atual.
	var invalid_scene_slot: SaveSlotData = SaveSlotData.new()
	invalid_scene_slot.scene_id = "unknown_room_id"
	invalid_scene_slot.player_position = Vector3(4.0, 0.1, 4.0)
	invalid_scene_slot.stats = {"hp": 10, "max_hp": 100, "stamina": 10, "max_stamina": 100, "sanity": 10, "max_sanity": 100, "ap": 1, "max_ap": 4}
	assert_true(_main.save_manager.save_slot(MainScene.QUICK_SAVE_SLOT, invalid_scene_slot)["ok"])

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_SECONDARY_ROOM)
	assert_eq(_main.player_stats.hp, 100)
	assert_string_contains(str(_main.hud.get_displayed_values()["status_text"]), "UNKNOWN_SCENE_ID")


func test_combat_toggle_restarts_from_defeat_and_victory_locks_until_dismiss() -> void:
	_main.unified_input.combat_toggle_pressed.emit()
	_main.player_stats.set_hp(1)
	var e1: CombatEnemy = _main.combat_manager.get_enemy_by_id("sporling_1")
	e1.world_position = _main.player.global_position + Vector3(0.0, 0.0, -1.8)
	for _i: int in range(25):
		_main.combat_manager.step(0.1, _main.player.global_position)
		if _main.combat_manager.get_state() == CombatTypes.CombatState.DEFEAT:
			break

	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.DEFEAT)
	assert_true(_main.player.is_movement_locked(), "Em DEFEAT, WASD deve permanecer travado.")
	_main.unified_input.journal_toggle_pressed.emit()
	assert_false(_main.notebook_ui.is_open(), "Caderno não deve abrir sobre DEFEAT.")

	# Reinicia a partir de DEFEAT com HP restaurado.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.ACTIVE)
	assert_eq(_main.player_stats.hp, PlayerStats.DEFAULT_MAX_HP)

	# Abate ambos os inimigos em tempo real -> VICTORY trava movimento até sair.
	var a1: CombatEnemy = _main.combat_manager.get_enemy_by_id("sporling_1")
	var a2: CombatEnemy = _main.combat_manager.get_enemy_by_id("stalker_1")
	a1.hp = 1
	a2.hp = 1
	_main.combat_manager.fire_revolver({"hit": true, "enemy_id": "sporling_1", "is_weak_point": false})
	_main.combat_manager.step(0.5, _main.player.global_position)
	_main.combat_manager.fire_revolver({"hit": true, "enemy_id": "stalker_1", "is_weak_point": false})
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.VICTORY)
	assert_true(_main.player.is_movement_locked())

	# Sair devolve exploração livre.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_false(_main.player.is_movement_locked())


func test_cursor_capture_is_blocked_while_notebook_pause_or_dialogue_is_open() -> void:
	assert_true(_main._can_capture_cursor())

	# Caderno Unificado aberto bloqueia captura de cursor.
	_main.unified_input.journal_toggle_pressed.emit()
	assert_true(_main.notebook_ui.is_open())
	assert_false(_main._can_capture_cursor())
	_main.unified_input.toggle_cursor_pressed.emit() # ESC fecha o Caderno
	assert_false(_main.notebook_ui.is_open())

	# PauseMenuOverlay aberto bloqueia captura de cursor.
	_main.unified_input.toggle_cursor_pressed.emit()
	assert_true(_main.pause_menu.is_pause_open())
	assert_false(_main._can_capture_cursor())
	_main.unified_input.toggle_cursor_pressed.emit()

	# Diálogo Noir aberto bloqueia captura de cursor e aplica zoom FOV 75° -> 62°.
	_main.dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
	assert_true(_main.investigation_hud.is_modal_open())
	assert_false(_main._can_capture_cursor())
	assert_true(_main.player.is_dialogue_zoom_active())


func test_quick_load_clears_gore_ptsd_cooldown_supports_v1_to_v4_stats_and_locks_ended_combat_inputs() -> void:
	# 1) Save v1 legado (com chaves antigas ap/max_ap) e save v4 sem ap/max_ap devem carregar intactos sem barra de AP.
	var v1_legacy: Dictionary = {
		"schema_version": 1,
		"slot_id": 1,
		"saved_at_unix": 1700000000,
		"scene_id": MainScene.SCENE_TEST_ROOM,
		"player_position": {"x": 0.5, "y": 0.1, "z": 1.5},
		"stats": {"hp": 72, "max_hp": 100, "stamina": 64, "max_stamina": 100, "sanity": 80, "max_sanity": 100, "ap": 2, "max_ap": 4},
	}
	var migrated_res: Dictionary = SaveSlotData.from_dict(v1_legacy)
	assert_true(bool(migrated_res["ok"]))
	var slot_v4: SaveSlotData = migrated_res["data"] as SaveSlotData
	assert_true(bool(_main.save_manager.save_slot(MainScene.QUICK_SAVE_SLOT, slot_v4)["ok"]))

	# Dispara gore flash + cooldown PTSD antes do quick-load.
	_main.retro_post_process.trigger_gore_flash(0.9)
	assert_gt(float(_main.retro_post_process.get_effect_state()["gore_flash"]), 0.5)
	_main.player_stats.set_sanity(40)
	assert_true(bool(_main.combat_manager.update_ptsd_countdown(CombatManager.PTSD_HOLD_DURATION_SEC + 0.1, true)["ok"]))
	assert_true(_main.combat_manager.is_calm_focus_active())

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.player_stats.hp, 72)
	assert_eq(_main.player_stats.stamina, 64)
	assert_eq(_main.player_stats.sanity, 80)
	assert_false(bool(_main.hud.get_displayed_values()["has_ap_bar"]), "GameHUD v2.0 não deve exibir barra de AP após load de save v1.")
	assert_almost_eq(float(_main.retro_post_process.get_effect_state()["gore_flash"]), 0.0, 0.001, "Quick-load deve limpar flash residual de gore.")
	assert_false(_main.combat_manager.is_calm_focus_active(), "Quick-load deve limpar foco calmo/cooldown PTSD da timeline anterior.")

	# 2) Em VICTORY, troca de slot [1..4] e recarga [R] devem permanecer bloqueados.
	_main.inventory_manager.add_item("ammo_38_cartridge", 4)
	_main.unified_input.combat_toggle_pressed.emit()
	var e1: CombatEnemy = _main.combat_manager.get_enemy_by_id("sporling_1")
	var e2: CombatEnemy = _main.combat_manager.get_enemy_by_id("stalker_1")
	e1.hp = 1
	e2.hp = 1
	_main.combat_manager.fire_revolver({"hit": true, "enemy_id": "sporling_1", "is_weak_point": false})
	_main.combat_manager.step(0.5, _main.player.global_position)
	_main.combat_manager.fire_revolver({"hit": true, "enemy_id": "stalker_1", "is_weak_point": false})
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.VICTORY)

	_main.unified_input.weapon_slot_pressed.emit(CombatTypes.WeaponSlot.CROWBAR)
	assert_eq(_main.combat_manager.get_active_slot(), CombatTypes.WeaponSlot.REVOLVER_38, "Troca de arma deve ficar bloqueada em VICTORY.")
	_main.unified_input.reload_pressed.emit()
	assert_false(_main.combat_manager.is_reloading(), "Recarga [R] deve ficar bloqueada em VICTORY.")


func _clean_test_saves() -> void:
	if _main == null or _main.save_manager == null:
		return
	for slot_id: int in range(1, 4):
		if _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
