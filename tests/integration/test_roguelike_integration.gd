extends GutTest

## Testes de integração do Ciclo 4 sobre MainScene, SceneRouter, RoguelikeHUD e Save v3:
## - Ressalva 2: limpeza de salas proc_room_* ao trocar de seed preservando test_room e secondary_room.
## - Ressalva 3: quick-load v3 transacional (falha em UNKNOWN_SCENE_ID não muta estado vivo).
## - Ressalva 4: exclusividade mútua de modais (I / M / J / Diálogo / Combate PLAYER_TURN / VICTORY-DEFEAT).
## - Coleta de baú de loot 3D (camada 2), botões FOCUS_NONE e round-trip F5/F6 com estado procedural.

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
	# 1) Inicia masmorra com seed 101 e 6 salas.
	var gen1: Dictionary = _main.start_procedural_dungeon(101, 6)
	assert_true(bool(gen1["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	assert_true(_main.scene_router.has_scene("proc_room_5"))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))

	# 2) Troca para nova seed com apenas 4 salas: proc_room_4 e proc_room_5 devem ser removidas (Ressalva 2).
	var gen2: Dictionary = _main.start_procedural_dungeon(202, 4)
	assert_true(bool(gen2["ok"]))
	assert_true(_main.scene_router.has_scene("proc_room_3"))
	assert_false(_main.scene_router.has_scene("proc_room_4"), "Salas fantasma da seed anterior devem ser desregistradas.")
	assert_false(_main.scene_router.has_scene("proc_room_5"))
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_TEST_ROOM), "Salas fixas devem permanecer registradas.")
	assert_true(_main.scene_router.has_scene(MainScene.SCENE_SECONDARY_ROOM))

	# 3) Navega para uma sala vizinha válida via saída conectada.
	var start_exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var first_neighbor: String = str(start_exits.values()[0])
	var nav_res: Dictionary = _main.navigate_to_procedural_room(first_neighbor)
	assert_true(bool(nav_res["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), first_neighbor)


func test_modal_exclusivity_combat_inventory_and_focus_none() -> void:
	# Todos os botões do RoguelikeHUD devem usar FOCUS_NONE.
	assert_true(bool(_main.roguelike_hud.get_displayed_state()["all_buttons_focus_none"]))

	# Exclusividade mútua fora de combate: I fecha J/M, M fecha I/J, J fecha I/M.
	_main.unified_input.inventory_toggle_pressed.emit()
	assert_true(bool(_main.roguelike_hud.get_displayed_state()["inventory_visible"]))
	assert_true(_main.player.is_movement_locked())
	assert_true(_main.player.is_look_locked())

	_main.unified_input.map_toggle_pressed.emit()
	assert_false(bool(_main.roguelike_hud.get_displayed_state()["inventory_visible"]))
	assert_true(bool(_main.roguelike_hud.get_displayed_state()["map_visible"]))

	_main.unified_input.journal_toggle_pressed.emit()
	assert_false(bool(_main.roguelike_hud.get_displayed_state()["map_visible"]))
	assert_true(bool(_main.investigation_hud.get_displayed_state()["journal_visible"]))
	_main.unified_input.journal_toggle_pressed.emit()

	# Em combate (PLAYER_TURN): I é permitido (para usar itens de combate), M e J ficam bloqueados.
	_main.unified_input.combat_toggle_pressed.emit()
	_main.unified_input.map_toggle_pressed.emit()
	assert_false(bool(_main.roguelike_hud.get_displayed_state()["map_visible"]), "Mapa deve ser bloqueado durante combate.")

	_main.unified_input.inventory_toggle_pressed.emit()
	assert_true(bool(_main.roguelike_hud.get_displayed_state()["inventory_visible"]), "Inventário deve abrir em PLAYER_TURN.")
	assert_true(_main.player.is_look_locked(), "Com Inventário aberto em combate, câmera pausa para clique limpo.")

	# Ao passar o turno (Espaço), Inventário fecha automaticamente e câmera FPS volta a ficar livre.
	_main.unified_input.end_turn_pressed.emit()
	assert_false(bool(_main.roguelike_hud.get_displayed_state()["inventory_visible"]), "Passar turno deve fechar Inventário.")
	assert_false(_main.player.is_look_locked())

	# Em DEFEAT: Inventário e Mapa ficam bloqueados.
	_main.player_stats.set_hp(1)
	_main.unified_input.end_turn_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.DEFEAT)
	_main.unified_input.inventory_toggle_pressed.emit()
	assert_false(bool(_main.roguelike_hud.get_displayed_state()["inventory_visible"]), "Inventário deve ser bloqueado em DEFEAT.")


func test_transactional_v3_quick_save_and_quick_load_fail_closed() -> void:
	# Entra em masmorra seed 777, crafta molotov via inventário e salva com F5.
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	var exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var neighbor: String = str(exits.values()[0])
	_main.navigate_to_procedural_room(neighbor)
	if _main.combat_manager.is_active():
		_main.unified_input.combat_toggle_pressed.emit() # encerra eventual encontro para focar no save

	assert_true(bool(_main.inventory_manager.combine_items("alcohol_flask", "dry_cloth")["ok"]))
	_main.unified_input.quick_save_pressed.emit()

	# Volta para test_room e altera inventário.
	_main.unified_input.switch_room_pressed.emit()
	_main.inventory_manager.clear_inventory()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 0)

	# Quick-load (F6/F9) restaura a sala procedural, seed 777 e inventário.
	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), neighbor)
	assert_eq(int(_main.active_dungeon.get("seed", 0)), 777)
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 1)

	# Ressalva 3 (transacional): save v3 com scene_id inexistente na seed (proc_room_99) não pode mutar estado vivo!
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
	assert_eq(_main.scene_router.get_current_scene_id(), neighbor, "Sala atual deve permanecer intacta em falha de load.")
	assert_eq(int(_main.active_dungeon.get("seed", 0)), 777, "Seed ativa não pode ser sobrescrita se cena salva for inválida.")
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 1, "Inventário vivo não pode ser alterado em load falho.")
	assert_string_contains(str(_main.hud.get_displayed_values()["status_text"]), "UNKNOWN_SCENE_ID")


