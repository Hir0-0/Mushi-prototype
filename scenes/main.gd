class_name MainScene
extends Node

## Cena principal (Composition Root) — Canon Master v4 Patch 2 / Frente B (Issue #10).
##
## Princípio REA: concentra o wiring entre domínio, adaptadores e UI em um único ponto,
## construindo todos os nós manualmente via código (Node.new / add_child):
## - Combate tempo real estilo Sulfur (CombatManager.step(delta) sem turnos/AP).
## - HUD contínuo v2.0 (GameHUD sem AP + Retículo 80x16 + Viewmodels 2D + Arco Extração + PTSD 15->0).
## - Menu único DetectiveNotebookUI (4 abas) + Diálogo Noir com retratos + PauseMenuOverlay [ESC]
##   + RetroPostProcessOverlay (Bayer 4x4 + vinheta Sanidade + gore #6B1D24).

const DEFAULT_SPAWN_POSITION: Vector3 = Vector3(0.0, 0.1, 3.0)
const SCENE_TEST_ROOM: String = "test_room"
const SCENE_SECONDARY_ROOM: String = "secondary_room"
const SCENE_ASHPINE_MAIN_STREET: String = "ashpine_main_street"
const SCENE_MOTEL_HUB: String = "motel_hub"
const SCENE_RUSTY_LANTERN_BAR: String = "rusty_lantern_bar"
const SCENE_ASHPINE_PRECINCT: String = "ashpine_precinct"
const SCENE_COOP_ARCHIVE_SHED: String = "coop_archive_shed"
const SCENE_HILLSIDE_TRAIL: String = "hillside_trail"
const DEMO_SCENE_IDS: Array[String] = [
	SCENE_ASHPINE_MAIN_STREET,
	SCENE_MOTEL_HUB,
	SCENE_RUSTY_LANTERN_BAR,
	SCENE_ASHPINE_PRECINCT,
	SCENE_COOP_ARCHIVE_SHED,
	SCENE_HILLSIDE_TRAIL,
]
const QUICK_SAVE_SLOT: int = 1
const DEFAULT_DUNGEON_SEED: int = 4201
const ACT1_INITIAL_MINUTES_IN_DAY: int = 1065 # 17:45 (AFTERNOON) — Cena 1 no Sedã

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
var notebook_ui: DetectiveNotebookUI = null
var pause_menu: PauseMenuOverlay = null
var retro_post_process: RetroPostProcessOverlay = null
var save_manager: SaveManager = null
var combat_manager: CombatManager = null
var localization_manager: LocalizationManager = null
var world_state_manager: WorldStateManager = null
var audio_hooks: AudioHooksManager = null
var transition_fade: TransitionFadeOverlay = null
var padlock_overlay: PadlockPuzzleOverlay = null
var demo_ending_overlay: DemoEndingOverlay = null
var coop_padlock: CoopPadlockPuzzle = null
var charcoal_filter_minigame: CharcoalFilterMinigame = null
var charcoal_filter_overlay: CharcoalFilterMinigameOverlay = null
var gallon_triage_minigame: GallonTriageMinigame = null
var gallon_triage_overlay: GallonTriageMinigameOverlay = null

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
var _is_trail_worker_encounter: bool = false
var _pending_demo_ending_after_dialogue: bool = false


func _ready() -> void:
	name = "Main"
	_compose_scene_tree()
	_connect_signals()

	var boot_scene: String = initial_scene_id if scene_router.has_scene(initial_scene_id) else SCENE_ASHPINE_MAIN_STREET
	scene_router.transition_to(boot_scene)
	player.set_spawn_position(_get_default_spawn_for_scene(boot_scene), 0.0)
	_spawn_investigables_for_scene(boot_scene)
	_sync_room_doors_from_flags()
	_sync_room_surface_and_ambience(boot_scene)
	hud.set_touch_controls_visible(unified_input.is_touch_active())
	_last_hud_sanity = player_stats.sanity
	_last_hud_max_sanity = player_stats.max_sanity
	_refresh_notebook_ui()
	_refresh_world_ui_and_atmosphere()
	_refresh_sulfur_hud()
	_update_post_process()
	_update_status_for_room(boot_scene)

	if not _is_headless() and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _exit_tree() -> void:
	if localization_manager != null:
		localization_manager.unregister_from_translation_server()


func _physics_process(delta: float) -> void:
	if player == null:
		return

	# Ressalva 1: pausa estrita do combate tempo real e holds enquanto PauseMenuOverlay (ESC) está aberto.
	var paused_by_menu: bool = pause_menu != null and pause_menu.is_pause_open()
	var modal_open: bool = _is_any_modal_open()

	# Tempo Híbrido (Canon v4 Patch 3): avança minutos apenas em exploração livre (pausado em modais/diálogo/combate).
	if world_state_manager != null:
		var clock_paused: bool = (
			modal_open
			or _is_combat_ui_open()
			or (dialogue_engine != null and dialogue_engine.is_active())
		)
		world_state_manager.step_realtime(delta, clock_paused)

	if not paused_by_menu and combat_manager != null:
		# Contagem PTSD [C] 15->0 funciona tanto em exploração quanto em combate ACTIVE (nunca em VICTORY/DEFEAT/modal).
		var cstate_ptsd: int = combat_manager.get_state()
		var ptsd_allowed: bool = (
			not modal_open
			and cstate_ptsd != CombatTypes.CombatState.VICTORY
			and cstate_ptsd != CombatTypes.CombatState.DEFEAT
		)
		var ptsd_held: bool = ptsd_allowed and unified_input != null and unified_input.is_ptsd_held()
		combat_manager.update_ptsd_countdown(delta, ptsd_held)

		if combat_manager.is_active():
			# Avança IA inimiga (com stop_distance), recarga manual [R], cooldowns e regen de Stamina.
			combat_manager.step(delta, player.global_position)
			_sync_enemy_targets(true)

			_last_aim_result = FpsAimCaster.cast_from_camera(
				player.get_camera(),
				FpsAimCaster.DEFAULT_MAX_RANGE,
				[player.get_rid()]
			)
			# Foto-exposição automática quando a Lanterna [2]/[F] está acesa iluminando um alvo.
			if bool(_last_aim_result.get("hit", false)) and player.is_flashlight_enabled():
				var lit_id: String = str(_last_aim_result.get("enemy_id", ""))
				if not lit_id.is_empty() and _compute_distance_to_enemy(lit_id) <= 12.0:
					combat_manager.apply_lantern_exposure(lit_id)

			# Extração Ativa em Tempo Real segurando [E] com Kit de Extração ([4]) em alvo atordoado.
			var extract_held: bool = (
				not modal_open
				and unified_input != null
				and unified_input.is_extract_held()
				and combat_manager.get_active_slot() == CombatTypes.WeaponSlot.EXTRACTION_KIT
			)
			var target_id: String = _get_valid_aimed_enemy_id()
			var target_dist: float = _compute_distance_to_enemy(target_id) if extract_held else INF
			combat_manager.update_extraction_hold(delta, extract_held, target_id, target_dist)

			hud.update_reticle_and_prompt({}, true, _last_aim_result, modal_open)
			_refresh_sulfur_hud()
			_sync_viewmodel_motion(not modal_open)
			return
		else:
			# Fora de combate: mantém regen de Stamina e cooldown global do PTSD.
			combat_manager.step(delta, player.global_position)

	# Fora de combate e sem modais abertos: raycast investigável/portas/loot atualiza retículo 80x16.
	if not _is_combat_ui_open() and not modal_open:
		_last_interaction_result = InteractionCaster.cast_from_camera(
			player.get_camera(),
			InteractionCaster.DEFAULT_MAX_RANGE,
			[player.get_rid()]
		)
		hud.update_reticle_and_prompt(_last_interaction_result, false, {}, false)
		investigation_hud.update_interaction_prompt(_last_interaction_result)
	else:
		hud.update_reticle_and_prompt({}, false, {}, true)
		investigation_hud.update_interaction_prompt({})

	_sync_viewmodel_motion(not modal_open)


func _unhandled_input(event: InputEvent) -> void:
	if _is_headless() or unified_input == null or unified_input.is_touch_active():
		return
	if not _can_capture_cursor():
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


## Monta toda a árvore de nós do jogo via código (Confirmação 2: apenas DetectiveNotebookUI montado).
func _compose_scene_tree() -> void:
	player_stats = PlayerStats.new()
	mental_skills = MentalSkills.new()
	investigation_journal = InvestigationJournal.new()
	SampleCaseData.populate_journal_catalog(investigation_journal)
	Act1DemoData.populate_journal_catalog(investigation_journal)
	coop_padlock = CoopPadlockPuzzle.new()
	charcoal_filter_minigame = CharcoalFilterMinigame.new()
	gallon_triage_minigame = GallonTriageMinigame.new()

	localization_manager = LocalizationManager.new(true)
	# Confirmação 2 (Patch 3): nova campanha abre em AFTERNOON (DIA 1 · 17:45 · NORMAL) para Cena 1 no Sedã.
	world_state_manager = WorldStateManager.new(
		1,
		WorldTypes.TimeBlock.AFTERNOON,
		1,
		ACT1_INITIAL_MINUTES_IN_DAY
	)

	inventory_manager = InventoryManager.new()
	LootTable.populate_default_catalog(inventory_manager)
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
	combat_manager.set_combat_context(mental_skills, inventory_manager, player_stats)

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
	scene_router.register_scene(SCENE_ASHPINE_MAIN_STREET, Callable(MainStreetBuilder, "build_room"))
	scene_router.register_scene(SCENE_MOTEL_HUB, Callable(MotelHubBuilder, "build_room"))
	scene_router.register_scene(SCENE_RUSTY_LANTERN_BAR, Callable(BarLocalBuilder, "build_room"))
	scene_router.register_scene(SCENE_ASHPINE_PRECINCT, Callable(PrecinctBuilder, "build_room"))
	scene_router.register_scene(SCENE_COOP_ARCHIVE_SHED, Callable(CoopShedBuilder, "build_room"))
	scene_router.register_scene(SCENE_HILLSIDE_TRAIL, Callable(HillsideTrailBuilder, "build_room"))
	scene_router.register_scene(SCENE_TEST_ROOM, Callable(TestRoomBuilder, "build_test_room"))
	scene_router.register_scene(SCENE_SECONDARY_ROOM, Callable(TestRoomBuilder, "build_secondary_room"))
	add_child(scene_router)

	player = PlayerController.new()
	player.configure(unified_input, player_stats)
	add_child(player)

	# Pós-processamento retrô (Bayer 4x4 + vinheta Sanidade + gore #6B1D24)
	retro_post_process = RetroPostProcessOverlay.new()
	add_child(retro_post_process)

	# HUD contínuo v2.0 (SEM barra de AP)
	hud = GameHUD.new()
	add_child(hud)
	hud.bind_stats(player_stats)
	hud.set_localization(localization_manager)

	combat_hud = CombatHUD.new()
	add_child(combat_hud)

	investigation_hud = InvestigationHUD.new()
	add_child(investigation_hud)

	# Confirmação 2: Menu Único DetectiveNotebookUI (4 abas) sem montar RoguelikeHUD/WorldHUD legados.
	notebook_ui = DetectiveNotebookUI.new()
	add_child(notebook_ui)

	padlock_overlay = PadlockPuzzleOverlay.new()
	add_child(padlock_overlay)

	charcoal_filter_overlay = CharcoalFilterMinigameOverlay.new()
	add_child(charcoal_filter_overlay)

	gallon_triage_overlay = GallonTriageMinigameOverlay.new()
	add_child(gallon_triage_overlay)

	demo_ending_overlay = DemoEndingOverlay.new()
	add_child(demo_ending_overlay)

	pause_menu = PauseMenuOverlay.new()
	add_child(pause_menu)

	transition_fade = TransitionFadeOverlay.new()
	add_child(transition_fade)


