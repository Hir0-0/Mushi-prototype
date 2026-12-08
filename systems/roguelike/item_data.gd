class_name ItemData
extends RefCounted

## Modelo de domínio de um item persistente do inventário (Ciclo 4).
##
## Suporta uso no mundo (recuperação de HP/Stamina/Sanidade), uso em combate via conversão
## para CombatCard (encapsulado em CombatManager), combinação em receitas e uso em diálogos.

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
var combat_element: int = CombatTypes.Element.PHYSICAL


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
	combat_element = int(config.get("combat_element", CombatTypes.Element.PHYSICAL))


func is_valid() -> bool:
	return not item_id.is_empty()


## Converte este item em uma CombatCard para execução encapsulada no CombatManager.
func to_combat_card() -> CombatCard:
	var kind: int = (
		CombatTypes.ActionKind.SKILL_CARD
		if combat_damage > 0
		else CombatTypes.ActionKind.ITEM
	)
	return CombatCard.new({
		"id": "inv_" + item_id,
		"display_name": display_name,
		"action_kind": kind,
		"ap_cost": combat_ap_cost,
		"stamina_cost": combat_stamina_cost,
		"base_damage": combat_damage,
		"heal_hp": heal_hp,
		"restore_stamina": restore_stamina,
		"restore_sanity": restore_sanity,
		"element": combat_element,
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
	}
