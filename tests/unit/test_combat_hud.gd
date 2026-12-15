extends GutTest

## Testes unitários do CombatHUD v2.0 (combate tempo real Sulfur sem AP/turnos — Issue #10).

var _hud: CombatHUD = null
var _manager: CombatManager = null
var _stats: PlayerStats = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_manager = CombatManager.new()
	_hud = CombatHUD.new()
	add_child_autofree(_hud)


func test_combat_hud_reflects_sulfur_realtime_snapshot_without_turns_or_ap() -> void:
	var initial_state: Dictionary = _hud.get_displayed_combat_state()
	assert_false(bool(initial_state["combat_visible"]))
	assert_false(bool(initial_state["has_ap_or_turn_ui"]))
	assert_true(bool(initial_state["all_buttons_focus_none"]))

	var enemies: Array[CombatEnemy] = [
		CombatEnemy.create_sporling_worker("e1"),
		CombatEnemy.create_carapace_stalker("e2"),
	]
	_manager.start_combat(_stats, enemies, 2)
	_hud.update_from_snapshot(_manager.get_state_snapshot())

	var active_state: Dictionary = _hud.get_displayed_combat_state()
	assert_true(bool(active_state["combat_visible"]))
	assert_eq((active_state["enemy_lines"] as Array).size(), 2)
	assert_string_contains(str(active_state["banner_text"]), ".38: 2/6")
	assert_false(bool(active_state["dismiss_visible"]))


func test_combat_hud_shows_victory_dismiss_and_clears_on_inactive() -> void:
	var weak_enemy: CombatEnemy = CombatEnemy.new({"enemy_id": "solo", "display_name": "Esporo", "max_hp": 20})
	_manager.start_combat(_stats, [weak_enemy], 2)
	_hud.update_from_snapshot(_manager.get_state_snapshot())

	_manager.fire_revolver({"hit": true, "enemy_id": "solo", "is_weak_point": false})
	_hud.update_from_snapshot(_manager.get_state_snapshot())
	var victory_state: Dictionary = _hud.get_displayed_combat_state()
	assert_string_contains(str(victory_state["banner_text"]), "VITÓRIA")
	assert_true(bool(victory_state["dismiss_visible"]))

	_manager.stop_combat()
	_hud.update_from_snapshot(_manager.get_state_snapshot())
	var inactive_state: Dictionary = _hud.get_displayed_combat_state()
	assert_false(bool(inactive_state["combat_visible"]))
	assert_eq(str(inactive_state["banner_text"]), "")
	assert_eq(str(inactive_state["log_text"]), "")
	assert_eq((inactive_state["enemy_lines"] as Array).size(), 0)
	await get_tree().process_frame