func _connect_signals() -> void:
	unified_input.interact_pressed.connect(_on_interact_pressed)
	unified_input.toggle_cursor_pressed.connect(_on_escape_pressed)
	unified_input.switch_room_pressed.connect(_on_switch_room_pressed)
	unified_input.quick_save_pressed.connect(_on_quick_save_pressed)
	unified_input.quick_load_pressed.connect(_on_quick_load_pressed)
	unified_input.combat_toggle_pressed.connect(_on_combat_toggle_pressed)
	unified_input.primary_fire_pressed.connect(_on_primary_fire_pressed)
	unified_input.weapon_slot_pressed.connect(_on_weapon_slot_pressed)
	unified_input.reload_pressed.connect(_on_reload_pressed)
	unified_input.quick_pharmakon_pressed.connect(_on_quick_pharmakon_pressed)
	unified_input.dodge_pressed.connect(_on_dodge_pressed)
	unified_input.journal_toggle_pressed.connect(_on_journal_toggle_pressed)
	unified_input.inventory_toggle_pressed.connect(_on_inventory_toggle_pressed)
	unified_input.map_toggle_pressed.connect(_on_map_toggle_pressed)
	unified_input.voices_tab_pressed.connect(_on_voices_tab_pressed)
	unified_input.world_panel_toggle_pressed.connect(_on_map_toggle_pressed)
	unified_input.flashlight_toggle_pressed.connect(_on_flashlight_toggle_pressed)

	player.footstep_triggered.connect(_on_player_footstep)

	hud.weapon_slot_button_pressed.connect(_on_weapon_slot_pressed)
	hud.quick_pharmakon_button_pressed.connect(_on_quick_pharmakon_pressed)
	hud.reload_button_pressed.connect(_on_reload_pressed)
	hud.interact_prompt_pressed.connect(_on_interact_pressed)

	combat_hud.dismiss_result_requested.connect(_on_dismiss_combat_result_requested)

	pause_menu.resume_requested.connect(_on_pause_resume_requested)
	pause_menu.quick_save_requested.connect(_on_quick_save_pressed)
	pause_menu.quick_load_requested.connect(_on_quick_load_pressed)
	pause_menu.headbob_toggled.connect(_on_headbob_toggled)
	pause_menu.sandbox_combat_toggle_requested.connect(_on_combat_toggle_pressed)

	padlock_overlay.unlock_requested.connect(_on_padlock_unlock_requested)
	padlock_overlay.close_requested.connect(_on_padlock_close_requested)
	charcoal_filter_overlay.minigame_completed.connect(_on_charcoal_filter_completed)
	charcoal_filter_overlay.closed.connect(_on_minigame_overlay_closed)
	gallon_triage_overlay.minigame_completed.connect(_on_gallon_triage_completed)
	gallon_triage_overlay.closed.connect(_on_minigame_overlay_closed)
	demo_ending_overlay.continue_exploring_requested.connect(_on_demo_ending_continue_requested)

	combat_manager.combat_started.connect(_on_combat_snapshot_updated)
	combat_manager.combat_updated.connect(_on_combat_snapshot_updated)
	combat_manager.action_resolved.connect(_on_combat_action_resolved)
	combat_manager.combat_ended.connect(_on_combat_ended)
	combat_manager.gore_triggered.connect(_on_gore_triggered)
	combat_manager.ptsd_countdown_updated.connect(_on_ptsd_countdown_updated)
	combat_manager.extraction_progress_updated.connect(_on_extraction_progress_updated)

	investigation_hud.dialogue_choice_selected.connect(_on_dialogue_choice_selected)
	investigation_hud.dialogue_close_requested.connect(_on_dialogue_close_requested)

	notebook_ui.notebook_close_requested.connect(_on_notebook_close_requested)
	notebook_ui.deduction_combine_requested.connect(_on_deduction_combine_requested)
	notebook_ui.deduction_combine_many_requested.connect(_on_deduction_combine_many_requested)
	notebook_ui.use_item_requested.connect(_on_use_inventory_item_requested)
	notebook_ui.equip_pharmakon_requested.connect(_on_equip_pharmakon_requested)
	notebook_ui.combine_items_requested.connect(_on_combine_inventory_items_requested)
	notebook_ui.locale_selected.connect(_on_locale_selected)
	notebook_ui.district_selected.connect(_on_travel_district_requested)
	notebook_ui.rest_requested.connect(_on_rest_requested)
	notebook_ui.enter_corrupted_wing_requested.connect(_on_enter_district_procedural_requested)
	notebook_ui.navigate_room_requested.connect(_on_navigate_procedural_room_requested)
	notebook_ui.enter_or_exit_dungeon_requested.connect(_on_toggle_procedural_dungeon)

	world_state_manager.world_state_changed.connect(_on_world_state_changed)
	localization_manager.locale_changed.connect(_on_locale_changed)

	dialogue_engine.dialogue_started.connect(_on_dialogue_updated)
	dialogue_engine.node_entered.connect(_on_dialogue_updated)
	dialogue_engine.dialogue_ended.connect(_on_dialogue_ended)

	investigation_journal.clue_added.connect(_on_journal_data_changed)
	investigation_journal.deduction_unlocked.connect(_on_journal_data_changed)
	investigation_journal.deduction_erased.connect(_on_deduction_erased)
	investigation_journal.journal_reset.connect(_refresh_notebook_ui)
	mental_skills.skills_changed.connect(_on_journal_data_changed)
	inventory_manager.inventory_changed.connect(_on_inventory_data_changed)
	player_stats.stats_changed.connect(_on_player_stats_changed)

	scene_router.scene_changed.connect(_on_scene_changed)


func _is_any_modal_open() -> bool:
	var dlg_open: bool = investigation_hud != null and investigation_hud.is_modal_open()
	var nb_open: bool = notebook_ui != null and notebook_ui.is_open()
	var pause_open: bool = pause_menu != null and pause_menu.is_pause_open()
	var pad_open: bool = padlock_overlay != null and padlock_overlay.is_modal_open()
	var end_open: bool = demo_ending_overlay != null and demo_ending_overlay.is_modal_open()
	var filter_open: bool = charcoal_filter_overlay != null and charcoal_filter_overlay.is_open()
	var gallon_open: bool = gallon_triage_overlay != null and gallon_triage_overlay.is_open()
	return dlg_open or nb_open or pause_open or pad_open or end_open or filter_open or gallon_open


func _can_capture_cursor() -> bool:
	return not _is_any_modal_open()


func _is_sandbox_scene(scene_id: String) -> bool:
	return scene_id == SCENE_TEST_ROOM or scene_id == SCENE_SECONDARY_ROOM


## Reset imediato de holds, ações transitórias e FOV (Ressalva 1: pausa ESC, fim de combate, quick-load).
func _reset_transient_controls_and_fov() -> void:
	if unified_input != null:
		unified_input.clear_holds()
	if combat_manager != null:
		combat_manager.cancel_transient_actions()
	if player != null:
		player.reset_dialogue_zoom()
	if retro_post_process != null:
		# Causa raiz (fix): limpa flash residual de gore (#6B1D24) ao pausar, encerrar combate ou dar quick-load.
		retro_post_process.clear_transient_effects()
		retro_post_process.update_from_sanity(
			player_stats.sanity if player_stats != null else 100,
			player_stats.max_sanity if player_stats != null else 100,
			false
		)


## ESC: fecha Caderno/Cadeado/Minigames/Fim se abertos; senão alterna PauseMenuOverlay (pausa estrita em combate).
func _on_escape_pressed() -> void:
	if dialogue_engine != null and dialogue_engine.is_active():
		# Nunca recaptura cursor enquanto diálogo estiver ativo (preserva fix d70522c).
		if not _is_headless():
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	if charcoal_filter_overlay != null and charcoal_filter_overlay.is_open():
		charcoal_filter_overlay.close_minigame()
		_refresh_world_ui_and_atmosphere()
		_sync_player_locks_and_cursor()
		return
	if gallon_triage_overlay != null and gallon_triage_overlay.is_open():
		gallon_triage_overlay.close_minigame()
		_refresh_world_ui_and_atmosphere()
		_sync_player_locks_and_cursor()
		return
	if notebook_ui != null and notebook_ui.is_open():
		notebook_ui.close_notebook()
		_sync_player_locks_and_cursor()
		return
	if padlock_overlay != null and padlock_overlay.is_modal_open():
		padlock_overlay.close_modal()
		_sync_player_locks_and_cursor()
		return
	if demo_ending_overlay != null and demo_ending_overlay.is_modal_open():
		demo_ending_overlay.close_modal()
		_sync_player_locks_and_cursor()
		return

	var next_pause: bool = not pause_menu.is_pause_open()
	if next_pause:
		# Ressalva 1: ao abrir pausa, limpa holds, recarga em curso e restaura FOV 75°.
		_reset_transient_controls_and_fov()
	var cur_id: String = scene_router.get_current_scene_id() if scene_router != null else ""
	pause_menu.set_pause_visible(next_pause, _is_sandbox_scene(cur_id), player.is_headbob_enabled())
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _on_pause_resume_requested() -> void:
	pause_menu.set_pause_visible(false)
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _on_headbob_toggled(enabled: bool) -> void:
	if player != null:
		player.set_headbob_enabled(enabled)


