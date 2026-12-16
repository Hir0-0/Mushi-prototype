class_name GameHUD
extends CanvasLayer

## HUD Unificado Contínuo v2.0 (UI_UX_SPEC.md v2.0 — Canon Master v4, Issue #10).
##
## Construído 100% via código, SEM barra de AP e SEM faixa fixa de atalhos de debug:
## - Topo-esquerdo: Relógio/Local + selo de estado (NORMAL / WARNING / CORROMPIDA) + pausa.
## - Canto inferior esquerdo: Ficha Policial Analógica (HP, Stamina, Sanidade + Hiperoxigenação/Filtro).
## - Base central: Barra Rápida Sulfur ([1].38, [2]Lanterna, [3]Barra, [4]Kit, [Q]Phármakon, [C]15->0)
##   + Tambor físico do .38 (● ● ○ ○ ○ ○ [R]) e barra de recarga manual.
## - Centro: Retículo Dinâmico (ui_reticle_sheet.png 80x16 NEAREST), prompt discreto de 1 linha,
##   leitura de alvo em combate, Arco Circular de Extração [Segurar E], Overlay PTSD 15->0 e toast 4s.
## - Canto inferior direito: Viewmodels 2D (vm_*.png 256x256 NEAREST) com sway, headbob e coice.

signal weapon_slot_button_pressed(slot: int)
signal quick_pharmakon_button_pressed
signal reload_button_pressed
signal interact_prompt_pressed

enum ReticleFrame {
	DOT = 0,
	DOOR = 1,
	LOCK = 2,
	EYE = 3,
	FPS_CROSSHAIR = 4,
}

const RETICLE_SHEET_PATH: String = "res://assets/final/ui/ui_reticle_sheet.png"
const VIEWMODEL_PATHS: Dictionary = {
	CombatTypes.WeaponSlot.REVOLVER_38: "res://assets/final/weapons/vm_revolver_38.png",
	CombatTypes.WeaponSlot.FLASHLIGHT: "res://assets/final/weapons/vm_flashlight.png",
	CombatTypes.WeaponSlot.CROWBAR: "res://assets/final/weapons/vm_crowbar.png",
	CombatTypes.WeaponSlot.EXTRACTION_KIT: "res://assets/final/weapons/vm_extraction_kit.png",
}

const DEFAULT_TOAST_DURATION_SEC: float = 4.0

## Subcontrole leve para desenhar o Arco Circular de Extração em Tempo Real ([Segurar E]).
class ExtractionArcControl extends Control:
	var progress: float = 0.0
	var active: bool = false

	func _draw() -> void:
		if not active or progress <= 0.0:
			return
		var center: Vector2 = size * 0.5
		var radius: float = minf(size.x, size.y) * 0.42
		draw_arc(center, radius, 0.0, TAU, 36, Color(0.10, 0.14, 0.12, 0.65), 5.0, true)
		var end_angle: float = -PI * 0.5 + TAU * clampf(progress, 0.0, 1.0)
		draw_arc(center, radius, -PI * 0.5, end_angle, 36, Color("#9ED9B6"), 5.0, true)

var _ui_built: bool = false
var _bound_stats: PlayerStats = null
var _localization: LocalizationManager = null
var _last_snapshot: Dictionary = {}

# Topo-esquerdo: Relógio, Local & Estado
var _clock_banner_label: Label = null
var _clock_pause_label: Label = null

# Inferior esquerdo: Ficha Policial (HP / Stamina / Sanidade / Hiperoxigenação-Filtro — SEM AP)
var _hp_bar: ProgressBar = null
var _hp_label: Label = null
var _stamina_bar: ProgressBar = null
var _stamina_label: Label = null
var _sanity_bar: ProgressBar = null
var _sanity_label: Label = null
var _sanity_state_label: Label = null
var _filter_badge_label: Label = null

# Centro: Retículo Dinâmico 80x16, Prompt 1 linha, Alvo, Arco de Extração, PTSD 15->0 e Toast 4s
var _reticle_rect: TextureRect = null
var _reticle_atlas: AtlasTexture = null
var _reticle_frame: int = ReticleFrame.DOT
var _reticle_base_offset: Vector2 = Vector2(-16.0, -16.0)
var _reticle_tremor_time: float = 0.0
var _reticle_tremor_active: bool = false
var _prompt_button: Button = null
var _target_info_label: Label = null
var _extraction_arc: ExtractionArcControl = null
var _extraction_label: Label = null
var _ptsd_overlay_label: Label = null
var _toast_label: Label = null
var _toast_timer: float = 0.0

