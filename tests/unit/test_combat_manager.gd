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

	# Slot 1: Lanterna Analógica (1 AP) aplica Foto-exposição em e1 (ponto fraco -> 2.5x).
	var flash_res: Dictionary = _manager.play_card(1, "e1")
	assert_true(flash_res["ok"])
	assert_true(bool(flash_res["data"]["exposed"]))
	assert_eq(_stats.ap, 3)

	# Slot 0: Revólver .38 (2 AP, 1 munição) em ponto fraco exposto de e1 -> 20 * 2.5 = 50 dano.
	var shot_res: Dictionary = _manager.execute_fps_shot(0, {
		"hit": true,
		"enemy_id": "e1",
		"is_weak_point": true,
	})
	assert_true(shot_res["ok"])
	assert_eq(int(shot_res["data"]["final_damage"]), 50)
	assert_eq(_stats.ap, 1)
	assert_eq(_manager.get_ammo(), 5)

	# Slot 2 (Barra de Ferro, 2 AP) com apenas 1 AP restante deve falhar explicitamente (fail-closed).
	var blocked: Dictionary = _manager.play_card(2, "e1", false, 1.5)
	assert_false(blocked["ok"])
	assert_eq(blocked["error"], "INSUFFICIENT_AP")


func test_enemy_turn_applies_1vn_damage_and_sanity_reduces_next_turn_ap() -> void:
	# Começa com Sanidade em 45; após 2 inimigos causarem 10 + 12 = 22 de dano mental -> Sanidade = 23 (< 30% Colapso).
	_stats.set_sanity(45)
	var enemies: Array[CombatEnemy] = [
		CombatEnemy.create_sporling_worker("e1"),
		CombatEnemy.create_carapace_stalker("e2"),
	]
	_manager.start_combat(_stats, enemies)

	var turn_res: Dictionary = _manager.end_player_turn()
	assert_true(turn_res["ok"])
	assert_eq((turn_res["data"]["enemy_attacks"] as Array).size(), 2, "Ambos os inimigos vivos devem atacar.")
	assert_eq(_stats.hp, 100 - 12 - 16)
	assert_eq(_stats.sanity, 45 - 10 - 12)
	assert_eq(_manager.get_turn_number(), 2)
	# Sanidade 23 (< 30% Colapso) aplica -1 AP -> AP efetivo recarregado deve ser 3.
	assert_eq(_stats.ap, 3, "Colapso (< 30% Sanidade) deve reduzir o AP recarregado no próximo turno.")


func test_items_restore_hp_and_sanity_and_victory_ends_combat() -> void:
	_stats.set_hp(60)
	_stats.set_sanity(60)
	var inv: InventoryManager = InventoryManager.new()
	LootTable.populate_default_catalog(inv)
	inv.add_item("field_bandage", 1)
	inv.add_item("calming_tonic", 1)

	var weak_enemy: CombatEnemy = CombatEnemy.new({
		"enemy_id": "solo",
		"display_name": "Esporo Frágil",
		"max_hp": 30,
		"attack_damage": 5,
		"sanity_damage": 5,
	})
	_manager.start_combat(_stats, [weak_enemy])

	# Bandagem (+25 HP, 1 AP) e Tônico Calmante (+25 Sanidade, 1 AP) executados via inventário encapsulado.
	assert_true(bool(inv.use_item_in_combat("field_bandage", _manager)["ok"]))
	assert_eq(_stats.hp, 85)
	assert_true(bool(inv.use_item_in_combat("calming_tonic", _manager)["ok"]))
	assert_eq(_stats.sanity, 85)

	# Restam 2 AP: tiro FPS (.38) em ponto fraco (20 * 2.0 = 40) abate o último inimigo -> VICTORY.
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


func test_start_combat_rejects_dead_player_dead_enemies_and_null_entries() -> void:
	# 1) Protagonista com HP <= 0 não pode iniciar turno ativo.
	_stats.set_hp(0)
	var alive_enemy: CombatEnemy = CombatEnemy.create_sporling_worker("alive_1")
	var dead_player_res: Dictionary = _manager.start_combat(_stats, [alive_enemy])
	assert_false(dead_player_res["ok"], "start_combat deve falhar quando player_stats.hp <= 0.")
	assert_eq(dead_player_res["error"], "PLAYER_ALREADY_DEFEATED")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.INACTIVE)

	# Restaura HP do protagonista para validar entradas de inimigos e cartas.
	_stats.set_hp(100)

	# 2) Lista contendo inimigo null deve falhar explicitamente sem crash.
	var enemies_with_null: Array[CombatEnemy] = [null]
	var null_enemy_res: Dictionary = _manager.start_combat(_stats, enemies_with_null)
	assert_false(null_enemy_res["ok"], "start_combat deve rejeitar entrada nula na lista de inimigos.")
	assert_eq(null_enemy_res["error"], "NULL_ENEMY_ENTRY")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.INACTIVE)

	# 3) Lista sem nenhum inimigo vivo deve falhar explicitamente (evita soft-lock).
	var dead_enemy: CombatEnemy = CombatEnemy.new({"enemy_id": "dead_1", "max_hp": 30, "hp": 0})
	var no_alive_res: Dictionary = _manager.start_combat(_stats, [dead_enemy])
	assert_false(no_alive_res["ok"], "start_combat deve rejeitar encontro sem inimigos vivos.")
	assert_eq(no_alive_res["error"], "NO_ALIVE_ENEMIES")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.INACTIVE)

	# 4) Baralho contendo carta null deve falhar explicitamente sem crash.
	var deck_with_null: Array[CombatCard] = [null]
	var null_card_res: Dictionary = _manager.start_combat(_stats, [alive_enemy], deck_with_null)
	assert_false(null_card_res["ok"], "start_combat deve rejeitar entrada nula no baralho.")
	assert_eq(null_card_res["error"], "NULL_CARD_ENTRY")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.INACTIVE)