func _on_flashlight_toggle_pressed() -> void:
	if _is_any_modal_open() or player == null:
		return
	var is_on: bool = player.toggle_flashlight()
	if audio_hooks != null:
		audio_hooks.play_sfx("flashlight_click")
	hud.show_toast("Lanterna %s [F]." % ("ligada" if is_on else "desligada"), 2.5)


func _on_player_footstep(surface_type: String) -> void:
	if audio_hooks != null:
		audio_hooks.play_footstep(surface_type)


func _is_demo_scene(scene_id: String) -> bool:
	return DEMO_SCENE_IDS.has(scene_id)


func _on_switch_room_pressed() -> void:
	# Ressalva 1: bloqueia Caderno/troca durante combate (ACTIVE/VICTORY/DEFEAT), diálogo ou minigame ativo.
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	if pause_menu != null and pause_menu.is_pause_open():
		return
	if (charcoal_filter_overlay != null and charcoal_filter_overlay.is_open()) or (gallon_triage_overlay != null and gallon_triage_overlay.is_open()):
		return
	var current_id: String = scene_router.get_current_scene_id()
	if _is_demo_scene(current_id):
		_toggle_notebook_tab(DetectiveNotebookUI.Tab.DEDUCTION)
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
		_refresh_notebook_ui()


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
		var msg: String = "Save rápido v4 gravado no Slot %d (%s)." % [QUICK_SAVE_SLOT, slot.scene_id]
		hud.show_toast(msg)
		if pause_menu.is_pause_open():
			pause_menu.set_feedback(msg)
	else:
		hud.show_toast("Falha ao salvar: %s" % str(result["error"]))