# Base central: Barra Rápida Sulfur + Tambor .38
var _slot_buttons: Array[Button] = []
var _pharmakon_button: Button = null
var _ptsd_hint_label: Label = null
var _cylinder_label: Label = null
var _reload_bar: ProgressBar = null

# Inferior direito: Viewmodel 2D (vm_*.png 256x256 NEAREST)
var _viewmodel_rect: TextureRect = null
var _viewmodel_base_pos: Vector2 = Vector2(-264.0, -264.0)
var _viewmodel_slot: int = CombatTypes.WeaponSlot.REVOLVER_38
var _viewmodel_recoil: float = 0.0
var _viewmodel_textures: Dictionary = {}

var _touch_overlay: Control = null


func _ready() -> void:
	name = "GameHUD"
	layer = 10
	ensure_ui_built()
	if _bound_stats != null:
		update_stats_from_dict(_bound_stats.to_dict())


func _process(delta: float) -> void:
	step_visuals(delta)


## Avança fade do toast de 4s, tremor do retículo (< 50% Sanidade) e retorno de coice do viewmodel.
func step_visuals(delta: float) -> void:
	ensure_ui_built()
	if not is_finite(delta) or delta < 0.0:
		return
	var dt: float = delta
	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - dt)
		if _toast_timer <= 0.0:
			_toast_label.visible = false
			_toast_label.text = ""
		elif _toast_timer < 0.8:
			_toast_label.modulate.a = clampf(_toast_timer / 0.8, 0.0, 1.0)
		else:
			_toast_label.modulate.a = 1.0

	if _viewmodel_recoil > 0.0:
		_viewmodel_recoil = maxf(0.0, _viewmodel_recoil - dt * 5.0)

	if _reticle_rect != null:
		if _reticle_tremor_active:
			_reticle_tremor_time += dt * 16.0
			var jx: float = sin(_reticle_tremor_time * 1.7) * 3.5
			var jy: float = cos(_reticle_tremor_time * 2.3) * 3.0
			_reticle_rect.offset_left = _reticle_base_offset.x + jx
			_reticle_rect.offset_top = _reticle_base_offset.y + jy
			_reticle_rect.offset_right = _reticle_base_offset.x + 32.0 + jx
			_reticle_rect.offset_bottom = _reticle_base_offset.y + 32.0 + jy
		else:
			_reticle_rect.offset_left = _reticle_base_offset.x
			_reticle_rect.offset_top = _reticle_base_offset.y
			_reticle_rect.offset_right = _reticle_base_offset.x + 32.0
			_reticle_rect.offset_bottom = _reticle_base_offset.y + 32.0


