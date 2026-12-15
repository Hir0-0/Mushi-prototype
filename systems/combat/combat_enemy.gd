class_name CombatEnemy
extends RefCounted

## Modelo de domínio de um hospedeiro/infectado em combate tempo real estilo Sulfur (Issue #10).
##
## Substitui contadores em turnos por temporizadores contínuos em segundos e máquina de IA
## determinística step_ai(delta, player_pos, swarm_bonus_active):
## - stop_distance (~1.65m) < attack_range (~2.25m): evita que o billboard atravesse a câmera do jogador.
## - WINDUP telegrafado antes do bote, cancelável por stagger/stun (Barra de Ferro ou tiro nos Olhos Compostos).
## - Carapaça & Exposição preservados (LIGHT, ARMORED_CLOSED, CORRODED) + flag gore_triggered (#6B1D24).

const DEFAULT_MOVE_SPEED: float = 2.6
const DEFAULT_STOP_DISTANCE: float = 1.65
const DEFAULT_ATTACK_RANGE: float = 2.25
const DEFAULT_WINDUP_DURATION: float = 0.65
const DEFAULT_ATTACK_COOLDOWN: float = 1.45
const STUN_DURATION_EYES_SEC: float = 2.5
const STUN_DURATION_POSTURE_SEC: float = 3.5
const DISORIENTED_DURATION_SEC: float = 6.0
const SWARM_BONUS_DAMAGE: int = 2

var enemy_id: String = ""
var display_name: String = ""
var max_hp: int = 60
var hp: int = 60
var max_posture: int = 30
var posture: int = 30
var attack_damage: int = 12
var sanity_damage: int = 10
var weak_point_multiplier: float = CombatTypes.DEFAULT_WEAK_POINT_MULTIPLIER
var carapace_state: int = CombatTypes.CarapaceState.LIGHT
var exposed: bool = false
var stun_timer: float = 0.0
var disoriented_timer: float = 0.0
var swarm_unit: bool = false
var extractable_specimen_id: String = "altered_hive_resin"
var specimen_extracted: bool = false

# Estado espacial e de IA em tempo real (100% testável em domínio puro sem SceneTree).
var world_position: Vector3 = Vector3.ZERO
var move_speed: float = DEFAULT_MOVE_SPEED
var stop_distance: float = DEFAULT_STOP_DISTANCE
var attack_range: float = DEFAULT_ATTACK_RANGE
var windup_duration: float = DEFAULT_WINDUP_DURATION
var attack_cooldown: float = DEFAULT_ATTACK_COOLDOWN
var ai_state: int = CombatTypes.EnemyAIState.CHASE
var state_timer: float = 0.0
var gore_flash_timer: float = 0.0


func _init(config: Dictionary = {}) -> void:
	enemy_id = str(config.get("enemy_id", "enemy_0"))
	display_name = str(config.get("display_name", "Infectado"))
	max_hp = maxi(1, int(config.get("max_hp", 60)))
	hp = clampi(int(config.get("hp", max_hp)), 0, max_hp)
	max_posture = maxi(1, int(config.get("max_posture", 30)))
	posture = clampi(int(config.get("posture", max_posture)), 0, max_posture)
	attack_damage = maxi(0, int(config.get("attack_damage", 12)))
	sanity_damage = maxi(0, int(config.get("sanity_damage", 10)))
	weak_point_multiplier = maxf(1.0, float(config.get("weak_point_multiplier", CombatTypes.DEFAULT_WEAK_POINT_MULTIPLIER)))
	carapace_state = int(config.get("carapace_state", CombatTypes.CarapaceState.LIGHT))
	exposed = bool(config.get("exposed", false))
	stun_timer = maxf(0.0, float(config.get("stun_timer", 0.0)))
	disoriented_timer = maxf(0.0, float(config.get("disoriented_timer", 0.0)))
	swarm_unit = bool(config.get("swarm_unit", false))
	extractable_specimen_id = str(config.get("extractable_specimen_id", "altered_hive_resin"))
	specimen_extracted = bool(config.get("specimen_extracted", false))

	if config.has("world_position") and config["world_position"] is Vector3:
		world_position = config["world_position"] as Vector3
	move_speed = maxf(0.2, float(config.get("move_speed", DEFAULT_MOVE_SPEED)))
	stop_distance = clampf(float(config.get("stop_distance", DEFAULT_STOP_DISTANCE)), 1.2, 2.0)
	attack_range = maxf(stop_distance + 0.35, float(config.get("attack_range", DEFAULT_ATTACK_RANGE)))
	windup_duration = maxf(0.2, float(config.get("windup_duration", DEFAULT_WINDUP_DURATION)))
	attack_cooldown = maxf(0.3, float(config.get("attack_cooldown", DEFAULT_ATTACK_COOLDOWN)))

	if not is_alive():
		ai_state = CombatTypes.EnemyAIState.DEAD
	elif is_stunned():
		ai_state = CombatTypes.EnemyAIState.STUNNED
	elif is_disoriented():
		ai_state = CombatTypes.EnemyAIState.DISORIENTED
	else:
		ai_state = int(config.get("ai_state", CombatTypes.EnemyAIState.CHASE))


