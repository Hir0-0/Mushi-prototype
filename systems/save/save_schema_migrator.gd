class_name SaveSchemaMigrator
extends RefCounted

## Pipeline dedicado de migração versionada de schema de save (v1 -> v2 -> v3).
##
## Princípios REA aplicados:
## - Dono único da evolução de schema, sem poluir SaveManager ou UI.
## - Fail-closed: valida tipos estritos antes de promover qualquer versão e nunca faz downgrade.
## - Em Godot, JSON.parse() retorna inteiros como float (ex.: 1.0, 2.0, 3.0); por isso inteiros
##   são validados aceitando int ou float finito com parte fracionária zero (rejeitando 1.5, NaN, INF).

const MIN_SUPPORTED_VERSION: int = 1
const TARGET_SCHEMA_VERSION: int = 3


## Retorna o estado padrão seguro de roguelike_state para saves v3 sem masmorra ativa.
static func default_roguelike_state() -> Dictionary:
	return {
		"seed": 0,
		"room_count": DungeonGenerator.DEFAULT_ROOM_COUNT,
		"step_counter": 0,
		"visited_rooms": [],
		"looted_rooms": [],
		"cleared_rooms": [],
	}


## Valida se um valor vindo de JSON representa um número inteiro finito (int ou float exato).
static func is_integer_number(value: Variant) -> bool:
	if value is int:
		return true
	if value is float:
		var num: float = value as float
		return is_finite(num) and is_equal_approx(num, floor(num))
	return false


## Valida se um valor representa um número finito (int ou float finito, rejeitando NaN/INF).
static func is_finite_number(value: Variant) -> bool:
	if value is int:
		return true
	if value is float:
		return is_finite(value as float)
	return false


## Valida tipos primitivos permitidos para flags narrativas (bool, número finito ou String).
static func is_primitive_flag_value(value: Variant) -> bool:
	return (value is bool) or (value is String) or is_finite_number(value)