## Constrói toda a árvore de UI v2.0 manualmente via código (idempotente, 100% FOCUS_NONE).
func ensure_ui_built() -> void:
	if _ui_built:
		return

	var root: Control = Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# 1) Topo-esquerdo: Relógio & Local (UI_UX_SPEC §2)
	var top_panel: PanelContainer = _create_analog_panel("ClockLocationPanel")
	top_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top_panel.offset_left = 16.0
	top_panel.offset_top = 14.0
	top_panel.offset_right = 540.0
	top_panel.offset_bottom = 52.0
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_panel)

	var top_hbox: HBoxContainer = HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 10)
	top_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_child(top_hbox)

	_clock_banner_label = Label.new()
	_clock_banner_label.name = "ClockBannerLabel"
	_clock_banner_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clock_banner_label.modulate = Color("#E6DEC8")
	_clock_banner_label.text = "[DIA 1 · ANOITECER · NORMAL]  Rua Principal"
	_clock_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_child(_clock_banner_label)

	_clock_pause_label = Label.new()
	_clock_pause_label.name = "ClockPauseLabel"
	_clock_pause_label.text = "[PAUSADO]"
	_clock_pause_label.modulate = Color("#E09F3E")
	_clock_pause_label.visible = false
	_clock_pause_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_child(_clock_pause_label)

	# 2) Canto inferior esquerdo: Ficha Policial Analógica (HP, Stamina, Sanidade + Filtro — SEM AP!)
	var stats_panel: PanelContainer = _create_analog_panel("PoliceSheetPanel")
	stats_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	stats_panel.offset_left = 16.0
	stats_panel.offset_top = -172.0
	stats_panel.offset_right = 296.0
	stats_panel.offset_bottom = -16.0
	stats_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(stats_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "StatsVBox"
	vbox.add_theme_constant_override("separation", 5)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_panel.add_child(vbox)

	var hp_row: Dictionary = _create_stat_row("HP", Color("#8C2D2D"))
	_hp_label = hp_row["label"] as Label
	_hp_bar = hp_row["bar"] as ProgressBar
	vbox.add_child(hp_row["container"] as Control)

	var stamina_row: Dictionary = _create_stat_row("Stamina", Color("#2B4F38").lightened(0.28))
	_stamina_label = stamina_row["label"] as Label
	_stamina_bar = stamina_row["bar"] as ProgressBar
	vbox.add_child(stamina_row["container"] as Control)

	var sanity_row: Dictionary = _create_stat_row("Sanidade", Color("#5B639C"))
	_sanity_label = sanity_row["label"] as Label
	_sanity_bar = sanity_row["bar"] as ProgressBar
	vbox.add_child(sanity_row["container"] as Control)

	_sanity_state_label = Label.new()
	_sanity_state_label.name = "SanityStateLabel"
	_sanity_state_label.text = "Estado: Lúcido"
	_sanity_state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_sanity_state_label)

	_filter_badge_label = Label.new()
	_filter_badge_label.name = "FilterBadgeLabel"
	_filter_badge_label.text = ""
	_filter_badge_label.visible = false
	_filter_badge_label.modulate = Color("#9ED9B6")
	_filter_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_filter_badge_label)

	# 3) Base central: Barra Rápida Sulfur + Tambor .38 (SEM AP)
	var bar_panel: PanelContainer = _create_analog_panel("SulfurQuickBarPanel")
	bar_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar_panel.offset_left = -280.0
	bar_panel.offset_top = -126.0
	bar_panel.offset_right = 280.0
	bar_panel.offset_bottom = -16.0
	root.add_child(bar_panel)

	var bar_vbox: VBoxContainer = VBoxContainer.new()
	bar_vbox.add_theme_constant_override("separation", 6)
	bar_panel.add_child(bar_vbox)

	var slots_row: HBoxContainer = HBoxContainer.new()
	slots_row.name = "WeaponSlotsRow"
	slots_row.add_theme_constant_override("separation", 4)
	bar_vbox.add_child(slots_row)

	var slot_labels: Array[String] = ["[1] .38", "[2] Lanterna", "[3] Barra", "[4] Kit"]
	for i: int in range(slot_labels.size()):
		var btn: Button = _create_focus_none_button("WeaponSlotBtn_%d" % i, slot_labels[i])
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured_slot: int = i
		btn.pressed.connect(func() -> void: weapon_slot_button_pressed.emit(captured_slot))
		slots_row.add_child(btn)
		_slot_buttons.append(btn)

	var util_row: HBoxContainer = HBoxContainer.new()
	util_row.name = "UtilityQuickRow"
	util_row.add_theme_constant_override("separation", 6)
	bar_vbox.add_child(util_row)

	_pharmakon_button = _create_focus_none_button("QuickPharmakonButton", "[Q] Soro (x1)")
	_pharmakon_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pharmakon_button.pressed.connect(func() -> void: quick_pharmakon_button_pressed.emit())
	util_row.add_child(_pharmakon_button)

	var reload_btn: Button = _create_focus_none_button("ReloadQuickButton", "[R] Recarregar")
	reload_btn.custom_minimum_size = Vector2(115.0, 28.0)
	reload_btn.pressed.connect(func() -> void: reload_button_pressed.emit())
	util_row.add_child(reload_btn)

	_ptsd_hint_label = Label.new()
	_ptsd_hint_label.name = "PtsdQuickLabel"
	_ptsd_hint_label.text = "[C] 15→0"
	_ptsd_hint_label.modulate = Color("#E09F3E")
	_ptsd_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	util_row.add_child(_ptsd_hint_label)

	var ammo_row: HBoxContainer = HBoxContainer.new()
	ammo_row.add_theme_constant_override("separation", 10)
	ammo_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_vbox.add_child(ammo_row)

	_cylinder_label = Label.new()
	_cylinder_label.name = "CylinderAmmoLabel"
	_cylinder_label.text = "Tambor: ● ● ○ ○ ○ ○  | Res: 0 [R]"
	_cylinder_label.modulate = Color("#E6DEC8")
	_cylinder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ammo_row.add_child(_cylinder_label)

	_reload_bar = ProgressBar.new()
	_reload_bar.name = "ReloadProgressBar"
	_reload_bar.min_value = 0.0
	_reload_bar.max_value = 1.0
	_reload_bar.value = 0.0
	_reload_bar.show_percentage = false
	_reload_bar.visible = false
	_reload_bar.custom_minimum_size = Vector2(110.0, 12.0)
	_reload_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reload_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ammo_row.add_child(_reload_bar)

	# 4) Centro: Retículo Dinâmico (ui_reticle_sheet.png 80x16 NEAREST), Prompt, Arco e PTSD
	_reticle_rect = TextureRect.new()
	_reticle_rect.name = "DynamicReticle"
	_reticle_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_reticle_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_reticle_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_reticle_rect.set_anchors_preset(Control.PRESET_CENTER)
	_reticle_rect.offset_left = -16.0
	_reticle_rect.offset_top = -16.0
	_reticle_rect.offset_right = 16.0
	_reticle_rect.offset_bottom = 16.0
	_reticle_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var reticle_tex: Texture2D = DemoRoomAssets.load_texture(RETICLE_SHEET_PATH)
	if reticle_tex != null:
		_reticle_atlas = AtlasTexture.new()
		_reticle_atlas.atlas = reticle_tex
		_reticle_atlas.region = Rect2(0.0, 0.0, 16.0, 16.0)
		_reticle_rect.texture = _reticle_atlas
	root.add_child(_reticle_rect)

	_extraction_arc = ExtractionArcControl.new()
	_extraction_arc.name = "ExtractionArc"
	_extraction_arc.set_anchors_preset(Control.PRESET_CENTER)
	_extraction_arc.offset_left = -36.0
	_extraction_arc.offset_top = -36.0
	_extraction_arc.offset_right = 36.0
	_extraction_arc.offset_bottom = 36.0
	_extraction_arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_extraction_arc)

	_extraction_label = Label.new()
	_extraction_label.name = "ExtractionPromptLabel"
	_extraction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_extraction_label.set_anchors_preset(Control.PRESET_CENTER)
	_extraction_label.offset_left = -160.0
	_extraction_label.offset_top = -62.0
	_extraction_label.offset_right = 160.0
	_extraction_label.offset_bottom = -38.0
	_extraction_label.modulate = Color("#9ED9B6")
	_extraction_label.visible = false
	_extraction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_extraction_label)

	_prompt_button = _create_focus_none_button("ContextPromptButton", "")
	_prompt_button.set_anchors_preset(Control.PRESET_CENTER)
	_prompt_button.offset_left = -190.0
	_prompt_button.offset_top = 28.0
	_prompt_button.offset_right = 190.0
	_prompt_button.offset_bottom = 60.0
	_prompt_button.visible = false
	_prompt_button.pressed.connect(func() -> void: interact_prompt_pressed.emit())
	root.add_child(_prompt_button)

	_target_info_label = Label.new()
	_target_info_label.name = "TargetInfoLabel"
	_target_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_info_label.set_anchors_preset(Control.PRESET_CENTER)
	_target_info_label.offset_left = -220.0
	_target_info_label.offset_top = 64.0
	_target_info_label.offset_right = 220.0
	_target_info_label.offset_bottom = 90.0
	_target_info_label.visible = false
	_target_info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_target_info_label)

	_ptsd_overlay_label = Label.new()
	_ptsd_overlay_label.name = "PtsdCountdownOverlay"
	_ptsd_overlay_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ptsd_overlay_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_ptsd_overlay_label.offset_left = -180.0
	_ptsd_overlay_label.offset_top = 74.0
	_ptsd_overlay_label.offset_right = 180.0
	_ptsd_overlay_label.offset_bottom = 132.0
	_ptsd_overlay_label.add_theme_font_size_override("font_size", 34)
	_ptsd_overlay_label.modulate = Color(0.90, 0.87, 0.78, 0.88)
	_ptsd_overlay_label.visible = false
	_ptsd_overlay_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_ptsd_overlay_label)

	# Toast temporário (4s fade) substituindo a antiga barra permanente de atalhos de debug.
	_toast_label = Label.new()
	_toast_label.name = "TransientToastLabel"
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_label.offset_left = -340.0
	_toast_label.offset_top = 56.0
	_toast_label.offset_right = 340.0
	_toast_label.offset_bottom = 84.0
	_toast_label.modulate = Color("#E6DEC8")
	_toast_label.visible = false
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_toast_label)

	# 5) Canto inferior direito: Viewmodel 2D (vm_*.png 256x256 NEAREST)
	for slot_key: Variant in VIEWMODEL_PATHS.keys():
		var path: String = str(VIEWMODEL_PATHS[slot_key])
		var vm_tex: Texture2D = DemoRoomAssets.load_texture(path)
		if vm_tex != null:
			_viewmodel_textures[int(slot_key)] = vm_tex

	_viewmodel_rect = TextureRect.new()
	_viewmodel_rect.name = "Viewmodel2D"
	_viewmodel_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_viewmodel_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_viewmodel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_viewmodel_rect.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_viewmodel_rect.offset_left = _viewmodel_base_pos.x
	_viewmodel_rect.offset_top = _viewmodel_base_pos.y
	_viewmodel_rect.offset_right = -8.0
	_viewmodel_rect.offset_bottom = -8.0
	_viewmodel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_viewmodel_rect)

	_touch_overlay = _build_touch_overlay()
	_touch_overlay.visible = false
	root.add_child(_touch_overlay)

	_ui_built = true
	set_active_viewmodel_slot(CombatTypes.WeaponSlot.REVOLVER_38)
	update_stats_from_dict(PlayerStats.new().to_dict())


