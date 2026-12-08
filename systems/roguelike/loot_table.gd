class_name LootTable
extends RefCounted

## Tabela de loot procedural determinística (por seed) e catálogo de itens/receitas (Ciclo 4).
##
## Princípio REA: usa RandomNumberGenerator local (nunca RNG global), garantindo que
## o mesmo (room_type, loot_seed, count) sempre produza exatamente os mesmos itens.


## Registra o catálogo oficial de itens e receitas de combinação no InventoryManager.
static func populate_default_catalog(inventory: InventoryManager) -> void:
	if inventory == null:
		return

	inventory.register_item_definition(ItemData.new({
		"item_id": "field_bandage",
		"display_name": "Bandagem de Campo",
		"description": "Recupera +25 HP no mundo ou em combate (1 AP).",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"heal_hp": 25,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "calming_tonic",
		"display_name": "Tônico Calmante",
		"description": "Recupera +25 Sanidade no mundo ou em combate (1 AP).",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"restore_sanity": 25,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "energy_ration",
		"display_name": "Ração de Emergência",
		"description": "Recupera +30 Stamina no mundo ou em combate (1 AP).",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"restore_stamina": 30,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "alcohol_flask",
		"display_name": "Frasco de Álcool",
		"description": "Solvente inflamável. Pode ser combinado com Pano Seco.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "dry_cloth",
		"display_name": "Pano Seco",
		"description": "Tecido limpo para pavio ou curativo improvisado. Combina com Frasco de Álcool.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "molotov_improvised",
		"display_name": "Coquetel Improvisado",
		"description": "Ferramenta incendiária: causa 30 de dano de Fogo em combate (2 AP).",
		"category": DungeonTypes.ItemCategory.COMBAT_TOOL,
		"usable_in_world": false,
		"usable_in_combat": true,
		"combat_ap_cost": 2,
		"combat_damage": 30,
		"combat_element": CombatTypes.Element.FIRE,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "fungal_antidote",
		"display_name": "Antídoto Fúngico",
		"description": "Composto potente: restaura +35 HP e +35 Sanidade (1 AP).",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"heal_hp": 35,
		"restore_sanity": 35,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "rusty_valve_key",
		"display_name": "Chave da Válvula",
		"description": "Chave industrial enferrujada útil para destrancar passagens e diálogos.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	# Receitas de combinação independentes da ordem (A + B == B + A).
	inventory.register_combine_recipe({
		"recipe_id": "craft_molotov",
		"item_a_id": "alcohol_flask",
		"item_b_id": "dry_cloth",
		"result_item_id": "molotov_improvised",
		"result_quantity": 1,
	})

	inventory.register_combine_recipe({
		"recipe_id": "craft_antidote",
		"item_a_id": "field_bandage",
		"item_b_id": "calming_tonic",
		"result_item_id": "fungal_antidote",
		"result_quantity": 1,
	})


## Sorteia itens de loot de forma determinística a partir de (room_type, loot_seed, count).
## Retorna Array[Dictionary] no formato { "item_id": String, "quantity": int }.
static func roll_room_loot(room_type: int, loot_seed: int, count: int = 1) -> Array[Dictionary]:
	var drops: Array[Dictionary] = []
	var roll_count: int = maxi(0, count)
	if roll_count == 0:
		return drops

	var pool: Array[Dictionary] = _get_weighted_pool(room_type)
	if pool.is_empty():
		return drops

	var total_weight: int = 0
	for entry: Dictionary in pool:
		total_weight += int(entry["weight"])
	if total_weight <= 0:
		return drops

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(loot_seed)

	for _i: int in range(roll_count):
		var pick: int = rng.randi_range(1, total_weight)
		var acc: int = 0
		for entry: Dictionary in pool:
			acc += int(entry["weight"])
			if pick <= acc:
				drops.append({
					"item_id": str(entry["item_id"]),
					"quantity": int(entry.get("quantity", 1)),
				})
				break

	return drops


static func _get_weighted_pool(room_type: int) -> Array[Dictionary]:
	match room_type:
		DungeonTypes.RoomType.LOOT_CHAMBER:
			return [
				{"item_id": "field_bandage", "weight": 25, "quantity": 1},
				{"item_id": "calming_tonic", "weight": 25, "quantity": 1},
				{"item_id": "alcohol_flask", "weight": 20, "quantity": 1},
				{"item_id": "dry_cloth", "weight": 20, "quantity": 1},
				{"item_id": "molotov_improvised", "weight": 10, "quantity": 1},
			]
		DungeonTypes.RoomType.BOSS_LAIR:
			return [
				{"item_id": "fungal_antidote", "weight": 40, "quantity": 1},
				{"item_id": "molotov_improvised", "weight": 35, "quantity": 1},
				{"item_id": "rusty_valve_key", "weight": 25, "quantity": 1},
			]
		DungeonTypes.RoomType.DANGER_ZONE:
			return [
				{"item_id": "energy_ration", "weight": 30, "quantity": 1},
				{"item_id": "alcohol_flask", "weight": 30, "quantity": 1},
				{"item_id": "field_bandage", "weight": 25, "quantity": 1},
				{"item_id": "calming_tonic", "weight": 15, "quantity": 1},
			]
		_:
			return [
				{"item_id": "field_bandage", "weight": 30, "quantity": 1},
				{"item_id": "energy_ration", "weight": 25, "quantity": 1},
				{"item_id": "dry_cloth", "weight": 25, "quantity": 1},
				{"item_id": "alcohol_flask", "weight": 20, "quantity": 1},
			]
