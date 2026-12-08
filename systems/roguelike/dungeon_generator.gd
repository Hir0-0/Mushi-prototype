class_name DungeonGenerator
extends RefCounted

## Gerador procedural determinístico de grafos metroidvania por seed (Ciclo 4).
##
## Princípios REA:
## - Usa RandomNumberGenerator local (zero mutação no RNG global) e ordenação determinística
##   de candidatos, garantindo que a mesma (seed, room_count) gere sempre exatamente o mesmo grafo.
## - Construção por spanning-tree + loops controlados garante 100% de conectividade,
##   verificada formalmente via BFS por verify_connectivity().

const DEFAULT_ROOM_COUNT: int = 6
const MIN_ROOM_COUNT: int = 4
const MAX_ROOM_COUNT: int = 20


## Gera um mapa procedural conexo de salas metroidvania.
## Retorna { "ok": bool, "error": String, "data": Dictionary }.
static func generate(seed_value: int, room_count: int = DEFAULT_ROOM_COUNT) -> Dictionary:
	# Causa raiz (fix): seed == 0 representa 'sem masmorra ativa' no Save v3 e seeds negativas são
	# rejeitadas por SaveSlotData._validate_roguelike_state(), quebrando o round-trip F5/F6.
	if seed_value < 1:
		return {
			"ok": false,
			"error": "INVALID_SEED",
			"data": null,
		}

	if room_count < MIN_ROOM_COUNT or room_count > MAX_ROOM_COUNT:
		return {
			"ok": false,
			"error": "INVALID_ROOM_COUNT",
			"data": null,
		}

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(seed_value)

	var rooms: Dictionary = {} # room_id -> Dictionary
	var grid_to_id: Dictionary = {} # Vector2i -> room_id
	var ordered_ids: Array[String] = []

	# 1) Origem segura sempre em (0, 0).
	var start_id: String = DungeonTypes.PROC_ROOM_PREFIX + "0"
	rooms[start_id] = _make_room_dict(start_id, 0, Vector2i.ZERO, DungeonTypes.RoomType.SAFE_HUB, seed_value)
	grid_to_id[Vector2i.ZERO] = start_id
	ordered_ids.append(start_id)

	# 2) Expansão incremental por spanning-tree (conectividade 100% garantida).
	for idx: int in range(1, room_count):
		var candidates: Array[Dictionary] = []
		for parent_id: String in ordered_ids:
			var parent_pos: Vector2i = rooms[parent_id]["grid_pos"] as Vector2i
			for dir_key: String in DungeonTypes.DIRECTION_KEYS:
				var next_pos: Vector2i = parent_pos + DungeonTypes.direction_key_to_offset(dir_key)
				if not grid_to_id.has(next_pos):
					candidates.append({
						"parent_id": parent_id,
						"dir_key": dir_key,
						"pos": next_pos,
					})

		if candidates.is_empty():
			return {
				"ok": false,
				"error": "GENERATION_EXHAUSTED",
				"data": null,
			}

		var chosen: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
		var new_id: String = DungeonTypes.PROC_ROOM_PREFIX + str(idx)
		var new_pos: Vector2i = chosen["pos"] as Vector2i
		var parent_id: String = str(chosen["parent_id"])
		var dir_key: String = str(chosen["dir_key"])
		var opp_key: String = DungeonTypes.opposite_direction_key(dir_key)

		rooms[new_id] = _make_room_dict(new_id, idx, new_pos, DungeonTypes.RoomType.EXPLORATION, seed_value)
		grid_to_id[new_pos] = new_id
		ordered_ids.append(new_id)

		# Liga aresta bidirecional simétrica.
		(rooms[parent_id]["exits"] as Dictionary)[dir_key] = new_id
		(rooms[new_id]["exits"] as Dictionary)[opp_key] = parent_id

	# 3) Segunda passada: adiciona até 2 atalhos/loops metroidvania entre salas adjacentes.
	var loop_budget: int = 2
	for room_id: String in ordered_ids:
		if loop_budget <= 0:
			break
		var pos: Vector2i = rooms[room_id]["grid_pos"] as Vector2i
		var exits: Dictionary = rooms[room_id]["exits"] as Dictionary
		for dir_key: String in DungeonTypes.DIRECTION_KEYS:
			if loop_budget <= 0:
				break
			if exits.has(dir_key):
				continue
			var neighbor_pos: Vector2i = pos + DungeonTypes.direction_key_to_offset(dir_key)
			if not grid_to_id.has(neighbor_pos):
				continue
			var neighbor_id: String = str(grid_to_id[neighbor_pos])
			if rng.randf() < 0.45:
				var opp_key: String = DungeonTypes.opposite_direction_key(dir_key)
				exits[dir_key] = neighbor_id
				(rooms[neighbor_id]["exits"] as Dictionary)[opp_key] = room_id
				loop_budget -= 1

	# 4) Calcula distâncias BFS a partir da origem e atribui tipos obrigatórios.
	var distances: Dictionary = _compute_bfs_distances(rooms, start_id)
	var farthest_id: String = ordered_ids[ordered_ids.size() - 1]
	var max_dist: int = -1
	for room_id: String in ordered_ids:
		if room_id == start_id:
			continue
		var d: int = int(distances.get(room_id, 0))
		if d > max_dist:
			max_dist = d
			farthest_id = room_id

	rooms[farthest_id]["room_type"] = DungeonTypes.RoomType.BOSS_LAIR
	rooms[farthest_id]["danger_level"] = 3

	var remaining: Array[String] = []
	for room_id: String in ordered_ids:
		if room_id != start_id and room_id != farthest_id:
			remaining.append(room_id)

	# Garante ao menos 1 LOOT_CHAMBER e 1 DANGER_ZONE determinísticos.
	if remaining.size() >= 1:
		var loot_idx: int = rng.randi_range(0, remaining.size() - 1)
		var loot_id: String = remaining[loot_idx]
		rooms[loot_id]["room_type"] = DungeonTypes.RoomType.LOOT_CHAMBER
		rooms[loot_id]["danger_level"] = 1
		remaining.remove_at(loot_idx)

	if remaining.size() >= 1:
		var danger_idx: int = rng.randi_range(0, remaining.size() - 1)
		var danger_id: String = remaining[danger_idx]
		rooms[danger_id]["room_type"] = DungeonTypes.RoomType.DANGER_ZONE
		rooms[danger_id]["danger_level"] = 2
		remaining.remove_at(danger_idx)

	for room_id: String in remaining:
		var roll: float = rng.randf()
		if roll < 0.4:
			rooms[room_id]["room_type"] = DungeonTypes.RoomType.DANGER_ZONE
			rooms[room_id]["danger_level"] = 2
		elif roll < 0.7:
			rooms[room_id]["room_type"] = DungeonTypes.RoomType.LOOT_CHAMBER
			rooms[room_id]["danger_level"] = 1
		else:
			rooms[room_id]["room_type"] = DungeonTypes.RoomType.EXPLORATION
			rooms[room_id]["danger_level"] = 1

	# Atualiza distância registrada em cada sala.
	for room_id: String in ordered_ids:
		rooms[room_id]["distance_from_start"] = int(distances.get(room_id, 0))

	var dungeon: Dictionary = {
		"seed": int(seed_value),
		"room_count": room_count,
		"start_room_id": start_id,
		"boss_room_id": farthest_id,
		"ordered_room_ids": ordered_ids,
		"rooms": rooms,
	}

	var check: Dictionary = verify_connectivity(dungeon)
	if not bool(check["ok"]):
		return {
			"ok": false,
			"error": str(check["error"]),
			"data": null,
		}

	return {
		"ok": true,
		"error": "",
		"data": dungeon,
	}


