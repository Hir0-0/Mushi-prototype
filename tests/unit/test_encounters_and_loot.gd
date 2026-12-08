extends GutTest

## Testes unitários do EncounterDirector e LootTable (determinismo por seed + compatibilidade CombatManager).


func test_encounter_director_is_deterministic_respects_safe_hub_and_cooldown() -> void:
	var dungeon: Dictionary = DungeonGenerator.generate(4201, 6)["data"] as Dictionary
	var rooms: Dictionary = dungeon["rooms"] as Dictionary
	var safe_room: Dictionary = rooms["proc_room_0"] as Dictionary
	var boss_room: Dictionary = rooms[str(dungeon["boss_room_id"])] as Dictionary

	var dir_a: EncounterDirector = EncounterDirector.new(1)
	var dir_b: EncounterDirector = EncounterDirector.new(1)

	# SAFE_HUB nunca dispara encontro.
	var safe_res: Dictionary = dir_a.evaluate_room_entry(safe_room, 4201, 1)
	assert_false(bool(safe_res["triggered"]))
	assert_eq(safe_res["reason"], "SAFE_HUB")

	# BOSS_LAIR sempre dispara na primeira entrada com inimigos compatíveis com CombatManager.
	var boss_res_a: Dictionary = dir_a.evaluate_room_entry(boss_room, 4201, 2, false)
	var boss_res_b: Dictionary = dir_b.evaluate_room_entry(boss_room, 4201, 2, false)
	assert_true(bool(boss_res_a["triggered"]))
	assert_eq(boss_res_a["encounter_id"], boss_res_b["encounter_id"])
	var enemies: Array[CombatEnemy] = boss_res_a["enemies"] as Array[CombatEnemy]
	assert_eq(enemies.size(), 2)

	var stats: PlayerStats = PlayerStats.new()
	var combat: CombatManager = CombatManager.new()
	assert_true(bool(combat.start_combat(stats, enemies)["ok"]), "Inimigos gerados devem iniciar combate válido.")

	# Logo após um encontro, cooldown_steps = 1 bloqueia encontro consecutivo imediato em sala comum.
	var danger_room: Dictionary = {"room_id": "proc_room_2", "room_type": DungeonTypes.RoomType.DANGER_ZONE, "encounter_seed": 99}
	var blocked_by_cd: Dictionary = dir_a.evaluate_room_entry(danger_room, 4201, 3, false)
	assert_false(bool(blocked_by_cd["triggered"]))
	assert_eq(blocked_by_cd["reason"], "COOLDOWN_ACTIVE")

	# Boss já limpo não dispara encontro novamente.
	var boss_again: Dictionary = dir_a.evaluate_room_entry(boss_room, 4201, 4, true)
	assert_false(bool(boss_again["triggered"]))
	assert_eq(boss_again["reason"], "BOSS_ALREADY_CLEARED")


func test_loot_table_is_deterministic_and_produces_registered_items() -> void:
	var drops_a: Array[Dictionary] = LootTable.roll_room_loot(DungeonTypes.RoomType.LOOT_CHAMBER, 5555, 3)
	var drops_b: Array[Dictionary] = LootTable.roll_room_loot(DungeonTypes.RoomType.LOOT_CHAMBER, 5555, 3)
	assert_eq(drops_a.size(), 3)
	assert_eq(drops_a, drops_b, "Mesmo (room_type, loot_seed, count) deve gerar exatamente o mesmo loot.")

	var inv: InventoryManager = InventoryManager.new()
	LootTable.populate_default_catalog(inv)
	for entry: Dictionary in drops_a:
		assert_true(
			bool(inv.add_item(str(entry["item_id"]), int(entry["quantity"]))["ok"]),
			"Todo item gerado pela LootTable deve existir no catálogo do InventoryManager."
		)
