extends GutTest

## Testes unitários do pipeline fail-closed de migração de schema v1 -> v2 (Issue #5).
## Cobre:
## - Migração de JSON v1 real (onde JSON.parse retorna inteiros como float 1.0) para v2.
## - Validação estrita fail-closed de schema_version (rejeita 1.5, NaN, INF, 0, 99, null).
## - Validação estrita de campos v2 (skills inteiros, clues/deductions strings, dialogue_flags primitivos).
## - Round-trip v2 e migração persistida via SaveManager.migrate_slot_on_disk().

const TEST_SAVE_DIR: String = "user://gut_test_save_migration"

var _save_manager: SaveManager = null


func before_each() -> void:
	_save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_dir()


func after_each() -> void:
	_clean_dir()


func test_v1_json_file_migrates_cleanly_to_v2_on_load_and_on_disk() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_SAVE_DIR))
	var path: String = _save_manager.get_slot_path(1)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	# JSON v1 típico salvo no Ciclo 1/2 (sem skills, clues, deductions ou dialogue_flags).
	file.store_string(
		'{"schema_version":1,"slot_id":1,"saved_at_unix":1700000000,"scene_id":"secondary_room","player_position":{"x":2.5,"y":0.1,"z":-1.25},"stats":{"hp":75,"max_hp":100,"stamina":80,"max_stamina":100,"sanity":65,"max_sanity":100,"ap":3,"max_ap":4}}'
	)
	file.close()

	var loaded: Dictionary = _save_manager.load_slot(1)
	assert_true(bool(loaded["ok"]), "Save v1 válido deve migrar automaticamente para v2.")
	var data: SaveSlotData = loaded["data"] as SaveSlotData
	assert_eq(data.schema_version, 2)
	assert_eq(data.scene_id, "secondary_room")
	assert_almost_eq(data.player_position.x, 2.5, 0.001)
	assert_eq(int(data.stats["hp"]), 75)
	assert_eq(data.skills.size(), 0)
	assert_eq(data.clues.size(), 0)
	assert_eq(data.deductions.size(), 0)
	assert_eq(data.dialogue_flags.size(), 0)

	# Migração explícita em disco regrava o arquivo com schema_version = 2.
	var migrated_disk: Dictionary = _save_manager.migrate_slot_on_disk(1)
	assert_true(bool(migrated_disk["ok"]))
	var verify_file: FileAccess = FileAccess.open(path, FileAccess.READ)
	var raw_after: String = verify_file.get_as_text()
	verify_file.close()
	assert_string_contains(raw_after, '"schema_version": 2')


func test_migrator_rejects_fractional_nan_inf_future_and_corrupted_v1_payloads() -> void:
	# Versão fracionária (1.5), NaN, INF e versão futura (99) devem falhar explicitamente.
	var base: Dictionary = {
		"schema_version": 1,
		"slot_id": 1,
		"scene_id": "test_room",
		"player_position": {"x": 0.0, "y": 0.0, "z": 0.0},
		"stats": {},
	}

	var frac: Dictionary = base.duplicate(true)
	frac["schema_version"] = 1.5
	assert_eq(SaveSlotData.from_dict(frac)["error"], "INVALID_SCHEMA_VERSION")

	var nan_ver: Dictionary = base.duplicate(true)
	nan_ver["schema_version"] = NAN
	assert_eq(SaveSlotData.from_dict(nan_ver)["error"], "INVALID_SCHEMA_VERSION")

	var inf_ver: Dictionary = base.duplicate(true)
	inf_ver["schema_version"] = INF
	assert_eq(SaveSlotData.from_dict(inf_ver)["error"], "INVALID_SCHEMA_VERSION")

	var future: Dictionary = base.duplicate(true)
	future["schema_version"] = 99
	assert_eq(SaveSlotData.from_dict(future)["error"], "UNSUPPORTED_SCHEMA_VERSION:99")

	# Float exato 1.0 (como retornado por JSON.parse) deve ser aceito normalmente.
	var json_float_one: Dictionary = base.duplicate(true)
	json_float_one["schema_version"] = 1.0
	json_float_one["slot_id"] = 1.0
	assert_true(bool(SaveSlotData.from_dict(json_float_one)["ok"]))

	# Payload v1 com coordenada nula deve falhar antes de promover para v2.
	var bad_v1: Dictionary = base.duplicate(true)
	bad_v1["player_position"] = {"x": null, "y": 0.0, "z": 0.0}
	var bad_res: Dictionary = SaveSlotData.from_dict(bad_v1)
	assert_false(bool(bad_res["ok"]))
	assert_eq(bad_res["error"], "INVALID_PLAYER_POSITION_COORDS")


