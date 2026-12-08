class_name CombatManager
extends RefCounted

## Dono único da máquina de estados do combate 1vN por AP (Ciclo 2).
##
## Princípios REA aplicados:
## - Domínio puro sem dependência de nós 3D ou UI; comunica-se via sinais e resultados estruturados.
## - Fail-closed: ações inválidas retornam { "ok": false, "error": String, "data": Variant }.
## - Integra diretamente com PlayerStats (HP, Stamina, Sanidade, AP) sem quebrar o contrato do Ciclo 1.

signal combat_started(snapshot: Dictionary)
signal turn_changed(state: int, turn_number: int, snapshot: Dictionary)
signal action_resolved(result: Dictionary)
signal combat_ended(victory: bool, snapshot: Dictionary)

const STAMINA_RECOVERY_PER_TURN: int = 15

var _state: int = CombatTypes.CombatState.INACTIVE
var _turn_number: int = 0
var _player_stats: PlayerStats = null
var _enemies: Array[CombatEnemy] = []
var _deck: Array[CombatCard] = []
var _last_log: String = ""


## Inicia um encontro 1vN validando dependências obrigatórias e recarregando o AP inicial.
func start_combat(
	player_stats: PlayerStats,
	enemies: Array[CombatEnemy],
	deck: Array[CombatCard] = []
) -> Dictionary:
	if player_stats == null:
		return _fail("NULL_PLAYER_STATS")
	# Causa raiz (fix): validações fail-closed antes de mutar estado evitam soft-lock (sem inimigos vivos/jogador morto) e crashes com entradas nulas.
	if player_stats.hp <= 0:
		return _fail("PLAYER_ALREADY_DEFEATED")
	if enemies.is_empty():
		return _fail("EMPTY_ENEMY_LIST")

	var has_alive_enemy: bool = false
	for enemy: CombatEnemy in enemies:
		if enemy == null:
			return _fail("NULL_ENEMY_ENTRY")
		if enemy.is_alive():
			has_alive_enemy = true
	if not has_alive_enemy:
		return _fail("NO_ALIVE_ENEMIES")

	for card: CombatCard in deck:
		if card == null:
			return _fail("NULL_CARD_ENTRY")

	_player_stats = player_stats
	_enemies = enemies.duplicate()
	_deck = deck.duplicate() if not deck.is_empty() else CombatCard.create_default_deck()
	_turn_number = 1
	_state = CombatTypes.CombatState.PLAYER_TURN

	# Recarrega AP respeitando penalidade de Sanidade atual.
	_player_stats.set_ap(get_effective_max_ap())
	_last_log = "Combate iniciado (%d inimigos). Turno 1." % _enemies.size()

	var snapshot: Dictionary = get_state_snapshot()
	combat_started.emit(snapshot)
	turn_changed.emit(_state, _turn_number, snapshot)

	return _ok(snapshot)


## Encerra e limpa o estado de combate (útil ao sair do modo teste ou trocar de sala).
func stop_combat() -> void:
	_state = CombatTypes.CombatState.INACTIVE
	_turn_number = 0
	_enemies.clear()
	_last_log = ""


## Indica se há um combate em andamento (turno do jogador ou dos inimigos).
func is_active() -> bool:
	return _state == CombatTypes.CombatState.PLAYER_TURN or _state == CombatTypes.CombatState.ENEMY_TURN


func get_state() -> int:
	return _state


func get_turn_number() -> int:
	return _turn_number


## Calcula o AP máximo disponível neste turno aplicando a penalidade de Sanidade (mínimo 1 AP).
func get_effective_max_ap() -> int:
	if _player_stats == null:
		return 1
	var penalty: int = CombatTypes.get_sanity_ap_penalty(_player_stats.sanity)
	return maxi(1, _player_stats.max_ap - penalty)


## Retorna apenas os inimigos que ainda estão vivos no encontro.
func get_alive_enemies() -> Array[CombatEnemy]:
	var alive: Array[CombatEnemy] = []
	for enemy: CombatEnemy in _enemies:
		if enemy.is_alive():
			alive.append(enemy)
	return alive


## Localiza um inimigo específico pelo seu identificador único.
func get_enemy_by_id(enemy_id: String) -> CombatEnemy:
	for enemy: CombatEnemy in _enemies:
		if enemy.enemy_id == enemy_id:
			return enemy
	return null


func get_deck() -> Array[CombatCard]:
	return _deck.duplicate()


func get_card_by_index(slot_index: int) -> CombatCard:
	if slot_index < 0 or slot_index >= _deck.size():
		return null
	return _deck[slot_index]


