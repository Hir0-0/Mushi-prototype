class_name CombatManager
extends RefCounted

## Dono único do combate em tempo real estilo Sulfur (Canon v4 — Patch 2, Issue #10).
##
## Princípios REA aplicados:
## - Domínio puro (RefCounted) sem Timer/await nem dependência de SceneTree ou UI.
## - Loop contínuo determinístico step(delta, player_pos): avança recarga manual [R],
##   cooldowns, regeneração de Stamina, IA inimiga, extração segurando [E] e contagem PTSD [C] 15->0.
## - SEM turnos e SEM AP: munição (.38 tambor 6 + reserva ammo_38_cartridge), Stamina
##   (esquiva/corpo a corpo/extração) e compostos Phármakon [Q] via InventoryManager fail-closed.

signal combat_started(snapshot: Dictionary)
signal combat_updated(snapshot: Dictionary)
signal action_resolved(result: Dictionary)
signal combat_ended(victory: bool, snapshot: Dictionary)
signal weapon_slot_changed(slot: int)
signal gore_triggered(intensity: float, source_id: String)
signal ptsd_countdown_updated(active: bool, current_number: int, progress: float)
signal extraction_progress_updated(active: bool, progress: float, target_enemy_id: String)

const MAX_CYLINDER_AMMO: int = 6
const DEFAULT_INITIAL_AMMO: int = 2 # Canon v4: .38 nasce com 2 balas do Sedã (+4 reserva na Delegacia)
const AMMO_RESERVE_ITEM_ID: String = "ammo_38_cartridge"

const FIRE_COOLDOWN_SEC: float = 0.38
const MELEE_COOLDOWN_SEC: float = 0.55
const BASE_RELOAD_DURATION_SEC: float = 1.60
const RELOAD_REBOUND_MULT: float = 1.35

const MELEE_STAMINA_COST: int = 18
const MELEE_BASE_DAMAGE: int = 16
const MELEE_POSTURE_DAMAGE: int = 35
const REVOLVER_BASE_DAMAGE: int = 22
const REVOLVER_POSTURE_DAMAGE: int = 12
const CLOSE_RANGE_METERS: float = 3.5

const DODGE_STAMINA_COST: int = 22
const DODGE_IFRAMES_SEC: float = 0.28
const DODGE_COOLDOWN_SEC: float = 0.65

const STAMINA_REGEN_DELAY_SEC: float = 0.75
const STAMINA_REGEN_PER_SEC: float = 18.0

const EXTRACTION_HOLD_DURATION_SEC: float = 1.80
const EXTRACTION_STAMINA_COST: int = 15
const EXTRACTION_SKILL_DIFFICULTY: int = 10
const EXTRACTION_TREMOR_SANITY_PENALTY: int = 12

const PTSD_START_NUMBER: int = 15
const PTSD_HOLD_DURATION_SEC: float = 3.00
const PTSD_SANITY_RESTORE: int = 12
const PTSD_CALM_FOCUS_SEC: float = 10.0
const PTSD_COOLDOWN_SEC: float = 20.0

var _state: int = CombatTypes.CombatState.INACTIVE
var _player_stats: PlayerStats = null
var _skills: MentalSkills = null
var _inventory: InventoryManager = null
var _enemies: Array[CombatEnemy] = []
var _equipment_bar: Array[CombatCard] = CombatCard.create_default_equipment_bar()

var _active_slot: int = CombatTypes.WeaponSlot.REVOLVER_38
var _ammo_in_cylinder: int = DEFAULT_INITIAL_AMMO
var _equipped_pharmakon_id: String = "corrosive_chitin_serum"

var _fire_cooldown_timer: float = 0.0
var _melee_cooldown_timer: float = 0.0
var _dodge_cooldown_timer: float = 0.0
var _dodge_iframes_timer: float = 0.0

var _reloading: bool = false
var _reload_elapsed: float = 0.0
var _reload_duration: float = BASE_RELOAD_DURATION_SEC
var _reload_rebound_timer: float = 0.0

var _stamina_regen_delay_timer: float = 0.0
var _stamina_regen_accum: float = 0.0

var _extraction_active: bool = false
var _extraction_target_id: String = ""
var _extraction_elapsed: float = 0.0

var _ptsd_active: bool = false
var _ptsd_elapsed: float = 0.0
var _ptsd_current_number: int = PTSD_START_NUMBER
var _ptsd_cooldown_timer: float = 0.0
var _calm_focus_timer: float = 0.0

var _last_log: String = ""


## Injeta dependências de domínio (PlayerStats opcional para PTSD fora de combate, Skills e Inventário).
func set_combat_context(
	skills: MentalSkills = null,
	inventory: InventoryManager = null,
	player_stats: PlayerStats = null
) -> void:
	_skills = skills
	_inventory = inventory
	if player_stats != null:
		_player_stats = player_stats


