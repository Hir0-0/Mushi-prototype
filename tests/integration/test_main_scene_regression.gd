extends GutTest

## Testes de regressão de integração sobre MainScene (Ciclos 1 e 2).
## Garante que fluxos entre combate, troca de sala, HUD e quick-load permaneçam sincronizados.

const TEST_SAVE_DIR: String = "user://gut_regression_main_saves"

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	add_child_autofree(_main)
	_main.save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_test_saves()


func after_each() -> void:
	_clean_test_saves()
	await get_tree().process_frame


func test_quick_load_stops_active_combat_and_rejects_unknown_scene() -> void:
	# Grava um save válido na sala secundária com HP cheio.
	var valid_slot: SaveSlotData = SaveSlotData.new()
	valid_slot.scene_id = MainScene.SCENE_SECONDARY_ROOM
	valid_slot.player_position = Vector3(1.2, 0.1, -1.5)
	valid_slot.stats = PlayerStats.new().to_dict()
	assert_true(_main.save_manager.save_slot(MainScene.QUICK_SAVE_SLOT, valid_slot)["ok"])

	# Inicia combate 1v2 na sala inicial e reduz o HP do protagonista.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_true(_main.combat_manager.is_active())
	assert_eq(_main.combat_targets_container.get_child_count(), 2)
	_main.player_stats.set_hp(30)

	# Dispara quick-load (F9) durante o combate ativo.
	_main.unified_input.quick_load_pressed.emit()

	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_SECONDARY_ROOM)
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE, "Quick-load deve encerrar o combate ativo.")
	assert_eq(_main.combat_targets_container.get_child_count(), 0, "Quick-load deve remover os alvos 3D do encontro anterior.")
	assert_false(bool(_main.combat_hud.get_displayed_combat_state()["combat_visible"]), "CombatHUD deve ser ocultado após quick-load.")
	assert_eq(_main.player_stats.hp, 100)

	# Grava um save com scene_id inexistente e valida falha explícita (fail-closed).
	var invalid_scene_slot: SaveSlotData = SaveSlotData.new()
	invalid_scene_slot.scene_id = "unknown_room_id"
	invalid_scene_slot.player_position = Vector3(4.0, 0.1, 4.0)
	invalid_scene_slot.stats = {"hp": 10, "max_hp": 100, "stamina": 10, "max_stamina": 100, "sanity": 10, "max_sanity": 100, "ap": 1, "max_ap": 4}
	assert_true(_main.save_manager.save_slot(MainScene.QUICK_SAVE_SLOT, invalid_scene_slot)["ok"])

	_main.unified_input.quick_load_pressed.emit()
	assert_eq(_main.scene_router.get_current_scene_id(), MainScene.SCENE_SECONDARY_ROOM, "Cena atual deve ser preservada quando scene_id salvo for desconhecido.")
	assert_eq(_main.player_stats.hp, 100, "Stats do jogador não devem ser sobrescritos quando o load falhar por cena inválida.")
	assert_string_contains(str(_main.hud.get_displayed_values()["status_text"]), "UNKNOWN_SCENE_ID")


func _clean_test_saves() -> void:
	if _main == null or _main.save_manager == null:
		return
	for slot_id: int in range(1, 4):
		if _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
