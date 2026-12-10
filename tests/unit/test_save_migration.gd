extends GutTest

## Testes unitários do pipeline fail-closed de migração de schema v1 -> v2 -> v3.
## Cobre:
## - Migração em cadeia de JSON v1 real (floats inteiros 1.0) e v2 real para v3.
## - Validação estrita fail-closed de schema_version (rejeita 1.5, NaN, INF, 0, 99, null).
## - Validação estrita de campos v2 e v3 (inventory >= 1, roguelike_state).
## - Round-trip v3 e migração persistida via SaveManager.migrate_slot_on_disk().

const TEST_SAVE_DIR: String = "user://gut_test_save_migration"

var _save_manager: SaveManager = null


func before_each() -> void:
	_save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_dir()


func after_each() -> void:
	_clean_dir()


func test_v1_json_file_migrates_cleanly_to_latest_on_load_and_on_disk() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_SAVE_DIR))
	var path: String = _save_manager.get_slot_path(1)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	# JSON v1 típico salvo no Ciclo 1/2 (migra em cadeia v1 -> v2 -> v3).
	file.store_string(
		'{"schema_version":1,"slot_id":1,"saved_at_unix":1700000000,"scene_id":"secondary_room","player_position":{"x":2.5,"y":0.1,"z":-1.25},"stats":{"hp":75,"max_hp":100,"stamina":80,"max_stamina":100,"sanity":65,"max_sanity":100,"ap":3,"max_ap":4}}'
	)
	file.close()

	var loaded: Dictionary = _save_manager.load_slot(1)
	assert_true(bool(loaded["ok"]), "Save v1 válido deve migrar automaticamente até v3.")
	var data: SaveSlotData = loaded["data"] as SaveSlotData
	assert_eq(data.schema_version, SaveSlotData.CURRENT_SCHEMA_VERSION)
	assert_eq(data.scene_id, "secondary_room")
	assert_almost_eq(data.player_position.x, 2.5, 0.001)
	assert_eq(int(data.stats["hp"]), 75)
	assert_eq(data.skills.size(), 0)
	assert_eq(data.clues.size(), 0)
	assert_eq(data.deductions.size(), 0)
	assert_eq(data.dialogue_flags.size(), 0)
	assert_eq(data.inventory.size(), 0)
	assert_eq(int(data.roguelike_state["seed"]), 0)
	assert_eq(data.locale, "pt-BR")
	assert_eq(int(data.world_state["day_number"]), 1)
	assert_eq(int(data.world_state["time_block"]), WorldTypes.TimeBlock.MORNING)

	# Migração explícita em disco regrava o arquivo com schema_version = 4.
	var migrated_disk: Dictionary = _save_manager.migrate_slot_on_disk(1)
	assert_true(bool(migrated_disk["ok"]))
	var verify_file: FileAccess = FileAccess.open(path, FileAccess.READ)
	var raw_after: String = verify_file.get_as_text()
	verify_file.close()
	assert_string_contains(raw_after, '"schema_version": 4')


func test_v2_json_file_migrates_cleanly_to_v4_preserving_investigation_data() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_SAVE_DIR))
	var path: String = _save_manager.get_slot_path(2)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(
		'{"schema_version":2,"slot_id":2,"saved_at_unix":1700000200,"scene_id":"test_room","player_position":{"x":0.0,"y":0.1,"z":3.0},"stats":{"hp":90},"skills":{"logic":6},"clues":["mycelium_sample"],"deductions":[],"dialogue_flags":{"survivor_cooperated":true}}'
	)
	file.close()

	var loaded: Dictionary = _save_manager.load_slot(2)
	assert_true(bool(loaded["ok"]), "Save v2 válido deve migrar automaticamente para v4.")
	var data: SaveSlotData = loaded["data"] as SaveSlotData
	assert_eq(data.schema_version, 4)
	assert_eq(int(data.skills["logic"]), 6)
	assert_eq(data.clues, ["mycelium_sample"])
	assert_true(bool(data.dialogue_flags["survivor_cooperated"]))
	assert_eq(data.inventory.size(), 0)
	assert_eq(int(data.roguelike_state["seed"]), 0)
	assert_eq(data.locale, "pt-BR")
	assert_eq(int(data.world_state["time_block"]), WorldTypes.TimeBlock.MORNING)


