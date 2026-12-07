extends GutTest

## Testes unitários da máquina de estados 1vN (CombatManager):
## - Consumo e validação fail-closed de AP/Stamina.
## - Turno de múltiplos inimigos, recuperação de AP respeitando Sanidade e vitória/derrota.

var _stats: PlayerStats = null
var _manager: CombatManager = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_manager = CombatManager.new()


func test_combat_start_ap_spending_and_fail_closed_validation() -> void:
	var enemies: Array[CombatEnemy] = [
		CombatEnemy.create_sporling_worker("e1"),
		CombatEnemy.create_carapace_stalker("e2"),
	]
	var started: Dictionary = _manager.start_combat(_stats, enemies)
	assert_true(started["ok"])
	assert_eq(_manager.get_state(), CombatTypes.CombatState.PLAYER_TURN)
	assert_eq(_stats.ap, 4)

	# Jogar carta de Fogo (slot 1: 2 AP, 15 Stamina) contra Sporling (fraco a Fogo -> 24 * 1.5 = 36 dano)
	var fire_res: Dictionary = _manager.play_card(1, "e1")
	assert_true(fire_res["ok"])
	assert_eq(int(fire_res["data"]["final_damage"]), 36)
	assert_eq(_stats.ap, 2)
	assert_eq(_stats.stamina, 85)

	# Usar tiro FPS (slot 0: 2 AP) em ponto fraco do Sporling -> 20 * 2.0 = 40 -> abate e1!
	var shot_res: Dictionary = _manager.execute_fps_shot(0, {
		"hit": true,
		"enemy_id": "e1",
		"is_weak_point": true,
	})
	assert_true(shot_res["ok"])
	assert_true(bool(shot_res["data"]["killed"]))
	assert_eq(_stats.ap, 0)
	assert_eq(_manager.get_alive_enemies().size(), 1)

	# Sem AP restante, qualquer nova ação deve falhar explicitamente (fail-closed).
	var blocked: Dictionary = _manager.play_card(2)
	assert_false(blocked["ok"])
	assert_eq(blocked["error"], "INSUFFICIENT_AP")


func test_enemy_turn_applies_1vn_damage_and_sanity_reduces_next_turn_ap() -> void:
	# Começa com Sanidade em 55; após 2 inimigos causarem 10 + 12 = 22 de dano mental -> Sanidade = 33 (< 50).
	_stats.set_sanity(55)
	var enemies: Array[CombatEnemy] = [
		CombatEnemy.create_sporling_worker("e1"),
		CombatEnemy.create_carapace_stalker("e2"),
	]
	_manager.start_combat(_stats, enemies)

	var turn_res: Dictionary = _manager.end_player_turn()
	assert_true(turn_res["ok"])
	assert_eq((turn_res["data"]["enemy_attacks"] as Array).size(), 2, "Ambos os inimigos vivos devem atacar.")
	assert_eq(_stats.hp, 100 - 12 - 16)
	assert_eq(_stats.sanity, 55 - 10 - 12)
	assert_eq(_manager.get_turn_number(), 2)
	# Sanidade 33 (< 50) aplica -1 AP -> AP efetivo recarregado deve ser 3.
	assert_eq(_stats.ap, 3, "Sanidade baixa deve reduzir o AP recarregado no próximo turno.")


func test_items_restore_hp_and_sanity_and_victory_ends_combat() -> void:
	_stats.set_hp(60)
	_stats.set_sanity(60)
	var weak_enemy: CombatEnemy = CombatEnemy.new({
		"enemy_id": "solo",
		"display_name": "Esporo Frágil",
		"max_hp": 30,
		"attack_damage": 5,
		"sanity_damage": 5,
	})
	_manager.start_combat(_stats, [weak_enemy])

	# Slot 2 = Bandagem (+25 HP, 1 AP); Slot 3 = Tônico (+25 Sanidade, 1 AP)
	assert_true(_manager.play_card(2)["ok"])
	assert_eq(_stats.hp, 85)
	assert_true(_manager.play_card(3)["ok"])
	assert_eq(_stats.sanity, 85)

	# Restam 2 AP: tiro FPS em ponto fraco (20 * 2.0 = 40) abate o último inimigo -> VICTORY.
	watch_signals(_manager)
	var finish: Dictionary = _manager.execute_fps_shot(0, {
		"hit": true,
		"enemy_id": "solo",
		"is_weak_point": true,
	})
	assert_true(finish["ok"])
	assert_true(bool(finish["data"]["victory"]))
	assert_eq(_manager.get_state(), CombatTypes.CombatState.VICTORY)
	assert_signal_emitted(_manager, "combat_ended")


func test_defeat_triggers_when_player_hp_reaches_zero() -> void:
	_stats.set_hp(10)
	var lethal_enemy: CombatEnemy = CombatEnemy.create_carapace_stalker("lethal")
	_manager.start_combat(_stats, [lethal_enemy])

	watch_signals(_manager)
	var res: Dictionary = _manager.end_player_turn()
	assert_true(res["ok"])
	assert_true(bool(res["data"]["defeat"]))
	assert_eq(_manager.get_state(), CombatTypes.CombatState.DEFEAT)
	assert_eq(_stats.hp, 0)
	assert_signal_emitted(_manager, "combat_ended")
