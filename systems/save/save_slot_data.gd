class_name SaveSlotData
extends RefCounted

## Estrutura serializável que representa o estado salvo em um slot específico (Schema v4).
##
## Princípio REA: valida os dados na fronteira de entrada (from_dict) usando SaveSchemaMigrator
## para migrar saves legados (v1 -> v2 -> v3 -> v4) de forma fail-closed antes de construir o objeto.

const CURRENT_SCHEMA_VERSION: int = SaveSchemaMigrator.TARGET_SCHEMA_VERSION

var schema_version: int = CURRENT_SCHEMA_VERSION
var slot_id: int = 1
var saved_at_unix: int = 0
var scene_id: String = "test_room"
var player_position: Vector3 = Vector3.ZERO
var stats: Dictionary = {}

# Campos aditivos do Schema v2 (Ciclo 3 — Investigação, 12 skills e diálogos).
var skills: Dictionary = {}
var clues: Array[String] = []
var deductions: Array[String] = []
var dialogue_flags: Dictionary = {}

# Campos aditivos do Schema v3 (Ciclo 4 — Inventário persistente e estado procedural).
var inventory: Dictionary = {}
var roguelike_state: Dictionary = SaveSchemaMigrator.default_roguelike_state()

# Campos aditivos do Schema v4 (Ciclo 5 — Estados do Mundo e Idioma ativo).
var locale: String = LocalizationManager.DEFAULT_LOCALE
var world_state: Dictionary = SaveSchemaMigrator.default_world_state()


## Converte os dados do slot em um dicionário pronto para serialização JSON (Schema v4).
func to_dict() -> Dictionary:
	return {
		"schema_version": schema_version,
		"slot_id": slot_id,
		"saved_at_unix": saved_at_unix,
		"scene_id": scene_id,
		"player_position": {
			"x": player_position.x,
			"y": player_position.y,
			"z": player_position.z,
		},
		"stats": stats.duplicate(true),
		"skills": skills.duplicate(true),
		"clues": clues.duplicate(),
		"deductions": deductions.duplicate(),
		"dialogue_flags": dialogue_flags.duplicate(true),
		"inventory": inventory.duplicate(true),
		"roguelike_state": roguelike_state.duplicate(true),
		"locale": locale,
		"world_state": world_state.duplicate(true),
	}