func test_migrator_rejects_fractional_nan_inf_future_and_corrupted_v1_payloads() -> void:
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

	var json_float_one: Dictionary = base.duplicate(true)
	json_float_one["schema_version"] = 1.0
	json_float_one["slot_id"] = 1.0
	assert_true(bool(SaveSlotData.from_dict(json_float_one)["ok"]))

	var bad_v1: Dictionary = base.duplicate(true)
	bad_v1["player_position"] = {"x": null, "y": 0.0, "z": 0.0}
	var bad_res: Dictionary = SaveSlotData.from_dict(bad_v1)
	assert_false(bool(bad_res["ok"]))
	assert_eq(bad_res["error"], "INVALID_PLAYER_POSITION_COORDS")


func test_v2_and_v3_strict_validation_for_skills_clues_flags_inventory_and_roguelike() -> void:
	var valid_v3: Dictionary = {
		"schema_version": 3.0,
		"slot_id": 2.0,
		"saved_at_unix": 1700000100.0,
		"scene_id": "proc_room_0",
		"player_position": {"x": 1.0, "y": 0.1, "z": 2.0},
		"stats": {"hp": 90},
		"skills": {"logic": 5.0, "empathy": 4},
		"clues": ["mycelium_sample", "torn_note"],
		"deductions": ["thermal_vulnerability"],
		"dialogue_flags": {"survivor_cooperated": true, "attempts": 2.0, "tone": "calm"},
		"inventory": {"field_bandage": 2.0, "molotov_improvised": 1},
		"roguelike_state": {
			"seed": 4201.0,
			"room_count": 6.0,
			"step_counter": 3.0,
			"visited_rooms": ["proc_room_0", "proc_room_1"],
			"looted_rooms": ["proc_room_1"],
			"cleared_rooms": [],
		},
	}
	var res_v3: Dictionary = SaveSlotData.from_dict(valid_v3)
	assert_true(bool(res_v3["ok"]), "Payload v3 válido com floats inteiros do JSON deve migrar para v4.")
	assert_eq((res_v3["data"] as SaveSlotData).schema_version, 4)

	var bad_skill: Dictionary = valid_v3.duplicate(true)
	bad_skill["skills"] = {"logic": 3.5}
	assert_eq(SaveSlotData.from_dict(bad_skill)["error"], "INVALID_SKILLS_PAYLOAD")

	var bad_clue: Dictionary = valid_v3.duplicate(true)
	bad_clue["clues"] = ["ok_clue", 123]
	assert_eq(SaveSlotData.from_dict(bad_clue)["error"], "INVALID_CLUES_PAYLOAD")

	var bad_ded: Dictionary = valid_v3.duplicate(true)
	bad_ded["deductions"] = [""]
	assert_eq(SaveSlotData.from_dict(bad_ded)["error"], "INVALID_DEDUCTIONS_PAYLOAD")

	for bad_val: Variant in [null, [1, 2], {"nested": true}, NAN]:
		var bad_flag: Dictionary = valid_v3.duplicate(true)
		bad_flag["dialogue_flags"] = {"invalid_key": bad_val}
		assert_eq(SaveSlotData.from_dict(bad_flag)["error"], "INVALID_DIALOGUE_FLAGS_PAYLOAD")

	# Validação estrita de inventory v3 (rejeita 0, negativo, fracionário, null).
	for bad_qty: Variant in [0, -1, 1.5, null, "2"]:
		var bad_inv: Dictionary = valid_v3.duplicate(true)
		bad_inv["inventory"] = {"field_bandage": bad_qty}
		assert_eq(SaveSlotData.from_dict(bad_inv)["error"], "INVALID_INVENTORY_PAYLOAD")

	# Validação estrita de roguelike_state v3 (seed negativa, array com int, campo faltando).
	var bad_seed: Dictionary = valid_v3.duplicate(true)
	(bad_seed["roguelike_state"] as Dictionary)["seed"] = -5
	assert_eq(SaveSlotData.from_dict(bad_seed)["error"], "INVALID_ROGUELIKE_STATE_PAYLOAD")

	var bad_visited: Dictionary = valid_v3.duplicate(true)
	(bad_visited["roguelike_state"] as Dictionary)["visited_rooms"] = [123]
	assert_eq(SaveSlotData.from_dict(bad_visited)["error"], "INVALID_ROGUELIKE_STATE_PAYLOAD")