## Vincula o HUD a uma instância de PlayerStats para atualizações reativas.
func bind_stats(stats: PlayerStats) -> void:
	ensure_ui_built()
	if _bound_stats != null and _bound_stats.stats_changed.is_connected(update_stats_from_dict):
		_bound_stats.stats_changed.disconnect(update_stats_from_dict)
	_bound_stats = stats
	if _bound_stats != null:
		_bound_stats.stats_changed.connect(update_stats_from_dict)
		update_stats_from_dict(_bound_stats.to_dict())


func set_localization(loc: LocalizationManager) -> void:
	ensure_ui_built()
	if _localization != null and _localization.locale_changed.is_connected(_on_locale_changed):
		_localization.locale_changed.disconnect(_on_locale_changed)
	_localization = loc
	if _localization != null:
		_localization.locale_changed.connect(_on_locale_changed)
	if not _last_snapshot.is_empty():
		update_stats_from_dict(_last_snapshot)


## Atualiza a Ficha Policial (HP, Stamina, Sanidade — SEM barra de AP).
func update_stats_from_dict(snapshot: Dictionary) -> void:
	ensure_ui_built()
	_last_snapshot = snapshot.duplicate(true)

	var hp_lbl: String = _tr_label("UI_HUD_HP", "HP")
	var stm_lbl: String = _tr_label("UI_HUD_STAMINA", "Stamina")
	var san_lbl: String = _tr_label("UI_HUD_SANITY", "Sanidade")
	var state_prefix: String = _tr_label("UI_HUD_STATE_PREFIX", "Estado")

	var hp: int = int(snapshot.get("hp", PlayerStats.DEFAULT_MAX_HP))
	var max_hp: int = maxi(1, int(snapshot.get("max_hp", PlayerStats.DEFAULT_MAX_HP)))
	_hp_bar.max_value = float(max_hp)
	_hp_bar.value = float(hp)
	_hp_label.text = "%s: %d / %d" % [hp_lbl, hp, max_hp]

	var stamina: int = int(snapshot.get("stamina", PlayerStats.DEFAULT_MAX_STAMINA))
	var max_stamina: int = maxi(1, int(snapshot.get("max_stamina", PlayerStats.DEFAULT_MAX_STAMINA)))
	_stamina_bar.max_value = float(max_stamina)
	_stamina_bar.value = float(stamina)
	_stamina_label.text = "%s: %d / %d" % [stm_lbl, stamina, max_stamina]

	var sanity: int = int(snapshot.get("sanity", PlayerStats.DEFAULT_MAX_SANITY))
	var max_sanity: int = maxi(1, int(snapshot.get("max_sanity", PlayerStats.DEFAULT_MAX_SANITY)))
	_sanity_bar.max_value = float(max_sanity)
	_sanity_bar.value = float(sanity)
	_sanity_label.text = "%s: %d / %d" % [san_lbl, sanity, max_sanity]

	var san_state: int = SanityRules.get_state(sanity, max_sanity)
	match san_state:
		SanityRules.SanityState.COLLAPSE:
			var col_lbl: String = _tr_label("UI_SANITY_COLLAPSE", "Colapso")
			_sanity_state_label.text = "%s: %s (Recarga Lenta)" % [state_prefix, col_lbl]
			_sanity_state_label.modulate = Color("#C94A4A")
		SanityRules.SanityState.CONTAMINATED:
			var cont_lbl: String = _tr_label("UI_SANITY_CONTAMINATED", "Actéon")
			_sanity_state_label.text = "%s: %s" % [state_prefix, cont_lbl]
			_sanity_state_label.modulate = Color("#9ED9B6")
		_:
			var luc_lbl: String = _tr_label("UI_SANITY_LUCID", "Lúcido")
			_sanity_state_label.text = "%s: %s" % [state_prefix, luc_lbl]
			_sanity_state_label.modulate = Color("#E6DEC8")


