class_name CombatEnemy
extends RefCounted

## Modelo de domínio de um hospedeiro/infectado em combate 1vN (Ciclo Criativo 0 — Issue #6).
##
## Substitui fraqueza elemental genérica por Carapaça & Exposição Anatômica:
## - carapace_state: LIGHT (leve), ARMORED_CLOSED (placa fechada -60% balístico), CORRODED (corroída 1.5x).
## - posture / max_posture: quebrada por golpes contundentes -> stunned_turns (permite Extração Ativa).
## - exposed: ativado por Lanterna Analógica (Foto-exposição), elevando crítico em ponto fraco para 2.5x.
## - disoriented_turns: ativado por Isca de Ressonância, quebrando coordenação de enxame 1vN.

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
var stunned_turns: int = 0
var disoriented_turns: int = 0
var swarm_unit: bool = false
var extractable_specimen_id: String = "altered_hive_resin"
var specimen_extracted: bool = false

# Mantidos apenas por compatibilidade caso um chamador legado use apply_damage() com Element.
var weaknesses: Array[int] = []
var resistances: Array[int] = []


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
	stunned_turns = maxi(0, int(config.get("stunned_turns", 0)))
	disoriented_turns = maxi(0, int(config.get("disoriented_turns", 0)))
	swarm_unit = bool(config.get("swarm_unit", false))
	extractable_specimen_id = str(config.get("extractable_specimen_id", "altered_hive_resin"))
	specimen_extracted = bool(config.get("specimen_extracted", false))

	var raw_weaknesses: Variant = config.get("weaknesses", [])
	if raw_weaknesses is Array:
		for item: Variant in raw_weaknesses:
			weaknesses.append(int(item))

	var raw_resistances: Variant = config.get("resistances", [])
	if raw_resistances is Array:
		for item: Variant in raw_resistances:
			resistances.append(int(item))


func is_alive() -> bool:
	return hp > 0


func is_stunned() -> bool:
	return stunned_turns > 0


func is_disoriented() -> bool:
	return disoriented_turns > 0


## Marca que o espécime biológico deste hospedeiro já foi extraído em combate.
func mark_extracted() -> void:
	specimen_extracted = true


## Atualiza contadores de status no fim da ação do inimigo.
func tick_turn_statuses() -> void:
	if stunned_turns > 0:
		stunned_turns = maxi(0, stunned_turns - 1)
		if stunned_turns == 0:
			posture = max_posture
	if disoriented_turns > 0:
		disoriented_turns = maxi(0, disoriented_turns - 1)


## Aplica uma interação oficial do Sistema de Carapaça & Exposição (GAMEPLAY.md §7.3).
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
			"exposed": exposed,
			"stunned": is_stunned(),
			"disoriented": is_disoriented(),
			"remaining_hp": 0,
			"killed": false,
		}

	# 1) Corrosão dissolve placas quitinosas fechadas -> CORRODED (abre vulnerabilidade imediata).
	var corroded_now: bool = false
	if applies_corrosion or interaction_type == CombatTypes.InteractionType.CORROSIVE:
		if carapace_state == CombatTypes.CarapaceState.ARMORED_CLOSED:
			carapace_state = CombatTypes.CarapaceState.CORRODED
			corroded_now = true

	# 2) Foto-exposição (Lanterna Analógica) marca olhos compostos e glândula dorsal.
	if applies_exposure or interaction_type == CombatTypes.InteractionType.PHOTO_EXPOSURE:
		exposed = true

	# 3) Ressonância (Isca de Ressonância) quebra coordenação de enxame por 2 turnos.
	if applies_resonance or interaction_type == CombatTypes.InteractionType.RESONANCE:
		disoriented_turns = maxi(disoriented_turns, 2)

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

	# 5) Dano de postura (Contundente em carapaça leve/corroída ou acerto crítico balístico nos olhos).
	var applied_posture: int = 0
	var became_stunned: bool = false
	if is_alive():
		if hit_weak_point and interaction_type == CombatTypes.InteractionType.BALLISTIC:
			# GAMEPLAY.md §7.3: Balístico em Olhos Compostos cega/atordoa por 1 turno.
			stunned_turns = maxi(stunned_turns, 1)
			became_stunned = true
		elif posture_damage > 0:
			var posture_mult: float = 0.5 if carapace_state == CombatTypes.CarapaceState.ARMORED_CLOSED else 1.0
			applied_posture = maxi(1, int(round(float(posture_damage) * posture_mult)))
			posture = maxi(0, posture - applied_posture)
			if posture == 0:
				stunned_turns = maxi(stunned_turns, 1)
				became_stunned = true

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
		"became_stunned": became_stunned,
		"disoriented": is_disoriented(),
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


## Exporta um snapshot seguro do inimigo para CombatHUD e testes.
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
		"stunned_turns": stunned_turns,
		"disoriented": is_disoriented(),
		"disoriented_turns": disoriented_turns,
		"swarm_unit": swarm_unit,
		"extractable_specimen_id": extractable_specimen_id,
		"specimen_extracted": specimen_extracted,
	}


## Arquétipo 1 (GAMEPLAY.md §7.4): Operário Esporulado (Mirmidão) — Carapaça Leve, bônus de enxame.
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
		"extractable_specimen_id": "altered_hive_resin",
	})


## Arquétipo 2 (GAMEPLAY.md §7.4): Carapaça Espreitadora (Vigia) — Placa Quitino-Pesada Fechada.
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
		"extractable_specimen_id": "chitinous_ichor",
	})
