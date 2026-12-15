extends GutTest

## Testes de integração do Ciclo 4 + Caderno Unificado (DetectiveNotebookUI) e Combate Sulfur:
## - Limpeza de salas proc_room_* ao trocar de seed preservando test_room e secondary_room.
## - Quick-load v4 transacional (falha em UNKNOWN_SCENE_ID não muta estado vivo).
## - Caderno Unificado bloqueado em combate ACTIVE/VICTORY/DEFEAT (Ressalva 1) + zero Label3D.

const TEST_SAVE_DIR: String = "user://gut_integration_cycle4_saves"

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	_main.initial_scene_id = MainScene.SCENE_TEST_ROOM
	add_child_autofree(_main)
	_main.save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_saves()


func after_each() -> void:
	_clean_saves()
	await get_tree().process_frame


func test_procedural_dungeon_navigation_seed_swap_and_fixed_room_preservation() -> void:
	var gen1: Dictionary = _main.start_procedural_dungeon(101, 6)
	assert_true(bool(gen1["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	assert_true(_main.scene_router.has_scene("proc_room_5"))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))

	var gen2: Dictionary = _main.start_procedural_dungeon(202, 4)
	assert_true(bool(gen2["ok"]))
	assert_true(_main.scene_router.has_scene("proc_room_3"))
	assert_false(_main.scene_router.has_scene("proc_room_4"))
	assert_false(_main.scene_router.has_scene("proc_room_5"))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))

	var start_exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var first_neighbor: String = str(start_exits.values()[0])
	var nav_res: Dictionary = _main.navigate_to_procedural_room(first_neighbor)
	assert_true(bool(nav_res["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), first_neighbor)


func test_unified_notebook_tabs_combat_block_and_focus_none() -> void:
	assert_true(bool(_main.notebook_ui.get_displayed_state()["all_buttons_focus_none"]))

	# Fora de combate: I / M / J / K trocam abas do Caderno Unificado travando movimento e câmera.
	_main.unified_input.inventory_toggle_pressed.emit()
	assert_true(_main.notebook_ui.is_open())
	assert_eq(_main.notebook_ui.get_active_tab(), DetectiveNotebookUI.Tab.INVENTORY)
	assert_true(_main.player.is_movement_locked())
	assert_true(_main.player.is_look_locked())

	_main.unified_input.map_toggle_pressed.emit()
	assert_eq(_main.notebook_ui.get_active_tab(), DetectiveNotebookUI.Tab.MAP)

	_main.unified_input.journal_toggle_pressed.emit()
	assert_eq(_main.notebook_ui.get_active_tab(), DetectiveNotebookUI.Tab.DEDUCTION)

	_main.unified_input.voices_tab_pressed.emit()
	assert_eq(_main.notebook_ui.get_active_tab(), DetectiveNotebookUI.Tab.VOICES)
	_main.unified_input.voices_tab_pressed.emit()
	assert_false(_main.notebook_ui.is_open())

	# Ressalva 1: em combate ACTIVE, Caderno Unificado (I/M/J/K) fica bloqueado (ritmo Sulfur via [Q]).
	_main.unified_input.combat_toggle_pressed.emit()
	_main.unified_input.inventory_toggle_pressed.emit()
	_main.unified_input.map_toggle_pressed.emit()
	assert_false(_main.notebook_ui.is_open(), "Caderno Unificado deve permanecer bloqueado durante combate ACTIVE.")


func test_transactional_v3_quick_save_and_quick_load_fail_closed() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	var exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var neighbor: String = str(exits.values()[0])
	_main.navigate_to_procedural_room(neighbor)
	if _main.combat_manager.is_active():
		_main.unified_input.combat_toggle_pressed.emit()

	assert_true(bool(_main.inventory_manager.combine_items("alcohol_flask", "dry_cloth")["ok"]))
	_main.unified_input.quick_save_pressed.emit()

	_main.unified_input.switch_room_pressed.emit()
	_main.inventory_manager.clear_inventory()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 0)

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), neighbor)
	assert_eq(int(_main.active_dungeon.get("seed", 0)), 777)
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 1)

	var bad_slot: SaveSlotData = SaveSlotData.new()
	bad_slot.scene_id = "proc_room_99"
	bad_slot.player_position = Vector3.ZERO
	bad_slot.stats = {"hp": 10, "max_hp": 100, "stamina": 10, "max_stamina": 100, "sanity": 10, "max_sanity": 100, "ap": 1, "max_ap": 4}
	bad_slot.inventory = {"field_bandage": 5}
	bad_slot.roguelike_state = {
		"seed": 888,
		"room_count": 4,
		"step_counter": 1,
		"visited_rooms": ["proc_room_0"],
		"looted_rooms": [],
		"cleared_rooms": [],
	}
	assert_true(bool(_main.save_manager.save_slot(MainScene.QUICK_SAVE_SLOT, bad_slot)["ok"]))

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), neighbor)
	assert_eq(int(_main.active_dungeon.get("seed", 0)), 777)
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 1)
	assert_string_contains(str(_main.hud.get_displayed_values()["status_text"]), "UNKNOWN_SCENE_ID")