## Quick-load transacional v4 (fail-closed + Ressalva 1: reseta holds/recarga/FOV).
func _on_quick_load_pressed() -> void:
	var result: Dictionary = save_manager.load_slot(QUICK_SAVE_SLOT)
	if not result["ok"]:
		hud.show_toast("Nenhum save válido no Slot %d (%s)." % [QUICK_SAVE_SLOT, str(result["error"])])
		return

	var slot: SaveSlotData = result["data"] as SaveSlotData

	if not LocalizationManager.is_supported_locale(slot.locale):
		hud.show_toast("Falha ao carregar Slot %d (INVALID_LOCALE_PAYLOAD)." % QUICK_SAVE_SLOT)
		return

	var ws_check: Dictionary = SaveSchemaMigrator.validate_world_state_dict(slot.world_state)
	if not bool(ws_check.get("ok", false)):
		hud.show_toast(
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
			hud.show_toast(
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
		hud.show_toast("Falha ao carregar Slot %d (UNKNOWN_SCENE_ID:%s)." % [QUICK_SAVE_SLOT, slot.scene_id])
		return

	# Commit transacional após 100% das validações passarem.
	var previous_seed: int = _dungeon_seed
	var previous_room_count: int = int(active_dungeon.get("room_count", 0))
	if transition_fade != null:
		transition_fade.cancel_transition()
	_reset_transient_controls_and_fov()
	_close_all_modals()
	_stop_test_encounter()
	if combat_manager != null:
		combat_manager.reset_for_save_load()

	_apply_dungeon_to_router(candidate_dungeon, saved_seed, rstate)

	var procedural_graph_changed: bool = (
		DungeonTypes.is_procedural_room_id(slot.scene_id)
		and (previous_seed != saved_seed or previous_room_count != int(candidate_dungeon.get("room_count", 0)))
	)
	if scene_router.get_current_scene_id() != slot.scene_id or procedural_graph_changed:
		var transition_result: Dictionary = scene_router.transition_to(slot.scene_id)
		if not transition_result["ok"]:
			hud.show_toast("Falha ao carregar Slot %d (%s)." % [QUICK_SAVE_SLOT, str(transition_result["error"])])
			return

	player.set_spawn_position(slot.player_position, player.rotation.y)
	player_stats.apply_dict(slot.stats)
	mental_skills.apply_dict(slot.skills)
	investigation_journal.import_state(slot.clues, slot.deductions)
	notebook_ui.clear_lethe_smudges()
	dialogue_engine.set_flags(slot.dialogue_flags)
	if coop_padlock != null:
		coop_padlock.set_unlocked(bool(dialogue_engine.get_flag("coop_padlock_solved", false)))
	inventory_manager.import_state(slot.inventory)
	world_state_manager.import_state(slot.world_state)
	localization_manager.set_locale(slot.locale)
	_spawn_investigables_for_scene(slot.scene_id)
	_sync_room_doors_from_flags()
	_sync_room_surface_and_ambience(slot.scene_id)
	hud.update_stats_from_dict(player_stats.to_dict())
	_refresh_notebook_ui()
	_refresh_world_ui_and_atmosphere()
	_refresh_sulfur_hud()
	_update_post_process()
	hud.show_toast("Slot %d carregado (%s)." % [QUICK_SAVE_SLOT, slot.scene_id])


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
	_refresh_notebook_ui()
	return {"ok": true, "error": "", "data": dungeon}


## Navega para uma sala vizinha conectada dentro da masmorra procedural ativa.
func navigate_to_procedural_room(target_room_id: String) -> Dictionary:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE", "data": null}
	if active_dungeon.is_empty() or not (active_dungeon["rooms"] as Dictionary).has(target_room_id):
		return {"ok": false, "error": "UNKNOWN_PROCEDURAL_ROOM:" + target_room_id, "data": null}

	var current_id: String = scene_router.get_current_scene_id()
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

	_refresh_notebook_ui()
	return {
		"ok": true,
		"error": "",
		"data": {
			"room_id": target_room_id,
			"encounter": encounter_res,
		},
	}


func _apply_dungeon_to_router(dungeon: Dictionary, seed_val: int, rstate: Dictionary) -> void:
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
			_refresh_notebook_ui()
		return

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
				_refresh_notebook_ui()
			return

	var seed_to_use: int = _dungeon_seed if _dungeon_seed > 0 else DEFAULT_DUNGEON_SEED
	start_procedural_dungeon(seed_to_use, DungeonGenerator.DEFAULT_ROOM_COUNT)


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
		notebook_ui.set_map_feedback("Navegação bloqueada: %s" % str(res.get("error", "")))


## Confirmação 1: toggle de combate sandbox em [F8] (e menu ESC em test_room/secondary_room).
func _on_combat_toggle_pressed() -> void:
	if pause_menu != null and pause_menu.is_pause_open():
		pause_menu.set_pause_visible(false)
	var current_state: int = combat_manager.get_state()
	if current_state == CombatTypes.CombatState.DEFEAT:
		_start_test_encounter()
		return
	if current_state != CombatTypes.CombatState.INACTIVE:
		_stop_test_encounter()
		_update_status_for_room(scene_router.get_current_scene_id())
		return
	_start_test_encounter()


func _on_dismiss_combat_result_requested() -> void:
	if combat_manager.get_state() == CombatTypes.CombatState.DEFEAT:
		player_stats.apply_dict(PlayerStats.new().to_dict())
	_stop_test_encounter()


func _start_test_encounter() -> void:
	var enemy_a: CombatEnemy = CombatEnemy.create_sporling_worker("sporling_1")
	var enemy_b: CombatEnemy = CombatEnemy.create_carapace_stalker("stalker_1")
	_start_combat_with_enemies([enemy_a, enemy_b])


func _start_combat_with_enemies(enemies: Array[CombatEnemy]) -> void:
	if enemies.is_empty():
		return

	if transition_fade != null:
		transition_fade.cancel_transition()
	_reset_transient_controls_and_fov()
	_close_all_modals()
	_set_investigables_enabled(false)
	_clear_enemy_targets()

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
		var spawn_pos: Vector3 = Vector3(x_offset, 0.0, -2.5)
		enemy.world_position = spawn_pos
		var tint: Color = Color(0.28, 0.44, 0.30) if idx % 2 == 0 else Color(0.36, 0.30, 0.44)
		_spawn_enemy_target(enemy, spawn_pos, tint)

	player.set_spawn_position(DEFAULT_SPAWN_POSITION, 0.0)
	_sync_player_locks_and_cursor()
	_refresh_sulfur_hud()
	hud.show_toast("COMBATE TEMPO REAL — [1] .38 | [3] Barra | [Q] Phármakon | [R] Recarregar | [Shift] Esquiva", 4.0)


func _stop_test_encounter() -> void:
	if transition_fade != null:
		transition_fade.cancel_transition()
	_reset_transient_controls_and_fov()
	_clear_enemy_targets()
	if notebook_ui != null:
		notebook_ui.close_notebook()
	if combat_manager != null:
		combat_manager.stop_combat()
	if combat_hud != null:
		combat_hud.update_from_snapshot(combat_manager.get_state_snapshot())
	_set_investigables_enabled(true)
	_refresh_sulfur_hud()
	_sync_player_locks_and_cursor()


func _spawn_enemy_target(
	enemy: CombatEnemy,
	pos: Vector3,
	tint: Color,
	billboard_texture_path: String = "",
	hide_label: bool = true
) -> void:
	enemy.world_position = pos
	var target_node: EnemyTarget3D = EnemyTarget3D.new()
	target_node.bind_enemy(enemy, tint)
	if not billboard_texture_path.is_empty():
		target_node.configure_billboard(billboard_texture_path, 1.95, hide_label)
	combat_targets_container.add_child(target_node)
	target_node.global_position = pos
	_enemy_targets[enemy.enemy_id] = target_node


## Inicia o 1º combate oficial do Ato 1 na Trilha da Encosta em tempo real Sulfur.
func start_trail_worker_encounter() -> Dictionary:
	if _is_combat_ui_open() or _is_any_modal_open():
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE"}

	if transition_fade != null:
		transition_fade.cancel_transition()
	_reset_transient_controls_and_fov()
	_close_all_modals()
	_set_investigables_enabled(false)
	_clear_enemy_targets()
	_is_trail_worker_encounter = true

	if player_stats.hp <= 0:
		player_stats.apply_dict(PlayerStats.new().to_dict())

	var worker: CombatEnemy = CombatEnemy.create_sporling_worker("trail_worker_stage3")
	worker.display_name = "Trabalhador Mutado (Estágio 3)"
	var spawn_x: float = HillsideTrailBuilder.sample_center_x_at_z(-2.0)
	var spawn_y: float = HillsideTrailBuilder.sample_elevation_at_z(-2.0)
	var spawn_pos: Vector3 = Vector3(spawn_x, spawn_y, -2.0)
	worker.world_position = spawn_pos

	var start_res: Dictionary = combat_manager.start_combat(player_stats, [worker])
	if not bool(start_res.get("ok", false)):
		_is_trail_worker_encounter = false
		_set_investigables_enabled(true)
		_sync_player_locks_and_cursor()
		return start_res

	_spawn_enemy_target(
		worker,
		spawn_pos,
		Color(0.32, 0.44, 0.34),
		DemoRoomAssets.SPR_ENEMY_WORKER_STAGE3,
		true
	)

	var p_z: float = 2.8
	player.set_spawn_position(
		Vector3(HillsideTrailBuilder.sample_center_x_at_z(p_z), HillsideTrailBuilder.sample_elevation_at_z(p_z) + 0.15, p_z),
		0.0
	)
	_sync_player_locks_and_cursor()
	_refresh_sulfur_hud()
	hud.show_toast("INFECTADO ESTÁGIO 3! Mira FPS + [R] Recarregar | [3] Barra | [4]+[Segurar E] Extrair", 4.0)
	return {"ok": true, "error": ""}


func _clear_enemy_targets() -> void:
	for child: Node in combat_targets_container.get_children():
		combat_targets_container.remove_child(child)
		child.queue_free()
	_enemy_targets.clear()
	_last_aim_result = {}


func _sync_enemy_targets(sync_positions: bool = false) -> void:
	for key: Variant in _enemy_targets.keys():
		var target_node: EnemyTarget3D = _enemy_targets[key] as EnemyTarget3D
		if is_instance_valid(target_node):
			target_node.sync_from_enemy(sync_positions)


func _spawn_investigables_for_scene(scene_id: String) -> void:
	_clear_investigables()

	if scene_id == SCENE_ASHPINE_MAIN_STREET:
		_add_investigable({
			"investigable_id": "obj_john_sedan",
			"display_name": "Sedan do John (Porta-luvas)",
			"interaction_kind": "dialogue",
			"dialogue_id": "john_sedan",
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
			"size": Vector3(0.8, 1.75, 0.6),
		}, Vector3(6.9, 0.15, 6.2))

		_add_investigable({
			"investigable_id": "npc_sheriff_hub",
			"display_name": "Xerife Arthur Graves",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_SHERIFF_GRAVES,
			"billboard_height": 1.84,
			"size": Vector3(0.8, 1.8, 0.6),
		}, Vector3(-6.2, 0.15, -13.5))

	elif scene_id == SCENE_MOTEL_HUB:
		_add_investigable({
			"investigable_id": "npc_martha_motel",
			"display_name": "Martha Kowalski — Recepção do Motel",
			"interaction_kind": "dialogue",
			"dialogue_id": "motel_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_MARTHA_BAR,
			"billboard_height": 1.76,
			"size": Vector3(0.8, 1.75, 0.6),
		}, Vector3(-4.2, 0.0, -2.5))

		_add_investigable({
			"investigable_id": "obj_motel_charcoal_filter",
			"display_name": "Filtro de Carvão do Duto (Minigame 1)",
			"interaction_kind": "action",
			"custom_action": "start_charcoal_filter_minigame",
			"hide_visual_mesh": true,
			"size": Vector3(1.4, 1.5, 0.9),
		}, Vector3(-5.8, 0.0, 1.6))

		_add_investigable({
			"investigable_id": "obj_motel_room4_bed",
			"display_name": "Cama do Quarto 4 — Descansar",
			"interaction_kind": "action",
			"custom_action": "motel_rest",
			"hide_visual_mesh": true,
			"size": Vector3(2.2, 0.9, 1.5),
		}, Vector3(5.1, 0.0, -3.2))

		_add_investigable({
			"investigable_id": "obj_motel_room4_board",
			"display_name": "Quadro de Dedução (Quarto 4)",
			"interaction_kind": "action",
			"custom_action": "open_deduction_board",
			"hide_visual_mesh": true,
			"size": Vector3(0.5, 1.4, 2.0),
		}, Vector3(6.6, 0.9, -0.2))

		_add_investigable({
			"investigable_id": "obj_motel_room4_workbench",
			"display_name": "Bancada de Síntese — Quarto 4 (+1 Bloco)",
			"interaction_kind": "action",
			"custom_action": "bar_workbench",
			"hide_visual_mesh": true,
			"size": Vector3(2.0, 1.0, 0.9),
		}, Vector3(5.2, 0.0, 2.8))

		_add_investigable({
			"investigable_id": "obj_motel_room4_coffee",
			"display_name": "Cafeteira (2,5 Colheres de Açúcar)",
			"interaction_kind": "action",
			"custom_action": "motel_coffee",
			"color": Color("#3D2B20"),
			"size": Vector3(0.45, 0.45, 0.45),
		}, Vector3(2.5, 0.92, -4.1))

	elif scene_id == SCENE_RUSTY_LANTERN_BAR:
		_add_investigable({
			"investigable_id": "npc_martha_bar",
			"display_name": "Martha Kowalski",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_MARTHA_BAR,
			"billboard_height": 1.76,
			"size": Vector3(0.8, 1.75, 0.6),
		}, Vector3(-1.4, 0.0, -2.8))

		_add_investigable({
			"investigable_id": "npc_clara_bar",
			"display_name": "Clara Kowalski",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_CLARA_BAR,
			"billboard_height": 1.68,
			"size": Vector3(0.75, 1.7, 0.6),
		}, Vector3(0.6, 0.0, -2.9))

		_add_investigable({
			"investigable_id": "npc_sheriff_bar",
			"display_name": "Xerife Arthur Graves",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_martha",
			"billboard_texture_path": DemoRoomAssets.SPR_SHERIFF_GRAVES,
			"billboard_height": 1.84,
			"size": Vector3(0.8, 1.8, 0.6),
		}, Vector3(2.4, 0.0, 1.6))

		_add_investigable({
			"investigable_id": "obj_bar_radio",
			"display_name": "Rádio AM 91.4",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_radio",
			"color": Color("#4A3E33"),
			"size": Vector3(0.55, 0.35, 0.35),
		}, Vector3(-3.1, 1.05, -1.6))

		_add_investigable({
			"investigable_id": "obj_bar_phone",
			"display_name": "Telefone de Disco (Cap. Miller)",
			"interaction_kind": "dialogue",
			"dialogue_id": "bar_phone",
			"color": Color("#2A2A2D"),
			"size": Vector3(0.4, 0.3, 0.4),
		}, Vector3(0.9, 1.05, -1.6))

		_add_investigable({
			"investigable_id": "obj_bar_gallon_triage",
			"display_name": "Galões de Água — Triagem com Clara (Minigame 2)",
			"interaction_kind": "action",
			"custom_action": "start_gallon_triage_minigame",
			"color": Color("#4A6E62"),
			"size": Vector3(0.9, 0.7, 0.9),
		}, Vector3(1.6, 0.0, -2.0))

		_add_investigable({
			"investigable_id": "obj_bar_workbench",
			"display_name": "Bancada de Síntese 1 (+1 Bloco)",
			"interaction_kind": "action",
			"custom_action": "bar_workbench",
			"hide_visual_mesh": true,
			"size": Vector3(1.8, 1.0, 0.9),
		}, Vector3(4.4, 0.0, -4.2))

		_add_investigable({
			"investigable_id": "obj_bar_rest_bed",
			"display_name": "Quarto dos Fundos — Descansar",
			"interaction_kind": "action",
			"custom_action": "bar_rest",
			"hide_visual_mesh": true,
			"size": Vector3(1.3, 0.9, 2.1),
		}, Vector3(4.8, 0.0, -1.8))

	elif scene_id == SCENE_ASHPINE_PRECINCT:
		_add_investigable({
			"investigable_id": "obj_precinct_stealth_window",
			"display_name": "Janela Lateral — Rota A Furtiva (Passo Sombrio)",
			"interaction_kind": "action",
			"custom_action": "precinct_route_stealth",
			"hide_visual_mesh": true,
			"size": Vector3(0.9, 1.5, 1.9),
		}, Vector3(-7.3, 0.5, -0.2))

		_add_investigable({
			"investigable_id": "obj_precinct_reception_desk",
			"display_name": "Balcão da Recepção — Rota B Social (Voz do Distintivo)",
			"interaction_kind": "action",
			"custom_action": "precinct_route_social",
			"billboard_texture_path": DemoRoomAssets.SPR_SHERIFF_GRAVES,
			"billboard_height": 1.84,
			"size": Vector3(1.0, 1.8, 0.9),
		}, Vector3(0.0, 0.0, 0.4))

		_add_investigable({
			"investigable_id": "obj_precinct_back_door",
			"display_name": "Porta dos Fundos — Rota C Força (Barra de Ferro)",
			"interaction_kind": "action",
			"custom_action": "precinct_route_force",
			"hide_visual_mesh": true,
			"size": Vector3(0.8, 2.2, 1.6),
		}, Vector3(7.4, 0.0, -0.2))

		_add_investigable({
			"investigable_id": "obj_precinct_evidence_locker",
			"display_name": "Gaveta de Apreensões — Sala de Evidências",
			"interaction_kind": "action",
			"custom_action": "inspect_precinct_evidence",
			"hide_visual_mesh": true,
			"size": Vector3(2.9, 1.6, 1.1),
		}, Vector3(0.0, 0.0, -5.0))

	elif scene_id == SCENE_COOP_ARCHIVE_SHED:
		_add_investigable({
			"investigable_id": "obj_coop_newspaper",
			"display_name": "Recorte de Jornal — Mesa de Triagem (Ano 74)",
			"interaction_kind": "clue",
			"clue_id": "clue_coop_drilling_news",
			"passive_skill_id": "mycelium_trail",
			"passive_difficulty": 7,
			"passive_note": "O mofo nos motores não é bolor comum — são hifas rígidas ligadas ao acidente de 74 na mineradora.",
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
				"color": Color("#5D8E7A"),
				"size": Vector3(0.45, 0.35, 0.45),
			}, Vector3(-7.0, 0.85, -4.0))

		_add_investigable({
			"investigable_id": "obj_coop_locked_cabinet",
			"display_name": "Armário de Arquivos (Cadeado 74-09-13)",
			"interaction_kind": "action",
			"custom_action": "open_padlock",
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
				"size": Vector3(1.0, 1.9, 0.8),
			}, Vector3(HillsideTrailBuilder.sample_center_x_at_z(w_z), HillsideTrailBuilder.sample_elevation_at_z(w_z), w_z))

		var top_x: float = HillsideTrailBuilder.sample_center_x_at_z(HillsideTrailBuilder.TRAIL_END_Z)
		_add_investigable({
			"investigable_id": "obj_mine_cocoon",
			"display_name": "Casulo Bioluminescente — Entrada das Minas",
			"interaction_kind": "action",
			"custom_action": "inspect_mine_cocoon",
			"hide_visual_mesh": true,
			"size": Vector3(1.8, 2.1, 1.8),
		}, Vector3(top_x + 1.4, HillsideTrailBuilder.TOTAL_ELEVATION_GAIN, -24.8))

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
	if hud != null:
		hud.update_reticle_and_prompt({}, false, {}, true)


func _set_investigables_enabled(enabled: bool) -> void:
	for key: Variant in _investigable_nodes.keys():
		var node: InvestigableObject3D = _investigable_nodes[key] as InvestigableObject3D
		if is_instance_valid(node):
			node.set_interaction_enabled(enabled)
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


func interact_with_door(door: InteractiveDoor3D) -> Dictionary:
	if door == null or not is_instance_valid(door):
		return {"ok": false, "error": "INVALID_DOOR"}
	if _is_combat_ui_open() or _is_any_modal_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return {"ok": false, "error": "BLOCKED_BY_ACTIVE_STATE"}
	if transition_fade != null and transition_fade.is_transitioning():
		return {"ok": false, "error": "TRANSITION_IN_PROGRESS"}

	var is_day: bool = world_state_manager.get_clock().get_period() == WorldTypes.DayPeriod.DAY
	var eval: Dictionary = door.evaluate_interaction(inventory_manager, player_stats, is_day, investigation_journal)
	var sfx_id: String = str(eval.get("sfx_id", ""))
	if audio_hooks != null and not sfx_id.is_empty():
		audio_hooks.play_sfx(sfx_id)

	var action: String = str(eval.get("action", ""))
	match action:
		"rest_motel":
			var fade_sec: float = float(eval.get("fade_duration", InteractiveDoor3D.YOHAKU_INTRA_SECONDS))
			transition_fade.run_yohaku_cut(fade_sec, func() -> void:
				var rest_res: Dictionary = world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, player_stats)
				if bool(rest_res.get("ok", false)):
					hud.show_toast(
						"Descanso no Pinecrest Motel (+%d HP, +%d STM, +%d Sanidade)." % [
							int(rest_res["data"]["hp_recovered"]),
							int(rest_res["data"]["stamina_recovered"]),
							int(rest_res["data"]["sanity_recovered"]),
						]
					)
				else:
					hud.show_toast("Descanso indisponível: %s" % str(rest_res.get("error", "")))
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
			var push_dir: Vector3 = door.global_transform.basis.z
			player.apply_pushback(push_dir, 1.1)
			investigation_journal.add_clue_by_id("clue_miasma_barrier")
			hud.show_toast(str(eval.get("message", "")))
			if door.action_kind == "demo_ending_barrier":
				_show_demo_act1_ending()
			return {"ok": false, "action": "locked_miasma", "sanity_delta": int(eval.get("sanity_delta", 0))}

		_:
			var msg: String = str(eval.get("message", ""))
			if not msg.is_empty():
				hud.show_toast(msg)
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
	# Causa raiz (fix): limpa holds [C]/[E], recarga em curso e FOV ao atravessar portas entre salas.
	_reset_transient_controls_and_fov()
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
	_refresh_notebook_ui()
	_refresh_world_ui_and_atmosphere()
	if not banner_msg.is_empty():
		hud.show_toast(banner_msg)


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
		world_state_manager.trigger_district_warning("district_2")
		padlock_overlay.close_modal()
		_sync_player_locks_and_cursor()
		hud.show_toast("Armário 74-09-13 aberto! Coletados: Fichas dos Desaparecidos + Mapa Rural.")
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
		+ "• Pistas registradas no Caderno: %d\n\n" % investigation_journal.get_collected_clue_ids().size()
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
			hud.show_toast("Equipamento obtido: %s." % item_label)
		return

	if target.interaction_kind == "action":
		_execute_custom_investigable_action(target)
		return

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
			player_stats.sanity,
			player_stats.max_sanity
		)
		if bool(passive.get("passed", false)) and not target.passive_note.is_empty():
			msg += " [%s]: %s" % [str(passive["skill_label"]), target.passive_note]
	hud.show_toast(msg)


func _start_dialogue_for_investigable(target: InvestigableObject3D) -> void:
	match target.dialogue_id:
		"motel_martha":
			dialogue_engine.start_dialogue(Act1DemoData.build_motel_checkin_dialogue())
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
			if not bool(dialogue_engine.get_flag("car_opening_completed", false)):
				dialogue_engine.set_flag("car_opening_completed", true)
				dialogue_engine.start_dialogue(Act1DemoData.build_car_opening_dialogue())
			else:
				dialogue_engine.start_dialogue(Act1DemoData.build_john_sedan_dialogue(inventory_manager.has_item("revolver_38", 1)))
		_:
			dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())


