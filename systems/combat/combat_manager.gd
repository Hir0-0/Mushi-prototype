class_name CombatManager
extends RefCounted

## Dono único da máquina de estados do combate 1vN em 1ª pessoa sem grid (Issue #6).
##
## Princípios REA aplicados:
## - Domínio puro sem dependência de SceneTree ou UI; comunica-se via sinais e resultados estruturados.
## - Substitui deck/elemental genéricos pela Barra de Equipamentos Analógicos + Compostos Phármakon,
##   Sistema de Carapaça & Exposição, Extração Ativa em alvo atordoado e limiares de Sanidade 50%/30%.
## - Ressalva 3: valida alcance (OUT_OF_RANGE), atordoamento (TARGET_NOT_STUNNED) e munição (AMMO_EMPTY)
##   antes de consumir AP/Stamina; aceita target_distance opcional para testes unitários puros.

signal combat_started(snapshot: Dictionary)
signal turn_changed(state: int, turn_number: int, snapshot: Dictionary)
signal action_resolved(result: Dictionary)
signal combat_ended(victory: bool, snapshot: Dictionary)

const STAMINA_RECOVERY_PER_TURN: int = 25
const MAX_CYLINDER_AMMO: int = 6
const EXTRACTION_TREMOR_SANITY_PENALTY: int = 12
const EXTRACTION_SKILL_DIFFICULTY: int = 10
const SWARM_BONUS_DAMAGE: int = 2

var _state: int = CombatTypes.CombatState.INACTIVE
var _turn_number: int = 0
var _player_stats: PlayerStats = null
var _skills: MentalSkills = null
var _inventory: InventoryManager = null
var _enemies: Array[CombatEnemy] = []
var _deck: Array[CombatCard] = []
var _ammo_in_cylinder: int = MAX_CYLINDER_AMMO
var _steady_aim_active: bool = false
var _next_turn_ap_rebound: int = 0
var _active_turn_ap_rebound: int = 0
var _last_log: String = ""


## Injeta opcionalmente MentalSkills e InventoryManager para Extração Ativa em combate.
func set_combat_context(skills: MentalSkills = null, inventory: InventoryManager = null) -> void:
	_skills = skills
	_inventory = inventory


## Inicia um encontro 1vN validando dependências obrigatórias e recarregando AP inicial.
## Preserva todas as validações fail-closed do hardening (1743651 / 30f60a6).
func start_combat(
	player_stats: PlayerStats,
	enemies: Array[CombatEnemy],
	deck: Array[CombatCard] = []
) -> Dictionary:
	if player_stats == null:
		return _fail("NULL_PLAYER_STATS")
	if player_stats.hp <= 0:
		return _fail("PLAYER_ALREADY_DEFEATED")
	if enemies.is_empty():
		return _fail("EMPTY_ENEMY_LIST")

	var valid_enemies: Array[CombatEnemy] = []
	var has_alive: bool = false
	for enemy: CombatEnemy in enemies:
		if enemy == null:
			return _fail("NULL_ENEMY_ENTRY")
		valid_enemies.append(enemy)
		if enemy.is_alive():
			has_alive = true
	if not has_alive:
		return _fail("NO_ALIVE_ENEMIES")

	var valid_deck: Array[CombatCard] = []
	if not deck.is_empty():
		for card: CombatCard in deck:
			if card == null:
				return _fail("NULL_CARD_ENTRY")
			valid_deck.append(card)
	else:
		valid_deck = CombatCard.create_default_equipment_bar()

	_player_stats = player_stats
	_enemies = valid_enemies
	_deck = valid_deck
	_turn_number = 1
	_ammo_in_cylinder = MAX_CYLINDER_AMMO
	_steady_aim_active = false
	_next_turn_ap_rebound = 0
	_active_turn_ap_rebound = 0
	_state = CombatTypes.CombatState.PLAYER_TURN

	# Recarrega AP respeitando limiar oficial de Colapso (< 30% Sanidade -> -1 AP).
	_player_stats.set_ap(get_effective_max_ap())
	_last_log = "Combate iniciado (%d infectados). Turno 1." % _enemies.size()

	var snapshot: Dictionary = get_state_snapshot()
	combat_started.emit(snapshot)
	turn_changed.emit(_state, _turn_number, snapshot)

	return _ok(snapshot)