func test_quick_load_same_proc_room_id_different_seed_rebuilds_3d_room() -> void:
	# 1) Inicia masmorra seed 777 em proc_room_0 e salva via F5.
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	_main.unified_input.quick_save_pressed.emit()

	# 2) Troca para seed diferente (4201, 6 salas), permanecendo em proc_room_0.
	assert_true(bool(_main.start_procedural_dungeon(4201, 6)["ok"]))
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	var seed_4201_node: Node = _main.scene_router.get_current_scene_node()
	assert_not_null(seed_4201_node)

	# 3) Quick-load (F6) do save da seed 777 em proc_room_0 deve reconstruir o nó 3D da sala.
	_main.unified_input.quick_load_pressed.emit()
	assert_eq(int(_main.active_dungeon.get("seed", 0)), 777)
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	var reloaded_node: Node = _main.scene_router.get_current_scene_node()
	assert_not_null(reloaded_node)
	assert_ne(
		reloaded_node.get_instance_id(),
		seed_4201_node.get_instance_id(),
		"Quick-load para o mesmo proc_room_* de outra seed deve reconstruir a geometria 3D."
	)


func test_reentering_active_dungeon_from_fixed_room_preserves_progress() -> void:
	# 1) Inicia masmorra com room_count customizado (5), entra em uma sala vizinha e coleta o baú.
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	var exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var neighbor: String = str(exits.values()[0])
	assert_true(bool(_main.navigate_to_procedural_room(neighbor)["ok"]))
	if _main.combat_manager.is_active():
		_main.unified_input.combat_toggle_pressed.emit()

	assert_eq(_main.investigables_container.get_child_count(), 1, "Sala não-SAFE_HUB deve spawnar 1 baú de loot.")
	var chest: InvestigableObject3D = _main.investigables_container.get_child(0) as InvestigableObject3D
	_main._collect_room_loot(neighbor, chest)

	# 2) Sai para test_room e reentra na masmorra pelo toggle do Mapa.
	_main.roguelike_hud.enter_or_exit_dungeon_requested.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)

	_main.roguelike_hud.enter_or_exit_dungeon_requested.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")
	assert_eq(int(_main.active_dungeon["room_count"]), 5, "Reentrar não pode sobrescrever room_count da masmorra ativa.")

	# 3) Volta à sala vizinha: não deve respawnar baú nem limpar tags Visitada/Saqueada.
	assert_true(bool(_main.navigate_to_procedural_room(neighbor)["ok"]))
	assert_eq(_main.investigables_container.get_child_count(), 0, "Baú já saqueado não pode respawnar ao reentrar da sala fixa.")
	var map_lines: Array = _main.roguelike_hud.get_displayed_state()["map_lines"] as Array
	var neighbor_line: String = ""
	for line_var: Variant in map_lines:
		var line: String = str(line_var)
		if line.contains(neighbor):
			neighbor_line = line
			break
	assert_true(neighbor_line.contains("Saqueada"), "Estado Saqueada deve permanecer preservado após voltar de test_room.")