## Executa uma das 3 rotas da Delegacia (stealth / social / force) com garantia estrita de zero soft-lock.
## Falhar na Rota A (shadow_step) ou Rota B (badge_voice) nunca trava as demais rotas nem a Rota C (crowbar).
func attempt_precinct_route(route_id: String, fixed_roll: int = -1) -> Dictionary:
	if bool(dialogue_engine.get_flag("precinct_evidence_unlocked", false)):
		return {"ok": true, "already_unlocked": true, "route": route_id}

	match route_id:
		"stealth":
			var lantern_off: bool = player != null and not player.is_flashlight_enabled()
			var difficulty: int = 7 if lantern_off else 9
			var check: Dictionary = mental_skills.roll_active_check(
				"shadow_step",
				difficulty,
				player_stats.sanity,
				fixed_roll,
				player_stats.max_sanity
			)
			if bool(check.get("passed", false)):
				dialogue_engine.set_flag("precinct_evidence_unlocked", true)
				dialogue_engine.set_flag("precinct_route_used", "stealth")
				hud.show_toast("Rota A (Passo Sombrio) bem-sucedida! Sala de Evidências destrancada silenciosamente.")
				return {"ok": true, "unlocked": true, "route": "stealth", "check": check}
			hud.show_toast("Falhou na janela lateral (Passo Sombrio). Tente a Recepção (Rota B) ou a porta dos fundos com Barra de Ferro (Rota C).")
			return {"ok": false, "unlocked": false, "route": "stealth", "error": "SKILL_CHECK_FAILED", "check": check}

		"social":
			var check_b: Dictionary = mental_skills.roll_active_check(
				"badge_voice",
				9,
				player_stats.sanity,
				fixed_roll,
				player_stats.max_sanity
			)
			if bool(check_b.get("passed", false)):
				dialogue_engine.set_flag("precinct_evidence_unlocked", true)
				dialogue_engine.set_flag("precinct_route_used", "social")
				hud.show_toast("Rota B (Voz do Distintivo) bem-sucedida! Graves autoriza acesso à Sala de Evidências.")
				return {"ok": true, "unlocked": true, "route": "social", "check": check_b}
			hud.show_toast("Graves resistiu à pressão (Voz do Distintivo). A janela lateral (Rota A) e a porta dos fundos (Rota C) seguem livres.")
			return {"ok": false, "unlocked": false, "route": "social", "error": "SKILL_CHECK_FAILED", "check": check_b}

		"force":
			if not inventory_manager.has_item("crowbar", 1):
				hud.show_toast("Porta metálica travada. Pegue a Barra de Ferro no Galpão da Cooperativa ou use Rota A/B.")
				return {"ok": false, "unlocked": false, "route": "force", "error": "MISSING_CROWBAR"}
			dialogue_engine.set_flag("precinct_evidence_unlocked", true)
			dialogue_engine.set_flag("precinct_route_used", "force")
			world_state_manager.adjust_community_trust("precinct", -5)
			hud.show_toast("Rota C (Barra de Ferro): trava arrombada! (-5 Confiança Delegacia). Sala de Evidências aberta.")
			return {"ok": true, "unlocked": true, "route": "force"}

		_:
			return {"ok": false, "unlocked": false, "route": route_id, "error": "UNKNOWN_ROUTE"}


