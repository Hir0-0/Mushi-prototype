class_name MainScene
extends Node

## Cena principal (Composition Root) do protótipo (Ciclos 1, 2, 3 e 4).
##
## Princípio REA: concentra a composição (wiring) entre domínio, adaptadores e UI
## em um único ponto, construindo todos os nós manualmente via código (Node.new / add_child).

const DEFAULT_SPAWN_POSITION: Vector3 = Vector3(0.0, 0.1, 3.0)
const SCENE_TEST_ROOM: String = "test_room"
const SCENE_SECONDARY_ROOM: String = "secondary_room"
const SCENE_ASHPINE_MAIN_STREET: String = "ashpine_main_street"
const SCENE_RUSTY_LANTERN_BAR: String = "rusty_lantern_bar"
const SCENE_COOP_ARCHIVE_SHED: String = "coop_archive_shed"
const SCENE_HILLSIDE_TRAIL: String = "hillside_trail"
const DEMO_SCENE_IDS: Array[String] = [
	SCENE_ASHPINE_MAIN_STREET,
	SCENE_RUSTY_LANTERN_BAR,
	SCENE_COOP_ARCHIVE_SHED,
	SCENE_HILLSIDE_TRAIL,
]
const QUICK_SAVE_SLOT: int = 1
const DEFAULT_DUNGEON_SEED: int = 4201

@onready var _viewport: Viewport = get_viewport()

## Sala inicial de boot: abre nativamente na Demo MVP (ashpine_main_street), podendo ser
## sobrescrita para SCENE_TEST_ROOM pelos testes de regressão sandbox antes de entrar na árvore.
var initial_scene_id: String = SCENE_ASHPINE_MAIN_STREET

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
var inventory_manager: InventoryManager = null
var encounter_director: EncounterDirector = null
var hud: GameHUD = null
var combat_hud: CombatHUD = null
var investigation_hud: InvestigationHUD = null
var roguelike_hud: RoguelikeHUD = null
var world_hud: WorldHUD = null
var save_manager: SaveManager = null
var combat_manager: CombatManager = null
var localization_manager: LocalizationManager = null
var world_state_manager: WorldStateManager = null
var audio_hooks: AudioHooksManager = null
var transition_fade: TransitionFadeOverlay = null
var padlock_overlay: PadlockPuzzleOverlay = null
var demo_ending_overlay: DemoEndingOverlay = null
var coop_padlock: CoopPadlockPuzzle = null

var active_dungeon: Dictionary = {}
var _dungeon_seed: int = 0
var _dungeon_step_counter: int = 0
var _visited_proc_rooms: Array[String] = []
var _looted_proc_rooms: Array[String] = []
var _cleared_proc_rooms: Array[String] = []

var _enemy_targets: Dictionary = {}
var _investigable_nodes: Dictionary = {}
var _last_aim_result: Dictionary = {}
var _last_interaction_result: Dictionary = {}
var _last_hud_sanity: int = -1
var _last_hud_max_sanity: int = -1
var _last_hud_max_ap: int = -1
var _is_trail_worker_encounter: bool = false


func _ready() -> void:
	name = "Main"
	_compose_scene_tree()
	_connect_signals()

	# Carrega a sala inicial (ashpine_main_street na Demo MVP; test_room no sandbox quando configurado).
	var boot_scene: String = initial_scene_id if scene_router.has_scene(initial_scene_id) else SCENE_ASHPINE_MAIN_STREET
	scene_router.transition_to(boot_scene)
	player.set_spawn_position(_get_default_spawn_for_scene(boot_scene), 0.0)
	_spawn_investigables_for_scene(boot_scene)
	_sync_room_doors_from_flags()
	_sync_room_surface_and_ambience(boot_scene)
	hud.set_touch_controls_visible(unified_input.is_touch_active())
	_last_hud_sanity = player_stats.sanity
	_last_hud_max_sanity = player_stats.max_sanity
	_last_hud_max_ap = player_stats.max_ap
	investigation_hud.update_journal(mental_skills, investigation_journal, player_stats.sanity, player_stats.max_sanity)
	_refresh_roguelike_ui()
	_refresh_world_ui_and_atmosphere()
	_update_status_for_room(boot_scene)

	# Só captura o cursor em ambientes com janela gráfica (nunca em modo headless/CI).
	if not _is_headless() and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _exit_tree() -> void:
	# Causa raiz (fix): remove traduções dinâmicas do TranslationServer ao encerrar MainScene.
	if localization_manager != null:
		localization_manager.unregister_from_translation_server()