## Atualiza a faixa topo-esquerdo de Relógio Híbrido (HH:MM), Local, Estado de Distrito e Filtro/Hiperoxigenação.
func update_world_banner(
	day_number: int,
	block_label: String,
	location_name: String,
	district_state: int,
	paused: bool = false,
	has_filter: bool = false,
	formatted_time: String = "",
	is_hyperoxygenated: bool = false
) -> void:
	ensure_ui_built()
	var state_tag: String = "NORMAL"
	var tag_color: Color = Color("#E6DEC8")
	if district_state == WorldTypes.DistrictState.WARNING:
		state_tag = "WARNING"
		tag_color = Color("#E09F3E")
	elif district_state == WorldTypes.DistrictState.CORRUPTED:
		state_tag = "CORROMPIDA"
		tag_color = Color("#9ED9B6")

	var time_part: String = (
		"%s (%s)" % [formatted_time, block_label]
		if not formatted_time.is_empty()
		else block_label
	)
	_clock_banner_label.text = "[DIA %d · %s · %s]  %s" % [
		day_number, time_part, state_tag, location_name
	]
	_clock_banner_label.modulate = tag_color
	_clock_pause_label.visible = paused

	if district_state == WorldTypes.DistrictState.CORRUPTED or is_hyperoxygenated or has_filter:
		_filter_badge_label.visible = true
		_filter_badge_label.text = (
			"Filtro \"Ramo de Ouro\": ATIVO"
			if has_filter
			else "ALERTA: Ar Hiperoxigenado (Sem Filtro)"
		)
		_filter_badge_label.modulate = Color("#9ED9B6") if has_filter else Color("#E09F3E")
	else:
		_filter_badge_label.visible = false
		_filter_badge_label.text = ""


