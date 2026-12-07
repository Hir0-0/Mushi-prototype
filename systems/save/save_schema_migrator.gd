class_name SaveSchemaMigrator
extends RefCounted

## Pipeline dedicado de migração versionada de schema de save (Issue #5).
##
## Princípios REA aplicados:
## - Dono único da evolução de schema (v1 -> v2 -> ...), sem poluir SaveManager ou UI.
## - Fail-closed: valida tipos estritos antes de promover qualquer versão e nunca faz downgrade.
## - Em Godot, JSON.parse() retorna inteiros como float (ex.: 1.0); por isso inteiros são
##   validados aceitando int ou float finito com parte fracionária zero (rejeitando 1.5, NaN, INF).

const MIN_SUPPORTED_VERSION: int = 1
const TARGET_SCHEMA_VERSION: int = 2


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


## Executa o pipeline sequencial de migração até TARGET_SCHEMA_VERSION sem mutar a entrada.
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


## Passo de migração v1 -> v2:
## Garante que o payload v1 é íntegro antes de promover a versão e injeta defaults seguros
## para os novos campos de investigação/diálogo (skills, clues, deductions, dialogue_flags).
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


static func _fail(error_code: String) -> Dictionary:
	return {
		"ok": false,
		"error": error_code,
		"data": {},
		"migrated_from": 0,
	}
