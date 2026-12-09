class_name CombatCard
extends RefCounted

## Ação tática da Barra de Equipamentos Analógicos ou Composto Phármakon (Issue #6).
##
## Mantém class_name CombatCard por compatibilidade REA com assinaturas públicas do Ciclo 2/4,
## mas substitui o antigo deck genérico pela barra fixa de 5 equipamentos de GAMEPLAY.md §7.2:
## [0] Revólver .38 (2 AP, Balístico, Mira FPS, consome 1 bala)
## [1] Lanterna Analógica (1 AP, Foto-exposição)
## [2] Barra de Ferro (2 AP + 15 Stamina, Contundente, curto alcance <= 3.5m)
## [3] Kit de Extração (2 AP + 15 Stamina, curto alcance <= 3.5m em alvo Atordoado)
## [4] Recarregar / Firmar Fôlego (1 AP, recarrega tambor + anula tremor no próximo disparo)

const CLOSE_RANGE_METERS: float = 3.5

var id: String = ""
var display_name: String = ""
var action_kind: int = CombatTypes.ActionKind.SKILL_CARD
var interaction_type: int = CombatTypes.InteractionType.BALLISTIC
var ap_cost: int = 1
var stamina_cost: int = 0
var ammo_cost: int = 0
var base_damage: int = 0
var posture_damage: int = 0
var heal_hp: int = 0
var restore_stamina: int = 0
var restore_sanity: int = 0
var element: int = CombatTypes.Element.PHYSICAL
var requires_aim: bool = false
var requires_close_range: bool = false
var max_range: float = 40.0
var applies_exposure: bool = false
var applies_corrosion: bool = false
var applies_resonance: bool = false
var targets_all_enemies: bool = false
var is_extraction: bool = false
var is_reload_steady: bool = false
var next_turn_ap_rebound: int = 0
var self_hp_delta: int = 0
var self_sanity_delta: int = 0


func _init(config: Dictionary = {}) -> void:
	id = str(config.get("id", ""))
	display_name = str(config.get("display_name", "Ação"))
	action_kind = int(config.get("action_kind", CombatTypes.ActionKind.SKILL_CARD))
	interaction_type = int(config.get("interaction_type", CombatTypes.InteractionType.BALLISTIC))
	ap_cost = maxi(0, int(config.get("ap_cost", 1)))
	stamina_cost = maxi(0, int(config.get("stamina_cost", 0)))
	ammo_cost = maxi(0, int(config.get("ammo_cost", 0)))
	base_damage = maxi(0, int(config.get("base_damage", 0)))
	posture_damage = maxi(0, int(config.get("posture_damage", 0)))
	heal_hp = maxi(0, int(config.get("heal_hp", 0)))
	restore_stamina = maxi(0, int(config.get("restore_stamina", 0)))
	restore_sanity = maxi(0, int(config.get("restore_sanity", 0)))
	element = int(config.get("element", CombatTypes.Element.PHYSICAL))
	requires_aim = bool(config.get("requires_aim", false))
	requires_close_range = bool(config.get("requires_close_range", false))
	max_range = maxf(0.5, float(config.get("max_range", CLOSE_RANGE_METERS if requires_close_range else 40.0)))
	applies_exposure = bool(config.get("applies_exposure", false))
	applies_corrosion = bool(config.get("applies_corrosion", false))
	applies_resonance = bool(config.get("applies_resonance", false))
	targets_all_enemies = bool(config.get("targets_all_enemies", false))
	is_extraction = bool(config.get("is_extraction", false))
	is_reload_steady = bool(config.get("is_reload_steady", false))
	next_turn_ap_rebound = maxi(0, int(config.get("next_turn_ap_rebound", 0)))
	self_hp_delta = int(config.get("self_hp_delta", 0))
	self_sanity_delta = int(config.get("self_sanity_delta", 0))


## Retorna representação serializável da ação de equipamento/phármakon para UI e logs.
func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name": display_name,
		"action_kind": action_kind,
		"interaction_type": interaction_type,
		"interaction_label": CombatTypes.interaction_type_to_label(interaction_type),
		"ap_cost": ap_cost,
		"stamina_cost": stamina_cost,
		"ammo_cost": ammo_cost,
		"base_damage": base_damage,
		"posture_damage": posture_damage,
		"heal_hp": heal_hp,
		"restore_stamina": restore_stamina,
		"restore_sanity": restore_sanity,
		"element": element,
		"element_label": CombatTypes.interaction_type_to_label(interaction_type),
		"requires_aim": requires_aim,
		"requires_close_range": requires_close_range,
		"max_range": max_range,
		"applies_exposure": applies_exposure,
		"applies_corrosion": applies_corrosion,
		"applies_resonance": applies_resonance,
		"targets_all_enemies": targets_all_enemies,
		"is_extraction": is_extraction,
		"is_reload_steady": is_reload_steady,
		"next_turn_ap_rebound": next_turn_ap_rebound,
	}


## Cria a Barra de Equipamentos Analógicos oficial (sem pilha de compra/descarte — GAMEPLAY.md §7.2).
static func create_default_equipment_bar() -> Array[CombatCard]:
	return [
		CombatCard.new({
			"id": "revolver_38",
			"display_name": "Revólver .38",
			"action_kind": CombatTypes.ActionKind.FPS_SHOT,
			"interaction_type": CombatTypes.InteractionType.BALLISTIC,
			"ap_cost": 2,
			"stamina_cost": 0,
			"ammo_cost": 1,
			"base_damage": 20,
			"posture_damage": 10,
			"requires_aim": true,
		}),
		CombatCard.new({
			"id": "analog_lantern",
			"display_name": "Lanterna Analógica",
			"action_kind": CombatTypes.ActionKind.SKILL_CARD,
			"interaction_type": CombatTypes.InteractionType.PHOTO_EXPOSURE,
			"ap_cost": 1,
			"stamina_cost": 0,
			"base_damage": 0,
			"applies_exposure": true,
			"requires_aim": false,
		}),
		CombatCard.new({
			"id": "iron_bar",
			"display_name": "Barra de Ferro",
			"action_kind": CombatTypes.ActionKind.SKILL_CARD,
			"interaction_type": CombatTypes.InteractionType.BLUNT,
			"ap_cost": 2,
			"stamina_cost": 15,
			"base_damage": 14,
			"posture_damage": 35,
			"requires_aim": false,
			"requires_close_range": true,
			"max_range": CLOSE_RANGE_METERS,
		}),
		CombatCard.new({
			"id": "extraction_kit",
			"display_name": "Kit de Extração",
			"action_kind": CombatTypes.ActionKind.SKILL_CARD,
			"interaction_type": CombatTypes.InteractionType.BLUNT,
			"ap_cost": 2,
			"stamina_cost": 15,
			"is_extraction": true,
			"requires_aim": false,
			"requires_close_range": true,
			"max_range": CLOSE_RANGE_METERS,
		}),
		CombatCard.new({
			"id": "reload_steady",
			"display_name": "Recarregar / Firmar Fôlego",
			"action_kind": CombatTypes.ActionKind.ITEM,
			"interaction_type": CombatTypes.InteractionType.BALLISTIC,
			"ap_cost": 1,
			"stamina_cost": 0,
			"is_reload_steady": true,
			"requires_aim": false,
		}),
	]


## Alias retrocompatível para o contrato do Ciclo 2: retorna a barra oficial de equipamentos.
static func create_default_deck() -> Array[CombatCard]:
	return create_default_equipment_bar()