func test_lethal_combat_item_does_not_leave_stale_feedback_on_closed_inventory() -> void:
	var low_hp_enemy: CombatEnemy = CombatEnemy.create_sporling_worker("lethal_test_enemy")
	low_hp_enemy.hp = 10
	_main._start_combat_with_enemies([low_hp_enemy])
	_main.inventory_manager.add_item("molotov_improvised", 1)

	_main.unified_input.inventory_toggle_pressed.emit()
	assert_true(bool(_main.roguelike_hud.get_displayed_state()["inventory_visible"]))

	# Usa item letal no inimigo -> combate encerra em VICTORY e fecha o modal de Inventário.
	assert_true(_main.roguelike_hud.press_use_item_button("molotov_improvised"))
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.VICTORY)
	assert_eq(_main.inventory_manager.get_item_count("molotov_improvised"), 0)

	var hud_state: Dictionary = _main.roguelike_hud.get_displayed_state()
	assert_false(bool(hud_state["inventory_visible"]), "Modal de Inventário deve fechar ao entrar em VICTORY.")
	assert_eq(
		str(hud_state["inventory_feedback"]),
		"",
		"Usar item letal não deve gravar feedback obsoleto no modal de Inventário já fechado."
	)


func test_roguelike_hud_clears_map_feedback_on_switch_and_guards_closed_modals() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	var exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var exit_dir: String = str(exits.keys()[0])

	# 1) Com modais fechados, helpers de ação do Inventário e Mapa devem ser bloqueados (fail-closed).
	assert_false(_main.roguelike_hud.select_item_for_combine("alcohol_flask"), "Não deve selecionar item com Inventário fechado.")
	assert_false(_main.roguelike_hud.press_use_item_button("field_bandage"), "Não deve usar item com Inventário fechado.")
	assert_false(_main.roguelike_hud.press_combine_items_button(), "Não deve combinar itens com Inventário fechado.")
	assert_false(_main.roguelike_hud.press_exit_button(exit_dir), "Não deve navegar por saída com Mapa fechado.")
	assert_eq(_main.scene_router.get_current_scene_id(), "proc_room_0")

	# 2) Abre Mapa, grava feedback de erro e alterna direto para Inventário: feedback do Mapa deve ser limpo.
	_main.unified_input.map_toggle_pressed.emit()
	_main.roguelike_hud.set_map_feedback("Erro antigo de navegação")
	_main.unified_input.inventory_toggle_pressed.emit()
	var map_feedback_lbl: Label = _main.roguelike_hud.find_child("MapFeedbackLabel", true, false) as Label
	assert_not_null(map_feedback_lbl)
	assert_eq(map_feedback_lbl.text, "", "Alternar do Mapa para Inventário deve limpar feedback obsoleto do Mapa.")


func test_navigate_to_procedural_room_rejects_teleport_from_fixed_room() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 6)["ok"]))
	var boss_room_id: String = str(_main.active_dungeon["boss_room_id"])
	_main.roguelike_hud.enter_or_exit_dungeon_requested.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)

	var teleport_res: Dictionary = _main.navigate_to_procedural_room(boss_room_id)
	assert_false(bool(teleport_res["ok"]), "Não deve permitir teleporte de test_room direto para BOSS_LAIR.")
	assert_eq(teleport_res["error"], "NOT_IN_PROCEDURAL_DUNGEON")
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_TEST_ROOM)


func test_start_combat_with_empty_enemies_fails_closed_without_locking_player() -> void:
	var empty_enemies: Array[CombatEnemy] = []
	_main._start_combat_with_enemies(empty_enemies)
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_false(_main.player.is_movement_locked(), "Falha ao iniciar combate não pode deixar WASD travado.")


func test_procedural_loot_chest_displays_loot_label_prefix() -> void:
	assert_true(bool(_main.start_procedural_dungeon(777, 5)["ok"]))
	var exits: Dictionary = (_main.active_dungeon["rooms"]["proc_room_0"] as Dictionary)["exits"] as Dictionary
	var neighbor: String = str(exits.values()[0])
	assert_true(bool(_main.navigate_to_procedural_room(neighbor)["ok"]))

	assert_eq(_main.investigables_container.get_child_count(), 1)
	var chest: InvestigableObject3D = _main.investigables_container.get_child(0) as InvestigableObject3D
	var label_3d: Label3D = chest.find_child("InvestigableLabel3D", true, false) as Label3D
	assert_not_null(label_3d)
	assert_eq(label_3d.text, "[LOOT] Caixa de Suprimentos", "Baú de loot 3D deve usar prefixo [LOOT] e não [PISTA].")


func _clean_saves() -> void:
	if _main == null or _main.save_manager == null:
		return
	for slot_id: int in range(1, 4):
		if _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