func _execute_custom_investigable_action(target: InvestigableObject3D) -> void:
	match target.custom_action:
		"open_padlock":
			if coop_padlock.is_unlocked():
				hud.show_toast("O armário 74-09-13 já foi aberto.")
				return
			_close_all_modals()
			padlock_overlay.open_puzzle(coop_padlock, player_stats.sanity, player_stats.max_sanity)
			_sync_player_locks_and_cursor()
		"start_charcoal_filter_minigame":
			if bool(dialogue_engine.get_flag("charcoal_filter_completed", false)):
				hud.show_toast("O Filtro de Carvão do Pinecrest Motel já foi vedado com Martha.")
				return
			_close_all_modals()
			_reset_transient_controls_and_fov()
			charcoal_filter_minigame.start()
			charcoal_filter_overlay.open_minigame(charcoal_filter_minigame)
			_refresh_world_ui_and_atmosphere()
			_sync_player_locks_and_cursor()
		"start_gallon_triage_minigame":
			if bool(dialogue_engine.get_flag("gallon_triage_completed", false)):
				hud.show_toast("A triagem de galões de água com Clara já foi concluída.")
				return
			_close_all_modals()
			_reset_transient_controls_and_fov()
			gallon_triage_minigame.start()
			gallon_triage_overlay.open_minigame(gallon_triage_minigame)
			_refresh_world_ui_and_atmosphere()
			_sync_player_locks_and_cursor()
		"motel_rest":
			transition_fade.run_yohaku_cut(InteractiveDoor3D.YOHAKU_INTRA_SECONDS, func() -> void:
				var rest_res: Dictionary = world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, player_stats)
				if bool(rest_res.get("ok", false)):
					hud.show_toast(
						"Descanso no Quarto 4 do Pinecrest Motel (+%d HP, +%d STM, +%d Sanidade)." % [
							int(rest_res["data"]["hp_recovered"]),
							int(rest_res["data"]["stamina_recovered"]),
							int(rest_res["data"]["sanity_recovered"]),
						]
					)
				else:
					hud.show_toast("Descanso indisponível: %s" % str(rest_res.get("error", "")))
			)
		"motel_coffee":
			if not inventory_manager.has_item("coffee_cup", 1):
				inventory_manager.add_item("coffee_cup", 1)
				hud.show_toast("Café preparado (2,5 colheres de açúcar) adicionado à pasta.")
			else:
				hud.show_toast("Você já tem uma xícara de Café (2,5 colheres) na pasta.")
		"open_deduction_board":
			_toggle_notebook_tab(DetectiveNotebookUI.Tab.DEDUCTION)
		"precinct_route_stealth":
			attempt_precinct_route("stealth")
		"precinct_route_social":
			attempt_precinct_route("social")
		"precinct_route_force":
			attempt_precinct_route("force")
		"inspect_precinct_evidence":
			if not bool(dialogue_engine.get_flag("precinct_evidence_unlocked", false)):
				hud.show_toast("Sala de Evidências trancada. Use Rota A (Janela), Rota B (Recepção) ou Rota C (Barra de Ferro).")
				return
			if not bool(dialogue_engine.get_flag("precinct_ammo_collected", false)):
				dialogue_engine.set_flag("precinct_ammo_collected", true)
				inventory_manager.add_item("ammo_38_cartridge", 4)
			investigation_journal.add_clue_by_id("clue_precinct_truck_permits")
			dialogue_engine.start_dialogue(Act1DemoData.build_precinct_evidence_dialogue())
		"inspect_mine_cocoon":
			dialogue_engine.set_flag("mine_cocoon_inspected", true)
			_pending_demo_ending_after_dialogue = true
			dialogue_engine.start_dialogue(Act1DemoData.build_mines_entrance_dialogue())
		"bar_rest":
			transition_fade.run_yohaku_cut(InteractiveDoor3D.YOHAKU_INTRA_SECONDS, func() -> void:
				var rest_res: Dictionary = world_state_manager.rest_at_hub(WorldTypes.REST_LOCATION_BAR, player_stats)
				if bool(rest_res.get("ok", false)):
					hud.show_toast(
						"Descanso no Bar concluído (+%d HP, +%d STM, +%d Sanidade)." % [
							int(rest_res["data"]["hp_recovered"]),
							int(rest_res["data"]["stamina_recovered"]),
							int(rest_res["data"]["sanity_recovered"]),
						]
					)
				else:
					hud.show_toast("Descanso no Bar indisponível: %s" % str(rest_res.get("error", "")))
			)
		"bar_workbench":
			var res: Dictionary = world_state_manager.on_synthesis_session_completed()
			if bool(res.get("ok", false)):
				_open_notebook_in_workbench()
				hud.show_toast("Sessão na Bancada de Síntese 1 (+1 bloco).")
		"start_trail_worker_combat":
			start_trail_worker_encounter()


func _on_charcoal_filter_completed(succeeded: bool) -> void:
	if not succeeded:
		return
	if not bool(dialogue_engine.get_flag("charcoal_filter_completed", false)):
		dialogue_engine.set_flag("charcoal_filter_completed", true)
		world_state_manager.adjust_community_trust("bar_motel", 20)
		if not inventory_manager.has_item("golden_bough_filter", 1):
			inventory_manager.add_item("golden_bough_filter", 1)
		world_state_manager.on_minigame_completed("charcoal_filter")
		hud.show_toast("Filtro de Carvão vedado! +20 Confiança Motel, Filtro \"Ramo de Ouro\" obtido (+1 bloco).")
	_refresh_notebook_ui()
	_refresh_world_ui_and_atmosphere()


func _on_gallon_triage_completed(succeeded: bool) -> void:
	if not succeeded:
		return
	if not bool(dialogue_engine.get_flag("gallon_triage_completed", false)):
		dialogue_engine.set_flag("gallon_triage_completed", true)
		world_state_manager.adjust_community_trust("clara", 20)
		if not inventory_manager.has_item("coop_keys", 1):
			inventory_manager.add_item("coop_keys", 1)
		investigation_journal.add_clue_by_id("clue_dream_buzz")
		world_state_manager.on_minigame_completed("gallon_triage")
		hud.show_toast("Triagem concluída! +20 Confiança Clara, Chaves da Cooperativa obtidas (+1 bloco).")
	_refresh_notebook_ui()
	_refresh_world_ui_and_atmosphere()


func _on_minigame_overlay_closed() -> void:
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _open_notebook_in_workbench() -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	_close_non_notebook_modals()
	_refresh_notebook_ui()
	notebook_ui.open_tab(DetectiveNotebookUI.Tab.INVENTORY, true)
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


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
	_refresh_notebook_ui()
	hud.show_toast("Suprimentos coletados: %s" % ", ".join(PackedStringArray(names)))


# --- Caderno Unificado (Ressalva 1: 100% bloqueado durante combate ACTIVE/VICTORY/DEFEAT e diálogo) ---

func _toggle_notebook_tab(target_tab: int) -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	if pause_menu != null and pause_menu.is_pause_open():
		return
	if (charcoal_filter_overlay != null and charcoal_filter_overlay.is_open()) or (gallon_triage_overlay != null and gallon_triage_overlay.is_open()):
		return
	if notebook_ui.is_open() and notebook_ui.get_active_tab() == target_tab:
		notebook_ui.close_notebook()
	else:
		_close_non_notebook_modals()
		_refresh_notebook_ui()
		notebook_ui.open_tab(target_tab, false)
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _on_journal_toggle_pressed() -> void:
	_toggle_notebook_tab(DetectiveNotebookUI.Tab.DEDUCTION)


func _on_inventory_toggle_pressed() -> void:
	_toggle_notebook_tab(DetectiveNotebookUI.Tab.INVENTORY)


func _on_map_toggle_pressed() -> void:
	_toggle_notebook_tab(DetectiveNotebookUI.Tab.MAP)


func _on_voices_tab_pressed() -> void:
	_toggle_notebook_tab(DetectiveNotebookUI.Tab.VOICES)


func _on_notebook_close_requested() -> void:
	notebook_ui.close_notebook()
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _close_non_notebook_modals() -> void:
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if charcoal_filter_overlay != null:
		charcoal_filter_overlay.close_minigame()
	if gallon_triage_overlay != null:
		gallon_triage_overlay.close_minigame()
	if demo_ending_overlay != null:
		demo_ending_overlay.close_modal()
	if pause_menu != null:
		pause_menu.set_pause_visible(false)


func _on_locale_selected(locale_code: String) -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = localization_manager.set_locale(locale_code)
	if bool(res.get("ok", false)):
		notebook_ui.set_map_feedback("Idioma alterado: %s" % locale_code)


func _on_travel_district_requested(district_id: String) -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = world_state_manager.travel_to_district(district_id)
	if bool(res.get("ok", false)):
		notebook_ui.set_map_feedback("Viagem concluída (+%d bloco)." % int(res["data"]["blocks_advanced"]))
	else:
		notebook_ui.set_map_feedback("Viagem bloqueada: %s" % str(res.get("error", "")))


func _on_rest_requested(location_id: String) -> void:
	if _is_combat_ui_open() or dialogue_engine.is_active():
		return
	var res: Dictionary = world_state_manager.rest_at_hub(location_id, player_stats)
	if bool(res.get("ok", false)):
		notebook_ui.set_map_feedback(
			"Descanso concluído (+%d HP, +%d STM, +%d Sanidade)." % [
				int(res["data"]["hp_recovered"]),
				int(res["data"]["stamina_recovered"]),
				int(res["data"]["sanity_recovered"]),
			]
		)
	else:
		notebook_ui.set_map_feedback("Descanso indisponível: %s" % str(res.get("error", "")))


func _on_enter_district_procedural_requested(district_id: String) -> void:
	var res: Dictionary = enter_district_procedural_wing(district_id)
	if not bool(res.get("ok", false)):
		notebook_ui.set_map_feedback("Ala indisponível: %s" % str(res.get("error", "")))


func _on_world_state_changed(_snapshot: Dictionary) -> void:
	_refresh_world_ui_and_atmosphere()


func _on_locale_changed(_new_locale: String) -> void:
	_refresh_world_ui_and_atmosphere()