func is_alive() -> bool:
	return hp > 0


func is_stunned() -> bool:
	return stun_timer > 0.0


func is_disoriented() -> bool:
	return disoriented_timer > 0.0


func is_winding_up() -> bool:
	return ai_state == CombatTypes.EnemyAIState.WINDUP


## Marca que o espécime biológico deste hospedeiro já foi extraído em combate.
func mark_extracted() -> void:
	specimen_extracted = true


## Avança a IA em tempo real de forma determinística (Ressalva 3: respeita stop_distance < attack_range).
func step_ai(delta: float, player_pos: Vector3, swarm_bonus_active: bool = false) -> Dictionary:
	# Causa raiz (fix): protege contra delta NaN/INF para nunca corromper world_position ou timers.
	var dt: float = maxf(0.0, delta) if is_finite(delta) else 0.0
	if gore_flash_timer > 0.0:
		gore_flash_timer = maxf(0.0, gore_flash_timer - dt)

	if not is_alive():
		ai_state = CombatTypes.EnemyAIState.DEAD
		return {
			"attacked": false,
			"hp_damage": 0,
			"sanity_damage": 0,
			"ai_state": ai_state,
			"world_position": world_position,
		}

	# 1) Temporizador de atordoamento tem prioridade absoluta e recupera postura ao terminar.
	if stun_timer > 0.0:
		ai_state = CombatTypes.EnemyAIState.STUNNED
		stun_timer = maxf(0.0, stun_timer - dt)
		if stun_timer <= 0.0:
			posture = max_posture
			ai_state = CombatTypes.EnemyAIState.DISORIENTED if disoriented_timer > 0.0 else CombatTypes.EnemyAIState.CHASE
		return {
			"attacked": false,
			"hp_damage": 0,
			"sanity_damage": 0,
			"ai_state": ai_state,
			"world_position": world_position,
		}

	# 2) Desorientação (Isca de Ressonância) desacelera aproximação e reduz ofensividade.
	var speed_mult: float = 1.0
	if disoriented_timer > 0.0:
		disoriented_timer = maxf(0.0, disoriented_timer - dt)
		speed_mult = 0.45
		if ai_state == CombatTypes.EnemyAIState.WINDUP:
			ai_state = CombatTypes.EnemyAIState.DISORIENTED
			state_timer = 0.0

	var to_player: Vector3 = Vector3(player_pos.x - world_position.x, 0.0, player_pos.z - world_position.z)
	var horiz_dist: float = to_player.length()

	# 3) Recuperação pós-ataque (cooldown).
	if ai_state == CombatTypes.EnemyAIState.ATTACK_RECOVERY:
		state_timer = maxf(0.0, state_timer - dt)
		if state_timer <= 0.0:
			ai_state = CombatTypes.EnemyAIState.DISORIENTED if is_disoriented() else CombatTypes.EnemyAIState.CHASE
		return {
			"attacked": false,
			"hp_damage": 0,
			"sanity_damage": 0,
			"ai_state": ai_state,
			"world_position": world_position,
		}

	# 4) Telegrafia de investida (WINDUP) -> dispara golpe se jogador continuar no alcance.
	if ai_state == CombatTypes.EnemyAIState.WINDUP:
		state_timer = maxf(0.0, state_timer - dt)
		if state_timer <= 0.0:
			ai_state = CombatTypes.EnemyAIState.ATTACK_RECOVERY
			state_timer = attack_cooldown
			if horiz_dist <= attack_range + 0.45:
				var dmg: int = attack_damage
				if swarm_bonus_active and swarm_unit and not is_disoriented():
					dmg += SWARM_BONUS_DAMAGE
				if is_disoriented():
					dmg = maxi(1, int(round(float(dmg) * 0.7)))
				return {
					"attacked": true,
					"hp_damage": dmg,
					"sanity_damage": sanity_damage,
					"ai_state": ai_state,
					"world_position": world_position,
				}
		return {
			"attacked": false,
			"hp_damage": 0,
			"sanity_damage": 0,
			"ai_state": ai_state,
			"world_position": world_position,
		}

	# 5) Perseguição respeitando stop_distance (Ressalva 3: nunca atravessa a câmera do jogador).
	if horiz_dist > stop_distance and horiz_dist > 0.001:
		var dir: Vector3 = to_player / horiz_dist
		var max_step: float = move_speed * speed_mult * dt
		var allowed_step: float = minf(max_step, maxf(0.0, horiz_dist - stop_distance))
		world_position.x += dir.x * allowed_step
		world_position.z += dir.z * allowed_step
		horiz_dist = maxf(stop_distance, horiz_dist - allowed_step)
	elif horiz_dist < stop_distance and horiz_dist > 0.001:
		# Empurra suavemente para fora se o jogador andar diretamente sobre o inimigo.
		var away: Vector3 = -to_player / horiz_dist
		world_position.x += away.x * (stop_distance - horiz_dist)
		world_position.z += away.z * (stop_distance - horiz_dist)
		horiz_dist = stop_distance

	if horiz_dist <= attack_range and not is_disoriented():
		ai_state = CombatTypes.EnemyAIState.WINDUP
		state_timer = windup_duration
	else:
		ai_state = CombatTypes.EnemyAIState.DISORIENTED if is_disoriented() else CombatTypes.EnemyAIState.CHASE

	return {
		"attacked": false,
		"hp_damage": 0,
		"sanity_damage": 0,
		"ai_state": ai_state,
		"world_position": world_position,
	}


