class_name SaveSchemaMigrator
extends RefCounted

## Pipeline dedicado de migração versionada de schema de save (v1 -> v2 -> v3 -> v4).
##
## Princípios REA aplicados:
## - Dono único da evolução de schema, sem poluir SaveManager ou UI.
## - Fail-closed: valida tipos estritos antes de promover qualquer versão e nunca faz downgrade.
## - Em Godot, JSON.parse() retorna inteiros como float (ex.: 1.0, 2.0, 4.0); por isso inteiros
##   são validados aceitando int ou float finito com parte fracionária zero (rejeitando 1.5, NaN, INF).
## - Confirmação #1 (Ciclo 5): saves legados v1/v2/v3 migram com default determinístico
##   MORNING Dia 1, Distrito 1 ativo, Distrito 6 CORRUPTED e locale "pt-BR".

const MIN_SUPPORTED_VERSION: int = 1
const TARGET_SCHEMA_VERSION: int = 4


## Retorna o estado padrão seguro de roguelike_state para saves sem masmorra ativa.
static func default_roguelike_state() -> Dictionary:
	return {
		"seed": 0,
		"room_count": DungeonGenerator.DEFAULT_ROOM_COUNT,
		"step_counter": 0,
		"visited_rooms": [],
		"looted_rooms": [],
		"cleared_rooms": [],
	}


