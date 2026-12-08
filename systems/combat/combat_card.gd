class_name CombatCard
extends RefCounted

## Modelo de carta/habilidade ou item utilizável no sistema de deckbuilding leve (Ciclo 2).
##
## Cada ação possui custos claros de AP e Stamina, elemento e efeito (dano, cura de HP
## ou recuperação de Sanidade). Ações com requires_aim = true usam a mira FPS 3D.

var id: String = ""
var display_name: String = ""
var action_kind: int = CombatTypes.ActionKind.SKILL_CARD
var ap_cost: int = 1
var stamina_cost: int = 0
var base_damage: int = 0
var heal_hp: int = 0
var restore_stamina: int = 0
var restore_sanity: int = 0
var element: int = CombatTypes.Element.PHYSICAL
var requires_aim: bool = false


func _init(config: Dictionary = {}) -> void:
	id = str(config.get("id", ""))
	display_name = str(config.get("display_name", "Ação"))
	action_kind = int(config.get("action_kind", CombatTypes.ActionKind.SKILL_CARD))
	ap_cost = maxi(0, int(config.get("ap_cost", 1)))
	stamina_cost = maxi(0, int(config.get("stamina_cost", 0)))
	base_damage = maxi(0, int(config.get("base_damage", 0)))
	heal_hp = maxi(0, int(config.get("heal_hp", 0)))
	restore_stamina = maxi(0, int(config.get("restore_stamina", 0)))
	restore_sanity = maxi(0, int(config.get("restore_sanity", 0)))
	element = int(config.get("element", CombatTypes.Element.PHYSICAL))
	requires_aim = bool(config.get("requires_aim", false))


## Retorna uma representação serializável da carta para UI e logs de combate.
func to_dict() -> Dictionary:
	return {
		"id": id,
		"display_name": display_name,
		"action_kind": action_kind,
		"ap_cost": ap_cost,
		"stamina_cost": stamina_cost,
		"base_damage": base_damage,
		"heal_hp": heal_hp,
		"restore_stamina": restore_stamina,
		"restore_sanity": restore_sanity,
		"element": element,
		"element_label": CombatTypes.element_to_label(element),
		"requires_aim": requires_aim,
	}


## Cria o baralho/ações inicial do MVP (Ciclo 2):
## [0] Revólver (FPS, 2 AP, Físico)
## [1] Frasco Incendiário (Carta, 2 AP, 15 Stamina, Fogo)
## [2] Bandagem de Campo (Item, 1 AP, +25 HP)
## [3] Tônico Calmante (Item, 1 AP, +25 Sanidade)
static func create_default_deck() -> Array[CombatCard]:
	return [
		CombatCard.new({
			"id": "revolver_shot",
			"display_name": "Tiro de Revólver",
			"action_kind": CombatTypes.ActionKind.FPS_SHOT,
			"ap_cost": 2,
			"stamina_cost": 0,
			"base_damage": 20,
			"element": CombatTypes.Element.PHYSICAL,
			"requires_aim": true,
		}),
		CombatCard.new({
			"id": "incendiary_flask",
			"display_name": "Frasco Incendiário",
			"action_kind": CombatTypes.ActionKind.SKILL_CARD,
			"ap_cost": 2,
			"stamina_cost": 15,
			"base_damage": 24,
			"element": CombatTypes.Element.FIRE,
			"requires_aim": false,
		}),
		CombatCard.new({
			"id": "field_bandage",
			"display_name": "Bandagem de Campo",
			"action_kind": CombatTypes.ActionKind.ITEM,
			"ap_cost": 1,
			"stamina_cost": 0,
			"heal_hp": 25,
			"requires_aim": false,
		}),
		CombatCard.new({
			"id": "calming_tonic",
			"display_name": "Tônico Calmante",
			"action_kind": CombatTypes.ActionKind.ITEM,
			"ap_cost": 1,
			"stamina_cost": 0,
			"restore_sanity": 25,
			"requires_aim": false,
		}),
	]
