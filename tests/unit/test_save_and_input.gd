extends GutTest

## Testes unitários do sistema de Save multi-slot (SaveManager) e do Input unificado (UnifiedInput).
## Cobre gravação, leitura, listagem, tratamento de arquivo corrompido/inexistente e normalização touch.

const TEST_SAVE_DIR: String = "user://gut_test_saves_cycle1"

var _save_manager: SaveManager = null
var _input: UnifiedInput = null


func before_each() -> void:
	_save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_test_save_dir()

	_input = UnifiedInput.new()
	add_child_autofree(_input)


func after_each() -> void:
	_clean_test_save_dir()


func test_save_and_load_multiple_slots_independently() -> void:
	var slot_one: SaveSlotData = SaveSlotData.new()
	slot_one.scene_id = "test_room"
	slot_one.player_position = Vector3(1.5, 0.1, -2.0)
	slot_one.stats = {"hp": 80, "max_hp": 100, "stamina": 70, "max_stamina": 100, "sanity": 90, "max_sanity": 100, "ap": 3, "max_ap": 4}

	var slot_two: SaveSlotData = SaveSlotData.new()
	slot_two.scene_id = "secondary_room"
	slot_two.player_position = Vector3(-1.0, 0.1, 2.5)
	slot_two.stats = {"hp": 45, "max_hp": 100, "stamina": 50, "max_stamina": 100, "sanity": 60, "max_sanity": 100, "ap": 2, "max_ap": 4}

	assert_true(_save_manager.save_slot(1, slot_one)["ok"])
	assert_true(_save_manager.save_slot(2, slot_two)["ok"])

	var loaded_one: Dictionary = _save_manager.load_slot(1)
	var loaded_two: Dictionary = _save_manager.load_slot(2)
	assert_true(loaded_one["ok"])
	assert_true(loaded_two["ok"])

	var data_one: SaveSlotData = loaded_one["data"] as SaveSlotData
	var data_two: SaveSlotData = loaded_two["data"] as SaveSlotData
	assert_eq(data_one.scene_id, "test_room")
	assert_almost_eq(data_one.player_position.x, 1.5, 0.001)
	assert_eq(int(data_one.stats["hp"]), 80)

	assert_eq(data_two.scene_id, "secondary_room")
	assert_almost_eq(data_two.player_position.z, 2.5, 0.001)
	assert_eq(int(data_two.stats["ap"]), 2)

	var summaries: Array[Dictionary] = _save_manager.list_slots()
	assert_eq(summaries.size(), 3)
	assert_true(summaries[0]["exists"])
	assert_true(summaries[1]["exists"])
	assert_false(summaries[2]["exists"])


func test_save_manager_handles_missing_invalid_and_corrupted_slots() -> void:
	# Slot inexistente
	var missing: Dictionary = _save_manager.load_slot(3)
	assert_false(missing["ok"])
	assert_eq(missing["error"], "SLOT_NOT_FOUND")

	# Slot fora do intervalo permitido
	var invalid: Dictionary = _save_manager.load_slot(99)
	assert_false(invalid["ok"])
	assert_eq(invalid["error"], "INVALID_SLOT_ID")

	# Arquivo JSON corrompido no Slot 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_SAVE_DIR))
	var f: FileAccess = FileAccess.open(_save_manager.get_slot_path(1), FileAccess.WRITE)
	f.store_string("{ json invalido !!!")
	f.close()

	var corrupted: Dictionary = _save_manager.load_slot(1)
	assert_false(corrupted["ok"])
	assert_string_starts_with(str(corrupted["error"]), "CORRUPTED_JSON:")

	# Remoção deve funcionar mesmo para arquivo corrompido (princípio REA)
	var deleted: Dictionary = _save_manager.delete_slot(1)
	assert_true(deleted["ok"])
	assert_false(_save_manager.slot_exists(1))


func test_unified_input_normalizes_touch_move_and_look() -> void:
	var viewport_w: float = 1280.0

	# Dedo 0 na metade esquerda (x = 200) -> joystick virtual de movimento
	var touch_start: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_start.index = 0
	touch_start.pressed = true
	touch_start.position = Vector2(200.0, 500.0)
	_input.handle_touch_event(touch_start, viewport_w)

	var touch_drag: InputEventScreenDrag = InputEventScreenDrag.new()
	touch_drag.index = 0
	touch_drag.position = Vector2(200.0, 340.0) # 160px para cima (> raio 80 -> deve normalizar)
	_input.handle_touch_event(touch_drag, viewport_w)

	var move_vec: Vector2 = _input.get_move_vector()
	assert_almost_eq(move_vec.x, 0.0, 0.001)
	assert_almost_eq(move_vec.y, -1.0, 0.001, "Arraste para cima no joystick esquerdo deve gerar frente (-1).")

	# Soltar dedo 0 deve zerar movimento
	var touch_end: InputEventScreenTouch = InputEventScreenTouch.new()
	touch_end.index = 0
	touch_end.pressed = false
	touch_end.position = Vector2(200.0, 340.0)
	_input.handle_touch_event(touch_end, viewport_w)
	assert_eq(_input.get_move_vector(), Vector2.ZERO)

	# Dedo 1 na metade direita (x = 900) -> arraste de câmera
	var look_start: InputEventScreenTouch = InputEventScreenTouch.new()
	look_start.index = 1
	look_start.pressed = true
	look_start.position = Vector2(900.0, 400.0)
	_input.handle_touch_event(look_start, viewport_w)

	var look_drag: InputEventScreenDrag = InputEventScreenDrag.new()
	look_drag.index = 1
	look_drag.position = Vector2(920.0, 390.0)
	look_drag.relative = Vector2(20.0, -10.0)
	_input.handle_touch_event(look_drag, viewport_w)

	var consumed: Vector2 = _input.consume_look_delta()
	assert_almost_eq(consumed.x, 20.0 * _input.touch_look_sensitivity, 0.0001)
	assert_almost_eq(consumed.y, -10.0 * _input.touch_look_sensitivity, 0.0001)
	assert_eq(_input.consume_look_delta(), Vector2.ZERO, "Delta de câmera deve ser zerado após o consumo.")


func _clean_test_save_dir() -> void:
	for slot_id: int in range(1, 4):
		if _save_manager != null and _save_manager.slot_exists(slot_id):
			_save_manager.delete_slot(slot_id)
