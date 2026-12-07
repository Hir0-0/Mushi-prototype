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
var combat_targets_container: Node3D = null
var scene_router: SceneRouter = null
var player: PlayerController = null
var player_stats: PlayerStats = null
var hud: GameHUD = null
var combat_hud: CombatHUD = null
var save_manager: SaveManager = null
var combat_manager: CombatManager = null

var _enemy_targets: Dictionary = {}
var _last_aim_result: Dictionary = {}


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


func _physics_process(_delta: float) -> void:
	# Atualiza o indicador de mira FPS em tempo real enquanto o combate estiver ativo.
	if combat_manager != null and combat_manager.is_active() and player != null:
		_last_aim_result = FpsAimCaster.cast_from_camera(
			player.get_camera(),
			FpsAimCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		combat_hud.update_aim_indicator(_last_aim_result)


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
	combat_manager = CombatManager.new()

	unified_input = UnifiedInput.new()
	unified_input.name = "UnifiedInput"
	add_child(unified_input)

	world_container = Node3D.new()
	world_container.name = "WorldContainer"
	add_child(world_container)

	combat_targets_container = Node3D.new()
	combat_targets_container.name = "CombatTargetsContainer"
	add_child(combat_targets_container)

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

	combat_hud = CombatHUD.new()
	add_child(combat_hud)


## Conecta os sinais do input unificado, do roteador de cenas e do combate.
func _connect_signals() -> void:
	unified_input.toggle_cursor_pressed.connect(_on_toggle_cursor_pressed)
	unified_input.switch_room_pressed.connect(_on_switch_room_pressed)
	unified_input.quick_save_pressed.connect(_on_quick_save_pressed)
	unified_input.quick_load_pressed.connect(_on_quick_load_pressed)
	unified_input.combat_toggle_pressed.connect(_on_combat_toggle_pressed)
	unified_input.primary_fire_pressed.connect(_on_primary_fire_pressed)
	unified_input.combat_card_pressed.connect(_on_combat_card_pressed)
	unified_input.end_turn_pressed.connect(_on_end_turn_pressed)

	combat_hud.toggle_combat_button_pressed.connect(_on_combat_toggle_pressed)
	combat_hud.card_button_pressed.connect(_on_combat_card_pressed)
	combat_hud.end_turn_button_pressed.connect(_on_end_turn_pressed)

	combat_manager.combat_started.connect(_on_combat_snapshot_updated)
	combat_manager.turn_changed.connect(_on_combat_turn_changed)
	combat_manager.action_resolved.connect(_on_combat_action_resolved)
	combat_manager.combat_ended.connect(_on_combat_ended)

	scene_router.scene_changed.connect(_on_scene_changed)


func _on_toggle_cursor_pressed() -> void:
	if _is_headless():
		return
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_switch_room_pressed() -> void:
	_stop_test_encounter()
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
	# Causa raiz (fix): validar scene_id antes de mutar estado (fail-closed) para não carregar stats na sala errada.
	if not scene_router.has_scene(slot.scene_id):
		hud.set_status_message("Falha ao carregar Slot %d (UNKNOWN_SCENE_ID:%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
		return

	# Causa raiz (fix): encerrar encontro de combate ativo evita alvos 3D órfãos e CombatHUD dessincronizado após load.
	_stop_test_encounter()

	if scene_router.get_current_scene_id() != slot.scene_id:
		var transition_result: Dictionary = scene_router.transition_to(slot.scene_id)
		if not transition_result["ok"]:
			hud.set_status_message("Falha ao carregar Slot %d (%s)." % [QUICK_SAVE_SLOT, str(transition_result["error"])])
			return
	player.set_spawn_position(slot.player_position, player.rotation.y)
	player_stats.apply_dict(slot.stats)
	hud.set_status_message("Slot %d carregado (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])


## Alterna o encontro de combate 1v2 de demonstração dentro da sala atual.
func _on_combat_toggle_pressed() -> void:
	var current_state: int = combat_manager.get_state()
	# Causa raiz (fix): em DEFEAT, a UI instrui "Pressione C para reiniciar"; encerrar deixava o jogador com HP 0 na sala.
	if current_state == CombatTypes.CombatState.DEFEAT:
		_start_test_encounter()
		return
	if current_state != CombatTypes.CombatState.INACTIVE:
		_stop_test_encounter()
		_update_status_for_room(scene_router.get_current_scene_id())
		return
	_start_test_encounter()


func _start_test_encounter() -> void:
	_clear_enemy_targets()
	# Se o protagonista morreu em um teste anterior, restaura os atributos para novo encontro.
	if player_stats.hp <= 0:
		player_stats.apply_dict(PlayerStats.new().to_dict())

	var enemy_a: CombatEnemy = CombatEnemy.create_sporling_worker("sporling_1")
	var enemy_b: CombatEnemy = CombatEnemy.create_carapace_stalker("stalker_1")
	var enemies: Array[CombatEnemy] = [enemy_a, enemy_b]

	_spawn_enemy_target(enemy_a, Vector3(-1.8, 0.0, -2.5), Color(0.28, 0.44, 0.30))
	_spawn_enemy_target(enemy_b, Vector3(1.8, 0.0, -2.5), Color(0.36, 0.30, 0.44))

	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	combat_manager.start_combat(player_stats, enemies)
	hud.set_status_message(
		"COMBATE 1v2 | Clique/[1]: Tiro FPS | [2..4]: Cartas/Itens | Espaço: Passar Turno | C: Sair"
	)


func _stop_test_encounter() -> void:
	_clear_enemy_targets()
	if combat_manager != null:
		combat_manager.stop_combat()
	if combat_hud != null:
		combat_hud.update_from_snapshot(combat_manager.get_state_snapshot())


func _spawn_enemy_target(enemy: CombatEnemy, pos: Vector3, tint: Color) -> void:
	var target_node: EnemyTarget3D = EnemyTarget3D.new()
	target_node.bind_enemy(enemy, tint)
	combat_targets_container.add_child(target_node)
	target_node.global_position = pos
	_enemy_targets[enemy.enemy_id] = target_node


func _clear_enemy_targets() -> void:
	for child: Node in combat_targets_container.get_children():
		combat_targets_container.remove_child(child)
		child.queue_free()
	_enemy_targets.clear()
	_last_aim_result = {}


func _sync_enemy_targets() -> void:
	for key: Variant in _enemy_targets.keys():
		var target_node: EnemyTarget3D = _enemy_targets[key] as EnemyTarget3D
		if is_instance_valid(target_node):
			target_node.sync_from_enemy()


func _on_primary_fire_pressed() -> void:
	if not combat_manager.is_active():
		return
	_on_combat_card_pressed(0)


func _on_combat_card_pressed(slot_index: int) -> void:
	if not combat_manager.is_active():
		return
	var card: CombatCard = combat_manager.get_card_by_index(slot_index)
	if card == null:
		return

	var result: Dictionary = {}
	if card.requires_aim:
		_last_aim_result = FpsAimCaster.cast_from_camera(
			player.get_camera(),
			FpsAimCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		result = combat_manager.execute_fps_shot(slot_index, _last_aim_result)
	else:
		var aimed_id: String = (
			str(_last_aim_result.get("enemy_id", ""))
			if bool(_last_aim_result.get("hit", false))
			else ""
		)
		# Causa raiz (fix): descarta alvo obsoleto já abatido em _last_aim_result para permitir fallback ao próximo inimigo vivo.
		if not aimed_id.is_empty():
			var aimed_enemy: CombatEnemy = combat_manager.get_enemy_by_id(aimed_id)
			if aimed_enemy == null or not aimed_enemy.is_alive():
				aimed_id = ""
		result = combat_manager.play_card(slot_index, aimed_id)

	if not result["ok"]:
		hud.set_status_message("Ação bloqueada: %s" % str(result["error"]))


func _on_end_turn_pressed() -> void:
	if not combat_manager.is_active():
		return
	combat_manager.end_player_turn()


func _on_combat_snapshot_updated(snapshot: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)


func _on_combat_turn_changed(_state: int, _turn_number: int, snapshot: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)


func _on_combat_action_resolved(result: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(result["snapshot"] as Dictionary)


func _on_combat_ended(_victory: bool, snapshot: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)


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
		"Sala: %s%s | WASD: Mover | Mouse/Touch: Olhar | C: Combate | Tab: Sala | F5/F9: Save/Load"
		% [room_id, viewport_info]
	)


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