## Inicia um encontro contínuo em tempo real (fail-closed contra entradas inválidas).
func start_combat(
	player_stats: PlayerStats,
	enemies: Array[CombatEnemy],
	initial_ammo: int = -1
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

	_player_stats = player_stats
	_enemies = valid_enemies
	_state = CombatTypes.CombatState.ACTIVE
	if initial_ammo >= 0:
		_ammo_in_cylinder = clampi(initial_ammo, 0, MAX_CYLINDER_AMMO)
	_fire_cooldown_timer = 0.0
	_melee_cooldown_timer = 0.0
	_dodge_cooldown_timer = 0.0
	_dodge_iframes_timer = 0.0
	_reload_rebound_timer = 0.0
	_stamina_regen_delay_timer = 0.0
	_stamina_regen_accum = 0.0
	cancel_transient_actions()
	_last_log = "Combate em tempo real iniciado (%d infectado(s))." % _enemies.size()

	var snapshot: Dictionary = get_state_snapshot()
	combat_started.emit(snapshot)
	combat_updated.emit(snapshot)
	return _ok(snapshot)


## Encerra o encontro e limpa ações transitórias sem apagar a munição restante do tambor.
func stop_combat() -> void:
	_state = CombatTypes.CombatState.INACTIVE
	_enemies.clear()
	_fire_cooldown_timer = 0.0
	_melee_cooldown_timer = 0.0
	_dodge_cooldown_timer = 0.0
	_dodge_iframes_timer = 0.0
	_reload_rebound_timer = 0.0
	_stamina_regen_delay_timer = 0.0
	_stamina_regen_accum = 0.0
	cancel_transient_actions()
	_last_log = ""
	combat_updated.emit(get_state_snapshot())


## Reseta temporizadores globais persistentes (PTSD cooldown, foco calmo, rebote) em quick-load v4.
func reset_for_save_load() -> void:
	# Causa raiz (fix): evita que cooldowns/calma PTSD de uma linha do tempo anterior vazem após F6/F9.
	_ptsd_cooldown_timer = 0.0
	_calm_focus_timer = 0.0
	_reload_rebound_timer = 0.0
	_stamina_regen_delay_timer = 0.0
	_stamina_regen_accum = 0.0
	cancel_transient_actions()
	combat_updated.emit(get_state_snapshot())


## Cancela imediatamente recarga, extração [E] e contagem PTSD [C] (Ressalva 1: pausa/load/saída).
func cancel_transient_actions() -> void:
	_reloading = false
	_reload_elapsed = 0.0
	if _extraction_active:
		_extraction_active = false
		_extraction_target_id = ""
		_extraction_elapsed = 0.0
		extraction_progress_updated.emit(false, 0.0, "")
	if _ptsd_active:
		_ptsd_active = false
		_ptsd_elapsed = 0.0
		_ptsd_current_number = PTSD_START_NUMBER
		ptsd_countdown_updated.emit(false, PTSD_START_NUMBER, 0.0)


func is_active() -> bool:
	return _state == CombatTypes.CombatState.ACTIVE


func get_state() -> int:
	return _state


func get_active_slot() -> int:
	return _active_slot


func get_ammo() -> int:
	return _ammo_in_cylinder


func set_ammo(value: int) -> void:
	_ammo_in_cylinder = clampi(value, 0, MAX_CYLINDER_AMMO)


func get_max_ammo() -> int:
	return MAX_CYLINDER_AMMO


func get_reserve_ammo() -> int:
	if _inventory == null:
		return 0
	return _inventory.get_item_count(AMMO_RESERVE_ITEM_ID)


func is_reloading() -> bool:
	return _reloading


func get_reload_progress() -> float:
	if not _reloading or _reload_duration <= 0.0:
		return 0.0
	return clampf(_reload_elapsed / _reload_duration, 0.0, 1.0)


func is_dodging() -> bool:
	return _dodge_iframes_timer > 0.0


func is_calm_focus_active() -> bool:
	return _calm_focus_timer > 0.0


func is_ptsd_active() -> bool:
	return _ptsd_active


func is_extraction_active() -> bool:
	return _extraction_active


func get_equipped_pharmakon_id() -> String:
	return _equipped_pharmakon_id


func set_equipped_pharmakon(item_id: String) -> bool:
	if item_id.is_empty():
		return false
	if _inventory != null:
		var def: ItemData = _inventory.get_item_definition(item_id)
		if def == null or not def.usable_in_combat:
			return false
	_equipped_pharmakon_id = item_id
	combat_updated.emit(get_state_snapshot())
	return true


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


func get_equipment_bar() -> Array[CombatCard]:
	return _equipment_bar.duplicate()


## Troca instantaneamente o slot equipado ([1] .38, [2] Lanterna, [3] Barra, [4] Kit).
func equip_slot(slot: int) -> Dictionary:
	if slot < CombatTypes.WeaponSlot.REVOLVER_38 or slot > CombatTypes.WeaponSlot.EXTRACTION_KIT:
		return _fail("INVALID_WEAPON_SLOT")
	if _active_slot != slot:
		# Trocar arma cancela recarga/extração em curso (sem perder cartuchos da reserva).
		if _reloading:
			_reloading = false
			_reload_elapsed = 0.0
		if _extraction_active:
			_extraction_active = false
			_extraction_target_id = ""
			_extraction_elapsed = 0.0
			extraction_progress_updated.emit(false, 0.0, "")
		_active_slot = slot
		weapon_slot_changed.emit(_active_slot)
		combat_updated.emit(get_state_snapshot())
	return _ok({"active_slot": _active_slot, "label": CombatTypes.weapon_slot_to_label(_active_slot)})


## Loop contínuo determinístico: avança cooldowns, recarga [R], regen de Stamina e IA inimiga.
func step(delta: float, player_pos: Vector3 = Vector3.ZERO) -> Dictionary:
	# Causa raiz (fix): protege contra delta NaN/INF para manter acumuladores determinísticos.
	if not is_finite(delta) or delta <= 0.0:
		return _ok({"enemy_attacks": [], "reload_completed": false, "snapshot": get_state_snapshot()})
	var dt: float = delta

	# Cooldowns globais (correm mesmo fora de combate para PTSD e calma).
	if _ptsd_cooldown_timer > 0.0:
		_ptsd_cooldown_timer = maxf(0.0, _ptsd_cooldown_timer - dt)
	if _calm_focus_timer > 0.0:
		_calm_focus_timer = maxf(0.0, _calm_focus_timer - dt)
	if _reload_rebound_timer > 0.0:
		_reload_rebound_timer = maxf(0.0, _reload_rebound_timer - dt)

	# Regeneração contínua de Stamina com acumulador fracionário (também útil fora de combate).
	_step_stamina_regen(dt)

	# Causa raiz (fix): recarga manual [R] iniciada em exploração (INACTIVE) também deve progredir em step()
	# para não congelar eternamente em 0% (ex.: recarregar munição .38 coletada na Delegacia antes do combate).
	var reload_completed: bool = false
	var was_reloading: bool = _reloading
	if _reloading and (_state == CombatTypes.CombatState.ACTIVE or _state == CombatTypes.CombatState.INACTIVE):
		_reload_elapsed += dt
		if _reload_elapsed >= _reload_duration:
			reload_completed = _finish_reload()

	if not is_active():
		var inactive_snap: Dictionary = get_state_snapshot()
		if was_reloading or reload_completed:
			combat_updated.emit(inactive_snap)
		return _ok({"enemy_attacks": [], "reload_completed": reload_completed, "snapshot": inactive_snap})

	if _fire_cooldown_timer > 0.0:
		_fire_cooldown_timer = maxf(0.0, _fire_cooldown_timer - dt)
	if _melee_cooldown_timer > 0.0:
		_melee_cooldown_timer = maxf(0.0, _melee_cooldown_timer - dt)
	if _dodge_cooldown_timer > 0.0:
		_dodge_cooldown_timer = maxf(0.0, _dodge_cooldown_timer - dt)
	if _dodge_iframes_timer > 0.0:
		_dodge_iframes_timer = maxf(0.0, _dodge_iframes_timer - dt)

	# 2) IA em tempo real de todos os infectados vivos (1vN).
	var alive_enemies: Array[CombatEnemy] = get_alive_enemies()
	var active_swarm_count: int = 0
	for enemy: CombatEnemy in alive_enemies:
		if enemy.swarm_unit and not enemy.is_stunned() and not enemy.is_disoriented():
			active_swarm_count += 1
	var swarm_bonus_active: bool = active_swarm_count >= 2

	var enemy_attacks: Array[Dictionary] = []
	for enemy: CombatEnemy in alive_enemies:
		var ai_res: Dictionary = enemy.step_ai(dt, player_pos, swarm_bonus_active)
		if bool(ai_res.get("attacked", false)):
			var dodged: bool = is_dodging()
			if dodged:
				_last_log = "Esquiva perfeita contra %s!" % enemy.display_name
				enemy_attacks.append({
					"enemy_id": enemy.enemy_id,
					"display_name": enemy.display_name,
					"dodged": true,
					"hp_damage": 0,
					"sanity_damage": 0,
				})
			else:
				var hp_dmg: int = int(ai_res["hp_damage"])
				var san_dmg: int = int(ai_res["sanity_damage"])
				_player_stats.set_hp(_player_stats.hp - hp_dmg)
				_player_stats.set_sanity(_player_stats.sanity - san_dmg)
				gore_triggered.emit(0.75, enemy.enemy_id)
				# Sofrer dano interrompe extração [E] e contagem PTSD [C] em andamento.
				if _extraction_active:
					_extraction_active = false
					_extraction_target_id = ""
					_extraction_elapsed = 0.0
					extraction_progress_updated.emit(false, 0.0, "")
				if _ptsd_active:
					_ptsd_active = false
					_ptsd_elapsed = 0.0
					_ptsd_current_number = PTSD_START_NUMBER
					ptsd_countdown_updated.emit(false, PTSD_START_NUMBER, 0.0)
				_last_log = "%s atingiu você (-%d HP, -%d Sanidade)!" % [enemy.display_name, hp_dmg, san_dmg]
				enemy_attacks.append({
					"enemy_id": enemy.enemy_id,
					"display_name": enemy.display_name,
					"dodged": false,
					"hp_damage": hp_dmg,
					"sanity_damage": san_dmg,
				})
				if _player_stats.hp <= 0:
					break

	# 3) Verifica derrota do protagonista.
	if _player_stats != null and _player_stats.hp <= 0:
		_state = CombatTypes.CombatState.DEFEAT
		cancel_transient_actions()
		_last_log = "Você foi derrotado pelos infectados."
		var defeat_snap: Dictionary = get_state_snapshot()
		combat_updated.emit(defeat_snap)
		combat_ended.emit(false, defeat_snap)
		return _ok({
			"enemy_attacks": enemy_attacks,
			"reload_completed": reload_completed,
			"defeat": true,
			"snapshot": defeat_snap,
		})

	var snap: Dictionary = get_state_snapshot()
	combat_updated.emit(snap)
	return _ok({
		"enemy_attacks": enemy_attacks,
		"reload_completed": reload_completed,
		"defeat": false,
		"snapshot": snap,
	})


## Disparo FPS do Revólver .38 em tempo real (sem AP; consome 1 bala do tambor).
func fire_revolver(aim_result: Dictionary) -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _reloading:
		return _fail("RELOAD_IN_PROGRESS")
	if _fire_cooldown_timer > 0.0:
		return _fail("WEAPON_ON_COOLDOWN")
	if _ammo_in_cylinder <= 0:
		return _fail("AMMO_EMPTY")

	_ammo_in_cylinder -= 1
	_fire_cooldown_timer = FIRE_COOLDOWN_SEC

	var hit: bool = bool(aim_result.get("hit", false))
	var target_id: String = str(aim_result.get("enemy_id", ""))
	var is_weak_point: bool = bool(aim_result.get("is_weak_point", false))

	if not hit or target_id.is_empty():
		_last_log = "Disparo .38 errou o alvo! (Tambor: %d/%d)" % [_ammo_in_cylinder, MAX_CYLINDER_AMMO]
		var miss_data: Dictionary = {
			"action_id": "revolver_38",
			"missed": true,
			"hit_weak_point": false,
			"final_damage": 0,
			"target_enemy_id": "",
			"gore_triggered": false,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(miss_data)
		combat_updated.emit(miss_data["snapshot"])
		return _ok(miss_data)

	var enemy: CombatEnemy = get_enemy_by_id(target_id)
	if enemy == null or not enemy.is_alive():
		_last_log = "Disparo .38 em alvo já abatido."
		var dead_data: Dictionary = {
			"action_id": "revolver_38",
			"missed": true,
			"hit_weak_point": false,
			"final_damage": 0,
			"target_enemy_id": target_id,
			"gore_triggered": false,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(dead_data)
		combat_updated.emit(dead_data["snapshot"])
		return _ok(dead_data)

	var sanity_mult: float = SanityRules.get_damage_multiplier(
		_player_stats.sanity, _player_stats.max_sanity, is_calm_focus_active()
	)
	var breakdown: Dictionary = enemy.apply_interaction(
		REVOLVER_BASE_DAMAGE,
		REVOLVER_POSTURE_DAMAGE,
		CombatTypes.InteractionType.BALLISTIC,
		is_weak_point,
		sanity_mult
	)
	return _finalize_enemy_hit("revolver_38", "Revólver .38", enemy, breakdown, is_weak_point)


## Inicia recarga manual [R] do tambor usando cartuchos ammo_38_cartridge do InventoryManager.
func start_reload() -> Dictionary:
	# Causa raiz (fix): impede iniciar recarga em combate já encerrado (VICTORY/DEFEAT) ou segurando outro equipamento.
	if _state == CombatTypes.CombatState.VICTORY or _state == CombatTypes.CombatState.DEFEAT:
		return _fail("COMBAT_ENDED")
	if _active_slot != CombatTypes.WeaponSlot.REVOLVER_38:
		return _fail("REVOLVER_NOT_EQUIPPED")
	if _reloading:
		return _fail("RELOAD_IN_PROGRESS")
	if _ammo_in_cylinder >= MAX_CYLINDER_AMMO:
		return _fail("CYLINDER_ALREADY_FULL")
	if get_reserve_ammo() <= 0:
		return _fail("NO_RESERVE_AMMO")

	var sanity_mult: float = 1.0
	if _player_stats != null:
		sanity_mult = SanityRules.get_reload_duration_multiplier(_player_stats.sanity, _player_stats.max_sanity)
	var rebound_mult: float = RELOAD_REBOUND_MULT if _reload_rebound_timer > 0.0 else 1.0
	_reload_duration = BASE_RELOAD_DURATION_SEC * sanity_mult * rebound_mult
	_reload_elapsed = 0.0
	_reloading = true
	_last_log = "Recarregando .38 (%.1fs)..." % _reload_duration
	var snap: Dictionary = get_state_snapshot()
	combat_updated.emit(snap)
	return _ok({"duration": _reload_duration, "snapshot": snap})


## Golpe corpo a corpo com a Barra de Ferro ([3]): valida alcance e Stamina ANTES de consumir.
func perform_melee_swing(target_enemy_id: String, target_distance: float = 0.0) -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _melee_cooldown_timer > 0.0:
		return _fail("MELEE_ON_COOLDOWN")
	if _player_stats.stamina < MELEE_STAMINA_COST:
		return _fail("INSUFFICIENT_STAMINA")

	var enemy_res: Dictionary = _resolve_target_enemy(target_enemy_id)
	if not bool(enemy_res["ok"]):
		return enemy_res
	var enemy: CombatEnemy = enemy_res["data"] as CombatEnemy

	if not is_finite(target_distance) or target_distance < 0.0 or target_distance > CLOSE_RANGE_METERS:
		return _fail("OUT_OF_RANGE")

	_spend_stamina(MELEE_STAMINA_COST)
	_melee_cooldown_timer = MELEE_COOLDOWN_SEC

	var sanity_mult: float = SanityRules.get_damage_multiplier(
		_player_stats.sanity, _player_stats.max_sanity, is_calm_focus_active()
	)
	var breakdown: Dictionary = enemy.apply_interaction(
		MELEE_BASE_DAMAGE,
		MELEE_POSTURE_DAMAGE,
		CombatTypes.InteractionType.BLUNT,
		false,
		sanity_mult
	)
	return _finalize_enemy_hit("iron_bar", "Barra de Ferro", enemy, breakdown, false)


## Esquiva lateral (strafe/dash) consumindo Stamina com i-frames curtos e cooldown.
func try_dodge(direction: Vector2 = Vector2.RIGHT) -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _dodge_cooldown_timer > 0.0:
		return _fail("DODGE_ON_COOLDOWN")
	if _player_stats.stamina < DODGE_STAMINA_COST:
		return _fail("INSUFFICIENT_STAMINA")

	var norm_dir: Vector2 = direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
	_spend_stamina(DODGE_STAMINA_COST)
	_dodge_iframes_timer = DODGE_IFRAMES_SEC
	_dodge_cooldown_timer = DODGE_COOLDOWN_SEC
	if _extraction_active:
		_extraction_active = false
		_extraction_target_id = ""
		_extraction_elapsed = 0.0
		extraction_progress_updated.emit(false, 0.0, "")
	_last_log = "Esquiva lateral (-%d Stamina)." % DODGE_STAMINA_COST
	var res: Dictionary = {
		"action_id": "dodge",
		"direction": norm_dir,
		"iframes_sec": DODGE_IFRAMES_SEC,
		"stamina_spent": DODGE_STAMINA_COST,
		"snapshot": get_state_snapshot(),
	}
	action_resolved.emit(res)
	combat_updated.emit(res["snapshot"])
	return _ok(res)


## Aplica Foto-exposição com a Lanterna Analógica acesa ([2]/[F]) sobre um infectado no facho.
func apply_lantern_exposure(target_enemy_id: String) -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	var enemy_res: Dictionary = _resolve_target_enemy(target_enemy_id)
	if not bool(enemy_res["ok"]):
		return enemy_res
	var enemy: CombatEnemy = enemy_res["data"] as CombatEnemy
	if enemy.exposed:
		return _ok({"already_exposed": true, "target_enemy_id": enemy.enemy_id})

	var breakdown: Dictionary = enemy.apply_interaction(
		0, 0, CombatTypes.InteractionType.PHOTO_EXPOSURE, false, 1.0, true
	)
	return _finalize_enemy_hit("analog_lantern", "Lanterna Analógica", enemy, breakdown, false)


## Arremesso/uso rápido [Q] do composto Phármakon equipado (delega ao InventoryManager fail-closed).
func use_equipped_pharmakon(target_enemy_id: String = "") -> Dictionary:
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _inventory == null:
		return _fail("NO_INVENTORY_CONTEXT")
	if _equipped_pharmakon_id.is_empty():
		return _fail("NO_EQUIPPED_PHARMAKON")
	return _inventory.use_item_in_combat(_equipped_pharmakon_id, self, target_enemy_id)


## Executa um composto Phármakon (via InventoryManager.use_item_in_combat) em tempo real, SEM AP.
func execute_external_card(
	card: CombatCard,
	target_enemy_id: String = "",
	hit_weak_point: bool = false,
	target_distance: float = 0.0
) -> Dictionary:
	if card == null:
		return _fail("NULL_COMBAT_CARD")
	if not is_active():
		return _fail("COMBAT_NOT_ACTIVE")
	if _player_stats.stamina < card.stamina_cost:
		return _fail("INSUFFICIENT_STAMINA")

	# 1) Compostos de suporte / estabilizadores (ex.: Tônico de Lúcido Despertar, Bandagem)
	if card.action_kind == CombatTypes.ActionKind.ITEM:
		if card.stamina_cost > 0:
			_spend_stamina(card.stamina_cost)
		if card.heal_hp > 0:
			_player_stats.set_hp(_player_stats.hp + card.heal_hp)
		if card.restore_stamina > 0:
			_player_stats.set_stamina(_player_stats.stamina + card.restore_stamina)
		if card.restore_sanity > 0:
			_player_stats.set_sanity(_player_stats.sanity + card.restore_sanity)
		_apply_pharmakon_side_effects(card)

		var rebound_tag: String = (
			" [Rebote: recarga lenta %.0fs]" % card.reload_rebound_seconds
			if card.reload_rebound_seconds > 0.0
			else ""
		)
		_last_log = "%s usado (+%d HP, +%d STM, +%d Sanidade)%s." % [
			card.display_name, card.heal_hp, card.restore_stamina, card.restore_sanity, rebound_tag
		]
		var item_data: Dictionary = {
			"action_id": card.id,
			"card_id": card.id,
			"missed": false,
			"heal_hp": card.heal_hp,
			"restore_stamina": card.restore_stamina,
			"restore_sanity": card.restore_sanity,
			"reload_rebound_seconds": card.reload_rebound_seconds,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(item_data)
		combat_updated.emit(item_data["snapshot"])
		return _ok(item_data)

	# 2) Ação em área sobre todo o enxame (ex.: Isca de Ressonância)
	if card.targets_all_enemies:
		var alive_all: Array[CombatEnemy] = get_alive_enemies()
		if alive_all.is_empty():
			return _fail("NO_ALIVE_ENEMIES")
		if card.stamina_cost > 0:
			_spend_stamina(card.stamina_cost)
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
			cancel_transient_actions()

		_last_log = "%s afetou %d infectado(s) (desorientados em tempo real)." % [
			card.display_name, affected_ids.size()
		]
		var aoe_data: Dictionary = {
			"action_id": card.id,
			"card_id": card.id,
			"missed": false,
			"affected_enemy_ids": affected_ids,
			"victory": victory,
			"log": _last_log,
			"snapshot": get_state_snapshot(),
		}
		action_resolved.emit(aoe_data)
		combat_updated.emit(aoe_data["snapshot"])
		if victory:
			combat_ended.emit(true, aoe_data["snapshot"])
		return _ok(aoe_data)

	# 3) Composto de alvo único (ex.: Soro Corrosivo de Quitina)
	var enemy_res: Dictionary = _resolve_target_enemy(target_enemy_id)
	if not bool(enemy_res["ok"]):
		return enemy_res
	var enemy: CombatEnemy = enemy_res["data"] as CombatEnemy

	if card.requires_close_range and (
		not is_finite(target_distance) or target_distance < 0.0 or target_distance > card.max_range
	):
		return _fail("OUT_OF_RANGE")

	if card.stamina_cost > 0:
		_spend_stamina(card.stamina_cost)
	_apply_pharmakon_side_effects(card)

	var sanity_mult: float = SanityRules.get_damage_multiplier(
		_player_stats.sanity, _player_stats.max_sanity, is_calm_focus_active()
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
	return _finalize_enemy_hit(card.id, card.display_name, enemy, breakdown, hit_weak_point)


## Extração Ativa em Tempo Real segurando [E] junto a um infectado atordoado com Kit de Extração.
func update_extraction_hold(
	delta: float,
	holding: bool,
	target_enemy_id: String,
	target_distance: float = 0.0,
	fixed_roll: int = -1
) -> Dictionary:
	var dt: float = maxf(0.0, delta) if is_finite(delta) else 0.0
	if not holding or not is_active():
		if _extraction_active:
			_extraction_active = false
			_extraction_target_id = ""
			_extraction_elapsed = 0.0
			extraction_progress_updated.emit(false, 0.0, "")
		return _ok({"holding": false, "progress": 0.0, "completed": false})

	var enemy_res: Dictionary = _resolve_target_enemy(target_enemy_id)
	if not bool(enemy_res["ok"]):
		_cancel_extraction_silent()
		return enemy_res
	var enemy: CombatEnemy = enemy_res["data"] as CombatEnemy

	if not is_finite(target_distance) or target_distance < 0.0 or target_distance > CLOSE_RANGE_METERS:
		_cancel_extraction_silent()
		return _fail("OUT_OF_RANGE")
	if not enemy.is_stunned():
		_cancel_extraction_silent()
		return _fail("TARGET_NOT_STUNNED")
	if enemy.specimen_extracted:
		_cancel_extraction_silent()
		return _fail("SPECIMEN_ALREADY_EXTRACTED")
	if enemy.extractable_specimen_id.is_empty():
		_cancel_extraction_silent()
		return _fail("NO_EXTRACTABLE_SPECIMEN")
	if _player_stats.stamina < EXTRACTION_STAMINA_COST:
		_cancel_extraction_silent()
		return _fail("INSUFFICIENT_STAMINA")

	if not _extraction_active or _extraction_target_id != enemy.enemy_id:
		_extraction_active = true
		_extraction_target_id = enemy.enemy_id
		_extraction_elapsed = 0.0

	_extraction_elapsed += dt
	var progress: float = clampf(_extraction_elapsed / EXTRACTION_HOLD_DURATION_SEC, 0.0, 1.0)
	extraction_progress_updated.emit(true, progress, enemy.enemy_id)

	if _extraction_elapsed < EXTRACTION_HOLD_DURATION_SEC:
		return _ok({
			"holding": true,
			"progress": progress,
			"completed": false,
			"target_enemy_id": enemy.enemy_id,
		})

	# Extração concluída: consome Stamina e executa teste de Mão Cirúrgica sob Sanidade < 50%.
	_extraction_active = false
	_extraction_target_id = ""
	_extraction_elapsed = 0.0
	extraction_progress_updated.emit(false, 0.0, "")
	_spend_stamina(EXTRACTION_STAMINA_COST)

	var san_state: int = SanityRules.get_state(_player_stats.sanity, _player_stats.max_sanity)
	var succeeded: bool = san_state == SanityRules.SanityState.LUCID or is_calm_focus_active()
	var check_detail: Dictionary = {}

	if not succeeded and _skills != null:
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
		var yield_qty: int = 2
		if _inventory != null:
			_inventory.add_item(enemy.extractable_specimen_id, yield_qty)
		_last_log = "Extração concluída em %s (+%dx %s)." % [
			enemy.display_name, yield_qty, enemy.extractable_specimen_id
		]
		var ok_data: Dictionary = {
			"action_id": "extraction_kit",
			"completed": true,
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
		combat_updated.emit(ok_data["snapshot"])
		return _ok(ok_data)

	_player_stats.set_sanity(_player_stats.sanity - EXTRACTION_TREMOR_SANITY_PENALTY)
	gore_triggered.emit(0.55, enemy.enemy_id)
	_last_log = "Tremor na extração em %s! Agulha rompeu (-%d Sanidade)." % [
		enemy.display_name, EXTRACTION_TREMOR_SANITY_PENALTY
	]
	var fail_data: Dictionary = {
		"action_id": "extraction_kit",
		"completed": true,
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
	action_resolved.emit(fail_data)
	combat_updated.emit(fail_data["snapshot"])
	return _ok(fail_data)


## Contagem Regressiva PTSD segurando [C] (15 -> 0): acalma foco/Sanidade SEM apagar deduções.
func update_ptsd_countdown(delta: float, holding: bool) -> Dictionary:
	var dt: float = maxf(0.0, delta) if is_finite(delta) else 0.0
	if not holding:
		if _ptsd_active:
			_ptsd_active = false
			_ptsd_elapsed = 0.0
			_ptsd_current_number = PTSD_START_NUMBER
			ptsd_countdown_updated.emit(false, PTSD_START_NUMBER, 0.0)
		return _ok({"active": false, "current_number": PTSD_START_NUMBER, "progress": 0.0, "completed": false})

	if _player_stats == null:
		return _fail("NULL_PLAYER_STATS")
	# Causa raiz (fix): jogador abatido ou em tela de VICTORY/DEFEAT não pode iniciar/concluir contagem PTSD.
	if (
		_player_stats.hp <= 0
		or _state == CombatTypes.CombatState.DEFEAT
		or _state == CombatTypes.CombatState.VICTORY
	):
		if _ptsd_active:
			_ptsd_active = false
			_ptsd_elapsed = 0.0
			_ptsd_current_number = PTSD_START_NUMBER
			ptsd_countdown_updated.emit(false, PTSD_START_NUMBER, 0.0)
		return _fail("PTSD_BLOCKED_IN_CURRENT_STATE")
	if _ptsd_cooldown_timer > 0.0:
		return _fail("PTSD_ON_COOLDOWN")

	if not _ptsd_active:
		_ptsd_active = true
		_ptsd_elapsed = 0.0
		_ptsd_current_number = PTSD_START_NUMBER

	_ptsd_elapsed += dt
	var progress: float = clampf(_ptsd_elapsed / PTSD_HOLD_DURATION_SEC, 0.0, 1.0)
	_ptsd_current_number = clampi(
		PTSD_START_NUMBER - int(floor(progress * float(PTSD_START_NUMBER))),
		0,
		PTSD_START_NUMBER
	)
	ptsd_countdown_updated.emit(true, _ptsd_current_number, progress)

	if _ptsd_elapsed < PTSD_HOLD_DURATION_SEC:
		return _ok({
			"active": true,
			"current_number": _ptsd_current_number,
			"progress": progress,
			"completed": false,
		})

	# Contagem 15 -> 0 concluída: recupera Sanidade e estabiliza mira sem efeito Letes.
	_ptsd_active = false
	_ptsd_elapsed = 0.0
	_ptsd_current_number = 0
	_ptsd_cooldown_timer = PTSD_COOLDOWN_SEC
	_calm_focus_timer = PTSD_CALM_FOCUS_SEC
	_player_stats.set_sanity(_player_stats.sanity + PTSD_SANITY_RESTORE)
	ptsd_countdown_updated.emit(false, 0, 1.0)
	_last_log = "Contagem 15→0 concluída (+%d Sanidade, mira estabilizada, 0 deduções apagadas)." % PTSD_SANITY_RESTORE

	var done_data: Dictionary = {
		"action_id": "ptsd_countdown",
		"active": false,
		"current_number": 0,
		"progress": 1.0,
		"completed": true,
		"sanity_restored": PTSD_SANITY_RESTORE,
		"calm_focus_seconds": PTSD_CALM_FOCUS_SEC,
		"deductions_erased": 0,
		"log": _last_log,
		"snapshot": get_state_snapshot(),
	}
	action_resolved.emit(done_data)
	combat_updated.emit(done_data["snapshot"])
	return _ok(done_data)


## Retorna fotografia completa do estado de combate tempo real Sulfur para GameHUD, CombatHUD e GUT.
func get_state_snapshot() -> Dictionary:
	var enemy_list: Array[Dictionary] = []
	for enemy: CombatEnemy in _enemies:
		enemy_list.append(enemy.to_dict())

	var eq_list: Array[Dictionary] = []
	for card: CombatCard in _equipment_bar:
		eq_list.append(card.to_dict())

	var cur_sanity: int = _player_stats.sanity if _player_stats != null else PlayerStats.DEFAULT_MAX_SANITY
	var max_san: int = _player_stats.max_sanity if _player_stats != null else PlayerStats.DEFAULT_MAX_SANITY
	var san_state: int = SanityRules.get_state(cur_sanity, max_san)

	return {
		"state": _state,
		"active": is_active(),
		"active_slot": _active_slot,
		"active_slot_label": CombatTypes.weapon_slot_to_label(_active_slot),
		"ammo": _ammo_in_cylinder,
		"max_ammo": MAX_CYLINDER_AMMO,
		"reserve_ammo": get_reserve_ammo(),
		"reloading": _reloading,
		"reload_progress": get_reload_progress(),
		"reload_rebound_active": _reload_rebound_timer > 0.0,
		"equipped_pharmakon_id": _equipped_pharmakon_id,
		"equipped_pharmakon_count": _inventory.get_item_count(_equipped_pharmakon_id) if _inventory != null else 0,
		"dodging": is_dodging(),
		"calm_focus_active": is_calm_focus_active(),
		"ptsd_active": _ptsd_active,
		"ptsd_current_number": _ptsd_current_number,
		"ptsd_progress": clampf(_ptsd_elapsed / PTSD_HOLD_DURATION_SEC, 0.0, 1.0) if _ptsd_active else 0.0,
		"ptsd_cooldown": _ptsd_cooldown_timer,
		"extraction_active": _extraction_active,
		"extraction_progress": clampf(_extraction_elapsed / EXTRACTION_HOLD_DURATION_SEC, 0.0, 1.0) if _extraction_active else 0.0,
		"extraction_target_id": _extraction_target_id,
		"sanity_state": san_state,
		"sanity_state_label": SanityRules.get_state_label(san_state),
		"has_aim_tremor": SanityRules.has_aim_tremor(cur_sanity, max_san) and not is_calm_focus_active(),
		"sanity_damage_multiplier": SanityRules.get_damage_multiplier(cur_sanity, max_san, is_calm_focus_active()),
		"player_stats": _player_stats.to_dict() if _player_stats != null else {},
		"enemies": enemy_list,
		"equipment": eq_list,
		"last_log": _last_log,
	}


func _finish_reload() -> bool:
	_reloading = false
	_reload_elapsed = 0.0
	var needed: int = MAX_CYLINDER_AMMO - _ammo_in_cylinder
	var available: int = get_reserve_ammo()
	var to_load: int = mini(needed, available)
	var loaded_count: int = 0
	if to_load > 0 and _inventory != null:
		var removed: Dictionary = _inventory.remove_item(AMMO_RESERVE_ITEM_ID, to_load)
		if bool(removed.get("ok", false)):
			_ammo_in_cylinder += to_load
			loaded_count = to_load
	# Causa raiz (fix): fail-closed se a reserva zerou/falhou durante o tempo de recarga.
	if loaded_count <= 0:
		_last_log = "Recarga .38 interrompida (sem cartuchos na reserva)."
		return false
	_last_log = "Tambor .38 recarregado (%d/%d | Reserva: %d)." % [
		_ammo_in_cylinder, MAX_CYLINDER_AMMO, get_reserve_ammo()
	]
	action_resolved.emit({
		"action_id": "reload_38",
		"reloaded": true,
		"loaded_count": loaded_count,
		"ammo": _ammo_in_cylinder,
		"reserve_ammo": get_reserve_ammo(),
		"log": _last_log,
		"snapshot": get_state_snapshot(),
	})
	return true


func _step_stamina_regen(dt: float) -> void:
	if _player_stats == null:
		return
	if _player_stats.stamina >= _player_stats.max_stamina:
		_stamina_regen_accum = 0.0
		return
	if _stamina_regen_delay_timer > 0.0:
		_stamina_regen_delay_timer = maxf(0.0, _stamina_regen_delay_timer - dt)
		return
	_stamina_regen_accum += STAMINA_REGEN_PER_SEC * dt
	if _stamina_regen_accum >= 1.0:
		var gain: int = int(floor(_stamina_regen_accum))
		_stamina_regen_accum -= float(gain)
		_player_stats.set_stamina(_player_stats.stamina + gain)


func _spend_stamina(amount: int) -> void:
	if _player_stats == null or amount <= 0:
		return
	_player_stats.set_stamina(_player_stats.stamina - amount)
	_stamina_regen_delay_timer = STAMINA_REGEN_DELAY_SEC
	_stamina_regen_accum = 0.0


func _apply_pharmakon_side_effects(card: CombatCard) -> void:
	if card.reload_rebound_seconds > 0.0:
		_reload_rebound_timer = maxf(_reload_rebound_timer, card.reload_rebound_seconds)
	if card.self_hp_delta != 0:
		_player_stats.set_hp(_player_stats.hp + card.self_hp_delta)
	if card.self_sanity_delta != 0:
		_player_stats.set_sanity(_player_stats.sanity + card.self_sanity_delta)


func _finalize_enemy_hit(
	action_id: String,
	display_name: String,
	enemy: CombatEnemy,
	breakdown: Dictionary,
	hit_weak_point: bool
) -> Dictionary:
	var tags: Array[String] = []
	if hit_weak_point:
		tags.append("PONTO EXPOSTO!")
	if bool(breakdown.get("corroded_now", false)):
		tags.append("HEXOPLACA CORROÍDA!")
	if bool(breakdown.get("exposed", false)) and action_id == "analog_lantern":
		tags.append("ALVO ILUMINADO!")
	if bool(breakdown.get("became_stunned", false)):
		tags.append("ATORDOADO!")
	var suffix: String = (" [" + " / ".join(PackedStringArray(tags)) + "]") if not tags.is_empty() else ""

	if int(breakdown["final_damage"]) > 0:
		_last_log = "%s causou %d em %s%s." % [
			display_name, int(breakdown["final_damage"]), enemy.display_name, suffix
		]
	else:
		_last_log = "%s aplicado em %s%s." % [display_name, enemy.display_name, suffix]

	if bool(breakdown.get("gore_triggered", false)):
		gore_triggered.emit(0.9 if bool(breakdown.get("killed", false)) else 0.65, enemy.enemy_id)

	var victory: bool = get_alive_enemies().is_empty()
	if victory:
		_state = CombatTypes.CombatState.VICTORY
		cancel_transient_actions()
		_last_log += " Vitória!"

	var result_data: Dictionary = {
		"action_id": action_id,
		"card_id": action_id,
		"missed": false,
		"target_enemy_id": enemy.enemy_id,
		"final_damage": int(breakdown["final_damage"]),
		"posture_damage_applied": int(breakdown["posture_damage_applied"]),
		"hit_weak_point": hit_weak_point,
		"carapace_multiplier": float(breakdown["carapace_multiplier"]),
		"carapace_state": int(breakdown["carapace_state"]),
		"corroded_now": bool(breakdown.get("corroded_now", false)),
		"exposed": bool(breakdown["exposed"]),
		"stunned": bool(breakdown["stunned"]),
		"disoriented": bool(breakdown["disoriented"]),
		"gore_triggered": bool(breakdown.get("gore_triggered", false)),
		"killed": bool(breakdown["killed"]),
		"victory": victory,
		"log": _last_log,
		"snapshot": get_state_snapshot(),
	}

	action_resolved.emit(result_data)
	combat_updated.emit(result_data["snapshot"])
	if victory:
		combat_ended.emit(true, result_data["snapshot"])
	return _ok(result_data)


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


func _cancel_extraction_silent() -> void:
	if _extraction_active:
		_extraction_active = false
		_extraction_target_id = ""
		_extraction_elapsed = 0.0
		extraction_progress_updated.emit(false, 0.0, "")


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