func _refresh_world_ui_and_atmosphere() -> void:
	if world_state_manager == null:
		return
	var snap: Dictionary = world_state_manager.get_snapshot()
	var active_d: String = str(snap.get("active_district_id", WorldTypes.HUB_DISTRICT_ID))
	var d_state: int = world_state_manager.get_district_state(active_d)
	var clock_dict: Dictionary = snap.get("clock", {}) as Dictionary
	var time_block_val: int = int(clock_dict.get("time_block", world_state_manager.get_clock().get_block()))
	var day_num: int = int(clock_dict.get("day_number", world_state_manager.get_clock().get_day_number()))
	var formatted_time: String = str(clock_dict.get("formatted_time", world_state_manager.get_clock().get_formatted_time()))
	var block_key: String = WorldTypes.time_block_to_csv_key(time_block_val)
	var block_lbl: String = localization_manager.tr_ui(block_key) if localization_manager != null else block_key
	var cur_scene: String = scene_router.get_current_scene_id() if scene_router != null else ""
	var loc_name: String = _get_location_display_name(cur_scene, active_d)
	var has_filter: bool = inventory_manager != null and inventory_manager.has_item("golden_bough_filter", 1)
	var is_hyperox: bool = cur_scene == SCENE_HILLSIDE_TRAIL
	if hud != null:
		hud.update_world_banner(
			day_num,
			block_lbl,
			loc_name,
			d_state,
			_is_any_modal_open(),
			has_filter,
			formatted_time,
			is_hyperox
		)
	if notebook_ui != null:
		notebook_ui.update_world_and_map(
			snap,
			localization_manager,
			active_dungeon,
			cur_scene,
			_visited_proc_rooms,
			_cleared_proc_rooms,
			world_state_manager.get_all_community_trust()
		)
	if scene_router != null:
		var room_node: Node = scene_router.get_current_scene_node()
		if room_node != null:
			WorldAtmosphereApplier.apply_to_room(room_node, snap["visual_profile"] as Dictionary)


func _on_equip_pharmakon_requested(item_id: String) -> void:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	if combat_manager.set_equipped_pharmakon(item_id):
		var def: ItemData = inventory_manager.get_item_definition(item_id)
		var label: String = def.display_name if def != null else item_id
		notebook_ui.set_inventory_feedback("Equipado no slot [Q]: %s" % label)
		_refresh_notebook_ui()
		_refresh_sulfur_hud()


func _on_use_inventory_item_requested(item_id: String) -> void:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		if notebook_ui != null and notebook_ui.is_open():
			notebook_ui.set_inventory_feedback("Em combate tempo real use [Q] para Phármakon.")
		return
	var result: Dictionary = inventory_manager.use_item_in_world(item_id, player_stats)
	if bool(result.get("ok", false)):
		var feedback: String = "Item usado: %s" % str(result["data"]["display_name"])
		if item_id == "whiskey_flask" and investigation_journal != null:
			var erased: Array[String] = investigation_journal.erase_recent_deductions(1)
			if not erased.is_empty():
				feedback += " (Letes: %d dedução borrada)" % erased.size()
		if notebook_ui.is_open():
			notebook_ui.set_inventory_feedback(feedback)
		_refresh_notebook_ui()
		_refresh_sulfur_hud()
	elif notebook_ui.is_open():
		notebook_ui.set_inventory_feedback("Não foi possível usar: %s" % str(result.get("error", "")))


func _on_combine_inventory_items_requested(item_a_id: String, item_b_id: String) -> void:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	var result: Dictionary = inventory_manager.combine_items(item_a_id, item_b_id)
	if bool(result.get("ok", false)):
		notebook_ui.set_inventory_feedback("Criado: %s!" % str(result["data"]["result_display_name"]))
		_refresh_notebook_ui()
		_refresh_sulfur_hud()
	else:
		notebook_ui.set_inventory_feedback("Sem receita para esses itens (%s)." % str(result.get("error", "")))


func _on_dialogue_choice_selected(option_index: int) -> void:
	if not dialogue_engine.is_active():
		return
	dialogue_engine.choose_option(option_index)


func _on_dialogue_close_requested() -> void:
	dialogue_engine.end_dialogue()


func _on_dialogue_updated(snapshot: Dictionary) -> void:
	if notebook_ui != null:
		notebook_ui.close_notebook()
	if pause_menu != null:
		pause_menu.set_pause_visible(false)
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if charcoal_filter_overlay != null:
		charcoal_filter_overlay.close_minigame()
	if gallon_triage_overlay != null:
		gallon_triage_overlay.close_minigame()
	if demo_ending_overlay != null:
		demo_ending_overlay.close_modal()
	if player != null:
		player.set_dialogue_zoom(true)
	investigation_hud.update_dialogue_from_snapshot(snapshot)
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _on_dialogue_ended(_dialogue_id: String, _flags: Dictionary) -> void:
	if player != null:
		player.set_dialogue_zoom(false)
	investigation_hud.update_dialogue_from_snapshot(dialogue_engine.get_current_snapshot())
	_refresh_notebook_ui()
	_refresh_world_ui_and_atmosphere()
	_refresh_sulfur_hud()
	if _pending_demo_ending_after_dialogue:
		_pending_demo_ending_after_dialogue = false
		_show_demo_act1_ending()
		return
	_sync_player_locks_and_cursor()


func _on_deduction_combine_requested(clue_a_id: String, clue_b_id: String) -> void:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	_apply_deduction_result(investigation_journal.combine_clues(clue_a_id, clue_b_id))


func _on_deduction_combine_many_requested(clue_ids: Array[String]) -> void:
	if _is_combat_ui_open() or (dialogue_engine != null and dialogue_engine.is_active()):
		return
	_apply_deduction_result(investigation_journal.combine_clue_list(clue_ids))


func _apply_deduction_result(result: Dictionary) -> void:
	if bool(result.get("ok", false)):
		var ded: Dictionary = result["data"]["deduction"] as Dictionary
		var status_tag: String = "Dedução concluída" if bool(ded["is_correct"]) else "Hipótese arriscada registrada"
		notebook_ui.set_deduction_feedback("%s: %s" % [status_tag, str(ded["title"])])
		_refresh_notebook_ui()
	else:
		notebook_ui.set_deduction_feedback("Essas pistas não formam uma dedução válida (%s)." % str(result["error"]))


func _on_deduction_erased(deduction_id: String) -> void:
	if notebook_ui != null:
		notebook_ui.record_lethe_smudge(deduction_id)
	_refresh_notebook_ui()


func _close_all_modals() -> void:
	_pending_demo_ending_after_dialogue = false
	if dialogue_engine != null and dialogue_engine.is_active():
		dialogue_engine.end_dialogue()
	if investigation_hud != null:
		investigation_hud.close_all_modals()
	if notebook_ui != null:
		notebook_ui.close_notebook()
	if pause_menu != null:
		pause_menu.set_pause_visible(false)
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if charcoal_filter_overlay != null:
		charcoal_filter_overlay.close_minigame()
	if gallon_triage_overlay != null:
		gallon_triage_overlay.close_minigame()
	if demo_ending_overlay != null:
		demo_ending_overlay.close_modal()
	_refresh_world_ui_and_atmosphere()
	_sync_player_locks_and_cursor()


func _is_combat_ui_open() -> bool:
	return combat_manager != null and combat_manager.get_state() != CombatTypes.CombatState.INACTIVE


## Sincroniza travas do PlayerController e cursor:
## - Qualquer modal aberto (Pausa/Caderno/Diálogo/Cadeado/Minigames/Fim): trava WASD + câmera + cursor VISÍVEL.
## - Combate ACTIVE (Sulfur): movimentação livre em 1ª pessoa + câmera livre + headbob OFF na mira .38.
## - VICTORY / DEFEAT: trava WASD + cursor VISÍVEL para clicar Continuar.
func _sync_player_locks_and_cursor() -> void:
	if player == null:
		return
	var modal_open: bool = _is_any_modal_open()
	var cstate: int = combat_manager.get_state() if combat_manager != null else CombatTypes.CombatState.INACTIVE

	player.set_aiming_fps(
		cstate == CombatTypes.CombatState.ACTIVE
		and combat_manager.get_active_slot() == CombatTypes.WeaponSlot.REVOLVER_38
	)

	if modal_open:
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(true)
		player.set_look_locked(true)
		if not _is_headless():
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return

	if cstate == CombatTypes.CombatState.ACTIVE:
		# Combate tempo real Sulfur: movimentação WASD livre (esquiva e melee consomem Stamina).
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(false)
		player.set_look_locked(false)
	elif cstate != CombatTypes.CombatState.INACTIVE:
		# VICTORY / DEFEAT: trava locomoção e libera cursor para o botão Continuar.
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(true)
		player.set_look_locked(false)
		if not _is_headless():
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		return
	else:
		player.set_stamina_movement_mode(false)
		player.set_movement_locked(false)
		player.set_look_locked(false)

	if not _is_headless() and unified_input != null and not unified_input.is_touch_active():
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_journal_data_changed(_arg: Variant = null) -> void:
	_refresh_notebook_ui()


func _on_inventory_data_changed(_arg: Variant = null) -> void:
	_refresh_notebook_ui()
	_refresh_sulfur_hud()
	_refresh_world_ui_and_atmosphere()


func _on_player_stats_changed(snapshot: Dictionary) -> void:
	var cur_san: int = int(snapshot.get("sanity", player_stats.sanity if player_stats != null else 100))
	var cur_max_san: int = int(snapshot.get("max_sanity", player_stats.max_sanity if player_stats != null else 100))
	if cur_san == _last_hud_sanity and cur_max_san == _last_hud_max_sanity:
		return
	_last_hud_sanity = cur_san
	_last_hud_max_sanity = cur_max_san
	_refresh_notebook_ui()
	_update_post_process()
	if _is_combat_ui_open() and combat_hud != null:
		combat_hud.update_from_snapshot(combat_manager.get_state_snapshot())


func _refresh_notebook_ui() -> void:
	if notebook_ui == null:
		return
	notebook_ui.update_investigation_and_voices(
		mental_skills,
		investigation_journal,
		player_stats.sanity,
		player_stats.max_sanity
	)
	notebook_ui.update_inventory(
		inventory_manager,
		combat_manager.get_equipped_pharmakon_id() if combat_manager != null else "corrosive_chitin_serum"
	)
	var cur_id: String = scene_router.get_current_scene_id() if scene_router != null else ""
	notebook_ui.update_world_and_map(
		world_state_manager.get_snapshot(),
		localization_manager,
		active_dungeon,
		cur_id,
		_visited_proc_rooms,
		_cleared_proc_rooms,
		world_state_manager.get_all_community_trust()
	)