## Aplica uma interação oficial do Sistema de Carapaça & Exposição (GAMEPLAY.md §7.1).
func apply_interaction(
	base_damage: int,
	posture_damage: int,
	interaction_type: int,
	hit_weak_point: bool,
	sanity_multiplier: float = 1.0,
	applies_exposure: bool = false,
	applies_corrosion: bool = false,
	applies_resonance: bool = false
) -> Dictionary:
	if not is_alive():
		return {
			"final_damage": 0,
			"posture_damage_applied": 0,
			"hit_weak_point": hit_weak_point,
			"carapace_multiplier": 1.0,
			"carapace_state": carapace_state,
			"corroded_now": false,
			"exposed": exposed,
			"stunned": is_stunned(),
			"became_stunned": false,
			"disoriented": is_disoriented(),
			"gore_triggered": false,
			"remaining_hp": 0,
			"killed": false,
		}

	# 1) Corrosão dissolve placas quitinosas fechadas -> CORRODED com gore localizado (#6B1D24).
	var corroded_now: bool = false
	if applies_corrosion or interaction_type == CombatTypes.InteractionType.CORROSIVE:
		if carapace_state == CombatTypes.CarapaceState.ARMORED_CLOSED:
			carapace_state = CombatTypes.CarapaceState.CORRODED
			corroded_now = true

	# 2) Foto-exposição (Lanterna Analógica) marca olhos compostos e glândula dorsal.
	if applies_exposure or interaction_type == CombatTypes.InteractionType.PHOTO_EXPOSURE:
		exposed = true

	# 3) Ressonância (Isca de Ressonância) desorienta por 6.0s e cancela WINDUP.
	if applies_resonance or interaction_type == CombatTypes.InteractionType.RESONANCE:
		disoriented_timer = maxf(disoriented_timer, DISORIENTED_DURATION_SEC)
		if ai_state == CombatTypes.EnemyAIState.WINDUP:
			ai_state = CombatTypes.EnemyAIState.DISORIENTED
			state_timer = 0.0

	# 4) Cálculo de dano físico/corrosivo considerando estado da carapaça e ponto fraco exposto.
	var carapace_mult: float = CombatTypes.get_carapace_damage_multiplier(
		interaction_type, carapace_state, hit_weak_point
	)
	var effective_wp_mult: float = 1.0
	if hit_weak_point:
		effective_wp_mult = (
			CombatTypes.EXPOSED_WEAK_POINT_MULTIPLIER
			if exposed
			else weak_point_multiplier
		)

	var final_damage: int = 0
	if base_damage > 0:
		var raw_dmg: float = float(base_damage) * carapace_mult * effective_wp_mult * maxf(0.0, sanity_multiplier)
		final_damage = maxi(1, int(round(raw_dmg)))
		hp = maxi(0, hp - final_damage)

	# 5) Dano de postura e atordoamento em segundos (interrompe WINDUP e abre janela para [Segurar E]).
	var applied_posture: int = 0
	var became_stunned: bool = false
	if is_alive():
		if hit_weak_point and interaction_type == CombatTypes.InteractionType.BALLISTIC:
			stun_timer = maxf(stun_timer, STUN_DURATION_EYES_SEC)
			ai_state = CombatTypes.EnemyAIState.STUNNED
			state_timer = 0.0
			became_stunned = true
		elif posture_damage > 0:
			var posture_mult: float = 0.5 if carapace_state == CombatTypes.CarapaceState.ARMORED_CLOSED else 1.0
			applied_posture = maxi(1, int(round(float(posture_damage) * posture_mult)))
			posture = maxi(0, posture - applied_posture)
			if posture == 0:
				stun_timer = maxf(stun_timer, STUN_DURATION_POSTURE_SEC)
				ai_state = CombatTypes.EnemyAIState.STUNNED
				state_timer = 0.0
				became_stunned = true
	else:
		ai_state = CombatTypes.EnemyAIState.DEAD
		stun_timer = 0.0

	var gore_triggered: bool = (
		(hit_weak_point and final_damage > 0)
		or corroded_now
		or (hp == 0 and final_damage > 0)
	)
	if gore_triggered:
		gore_flash_timer = 0.45

	return {
		"final_damage": final_damage,
		"posture_damage_applied": applied_posture,
		"hit_weak_point": hit_weak_point,
		"carapace_multiplier": carapace_mult,
		"element_multiplier": carapace_mult,
		"carapace_state": carapace_state,
		"corroded_now": corroded_now,
		"exposed": exposed,
		"stunned": is_stunned(),
		"stun_timer": stun_timer,
		"became_stunned": became_stunned,
		"disoriented": is_disoriented(),
		"disoriented_timer": disoriented_timer,
		"gore_triggered": gore_triggered,
		"sanity_multiplier": sanity_multiplier,
		"remaining_hp": hp,
		"killed": hp == 0,
	}


