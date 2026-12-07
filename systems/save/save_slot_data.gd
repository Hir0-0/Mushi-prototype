class_name SaveSlotData
extends RefCounted

## Estrutura serializável que representa o estado salvo em um slot específico (Schema v2).
##
## Princípio REA: valida os dados na fronteira de entrada (from_dict) usando SaveSchemaMigrator
## para migrar saves legados (v1 -> v2) de forma fail-closed antes de construir o objeto.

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


## Converte os dados do slot em um dicionário pronto para serialização JSON (Schema v2).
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
	}


## Valida, migra (v1 -> v2 quando aplicável) e reconstrói SaveSlotData a partir de um JSON.
## Retorna { "ok": bool, "error": String, "data": SaveSlotData }.
static func from_dict(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_PAYLOAD_TYPE")

	# 1) Migra payloads suportados (ex.: v1 -> v2) de forma fail-closed.
	var migration: Dictionary = SaveSchemaMigrator.migrate_to_latest(raw)
	if not bool(migration.get("ok", false)):
		return _fail(str(migration.get("error", "MIGRATION_FAILED")))

	var dict: Dictionary = migration["data"] as Dictionary

	# 2) Valida estritamente todos os campos base (v1) preservando códigos de erro do hardening 524c296.
	var base_check: Dictionary = SaveSchemaMigrator.validate_base_v1_fields(dict)
	if not bool(base_check.get("ok", false)):
		return _fail(str(base_check.get("error", "INVALID_BASE_PAYLOAD")))

	# 3) Valida estritamente os campos aditivos de v2 (fail-closed contra tipos corrompidos).
	var v2_required: Array[String] = ["skills", "clues", "deductions", "dialogue_flags"]
	for key: String in v2_required:
		if not dict.has(key):
			return _fail("MISSING_FIELD:" + key)

	var skills_parsed: Dictionary = _validate_skills_dict(dict["skills"])
	if not bool(skills_parsed["ok"]):
		return _fail(str(skills_parsed["error"]))

	var clues_parsed: Dictionary = _validate_string_array(dict["clues"], "INVALID_CLUES_PAYLOAD")
	if not bool(clues_parsed["ok"]):
		return _fail(str(clues_parsed["error"]))

	var deductions_parsed: Dictionary = _validate_string_array(dict["deductions"], "INVALID_DEDUCTIONS_PAYLOAD")
	if not bool(deductions_parsed["ok"]):
		return _fail(str(deductions_parsed["error"]))

	var flags_parsed: Dictionary = _validate_dialogue_flags(dict["dialogue_flags"])
	if not bool(flags_parsed["ok"]):
		return _fail(str(flags_parsed["error"]))

	# 4) Constrói o objeto tipado após todas as validações passarem.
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
	slot.skills = skills_parsed["data"] as Dictionary
	slot.clues = clues_parsed["data"] as Array[String]
	slot.deductions = deductions_parsed["data"] as Array[String]
	slot.dialogue_flags = flags_parsed["data"] as Dictionary

	return {
		"ok": true,
		"error": "",
		"data": slot,
	}


## Valida que skills é um Dictionary com chaves String não vazias e níveis inteiros finitos.
static func _validate_skills_dict(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_SKILLS_PAYLOAD")
	var src: Dictionary = raw as Dictionary
	var clean: Dictionary = {}
	for key_variant: Variant in src.keys():
		if not (key_variant is String) or (key_variant as String).is_empty():
			return _fail("INVALID_SKILLS_PAYLOAD")
		var val_variant: Variant = src[key_variant]
		if not SaveSchemaMigrator.is_integer_number(val_variant):
			return _fail("INVALID_SKILLS_PAYLOAD")
		clean[key_variant as String] = int(val_variant)
	return {"ok": true, "error": "", "data": clean}


## Valida que o campo é um Array contendo exclusivamente Strings não vazias.
static func _validate_string_array(raw: Variant, error_code: String) -> Dictionary:
	if not (raw is Array):
		return _fail(error_code)
	var src: Array = raw as Array
	var clean: Array[String] = []
	for item: Variant in src:
		if not (item is String) or (item as String).is_empty():
			return _fail(error_code)
		clean.append(item as String)
	return {"ok": true, "error": "", "data": clean}


## Valida que dialogue_flags possui chaves String não vazias e apenas valores primitivos
## (bool, número finito ou String — rejeitando null, Array e Dictionary).
static func _validate_dialogue_flags(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_DIALOGUE_FLAGS_PAYLOAD")
	var src: Dictionary = raw as Dictionary
	var clean: Dictionary = {}
	for key_variant: Variant in src.keys():
		if not (key_variant is String) or (key_variant as String).is_empty():
			return _fail("INVALID_DIALOGUE_FLAGS_PAYLOAD")
		var val_variant: Variant = src[key_variant]
		if not SaveSchemaMigrator.is_primitive_flag_value(val_variant):
			return _fail("INVALID_DIALOGUE_FLAGS_PAYLOAD")
		clean[key_variant as String] = val_variant
	return {"ok": true, "error": "", "data": clean}


static func _fail(error_code: String) -> Dictionary:
	return {
		"ok": false,
		"error": error_code,
		"data": null,
	}