## Valida via BFS que 100% das salas são alcançáveis da origem e todas as saídas são simétricas.
static func verify_connectivity(dungeon: Dictionary) -> Dictionary:
	if not dungeon.has("rooms") or not (dungeon["rooms"] is Dictionary):
		return {"ok": false, "error": "INVALID_DUNGEON_ROOMS", "reachable": 0, "total": 0}

	var rooms: Dictionary = dungeon["rooms"] as Dictionary
	var start_id: String = str(dungeon.get("start_room_id", ""))
	if start_id.is_empty() or not rooms.has(start_id):
		return {"ok": false, "error": "MISSING_START_ROOM", "reachable": 0, "total": rooms.size()}

	# Valida simetria bidirecional de todas as saídas.
	for room_id_var: Variant in rooms.keys():
		var room_id: String = str(room_id_var)
		var exits: Dictionary = (rooms[room_id] as Dictionary).get("exits", {}) as Dictionary
		for dir_var: Variant in exits.keys():
			var dir_key: String = str(dir_var)
			var target_id: String = str(exits[dir_key])
			var opp_key: String = DungeonTypes.opposite_direction_key(dir_key)
			if not rooms.has(target_id) or opp_key.is_empty():
				return {"ok": false, "error": "BROKEN_EXIT_TARGET:" + room_id, "reachable": 0, "total": rooms.size()}
			var target_exits: Dictionary = (rooms[target_id] as Dictionary).get("exits", {}) as Dictionary
			if str(target_exits.get(opp_key, "")) != room_id:
				return {"ok": false, "error": "ASYMMETRIC_EXIT:" + room_id + "->" + target_id, "reachable": 0, "total": rooms.size()}

	var distances: Dictionary = _compute_bfs_distances(rooms, start_id)
	if distances.size() != rooms.size():
		return {
			"ok": false,
			"error": "DISCONNECTED_GRAPH",
			"reachable": distances.size(),
			"total": rooms.size(),
		}

	return {
		"ok": true,
		"error": "",
		"reachable": distances.size(),
		"total": rooms.size(),
	}


static func _compute_bfs_distances(rooms: Dictionary, start_id: String) -> Dictionary:
	var distances: Dictionary = {start_id: 0}
	var queue: Array[String] = [start_id]
	var head: int = 0

	while head < queue.size():
		var current: String = queue[head]
		head += 1
		var current_dist: int = int(distances[current])
		var exits: Dictionary = (rooms[current] as Dictionary).get("exits", {}) as Dictionary
		for dir_key: String in DungeonTypes.DIRECTION_KEYS:
			if not exits.has(dir_key):
				continue
			var neighbor: String = str(exits[dir_key])
			if rooms.has(neighbor) and not distances.has(neighbor):
				distances[neighbor] = current_dist + 1
				queue.append(neighbor)

	return distances


static func _make_room_dict(
	room_id: String,
	room_index: int,
	grid_pos: Vector2i,
	room_type: int,
	base_seed: int
) -> Dictionary:
	return {
		"room_id": room_id,
		"room_index": room_index,
		"grid_pos": grid_pos,
		"room_type": room_type,
		"danger_level": 0 if room_type == DungeonTypes.RoomType.SAFE_HUB else 1,
		"distance_from_start": 0,
		"exits": {},
		"loot_seed": int(base_seed) * 1009 + room_index * 97 + 17,
		"encounter_seed": int(base_seed) * 2027 + room_index * 131 + 31,
	}