## Fachada retrocompatível com a assinatura do Ciclo 2 (mapeia Element legado -> InteractionType).
func apply_damage(
	base_damage: int,
	element: int,
	hit_weak_point: bool,
	sanity_multiplier: float = 1.0
) -> Dictionary:
	var mapped_type: int = CombatTypes.InteractionType.BALLISTIC
	match element:
		CombatTypes.Element.FIRE, CombatTypes.Element.TOXIC:
			mapped_type = CombatTypes.InteractionType.CORROSIVE
		CombatTypes.Element.ELECTRIC:
			mapped_type = CombatTypes.InteractionType.RESONANCE
		_:
			mapped_type = CombatTypes.InteractionType.BALLISTIC
	return apply_interaction(base_damage, 0, mapped_type, hit_weak_point, sanity_multiplier)


## Exporta um snapshot seguro do inimigo para HUD e testes.
func to_dict() -> Dictionary:
	return {
		"enemy_id": enemy_id,
		"display_name": display_name,
		"hp": hp,
		"max_hp": max_hp,
		"posture": posture,
		"max_posture": max_posture,
		"alive": is_alive(),
		"attack_damage": attack_damage,
		"sanity_damage": sanity_damage,
		"carapace_state": carapace_state,
		"carapace_label": CombatTypes.carapace_state_to_label(carapace_state),
		"exposed": exposed,
		"stunned": is_stunned(),
		"stun_timer": stun_timer,
		"disoriented": is_disoriented(),
		"disoriented_timer": disoriented_timer,
		"ai_state": ai_state,
		"ai_state_label": CombatTypes.enemy_ai_state_to_label(ai_state),
		"world_position": world_position,
		"stop_distance": stop_distance,
		"attack_range": attack_range,
		"gore_flash_timer": gore_flash_timer,
		"swarm_unit": swarm_unit,
		"extractable_specimen_id": extractable_specimen_id,
		"specimen_extracted": specimen_extracted,
	}


## Arquétipo 1: Operário Esporulado / Infectado Estágio 3 — Carapaça Leve, bônus de enxame.
static func create_sporling_worker(id: String = "sporling_1") -> CombatEnemy:
	return CombatEnemy.new({
		"enemy_id": id,
		"display_name": "Operário Esporulado",
		"max_hp": 60,
		"max_posture": 30,
		"attack_damage": 12,
		"sanity_damage": 10,
		"weak_point_multiplier": 2.0,
		"carapace_state": CombatTypes.CarapaceState.LIGHT,
		"swarm_unit": true,
		"move_speed": 2.6,
		"stop_distance": 1.65,
		"attack_range": 2.25,
		"extractable_specimen_id": "altered_hive_resin",
	})


## Arquétipo 2: Carapaça Espreitadora (Vigia) — Placa Quitino-Pesada Fechada.
static func create_carapace_stalker(id: String = "stalker_1") -> CombatEnemy:
	return CombatEnemy.new({
		"enemy_id": id,
		"display_name": "Carapaça Espreitadora",
		"max_hp": 70,
		"max_posture": 45,
		"attack_damage": 16,
		"sanity_damage": 12,
		"weak_point_multiplier": 2.0,
		"carapace_state": CombatTypes.CarapaceState.ARMORED_CLOSED,
		"swarm_unit": false,
		"move_speed": 2.2,
		"stop_distance": 1.7,
		"attack_range": 2.3,
		"extractable_specimen_id": "chitinous_ichor",
	})
