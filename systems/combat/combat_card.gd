class_name CombatCard
extends RefCounted

## Modelo de ação/composto Phármakon para execução encapsulada em combate tempo real Sulfur (Issue #10).
##
## Mantém class_name CombatCard por compatibilidade REA com InventoryManager.use_item_in_combat()
## e ItemData.to_combat_card(), operando SEM custo de AP (apenas Stamina/munição/cooldown).

const CLOSE_RANGE_METERS: float = 3.5

var id: String = ""
var display_name: String = ""
var action_kind: int = CombatTypes.ActionKind.SKILL_CARD
var interaction_type: int = CombatTypes.InteractionType.BALLISTIC
## Mantido apenas como metadado legado opcional (combate tempo real Sulfur não consome AP).
var ap_cost: int = 0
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
## Rebote temporal em segundos (substitui rebote de turno AP: desacelera recarga após tônico).
var reload_rebound_seconds: float = 0.0
var self_hp_delta: int = 0
var self_sanity_delta: int = 0


func _init(config: Dictionary = {}) -> void:
	id = str(config.get("id", ""))
	display_name = str(config.get("display_name", "Ação"))
	action_kind = int(config.get("action_kind", CombatTypes.ActionKind.SKILL_CARD))
	interaction_type = int(config.get("interaction_type", CombatTypes.InteractionType.BALLISTIC))
	ap_cost = maxi(0, int(config.get("ap_cost", 0)))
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
	var default_rebound_sec: float = float(next_turn_ap_rebound) * 8.0
	reload_rebound_seconds = maxf(0.0, float(config.get("reload_rebound_seconds", default_rebound_sec)))
	self_hp_delta = int(config.get("self_hp_delta", 0))
	self_sanity_delta = int(config.get("self_sanity_delta", 0))


## Retorna representação serializável da ação/composto para UI e logs.
func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name": display_name,
		"action_kind": action_kind,
		"interaction_type": interaction_type,
		"interaction_label": CombatTypes.interaction_type_to_label(interaction_type),
		"stamina_cost": stamina_cost,
		"ammo_cost": ammo_cost,
		"base_damage": base_damage,
		"posture_damage": posture_damage,
		"heal_hp": heal_hp,
		"restore_stamina": restore_stamina,
		"restore_sanity": restore_sanity,
		"requires_aim": requires_aim,
		"requires_close_range": requires_close_range,
		"max_range": max_range,
		"applies_exposure": applies_exposure,
		"applies_corrosion": applies_corrosion,
		"applies_resonance": applies_resonance,
		"targets_all_enemies": targets_all_enemies,
		"is_extraction": is_extraction,
		"reload_rebound_seconds": reload_rebound_seconds,
	}


## Cria os 4 equipamentos da Barra Rápida Sulfur ([1]–[4], SEM custo de AP).
static func create_default_equipment_bar() -> Array[CombatCard]:
	return [
		CombatCard.new({
			"id": "revolver_38",
			"display_name": "Revólver .38",
			"action_kind": CombatTypes.ActionKind.FPS_SHOT,
			"interaction_type": CombatTypes.InteractionType.BALLISTIC,
			"stamina_cost": 0,
			"ammo_cost": 1,
			"base_damage": 22,
			"posture_damage": 12,
			"requires_aim": true,
		}),
		CombatCard.new({
			"id": "analog_lantern",
			"display_name": "Lanterna Analógica",
			"action_kind": CombatTypes.ActionKind.SKILL_CARD,
			"interaction_type": CombatTypes.InteractionType.PHOTO_EXPOSURE,
			"stamina_cost": 0,
			"base_damage": 0,
			"applies_exposure": true,
			"requires_aim": false,
		}),
		CombatCard.new({
			"id": "iron_bar",
			"display_name": "Barra de Ferro",
			"action_kind": CombatTypes.ActionKind.MELEE,
			"interaction_type": CombatTypes.InteractionType.BLUNT,
			"stamina_cost": 18,
			"base_damage": 16,
			"posture_damage": 35,
			"requires_aim": false,
			"requires_close_range": true,
			"max_range": CLOSE_RANGE_METERS,
		}),
		CombatCard.new({
			"id": "extraction_kit",
			"display_name": "Kit de Extração",
			"action_kind": CombatTypes.ActionKind.EXTRACTION,
			"interaction_type": CombatTypes.InteractionType.BLUNT,
			"stamina_cost": 15,
			"is_extraction": true,
			"requires_aim": false,
			"requires_close_range": true,
			"max_range": CLOSE_RANGE_METERS,
		}),
	]
