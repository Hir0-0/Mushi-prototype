class_name ItemData
extends RefCounted

## Modelo de domínio de um item persistente do inventário (Ciclo 4 + Phármakon Issue #6).
##
## Suporta uso no mundo, uso em combate via conversão para CombatCard (encapsulado no CombatManager),
## efeitos de Carapaça & Exposição (Corrosivo, Ressonância) e custos colaterais Phármakon.

var item_id: String = ""
var display_name: String = ""
var description: String = ""
var category: int = DungeonTypes.ItemCategory.CONSUMABLE
var usable_in_world: bool = false
var usable_in_combat: bool = false
var combat_ap_cost: int = 1
var combat_stamina_cost: int = 0
var heal_hp: int = 0
var restore_stamina: int = 0
var restore_sanity: int = 0
var combat_damage: int = 0
var combat_posture_damage: int = 0
var combat_element: int = CombatTypes.Element.PHYSICAL
var interaction_type: int = CombatTypes.InteractionType.BALLISTIC
var applies_corrosion: bool = false
var applies_resonance: bool = false
var targets_all_enemies: bool = false
var next_turn_ap_rebound: int = 0
var self_hp_delta: int = 0
var self_sanity_delta: int = 0


func _init(config: Dictionary = {}) -> void:
	item_id = str(config.get("item_id", ""))
	display_name = str(config.get("display_name", "Item"))
	description = str(config.get("description", ""))
	category = int(config.get("category", DungeonTypes.ItemCategory.CONSUMABLE))
	usable_in_world = bool(config.get("usable_in_world", false))
	usable_in_combat = bool(config.get("usable_in_combat", false))
	combat_ap_cost = maxi(0, int(config.get("combat_ap_cost", 1)))
	combat_stamina_cost = maxi(0, int(config.get("combat_stamina_cost", 0)))
	heal_hp = maxi(0, int(config.get("heal_hp", 0)))
	restore_stamina = maxi(0, int(config.get("restore_stamina", 0)))
	restore_sanity = maxi(0, int(config.get("restore_sanity", 0)))
	combat_damage = maxi(0, int(config.get("combat_damage", 0)))
	combat_posture_damage = maxi(0, int(config.get("combat_posture_damage", 0)))
	combat_element = int(config.get("combat_element", CombatTypes.Element.PHYSICAL))
	interaction_type = int(config.get("interaction_type", CombatTypes.InteractionType.BALLISTIC))
	applies_corrosion = bool(config.get("applies_corrosion", false))
	applies_resonance = bool(config.get("applies_resonance", false))
	targets_all_enemies = bool(config.get("targets_all_enemies", false))
	next_turn_ap_rebound = maxi(0, int(config.get("next_turn_ap_rebound", 0)))
	self_hp_delta = int(config.get("self_hp_delta", 0))
	self_sanity_delta = int(config.get("self_sanity_delta", 0))


func is_valid() -> bool:
	return not item_id.is_empty()


## Converte este item em uma CombatCard para execução encapsulada no CombatManager.
func to_combat_card() -> CombatCard:
	var is_offensive_or_tactical: bool = (
		combat_damage > 0 or applies_corrosion or applies_resonance or targets_all_enemies
	)
	var kind: int = (
		CombatTypes.ActionKind.SKILL_CARD
		if is_offensive_or_tactical
		else CombatTypes.ActionKind.ITEM
	)
	return CombatCard.new({
		"id": "inv_" + item_id,
		"display_name": display_name,
		"action_kind": kind,
		"interaction_type": interaction_type,
		"ap_cost": combat_ap_cost,
		"stamina_cost": combat_stamina_cost,
		"base_damage": combat_damage,
		"posture_damage": combat_posture_damage,
		"heal_hp": heal_hp,
		"restore_stamina": restore_stamina,
		"restore_sanity": restore_sanity,
		"element": combat_element,
		"applies_corrosion": applies_corrosion,
		"applies_resonance": applies_resonance,
		"targets_all_enemies": targets_all_enemies,
		"next_turn_ap_rebound": next_turn_ap_rebound,
		"self_hp_delta": self_hp_delta,
		"self_sanity_delta": self_sanity_delta,
		"requires_aim": false,
	})


func to_dict() -> Dictionary:
	return {
		"item_id": item_id,
		"display_name": display_name,
		"description": description,
		"category": category,
		"category_label": DungeonTypes.item_category_to_label(category),
		"usable_in_world": usable_in_world,
		"usable_in_combat": usable_in_combat,
		"combat_ap_cost": combat_ap_cost,
		"heal_hp": heal_hp,
		"restore_stamina": restore_stamina,
		"restore_sanity": restore_sanity,
		"combat_damage": combat_damage,
		"combat_element": combat_element,
		"interaction_type": interaction_type,
		"next_turn_ap_rebound": next_turn_ap_rebound,
	}
