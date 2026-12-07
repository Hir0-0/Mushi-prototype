class_name MainScene
extends Node

## Cena principal (Composition Root) do protótipo no Ciclo 1.
##
## Princípio REA: concentra a composição (wiring) entre domínio, adaptadores e UI
## em um único ponto, construindo todos os nós manualmente via código (Node.new / add_child).

const DEFAULT_SPAWN_POSITION: Vector3 = Vector3(0.0, 0.1, 3.0)
const SCENE_TEST_ROOM: String = "test_room"
const SCENE_SECONDARY_ROOM: String = "secondary_room"
const QUICK_SAVE_SLOT: int = 1

@onready var _viewport: Viewport = get_viewport()

var unified_input: UnifiedInput = null
var world_container: Node3D = null
var scene_router: SceneRouter = null
var player: PlayerController = null
var player_stats: PlayerStats = null
var hud: GameHUD = null
var save_manager: SaveManager = null


func _ready() -> void:
	name = "Main"
	_compose_scene_tree()
	_connect_signals()

	# Carrega a sala inicial fechada e posiciona o jogador nela.
	scene_router.transition_to(SCENE_TEST_ROOM)
	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	hud.set_touch_controls_visible(unified_input.is_touch_active())
	_update_status_for_room(SCENE_TEST_ROOM)

	# Só captura o cursor em ambientes com janela gráfica (nunca em modo headless/CI).
	if not _is_headless() and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	# Permite recapturar o mouse ao clicar na janela no PC após ter soltado com ESC.
	if _is_headless() or unified_input == null or unified_input.is_touch_active():
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


## Monta toda a árvore de nós do jogo via código.
func _compose_scene_tree() -> void:
	player_stats = PlayerStats.new()
	save_manager = SaveManager.new()

	unified_input = UnifiedInput.new()
	unified_input.name = "UnifiedInput"
	add_child(unified_input)

	world_container = Node3D.new()
	world_container.name = "WorldContainer"
	add_child(world_container)

	scene_router = SceneRouter.new()
	scene_router.name = "SceneRouter"
	scene_router.configure(world_container)
	scene_router.register_scene(SCENE_TEST_ROOM, Callable(TestRoomBuilder, "build_test_room"))
	scene_router.register_scene(SCENE_SECONDARY_ROOM, Callable(TestRoomBuilder, "build_secondary_room"))
	add_child(scene_router)

	player = PlayerController.new()
	player.configure(unified_input, player_stats)
	add_child(player)

	hud = GameHUD.new()
	add_child(hud)
	hud.bind_stats(player_stats)


## Conecta os sinais do input unificado e do roteador de cenas.
func _connect_signals() -> void:
	unified_input.toggle_cursor_pressed.connect(_on_toggle_cursor_pressed)
	unified_input.switch_room_pressed.connect(_on_switch_room_pressed)
	unified_input.quick_save_pressed.connect(_on_quick_save_pressed)
	unified_input.quick_load_pressed.connect(_on_quick_load_pressed)
	scene_router.scene_changed.connect(_on_scene_changed)


func _on_toggle_cursor_pressed() -> void:
	if _is_headless():
		return
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_switch_room_pressed() -> void:
	var next_scene: String = (
		SCENE_SECONDARY_ROOM
		if scene_router.get_current_scene_id() == SCENE_TEST_ROOM
		else SCENE_TEST_ROOM
	)
	var result: Dictionary = scene_router.transition_to(next_scene)
	if result["ok"]:
		player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)


func _on_quick_save_pressed() -> void:
	var slot: SaveSlotData = SaveSlotData.new()
	slot.slot_id = QUICK_SAVE_SLOT
	slot.scene_id = scene_router.get_current_scene_id()
	slot.player_position = player.global_position
	slot.stats = player_stats.to_dict()

	var result: Dictionary = save_manager.save_slot(QUICK_SAVE_SLOT, slot)
	if result["ok"]:
		hud.set_status_message("Save rápido gravado no Slot %d (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
	else:
		hud.set_status_message("Falha ao salvar: %s" % str(result["error"]))


func _on_quick_load_pressed() -> void:
	var result: Dictionary = save_manager.load_slot(QUICK_SAVE_SLOT)
	if not result["ok"]:
		hud.set_status_message("Nenhum save válido no Slot %d (%s)." % [QUICK_SAVE_SLOT, str(result["error"])])
		return

	var slot: SaveSlotData = result["data"] as SaveSlotData
	if scene_router.has_scene(slot.scene_id) and scene_router.get_current_scene_id() != slot.scene_id:
		scene_router.transition_to(slot.scene_id)
	player.set_spawn_position(slot.player_position, player.rotation.y)
	player_stats.apply_dict(slot.stats)
	hud.set_status_message("Slot %d carregado (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])


func _on_scene_changed(_previous_id: String, new_scene_id: String, _scene_node: Node) -> void:
	_update_status_for_room(new_scene_id)


func _update_status_for_room(room_id: String) -> void:
	if hud == null:
		return
	var viewport_info: String = ""
	if _viewport != null:
		var sz: Vector2 = _viewport.get_visible_rect().size
		viewport_info = " | %dx%d" % [int(sz.x), int(sz.y)]
	hud.set_status_message(
		"Sala: %s%s | WASD: Mover | Mouse/Touch: Olhar | Tab: Trocar Sala | F5/F9: Save/Load"
		% [room_id, viewport_info]
	)


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
