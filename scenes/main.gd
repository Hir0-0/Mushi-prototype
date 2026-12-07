class_name MainScene
extends Node

## Cena principal (Composition Root) do protótipo (Ciclos 1, 2 e 3).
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
var investigables_container: Node3D = null
var scene_router: SceneRouter = null
var player: PlayerController = null
var player_stats: PlayerStats = null
var mental_skills: MentalSkills = null
var investigation_journal: InvestigationJournal = null
var dialogue_engine: DialogueEngine = null
var hud: GameHUD = null
var combat_hud: CombatHUD = null
var investigation_hud: InvestigationHUD = null
var save_manager: SaveManager = null
var combat_manager: CombatManager = null

var _enemy_targets: Dictionary = {}
var _investigable_nodes: Dictionary = {}
var _last_aim_result: Dictionary = {}
var _last_interaction_result: Dictionary = {}


func _ready() -> void:
	name = "Main"
	_compose_scene_tree()
	_connect_signals()

	# Carrega a sala inicial fechada, posiciona o jogador e instancia objetos investigáveis.
	scene_router.transition_to(SCENE_TEST_ROOM)
	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	_spawn_investigables_for_scene(SCENE_TEST_ROOM)
	hud.set_touch_controls_visible(unified_input.is_touch_active())
	investigation_hud.update_journal(mental_skills, investigation_journal, player_stats.sanity)
	_update_status_for_room(SCENE_TEST_ROOM)

	# Só captura o cursor em ambientes com janela gráfica (nunca em modo headless/CI).
	if not _is_headless() and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _physics_process(_delta: float) -> void:
	if player == null:
		return

	# Em combate: atualiza a mira FPS contra inimigos 3D.
	if combat_manager != null and combat_manager.is_active():
		_last_aim_result = FpsAimCaster.cast_from_camera(
			player.get_camera(),
			FpsAimCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		combat_hud.update_aim_indicator(_last_aim_result)
		return

	# Fora de combate (incluindo telas de VICTORY/DEFEAT) e sem modais abertos: detecta objetos investigáveis sob a mira curta.
	if not _is_combat_ui_open() and investigation_hud != null and not investigation_hud.is_modal_open():
		_last_interaction_result = InteractionCaster.cast_from_camera(
			player.get_camera(),
			InteractionCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		investigation_hud.update_interaction_prompt(_last_interaction_result)


func _unhandled_input(event: InputEvent) -> void:
	# Permite recapturar o mouse ao clicar na janela no PC, exceto com modais de investigação abertos.
	if _is_headless() or unified_input == null or unified_input.is_touch_active():
		return
	if investigation_hud != null and investigation_hud.is_modal_open():
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


## Monta toda a árvore de nós do jogo via código.
func _compose_scene_tree() -> void:
	player_stats = PlayerStats.new()
	mental_skills = MentalSkills.new()
	investigation_journal = InvestigationJournal.new()
	SampleCaseData.populate_journal_catalog(investigation_journal)

	dialogue_engine = DialogueEngine.new()
	dialogue_engine.configure(mental_skills, player_stats, investigation_journal)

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

	investigables_container = Node3D.new()
	investigables_container.name = "InvestigablesContainer"
	add_child(investigables_container)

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

	investigation_hud = InvestigationHUD.new()
	add_child(investigation_hud)


## Conecta os sinais do input unificado, combate, investigação, diálogo e roteador de cenas.
func _connect_signals() -> void:
	unified_input.interact_pressed.connect(_on_interact_pressed)
	unified_input.toggle_cursor_pressed.connect(_on_toggle_cursor_pressed)
	unified_input.switch_room_pressed.connect(_on_switch_room_pressed)
	unified_input.quick_save_pressed.connect(_on_quick_save_pressed)
	unified_input.quick_load_pressed.connect(_on_quick_load_pressed)
	unified_input.combat_toggle_pressed.connect(_on_combat_toggle_pressed)
	unified_input.primary_fire_pressed.connect(_on_primary_fire_pressed)
	unified_input.combat_card_pressed.connect(_on_combat_card_pressed)
	unified_input.end_turn_pressed.connect(_on_end_turn_pressed)
	unified_input.journal_toggle_pressed.connect(_on_journal_toggle_pressed)

	combat_hud.toggle_combat_button_pressed.connect(_on_combat_toggle_pressed)
	combat_hud.card_button_pressed.connect(_on_combat_card_pressed)
	combat_hud.end_turn_button_pressed.connect(_on_end_turn_pressed)

	combat_manager.combat_started.connect(_on_combat_snapshot_updated)
	combat_manager.turn_changed.connect(_on_combat_turn_changed)
	combat_manager.action_resolved.connect(_on_combat_action_resolved)
	combat_manager.combat_ended.connect(_on_combat_ended)

	investigation_hud.journal_toggle_requested.connect(_on_journal_toggle_pressed)
	investigation_hud.interact_button_pressed.connect(_on_interact_pressed)
	investigation_hud.dialogue_choice_selected.connect(_on_dialogue_choice_selected)
	investigation_hud.dialogue_close_requested.connect(_on_dialogue_close_requested)
	investigation_hud.deduction_combine_requested.connect(_on_deduction_combine_requested)

	dialogue_engine.dialogue_started.connect(_on_dialogue_updated)
	dialogue_engine.node_entered.connect(_on_dialogue_updated)
	dialogue_engine.dialogue_ended.connect(_on_dialogue_ended)

	investigation_journal.clue_added.connect(_on_journal_data_changed)
	investigation_journal.deduction_unlocked.connect(_on_journal_data_changed)
	investigation_journal.journal_reset.connect(_refresh_journal_ui)
	mental_skills.skills_changed.connect(_on_journal_data_changed)

	scene_router.scene_changed.connect(_on_scene_changed)


func _can_capture_cursor() -> bool:
	return not (investigation_hud != null and investigation_hud.is_modal_open())


func _on_toggle_cursor_pressed() -> void:
	if _is_headless():
		return
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif _can_capture_cursor():
		# Causa raiz (fix): nunca recapturar o cursor enquanto Diário/Diálogo estiverem abertos.
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_switch_room_pressed() -> void:
	_close_investigation_modals()
	_stop_test_encounter()
	var next_scene: String = (
		SCENE_SECONDARY_ROOM
		if scene_router.get_current_scene_id() == SCENE_TEST_ROOM
		else SCENE_TEST_ROOM
	)
	var result: Dictionary = scene_router.transition_to(next_scene)
	if result["ok"]:
		player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
		_spawn_investigables_for_scene(next_scene)


func _on_quick_save_pressed() -> void:
	var slot: SaveSlotData = SaveSlotData.new()
	slot.slot_id = QUICK_SAVE_SLOT
	slot.scene_id = scene_router.get_current_scene_id()
	slot.player_position = player.global_position
	slot.stats = player_stats.to_dict()
	slot.skills = mental_skills.to_dict()
	slot.clues = investigation_journal.get_collected_clue_ids()
	slot.deductions = investigation_journal.get_unlocked_deduction_ids()
	slot.dialogue_flags = dialogue_engine.get_flags()

	var result: Dictionary = save_manager.save_slot(QUICK_SAVE_SLOT, slot)
	if result["ok"]:
		hud.set_status_message("Save rápido v2 gravado no Slot %d (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
	else:
		hud.set_status_message("Falha ao salvar: %s" % str(result["error"]))


func _on_quick_load_pressed() -> void:
	var result: Dictionary = save_manager.load_slot(QUICK_SAVE_SLOT)
	if not result["ok"]:
		hud.set_status_message("Nenhum save válido no Slot %d (%s)." % [QUICK_SAVE_SLOT, str(result["error"])])
		return

	var slot: SaveSlotData = result["data"] as SaveSlotData
	# Causa raiz (fix 833782d): validar scene_id antes de mutar estado (fail-closed).
	if not scene_router.has_scene(slot.scene_id):
		hud.set_status_message("Falha ao carregar Slot %d (UNKNOWN_SCENE_ID:%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
		return

	# Encerra combate ativo e fecha modais de investigação antes de restaurar estado salvo.
	_close_investigation_modals()
	_stop_test_encounter()

	if scene_router.get_current_scene_id() != slot.scene_id:
		var transition_result: Dictionary = scene_router.transition_to(slot.scene_id)
		if not transition_result["ok"]:
			hud.set_status_message("Falha ao carregar Slot %d (%s)." % [QUICK_SAVE_SLOT, str(transition_result["error"])])
			return
	_spawn_investigables_for_scene(slot.scene_id)

	player.set_spawn_position(slot.player_position, player.rotation.y)
	player_stats.apply_dict(slot.stats)
	mental_skills.apply_dict(slot.skills)
	investigation_journal.import_state(slot.clues, slot.deductions)
	dialogue_engine.set_flags(slot.dialogue_flags)
	_refresh_journal_ui()
	hud.set_status_message("Slot %d carregado (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])


## Alterna o encontro de combate 1v2 de demonstração dentro da sala atual.
func _on_combat_toggle_pressed() -> void:
	var current_state: int = combat_manager.get_state()
	# Causa raiz (fix 79ab1e2): em DEFEAT, C reinicia o encontro com HP restaurado.
	if current_state == CombatTypes.CombatState.DEFEAT:
		_start_test_encounter()
		return
	if current_state != CombatTypes.CombatState.INACTIVE:
		_stop_test_encounter()
		_update_status_for_room(scene_router.get_current_scene_id())
		return
	_start_test_encounter()


func _start_test_encounter() -> void:
	_close_investigation_modals()
	_set_investigables_enabled(false)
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
	# Em combate: trava deslocamento WASD mantendo a mira FPS livre.
	player.set_movement_locked(true)
	player.set_look_locked(false)

	combat_manager.start_combat(player_stats, enemies)
	hud.set_status_message(
		"COMBATE 1v2 (WASD travado) | Clique/[1]: Tiro FPS | [2..4]: Cartas/Itens | Espaço: Turno | C: Sair"
	)


func _stop_test_encounter() -> void:
	_clear_enemy_targets()
	if combat_manager != null:
		combat_manager.stop_combat()
	if combat_hud != null:
		combat_hud.update_from_snapshot(combat_manager.get_state_snapshot())
	_set_investigables_enabled(true)
	_sync_player_locks_and_cursor()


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


func _spawn_investigables_for_scene(scene_id: String) -> void:
	_clear_investigables()
	if scene_id != SCENE_TEST_ROOM:
		return

	_add_investigable({
		"investigable_id": "obj_mycelium",
		"display_name": "Amostra de Micélio",
		"interaction_kind": "clue",
		"clue_id": "mycelium_sample",
		"passive_skill_id": "encyclopedia",
		"passive_difficulty": 8,
		"passive_note": "Esporos da cepa Cordyceps-M — inflamam rapidamente em contato com álcool.",
		"color": Color(0.84, 0.72, 0.24),
		"size": Vector3(0.65, 0.65, 0.65),
	}, Vector3(-4.2, 0.0, 1.0))

	_add_investigable({
		"investigable_id": "obj_torn_note",
		"display_name": "Bilhete Rasgado",
		"interaction_kind": "clue",
		"clue_id": "torn_note",
		"passive_skill_id": "logic",
		"passive_difficulty": 8,
		"passive_note": "A caligrafia trêmula foi escrita às pressas, pouco antes da evacuação.",
		"color": Color(0.32, 0.66, 0.78),
		"size": Vector3(0.65, 0.65, 0.65),
	}, Vector3(4.2, 0.0, 1.0))

	_add_investigable({
		"investigable_id": "npc_survivor",
		"display_name": "Sobrevivente Assustado",
		"interaction_kind": "dialogue",
		"color": Color(0.46, 0.54, 0.84),
		"size": Vector3(0.8, 1.7, 0.6),
	}, Vector3(0.0, 0.0, -4.5))

	_set_investigables_enabled(combat_manager == null or not combat_manager.is_active())


func _add_investigable(config: Dictionary, pos: Vector3) -> void:
	var node: InvestigableObject3D = InvestigableObject3D.new()
	node.configure(config)
	investigables_container.add_child(node)
	node.global_position = pos
	_investigable_nodes[node.investigable_id] = node


func _clear_investigables() -> void:
	for child: Node in investigables_container.get_children():
		investigables_container.remove_child(child)
		child.queue_free()
	_investigable_nodes.clear()
	_last_interaction_result = {}
	if investigation_hud != null:
		investigation_hud.update_interaction_prompt({})


func _set_investigables_enabled(enabled: bool) -> void:
	for key: Variant in _investigable_nodes.keys():
		var node: InvestigableObject3D = _investigable_nodes[key] as InvestigableObject3D
		if is_instance_valid(node):
			node.set_interaction_enabled(enabled)


func _on_interact_pressed() -> void:
	if _is_combat_ui_open() or investigation_hud.is_modal_open():
		return

	_last_interaction_result = InteractionCaster.cast_from_camera(
		player.get_camera(),
		InteractionCaster.DEFAULT_MAX_RANGE,
		[player.get_rid()]
	)
	if not bool(_last_interaction_result.get("hit", false)):
		return

	var inv_id: String = str(_last_interaction_result.get("investigable_id", ""))
	if not _investigable_nodes.has(inv_id):
		return
	var target: InvestigableObject3D = _investigable_nodes[inv_id] as InvestigableObject3D
	if not is_instance_valid(target):
		return

	if target.interaction_kind == "dialogue":
		dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
		return

	# Objeto de pista: adiciona ao diário e executa checagem passiva opcional.
	var add_res: Dictionary = investigation_journal.add_clue_by_id(target.clue_id)
	if not bool(add_res.get("ok", false)):
		return
	var clue: ClueData = add_res["data"]["clue"] as ClueData
	var added_now: bool = bool(add_res["data"]["added"])
	var msg: String = (
		"Pista coletada: %s." % clue.title
		if added_now
		else "Pista já registrada: %s." % clue.title
	)
	if not target.passive_skill_id.is_empty():
		var passive: Dictionary = mental_skills.check_passive(
			target.passive_skill_id,
			target.passive_difficulty,
			player_stats.sanity
		)
		if bool(passive.get("passed", false)) and not target.passive_note.is_empty():
			msg += " [%s]: %s" % [str(passive["skill_label"]), target.passive_note]
	hud.set_status_message(msg)


func _on_journal_toggle_pressed() -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var next_visible: bool = not bool(investigation_hud.get_displayed_state()["journal_visible"])
	if next_visible:
		_refresh_journal_ui()
	investigation_hud.set_journal_visible(next_visible)
	_sync_player_locks_and_cursor()


func _on_dialogue_choice_selected(option_index: int) -> void:
	if not dialogue_engine.is_active():
		return
	dialogue_engine.choose_option(option_index)


func _on_dialogue_close_requested() -> void:
	dialogue_engine.end_dialogue()


func _on_dialogue_updated(snapshot: Dictionary) -> void:
	investigation_hud.update_dialogue_from_snapshot(snapshot)
	_sync_player_locks_and_cursor()


func _on_dialogue_ended(_dialogue_id: String, _flags: Dictionary) -> void:
	investigation_hud.update_dialogue_from_snapshot(dialogue_engine.get_current_snapshot())
	_refresh_journal_ui()
	_sync_player_locks_and_cursor()


func _on_deduction_combine_requested(clue_a_id: String, clue_b_id: String) -> void:
	var result: Dictionary = investigation_journal.combine_clues(clue_a_id, clue_b_id)
	if bool(result.get("ok", false)):
		var ded: Dictionary = result["data"]["deduction"] as Dictionary
		var status_tag: String = "Dedução concluída" if bool(ded["is_correct"]) else "Hipótese arriscada registrada"
		investigation_hud.set_journal_feedback("%s: %s" % [status_tag, str(ded["title"])])
		_refresh_journal_ui()
	else:
		investigation_hud.set_journal_feedback("Essas pistas não formam uma dedução válida (%s)." % str(result["error"]))


func _close_investigation_modals() -> void:
	if dialogue_engine != null and dialogue_engine.is_active():
		dialogue_engine.end_dialogue()
	if investigation_hud != null:
		investigation_hud.close_all_modals()
	_sync_player_locks_and_cursor()


func _is_combat_ui_open() -> bool:
	return combat_manager != null and combat_manager.get_state() != CombatTypes.CombatState.INACTIVE


## Sincroniza travas do PlayerController e modo do cursor conforme estado atual:
## - Modal aberto (Diálogo/Diário): trava WASD + pausa câmera + cursor VISÍVEL.
## - Combate aberto (inclui VICTORY/DEFEAT até encerrar com C): trava WASD + câmera FPS LIVRE.
## - Exploração livre: WASD e câmera FPS livres + cursor capturado no PC.
func _sync_player_locks_and_cursor() -> void:
	if player == null:
		return
	var modal_open: bool = investigation_hud != null and investigation_hud.is_modal_open()
	# Causa raiz (fix): VICTORY/DEFEAT ainda exibem CombatHUD; manter trava até sair do encontro impede andar com HP 0 ou sobrepor modais.
	var in_combat: bool = _is_combat_ui_open()

	if modal_open:
		player.set_movement_locked(true)
		player.set_look_locked(true)
		if not _is_headless():
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return

	player.set_movement_locked(in_combat)
	player.set_look_locked(false)
	if not _is_headless() and unified_input != null and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_journal_data_changed(_arg: Variant = null) -> void:
	_refresh_journal_ui()


func _refresh_journal_ui() -> void:
	if investigation_hud != null and mental_skills != null and investigation_journal != null and player_stats != null:
		investigation_hud.update_journal(mental_skills, investigation_journal, player_stats.sanity)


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
		# Causa raiz (fix 75a046e): descarta alvo obsoleto já abatido em _last_aim_result.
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
	# Causa raiz (fix): mantém objetos investigáveis desligados até o jogador encerrar a tela de VICTORY/DEFEAT.
	_set_investigables_enabled(false)
	_sync_player_locks_and_cursor()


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
		"Sala: %s%s | WASD: Mover | E: Examinar | J: Diário | C: Combate | Tab: Sala | F5/F9: Save/Load"
		% [room_id, viewport_info]
	)


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