## Retorna o estado padrão determinístico de world_state para migração v1/v2/v3 -> v4 (MORNING Dia 1).
static func default_world_state() -> Dictionary:
	var districts: Dictionary = {}
	var seeds: Dictionary = {}
	var seed_waves: Dictionary = {}
	for d_id: String in WorldTypes.DISTRICT_IDS:
		var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[d_id] as Dictionary
		var st: int = int(def["default_state"])
		districts[d_id] = st
		if st == WorldTypes.DistrictState.CORRUPTED and bool(def["has_procedural_zone"]):
			seeds[d_id] = int(def["base_seed"]) + 97
		else:
			seeds[d_id] = 0
		seed_waves[d_id] = 0

	return {
		"day_number": 1,
		"time_block": WorldTypes.TimeBlock.MORNING,
		"night_cycles_elapsed": 0,
		"act_number": 1,
		"active_district_id": WorldTypes.HUB_DISTRICT_ID,
		"districts": districts,
		"warning_started_night": {},
		"district_seeds": seeds,
		"district_seed_wave": seed_waves,
		"latest_am_bulletin_key": "dlg_radio_night1_intro",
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


## Executa o pipeline sequencial de migração (v1 -> v2 -> v3 -> v4) sem mutar a entrada.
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
			3:
				step_result = _migrate_v3_to_v4(working)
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

	if not (dict["skills"] is Dictionary):
		return _fail("INVALID_SKILLS_PAYLOAD")
	var skills_dict: Dictionary = dict["skills"] as Dictionary
	for sk_key: Variant in skills_dict.keys():
		if not (sk_key is String) or (sk_key as String).is_empty():
			return _fail("INVALID_SKILLS_PAYLOAD")
		if not is_integer_number(skills_dict[sk_key]):
			return _fail("INVALID_SKILLS_PAYLOAD")

	if not _is_non_empty_string_array(dict["clues"]):
		return _fail("INVALID_CLUES_PAYLOAD")
	if not _is_non_empty_string_array(dict["deductions"]):
		return _fail("INVALID_DEDUCTIONS_PAYLOAD")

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


## Valida estritamente os campos introduzidos na v3 (inventory e roguelike_state).
static func validate_v3_fields(dict: Dictionary) -> Dictionary:
	var v3_required: Array[String] = ["inventory", "roguelike_state"]
	for key: String in v3_required:
		if not dict.has(key):
			return _fail("MISSING_FIELD:" + key)

	if not (dict["inventory"] is Dictionary):
		return _fail("INVALID_INVENTORY_PAYLOAD")
	var inv_src: Dictionary = dict["inventory"] as Dictionary
	for k_var: Variant in inv_src.keys():
		if not (k_var is String) or (k_var as String).is_empty():
			return _fail("INVALID_INVENTORY_PAYLOAD")
		var qty_var: Variant = inv_src[k_var]
		if not is_integer_number(qty_var) or int(qty_var) < 1:
			return _fail("INVALID_INVENTORY_PAYLOAD")

	if not (dict["roguelike_state"] is Dictionary):
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	var rs: Dictionary = dict["roguelike_state"] as Dictionary
	var rs_req: Array[String] = ["seed", "step_counter", "visited_rooms", "looted_rooms", "cleared_rooms"]
	for req: String in rs_req:
		if not rs.has(req):
			return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	if not is_integer_number(rs["seed"]) or int(rs["seed"]) < 0:
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	if not is_integer_number(rs["step_counter"]) or int(rs["step_counter"]) < 0:
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	if rs.has("room_count") and (not is_integer_number(rs["room_count"]) or int(rs["room_count"]) < 0):
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")
	if not (
		_is_non_empty_string_array(rs["visited_rooms"])
		and _is_non_empty_string_array(rs["looted_rooms"])
		and _is_non_empty_string_array(rs["cleared_rooms"])
	):
		return _fail("INVALID_ROGUELIKE_STATE_PAYLOAD")

	return {"ok": true, "error": "", "data": dict}


## Valida estritamente um dicionário world_state (Ciclo 5 — Schema v4) retornando cópia tipada limpa.
static func validate_world_state_dict(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return _fail("INVALID_WORLD_STATE_PAYLOAD")

	var src: Dictionary = raw as Dictionary
	var required_keys: Array[String] = [
		"day_number",
		"time_block",
		"active_district_id",
		"districts",
	]
	for req: String in required_keys:
		if not src.has(req):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")

	if not is_integer_number(src["day_number"]) or int(src["day_number"]) < 1:
		return _fail("INVALID_WORLD_STATE_PAYLOAD")
	if not is_integer_number(src["time_block"]):
		return _fail("INVALID_WORLD_STATE_PAYLOAD")
	var block_val: int = int(src["time_block"])
	if not WorldTypes.is_valid_time_block(block_val):
		return _fail("INVALID_WORLD_STATE_PAYLOAD")

	var night_cycles: int = 0
	if src.has("night_cycles_elapsed"):
		if not is_integer_number(src["night_cycles_elapsed"]) or int(src["night_cycles_elapsed"]) < 0:
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		night_cycles = int(src["night_cycles_elapsed"])

	var act_val: int = 1
	if src.has("act_number"):
		if not is_integer_number(src["act_number"]) or int(src["act_number"]) < 1 or int(src["act_number"]) > 3:
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		act_val = int(src["act_number"])

	if not (src["active_district_id"] is String) or not WorldTypes.is_valid_district_id(src["active_district_id"] as String):
		return _fail("INVALID_WORLD_STATE_PAYLOAD")

	if not (src["districts"] is Dictionary):
		return _fail("INVALID_WORLD_STATE_PAYLOAD")
	var src_districts: Dictionary = src["districts"] as Dictionary
	var clean_districts: Dictionary = {}
	for d_id: String in WorldTypes.DISTRICT_IDS:
		if not src_districts.has(d_id):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		var st_var: Variant = src_districts[d_id]
		if not is_integer_number(st_var) or not WorldTypes.is_valid_district_state(int(st_var)):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		clean_districts[d_id] = int(st_var)
	# Rejeita chaves de distrito desconhecidas.
	for k_var: Variant in src_districts.keys():
		if not (k_var is String) or not WorldTypes.is_valid_district_id(k_var as String):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
	# Regra de domínio obrigatória: Distrito 6 nasce e permanece permanentemente CORRUPTED.
	if int(clean_districts[WorldTypes.CORE_DISTRICT_ID]) != WorldTypes.DistrictState.CORRUPTED:
		return _fail("INVALID_WORLD_STATE_CORE_DISTRICT")
	# Causa raiz (fix): no Ato 1, Distrito 1 (Hub) permanece obrigatoriamente NORMAL (LEVEL_DESIGN.md §2.2).
	if act_val == 1 and int(clean_districts[WorldTypes.HUB_DISTRICT_ID]) != WorldTypes.DistrictState.NORMAL:
		return _fail("INVALID_WORLD_STATE_HUB_ACT_1")

	var clean_warning: Dictionary = {}
	if src.has("warning_started_night"):
		if not (src["warning_started_night"] is Dictionary):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		var w_src: Dictionary = src["warning_started_night"] as Dictionary
		for wk: Variant in w_src.keys():
			if not (wk is String) or not WorldTypes.is_valid_district_id(wk as String):
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			if not is_integer_number(w_src[wk]) or int(w_src[wk]) < 0 or int(w_src[wk]) > night_cycles:
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			clean_warning[wk as String] = int(w_src[wk])

	var clean_seeds: Dictionary = {}
	if src.has("district_seeds"):
		if not (src["district_seeds"] is Dictionary):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		var s_src: Dictionary = src["district_seeds"] as Dictionary
		for sk: Variant in s_src.keys():
			if not (sk is String) or not WorldTypes.is_valid_district_id(sk as String):
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			if not is_integer_number(s_src[sk]) or int(s_src[sk]) < 0:
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			var seed_val: int = int(s_src[sk])
			var d_def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[sk as String] as Dictionary
			if seed_val > 0 and not bool(d_def["has_procedural_zone"]):
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			clean_seeds[sk as String] = seed_val
	else:
		clean_seeds = (default_world_state()["district_seeds"] as Dictionary).duplicate(true)

	var clean_waves: Dictionary = {}
	if src.has("district_seed_wave"):
		if not (src["district_seed_wave"] is Dictionary):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		var sw_src: Dictionary = src["district_seed_wave"] as Dictionary
		for swk: Variant in sw_src.keys():
			if not (swk is String) or not WorldTypes.is_valid_district_id(swk as String):
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			if not is_integer_number(sw_src[swk]) or int(sw_src[swk]) < 0:
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			clean_waves[swk as String] = int(sw_src[swk])
	else:
		clean_waves = (default_world_state()["district_seed_wave"] as Dictionary).duplicate(true)

	var am_key: String = "dlg_radio_night1_intro"
	if src.has("latest_am_bulletin_key"):
		if not (src["latest_am_bulletin_key"] is String) or (src["latest_am_bulletin_key"] as String).is_empty():
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		am_key = src["latest_am_bulletin_key"] as String

	# Campos opcionais do Canon v4 Patch 3 (100% retrocompatível com saves v1–v4 anteriores).
	var minutes_val: int = WorldClock.block_to_start_minutes(block_val)
	if src.has("minutes_in_day"):
		if (
			not is_integer_number(src["minutes_in_day"])
			or int(src["minutes_in_day"]) < 0
			or int(src["minutes_in_day"]) >= WorldClock.MINUTES_PER_DAY
		):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		minutes_val = int(src["minutes_in_day"])

	var clean_trust: Dictionary = {}
	for t_key: String in WorldStateManager.COMMUNITY_TRUST_KEYS:
		clean_trust[t_key] = WorldStateManager.DEFAULT_COMMUNITY_TRUST
	if src.has("community_trust"):
		if not (src["community_trust"] is Dictionary):
			return _fail("INVALID_WORLD_STATE_PAYLOAD")
		var ct_src: Dictionary = src["community_trust"] as Dictionary
		for ctk: Variant in ct_src.keys():
			if not (ctk is String) or not WorldStateManager.COMMUNITY_TRUST_KEYS.has(ctk as String):
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			if (
				not is_integer_number(ct_src[ctk])
				or int(ct_src[ctk]) < WorldStateManager.MIN_COMMUNITY_TRUST
				or int(ct_src[ctk]) > WorldStateManager.MAX_COMMUNITY_TRUST
			):
				return _fail("INVALID_WORLD_STATE_PAYLOAD")
			clean_trust[ctk as String] = int(ct_src[ctk])

	return {
		"ok": true,
		"error": "",
		"data": {
			"day_number": int(src["day_number"]),
			"time_block": block_val,
			"minutes_in_day": minutes_val,
			"night_cycles_elapsed": night_cycles,
			"act_number": act_val,
			"active_district_id": src["active_district_id"] as String,
			"districts": clean_districts,
			"warning_started_night": clean_warning,
			"district_seeds": clean_seeds,
			"district_seed_wave": clean_waves,
			"latest_am_bulletin_key": am_key,
			"community_trust": clean_trust,
		},
	}


## Valida estritamente os campos introduzidos na v4 (locale e world_state).
static func validate_v4_fields(dict: Dictionary) -> Dictionary:
	var v4_required: Array[String] = ["locale", "world_state"]
	for key: String in v4_required:
		if not dict.has(key):
			return _fail("MISSING_FIELD:" + key)

	if not (dict["locale"] is String) or not LocalizationManager.is_supported_locale(dict["locale"] as String):
		return _fail("INVALID_LOCALE_PAYLOAD")

	var ws_res: Dictionary = validate_world_state_dict(dict["world_state"])
	if not bool(ws_res.get("ok", false)):
		return ws_res

	return {
		"ok": true,
		"error": "",
		"data": {
			"locale": dict["locale"] as String,
			"world_state": ws_res["data"],
		},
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
	return {"ok": true, "error": "", "data": migrated}


## Passo de migração v2 -> v3 (Ciclo 4).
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
	return {"ok": true, "error": "", "data": migrated}


## Passo de migração v3 -> v4 (Ciclo 5): valida v1 + v2 + v3 antes de promover e injeta
## locale = "pt-BR" + world_state padrão determinístico (MORNING Dia 1).
static func _migrate_v3_to_v4(payload_v3: Dictionary) -> Dictionary:
	var base_check: Dictionary = validate_base_v1_fields(payload_v3)
	if not bool(base_check.get("ok", false)):
		return base_check

	var v2_check: Dictionary = validate_v2_fields(payload_v3)
	if not bool(v2_check.get("ok", false)):
		return v2_check

	var v3_check: Dictionary = validate_v3_fields(payload_v3)
	if not bool(v3_check.get("ok", false)):
		return v3_check

	var migrated: Dictionary = payload_v3.duplicate(true)
	if not migrated.has("locale"):
		migrated["locale"] = LocalizationManager.DEFAULT_LOCALE
	if not migrated.has("world_state"):
		migrated["world_state"] = default_world_state()

	migrated["schema_version"] = 4
	return {"ok": true, "error": "", "data": migrated}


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
