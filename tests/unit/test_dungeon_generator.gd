extends GutTest

## Testes unitários do gerador procedural metroidvania (DungeonGenerator):
## - Determinismo estrito por seed (mesma seed == grafos idênticos, seeds diferentes == distintos).
## - Conectividade 100% verificada por BFS e simetria bidirecional de saídas.
## - Presença garantida de SAFE_HUB, LOOT_CHAMBER, DANGER_ZONE e BOSS_LAIR.
## - Rejeição fail-closed de room_count inválido.


func test_generation_is_strictly_deterministic_by_seed() -> void:
	var run_a: Dictionary = DungeonGenerator.generate(1337, 8)
	var run_b: Dictionary = DungeonGenerator.generate(1337, 8)
	var run_other: Dictionary = DungeonGenerator.generate(9999, 8)

	assert_true(bool(run_a["ok"]))
	assert_true(bool(run_b["ok"]))
	assert_true(bool(run_other["ok"]))

	assert_eq(run_a["data"], run_b["data"], "A mesma seed deve gerar exatamente o mesmo grafo e tipos de sala.")
	assert_ne(run_a["data"]["rooms"], run_other["data"]["rooms"], "Seeds diferentes devem produzir layouts distintos.")


func test_connectivity_symmetry_and_required_room_types() -> void:
	for seed_val: int in [42, 4201, 77777]:
		var res: Dictionary = DungeonGenerator.generate(seed_val, 7)
		assert_true(bool(res["ok"]), "Seed %d deve gerar masmorra válida." % seed_val)
		var dungeon: Dictionary = res["data"] as Dictionary

		var conn: Dictionary = DungeonGenerator.verify_connectivity(dungeon)
		assert_true(bool(conn["ok"]), "Grafo da seed %d deve ser 100%% conexo e simétrico." % seed_val)
		assert_eq(int(conn["reachable"]), 7)
		assert_eq(int(conn["total"]), 7)

		var rooms: Dictionary = dungeon["rooms"] as Dictionary
		assert_eq(int(rooms["proc_room_0"]["room_type"]), DungeonTypes.RoomType.SAFE_HUB)

		var has_loot: bool = false
		var has_danger: bool = false
		var has_boss: bool = false
		for room_var: Variant in rooms.values():
			var rtype: int = int((room_var as Dictionary)["room_type"])
			if rtype == DungeonTypes.RoomType.LOOT_CHAMBER:
				has_loot = true
			elif rtype == DungeonTypes.RoomType.DANGER_ZONE:
				has_danger = true
			elif rtype == DungeonTypes.RoomType.BOSS_LAIR:
				has_boss = true

		assert_true(has_loot, "Masmorra deve conter ao menos 1 LOOT_CHAMBER.")
		assert_true(has_danger, "Masmorra deve conter ao menos 1 DANGER_ZONE.")
		assert_true(has_boss, "Masmorra deve conter 1 BOSS_LAIR na sala mais distante.")


func test_invalid_room_count_and_disconnected_graph_fail_closed() -> void:
	var too_small: Dictionary = DungeonGenerator.generate(100, 2)
	assert_false(bool(too_small["ok"]))
	assert_eq(too_small["error"], "INVALID_ROOM_COUNT")

	var too_large: Dictionary = DungeonGenerator.generate(100, 50)
	assert_false(bool(too_large["ok"]))
	assert_eq(too_large["error"], "INVALID_ROOM_COUNT")

	# Grafo manualmente desconexo deve ser detectado por verify_connectivity().
	var broken: Dictionary = {
		"start_room_id": "proc_room_0",
		"rooms": {
			"proc_room_0": {"exits": {}},
			"proc_room_1": {"exits": {}},
		},
	}
	var check: Dictionary = DungeonGenerator.verify_connectivity(broken)
	assert_false(bool(check["ok"]))
	assert_eq(check["error"], "DISCONNECTED_GRAPH")


func test_non_positive_seed_fails_closed() -> void:
	var zero_res: Dictionary = DungeonGenerator.generate(0, 6)
	assert_false(bool(zero_res["ok"]), "Seed 0 é reservada para 'sem masmorra ativa' no Save v3 e deve falhar.")
	assert_eq(zero_res["error"], "INVALID_SEED")

	var neg_res: Dictionary = DungeonGenerator.generate(-42, 6)
	assert_false(bool(neg_res["ok"]), "Seed negativa viola SaveSlotData._validate_roguelike_state() e deve falhar.")
	assert_eq(neg_res["error"], "INVALID_SEED")