func test_v2_strict_validation_for_skills_clues_deductions_and_dialogue_flags() -> void:
	var valid_v2: Dictionary = {
		"schema_version": 2.0,
		"slot_id": 2.0,
		"saved_at_unix": 1700000100.0,
		"scene_id": "test_room",
		"player_position": {"x": 1.0, "y": 0.1, "z": 2.0},
		"stats": {"hp": 90},
		"skills": {"logic": 5.0, "empathy": 4},
		"clues": ["mycelium_sample", "torn_note"],
		"deductions": ["thermal_vulnerability"],
		"dialogue_flags": {"survivor_cooperated": true, "attempts": 2.0, "tone": "calm"},
	}
	var parsed: Dictionary = SaveSlotData.from_dict(valid_v2)
	assert_true(bool(parsed["ok"]), "Payload v2 válido com floats inteiros do JSON deve passar.")

	# Skill com float fracionário (3.5) deve falhar.
	var bad_skill: Dictionary = valid_v2.duplicate(true)
	bad_skill["skills"] = {"logic": 3.5}
	assert_eq(SaveSlotData.from_dict(bad_skill)["error"], "INVALID_SKILLS_PAYLOAD")

	# Clue com elemento não-string deve falhar.
	var bad_clue: Dictionary = valid_v2.duplicate(true)
	bad_clue["clues"] = ["ok_clue", 123]
	assert_eq(SaveSlotData.from_dict(bad_clue)["error"], "INVALID_CLUES_PAYLOAD")

	# Deduction com string vazia deve falhar.
	var bad_ded: Dictionary = valid_v2.duplicate(true)
	bad_ded["deductions"] = [""]
	assert_eq(SaveSlotData.from_dict(bad_ded)["error"], "INVALID_DEDUCTIONS_PAYLOAD")

	# dialogue_flags com null, Array ou Dictionary deve falhar (apenas primitivos permitidos).
	for bad_val: Variant in [null, [1, 2], {"nested": true}, NAN]:
		var bad_flag: Dictionary = valid_v2.duplicate(true)
		bad_flag["dialogue_flags"] = {"invalid_key": bad_val}
		assert_eq(
			SaveSlotData.from_dict(bad_flag)["error"],
			"INVALID_DIALOGUE_FLAGS_PAYLOAD",
			"dialogue_flags deve rejeitar valores não primitivos ou não finitos."
		)


func test_v2_round_trip_persists_skills_clues_deductions_and_flags() -> void:
	var slot: SaveSlotData = SaveSlotData.new()
	slot.scene_id = "test_room"
	slot.player_position = Vector3(-2.0, 0.1, 1.5)
	slot.stats = PlayerStats.new().to_dict()
	slot.skills = {"logic": 6, "perception": 5}
	slot.clues = ["mycelium_sample", "torn_note"]
	slot.deductions = ["thermal_vulnerability"]
	slot.dialogue_flags = {"survivor_cooperated": true, "trust_score": 2}

	assert_true(bool(_save_manager.save_slot(2, slot)["ok"]))
	var loaded: Dictionary = _save_manager.load_slot(2)
	assert_true(bool(loaded["ok"]))
	var out: SaveSlotData = loaded["data"] as SaveSlotData
	assert_eq(out.schema_version, 2)
	assert_eq(int(out.skills["logic"]), 6)
	assert_eq(out.clues, ["mycelium_sample", "torn_note"])
	assert_eq(out.deductions, ["thermal_vulnerability"])
	assert_true(bool(out.dialogue_flags["survivor_cooperated"]))
	assert_eq(int(out.dialogue_flags["trust_score"]), 2)


func _clean_dir() -> void:
	for slot_id: int in range(1, 4):
		if _save_manager != null and _save_manager.slot_exists(slot_id):
			_save_manager.delete_slot(slot_id)
