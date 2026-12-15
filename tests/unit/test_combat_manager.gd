extends GutTest

## Testes unitários do CombatManager em tempo real estilo Sulfur (sem turnos e sem AP — Issue #10):
## - Início fail-closed, troca de slots [1]-[4], tiro .38 (2 iniciais + recarga [R]),
##   ataque inimigo contínuo via step(delta), vitória e derrota.

var _stats: PlayerStats = null
var _inv: InventoryManager = null
var _manager: CombatManager = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_inv = InventoryManager.new()
	LootTable.populate_default_catalog(_inv)
	_manager = CombatManager.new()
	_manager.set_combat_context(MentalSkills.new(), _inv, _stats)


func test_combat_start_realtime_shot_exposure_and_ammo_reload_cycle() -> void:
	var enemies: Array[CombatEnemy] = [
		CombatEnemy.create_sporling_worker("e1"),
		CombatEnemy.create_carapace_stalker("e2"),
	]
	enemies[0].world_position = Vector3(0.0, 0.0, -6.0)
	enemies[1].world_position = Vector3(2.0, 0.0, -7.0)

	var started: Dictionary = _manager.start_combat(_stats, enemies)
	assert_true(started["ok"])
	assert_eq(_manager.get_state(), CombatTypes.CombatState.ACTIVE)
	assert_eq(_manager.get_ammo(), CombatManager.DEFAULT_INITIAL_AMMO, "Canon v4: .38 inicia com 2 munições.")

	# Foto-exposição via Lanterna marca e1 (ponto fraco -> 2.5x).
	var exp_res: Dictionary = _manager.apply_lantern_exposure("e1")
	assert_true(exp_res["ok"])
	assert_true(enemies[0].exposed)

	# 1º disparo FPS (.38) em ponto fraco exposto: 22 * 2.5 = 55 de dano!
	var shot_res: Dictionary = _manager.fire_revolver({
		"hit": true,
		"enemy_id": "e1",
		"is_weak_point": true,
	})
	assert_true(shot_res["ok"])
	assert_eq(int(shot_res["data"]["final_damage"]), 55)
	assert_eq(_manager.get_ammo(), 1)
	assert_true(enemies[0].is_stunned(), "Acerto balístico nos Olhos Compostos deve atordoar em tempo real.")

	# Disparo imediato antes do cooldown falha fail-closed sem gastar munição.
	var cd_blocked: Dictionary = _manager.fire_revolver({"hit": true, "enemy_id": "e1", "is_weak_point": false})
	assert_false(cd_blocked["ok"])
	assert_eq(cd_blocked["error"], "WEAPON_ON_COOLDOWN")
	assert_eq(_manager.get_ammo(), 1)

	# Avança cooldown e consome última bala -> tambor 0 -> 3º disparo falha com AMMO_EMPTY.
	_manager.step(0.5, Vector3.ZERO)
	assert_true(bool(_manager.fire_revolver({"hit": false})["ok"]))
	assert_eq(_manager.get_ammo(), 0)
	_manager.step(0.5, Vector3.ZERO)
	var empty_res: Dictionary = _manager.fire_revolver({"hit": false})
	assert_false(empty_res["ok"])
	assert_eq(empty_res["error"], "AMMO_EMPTY")

	# Sem reserva de munição, start_reload falha com NO_RESERVE_AMMO.
	assert_eq(_manager.start_reload()["error"], "NO_RESERVE_AMMO")

	# Adiciona 4 cartuchos da Delegacia (ammo_38_cartridge) e conclui recarga manual [R] via step(delta).
	_inv.add_item("ammo_38_cartridge", 4)
	var reload_start: Dictionary = _manager.start_reload()
	assert_true(reload_start["ok"])
	assert_true(_manager.is_reloading())
	_manager.step(2.0, Vector3.ZERO)
	assert_false(_manager.is_reloading())
	assert_eq(_manager.get_ammo(), 4, "4 cartuchos da reserva devem carregar exatamente 4 munições no tambor.")
	assert_eq(_inv.get_item_count("ammo_38_cartridge"), 0)


func test_items_restore_hp_and_sanity_and_victory_ends_combat() -> void:
	_stats.set_hp(60)
	_stats.set_sanity(60)
	_inv.add_item("field_bandage", 1)
	_inv.add_item("calming_tonic", 1)

	var weak_enemy: CombatEnemy = CombatEnemy.new({
		"enemy_id": "solo",
		"display_name": "Esporo Frágil",
		"max_hp": 30,
		"attack_damage": 5,
		"sanity_damage": 5,
		"world_position": Vector3(0.0, 0.0, -5.0),
	})
	_manager.start_combat(_stats, [weak_enemy], 2)

	assert_true(bool(_inv.use_item_in_combat("field_bandage", _manager)["ok"]))
	assert_eq(_stats.hp, 85)
	assert_true(bool(_inv.use_item_in_combat("calming_tonic", _manager)["ok"]))
	assert_eq(_stats.sanity, 85)

	watch_signals(_manager)
	var finish: Dictionary = _manager.fire_revolver({
		"hit": true,
		"enemy_id": "solo",
		"is_weak_point": true,
	})
	assert_true(finish["ok"])
	assert_true(bool(finish["data"]["victory"]))
	assert_eq(_manager.get_state(), CombatTypes.CombatState.VICTORY)
	assert_signal_emitted(_manager, "combat_ended")


func test_defeat_triggers_when_realtime_enemy_attack_reduces_hp_to_zero() -> void:
	_stats.set_hp(10)
	var lethal_enemy: CombatEnemy = CombatEnemy.create_carapace_stalker("lethal")
	lethal_enemy.world_position = Vector3(0.0, 0.0, -2.0)
	_manager.start_combat(_stats, [lethal_enemy])

	watch_signals(_manager)
	var defeated: bool = false
	for _i: int in range(25):
		var res: Dictionary = _manager.step(0.1, Vector3.ZERO)
		if bool(res["data"]["defeat"]):
			defeated = true
			break
	assert_true(defeated, "Ataque contínuo do inimigo deve decretar DEFEAT ao zerar HP.")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.DEFEAT)
	assert_eq(_stats.hp, 0)
	assert_signal_emitted(_manager, "combat_ended")


func test_start_combat_rejects_dead_player_dead_enemies_and_null_entries() -> void:
	_stats.set_hp(0)
	var alive_enemy: CombatEnemy = CombatEnemy.create_sporling_worker("alive_1")
	var dead_player_res: Dictionary = _manager.start_combat(_stats, [alive_enemy])
	assert_false(dead_player_res["ok"])
	assert_eq(dead_player_res["error"], "PLAYER_ALREADY_DEFEATED")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.INACTIVE)

	_stats.set_hp(100)
	var enemies_with_null: Array[CombatEnemy] = [null]
	var null_enemy_res: Dictionary = _manager.start_combat(_stats, enemies_with_null)
	assert_false(null_enemy_res["ok"])
	assert_eq(null_enemy_res["error"], "NULL_ENEMY_ENTRY")

	var dead_enemy: CombatEnemy = CombatEnemy.new({"enemy_id": "dead_1", "max_hp": 30, "hp": 0})
	var no_alive_res: Dictionary = _manager.start_combat(_stats, [dead_enemy])
	assert_false(no_alive_res["ok"])
	assert_eq(no_alive_res["error"], "NO_ALIVE_ENEMIES")
	assert_eq(_manager.get_state(), CombatTypes.CombatState.INACTIVE)