## Encerra e limpa o estado de combate (útil ao sair do modo teste ou trocar de sala).
func stop_combat() -> void:
	_state = CombatTypes.CombatState.INACTIVE
	_turn_number = 0
	_enemies.clear()
	# Causa raiz (fix): reseta tambor .38 e rebote ativo para evitar snapshot inativo residual.
	_ammo_in_cylinder = MAX_CYLINDER_AMMO
	_steady_aim_active = false
	_next_turn_ap_rebound = 0
	_active_turn_ap_rebound = 0
	_last_log = ""


func is_active() -> bool:
	return _state == CombatTypes.CombatState.PLAYER_TURN or _state == CombatTypes.CombatState.ENEMY_TURN


func get_state() -> int:
	return _state


func get_turn_number() -> int:
	return _turn_number


func get_ammo() -> int:
	return _ammo_in_cylinder


func get_max_ammo() -> int:
	return MAX_CYLINDER_AMMO


func is_steady_aim_active() -> bool:
	return _steady_aim_active


## Calcula o AP máximo disponível aplicando a regra oficial de Sanidade (< 30% -> -1 AP)
## e eventual rebote Phármakon ativo no turno, sempre com piso seguro >= 1.
func get_effective_max_ap() -> int:
	if _player_stats == null:
		return 1
	var penalty: int = SanityRules.get_ap_penalty(_player_stats.sanity, _player_stats.max_sanity)
	# Causa raiz (fix): inclui rebote Phármakon do turno atual para sincronizar AP real e CombatHUD.
	return maxi(1, _player_stats.max_ap - penalty - _active_turn_ap_rebound)


func get_alive_enemies() -> Array[CombatEnemy]:
	var alive: Array[CombatEnemy] = []
	for enemy: CombatEnemy in _enemies:
		if enemy.is_alive():
			alive.append(enemy)
	return alive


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