func test_quick_load_same_proc_room_id_different_seed_rebuilds_3d_room() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	_main.unified_input.quick_save_pressed.emit()

	assert_true(bool(_main.start_procedural_dungeon(4201, 6)["ok"]))
	var seed_4201_node: Node = _main.scene_router.get_current_scene_node()
	assert_not_null(seed_4201_node)

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(int(_main.active_dungeon.get("seed", 0)), 777)
	var reloaded_node: Node = _main.scene_router.get_current_scene_node()
	assert_ne(reloaded_node.get_instance_id(), seed_4201_node.get_instance_id())


func test_reentering_active_dungeon_from_fixed_room_preserves_progress_and_zero_label3d() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	var exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var neighbor: String = str(exits.values()[0])
	assert_true(bool(_main.navigate_to_procedural_room(neighbor)["ok"]))
	if _main.combat_manager.is_active():
		_main.unified_input.combat_toggle_pressed.emit()

	assert_eq(_main.investigables_container.get_child_count(), 1)
	var chest: InvestigableObject3D = _main.investigables_container.get_child(0) as InvestigableObject3D
	# UI_UX_SPEC v2.0 Regra #1: zero Label3D flutuantes no mundo 3D (incluindo salas procedurais e baús).
	assert_eq(chest.find_children("*", "Label3D", true, false).size(), 0)
	assert_eq(_main.world_container.find_children("*", "Label3D", true, false).size(), 0)
	_main._collect_room_loot(neighbor, chest)

	_main.notebook_ui.enter_or_exit_dungeon_requested.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)

	_main.notebook_ui.enter_or_exit_dungeon_requested.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	assert_eq(int(_main.active_dungeon["room_count"]), 5)

	assert_true(bool(_main.navigate_to_procedural_room(neighbor)["ok"]))
	assert_eq(_main.investigables_container.get_child_count(), 0)


func test_navigate_to_procedural_room_rejects_teleport_from_fixed_room() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 6)["ok"]))
	var boss_room_id: String = str(_main.active_dungeon["boss_room_id"])
	_main.notebook_ui.enter_or_exit_dungeon_requested.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)

	var teleport_res: Dictionary = _main.navigate_to_procedural_room(boss_room_id)
	assert_false(bool(teleport_res["ok"]))
	assert_eq(teleport_res["error"], "NOT_IN_PROCEDURAL_DUNGEON")
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)


func test_start_combat_with_empty_enemies_fails_closed_without_locking_player() -> void:
	var empty_enemies: Array[CombatEnemy] = []
	_main._start_combat_with_enemies(empty_enemies)
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_false(_main.player.is_movement_locked())


func _clean_saves() -> void:
	if _main == null or _main.save_manager == null:
		return
	for slot_id: int in range(1, 4):
		if _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