func test_v4_strict_validation_and_round_trip_persists_world_state_and_locale() -> void:
	var slot: SaveSlotData = SaveSlotData.new()
	slot.scene_id = "proc_room_2"
	slot.player_position = Vector3(-2.0, 0.1, 1.5)
	slot.stats = PlayerStats.new().to_dict()
	slot.skills = {"logic": 6, "perception": 5}
	slot.clues = ["mycelium_sample", "torn_note"]
	slot.deductions = ["thermal_vulnerability"]
	slot.dialogue_flags = {"survivor_cooperated": true, "trust_score": 2}
	slot.inventory = {"field_bandage": 2, "molotov_improvised": 1}
	slot.roguelike_state = {
		"seed": 4201,
		"room_count": 6,
		"step_counter": 4,
		"visited_rooms": ["proc_room_0", "proc_room_2"],
		"looted_rooms": ["proc_room_2"],
		"cleared_rooms": ["proc_room_2"],
	}
	slot.locale = "jp"
	var ws: WorldStateManager = WorldStateManager.new(3, WorldTypes.TimeBlock.LATE_NIGHT, 2)
	ws.trigger_district_warning("district_3")
	slot.world_state = ws.export_state()

	assert_true(bool(_save_manager.save_slot(2, slot)["ok"]))
	var loaded: Dictionary = _save_manager.load_slot(2)
	assert_true(bool(loaded["ok"]))
	var out: SaveSlotData = loaded["data"] as SaveSlotData
	assert_eq(out.schema_version, 4)
	assert_eq(out.locale, "jp")
	assert_eq(int(out.world_state["day_number"]), 3)
	assert_eq(int(out.world_state["time_block"]), WorldTypes.TimeBlock.LATE_NIGHT)
	assert_eq(int((out.world_state["districts"] as Dictionary)["district_3"]), WorldTypes.DistrictState.WARNING)
	assert_eq(int(out.skills["logic"]), 6)
	assert_eq(int(out.inventory["field_bandage"]), 2)
	assert_eq(int(out.roguelike_state["seed"]), 4201)
	assert_eq(out.roguelike_state["visited_rooms"], ["proc_room_0", "proc_room_2"])

	# Validação estrita v4: rejeita locale desconhecido, time_block inválido, day fracionário e district_6 != CORRUPTED.
	var v4_dict: Dictionary = out.to_dict()
	var bad_loc: Dictionary = v4_dict.duplicate(true)
	bad_loc["locale"] = "it-IT"
	assert_eq(SaveSlotData.from_dict(bad_loc)["error"], "INVALID_LOCALE_PAYLOAD")

	var bad_block: Dictionary = v4_dict.duplicate(true)
	(bad_block["world_state"] as Dictionary)["time_block"] = 9
	assert_eq(SaveSlotData.from_dict(bad_block)["error"], "INVALID_WORLD_STATE_PAYLOAD")

	var bad_day: Dictionary = v4_dict.duplicate(true)
	(bad_day["world_state"] as Dictionary)["day_number"] = 1.5
	assert_eq(SaveSlotData.from_dict(bad_day)["error"], "INVALID_WORLD_STATE_PAYLOAD")

	var bad_core: Dictionary = v4_dict.duplicate(true)
	((bad_core["world_state"] as Dictionary)["districts"] as Dictionary)["district_6"] = WorldTypes.DistrictState.NORMAL
	assert_eq(SaveSlotData.from_dict(bad_core)["error"], "INVALID_WORLD_STATE_CORE_DISTRICT")


