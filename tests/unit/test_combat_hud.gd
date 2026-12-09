extends GutTest

## Testes unitários da interface de combate (CombatHUD):
## - Visibilidade controlada pelo estado do CombatManager.
## - Lista de inimigos 1vN, indicador de ponto fraco e emissão de sinais pelos botões (PC/touch).

var _hud: CombatHUD = null
var _manager: CombatManager = null
var _stats: PlayerStats = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_manager = CombatManager.new()
	_hud = CombatHUD.new()
	add_child_autofree(_hud)


func test_combat_hud_reflects_1vn_snapshot_and_weak_point_aim() -> void:
	var initial_state: Dictionary = _hud.get_displayed_combat_state()
	assert_false(bool(initial_state["combat_visible"]), "CombatHUD deve iniciar oculto fora de combate.")

	var enemies: Array[CombatEnemy] = [
		CombatEnemy.create_sporling_worker("e1"),
		CombatEnemy.create_carapace_stalker("e2"),
	]
	_manager.start_combat(_stats, enemies)
	_hud.update_from_snapshot(_manager.get_state_snapshot())

	var active_state: Dictionary = _hud.get_displayed_combat_state()
	assert_true(bool(active_state["combat_visible"]))
	assert_eq((active_state["enemy_lines"] as Array).size(), 2, "Deve listar ambos os inimigos do encontro 1v2.")
	assert_eq(int(active_state["card_button_count"]), 5, "Deve renderizar os 5 botões da Barra de Equipamentos Analógicos.")
	assert_false(bool(active_state["end_turn_disabled"]))

	_hud.update_aim_indicator({"hit": true, "enemy_id": "e1", "is_weak_point": true})
	var aim_state: Dictionary = _hud.get_displayed_combat_state()
	assert_string_contains(str(aim_state["aim_text"]), "PONTO FRACO")


func test_combat_hud_buttons_emit_signals_for_card_and_end_turn() -> void:
	var enemies: Array[CombatEnemy] = [CombatEnemy.create_sporling_worker("e1")]
	_manager.start_combat(_stats, enemies)
	_hud.update_from_snapshot(_manager.get_state_snapshot())

	watch_signals(_hud)
	assert_true(_hud.press_card_button(1))
	assert_signal_emitted_with_parameters(_hud, "card_button_pressed", [1])

	assert_true(_hud.press_end_turn_button())
	assert_signal_emitted(_hud, "end_turn_button_pressed")


func test_combat_hud_buttons_disable_keyboard_focus_to_preserve_shortcuts() -> void:
	var enemies: Array[CombatEnemy] = [CombatEnemy.create_sporling_worker("e1")]
	_manager.start_combat(_stats, enemies)
	_hud.update_from_snapshot(_manager.get_state_snapshot())

	var toggle_btn: Button = _hud.find_child("ToggleCombatButton", true, false) as Button
	var end_btn: Button = _hud.find_child("EndTurnButton", true, false) as Button
	assert_not_null(toggle_btn)
	assert_not_null(end_btn)
	assert_eq(toggle_btn.focus_mode, Control.FOCUS_NONE, "ToggleCombatButton não pode capturar foco e sequestrar Espaço/Tab.")
	assert_eq(end_btn.focus_mode, Control.FOCUS_NONE, "EndTurnButton não pode capturar foco e sequestrar Espaço/Tab.")

	for idx: int in range(5):
		var card_btn: Button = _hud.find_child("CardButton_%d" % idx, true, false) as Button
		assert_not_null(card_btn)
		assert_eq(card_btn.focus_mode, Control.FOCUS_NONE, "Botões de equipamento não podem capturar foco de teclado.")


func test_combat_hud_clears_aim_indicator_on_end_and_buttons_on_inactive() -> void:
	var weak_enemy: CombatEnemy = CombatEnemy.new({"enemy_id": "solo", "display_name": "Esporo", "max_hp": 20})
	_manager.start_combat(_stats, [weak_enemy])
	_hud.update_from_snapshot(_manager.get_state_snapshot())
	_hud.update_aim_indicator({"hit": true, "enemy_id": "solo", "is_weak_point": true})
	assert_string_contains(str(_hud.get_displayed_combat_state()["aim_text"]), "PONTO FRACO")

	# Ao vencer (VICTORY), o indicador de mira não pode permanecer congelado no alvo abatido.
	_manager.execute_fps_shot(0, {"hit": true, "enemy_id": "solo", "is_weak_point": false})
	_hud.update_from_snapshot(_manager.get_state_snapshot())
	var victory_state: Dictionary = _hud.get_displayed_combat_state()
	assert_eq(str(victory_state["aim_text"]), "[SEM ALVO]", "Indicador de mira deve ser limpo ao entrar em VICTORY.")

	# Ao voltar para INACTIVE, botões e listas devem ser limpos/desabilitados.
	_manager.stop_combat()
	_hud.update_from_snapshot(_manager.get_state_snapshot())
	var inactive_state: Dictionary = _hud.get_displayed_combat_state()
	assert_false(bool(inactive_state["combat_visible"]))
	assert_eq(str(inactive_state["turn_text"]), "", "turn_text deve ser limpo quando o combate fica INACTIVE.")
	assert_eq(str(inactive_state["log_text"]), "", "log_text deve ser limpo quando o combate fica INACTIVE.")
	assert_eq(str(inactive_state["aim_text"]), "[SEM ALVO]")
	assert_eq(int(inactive_state["card_button_count"]), 0, "Botões de carta devem ser limpos quando o combate fica INACTIVE.")
	assert_true(bool(inactive_state["end_turn_disabled"]), "Botão Passar Turno deve ficar desabilitado quando INACTIVE.")
	assert_false(_hud.press_card_button(0), "Não deve ser possível acionar carta com o combate inativo.")
	assert_false(_hud.press_end_turn_button(), "Não deve ser possível passar turno com o combate inativo.")
	await get_tree().process_frame
