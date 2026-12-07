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
	assert_eq(int(active_state["card_button_count"]), 4, "Deve renderizar os 4 botões de ações/cartas do deck stub.")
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