## Atualiza Barra Rápida Sulfur, tambor físico .38, progresso de recarga e overlay PTSD/Extração.
func update_sulfur_combat_state(snapshot: Dictionary, pharmakon_label: String = "") -> void:
	ensure_ui_built()
	var active_slot: int = int(snapshot.get("active_slot", CombatTypes.WeaponSlot.REVOLVER_38))
	set_active_viewmodel_slot(active_slot)

	for i: int in range(_slot_buttons.size()):
		_slot_buttons[i].modulate = Color("#E09F3E") if i == active_slot else Color("#CBBFA4")

	var ammo: int = int(snapshot.get("ammo", CombatManager.DEFAULT_INITIAL_AMMO))
	var max_ammo: int = int(snapshot.get("max_ammo", CombatManager.MAX_CYLINDER_AMMO))
	var reserve: int = int(snapshot.get("reserve_ammo", 0))
	var pips: Array[String] = []
	for idx: int in range(max_ammo):
		pips.append("●" if idx < ammo else "○")
	var reload_prompt: String = " [R]" if ammo < max_ammo else ""
	_cylinder_label.text = "Tambor: %s  | Res: %d%s" % [" ".join(PackedStringArray(pips)), reserve, reload_prompt]

	var reloading: bool = bool(snapshot.get("reloading", false))
	_reload_bar.visible = reloading
	_reload_bar.value = float(snapshot.get("reload_progress", 0.0))

	var ph_count: int = int(snapshot.get("equipped_pharmakon_count", 0))
	var ph_name: String = pharmakon_label if not pharmakon_label.is_empty() else str(snapshot.get("equipped_pharmakon_id", "Phármakon"))
	_pharmakon_button.text = "[Q] %s (x%d)" % [ph_name, ph_count]
	_pharmakon_button.disabled = ph_count <= 0

	_reticle_tremor_active = bool(snapshot.get("has_aim_tremor", false))
	update_ptsd_overlay(
		bool(snapshot.get("ptsd_active", false)),
		int(snapshot.get("ptsd_current_number", CombatManager.PTSD_START_NUMBER))
	)
	update_extraction_arc(
		bool(snapshot.get("extraction_active", false)),
		float(snapshot.get("extraction_progress", 0.0))
	)