## Executa uma ação de tiro em primeira pessoa usando o resultado do raycast FPS.
## Mesmo que o disparo erre (aim_result["hit"] == false), o AP e a Stamina são consumidos.
func execute_fps_shot(card_index: int, aim_result: Dictionary) -> Dictionary:
	var card: CombatCard = get_card_by_index(card_index)
	if card == null:
		return _fail("INVALID_CARD_INDEX")
	if not card.requires_aim:
		return _fail("CARD_DOES_NOT_USE_FPS_AIM")

	var validation: Dictionary = _validate_player_action(card)
	if not validation["ok"]:
		return validation

	# Consome custos antes de resolver o impacto.
	_consume_card_costs(card)

	var hit: bool = bool(aim_result.get("hit", false))
	var target_id: String = str(aim_result.get("enemy_id", ""))
	var is_weak_point: bool = bool(aim_result.get("is_weak_point", false))

	if not hit or target_id.is_empty():
		_last_log = "%s errou o alvo! (-%d AP)" % [card.display_name, card.ap_cost]
		var miss_data: Dictionary = {
			"card_id": card.id,
			"missed": true,
			"hit_weak_point": false,
			"final_damage": 0,
			"target_enemy_id": "",
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(miss_data)
		return _ok(miss_data)

	var enemy: CombatEnemy = get_enemy_by_id(target_id)
	if enemy == null or not enemy.is_alive():
		_last_log = "%s atingiu um alvo já abatido! (-%d AP)" % [card.display_name, card.ap_cost]
		var dead_hit_data: Dictionary = {
			"card_id": card.id,
			"missed": true,
			"hit_weak_point": false,
			"final_damage": 0,
			"target_enemy_id": target_id,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(dead_hit_data)
		return _ok(dead_hit_data)

	return _resolve_damage_against_enemy(card, enemy, is_weak_point)


## Executa uma carta/item não-FPS (ou redireciona para FPS caso target_enemy_id seja passado).
func play_card(
	card_index: int,
	target_enemy_id: String = "",
	hit_weak_point: bool = false
) -> Dictionary:
	var card: CombatCard = get_card_by_index(card_index)
	if card == null:
		return _fail("INVALID_CARD_INDEX")
	return execute_external_card(card, target_enemy_id, hit_weak_point)


## Executa uma CombatCard externa (ex.: item do InventoryManager) respeitando integralmente
## as validações de turno/AP/Stamina, cálculo de dano/cura, detecção de VICTORY e sinais do combate.
func execute_external_card(
	card: CombatCard,
	target_enemy_id: String = "",
	hit_weak_point: bool = false
) -> Dictionary:
	if card == null:
		return _fail("NULL_COMBAT_CARD")

	var validation: Dictionary = _validate_player_action(card)
	if not validation["ok"]:
		return validation

	# Itens de suporte (cura HP / restaura Stamina / restaura Sanidade) não exigem alvo inimigo.
	if card.action_kind == CombatTypes.ActionKind.ITEM:
		_consume_card_costs(card)
		if card.heal_hp > 0:
			_player_stats.set_hp(_player_stats.hp + card.heal_hp)
		if card.restore_stamina > 0:
			_player_stats.set_stamina(_player_stats.stamina + card.restore_stamina)
		if card.restore_sanity > 0:
			_player_stats.set_sanity(_player_stats.sanity + card.restore_sanity)

		_last_log = "%s usado (+%d HP, +%d STM, +%d Sanidade, -%d AP)." % [
			card.display_name,
			card.heal_hp,
			card.restore_stamina,
			card.restore_sanity,
			card.ap_cost,
		]
		var item_data: Dictionary = {
			"card_id": card.id,
			"missed": false,
			"heal_hp": card.heal_hp,
			"restore_stamina": card.restore_stamina,
			"restore_sanity": card.restore_sanity,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(item_data)
		return _ok(item_data)

	# Ações ofensivas: usa target_enemy_id ou seleciona o primeiro inimigo vivo como padrão.
	var enemy: CombatEnemy = null
	if not target_enemy_id.is_empty():
		enemy = get_enemy_by_id(target_enemy_id)
		if enemy == null:
			return _fail("TARGET_NOT_FOUND")
		if not enemy.is_alive():
			return _fail("TARGET_ALREADY_DEAD")
	else:
		var alive: Array[CombatEnemy] = get_alive_enemies()
		if alive.is_empty():
			return _fail("NO_ALIVE_ENEMIES")
		enemy = alive[0]

	_consume_card_costs(card)
	return _resolve_damage_against_enemy(card, enemy, hit_weak_point)


## Encerra o turno do jogador, executa todos os inimigos vivos (1vN) e inicia o próximo turno.
func end_player_turn() -> Dictionary:
	if _state != CombatTypes.CombatState.PLAYER_TURN:
		return _fail("NOT_PLAYER_TURN")

	_state = CombatTypes.CombatState.ENEMY_TURN
	turn_changed.emit(_state, _turn_number, get_state_snapshot())

	var enemy_attacks: Array[Dictionary] = []
	for enemy: CombatEnemy in get_alive_enemies():
		_player_stats.set_hp(_player_stats.hp - enemy.attack_damage)
		_player_stats.set_sanity(_player_stats.sanity - enemy.sanity_damage)
		enemy_attacks.append({
			"enemy_id": enemy.enemy_id,
			"display_name": enemy.display_name,
			"hp_damage": enemy.attack_damage,
			"sanity_damage": enemy.sanity_damage,
		})
		if _player_stats.hp <= 0:
			break

	# Verifica derrota do protagonista.
	if _player_stats.hp <= 0:
		_state = CombatTypes.CombatState.DEFEAT
		_last_log = "Você foi derrotado pelos infectados."
		var defeat_snapshot: Dictionary = get_state_snapshot()
		combat_ended.emit(false, defeat_snapshot)
		return _ok({
			"enemy_attacks": enemy_attacks,
			"victory": false,
			"defeat": true,
			"snapshot": defeat_snapshot,
		})

	# Avança para o próximo turno do jogador, recarregando AP efetivo e parte da Stamina.
	_turn_number += 1
	_state = CombatTypes.CombatState.PLAYER_TURN
	_player_stats.set_ap(get_effective_max_ap())
	_player_stats.set_stamina(_player_stats.stamina + STAMINA_RECOVERY_PER_TURN)
	_last_log = "Turno %d iniciado. %d ataque(s) inimigo(s) sofrido(s)." % [
		_turn_number,
		enemy_attacks.size(),
	]

	var next_snapshot: Dictionary = get_state_snapshot()
	turn_changed.emit(_state, _turn_number, next_snapshot)
	return _ok({
		"enemy_attacks": enemy_attacks,
		"victory": false,
		"defeat": false,
		"snapshot": next_snapshot,
	})


## Retorna uma fotografia completa e imutável do estado atual do combate para UI/testes.
func get_state_snapshot() -> Dictionary:
	var enemy_list: Array[Dictionary] = []
	for enemy: CombatEnemy in _enemies:
		enemy_list.append(enemy.to_dict())

	var deck_list: Array[Dictionary] = []
	for card: CombatCard in _deck:
		deck_list.append(card.to_dict())

	return {
		"state": _state,
		"active": is_active(),
		"turn_number": _turn_number,
		"effective_max_ap": get_effective_max_ap(),
		"player_stats": _player_stats.to_dict() if _player_stats != null else {},
		"sanity_damage_multiplier": CombatTypes.get_sanity_damage_multiplier(
			_player_stats.sanity if _player_stats != null else PlayerStats.DEFAULT_MAX_SANITY
		),
		"enemies": enemy_list,
		"deck": deck_list,
		"last_log": _last_log,
	}


func _validate_player_action(card: CombatCard) -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _state != CombatTypes.CombatState.PLAYER_TURN:
		return _fail("NOT_PLAYER_TURN")
	if _player_stats.ap < card.ap_cost:
		return _fail("INSUFFICIENT_AP")
	if _player_stats.stamina < card.stamina_cost:
		return _fail("INSUFFICIENT_STAMINA")
	return _ok({})


func _consume_card_costs(card: CombatCard) -> void:
	_player_stats.set_ap(_player_stats.ap - card.ap_cost)
	if card.stamina_cost > 0:
		_player_stats.set_stamina(_player_stats.stamina - card.stamina_cost)


func _resolve_damage_against_enemy(
	card: CombatCard,
	enemy: CombatEnemy,
	hit_weak_point: bool
) -> Dictionary:
	var sanity_mult: float = CombatTypes.get_sanity_damage_multiplier(_player_stats.sanity)
	var breakdown: Dictionary = enemy.apply_damage(
		card.base_damage,
		card.element,
		hit_weak_point,
		sanity_mult
	)

	var wp_tag: String = " [PONTO FRACO!]" if hit_weak_point else ""
	_last_log = "%s causou %d em %s%s." % [
		card.display_name,
		int(breakdown["final_damage"]),
		enemy.display_name,
		wp_tag,
	]

	var victory: bool = get_alive_enemies().is_empty()
	if victory:
		_state = CombatTypes.CombatState.VICTORY
		_last_log += " Vitória!"

	var result_data: Dictionary = {
		"card_id": card.id,
		"missed": false,
		"target_enemy_id": enemy.enemy_id,
		"final_damage": int(breakdown["final_damage"]),
		"hit_weak_point": hit_weak_point,
		"element_multiplier": float(breakdown["element_multiplier"]),
		"sanity_multiplier": sanity_mult,
		"killed": bool(breakdown["killed"]),
		"victory": victory,
		"log": _last_log,
		"snapshot": get_state_snapshot(),
	}

	action_resolved.emit(result_data)
	if victory:
		combat_ended.emit(true, result_data["snapshot"])

	return _ok(result_data)


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
