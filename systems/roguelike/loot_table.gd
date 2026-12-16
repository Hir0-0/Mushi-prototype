class_name LootTable
extends RefCounted

## Tabela de loot procedural determinística (por seed) e catálogo de itens/Phármakon (Ciclo 4 + Issue #6).
##
## Princípio REA: usa RandomNumberGenerator local (nunca RNG global), garantindo que
## o mesmo (room_type, loot_seed, count) sempre produza exatamente os mesmos itens.
## Mantém todos os itens do Ciclo 4 para 100% de retrocompatibilidade de saves v3 e adiciona
## os compostos Phármakon e espécimes oficiais de ITEMS_AND_SYNTHESIS.md.


## Registra o catálogo oficial de itens, espécimes e receitas de síntese no InventoryManager.
static func populate_default_catalog(inventory: InventoryManager) -> void:
	if inventory == null:
		return

	# --- Compostos Phármakon oficiais (GAMEPLAY.md §4 & ITEMS_AND_SYNTHESIS.md) ---
	inventory.register_item_definition(ItemData.new({
		"item_id": "corrosive_chitin_serum",
		"display_name": "Soro Corrosivo de Quitina",
		"description": "Phármakon (1 AP — Corrosivo): dissolve placa quitinosa fechada e causa 18 de dano (rebote: -5 Sanidade).",
		"category": DungeonTypes.ItemCategory.COMBAT_TOOL,
		"usable_in_world": false,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"combat_damage": 18,
		"interaction_type": CombatTypes.InteractionType.CORROSIVE,
		"applies_corrosion": true,
		"self_sanity_delta": -5,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "resonance_lure",
		"display_name": "Isca de Ressonância",
		"description": "Phármakon (1 AP — Ressonância): quebra coordenação de enxame de todos os alvos por 2 turnos.",
		"category": DungeonTypes.ItemCategory.COMBAT_TOOL,
		"usable_in_world": false,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"combat_damage": 0,
		"interaction_type": CombatTypes.InteractionType.RESONANCE,
		"applies_resonance": true,
		"targets_all_enemies": true,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "lucid_awakening_tonic",
		"display_name": "Tônico de Lúcido Despertar",
		"description": "Phármakon (1 AP): restaura +35 Sanidade sem apagar deduções (rebote: -1 AP no próximo turno).",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": true,
		"combat_ap_cost": 1,
		"restore_sanity": 35,
		"next_turn_ap_rebound": 1,
	}))

	# --- Espécimes de Extração Ativa & Insumos Cotidianos (ITEMS_AND_SYNTHESIS.md) ---
	inventory.register_item_definition(ItemData.new({
		"item_id": "altered_hive_resin",
		"display_name": "Resina de Colmeia Alterada",
		"description": "Espécime extraído de hospedeiro atordoado. Base de Isca de Ressonância e filtros.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "chitinous_ichor",
		"display_name": "Icor Quitinoso",
		"description": "Espécime extraído de vigias quitinosos. Combina com Ácido de Bateria -> Soro Corrosivo.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "battery_acid",
		"display_name": "Ácido de Bateria",
		"description": "Insumo urbano (Posto Dawson). Combina com Icor Quitinoso -> Soro Corrosivo.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "conductive_mycelium",
		"display_name": "Filamento Micelial Condutor",
		"description": "Espécime acústico da Central Telefônica. Combina com Resina -> Isca de Ressonância.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "nocturnal_flora",
		"display_name": "Flora Bioluminescente Noturna",
		"description": "Espécime noturno raro. Combina com Café & Ervas -> Tônico de Lúcido Despertar.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "coffee_herbs",
		"display_name": "Café Forte & Ervas Secas",
		"description": "Insumo cotidiano (Mercearia Delgado). Combina com Flora Noturna -> Tônico Lúcido.",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	# --- Itens base do Ciclo 4 preservados para retrocompatibilidade total ---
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
		"description": "Ferramenta cáustica: causa 30 de dano corrosivo em combate (2 AP).",
		"category": DungeonTypes.ItemCategory.COMBAT_TOOL,
		"usable_in_world": false,
		"usable_in_combat": true,
		"combat_ap_cost": 2,
		"combat_damage": 30,
		"combat_element": CombatTypes.Element.FIRE,
		"interaction_type": CombatTypes.InteractionType.CORROSIVE,
		"applies_corrosion": true,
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

	# --- Itens-chave e equipamentos do Ato 1 (Demo MVP — Frente A, Issue #9) ---
	inventory.register_item_definition(ItemData.new({
		"item_id": "emily_letter",
		"display_name": "Carta Amassada de Emily",
		"description": "Bilhete de Emily Vance pedindo ajuda em Ashpine; menciona os caminhões da Hesperia.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "coop_keys",
		"display_name": "Chaves da Cooperativa - Arquivo",
		"description": "Molho de chaves entregue discretamente por Clara no The Rusty Lantern. Abre o Portão Norte.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "missing_persons_files",
		"display_name": "Fichas dos Desaparecidos",
		"description": "Pastas trancadas no armário 74-09-13 listando o Ciclo Clínico de 3 Dias e moradores sumidos — incluindo um Kowalski.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "rural_map",
		"display_name": "Mapa Rural de Ashpine",
		"description": "Mapa rasgado do arquivo da Cooperativa marcando a passagem Leste até a Trilha da Encosta / Minas Abandonadas (Distrito 4).",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "revolver_38",
		"display_name": "Revólver .38 do John",
		"description": "Arma de serviço guardada no porta-luvas do Sedã (inicia com 2 balas no tambor; +4 cartuchos extras na Delegacia).",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "ammo_38_cartridge",
		"display_name": "Cartucho .38",
		"description": "Munição escassa calibre .38 (2 balas no Sedã + 4 cartuchos extras na gaveta de apreensões da Delegacia).",
		"category": DungeonTypes.ItemCategory.MATERIAL,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "chewing_gum",
		"display_name": "Caixa de Chicletes",
		"description": "Ritual analógico de John (ex-fumante): alivia tensão leve (+5 Sanidade) sem apagar memória investigativa.",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": false,
		"restore_sanity": 5,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "coffee_cup",
		"display_name": "Café (2,5 Colheres de Açúcar)",
		"description": "Ritual de John no Motel/Bar com exatamente duas colheres e meia de açúcar: +8 Sanidade e +15 Stamina sem efeito Letes.",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": false,
		"restore_sanity": 8,
		"restore_stamina": 15,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "whiskey_flask",
		"display_name": "Uísque (Letes)",
		"description": "Anti-Phármakon: +15 Estabilidade imediata, mas apaga 1 conexão recente no Quadro de Dedução (efeito Letes).",
		"category": DungeonTypes.ItemCategory.CONSUMABLE,
		"usable_in_world": true,
		"usable_in_combat": false,
		"restore_sanity": 15,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "crowbar",
		"display_name": "Barra de Ferro Enferrujada",
		"description": "Alavanca pesada encontrada no Galpão da Cooperativa. Quebra postura e carapaça contundente.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "extraction_kit",
		"display_name": "Kit de Extração de Esporos",
		"description": "Seringa de vidro e frascos lacrados da Cooperativa para extração ativa de espécimes em alvo atordoado.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	inventory.register_item_definition(ItemData.new({
		"item_id": "golden_bough_filter",
		"display_name": "Filtro \"Ramo de Ouro\"",
		"description": "Filtro respiratório artesanal de malha, carvão mineral e tecido grosso vedado com Martha no Pinecrest Motel. Protege contra hiperoxigenação nas Minas.",
		"category": DungeonTypes.ItemCategory.KEY_ITEM,
		"usable_in_world": false,
		"usable_in_combat": false,
	}))

	# Receitas Phármakon oficiais + receitas retrocompatíveis do Ciclo 4.
	inventory.register_combine_recipe({
		"recipe_id": "craft_corrosive_serum",
		"item_a_id": "chitinous_ichor",
		"item_b_id": "battery_acid",
		"result_item_id": "corrosive_chitin_serum",
		"result_quantity": 1,
	})

	inventory.register_combine_recipe({
		"recipe_id": "craft_resonance_lure",
		"item_a_id": "conductive_mycelium",
		"item_b_id": "altered_hive_resin",
		"result_item_id": "resonance_lure",
		"result_quantity": 1,
	})

	inventory.register_combine_recipe({
		"recipe_id": "craft_lucid_tonic",
		"item_a_id": "nocturnal_flora",
		"item_b_id": "coffee_herbs",
		"result_item_id": "lucid_awakening_tonic",
		"result_quantity": 1,
	})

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
				{"item_id": "field_bandage", "weight": 20, "quantity": 1},
				{"item_id": "lucid_awakening_tonic", "weight": 20, "quantity": 1},
				{"item_id": "corrosive_chitin_serum", "weight": 20, "quantity": 1},
				{"item_id": "resonance_lure", "weight": 20, "quantity": 1},
				{"item_id": "battery_acid", "weight": 20, "quantity": 1},
			]
		DungeonTypes.RoomType.BOSS_LAIR:
			return [
				{"item_id": "corrosive_chitin_serum", "weight": 35, "quantity": 1},
				{"item_id": "lucid_awakening_tonic", "weight": 35, "quantity": 1},
				{"item_id": "rusty_valve_key", "weight": 30, "quantity": 1},
			]
		DungeonTypes.RoomType.DANGER_ZONE:
			return [
				{"item_id": "energy_ration", "weight": 30, "quantity": 1},
				{"item_id": "battery_acid", "weight": 25, "quantity": 1},
				{"item_id": "field_bandage", "weight": 25, "quantity": 1},
				{"item_id": "resonance_lure", "weight": 20, "quantity": 1},
			]
		_:
			return [
				{"item_id": "field_bandage", "weight": 30, "quantity": 1},
				{"item_id": "energy_ration", "weight": 25, "quantity": 1},
				{"item_id": "coffee_herbs", "weight": 25, "quantity": 1},
				{"item_id": "conductive_mycelium", "weight": 20, "quantity": 1},
			]