## Atualiza o Retículo Dinâmico (ui_reticle_sheet.png 80x16, 5 células) e o prompt de 1 linha.
func update_reticle_and_prompt(
	interaction_result: Dictionary,
	combat_active: bool,
	aim_result: Dictionary = {},
	hide_prompt: bool = false
) -> void:
	ensure_ui_built()
	if combat_active:
		_set_reticle_frame(ReticleFrame.FPS_CROSSHAIR)
		var hit: bool = bool(aim_result.get("hit", false))
		var is_weak: bool = bool(aim_result.get("is_weak_point", false))
		_reticle_rect.modulate = Color("#E09F3E") if (hit and is_weak) else Color("#E6DEC8")
		_prompt_button.visible = false
		if hit:
			var target_id: String = str(aim_result.get("enemy_id", ""))
			_target_info_label.text = (
				"[OLHOS COMPOSTOS / PONTO FRACO] %s" % target_id
				if is_weak
				else "[ALVO] %s" % target_id
			)
			_target_info_label.modulate = Color("#E09F3E") if is_weak else Color("#E6DEC8")
			_target_info_label.visible = true
		else:
			_target_info_label.visible = false
			_target_info_label.text = ""
		return

	_target_info_label.visible = false
	_target_info_label.text = ""
	_reticle_rect.modulate = Color("#E6DEC8")

	var hit_obj: bool = bool(interaction_result.get("hit", false))
	if not hit_obj or hide_prompt:
		_set_reticle_frame(ReticleFrame.DOT)
		_prompt_button.visible = false
		_prompt_button.text = ""
		return

	var kind: String = str(interaction_result.get("interaction_kind", "clue"))
	var verb: String = "Examinar"
	if kind == "door":
		var door_state: int = int(interaction_result.get("door_state", InteractiveDoor3D.DoorState.OPEN_INTRA))
		var is_locked: bool = (
			door_state == InteractiveDoor3D.DoorState.LOCKED_KEY
			or door_state == InteractiveDoor3D.DoorState.LOCKED_CLOSED
			or door_state == InteractiveDoor3D.DoorState.LOCKED_MIASMA
		)
		_set_reticle_frame(ReticleFrame.LOCK if is_locked else ReticleFrame.DOOR)
		verb = "Abrir" if not is_locked else "Trancada"
	elif kind == "dialogue":
		_set_reticle_frame(ReticleFrame.EYE)
		verb = "Conversar"
	elif kind == "pickup":
		_set_reticle_frame(ReticleFrame.EYE)
		verb = "Pegar"
	elif kind == "action":
		var custom_act: String = str(interaction_result.get("custom_action", ""))
		# Causa raiz (fix): MainScene registra o armário 74-09-13 com custom_action = "open_padlock".
		var is_padlock_action: bool = custom_act == "open_padlock" or custom_act == "coop_padlock"
		_set_reticle_frame(ReticleFrame.LOCK if is_padlock_action else ReticleFrame.EYE)
		verb = "Abrir" if is_padlock_action else "Usar"
	else:
		_set_reticle_frame(ReticleFrame.EYE)
		verb = "Examinar"

	_prompt_button.text = "[E] %s: %s" % [verb, str(interaction_result.get("display_name", "Objeto"))]
	_prompt_button.visible = true


func update_extraction_arc(active: bool, progress: float, prompt_text: String = "[Segurar E] Extrair Icor") -> void:
	ensure_ui_built()
	_extraction_arc.active = active
	_extraction_arc.progress = progress
	_extraction_arc.queue_redraw()
	_extraction_label.visible = active
	if active:
		_extraction_label.text = "%s (%d%%)" % [prompt_text, int(round(progress * 100.0))]


func update_ptsd_overlay(active: bool, current_number: int) -> void:
	ensure_ui_built()
	_ptsd_overlay_label.visible = active
	if active:
		_ptsd_overlay_label.text = "%d..." % current_number


## Exibe dica breve temporária com fade automático de 4s (substitui barra fixa de debug).
func show_toast(message: String, duration_sec: float = DEFAULT_TOAST_DURATION_SEC) -> void:
	ensure_ui_built()
	if message.is_empty():
		_toast_label.visible = false
		_toast_label.text = ""
		_toast_timer = 0.0
		return
	_toast_label.text = message
	_toast_label.visible = true
	_toast_label.modulate = Color("#E6DEC8")
	_toast_timer = maxf(0.5, duration_sec)


## Compatibilidade aditiva para chamadas antigas (encaminha como toast temporário de 4s).
func set_status_message(message: String) -> void:
	show_toast(message, DEFAULT_TOAST_DURATION_SEC)


## Troca o Viewmodel 2D exibido no canto inferior direito (vm_*.png 256x256 NEAREST).
func set_active_viewmodel_slot(slot: int) -> void:
	ensure_ui_built()
	_viewmodel_slot = slot
	if _viewmodel_textures.has(slot):
		_viewmodel_rect.texture = _viewmodel_textures[slot] as Texture2D


## Aplica sway e headbob do PlayerController ao Viewmodel 2D.
func update_viewmodel_motion(sway: Vector2, bob: Vector2, visible_vm: bool = true) -> void:
	ensure_ui_built()
	_viewmodel_rect.visible = visible_vm
	var offset_x: float = clampf(-sway.x * 110.0 + bob.x * 260.0, -28.0, 28.0)
	var offset_y: float = clampf(-sway.y * 90.0 + bob.y * 220.0 + _viewmodel_recoil * 30.0, -24.0, 42.0)
	_viewmodel_rect.offset_left = _viewmodel_base_pos.x + offset_x
	_viewmodel_rect.offset_top = _viewmodel_base_pos.y + offset_y
	_viewmodel_rect.offset_right = -8.0 + offset_x
	_viewmodel_rect.offset_bottom = -8.0 + offset_y