## Executa um disparo FPS (Revólver .38) consumindo AP, Stamina e 1 munição do tambor.
## Mesmo se errar o tiro, os recursos do disparo são consumidos e steady_aim é gasto.
func execute_fps_shot(card_index: int, aim_result: Dictionary) -> Dictionary:
	var card: CombatCard = get_card_by_index(card_index)
	if card == null:
		return _fail("INVALID_CARD_INDEX")
	if not card.requires_aim:
		return _fail("CARD_DOES_NOT_USE_FPS_AIM")

	var validation: Dictionary = _validate_player_action(card)
	if not validation["ok"]:
		return validation

	var used_steady: bool = _steady_aim_active
	_steady_aim_active = false
	_consume_card_costs(card)
	_apply_pharmakon_side_effects(card)

	var hit: bool = bool(aim_result.get("hit", false))
	var target_id: String = str(aim_result.get("enemy_id", ""))
	var is_weak_point: bool = bool(aim_result.get("is_weak_point", false))

	if not hit or target_id.is_empty():
		_last_log = "%s errou o alvo! (-%d AP, Tambor: %d/%d)" % [
			card.display_name, card.ap_cost, _ammo_in_cylinder, MAX_CYLINDER_AMMO
		]
		var miss_data: Dictionary = {
			"card_id": card.id,
			"missed": true,
			"hit_weak_point": false,
			"final_damage": 0,
			"target_enemy_id": "",
			"steady_aim_used": used_steady,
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
			"steady_aim_used": used_steady,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(dead_hit_data)
		return _ok(dead_hit_data)

	return _resolve_interaction_against_enemy(card, enemy, is_weak_point, used_steady)


## Executa uma ação da Barra de Equipamentos (slot 0..4).
## Aceita target_distance e extraction_fixed_roll opcionais para manter testes unitários puros.
func play_card(
	card_index: int,
	target_enemy_id: String = "",
	hit_weak_point: bool = false,
	target_distance: float = 0.0,
	extraction_fixed_roll: int = -1
) -> Dictionary:
	var card: CombatCard = get_card_by_index(card_index)
	if card == null:
		return _fail("INVALID_CARD_INDEX")
	return execute_external_card(card, target_enemy_id, hit_weak_point, target_distance, extraction_fixed_roll)


## Executa uma CombatCard (da barra fixa ou de um composto Phármakon do InventoryManager),
## validando turno, AP, Stamina, munição, alcance e pré-condições de Extração (fail-closed).
func execute_external_card(
	card: CombatCard,
	target_enemy_id: String = "",
	hit_weak_point: bool = false,
	target_distance: float = 0.0,
	extraction_fixed_roll: int = -1
) -> Dictionary:
	if card == null:
		return _fail("NULL_COMBAT_CARD")

	var validation: Dictionary = _validate_player_action(card)
	if not validation["ok"]:
		return validation

	# 1) Recarregar / Firmar Fôlego (1 AP)
	if card.is_reload_steady:
		_consume_card_costs(card)
		_ammo_in_cylinder = MAX_CYLINDER_AMMO
		_steady_aim_active = true
		_last_log = "Tambor recarregado (%d/%d) e mira estabilizada para o próximo disparo." % [
			_ammo_in_cylinder, MAX_CYLINDER_AMMO
		]
		var reload_data: Dictionary = {
			"card_id": card.id,
			"missed": false,
			"reloaded": true,
			"steady_aim_active": true,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(reload_data)
		return _ok(reload_data)

	# 2) Itens de suporte / Phármakon estabilizadores (ex.: Tônico de Lúcido Despertar, Bandagem)
	if card.action_kind == CombatTypes.ActionKind.ITEM:
		_consume_card_costs(card)
		if card.heal_hp > 0:
			_player_stats.set_hp(_player_stats.hp + card.heal_hp)
		if card.restore_stamina > 0:
			_player_stats.set_stamina(_player_stats.stamina + card.restore_stamina)
		if card.restore_sanity > 0:
			_player_stats.set_sanity(_player_stats.sanity + card.restore_sanity)
		_apply_pharmakon_side_effects(card)

		var rebound_tag: String = " [Rebote: -%d AP próx. turno]" % card.next_turn_ap_rebound if card.next_turn_ap_rebound > 0 else ""
		_last_log = "%s usado (+%d HP, +%d STM, +%d Sanidade, -%d AP)%s." % [
			card.display_name,
			card.heal_hp,
			card.restore_stamina,
			card.restore_sanity,
			card.ap_cost,
			rebound_tag,
		]
		var item_data: Dictionary = {
			"card_id": card.id,
			"missed": false,
			"heal_hp": card.heal_hp,
			"restore_stamina": card.restore_stamina,
			"restore_sanity": card.restore_sanity,
			"next_turn_ap_rebound": card.next_turn_ap_rebound,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(item_data)
		return _ok(item_data)

	# 3) Ação em área sobre todo o enxame (ex.: Isca de Ressonância)
	if card.targets_all_enemies:
		var alive_all: Array[CombatEnemy] = get_alive_enemies()
		if alive_all.is_empty():
			return _fail("NO_ALIVE_ENEMIES")
		_consume_card_costs(card)
		_apply_pharmakon_side_effects(card)
		var affected_ids: Array[String] = []
		for enemy: CombatEnemy in alive_all:
			enemy.apply_interaction(
				card.base_damage,
				card.posture_damage,
				card.interaction_type,
				false,
				1.0,
				card.applies_exposure,
				card.applies_corrosion,
				card.applies_resonance
			)
			affected_ids.append(enemy.enemy_id)

		var victory: bool = get_alive_enemies().is_empty()
		if victory:
			_state = CombatTypes.CombatState.VICTORY

		_last_log = "%s afetou %d infectado(s) (coordenação de enxame quebrada)." % [
			card.display_name, affected_ids.size()
		]
		var aoe_data: Dictionary = {
			"card_id": card.id,
			"missed": false,
			"affected_enemy_ids": affected_ids,
			"victory": victory,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(aoe_data)
		if victory:
			combat_ended.emit(true, aoe_data["snapshot"])
		return _ok(aoe_data)

	# 4) Seleção e validação de alvo único ANTES de consumir recursos (Ressalva 3 fail-closed).
	var enemy_res: Dictionary = _resolve_target_enemy(target_enemy_id)
	if not bool(enemy_res["ok"]):
		return enemy_res
	var enemy: CombatEnemy = enemy_res["data"] as CombatEnemy

	# Causa raiz (fix): rejeita NaN/INF/negativo em target_distance (NaN > max_range seria false).
	if card.requires_close_range and (
		not is_finite(target_distance) or target_distance < 0.0 or target_distance > card.max_range
	):
		return _fail("OUT_OF_RANGE")

	# 5) Extração Ativa com Kit de Extração (GAMEPLAY.md §3.2 + Ressalva 3)
	if card.is_extraction:
		return _execute_active_extraction(card, enemy, extraction_fixed_roll)

	var used_steady: bool = false
	if card.requires_aim:
		used_steady = _steady_aim_active
		_steady_aim_active = false
	_consume_card_costs(card)
	_apply_pharmakon_side_effects(card)
	return _resolve_interaction_against_enemy(card, enemy, hit_weak_point, used_steady)


## Encerra o turno do jogador, executa todos os inimigos vivos não-atordoados (1vN) e inicia o próximo turno.
func end_player_turn() -> Dictionary:
	if _state != CombatTypes.CombatState.PLAYER_TURN:
		return _fail("NOT_PLAYER_TURN")

	_state = CombatTypes.CombatState.ENEMY_TURN
	turn_changed.emit(_state, _turn_number, get_state_snapshot())

	var alive_enemies: Array[CombatEnemy] = get_alive_enemies()

	# Conta unidades de enxame ativas (não atordoadas e não desorientadas por Ressonância).
	var active_swarm_count: int = 0
	for enemy: CombatEnemy in alive_enemies:
		if enemy.swarm_unit and not enemy.is_stunned() and not enemy.is_disoriented():
			active_swarm_count += 1
	var swarm_bonus_active: bool = active_swarm_count >= 2

	var enemy_attacks: Array[Dictionary] = []
	for enemy: CombatEnemy in alive_enemies:
		if enemy.is_stunned():
			enemy_attacks.append({
				"enemy_id": enemy.enemy_id,
				"display_name": enemy.display_name,
				"skipped_stunned": true,
				"hp_damage": 0,
				"sanity_damage": 0,
			})
			enemy.tick_turn_statuses()
			continue

		var dmg: int = enemy.attack_damage
		if swarm_bonus_active and enemy.swarm_unit and not enemy.is_disoriented():
			dmg += SWARM_BONUS_DAMAGE
		if enemy.is_disoriented():
			dmg = maxi(1, int(round(float(dmg) * 0.7)))

		_player_stats.set_hp(_player_stats.hp - dmg)
		_player_stats.set_sanity(_player_stats.sanity - enemy.sanity_damage)
		enemy_attacks.append({
			"enemy_id": enemy.enemy_id,
			"display_name": enemy.display_name,
			"skipped_stunned": false,
			"hp_damage": dmg,
			"sanity_damage": enemy.sanity_damage,
		})
		enemy.tick_turn_statuses()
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

	# Avança turno: aplica limiar de Colapso (< 30% -> -1 AP) + eventual rebote de Phármakon.
	_turn_number += 1
	_state = CombatTypes.CombatState.PLAYER_TURN
	var applied_rebound: int = _next_turn_ap_rebound
	_active_turn_ap_rebound = applied_rebound
	_next_turn_ap_rebound = 0
	var next_ap: int = get_effective_max_ap()

	_player_stats.set_ap(next_ap)
	_player_stats.set_stamina(_player_stats.stamina + STAMINA_RECOVERY_PER_TURN)
	var rebound_note: String = " (Rebote Phármakon: -%d AP)" % applied_rebound if applied_rebound > 0 else ""
	_last_log = "Turno %d iniciado.%s" % [_turn_number, rebound_note]

	var next_snapshot: Dictionary = get_state_snapshot()
	turn_changed.emit(_state, _turn_number, next_snapshot)
	return _ok({
		"enemy_attacks": enemy_attacks,
		"victory": false,
		"defeat": false,
		"applied_rebound": applied_rebound,
		"snapshot": next_snapshot,
	})


## Retorna uma fotografia completa do estado atual do combate para CombatHUD e testes.
func get_state_snapshot() -> Dictionary:
	var enemy_list: Array[Dictionary] = []
	for enemy: CombatEnemy in _enemies:
		enemy_list.append(enemy.to_dict())

	var deck_list: Array[Dictionary] = []
	for card: CombatCard in _deck:
		deck_list.append(card.to_dict())

	var cur_sanity: int = _player_stats.sanity if _player_stats != null else PlayerStats.DEFAULT_MAX_SANITY
	var max_san: int = _player_stats.max_sanity if _player_stats != null else PlayerStats.DEFAULT_MAX_SANITY
	var san_state: int = SanityRules.get_state(cur_sanity, max_san)

	return {
		"state": _state,
		"active": is_active(),
		"turn_number": _turn_number,
		"effective_max_ap": get_effective_max_ap(),
		"ammo": _ammo_in_cylinder,
		"max_ammo": MAX_CYLINDER_AMMO,
		"steady_aim_active": _steady_aim_active,
		"pending_ap_rebound": _next_turn_ap_rebound,
		"sanity_state": san_state,
		"sanity_state_label": SanityRules.get_state_label(san_state),
		"has_aim_tremor": SanityRules.has_aim_tremor(cur_sanity, max_san) and not _steady_aim_active,
		"player_stats": _player_stats.to_dict() if _player_stats != null else {},
		"sanity_damage_multiplier": SanityRules.get_damage_multiplier(cur_sanity, max_san, _steady_aim_active),
		"enemies": enemy_list,
		"deck": deck_list,
		"last_log": _last_log,
	}


func _execute_active_extraction(
	card: CombatCard,
	enemy: CombatEnemy,
	fixed_roll: int
) -> Dictionary:
	# Validações fail-closed ANTES de consumir AP ou Stamina (Ressalva 3).
	if not enemy.is_stunned():
		return _fail("TARGET_NOT_STUNNED")
	if enemy.specimen_extracted:
		return _fail("SPECIMEN_ALREADY_EXTRACTED")
	if enemy.extractable_specimen_id.is_empty():
		return _fail("NO_EXTRACTABLE_SPECIMEN")

	# Pré-condições satisfeitas: consome 2 AP + Stamina (mesmo em falha por tremor).
	_consume_card_costs(card)

	var san_state: int = SanityRules.get_state(_player_stats.sanity, _player_stats.max_sanity)
	var succeeded: bool = san_state == SanityRules.SanityState.LUCID
	var check_detail: Dictionary = {}

	if not succeeded and _skills != null:
		# Causa raiz (fix): propaga max_sanity para manter limiares proporcionais 50%/30% consistentes.
		check_detail = _skills.roll_active_check(
			"surgical_hand",
			EXTRACTION_SKILL_DIFFICULTY,
			_player_stats.sanity,
			fixed_roll,
			_player_stats.max_sanity
		)
		succeeded = bool(check_detail.get("passed", false))

	if succeeded:
		enemy.mark_extracted()
		var yield_qty: int = 2 # Pureza Alta rende 2 doses (GAMEPLAY.md §3.2)
		if _inventory != null:
			_inventory.add_item(enemy.extractable_specimen_id, yield_qty)
		_last_log = "Extração de Pureza Alta concluída em %s (+%dx %s)." % [
			enemy.display_name, yield_qty, enemy.extractable_specimen_id
		]
		var ok_data: Dictionary = {
			"card_id": card.id,
			"missed": false,
			"extracted": true,
			"specimen_id": enemy.extractable_specimen_id,
			"yield_quantity": yield_qty,
			"tremor_failure": false,
			"check_detail": check_detail,
			"target_enemy_id": enemy.enemy_id,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(ok_data)
		return _ok(ok_data)

	# Falha por tremor em Sanidade < 50%: agulha rompe parcialmente (-12 Sanidade).
	_player_stats.set_sanity(_player_stats.sanity - EXTRACTION_TREMOR_SANITY_PENALTY)
	_last_log = "Tremor na extração em %s! Agulha rompeu (-%d Sanidade)." % [
		enemy.display_name, EXTRACTION_TREMOR_SANITY_PENALTY
	]
	var tremor_data: Dictionary = {
		"card_id": card.id,
		"missed": false,
		"extracted": false,
		"specimen_id": "",
		"yield_quantity": 0,
		"tremor_failure": true,
		"sanity_penalty_applied": EXTRACTION_TREMOR_SANITY_PENALTY,
		"check_detail": check_detail,
		"target_enemy_id": enemy.enemy_id,
		"log": _last_log,
		"snapshot": get_state_snapshot(),
	}
	action_resolved.emit(tremor_data)
	return _ok(tremor_data)


func _resolve_target_enemy(target_enemy_id: String) -> Dictionary:
	if not target_enemy_id.is_empty():
		var enemy: CombatEnemy = get_enemy_by_id(target_enemy_id)
		if enemy == null:
			return _fail("TARGET_NOT_FOUND")
		if not enemy.is_alive():
			return _fail("TARGET_ALREADY_DEAD")
		return _ok(enemy)

	var alive: Array[CombatEnemy] = get_alive_enemies()
	if alive.is_empty():
		return _fail("NO_ALIVE_ENEMIES")
	return _ok(alive[0])


func _validate_player_action(card: CombatCard) -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _state != CombatTypes.CombatState.PLAYER_TURN:
		return _fail("NOT_PLAYER_TURN")
	if _player_stats.ap < card.ap_cost:
		return _fail("INSUFFICIENT_AP")
	if _player_stats.stamina < card.stamina_cost:
		return _fail("INSUFFICIENT_STAMINA")
	if card.ammo_cost > 0 and _ammo_in_cylinder < card.ammo_cost:
		return _fail("AMMO_EMPTY")
	return _ok({})


func _consume_card_costs(card: CombatCard) -> void:
	_player_stats.set_ap(_player_stats.ap - card.ap_cost)
	if card.stamina_cost > 0:
		_player_stats.set_stamina(_player_stats.stamina - card.stamina_cost)
	if card.ammo_cost > 0:
		_ammo_in_cylinder = maxi(0, _ammo_in_cylinder - card.ammo_cost)


func _apply_pharmakon_side_effects(card: CombatCard) -> void:
	if card.next_turn_ap_rebound > 0:
		_next_turn_ap_rebound += card.next_turn_ap_rebound
	if card.self_hp_delta != 0:
		_player_stats.set_hp(_player_stats.hp + card.self_hp_delta)
	if card.self_sanity_delta != 0:
		_player_stats.set_sanity(_player_stats.sanity + card.self_sanity_delta)


func _resolve_interaction_against_enemy(
	card: CombatCard,
	enemy: CombatEnemy,
	hit_weak_point: bool,
	used_steady_aim: bool
) -> Dictionary:
	var sanity_mult: float = SanityRules.get_damage_multiplier(
		_player_stats.sanity, _player_stats.max_sanity, used_steady_aim
	)
	var breakdown: Dictionary = enemy.apply_interaction(
		card.base_damage,
		card.posture_damage,
		card.interaction_type,
		hit_weak_point,
		sanity_mult,
		card.applies_exposure,
		card.applies_corrosion,
		card.applies_resonance
	)

	var tags: Array[String] = []
	if hit_weak_point:
		tags.append("PONTO EXPOSTO!")
	if bool(breakdown.get("corroded_now", false)):
		tags.append("CARAPAÇA CORROÍDA!")
	if bool(breakdown.get("exposed", false)) and card.applies_exposure:
		tags.append("ALVO ILUMINADO!")
	if bool(breakdown.get("became_stunned", false)):
		tags.append("ATORDOADO!")
	var suffix: String = (" [" + " / ".join(PackedStringArray(tags)) + "]") if not tags.is_empty() else ""

	if int(breakdown["final_damage"]) > 0:
		_last_log = "%s causou %d em %s%s." % [
			card.display_name, int(breakdown["final_damage"]), enemy.display_name, suffix
		]
	else:
		_last_log = "%s aplicado em %s%s." % [card.display_name, enemy.display_name, suffix]

	var victory: bool = get_alive_enemies().is_empty()
	if victory:
		_state = CombatTypes.CombatState.VICTORY
		_last_log += " Vitória!"

	var result_data: Dictionary = {
		"card_id": card.id,
		"missed": false,
		"target_enemy_id": enemy.enemy_id,
		"final_damage": int(breakdown["final_damage"]),
		"posture_damage_applied": int(breakdown["posture_damage_applied"]),
		"hit_weak_point": hit_weak_point,
		"carapace_multiplier": float(breakdown["carapace_multiplier"]),
		"element_multiplier": float(breakdown["carapace_multiplier"]),
		"carapace_state": int(breakdown["carapace_state"]),
		"exposed": bool(breakdown["exposed"]),
		"stunned": bool(breakdown["stunned"]),
		"disoriented": bool(breakdown["disoriented"]),
		"sanity_multiplier": sanity_mult,
		"steady_aim_used": used_steady_aim,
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
