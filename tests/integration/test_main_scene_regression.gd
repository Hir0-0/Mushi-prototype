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


func test_non_fps_card_falls_back_to_alive_enemy_after_fps_kill() -> void:
	_main.unified_input.combat_toggle_pressed.emit()
	await get_tree().physics_frame
	await get_tree().physics_frame

	var sporling: CombatEnemy = _main.combat_manager.get_enemy_by_id("sporling_1")
	var stalker: CombatEnemy = _main.combat_manager.get_enemy_by_id("stalker_1")
	assert_not_null(sporling)
	assert_not_null(stalker)

	# Posiciona a mira da câmera diretamente sobre sporling_1 e deixa-o com 20 HP para ser abatido por 1 tiro FPS.
	sporling.hp = 20
	var sporling_target: EnemyTarget3D = _main.combat_targets_container.find_child("EnemyTarget_sporling_1", true, false) as EnemyTarget3D
	assert_not_null(sporling_target)
	_main.player.get_camera().look_at(sporling_target.get_body_world_center(), Vector3.UP)

	# Disparo FPS [1] abate sporling_1 e deixa _last_aim_result apontando para ele.
	_main.unified_input.combat_card_pressed.emit(0)
	assert_false(sporling.is_alive(), "Tiro FPS deveria ter abatido sporling_1.")
	assert_eq(_main.player_stats.ap, 2)

	# Equipamento não-FPS [2] (Lanterna Analógica, 1 AP) não deve falhar com TARGET_ALREADY_DEAD; deve cair para stalker_1 vivo.
	_main.unified_input.combat_card_pressed.emit(1)
	assert_eq(_main.player_stats.ap, 1, "Lanterna Analógica (1 AP) deve ter sido executada sobre o inimigo vivo restante.")
	assert_true(stalker.exposed, "Lanterna Analógica deve expor o inimigo vivo restante (stalker_1).")


func test_combat_toggle_restarts_encounter_from_defeat_with_restored_hp() -> void:
	_main.unified_input.combat_toggle_pressed.emit()
	_main.player_stats.set_hp(1)
	_main.unified_input.end_turn_pressed.emit()

	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.DEFEAT)
	assert_eq(_main.player_stats.hp, 0)

	# Conforme instrução da UI ("DERROTA! (Pressione C para reiniciar)"), C em DEFEAT deve reiniciar o encontro com HP restaurado.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.PLAYER_TURN, "Pressionar C em DEFEAT deve reiniciar o combate.")
	assert_eq(_main.player_stats.hp, PlayerStats.DEFAULT_MAX_HP, "Reinicio a partir de DEFEAT deve restaurar o HP do protagonista.")
	assert_eq(_main.combat_targets_container.get_child_count(), 2)


func test_combat_end_keeps_movement_locked_and_blocks_investigation_until_exit() -> void:
	_main.unified_input.combat_toggle_pressed.emit()
	_main.player_stats.set_hp(1)
	_main.unified_input.end_turn_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.DEFEAT)

	# Em DEFEAT (tela final do CombatHUD ainda aberta), WASD deve continuar travado e modais/investigação bloqueados.
	assert_true(_main.player.is_movement_locked(), "Em DEFEAT com CombatHUD aberto, WASD deve permanecer travado.")
	_main.unified_input.journal_toggle_pressed.emit()
	assert_false(
		bool(_main.investigation_hud.get_displayed_state()["journal_visible"]),
		"Diário não deve abrir por cima da tela de DEFEAT do CombatHUD."
	)

	# Ao vencer (VICTORY), também mantém travas até o jogador encerrar a tela de vitória com C.
	_main.unified_input.combat_toggle_pressed.emit() # reinicia a partir de DEFEAT
	var e1: CombatEnemy = _main.combat_manager.get_enemy_by_id("sporling_1")
	var e2: CombatEnemy = _main.combat_manager.get_enemy_by_id("stalker_1")
	e1.hp = 1
	e2.hp = 1
	_main.combat_manager.play_card(0, "sporling_1")
	_main.combat_manager.play_card(0, "stalker_1")
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.VICTORY)
	assert_true(_main.player.is_movement_locked(), "Em VICTORY com CombatHUD aberto, WASD deve permanecer travado até sair.")
	_main.unified_input.journal_toggle_pressed.emit()
	assert_false(
		bool(_main.investigation_hud.get_displayed_state()["journal_visible"]),
		"Diário não deve abrir por cima da tela de VICTORY do CombatHUD."
	)

	# Ao encerrar explicitamente o combate (C), devolve exploração livre.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_false(_main.player.is_movement_locked(), "Ao sair do combate (INACTIVE), WASD deve destravar.")


func test_cursor_capture_is_blocked_while_investigation_modal_is_open() -> void:
	# Fora de modais, captura de cursor é permitida.
	assert_true(_main._can_capture_cursor(), "Fora de modais de investigação, o cursor pode ser capturado.")

	# Com o Diário aberto, ESC não pode recapturar o cursor.
	_main.unified_input.journal_toggle_pressed.emit()
	assert_true(_main.investigation_hud.is_modal_open())
	assert_false(_main._can_capture_cursor(), "Com Diário aberto, captura de cursor deve ser bloqueada.")
	_main.unified_input.journal_toggle_pressed.emit()

	# Com Diálogo aberto, ESC também não pode recapturar o cursor.
	_main.dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
	assert_true(_main.investigation_hud.is_modal_open())
	assert_false(_main._can_capture_cursor(), "Com Diálogo aberto, captura de cursor deve ser bloqueada.")


func _clean_test_saves() -> void:
	if _main == null or _main.save_manager == null:
		return
	for slot_id: int in range(1, 4):
		if _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