func _refresh_sulfur_hud() -> void:
	if hud == null or combat_manager == null:
		return
	var snap: Dictionary = combat_manager.get_state_snapshot()
	var ph_id: String = str(snap.get("equipped_pharmakon_id", ""))
	var ph_def: ItemData = inventory_manager.get_item_definition(ph_id) if inventory_manager != null else null
	var ph_label: String = ph_def.display_name if ph_def != null else ph_id
	hud.update_sulfur_combat_state(snap, ph_label)


func _sync_viewmodel_motion(visible_vm: bool) -> void:
	if hud == null or player == null:
		return
	var motion: Dictionary = player.get_viewmodel_motion()
	hud.update_viewmodel_motion(motion["sway"] as Vector2, motion["bob"] as Vector2, visible_vm)


func _update_post_process() -> void:
	if retro_post_process == null or player_stats == null:
		return
	var ptsd_on: bool = combat_manager != null and combat_manager.is_ptsd_active()
	retro_post_process.update_from_sanity(player_stats.sanity, player_stats.max_sanity, ptsd_on)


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


# --- Ações em Tempo Real Sulfur ([1]-[4], Clique Esq, [R], [Q], [Shift/Espaço]) ---

func _on_weapon_slot_pressed(slot_index: int) -> void:
	if _is_any_modal_open():
		return
	# Causa raiz (fix): bloqueia troca de slot enquanto tela de VICTORY/DEFEAT aguarda confirmação.
	var cstate: int = combat_manager.get_state() if combat_manager != null else CombatTypes.CombatState.INACTIVE
	if cstate == CombatTypes.CombatState.VICTORY or cstate == CombatTypes.CombatState.DEFEAT:
		return
	var res: Dictionary = combat_manager.equip_slot(slot_index)
	if bool(res.get("ok", false)):
		if slot_index == CombatTypes.WeaponSlot.FLASHLIGHT and player != null and not player.is_flashlight_enabled():
			player.set_flashlight_enabled(true)
		_refresh_sulfur_hud()
		_sync_player_locks_and_cursor()


func _on_primary_fire_pressed() -> void:
	if not combat_manager.is_active() or _is_any_modal_open():
		return
	var slot: int = combat_manager.get_active_slot()
	var result: Dictionary = {}
	match slot:
		CombatTypes.WeaponSlot.REVOLVER_38:
			_last_aim_result = FpsAimCaster.cast_from_camera(
				player.get_camera(),
				FpsAimCaster.DEFAULT_MAX_RANGE,
				[player.get_rid()]
			)
			result = combat_manager.fire_revolver(_last_aim_result)
			if bool(result.get("ok", false)):
				hud.trigger_viewmodel_recoil(1.0)
		CombatTypes.WeaponSlot.CROWBAR:
			var aimed_id: String = _get_valid_aimed_enemy_id()
			var dist: float = _compute_distance_to_enemy(aimed_id)
			result = combat_manager.perform_melee_swing(aimed_id, dist)
			if bool(result.get("ok", false)):
				hud.trigger_viewmodel_recoil(0.75)
		CombatTypes.WeaponSlot.FLASHLIGHT:
			if player != null:
				player.set_flashlight_enabled(true)
			var lit_id: String = _get_valid_aimed_enemy_id()
			if not lit_id.is_empty():
				result = combat_manager.apply_lantern_exposure(lit_id)
			else:
				return
		CombatTypes.WeaponSlot.EXTRACTION_KIT:
			hud.show_toast("Aproxime-se de um alvo ATORDOADO e segure [E] para extrair.", 2.5)
			return

	if not result.is_empty() and not bool(result.get("ok", false)):
		hud.show_toast("Ação bloqueada: %s" % str(result.get("error", "")), 2.5)


func _on_reload_pressed() -> void:
	if _is_any_modal_open():
		return
	var cstate: int = combat_manager.get_state() if combat_manager != null else CombatTypes.CombatState.INACTIVE
	if cstate == CombatTypes.CombatState.VICTORY or cstate == CombatTypes.CombatState.DEFEAT:
		return
	var res: Dictionary = combat_manager.start_reload()
	if not bool(res.get("ok", false)):
		var err: String = str(res.get("error", ""))
		if err == "NO_RESERVE_AMMO":
			hud.show_toast("Sem cartuchos .38 na reserva!", 2.5)
		elif err == "CYLINDER_ALREADY_FULL":
			hud.show_toast("Tambor .38 já está cheio.", 2.0)
		elif err == "REVOLVER_NOT_EQUIPPED":
			hud.show_toast("Equipe o Revólver .38 [1] para recarregar.", 2.0)
	else:
		_refresh_sulfur_hud()


func _on_quick_pharmakon_pressed() -> void:
	if not combat_manager.is_active() or _is_any_modal_open():
		return
	var aimed_id: String = _get_valid_aimed_enemy_id()
	var res: Dictionary = combat_manager.use_equipped_pharmakon(aimed_id)
	if not bool(res.get("ok", false)):
		hud.show_toast("Phármakon indisponível: %s" % str(res.get("error", "")), 2.5)
	else:
		_refresh_sulfur_hud()


func _on_dodge_pressed() -> void:
	# Ressalva 2: ignora dodge sempre que qualquer modal estiver aberto ou fora de combate ACTIVE.
	if _is_any_modal_open() or not combat_manager.is_active():
		return
	var move_dir: Vector2 = unified_input.get_move_vector() if unified_input != null else Vector2.RIGHT
	if move_dir.length_squared() <= 0.01:
		move_dir = Vector2.RIGHT
	var res: Dictionary = combat_manager.try_dodge(move_dir)
	if bool(res.get("ok", false)) and player != null:
		player.apply_dodge_impulse(move_dir, 2.0)
	elif not bool(res.get("ok", false)):
		hud.show_toast("Esquiva indisponível: %s" % str(res.get("error", "")), 2.0)


func _on_combat_snapshot_updated(snapshot: Dictionary) -> void:
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)
	_refresh_sulfur_hud()


func _on_combat_action_resolved(result: Dictionary) -> void:
	_sync_enemy_targets()
	if result.has("snapshot"):
		combat_hud.update_from_snapshot(result["snapshot"] as Dictionary)
	_refresh_sulfur_hud()


func _on_gore_triggered(intensity: float, _source_id: String) -> void:
	if retro_post_process != null:
		retro_post_process.trigger_gore_flash(intensity)


func _on_ptsd_countdown_updated(active: bool, current_number: int, _progress: float) -> void:
	if hud != null:
		hud.update_ptsd_overlay(active, current_number)
	_update_post_process()


func _on_extraction_progress_updated(active: bool, progress: float, _target_enemy_id: String) -> void:
	if hud != null:
		hud.update_extraction_arc(active, progress)


func _on_combat_ended(victory: bool, snapshot: Dictionary) -> void:
	# Ressalva 1: zera holds, recarga e FOV ao encerrar combate.
	_reset_transient_controls_and_fov()
	if notebook_ui != null:
		notebook_ui.close_notebook()
	if padlock_overlay != null:
		padlock_overlay.close_modal()
	if charcoal_filter_overlay != null:
		charcoal_filter_overlay.close_minigame()
	if gallon_triage_overlay != null:
		gallon_triage_overlay.close_minigame()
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
		if world_state_manager != null:
			world_state_manager.on_combat_completed()
	_is_trail_worker_encounter = false
	_sync_enemy_targets()
	combat_hud.update_from_snapshot(snapshot)
	_set_investigables_enabled(false)
	_refresh_notebook_ui()
	_refresh_sulfur_hud()
	_sync_player_locks_and_cursor()


func _on_scene_changed(_previous_id: String, new_scene_id: String, scene_node: Node) -> void:
	if world_state_manager != null and scene_node != null:
		WorldAtmosphereApplier.apply_to_room(scene_node, world_state_manager.get_active_visual_profile())
	_refresh_world_ui_and_atmosphere()
	_update_status_for_room(new_scene_id)


func _get_default_spawn_for_scene(scene_id: String) -> Vector3:
	match scene_id:
		SCENE_ASHPINE_MAIN_STREET:
			return MainStreetBuilder.DEFAULT_SPAWN
		SCENE_MOTEL_HUB:
			return MotelHubBuilder.DEFAULT_SPAWN
		SCENE_RUSTY_LANTERN_BAR:
			return BarLocalBuilder.DEFAULT_SPAWN
		SCENE_ASHPINE_PRECINCT:
			return PrecinctBuilder.DEFAULT_SPAWN
		SCENE_COOP_ARCHIVE_SHED:
			return CoopShedBuilder.DEFAULT_SPAWN
		SCENE_HILLSIDE_TRAIL:
			return HillsideTrailBuilder.DEFAULT_SPAWN
		_:
			return DEFAULT_SPAWN_POSITION


func _get_location_display_name(scene_id: String, district_id: String) -> String:
	match scene_id:
		SCENE_ASHPINE_MAIN_STREET:
			return "Rua Principal de Ashpine"
		SCENE_MOTEL_HUB:
			return "Pinecrest Motel (Quarto 4)"
		SCENE_RUSTY_LANTERN_BAR:
			return "The Rusty Lantern (Bar)"
		SCENE_ASHPINE_PRECINCT:
			return "Delegacia de Ashpine"
		SCENE_COOP_ARCHIVE_SHED:
			return "Galpão da Cooperativa"
		SCENE_HILLSIDE_TRAIL:
			return "Entrada das Minas Abandonadas"
		SCENE_TEST_ROOM:
			return "Sandbox — Sala de Teste"
		SCENE_SECONDARY_ROOM:
			return "Sandbox — Sala Secundária"
		_:
			if DungeonTypes.is_procedural_room_id(scene_id):
				return "Ala Mutável (" + scene_id + ")"
			return district_id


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
	# UI_UX_SPEC v2.0 Regra #2: zero barra fixa de atalhos; exibe apenas dica breve com fade 4s.
	var loc_name: String = _get_location_display_name(
		room_id,
		world_state_manager.get_active_district_id() if world_state_manager != null else WorldTypes.HUB_DISTRICT_ID
	)
	hud.show_toast("%s — [Tab] Caderno | [ESC] Controles" % loc_name, 4.0)


func _to_typed_string_array(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for item: Variant in (raw as Array):
			if item is String and not (item as String).is_empty():
				out.append(item as String)
	return out


func _is_headless() -> bool:
	return DisplayServer.get_name() == "headless"