func test_v2_v3_legacy_skill_keys_hydrate_into_canonical_mental_skills() -> void:
	var legacy_slot: SaveSlotData = SaveSlotData.new()
	legacy_slot.slot_id = 3
	legacy_slot.scene_id = "test_room"
	legacy_slot.stats = PlayerStats.new().to_dict()
	legacy_slot.skills = {"logic": 7, "empathy": 6, "perception": 8}
	assert_true(bool(_save_manager.save_slot(3, legacy_slot)["ok"]))

	var loaded: Dictionary = _save_manager.load_slot(3)
	assert_true(bool(loaded["ok"]))
	var slot_out: SaveSlotData = loaded["data"] as SaveSlotData
	assert_eq(slot_out.schema_version, 4)

	var skills: MentalSkills = MentalSkills.new()
	skills.apply_dict(slot_out.skills)
	assert_eq(skills.get_skill("mycelium_trail"), 7)
	assert_eq(skills.get_skill("pack_scent"), 6)
	assert_eq(skills.get_skill("surgical_hand"), 8)
	var reexported: Dictionary = skills.to_dict()
	assert_eq(reexported.size(), 12)
	assert_false(reexported.has("logic"))
	assert_true(reexported.has("mycelium_trail"))


func test_v4_validation_rejects_corrupted_world_state_fields_and_import_is_fail_closed() -> void:
	var world: WorldStateManager = WorldStateManager.new(2, WorldTypes.TimeBlock.AFTERNOON, 2)
	assert_true(bool(world.travel_to_district("district_3")["ok"]))
	var live_before: Dictionary = world.export_state()
	var base_ws: Dictionary = SaveSchemaMigrator.default_world_state()

	# 1) act_number <= 0 ou > 3 deve falhar.
	var bad_act: Dictionary = base_ws.duplicate(true)
	bad_act["act_number"] = 0
	assert_false(bool(world.import_state(bad_act)["ok"]))

	# 2) night_cycles_elapsed negativo ou fracionário deve falhar.
	var bad_neg_night: Dictionary = base_ws.duplicate(true)
	bad_neg_night["night_cycles_elapsed"] = -1
	assert_false(bool(world.import_state(bad_neg_night)["ok"]))

	var bad_frac_night: Dictionary = base_ws.duplicate(true)
	bad_frac_night["night_cycles_elapsed"] = 1.5
	assert_false(bool(world.import_state(bad_frac_night)["ok"]))

	# 3) district_1 != NORMAL no Ato 1 deve falhar com INVALID_WORLD_STATE_HUB_ACT_1.
	var bad_hub_act1: Dictionary = base_ws.duplicate(true)
	(bad_hub_act1["districts"] as Dictionary)["district_1"] = WorldTypes.DistrictState.CORRUPTED
	var hub_res: Dictionary = world.import_state(bad_hub_act1)
	assert_false(bool(hub_res["ok"]))
	assert_eq(hub_res["error"], "INVALID_WORLD_STATE_HUB_ACT_1")

	# 4) district_seeds negativo ou positivo em distrito sem zona procedural deve falhar.
	var bad_seed_neg: Dictionary = base_ws.duplicate(true)
	(bad_seed_neg["district_seeds"] as Dictionary)["district_3"] = -99
	assert_false(bool(world.import_state(bad_seed_neg)["ok"]))

	var bad_seed_nonproc: Dictionary = base_ws.duplicate(true)
	(bad_seed_nonproc["district_seeds"] as Dictionary)["district_1"] = 777
	assert_false(bool(world.import_state(bad_seed_nonproc)["ok"]))

	# 5) warning_started_night no futuro (> night_cycles_elapsed) deve falhar.
	var bad_warn_future: Dictionary = base_ws.duplicate(true)
	(bad_warn_future["districts"] as Dictionary)["district_2"] = WorldTypes.DistrictState.WARNING
	(bad_warn_future["warning_started_night"] as Dictionary)["district_2"] = 5
	assert_false(bool(world.import_state(bad_warn_future)["ok"]))

	# Estado vivo do WorldStateManager deve permanecer 100% intacto após todas as rejeições.
	assert_eq(world.export_state(), live_before, "import_state() falho não pode mutar estado vivo.")


func _clean_dir() -> void:
	for slot_id: int in range(1, 4):
		if _save_manager != null and _save_manager.slot_exists(slot_id):
			_save_manager.delete_slot(slot_id)