## Executa o pipeline sequencial de migração (v1 -> v2 -> v3) sem mutar a entrada.
## Retorna { "ok": bool, "error": String, "data": Dictionary, "migrated_from": int }.
static func migrate_to_latest(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_PAYLOAD_TYPE")

	var dict: Dictionary = raw as Dictionary
	if not dict.has("schema_version"):
		return _fail("MISSING_FIELD:schema_version")

	if not is_integer_number(dict["schema_version"]):
		return _fail("INVALID_SCHEMA_VERSION")

	var original_version: int = int(dict["schema_version"])
	if original_version < MIN_SUPPORTED_VERSION or original_version > TARGET_SCHEMA_VERSION:
		return _fail("UNSUPPORTED_SCHEMA_VERSION:" + str(original_version))

	# Trabalha em cópia profunda para nunca alterar o payload original do chamador.
	var working: Dictionary = dict.duplicate(true)
	var current_version: int = original_version

	while current_version < TARGET_SCHEMA_VERSION:
		var step_result: Dictionary = {}
		match current_version:
			1:
				step_result = _migrate_v1_to_v2(working)
			2:
				step_result = _migrate_v2_to_v3(working)
			_:
				return _fail("MISSING_MIGRATOR_FOR_VERSION:" + str(current_version))

		if not bool(step_result.get("ok", false)):
			return step_result

		working = step_result["data"] as Dictionary
		current_version = int(working["schema_version"])

	return {
		"ok": true,
		"error": "",
		"data": working,
		"migrated_from": original_version,
	}


## Valida os campos base de v1 com tipos estritos (preservando códigos de erro do hardening 524c296).
static func validate_base_v1_fields(dict: Dictionary) -> Dictionary:
	var required_keys: Array[String] = [
		"schema_version",
		"slot_id",
		"scene_id",
		"player_position",
		"stats",
	]
	for key: String in required_keys:
		if not dict.has(key):
			return _fail("MISSING_FIELD:" + key)

	if not is_integer_number(dict["slot_id"]) or int(dict["slot_id"]) < 1:
		return _fail("INVALID_SLOT_ID")

	if dict.has("saved_at_unix") and not is_finite_number(dict["saved_at_unix"]):
		return _fail("INVALID_TIMESTAMP")

	if not (dict["scene_id"] is String) or (dict["scene_id"] as String).is_empty():
		return _fail("INVALID_SCENE_ID")

	var pos_raw: Variant = dict["player_position"]
	if not (pos_raw is Dictionary):
		return _fail("INVALID_PLAYER_POSITION")
	var pos_dict: Dictionary = pos_raw as Dictionary
	if not (pos_dict.has("x") and pos_dict.has("y") and pos_dict.has("z")):
		return _fail("INCOMPLETE_PLAYER_POSITION")
	if not (is_finite_number(pos_dict["x"]) and is_finite_number(pos_dict["y"]) and is_finite_number(pos_dict["z"])):
		return _fail("INVALID_PLAYER_POSITION_COORDS")

	if not (dict["stats"] is Dictionary):
		return _fail("INVALID_STATS_PAYLOAD")

	return {
		"ok": true,
		"error": "",
		"data": dict,
	}


## Valida estritamente os campos introduzidos na v2 (skills, clues, deductions, dialogue_flags).
static func validate_v2_fields(dict: Dictionary) -> Dictionary:
	var v2_required: Array[String] = ["skills", "clues", "deductions", "dialogue_flags"]
	for key: String in v2_required:
		if not dict.has(key):
			return _fail("MISSING_FIELD:" + key)

	# skills: Dictionary com chaves String não vazias e níveis inteiros finitos.
	if not (dict["skills"] is Dictionary):
		return _fail("INVALID_SKILLS_PAYLOAD")
	var skills_dict: Dictionary = dict["skills"] as Dictionary
	for sk_key: Variant in skills_dict.keys():
		if not (sk_key is String) or (sk_key as String).is_empty():
			return _fail("INVALID_SKILLS_PAYLOAD")
		if not is_integer_number(skills_dict[sk_key]):
			return _fail("INVALID_SKILLS_PAYLOAD")

	# clues e deductions: Array apenas de Strings não vazias.
	if not _is_non_empty_string_array(dict["clues"]):
		return _fail("INVALID_CLUES_PAYLOAD")
	if not _is_non_empty_string_array(dict["deductions"]):
		return _fail("INVALID_DEDUCTIONS_PAYLOAD")

	# dialogue_flags: Dictionary com chaves String não vazias e apenas valores primitivos.
	if not (dict["dialogue_flags"] is Dictionary):
		return _fail("INVALID_DIALOGUE_FLAGS_PAYLOAD")
	var flags_dict: Dictionary = dict["dialogue_flags"] as Dictionary
	for f_key: Variant in flags_dict.keys():
		if not (f_key is String) or (f_key as String).is_empty():
			return _fail("INVALID_DIALOGUE_FLAGS_PAYLOAD")
		if not is_primitive_flag_value(flags_dict[f_key]):
			return _fail("INVALID_DIALOGUE_FLAGS_PAYLOAD")

	return {
		"ok": true,
		"error": "",
		"data": dict,
	}


## Passo de migração v1 -> v2 (preserva comportamento integral da Issue #5).
static func _migrate_v1_to_v2(payload_v1: Dictionary) -> Dictionary:
	var base_check: Dictionary = validate_base_v1_fields(payload_v1)
	if not bool(base_check.get("ok", false)):
		return base_check

	var migrated: Dictionary = payload_v1.duplicate(true)
	if not migrated.has("skills"):
		migrated["skills"] = {}
	if not migrated.has("clues"):
		migrated["clues"] = []
	if not migrated.has("deductions"):
		migrated["deductions"] = []
	if not migrated.has("dialogue_flags"):
		migrated["dialogue_flags"] = {}

	migrated["schema_version"] = 2
	return {
		"ok": true,
		"error": "",
		"data": migrated,
	}


## Passo de migração v2 -> v3 (Ciclo 4):
## Valida integralmente v1 + v2 antes de promover e injeta defaults seguros para inventory e roguelike_state.
static func _migrate_v2_to_v3(payload_v2: Dictionary) -> Dictionary:
	var base_check: Dictionary = validate_base_v1_fields(payload_v2)
	if not bool(base_check.get("ok", false)):
		return base_check

	var v2_check: Dictionary = validate_v2_fields(payload_v2)
	if not bool(v2_check.get("ok", false)):
		return v2_check

	var migrated: Dictionary = payload_v2.duplicate(true)
	if not migrated.has("inventory"):
		migrated["inventory"] = {}
	if not migrated.has("roguelike_state"):
		migrated["roguelike_state"] = default_roguelike_state()

	migrated["schema_version"] = 3
	return {
		"ok": true,
		"error": "",
		"data": migrated,
	}


static func _is_non_empty_string_array(raw: Variant) -> bool:
	if not (raw is Array):
		return false
	for item: Variant in (raw as Array):
		if not (item is String) or (item as String).is_empty():
			return false
	return true


static func _fail(error_code: String) -> Dictionary:
	return {
		"ok": false,
		"error": error_code,
		"data": {},
		"migrated_from": 0,
	}