func trigger_viewmodel_recoil(strength: float = 1.0) -> void:
	_viewmodel_recoil = clampf(strength, 0.2, 1.5)


func set_touch_controls_visible(is_visible: bool) -> void:
	ensure_ui_built()
	_touch_overlay.visible = is_visible


func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	var buttons: Array[Node] = find_children("*", "Button", true, false)
	for node: Node in buttons:
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


## Expõe o estado visual atual para asserções limpas no GUT (sem AP).
func get_displayed_values() -> Dictionary:
	ensure_ui_built()
	return {
		"hp_text": _hp_label.text,
		"stamina_text": _stamina_label.text,
		"sanity_text": _sanity_label.text,
		"sanity_state_text": _sanity_state_label.text,
		"has_ap_bar": false,
		"clock_banner_text": _clock_banner_label.text,
		"clock_paused": _clock_pause_label.visible,
		"filter_badge_visible": _filter_badge_label.visible,
		"filter_badge_text": _filter_badge_label.text,
		"cylinder_text": _cylinder_label.text,
		"reload_bar_visible": _reload_bar.visible,
		"pharmakon_text": _pharmakon_button.text,
		"reticle_frame": _reticle_frame,
		"reticle_has_texture": _reticle_rect.texture != null,
		"reticle_filter": _reticle_rect.texture_filter,
		"prompt_visible": _prompt_button.visible,
		"prompt_text": _prompt_button.text,
		"target_info_text": _target_info_label.text,
		"extraction_active": _extraction_arc.active,
		"ptsd_overlay_visible": _ptsd_overlay_label.visible,
		"ptsd_overlay_text": _ptsd_overlay_label.text,
		"toast_visible": _toast_label.visible,
		"status_text": _toast_label.text,
		"viewmodel_slot": _viewmodel_slot,
		"viewmodel_has_texture": _viewmodel_rect.texture != null,
		"viewmodel_filter": _viewmodel_rect.texture_filter,
		"touch_visible": _touch_overlay.visible,
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


func _set_reticle_frame(frame: int) -> void:
	_reticle_frame = clampi(frame, 0, 4)
	if _reticle_atlas != null:
		_reticle_atlas.region = Rect2(float(_reticle_frame) * 16.0, 0.0, 16.0, 16.0)


func _on_locale_changed(_new_locale: String) -> void:
	if not _last_snapshot.is_empty():
		update_stats_from_dict(_last_snapshot)


func _tr_label(key: String, fallback: String) -> String:
	if _localization == null:
		return fallback
	var val: String = _localization.tr_ui(key)
	return fallback if val.begins_with("[MISSING:") else val


func _create_analog_panel(panel_name: String) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#14171A")
	style.bg_color.a = 0.90
	style.border_color = Color("#CBBFA4")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _create_focus_none_button(btn_name: String, text_label: String) -> Button:
	var btn: Button = Button.new()
	btn.name = btn_name
	btn.text = text_label
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0.0, 28.0)
	return btn


func _create_stat_row(title: String, fill_color: Color) -> Dictionary:
	var container: VBoxContainer = VBoxContainer.new()
	container.name = title + "Row"
	container.add_theme_constant_override("separation", 2)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var label: Label = Label.new()
	label.name = title + "Label"
	label.text = "%s: 0 / 0" % title
	label.modulate = Color("#E6DEC8")
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.name = title + "Bar"
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(240.0, 11.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.14, 0.15, 0.17, 0.95)
	bg_style.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg_style)

	var fill_style: StyleBoxFlat = StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill_style)

	container.add_child(bar)
	return {"container": container, "label": label, "bar": bar}


func _build_touch_overlay() -> Control:
	var overlay: Control = Control.new()
	overlay.name = "TouchControlsOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var left_hint: Label = Label.new()
	left_hint.name = "TouchMoveHint"
	left_hint.text = "[Toque Esq: Mover]"
	left_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_hint.offset_left = 18.0
	left_hint.offset_top = -205.0
	left_hint.offset_right = 210.0
	left_hint.offset_bottom = -180.0
	left_hint.modulate = Color(1.0, 1.0, 1.0, 0.65)
	left_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(left_hint)

	var right_hint: Label = Label.new()
	right_hint.name = "TouchLookHint"
	right_hint.text = "[Arrastar Dir: Câmera]"
	right_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_hint.offset_left = -220.0
	right_hint.offset_top = -290.0
	right_hint.offset_right = -18.0
	right_hint.offset_bottom = -266.0
	right_hint.modulate = Color(1.0, 1.0, 1.0, 0.65)
	right_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(right_hint)

	return overlay