## Valida, migra (v1 -> v2 -> v3 -> v4 quando aplicável) e reconstrói SaveSlotData a partir de um JSON.
## Retorna { "ok": bool, "error": String, "data": SaveSlotData }.
static func from_dict(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_PAYLOAD_TYPE")

	# 1) Migra payloads suportados (v1 -> v2 -> v3 -> v4) de forma fail-closed.
	var migration: Dictionary = SaveSchemaMigrator.migrate_to_latest(raw)
	if not bool(migration.get("ok", false)):
		return _fail(str(migration.get("error", "MIGRATION_FAILED")))

	var dict: Dictionary = migration["data"] as Dictionary

	# 2) Valida estritamente todos os campos base (v1) e de investigação (v2).
	var base_check: Dictionary = SaveSchemaMigrator.validate_base_v1_fields(dict)
	if not bool(base_check.get("ok", false)):
		return _fail(str(base_check.get("error", "INVALID_BASE_PAYLOAD")))

	var v2_check: Dictionary = SaveSchemaMigrator.validate_v2_fields(dict)
	if not bool(v2_check.get("ok", false)):
		return _fail(str(v2_check.get("error", "INVALID_V2_PAYLOAD")))

	# 3) Valida estritamente os campos aditivos de v3 (inventory e roguelike_state).
	var v3_required: Array[String] = ["inventory", "roguelike_state"]
	for key: String in v3_required:
		if not dict.has(key):
			return _fail("MISSING_FIELD:" + key)

	var inv_parsed: Dictionary = _validate_inventory(dict["inventory"])
	if not bool(inv_parsed["ok"]):
		return _fail(str(inv_parsed["error"]))

	var rogue_parsed: Dictionary = _validate_roguelike_state(dict["roguelike_state"])
	if not bool(rogue_parsed["ok"]):
		return _fail(str(rogue_parsed["error"]))

	# 4) Valida estritamente os campos aditivos de v4 (locale e world_state).
	var v4_check: Dictionary = SaveSchemaMigrator.validate_v4_fields(dict)
	if not bool(v4_check.get("ok", false)):
		return _fail(str(v4_check.get("error", "INVALID_V4_PAYLOAD")))
	var v4_data: Dictionary = v4_check["data"] as Dictionary

	# 5) Constrói o objeto tipado após 100% das validações passarem.
	var pos_dict: Dictionary = dict["player_position"] as Dictionary
	var slot: SaveSlotData = SaveSlotData.new()
	slot.schema_version = int(dict["schema_version"])
	slot.slot_id = int(dict["slot_id"])
	slot.saved_at_unix = int(dict.get("saved_at_unix", 0))
	slot.scene_id = dict["scene_id"] as String
	slot.player_position = Vector3(
		float(pos_dict["x"]),
		float(pos_dict["y"]),
		float(pos_dict["z"])
	)
	slot.stats = (dict["stats"] as Dictionary).duplicate(true)
	slot.skills = _copy_int_dict(dict["skills"] as Dictionary)
	slot.clues = _copy_string_array(dict["clues"] as Array)
	slot.deductions = _copy_string_array(dict["deductions"] as Array)
	slot.dialogue_flags = (dict["dialogue_flags"] as Dictionary).duplicate(true)
	slot.inventory = inv_parsed["data"] as Dictionary
	slot.roguelike_state = rogue_parsed["data"] as Dictionary
	slot.locale = str(v4_data["locale"])
	slot.world_state = (v4_data["world_state"] as Dictionary).duplicate(true)

	return {
		"ok": true,
		"error": "",
		"data": slot,
	}


## Valida inventory: chaves String não vazias e quantidades inteiras finitas >= 1.
static func _validate_inventory(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_INVENTORY_PAYLOAD")
	var src: Dictionary = raw as Dictionary
	var clean: Dictionary = {}
	for key_var: Variant in src.keys():
		if not (key_var is String) or (key_var as String).is_empty():
			return _fail("INVALID_INVENTORY_PAYLOAD")
		var qty_var: Variant = src[key_var]
		if not SaveSchemaMigrator.is_integer_number(qty_var) or int(qty_var) < 1:
			return _fail("INVALID_INVENTORY_PAYLOAD")
		clean[key_var as String] = int(qty_var)
	return {"ok": true, "error": "", "data": clean}


## Valida roguelike_state: seed >= 0, step_counter >= 0, room_count opcional >= 0,
## e arrays de salas visitadas/saqueadas/limpas contendo apenas Strings não vazias.
static func _validate_roguelike_state(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	var src: Dictionary = raw as Dictionary
	var required_fields: Array[String] = [
		"seed",
		"step_counter",
		"visited_rooms",
		"looted_rooms",
		"cleared_rooms",
	]
	for req: String in required_fields:
		if not src.has(req):
			return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")

	if not SaveSchemaMigrator.is_integer_number(src["seed"]) or int(src["seed"]) < 0:
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	if not SaveSchemaMigrator.is_integer_number(src["step_counter"]) or int(src["step_counter"]) < 0:
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")

	var room_count: int = DungeonGenerator.DEFAULT_ROOM_COUNT
	if src.has("room_count"):
		if not SaveSchemaMigrator.is_integer_number(src["room_count"]) or int(src["room_count"]) < 0:
			return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
		room_count = int(src["room_count"])

	var visited: Dictionary = _parse_string_array(src["visited_rooms"])
	var looted: Dictionary = _parse_string_array(src["looted_rooms"])
	var cleared: Dictionary = _parse_string_array(src["cleared_rooms"])
	if not (bool(visited["ok"]) and bool(looted["ok"]) and bool(cleared["ok"])):
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")

	return {
		"ok": true,
		"error": "",
		"data": {
			"seed": int(src["seed"]),
			"room_count": room_count,
			"step_counter": int(src["step_counter"]),
			"visited_rooms": visited["data"],
			"looted_rooms": looted["data"],
			"cleared_rooms": cleared["data"],
		},
	}


static func _parse_string_array(raw: Variant) -> Dictionary:
	if not (raw is Array):
		return {"ok": false, "data": []}
	var clean: Array[String] = []
	for item: Variant in (raw as Array):
		if not (item is String) or (item as String).is_empty():
			return {"ok": false, "data": []}
		clean.append(item as String)
	return {"ok": true, "data": clean}


static func _copy_int_dict(src: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in src.keys():
		out[str(k)] = int(src[k])
	return out


static func _copy_string_array(src: Array) -> Array[String]:
	var out: Array[String] = []
	for item: Variant in src:
		out.append(str(item))
	return out


static func _fail(error_code: String) -> Dictionary:
	return {
		"ok": false,
		"error": error_code,
		"data": null,
	}