func _physics_process(_delta: float) -> void:
	if player == null:
		return

	# Em combate ativo: atualiza a mira FPS contra inimigos 3D.
	if combat_manager != null and combat_manager.is_active():
		_last_aim_result = FpsAimCaster.cast_from_camera(
			player.get_camera(),
			FpsAimCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		combat_hud.update_aim_indicator(_last_aim_result)
		return

	# Fora de combate (incluindo telas VICTORY/DEFEAT) e sem modais abertos: raycast investigável/portas/loot.
	if not _is_combat_ui_open() and not _is_any_modal_open():
		_last_interaction_result = InteractionCaster.cast_from_camera(
			player.get_camera(),
			InteractionCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		investigation_hud.update_interaction_prompt(_last_interaction_result)


func _unhandled_input(event: InputEvent) -> void:
	# Permite recapturar o mouse ao clicar na janela no PC, exceto com qualquer modal aberto.
	if _is_headless() or unified_input == null or unified_input.is_touch_active():
		return
	if not _can_capture_cursor():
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
	Act1DemoData.populate_journal_catalog(investigation_journal)
	coop_padlock = CoopPadlockPuzzle.new()

	localization_manager = LocalizationManager.new(true)
	# Confirmação #1: nova campanha inicia em DUSK (Noite 1) alinhada ao Ato 1 (CYCLE5_PACING_AND_L10N.md §1.3).
	world_state_manager = WorldStateManager.new(1, WorldTypes.TimeBlock.DUSK, 1)

	inventory_manager = InventoryManager.new()
	LootTable.populate_default_catalog(inventory_manager)
	# Kit inicial leve (Ciclo 4 + compostos Phármakon + Carta de Emily e Chicletes do Ato 1 v4).
	inventory_manager.add_item("emily_letter", 1)
	inventory_manager.add_item("chewing_gum", 1)
	inventory_manager.add_item("field_bandage", 1)
	inventory_manager.add_item("alcohol_flask", 1)
	inventory_manager.add_item("dry_cloth", 1)
	inventory_manager.add_item("corrosive_chitin_serum", 1)
	inventory_manager.add_item("resonance_lure", 1)
	inventory_manager.add_item("lucid_awakening_tonic", 1)

	encounter_director = EncounterDirector.new(1)

	dialogue_engine = DialogueEngine.new()
	dialogue_engine.configure(mental_skills, player_stats, investigation_journal)
	dialogue_engine.set_inventory_provider(inventory_manager)
	dialogue_engine.set_localization_provider(localization_manager)

	save_manager = SaveManager.new()
	combat_manager = CombatManager.new()
	combat_manager.set_combat_context(mental_skills, inventory_manager)

	unified_input = UnifiedInput.new()
	unified_input.name = "UnifiedInput"
	add_child(unified_input)

	audio_hooks = AudioHooksManager.new()
	add_child(audio_hooks)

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
	# 4 salas-âncora reais da Demo MVP (Frente A — Issue #9) + 2 salas sandbox legadas preservadas.
	scene_router.register_scene(SCENE_ASHPINE_MAIN_STREET, Callable(MainStreetBuilder, "build_room"))
	scene_router.register_scene(SCENE_RUSTY_LANTERN_BAR, Callable(BarLocalBuilder, "build_room"))
	scene_router.register_scene(SCENE_COOP_ARCHIVE_SHED, Callable(CoopShedBuilder, "build_room"))
	scene_router.register_scene(SCENE_HILLSIDE_TRAIL, Callable(HillsideTrailBuilder, "build_room"))
	scene_router.register_scene(SCENE_TEST_ROOM, Callable(TestRoomBuilder, "build_test_room"))
	scene_router.register_scene(SCENE_SECONDARY_ROOM, Callable(TestRoomBuilder, "build_secondary_room"))
	add_child(scene_router)

	player = PlayerController.new()
	player.configure(unified_input, player_stats)
	add_child(player)

	hud = GameHUD.new()
	add_child(hud)
	hud.bind_stats(player_stats)
	hud.set_localization(localization_manager)

	combat_hud = CombatHUD.new()
	add_child(combat_hud)

	investigation_hud = InvestigationHUD.new()
	add_child(investigation_hud)

	roguelike_hud = RoguelikeHUD.new()
	add_child(roguelike_hud)

	world_hud = WorldHUD.new()
	add_child(world_hud)

	padlock_overlay = PadlockPuzzleOverlay.new()
	add_child(padlock_overlay)

	demo_ending_overlay = DemoEndingOverlay.new()
	add_child(demo_ending_overlay)

	transition_fade = TransitionFadeOverlay.new()
	add_child(transition_fade)


## Conecta os sinais do input unificado, combate, investigação, diálogo, roguelike, mundo e roteador.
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
	unified_input.inventory_toggle_pressed.connect(_on_inventory_toggle_pressed)
	unified_input.map_toggle_pressed.connect(_on_map_toggle_pressed)
	unified_input.world_panel_toggle_pressed.connect(_on_world_panel_toggle_pressed)
	unified_input.flashlight_toggle_pressed.connect(_on_flashlight_toggle_pressed)

	player.footstep_triggered.connect(_on_player_footstep)

	padlock_overlay.unlock_requested.connect(_on_padlock_unlock_requested)
	padlock_overlay.close_requested.connect(_on_padlock_close_requested)
	demo_ending_overlay.continue_exploring_requested.connect(_on_demo_ending_continue_requested)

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
	investigation_hud.deduction_combine_many_requested.connect(_on_deduction_combine_many_requested)

	roguelike_hud.inventory_toggle_requested.connect(_on_inventory_toggle_pressed)
	roguelike_hud.map_toggle_requested.connect(_on_map_toggle_pressed)
	roguelike_hud.use_item_requested.connect(_on_use_inventory_item_requested)
	roguelike_hud.combine_items_requested.connect(_on_combine_inventory_items_requested)
	roguelike_hud.enter_or_exit_dungeon_requested.connect(_on_toggle_procedural_dungeon)
	roguelike_hud.navigate_room_requested.connect(_on_navigate_procedural_room_requested)

	world_hud.world_panel_toggle_requested.connect(_on_world_panel_toggle_pressed)
	world_hud.locale_selected.connect(_on_locale_selected)
	world_hud.travel_district_requested.connect(_on_travel_district_requested)
	world_hud.rest_requested.connect(_on_rest_requested)
	world_hud.enter_district_procedural_requested.connect(_on_enter_district_procedural_requested)
	world_hud.synthesis_session_requested.connect(_on_synthesis_session_requested)

	world_state_manager.world_state_changed.connect(_on_world_state_changed)
	localization_manager.locale_changed.connect(_on_locale_changed)

	dialogue_engine.dialogue_started.connect(_on_dialogue_updated)
	dialogue_engine.node_entered.connect(_on_dialogue_updated)
	dialogue_engine.dialogue_ended.connect(_on_dialogue_ended)

	investigation_journal.clue_added.connect(_on_journal_data_changed)
	investigation_journal.deduction_unlocked.connect(_on_journal_data_changed)
	investigation_journal.deduction_erased.connect(_on_journal_data_changed)
	investigation_journal.journal_reset.connect(_refresh_journal_ui)
	mental_skills.skills_changed.connect(_on_journal_data_changed)
	inventory_manager.inventory_changed.connect(_on_inventory_data_changed)
	player_stats.stats_changed.connect(_on_player_stats_changed)

	scene_router.scene_changed.connect(_on_scene_changed)


func _is_any_modal_open() -> bool:
	var inv_open: bool = investigation_hud != null and investigation_hud.is_modal_open()
	var rog_open: bool = roguelike_hud != null and roguelike_hud.is_modal_open()
	var wrd_open: bool = world_hud != null and world_hud.is_modal_open()
	var pad_open: bool = padlock_overlay != null and padlock_overlay.is_modal_open()
	var end_open: bool = demo_ending_overlay != null and demo_ending_overlay.is_modal_open()
	return inv_open or rog_open or wrd_open or pad_open or end_open


func _can_capture_cursor() -> bool:
	return not _is_any_modal_open()


func _on_toggle_cursor_pressed() -> void:
	if _is_headless():
		return
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif _can_capture_cursor():
		# Causa raiz (fix d70522c): nunca recapturar cursor com qualquer modal aberto.
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_flashlight_toggle_pressed() -> void:
	if _is_any_modal_open() or player == null:
		return
	var is_on: bool = player.toggle_flashlight()
	if audio_hooks != null:
		audio_hooks.play_sfx("flashlight_click")
	hud.set_status_message("Lanterna %s [F]." % ("ligada" if is_on else "desligada"))


func _on_player_footstep(surface_type: String) -> void:
	if audio_hooks != null:
		audio_hooks.play_footstep(surface_type)


func _is_demo_scene(scene_id: String) -> bool:
	return DEMO_SCENE_IDS.has(scene_id)


func _on_switch_room_pressed() -> void:
	# Ressalva 4: bloquear durante combate (incluindo VICTORY/DEFEAT) ou diálogo ativo.
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	var current_id: String = scene_router.get_current_scene_id()
	# Confirmação 2: nas 4 salas Demo MVP, Tab abre/fecha o Diário (pronto para DetectiveNotebookUI na Frente B).
	if _is_demo_scene(current_id):
		_on_journal_toggle_pressed()
		return
	_close_all_modals()
	var next_scene: String = (
		SCENE_SECONDARY_ROOM
		if current_id == SCENE_TEST_ROOM
		else SCENE_TEST_ROOM
	)
	var result: Dictionary = scene_router.transition_to(next_scene)
	if result["ok"]:
		player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
		_spawn_investigables_for_scene(next_scene)
		_sync_room_doors_from_flags()
		_sync_room_surface_and_ambience(next_scene)
		_refresh_roguelike_ui()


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
	slot.inventory = inventory_manager.export_state()
	slot.roguelike_state = {
		"seed": _dungeon_seed,
		"room_count": int(active_dungeon.get("room_count", DungeonGenerator.DEFAULT_ROOM_COUNT)),
		"step_counter": _dungeon_step_counter,
		"visited_rooms": _visited_proc_rooms.duplicate(),
		"looted_rooms": _looted_proc_rooms.duplicate(),
		"cleared_rooms": _cleared_proc_rooms.duplicate(),
	}
	slot.locale = localization_manager.get_locale()
	slot.world_state = world_state_manager.export_state()

	var result: Dictionary = save_manager.save_slot(QUICK_SAVE_SLOT, slot)
	if result["ok"]:
		hud.set_status_message("Save rápido v4 gravado no Slot %d (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
	else:
		hud.set_status_message("Falha ao salvar: %s" % str(result["error"]))


## Quick-load transacional v4 (Ressalva 3 + hardening 833782d):
## Valida locale, world_state, grafo procedural e scene_id ANTES de mutar qualquer estado vivo.
func _on_quick_load_pressed() -> void:
	var result: Dictionary = save_manager.load_slot(QUICK_SAVE_SLOT)
	if not result["ok"]:
		hud.set_status_message("Nenhum save válido no Slot %d (%s)." % [QUICK_SAVE_SLOT, str(result["error"])])
		return

	var slot: SaveSlotData = result["data"] as SaveSlotData

	# 1) Fase de preparação/validação (sem mutar SceneRouter, mundo, idioma, masmorra, inventário ou stats).
	if not LocalizationManager.is_supported_locale(slot.locale):
		hud.set_status_message("Falha ao carregar Slot %d (INVALID_LOCALE_PAYLOAD)." % QUICK_SAVE_SLOT)
		return

	var ws_check: Dictionary = SaveSchemaMigrator.validate_world_state_dict(slot.world_state)
	if not bool(ws_check.get("ok", false)):
		hud.set_status_message(
			"Falha ao carregar Slot %d (%s)." % [QUICK_SAVE_SLOT, str(ws_check.get("error", "INVALID_WORLD_STATE_PAYLOAD"))]
		)
		return

	var rstate: Dictionary = slot.roguelike_state
	var saved_seed: int = int(rstate.get("seed", 0))
	var saved_room_count: int = int(rstate.get("room_count", DungeonGenerator.DEFAULT_ROOM_COUNT))
	var candidate_dungeon: Dictionary = {}

	if saved_seed > 0:
		var gen_res: Dictionary = DungeonGenerator.generate(saved_seed, saved_room_count)
		if not bool(gen_res.get("ok", false)):
			hud.set_status_message(
				"Falha ao carregar Slot %d (%s)." % [QUICK_SAVE_SLOT, str(gen_res.get("error", "INVALID_DUNGEON"))]
			)
			return
		candidate_dungeon = gen_res["data"] as Dictionary

	var scene_valid: bool = false
	if DungeonTypes.is_procedural_room_id(slot.scene_id):
		scene_valid = (
			not candidate_dungeon.is_empty()
			and (candidate_dungeon["rooms"] as Dictionary).has(slot.scene_id)
		)
	else:
		scene_valid = scene_router.has_scene(slot.scene_id)

	if not scene_valid:
		hud.set_status_message("Falha ao carregar Slot %d (UNKNOWN_SCENE_ID:%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
		return

	# 2) Fase de commit transacional: só executa após 100% das validações passarem.
	var previous_seed: int = _dungeon_seed
	var previous_room_count: int = int(active_dungeon.get("room_count", 0))
	_close_all_modals()
	_stop_test_encounter()

	_apply_dungeon_to_router(candidate_dungeon, saved_seed, rstate)

	# Causa raiz (fix): se a seed ou o número de salas procedurais mudou, o mesmo proc_room_* tem
	# portas/paleta diferentes e precisa reconstruir a geometria 3D em WorldContainer.
	var procedural_graph_changed: bool = (
		DungeonTypes.is_procedural_room_id(slot.scene_id)
		and (previous_seed != saved_seed or previous_room_count != int(candidate_dungeon.get("room_count", 0)))
	)
	if scene_router.get_current_scene_id() != slot.scene_id or procedural_graph_changed:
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
	if coop_padlock != null:
		coop_padlock.set_unlocked(bool(dialogue_engine.get_flag("coop_padlock_solved", false)))
	inventory_manager.import_state(slot.inventory)
	world_state_manager.import_state(slot.world_state)
	localization_manager.set_locale(slot.locale)
	_spawn_investigables_for_scene(slot.scene_id)
	_sync_room_doors_from_flags()
	_sync_room_surface_and_ambience(slot.scene_id)
	# Causa raiz (fix): garante que GameHUD reflita sempre o idioma restaurado no quick-load v4.
	hud.update_stats_from_dict(player_stats.to_dict())
	_refresh_journal_ui()
	_refresh_roguelike_ui()
	_refresh_world_ui_and_atmosphere()
	hud.set_status_message("Slot %d carregado (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])


## Gera e entra em uma masmorra procedural determinística por seed (preservando salas fixas).
func start_procedural_dungeon(
	seed_value: int = DEFAULT_DUNGEON_SEED,
	room_count: int = DungeonGenerator.DEFAULT_ROOM_COUNT
) -> Dictionary:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE", "data": null}

	var gen_res: Dictionary = DungeonGenerator.generate(seed_value, room_count)
	if not bool(gen_res.get("ok", false)):
		return gen_res

	_close_all_modals()
	var dungeon: Dictionary = gen_res["data"] as Dictionary
	var start_id: String = str(dungeon["start_room_id"])
	var initial_state: Dictionary = {
		"seed": seed_value,
		"room_count": room_count,
		"step_counter": 0,
		"visited_rooms": [start_id],
		"looted_rooms": [],
		"cleared_rooms": [],
	}
	_apply_dungeon_to_router(dungeon, seed_value, initial_state)

	var tr: Dictionary = scene_router.transition_to(start_id)
	if not bool(tr.get("ok", false)):
		return tr

	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	_spawn_investigables_for_scene(start_id)
	_refresh_roguelike_ui()
	return {"ok": true, "error": "", "data": dungeon}


## Navega para uma sala vizinha conectada dentro da masmorra procedural ativa.
func navigate_to_procedural_room(target_room_id: String) -> Dictionary:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE", "data": null}
	if active_dungeon.is_empty() or not (active_dungeon["rooms"] as Dictionary).has(target_room_id):
		return {"ok": false, "error": "UNKNOWN_PROCEDURAL_ROOM:" + target_room_id, "data": null}

	var current_id: String = scene_router.get_current_scene_id()
	# Causa raiz (fix): exige que o jogador já esteja em uma sala procedural válida antes de
	# navegar entre salas, impedindo teleporte direto de test_room para BOSS_LAIR sem adjacência.
	if not DungeonTypes.is_procedural_room_id(current_id) or not (active_dungeon["rooms"] as Dictionary).has(current_id):
		return {"ok": false, "error": "NOT_IN_PROCEDURAL_DUNGEON", "data": null}

	var cur_exits: Dictionary = ((active_dungeon["rooms"] as Dictionary)[current_id] as Dictionary).get("exits", {}) as Dictionary
	if not cur_exits.values().has(target_room_id):
		return {"ok": false, "error": "ROOM_NOT_ADJACENT", "data": null}

	_close_all_modals()
	var tr: Dictionary = scene_router.transition_to(target_room_id)
	if not bool(tr.get("ok", false)):
		return tr

	_dungeon_step_counter += 1
	if not _visited_proc_rooms.has(target_room_id):
		_visited_proc_rooms.append(target_room_id)

	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	_spawn_investigables_for_scene(target_room_id)

	var room_data: Dictionary = (active_dungeon["rooms"] as Dictionary)[target_room_id] as Dictionary
	var encounter_res: Dictionary = encounter_director.evaluate_room_entry(
		room_data,
		_dungeon_seed,
		_dungeon_step_counter,
		_cleared_proc_rooms.has(target_room_id)
	)
	if bool(encounter_res.get("triggered", false)):
		var enemies: Array[CombatEnemy] = encounter_res["enemies"] as Array[CombatEnemy]
		_start_combat_with_enemies(enemies)

	_refresh_roguelike_ui()
	return {
		"ok": true,
		"error": "",
		"data": {
			"room_id": target_room_id,
			"encounter": encounter_res,
		},
	}


func _apply_dungeon_to_router(dungeon: Dictionary, seed_val: int, rstate: Dictionary) -> void:
	# Ressalva 2: limpa sempre as salas proc_room_* antigas antes de registrar nova seed.
	scene_router.unregister_scenes_with_prefix(DungeonTypes.PROC_ROOM_PREFIX)
	active_dungeon = dungeon.duplicate(true)
	_dungeon_seed = seed_val
	_dungeon_step_counter = int(rstate.get("step_counter", 0))
	_visited_proc_rooms = _to_typed_string_array(rstate.get("visited_rooms", []))
	_looted_proc_rooms = _to_typed_string_array(rstate.get("looted_rooms", []))
	_cleared_proc_rooms = _to_typed_string_array(rstate.get("cleared_rooms", []))
	encounter_director.reset_cooldown()

	if active_dungeon.has("rooms") and active_dungeon["rooms"] is Dictionary:
		var rooms: Dictionary = active_dungeon["rooms"] as Dictionary
		for room_id_var: Variant in rooms.keys():
			var room_id: String = str(room_id_var)
			var room_copy: Dictionary = (rooms[room_id] as Dictionary).duplicate(true)
			scene_router.register_scene(
				room_id,
				func() -> Node3D: return ProceduralRoomBuilder.build_room(room_copy)
			)


func _on_toggle_procedural_dungeon() -> void:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	var current_id: String = scene_router.get_current_scene_id()
	if DungeonTypes.is_procedural_room_id(current_id):
		_close_all_modals()
		var return_scene: String = initial_scene_id if scene_router.has_scene(initial_scene_id) else SCENE_TEST_ROOM
		var tr: Dictionary = scene_router.transition_to(return_scene)
		if bool(tr.get("ok", false)):
			player.set_spawn_position(_get_default_spawn_for_scene(return_scene), 0.0)
			_spawn_investigables_for_scene(return_scene)
			_sync_room_doors_from_flags()
			_sync_room_surface_and_ambience(return_scene)
			_refresh_roguelike_ui()
		return

	# Causa raiz (fix): quando já existe uma masmorra ativa, reentrar a partir da sala fixa deve
	# retomar o progresso preservado (salas visitadas/saqueadas/limpas e room_count) em vez de resetar.
	if not active_dungeon.is_empty():
		var start_id: String = str(active_dungeon.get("start_room_id", DungeonTypes.PROC_ROOM_PREFIX + "0"))
		if scene_router.has_scene(start_id):
			_close_all_modals()
			var resume_tr: Dictionary = scene_router.transition_to(start_id)
			if bool(resume_tr.get("ok", false)):
				if not _visited_proc_rooms.has(start_id):
					_visited_proc_rooms.append(start_id)
				player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
				_spawn_investigables_for_scene(start_id)
				_refresh_roguelike_ui()
			return

	var seed_to_use: int = _dungeon_seed if _dungeon_seed > 0 else DEFAULT_DUNGEON_SEED
	start_procedural_dungeon(seed_to_use, DungeonGenerator.DEFAULT_ROOM_COUNT)


## Entra na ala procedural mutável de um distrito em estado CORROMPIDA (+1 bloco),
## usando a seed estável do distrito no WorldStateManager (LEVEL_DESIGN.md §4).
func enter_district_procedural_wing(district_id: String = "") -> Dictionary:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE", "data": null}

	var target_id: String = (
		district_id
		if not district_id.is_empty()
		else world_state_manager.get_active_district_id()
	)
	var dist_seed: int = world_state_manager.get_procedural_seed_for_district(target_id)
	if dist_seed <= 0:
		return {"ok": false, "error": "DISTRICT_NOT_PROCEDURAL_OR_NOT_CORRUPTED:" + target_id, "data": null}

	var room_count: int = world_state_manager.get_procedural_room_count_for_district(target_id)
	var enter_res: Dictionary = start_procedural_dungeon(dist_seed, room_count)
	if not bool(enter_res.get("ok", false)):
		return enter_res

	world_state_manager.on_procedural_wing_explored(target_id)
	return {
		"ok": true,
		"error": "",
		"data": {
			"district_id": target_id,
			"seed": dist_seed,
			"dungeon": enter_res["data"],
		},
	}


func _on_navigate_procedural_room_requested(target_room_id: String) -> void:
	var res: Dictionary = navigate_to_procedural_room(target_room_id)
	if not bool(res.get("ok", false)):
		roguelike_hud.set_map_feedback("Navegação bloqueada: %s" % str(res.get("error", "")))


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
	var enemy_a: CombatEnemy = CombatEnemy.create_sporling_worker("sporling_1")
	var enemy_b: CombatEnemy = CombatEnemy.create_carapace_stalker("stalker_1")
	_start_combat_with_enemies([enemy_a, enemy_b])


func _start_combat_with_enemies(enemies: Array[CombatEnemy]) -> void:
	# Causa raiz (fix): valida lista de inimigos e retorno de start_combat() para não travar WASD
	# nem desativar investigáveis se o encontro falhar ao iniciar.
	if enemies.is_empty():
		return

	_close_all_modals()
	_set_investigables_enabled(false)
	_clear_enemy_targets()

	# Se o protagonista morreu em um teste anterior, restaura os atributos para novo encontro.
	if player_stats.hp <= 0:
		player_stats.apply_dict(PlayerStats.new().to_dict())

	var start_res: Dictionary = combat_manager.start_combat(player_stats, enemies)
	if not bool(start_res.get("ok", false)):
		_set_investigables_enabled(true)
		_sync_player_locks_and_cursor()
		return

	var count: int = enemies.size()
	for idx: int in range(count):
		var enemy: CombatEnemy = enemies[idx]
		var x_offset: float = 0.0 if count == 1 else lerpf(-1.8, 1.8, float(idx) / float(count - 1))
		var tint: Color = Color(0.28, 0.44, 0.30) if idx % 2 == 0 else Color(0.36, 0.30, 0.44)
		_spawn_enemy_target(enemy, Vector3(x_offset, 0.0, -2.5), tint)

	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	if world_hud != null:
		world_hud.set_combat_suppressed(true)
	_sync_player_locks_and_cursor()
	hud.set_status_message(
		"COMBATE 1v%d (WASD consome Stamina) | Clique/[1]: .38 | [2..5]: Equipamentos | [I]: Phármakon | Espaço: Turno | C: Sair"
		% count
	)


func _stop_test_encounter() -> void:
	_clear_enemy_targets()
	if roguelike_hud != null:
		roguelike_hud.close_all_modals()
	if combat_manager != null:
		combat_manager.stop_combat()
	if combat_hud != null:
		combat_hud.update_from_snapshot(combat_manager.get_state_snapshot())
	if world_hud != null:
		world_hud.set_combat_suppressed(false)
	_set_investigables_enabled(true)
	_sync_player_locks_and_cursor()


func _spawn_enemy_target(
	enemy: CombatEnemy,
	pos: Vector3,
	tint: Color,
	billboard_texture_path: String = "",
	hide_label: bool = false
) -> void:
	var target_node: EnemyTarget3D = EnemyTarget3D.new()
	target_node.bind_enemy(enemy, tint)
	if not billboard_texture_path.is_empty():
		target_node.configure_billboard(billboard_texture_path, 1.95, hide_label)
	combat_targets_container.add_child(target_node)
	target_node.global_position = pos
	_enemy_targets[enemy.enemy_id] = target_node


## Inicia o 1º combate oficial do Ato 1 na Trilha da Encosta: Trabalhador Mutado (Estágio 3).
func start_trail_worker_encounter() -> Dictionary:
	if _is_combat_ui_open() or _is_any_modal_open():
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE"}

	_close_all_modals()
	_set_investigables_enabled(false)
	_clear_enemy_targets()
	_is_trail_worker_encounter = true

	if player_stats.hp <= 0:
		player_stats.apply_dict(PlayerStats.new().to_dict())

	var worker: CombatEnemy = CombatEnemy.create_sporling_worker("trail_worker_stage3")
	worker.display_name = "Trabalhador Mutado (Estágio 3)"
	var start_res: Dictionary = combat_manager.start_combat(player_stats, [worker])
	if not bool(start_res.get("ok", false)):
		_is_trail_worker_encounter = false
		_set_investigables_enabled(true)
		_sync_player_locks_and_cursor()
		return start_res

	var spawn_x: float = HillsideTrailBuilder.sample_center_x_at_z(-2.0)
	var spawn_y: float = HillsideTrailBuilder.sample_elevation_at_z(-2.0)
	_spawn_enemy_target(
		worker,
		Vector3(spawn_x, spawn_y, -2.0),
		Color(0.32, 0.44, 0.34),
		DemoRoomAssets.SPR_ENEMY_WORKER_STAGE3,
		true
	)

	var p_z: float = 2.8
	player.set_spawn_position(
		Vector3(HillsideTrailBuilder.sample_center_x_at_z(p_z), HillsideTrailBuilder.sample_elevation_at_z(p_z) + 0.15, p_z),
		0.0
	)
	if world_hud != null:
		world_hud.set_combat_suppressed(true)
	_sync_player_locks_and_cursor()
	hud.set_status_message("TRABALHADOR MUTADO (ESTÁGIO 3) | [1]: .38 | [2]: Lanterna | [3]: Barra de Ferro | [4]: Kit Extração | Espaço: Turno")
	return {"ok": true, "error": ""}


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

	if scene_id == SCENE_ASHPINE_MAIN_STREET:
		_add_investigable({
			"investigable_id": "obj_john_sedan",
			"display_name": "Sedan do John (Porta-luvas)",
			"interaction_kind": "dialogue",
			"dialogue_id": "john_sedan",
			"show_floating_label": false,
			"hide_visual_mesh": true,
			"size": Vector3(2.2, 1.4, 4.5),
		}, Vector3(-4.0, 0.0, 16.0))

		_add_investigable({
			"investigable_id": "npc_sam_delgado",
			"display_name": "Sam Delgado — Delgado's General Store",
			"interaction_kind": "dialogue",
			"dialogue_id": "sam_delgado",
			"billboard_texture_path": DemoRoomAssets.SPR_NPC_SAM_STORE,
			"billboard_height": 1.78,
			"show_floating_label": false,
			"size": Vector3(0.8, 1.75, 0.6),
		}, Vector3(6.9, 0.15, 6.2))

		_add_investigable({
			"investigable_id": "npc_sheriff_hub",
			"display_name": "Xerife Arthur Graves",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_SHERIFF_GRAVES,
			"billboard_height": 1.84,
			"show_floating_label": false,
			"size": Vector3(0.8, 1.8, 0.6),
		}, Vector3(-6.2, 0.15, -13.5))

	elif scene_id == SCENE_RUSTY_LANTERN_BAR:
		_add_investigable({
			"investigable_id": "npc_martha_bar",
			"display_name": "Martha Kowalski",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_MARTHA_BAR,
			"billboard_height": 1.76,
			"show_floating_label": false,
			"size": Vector3(0.8, 1.75, 0.6),
		}, Vector3(-1.4, 0.0, -2.8))

		_add_investigable({
			"investigable_id": "npc_clara_bar",
			"display_name": "Clara Kowalski",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_CLARA_BAR,
			"billboard_height": 1.68,
			"show_floating_label": false,
			"size": Vector3(0.75, 1.7, 0.6),
		}, Vector3(0.6, 0.0, -2.9))

		_add_investigable({
			"investigable_id": "npc_sheriff_bar",
			"display_name": "Xerife Arthur Graves",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_SHERIFF_GRAVES,
			"billboard_height": 1.84,
			"show_floating_label": false,
			"size": Vector3(0.8, 1.8, 0.6),
		}, Vector3(2.4, 0.0, 1.6))

		_add_investigable({
			"investigable_id": "obj_bar_radio",
			"display_name": "Rádio AM 91.4",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_radio",
			"show_floating_label": false,
			"color": Color("#4A3E33"),
			"size": Vector3(0.55, 0.35, 0.35),
		}, Vector3(-3.1, 1.05, -1.6))

		_add_investigable({
			"investigable_id": "obj_bar_phone",
			"display_name": "Telefone de Disco (Cap. Miller)",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_phone",
			"show_floating_label": false,
			"color": Color("#2A2A2D"),
			"size": Vector3(0.4, 0.3, 0.4),
		}, Vector3(0.9, 1.05, -1.6))

		_add_investigable({
			"investigable_id": "obj_bar_workbench",
			"display_name": "Bancada de Síntese 1 (+1 Bloco)",
			"interaction_kind": "action",
			"custom_action": "bar_workbench",
			"show_floating_label": false,
			"hide_visual_mesh": true,
			"size": Vector3(1.8, 1.0, 0.9),
		}, Vector3(4.4, 0.0, -4.2))

		_add_investigable({
			"investigable_id": "obj_bar_rest_bed",
			"display_name": "Quarto dos Fundos — Descansar",
			"interaction_kind": "action",
			"custom_action": "bar_rest",
			"show_floating_label": false,
			"hide_visual_mesh": true,
			"size": Vector3(1.3, 0.9, 2.1),
		}, Vector3(4.8, 0.0, -1.8))

	elif scene_id == SCENE_COOP_ARCHIVE_SHED:
		# Estações oficiais do Puzzle 74-09-13 (ROOMS/galpao_cooperativa.md §§3 e 6).
		_add_investigable({
			"investigable_id": "obj_coop_newspaper",
			"display_name": "Recorte de Jornal — Mesa de Triagem (Ano 74)",
			"interaction_kind": "clue",
			"clue_id": "clue_coop_drilling_news",
			"passive_skill_id": "mycelium_trail",
			"passive_difficulty": 7,
			"passive_note": "O mofo nos motores não é bolor comum — são hifas rígidas ligadas ao acidente de 74 na mineradora.",
			"show_floating_label": false,
			"color": Color("#8E836B"),
			"size": Vector3(0.55, 0.35, 0.55),
		}, Vector3(-5.6, 0.85, 2.2))

		_add_investigable({
			"investigable_id": "obj_coop_manifest",
			"display_name": "Guia de Entrega Química — Doca (Lote 09)",
			"interaction_kind": "clue",
			"clue_id": "clue_coop_chemical_batch",
			"passive_skill_id": "badge_voice",
			"passive_difficulty": 7,
			"passive_note": "A rubrica oficial do condado ao lado do Lote 09 pertence ao Xerife Arthur Graves.",
			"show_floating_label": false,
			"color": Color("#8A7754"),
			"size": Vector3(0.55, 0.45, 0.55),
		}, Vector3(5.0, 0.0, -3.1))

		_add_investigable({
			"investigable_id": "obj_coop_ledger",
			"display_name": "Livro de Ponto Agrícola — Escritório (Total 13)",
			"interaction_kind": "clue",
			"clue_id": "clue_coop_ledger_names",
			"passive_skill_id": "ash_memory",
			"passive_difficulty": 7,
			"passive_note": "O livro ficou aberto no meio de uma frase — 13 trabalhadores sem baixa, incluindo um Kowalski.",
			"show_floating_label": false,
			"color": Color("#9A8E74"),
			"size": Vector3(0.5, 0.35, 0.5),
		}, Vector3(-6.0, 0.85, -4.0))

		_add_investigable({
			"investigable_id": "obj_coop_drain",
			"display_name": "Ralo da Doca com Lama Verde",
			"interaction_kind": "clue",
			"clue_id": "clue_drain_to_wells",
			"passive_skill_id": "plague_taxonomy",
			"passive_difficulty": 7,
			"passive_note": "Solvente orgânico e resina escorrem do tambor tombado direto para a drenagem dos poços.",
			"show_floating_label": false,
			"color": Color("#5C7A5E"),
			"size": Vector3(0.6, 0.35, 0.6),
		}, Vector3(3.4, 0.0, -1.2))

		if not inventory_manager.has_item("crowbar", 1):
			_add_investigable({
				"investigable_id": "obj_coop_crowbar",
				"display_name": "Barra de Ferro Enferrujada",
				"interaction_kind": "pickup",
				"pickup_item_id": "crowbar",
				"pickup_quantity": 1,
				"show_floating_label": false,
				"color": Color("#686F75"),
				"size": Vector3(0.35, 0.9, 0.35),
			}, Vector3(6.8, 0.0, 1.8))

		if not inventory_manager.has_item("extraction_kit", 1):
			_add_investigable({
				"investigable_id": "obj_coop_extraction_kit",
				"display_name": "Kit de Extração de Esporos",
				"interaction_kind": "pickup",
				"pickup_item_id": "extraction_kit",
				"pickup_quantity": 1,
				"show_floating_label": false,
				"color": Color("#5D8E7A"),
				"size": Vector3(0.45, 0.35, 0.45),
			}, Vector3(-7.0, 0.85, -4.0))

		_add_investigable({
			"investigable_id": "obj_coop_locked_cabinet",
			"display_name": "Armário de Arquivos (Cadeado 74-09-13)",
			"interaction_kind": "action",
			"custom_action": "open_padlock",
			"show_floating_label": false,
			"hide_visual_mesh": true,
			"size": Vector3(1.6, 2.0, 0.9),
		}, Vector3(-2.4, 0.0, -5.85))

	elif scene_id == SCENE_HILLSIDE_TRAIL:
		if not bool(dialogue_engine.get_flag("trail_worker_defeated", false)):
			var w_z: float = -2.0
			_add_investigable({
				"investigable_id": "npc_trail_mutant_worker",
				"display_name": "Trabalhador Mutado (Estágio 3)",
				"interaction_kind": "action",
				"custom_action": "start_trail_worker_combat",
				"billboard_texture_path": DemoRoomAssets.SPR_ENEMY_WORKER_STAGE3,
				"billboard_height": 1.95,
				"show_floating_label": false,
				"size": Vector3(1.0, 1.9, 0.8),
			}, Vector3(HillsideTrailBuilder.sample_center_x_at_z(w_z), HillsideTrailBuilder.sample_elevation_at_z(w_z), w_z))

	elif scene_id == SCENE_TEST_ROOM:
		_add_investigable({
			"investigable_id": "obj_mycelium",
			"display_name": "Amostra de Micélio",
			"interaction_kind": "clue",
			"clue_id": "mycelium_sample",
			"passive_skill_id": "plague_taxonomy",
			"passive_difficulty": 8,
			"passive_note": "Esporos da cepa Cordyceps-M — a quitina reage violentamente ao Soro Corrosivo.",
			"color": Color(0.84, 0.72, 0.24),
			"size": Vector3(0.65, 0.65, 0.65),
		}, Vector3(-4.2, 0.0, 1.0))

		_add_investigable({
			"investigable_id": "obj_torn_note",
			"display_name": "Bilhete Rasgado",
			"interaction_kind": "clue",
			"clue_id": "torn_note",
			"passive_skill_id": "mycelium_trail",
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
	elif DungeonTypes.is_procedural_room_id(scene_id) and active_dungeon.has("rooms"):
		var rooms: Dictionary = active_dungeon["rooms"] as Dictionary
		if rooms.has(scene_id) and not _looted_proc_rooms.has(scene_id):
			var room_data: Dictionary = rooms[scene_id] as Dictionary
			var rtype: int = int(room_data.get("room_type", DungeonTypes.RoomType.EXPLORATION))
			if rtype != DungeonTypes.RoomType.SAFE_HUB:
				_add_investigable({
					"investigable_id": "loot_" + scene_id,
					"display_name": "Caixa de Suprimentos",
					"interaction_kind": "loot",
					"color": Color(0.88, 0.68, 0.22),
					"size": Vector3(0.8, 0.6, 0.6),
				}, Vector3(-3.2, 0.0, -1.5))

	_set_investigables_enabled(not _is_combat_ui_open())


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
	# Ajuste 4: desabilita também todas as colisões de InteractiveDoor3D durante combate/VICTORY/DEFEAT.
	_set_room_doors_enabled(enabled)


func _set_room_doors_enabled(enabled: bool) -> void:
	if scene_router == null:
		return
	var room_node: Node = scene_router.get_current_scene_node()
	if room_node == null or not is_instance_valid(room_node):
		return
	for node: Node in room_node.find_children("*", "InteractiveDoor3D", true, false):
		var door: InteractiveDoor3D = node as InteractiveDoor3D
		if door != null:
			door.set_interaction_enabled(enabled)


## Encontra uma InteractiveDoor3D pelo door_id na sala ativa.
func find_door_in_current_room(door_id: String) -> InteractiveDoor3D:
	if scene_router == null or door_id.is_empty():
		return null
	var room_node: Node = scene_router.get_current_scene_node()
	if room_node == null or not is_instance_valid(room_node):
		return null
	for node: Node in room_node.find_children("*", "InteractiveDoor3D", true, false):
		var door: InteractiveDoor3D = node as InteractiveDoor3D
		if door != null and door.door_id == door_id:
			return door
	return null


## Executa interação segura com uma InteractiveDoor3D (respeitando combate/modais/yohaku/relógio).
func interact_with_door(door: InteractiveDoor3D) -> Dictionary:
	if door == null or not is_instance_valid(door):
		return {"ok": false, "error": "INVALID_DOOR"}
	# Ajuste 4: bloqueia interação de porta em combate, VICTORY/DEFEAT, diálogo ou qualquer modal aberto.
	if _is_combat_ui_open() or _is_any_modal_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE"}
	if transition_fade != null and transition_fade.is_transitioning():
		return {"ok": false, "error": "TRANSITION_IN_PROGRESS"}

	var is_day: bool = world_state_manager.get_clock().get_period() == WorldTypes.DayPeriod.DAY
	var eval: Dictionary = door.evaluate_interaction(inventory_manager, player_stats, is_day)
	var sfx_id: String = str(eval.get("sfx_id", ""))
	if audio_hooks != null and not sfx_id.is_empty():
		audio_hooks.play_sfx(sfx_id)

	var action: String = str(eval.get("action", ""))
	match action:
		"rest_motel":
			# Ajuste 2: descanso alternativo no Pinecrest Motel via contrato oficial rest_at_hub().
			var fade_sec: float = float(eval.get("fade_duration", InteractiveDoor3D.YOHAKU_INTRA_SECONDS))
			transition_fade.run_yohaku_cut(fade_sec, func() -> void:
				var rest_res: Dictionary = world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, player_stats)
				if bool(rest_res.get("ok", false)):
					hud.set_status_message(
						"Descanso no Pinecrest Motel (+%d HP, +%d STM, +%d Sanidade)." % [
							int(rest_res["data"]["hp_recovered"]),
							int(rest_res["data"]["stamina_recovered"]),
							int(rest_res["data"]["sanity_recovered"]),
						]
					)
				else:
					hud.set_status_message("Descanso indisponível: %s" % str(rest_res.get("error", "")))
			)
			return {"ok": true, "action": "rest_motel", "fade_duration": fade_sec}

		"day_shop":
			dialogue_engine.start_dialogue(Act1DemoData.build_sam_delgado_dialogue(true))
			return {"ok": true, "action": "day_shop"}

		"transition", "unlocked_and_transition":
			if bool(eval.get("unlocked_now", false)) and not door.unlock_flag_id.is_empty():
				dialogue_engine.set_flag(door.unlock_flag_id, true)
			var fade_sec: float = float(eval.get("fade_duration", InteractiveDoor3D.YOHAKU_INTRA_SECONDS))
			var target_scene: String = door.target_scene_id
			var target_spawn: Vector3 = door.target_spawn_position
			var target_yaw: float = door.target_spawn_yaw
			var target_district: String = door.target_district_id
			var is_inter: bool = door.door_state == InteractiveDoor3D.DoorState.OPEN_INTER
			var unlocked_msg: String = str(eval.get("message", ""))

			transition_fade.run_yohaku_cut(fade_sec, func() -> void:
				_execute_door_room_change(target_scene, target_spawn, target_yaw, target_district, is_inter, unlocked_msg)
			)
			return {"ok": true, "action": action, "fade_duration": fade_sec, "target_scene_id": target_scene}

		"locked_miasma":
			# Ajuste 4: empurrão físico seguro respeitando move_and_slide() (nunca atravessa paredes/taludes).
			var push_dir: Vector3 = door.global_transform.basis.z
			player.apply_pushback(push_dir, 1.1)
			investigation_journal.add_clue_by_id("clue_miasma_barrier")
			hud.set_status_message(str(eval.get("message", "")))
			if door.action_kind == "demo_ending_barrier":
				_show_demo_act1_ending()
			return {"ok": false, "action": "locked_miasma", "sanity_delta": int(eval.get("sanity_delta", 0))}

		_:
			var msg: String = str(eval.get("message", ""))
			if not msg.is_empty():
				hud.set_status_message(msg)
			return {"ok": false, "action": action, "message": msg}


func _execute_door_room_change(
	target_scene: String,
	target_spawn: Vector3,
	target_yaw: float,
	target_district: String,
	is_inter: bool,
	banner_msg: String
) -> void:
	if not scene_router.has_scene(target_scene):
		return
	_close_all_modals()
	if is_inter and not target_district.is_empty():
		world_state_manager.travel_to_district(target_district)
	else:
		world_state_manager.record_minor_action("intra_door:" + target_scene)

	var tr: Dictionary = scene_router.transition_to(target_scene)
	if not bool(tr.get("ok", false)):
		return
	player.set_spawn_position(target_spawn, target_yaw)
	_spawn_investigables_for_scene(target_scene)
	_sync_room_doors_from_flags()
	_sync_room_surface_and_ambience(target_scene)
	_refresh_roguelike_ui()
	_refresh_world_ui_and_atmosphere()
	if not banner_msg.is_empty():
		hud.set_status_message(banner_msg)


## Tenta resolver o cadeado 74-09-13 da Cooperativa (usado pela UI e testes GUT).
## Confirmação 1: erro de combinação aplica -3 Sanidade sem travar o puzzle (galpao_cooperativa.md §3).
func try_solve_coop_padlock(dial_1: String, dial_2: String, dial_3: String) -> Dictionary:
	var res: Dictionary = coop_padlock.try_unlock(dial_1, dial_2, dial_3)
	if bool(res.get("unlocked", false)):
		if audio_hooks != null:
			audio_hooks.play_sfx("door_unlock_key")
		dialogue_engine.set_flag("coop_padlock_solved", true)
		if not inventory_manager.has_item("missing_persons_files", 1):
			inventory_manager.add_item("missing_persons_files", 1)
		if not inventory_manager.has_item("rural_map", 1):
			inventory_manager.add_item("rural_map", 1)
		investigation_journal.add_clue_by_id("clue_missing_persons_files")
		# Dispara alerta preditivo WARNING no Distrito 2 (Rádio AM 91.4 de Nora Bell).
		world_state_manager.trigger_district_warning("district_2")
		padlock_overlay.close_modal()
		_sync_player_locks_and_cursor()
		hud.set_status_message("Armário 74-09-13 aberto! Coletados: Fichas dos Desaparecidos + Mapa Rural. [Rádio AM: Distrito 2 em ALERTA]")
	else:
		if audio_hooks != null:
			audio_hooks.play_sfx("door_locked_rattle")
		if str(res.get("error", "")) == "WRONG_COMBINATION" and player_stats != null:
			player_stats.set_sanity(player_stats.sanity - 3)
			padlock_overlay.set_feedback("Clique seco — combinação incorreta (%s) (-3 Sanidade). Tente novamente." % str(res.get("code", "")))
		else:
			padlock_overlay.set_feedback("Combinação inválida (%s). Tente novamente." % str(res.get("code", "")))
	return res


func _on_padlock_unlock_requested(dial_1: String, dial_2: String, dial_3: String) -> void:
	try_solve_coop_padlock(dial_1, dial_2, dial_3)


func _on_padlock_close_requested() -> void:
	padlock_overlay.close_modal()
	_sync_player_locks_and_cursor()


func _on_demo_ending_continue_requested() -> void:
	demo_ending_overlay.close_modal()
	_sync_player_locks_and_cursor()


func _show_demo_act1_ending() -> void:
	var worker_done: bool = bool(dialogue_engine.get_flag("trail_worker_defeated", false))
	var d2_state: int = world_state_manager.get_district_state("district_2")
	var d2_label: String = "ALERTA (Rádio AM)" if d2_state == WorldTypes.DistrictState.WARNING else ("CORROMPIDA" if d2_state == WorldTypes.DistrictState.CORRUPTED else "NORMAL")
	var summary: String = (
		"Você atingiu a Barreira de Miasma no topo da Trilha da Encosta (+4.0m — Distrito 4).\n\n"
		+ "• Armário 74-09-13 resolvido: %s\n" % ("Sim" if coop_padlock.is_unlocked() else "Não")
		+ "• Trabalhador Mutado (Estágio 3) vencido: %s\n" % ("Sim" if worker_done else "Não")
		+ "• Estado do Distrito 2 (Cooperativa): %s\n" % d2_label
		+ "• Pistas registradas no Diário: %d\n\n" % investigation_journal.get_collected_clue_ids().size()
		+ "Fim do recorte jogável do Ato 1 (Demo MVP). Obrigado por jogar!"
	)
	demo_ending_overlay.show_ending(summary)
	_sync_player_locks_and_cursor()


func _on_interact_pressed() -> void:
	if _is_combat_ui_open() or _is_any_modal_open():
		return

	_last_interaction_result = InteractionCaster.cast_from_camera(
		player.get_camera(),
		InteractionCaster.DEFAULT_MAX_RANGE,
		[player.get_rid()]
	)
	if not bool(_last_interaction_result.get("hit", false)):
		return

	# 1) Interação com porta arquitetônica InteractiveDoor3D.
	var hit_door_id: String = str(_last_interaction_result.get("door_id", ""))
	if not hit_door_id.is_empty():
		var door: InteractiveDoor3D = find_door_in_current_room(hit_door_id)
		if door != null:
			interact_with_door(door)
		return

	var inv_id: String = str(_last_interaction_result.get("investigable_id", ""))
	if not _investigable_nodes.has(inv_id):
		return
	var target: InvestigableObject3D = _investigable_nodes[inv_id] as InvestigableObject3D
	if not is_instance_valid(target):
		return

	if target.interaction_kind == "dialogue":
		_start_dialogue_for_investigable(target)
		return

	if target.interaction_kind == "loot":
		_collect_room_loot(scene_router.get_current_scene_id(), target)
		return

	if target.interaction_kind == "pickup":
		if not target.pickup_item_id.is_empty():
			inventory_manager.add_item(target.pickup_item_id, target.pickup_quantity)
			var def: ItemData = inventory_manager.get_item_definition(target.pickup_item_id)
			var item_label: String = def.display_name if def != null else target.pickup_item_id
			target.set_interaction_enabled(false)
			target.visible = false
			investigation_hud.update_interaction_prompt({})
			hud.set_status_message("Equipamento obtido: %s." % item_label)
		return

	if target.interaction_kind == "action":
		_execute_custom_investigable_action(target)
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
		# Causa raiz (fix): propaga max_sanity para respeitar limiares proporcionais 50%/30%.
		var passive: Dictionary = mental_skills.check_passive(
			target.passive_skill_id,
			target.passive_difficulty,
			player_stats.sanity,
			player_stats.max_sanity
		)
		if bool(passive.get("passed", false)) and not target.passive_note.is_empty():
			msg += " [%s]: %s" % [str(passive["skill_label"]), target.passive_note]
	hud.set_status_message(msg)


func _start_dialogue_for_investigable(target: InvestigableObject3D) -> void:
	match target.dialogue_id:
		"bar_martha":
			if inventory_manager.has_item("missing_persons_files", 1):
				dialogue_engine.start_dialogue(Act1DemoData.build_bar_post_coop_dialogue())
			else:
				dialogue_engine.start_dialogue(Act1DemoData.build_bar_arrival_dialogue())
		"bar_phone":
			dialogue_engine.start_dialogue(Act1DemoData.build_bar_phone_dialogue())
		"bar_radio":
			if audio_hooks != null:
				audio_hooks.play_sfx("radio_static_burst")
			dialogue_engine.start_dialogue(Act1DemoData.build_bar_radio_dialogue(world_state_manager, localization_manager))
		"sam_delgado":
			var is_day: bool = world_state_manager.get_clock().get_period() == WorldTypes.DayPeriod.DAY
			dialogue_engine.start_dialogue(Act1DemoData.build_sam_delgado_dialogue(is_day))
		"john_sedan":
			dialogue_engine.start_dialogue(Act1DemoData.build_john_sedan_dialogue(inventory_manager.has_item("revolver_38", 1)))
		_:
			dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())


func _execute_custom_investigable_action(target: InvestigableObject3D) -> void:
	match target.custom_action:
		"open_padlock":
			if coop_padlock.is_unlocked():
				hud.set_status_message("O armário 74-09-13 já foi aberto.")
				return
			_close_all_modals()
			padlock_overlay.open_puzzle(coop_padlock, player_stats.sanity, player_stats.max_sanity)
			_sync_player_locks_and_cursor()
		"bar_rest":
			# Ajuste 2: usa o contrato oficial rest_at_hub(WorldTypes.REST_LOCATION_BAR, player_stats).
			transition_fade.run_yohaku_cut(InteractiveDoor3D.YOHAKU_INTRA_SECONDS, func() -> void:
				var rest_res: Dictionary = world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_BAR, player_stats)
				if bool(rest_res.get("ok", false)):
					hud.set_status_message(
						"Descanso no Bar concluído (+%d HP, +%d STM, +%d Sanidade)." % [
							int(rest_res["data"]["hp_recovered"]),
							int(rest_res["data"]["stamina_recovered"]),
							int(rest_res["data"]["sanity_recovered"]),
						]
					)
				else:
					hud.set_status_message("Descanso no Bar indisponível: %s" % str(rest_res.get("error", "")))
			)
		"bar_workbench":
			var res: Dictionary = world_state_manager.on_synthesis_session_completed()
			if bool(res.get("ok", false)):
				hud.set_status_message("Sessão na Bancada de Síntese 1 concluída (+1 bloco). Abra [I] para combinar compostos.")
		"start_trail_worker_combat":
			start_trail_worker_encounter()


func _collect_room_loot(room_id: String, chest_node: InvestigableObject3D) -> void:
	if _looted_proc_rooms.has(room_id) or not active_dungeon.has("rooms"):
		return
	var rooms: Dictionary = active_dungeon["rooms"] as Dictionary
	if not rooms.has(room_id):
		return

	var room_data: Dictionary = rooms[room_id] as Dictionary
	var rtype: int = int(room_data.get("room_type", DungeonTypes.RoomType.EXPLORATION))
	var loot_seed: int = int(room_data.get("loot_seed", 1))
	var drop_count: int = 2 if (rtype == DungeonTypes.RoomType.LOOT_CHAMBER or rtype == DungeonTypes.RoomType.BOSS_LAIR) else 1
	var drops: Array[Dictionary] = LootTable.roll_room_loot(rtype, loot_seed, drop_count)

	var names: Array[String] = []
	for drop: Dictionary in drops:
		var item_id: String = str(drop["item_id"])
		var qty: int = int(drop["quantity"])
		var add_res: Dictionary = inventory_manager.add_item(item_id, qty)
		if bool(add_res.get("ok", false)):
			var def: ItemData = inventory_manager.get_item_definition(item_id)
			names.append("%s x%d" % [def.display_name if def != null else item_id, qty])

	_looted_proc_rooms.append(room_id)
	chest_node.set_interaction_enabled(false)
	chest_node.visible = false
	investigation_hud.update_interaction_prompt({})
	_refresh_roguelike_ui()
	hud.set_status_message("Suprimentos coletados: %s" % ", ".join(PackedStringArray(names)))


func _on_journal_toggle_pressed() -> void:
	# Ressalva 4: bloqueado durante combate (incluindo VICTORY/DEFEAT) ou diálogo ativo.
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var next_visible: bool = not bool(investigation_hud.get_displayed_state()["journal_visible"])
	if next_visible:
		roguelike_hud.close_all_modals()
		if world_hud != null:
			world_hud.close_all_modals()
		if padlock_overlay != null:
			padlock_overlay.close_modal()
		if demo_ending_overlay != null:
			demo_ending_overlay.close_modal()
		_refresh_journal_ui()
	investigation_hud.set_journal_visible(next_visible)
	_sync_player_locks_and_cursor()


func _on_inventory_toggle_pressed() -> void:
	# Ressalva 4: permitido fora de combate OU em combate durante PLAYER_TURN; bloqueado em diálogo/ENEMY_TURN/VICTORY/DEFEAT.
	if dialogue_engine.is_active():
		return
	var cstate: int = combat_manager.get_state()
	if cstate != CombatTypes.CombatState.INACTIVE and cstate != CombatTypes.CombatState.PLAYER_TURN:
		return

	var next_visible: bool = not bool(roguelike_hud.get_displayed_state()["inventory_visible"])
	if next_visible:
		investigation_hud.set_journal_visible(false)
		if world_hud != null:
			world_hud.close_all_modals()
		if padlock_overlay != null:
			padlock_overlay.close_modal()
		if demo_ending_overlay != null:
			demo_ending_overlay.close_modal()
		_refresh_roguelike_ui()
	roguelike_hud.set_inventory_visible(next_visible)
	_sync_player_locks_and_cursor()


func _on_map_toggle_pressed() -> void:
	# Ressalva 4: bloqueado durante combate (todos estados) ou diálogo ativo.
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var next_visible: bool = not bool(roguelike_hud.get_displayed_state()["map_visible"])
	if next_visible:
		investigation_hud.set_journal_visible(false)
		if world_hud != null:
			world_hud.close_all_modals()
		if padlock_overlay != null:
			padlock_overlay.close_modal()
		if demo_ending_overlay != null:
			demo_ending_overlay.close_modal()
		_refresh_roguelike_ui()
	roguelike_hud.set_map_visible(next_visible)
	_sync_player_locks_and_cursor()


func _on_world_panel_toggle_pressed() -> void:
	# Ressalva 3 (Ciclo 5): bloqueado durante combate (incluindo VICTORY/DEFEAT) ou diálogo ativo.
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var next_visible: bool = not bool(world_hud.get_displayed_state()["world_panel_visible"])
	if next_visible:
		investigation_hud.set_journal_visible(false)
		roguelike_hud.close_all_modals()
		if padlock_overlay != null:
			padlock_overlay.close_modal()
		if demo_ending_overlay != null:
			demo_ending_overlay.close_modal()
		_refresh_world_ui_and_atmosphere()
	world_hud.set_world_panel_visible(next_visible)
	_sync_player_locks_and_cursor()


func _on_locale_selected(locale_code: String) -> void:
	# Causa raiz (fix): mantém paridade com demais ações do WorldHUD bloqueadas durante combate/diálogo.
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = localization_manager.set_locale(locale_code)
	if bool(res.get("ok", false)):
		world_hud.set_world_feedback("Idioma alterado: %s" % locale_code)


func _on_travel_district_requested(district_id: String) -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = world_state_manager.travel_to_district(district_id)
	if bool(res.get("ok", false)):
		world_hud.set_world_feedback("Viagem concluída (+%d bloco)." % int(res["data"]["blocks_advanced"]))
	else:
		world_hud.set_world_feedback("Viagem bloqueada: %s" % str(res.get("error", "")))


func _on_rest_requested(location_id: String) -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = world_state_manager.rest_at_hub(location_id, player_stats)
	if bool(res.get("ok", false)):
		world_hud.set_world_feedback(
			"Descanso concluído (+%d HP, +%d STM, +%d Sanidade)." % [
				int(res["data"]["hp_recovered"]),
				int(res["data"]["stamina_recovered"]),
				int(res["data"]["sanity_recovered"]),
			]
		)
	else:
		world_hud.set_world_feedback("Descanso indisponível: %s" % str(res.get("error", "")))


func _on_enter_district_procedural_requested(district_id: String) -> void:
	var res: Dictionary = enter_district_procedural_wing(district_id)
	if not bool(res.get("ok", false)):
		world_hud.set_world_feedback("Ala indisponível: %s" % str(res.get("error", "")))


func _on_synthesis_session_requested() -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = world_state_manager.on_synthesis_session_completed()
	if bool(res.get("ok", false)):
		world_hud.set_world_feedback("Sessão de bancada Phármakon concluída (+1 bloco).")


func _on_world_state_changed(_snapshot: Dictionary) -> void:
	_refresh_world_ui_and_atmosphere()


func _on_locale_changed(_new_locale: String) -> void:
	_refresh_world_ui_and_atmosphere()


func _refresh_world_ui_and_atmosphere() -> void:
	if world_state_manager == null:
		return
	var snap: Dictionary = world_state_manager.get_snapshot()
	if world_hud != null:
		world_hud.update_world_view(snap, localization_manager)
	if scene_router != null:
		var room_node: Node = scene_router.get_current_scene_node()
		if room_node != null:
			WorldAtmosphereApplier.apply_to_room(room_node, snap["visual_profile"] as Dictionary)


func _on_use_inventory_item_requested(item_id: String) -> void:
	var result: Dictionary = {}
	var used_in_world: bool = false
	if combat_manager.get_state() == CombatTypes.CombatState.PLAYER_TURN:
		var aimed_id: String = _get_valid_aimed_enemy_id()
		result = inventory_manager.use_item_in_combat(item_id, combat_manager, aimed_id)
	elif combat_manager.get_state() == CombatTypes.CombatState.INACTIVE:
		result = inventory_manager.use_item_in_world(item_id, player_stats)
		used_in_world = true
	else:
		result = {"ok": false, "error": "CANNOT_USE_ITEM_NOW"}

	# Causa raiz (fix): se o item encerrou o combate (VICTORY), _on_combat_ended() já fechou e limpou
	# o modal de Inventário; evita gravar texto obsoleto em um painel já fechado.
	var inv_still_open: bool = bool(roguelike_hud.get_displayed_state()["inventory_visible"])
	if bool(result.get("ok", false)):
		var feedback: String = "Item usado: %s" % str(result["data"]["display_name"])
		# Ressalva 1: efeito Letes consistente ao beber Uísque pelo inventário no mundo,
		# mantendo InventoryManager puro/desacoplado de InvestigationJournal.
		if used_in_world and item_id == "whiskey_flask" and investigation_journal != null:
			var erased: Array[String] = investigation_journal.erase_recent_deductions(1)
			if not erased.is_empty():
				feedback += " (Letes: %d dedução borrada)" % erased.size()
		if inv_still_open:
			roguelike_hud.set_inventory_feedback(feedback)
		_refresh_roguelike_ui()
	elif inv_still_open:
		roguelike_hud.set_inventory_feedback("Não foi possível usar: %s" % str(result.get("error", "")))


func _on_combine_inventory_items_requested(item_a_id: String, item_b_id: String) -> void:
	var result: Dictionary = inventory_manager.combine_items(item_a_id, item_b_id)
	if bool(result.get("ok", false)):
		roguelike_hud.set_inventory_feedback("Criado: %s!" % str(result["data"]["result_display_name"]))
		_refresh_roguelike_ui()
	else:
		roguelike_hud.set_inventory_feedback("Sem receita para esses itens (%s)." % str(result.get("error", "")))


func _on_dialogue_choice_selected(option_index: int) -> void:
	if not dialogue_engine.is_active():
		return
	dialogue_engine.choose_option(option_index)


func _on_dialogue_close_requested() -> void:
	dialogue_engine.end_dialogue()


func _on_dialogue_updated(snapshot: Dictionary) -> void:
	if roguelike_hud != null:
		roguelike_hud.close_all_modals()
	if world_hud != null:
		world_hud.close_all_modals()
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if demo_ending_overlay != null:
		demo_ending_overlay.close_modal()
	investigation_hud.update_dialogue_from_snapshot(snapshot)
	_sync_player_locks_and_cursor()


func _on_dialogue_ended(_dialogue_id: String, _flags: Dictionary) -> void:
	investigation_hud.update_dialogue_from_snapshot(dialogue_engine.get_current_snapshot())
	_refresh_journal_ui()
	_refresh_roguelike_ui()
	_sync_player_locks_and_cursor()


func _on_deduction_combine_requested(clue_a_id: String, clue_b_id: String) -> void:
	_apply_deduction_result(investigation_journal.combine_clues(clue_a_id, clue_b_id))


func _on_deduction_combine_many_requested(clue_ids: Array[String]) -> void:
	_apply_deduction_result(investigation_journal.combine_clue_list(clue_ids))


func _apply_deduction_result(result: Dictionary) -> void:
	if bool(result.get("ok", false)):
		var ded: Dictionary = result["data"]["deduction"] as Dictionary
		var status_tag: String = "Dedução concluída" if bool(ded["is_correct"]) else "Hipótese arriscada registrada"
		investigation_hud.set_journal_feedback("%s: %s" % [status_tag, str(ded["title"])])
		_refresh_journal_ui()
	else:
		investigation_hud.set_journal_feedback("Essas pistas não formam uma dedução válida (%s)." % str(result["error"]))


func _close_all_modals() -> void:
	if dialogue_engine != null and dialogue_engine.is_active():
		dialogue_engine.end_dialogue()
	if investigation_hud != null:
		investigation_hud.close_all_modals()
	if roguelike_hud != null:
		roguelike_hud.close_all_modals()
	if world_hud != null:
		world_hud.close_all_modals()
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if demo_ending_overlay != null:
		demo_ending_overlay.close_modal()
	_sync_player_locks_and_cursor()


func _is_combat_ui_open() -> bool:
	return combat_manager != null and combat_manager.get_state() != CombatTypes.CombatState.INACTIVE


## Sincroniza travas do PlayerController e modo do cursor conforme estado atual:
## - Qualquer modal aberto (Diálogo/Diário/Inventário/Mapa/Cadeado/Fim Ato 1): trava WASD + pausa câmera + cursor VISÍVEL.
## - Combate em PLAYER_TURN (sem modais): reposicionamento em 1ª pessoa livre consumindo Stamina por metro + headbob OFF.
## - Combate em ENEMY_TURN / VICTORY / DEFEAT: trava WASD + câmera FPS LIVRE (preservando fix 69ac109).
## - Exploração livre: WASD e câmera FPS livres sem custo de Stamina + headbob ativo + cursor capturado no PC.
func _sync_player_locks_and_cursor() -> void:
	if player == null:
		return
	var modal_open: bool = _is_any_modal_open()
	var cstate: int = combat_manager.get_state() if combat_manager != null else CombatTypes.CombatState.INACTIVE

	# Desliga headbob automaticamente durante combate ativo (mira FPS .38) e reativa na exploração.
	player.set_aiming_fps(
		cstate == CombatTypes.CombatState.PLAYER_TURN
		or cstate == CombatTypes.CombatState.ENEMY_TURN
	)

	if modal_open:
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(true)
		player.set_look_locked(true)
		if not _is_headless():
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return

	if cstate == CombatTypes.CombatState.PLAYER_TURN:
		player.set_movement_locked(false)
		player.set_stamina_movement_mode(true)
		player.set_look_locked(false)
	elif cstate != CombatTypes.CombatState.INACTIVE:
		# ENEMY_TURN, VICTORY ou DEFEAT: bloqueia deslocamento mantendo câmera livre.
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(true)
		player.set_look_locked(false)
	else:
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(false)
		player.set_look_locked(false)

	if not _is_headless() and unified_input != null and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_journal_data_changed(_arg: Variant = null) -> void:
	_refresh_journal_ui()


func _on_inventory_data_changed(_arg: Variant = null) -> void:
	_refresh_roguelike_ui()


func _on_player_stats_changed(snapshot: Dictionary) -> void:
	# Causa raiz (fix): sincroniza CombatHUD e InvestigationHUD imediatamente quando Sanidade ou max_ap mudam,
	# sem reconstruir botões a 60 FPS durante gasto contínuo de Stamina no movimento.
	var cur_san: int = int(snapshot.get("sanity", player_stats.sanity if player_stats != null else 100))
	var cur_max_san: int = int(snapshot.get("max_sanity", player_stats.max_sanity if player_stats != null else 100))
	var cur_max_ap: int = int(snapshot.get("max_ap", player_stats.max_ap if player_stats != null else 4))
	if cur_san == _last_hud_sanity and cur_max_san == _last_hud_max_sanity and cur_max_ap == _last_hud_max_ap:
		return
	_last_hud_sanity = cur_san
	_last_hud_max_sanity = cur_max_san
	_last_hud_max_ap = cur_max_ap
	_refresh_journal_ui()
	if _is_combat_ui_open() and combat_hud != null:
		combat_hud.update_from_snapshot(combat_manager.get_state_snapshot())


func _refresh_journal_ui() -> void:
	if investigation_hud != null and mental_skills != null and investigation_journal != null and player_stats != null:
		investigation_hud.update_journal(mental_skills, investigation_journal, player_stats.sanity, player_stats.max_sanity)


func _refresh_roguelike_ui() -> void:
	if roguelike_hud == null:
		return
	var in_player_turn: bool = combat_manager != null and combat_manager.get_state() == CombatTypes.CombatState.PLAYER_TURN
	roguelike_hud.update_inventory(inventory_manager, in_player_turn)
	var cur_id: String = scene_router.get_current_scene_id() if scene_router != null else ""
	roguelike_hud.update_map(active_dungeon, cur_id, _visited_proc_rooms, _looted_proc_rooms)


func _get_valid_aimed_enemy_id() -> String:
	var aimed_id: String = (
		str(_last_aim_result.get("enemy_id", ""))
		if bool(_last_aim_result.get("hit", false))
		else ""
	)
	if not aimed_id.is_empty():
		var aimed_enemy: CombatEnemy = combat_manager.get_enemy_by_id(aimed_id)
		if aimed_enemy == null or not aimed_enemy.is_alive():
			return ""
	return aimed_id


func _compute_distance_to_enemy(enemy_id: String) -> float:
	# Causa raiz (fix): retorna INF (fail-closed) quando jogador ou alvo 3D não existir,
	# impedindo que ataques corpo a corpo/extração passem em <= 3.5m sem alvo válido.
	if player == null:
		return INF
	var resolved_id: String = enemy_id
	if resolved_id.is_empty():
		var alive: Array[CombatEnemy] = combat_manager.get_alive_enemies()
		if alive.is_empty():
			return INF
		resolved_id = alive[0].enemy_id
	if not _enemy_targets.has(resolved_id):
		return INF
	var target_node: EnemyTarget3D = _enemy_targets[resolved_id] as EnemyTarget3D
	if not is_instance_valid(target_node):
		return INF
	return Vector2(
		player.global_position.x - target_node.global_position.x,
		player.global_position.z - target_node.global_position.z
	).length()


func _on_primary_fire_pressed() -> void:
	if not combat_manager.is_active() or _is_any_modal_open():
		return
	_on_combat_card_pressed(0)


func _on_combat_card_pressed(slot_index: int) -> void:
	if not combat_manager.is_active() or _is_any_modal_open():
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
		var aimed_id: String = _get_valid_aimed_enemy_id()
		var dist: float = _compute_distance_to_enemy(aimed_id) if card.requires_close_range else 0.0
		result = combat_manager.play_card(slot_index, aimed_id, false, dist)

	if not result["ok"]:
		hud.set_status_message("Ação bloqueada: %s" % str(result["error"]))


func _on_end_turn_pressed() -> void:
	if not combat_manager.is_active():
		return
	# Ressalva 4: fecha Inventário ao encerrar o turno do jogador.
	if roguelike_hud != null and roguelike_hud.is_modal_open():
		roguelike_hud.close_all_modals()
		_sync_player_locks_and_cursor()
	combat_manager.end_player_turn()


func _on_combat_snapshot_updated(snapshot: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)
	_refresh_roguelike_ui()


func _on_combat_turn_changed(state: int, _turn_number: int, snapshot: Dictionary) -> void:
	if state != CombatTypes.CombatState.PLAYER_TURN and roguelike_hud != null:
		roguelike_hud.close_all_modals()
	if player != null:
		player.reset_stamina_accumulator()
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)
	_refresh_roguelike_ui()
	_sync_player_locks_and_cursor()


func _on_combat_action_resolved(result: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(result["snapshot"] as Dictionary)


func _on_combat_ended(victory: bool, snapshot: Dictionary) -> void:
	# Ressalva 4: fecha Inventário automaticamente ao entrar em VICTORY/DEFEAT.
	if roguelike_hud != null:
		roguelike_hud.close_all_modals()
	if world_hud != null:
		world_hud.close_all_modals()
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if victory:
		var cur_id: String = scene_router.get_current_scene_id()
		if DungeonTypes.is_procedural_room_id(cur_id) and not _cleared_proc_rooms.has(cur_id):
			_cleared_proc_rooms.append(cur_id)
		if _is_trail_worker_encounter:
			dialogue_engine.set_flag("trail_worker_defeated", true)
			if _investigable_nodes.has("npc_trail_mutant_worker"):
				var w_node: InvestigableObject3D = _investigable_nodes["npc_trail_mutant_worker"] as InvestigableObject3D
				if is_instance_valid(w_node):
					w_node.visible = false
					w_node.set_interaction_enabled(false)
		# CYCLE5_PACING_AND_L10N.md §1.1: resolução de combate completo 1vN avança +1 bloco.
		if world_state_manager != null:
			world_state_manager.on_combat_completed()
	_is_trail_worker_encounter = false
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)
	# Causa raiz (fix 69ac109 + Ajuste 4): mantém investigáveis e portas desligados até sair de VICTORY/DEFEAT.
	_set_investigables_enabled(false)
	_refresh_roguelike_ui()
	_sync_player_locks_and_cursor()


func _on_scene_changed(_previous_id: String, new_scene_id: String, scene_node: Node) -> void:
	if world_state_manager != null and scene_node != null:
		WorldAtmosphereApplier.apply_to_room(scene_node, world_state_manager.get_active_visual_profile())
	_update_status_for_room(new_scene_id)


func _get_default_spawn_for_scene(scene_id: String) -> Vector3:
	match scene_id:
		SCENE_ASHPINE_MAIN_STREET:
			return MainStreetBuilder.DEFAULT_SPAWN
		SCENE_RUSTY_LANTERN_BAR:
			return BarLocalBuilder.DEFAULT_SPAWN
		SCENE_COOP_ARCHIVE_SHED:
			return CoopShedBuilder.DEFAULT_SPAWN
		SCENE_HILLSIDE_TRAIL:
			return HillsideTrailBuilder.DEFAULT_SPAWN
		_:
			return DEFAULT_SPAWN_POSITION


func _sync_room_doors_from_flags() -> void:
	if scene_router == null or dialogue_engine == null:
		return
	var room_node: Node = scene_router.get_current_scene_node()
	if room_node == null or not is_instance_valid(room_node):
		return
	for node: Node in room_node.find_children("*", "InteractiveDoor3D", true, false):
		var door: InteractiveDoor3D = node as InteractiveDoor3D
		if door == null:
			continue
		if not door.unlock_flag_id.is_empty() and bool(dialogue_engine.get_flag(door.unlock_flag_id, false)):
			door.set_door_state(door.unlocked_state)
		door.set_interaction_enabled(not _is_combat_ui_open())


func _sync_room_surface_and_ambience(scene_id: String) -> void:
	var surface: String = "asphalt"
	if scene_router != null:
		var room_node: Node = scene_router.get_current_scene_node()
		if room_node != null and room_node.has_meta("surface_type"):
			surface = str(room_node.get_meta("surface_type", "asphalt"))
	if player != null:
		player.set_surface_type(surface)
	if audio_hooks != null:
		audio_hooks.set_room_ambience(scene_id)


func _update_status_for_room(room_id: String) -> void:
	if hud == null:
		return
	var viewport_info: String = ""
	if _viewport != null:
		var sz: Vector2 = _viewport.get_visible_rect().size
		viewport_info = " | %dx%d" % [int(sz.x), int(sz.y)]
	hud.set_status_message(
		"Sala: %s%s | WASD: Mover | E: Interagir | F: Lanterna | Tab/J: Diário | I: Inventário | M: Mapa | L: Mundo | C: Combate | F5/F6: Save/Load"
		% [room_id, viewport_info]
	)


func _to_typed_string_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for item: Variant in (raw as Array):
			if item is String and not (item as String).is_empty():
				out.append(item as String)
	return out


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
