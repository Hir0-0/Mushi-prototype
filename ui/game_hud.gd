class_name GameHUD
extends CanvasLayer

## HUD responsivo do Ciclo 1 construído 100% via código.
##
## Exibe os 4 recursos centrais do GDD: HP, Stamina, Sanidade e AP, além de mira central
## discreta, barra de status/dicas de controles e indicador opcional de zona touch (mobile).
## Princípio REA: o HUD apenas reflete o estado recebido de PlayerStats (não muta domínio).

var _ui_built: bool = false
var _bound_stats: PlayerStats = null
var _localization: LocalizationManager = null
var _last_snapshot: Dictionary = {}

var _hp_bar: ProgressBar = null
var _hp_label: Label = null
var _stamina_bar: ProgressBar = null
var _stamina_label: Label = null
var _sanity_bar: ProgressBar = null
var _sanity_label: Label = null
var _sanity_state_label: Label = null
var _ap_bar: ProgressBar = null
var _ap_label: Label = null
var _status_label: Label = null
var _touch_overlay: Control = null


func _ready() -> void:
	name = "GameHUD"
	layer = 10
	ensure_ui_built()
	if _bound_stats != null:
		update_stats_from_dict(_bound_stats.to_dict())


## Constrói toda a árvore de nós de UI manualmente (idempotente).
func ensure_ui_built() -> void:
	if _ui_built:
		return

	# Raiz que ocupa toda a tela sem bloquear cliques/toques no mundo 3D.
	var root: Control = Control.new()
	root.name = "HUDRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Painel superior esquerdo com barras de HP, Stamina, Sanidade e AP.
	var margin: MarginContainer = MarginContainer.new()
	margin.name = "TopLeftMargin"
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	root.add_child(margin)

	var panel: PanelContainer = PanelContainer.new()
	panel.name = "StatsPanel"
	panel.custom_minimum_size = Vector2(280.0, 0.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.08, 0.09, 0.11, 0.78)
	panel_style.border_color = Color(0.32, 0.42, 0.38, 0.9)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(6)
	panel_style.content_margin_left = 12.0
	panel_style.content_margin_right = 12.0
	panel_style.content_margin_top = 10.0
	panel_style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", panel_style)
	margin.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "StatsVBox"
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vbox)

	var hp_row: Dictionary = _create_stat_row("HP", Color(0.80, 0.24, 0.24))
	_hp_label = hp_row["label"] as Label
	_hp_bar = hp_row["bar"] as ProgressBar
	vbox.add_child(hp_row["container"] as Control)

	var stamina_row: Dictionary = _create_stat_row("Stamina", Color(0.26, 0.72, 0.42))
	_stamina_label = stamina_row["label"] as Label
	_stamina_bar = stamina_row["bar"] as ProgressBar
	vbox.add_child(stamina_row["container"] as Control)

	var sanity_row: Dictionary = _create_stat_row("Sanidade", Color(0.45, 0.42, 0.85))
	_sanity_label = sanity_row["label"] as Label
	_sanity_bar = sanity_row["bar"] as ProgressBar
	vbox.add_child(sanity_row["container"] as Control)

	_sanity_state_label = Label.new()
	_sanity_state_label.name = "SanityStateLabel"
	_sanity_state_label.text = "Estado: Lúcido"
	_sanity_state_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_sanity_state_label)

	var ap_row: Dictionary = _create_stat_row("AP", Color(0.88, 0.70, 0.22))
	_ap_label = ap_row["label"] as Label
	_ap_bar = ap_row["bar"] as ProgressBar
	vbox.add_child(ap_row["container"] as Control)

	# Mira central minimalista (quadrado 6x6 centralizado na tela).
	var crosshair: ColorRect = ColorRect.new()
	crosshair.name = "Crosshair"
	crosshair.color = Color(0.95, 0.95, 0.95, 0.75)
	crosshair.custom_minimum_size = Vector2(6.0, 6.0)
	crosshair.size = Vector2(6.0, 6.0)
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -3.0
	crosshair.offset_top = -3.0
	crosshair.offset_right = 3.0
	crosshair.offset_bottom = 3.0
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair)

	# Barra de status inferior esquerda (sala atual, controles e feedback de save).
	_status_label = Label.new()
	_status_label.name = "StatusLabel"
	_status_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_status_label.offset_left = 16.0
	_status_label.offset_top = -40.0
	_status_label.offset_right = 760.0
	_status_label.offset_bottom = -12.0
	_status_label.text = "WASD: Mover | Mouse: Olhar | Tab: Trocar Sala | F5/F6: Save/Load | ESC: Cursor"
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_status_label)

	# Indicador discreto para modo touch (oculto em desktop até ser ativado).
	_touch_overlay = _build_touch_overlay()
	_touch_overlay.visible = false
	root.add_child(_touch_overlay)

	_ui_built = true

	# Inicializa com os valores padrão estáticos do Ciclo 1.
	update_stats_from_dict(PlayerStats.new().to_dict())


## Vincula o HUD a uma instância de PlayerStats para receber atualizações reativas.
func bind_stats(stats: PlayerStats) -> void:
	ensure_ui_built()
	if _bound_stats != null and _bound_stats.stats_changed.is_connected(update_stats_from_dict):
		_bound_stats.stats_changed.disconnect(update_stats_from_dict)

	_bound_stats = stats
	if _bound_stats != null:
		_bound_stats.stats_changed.connect(update_stats_from_dict)
		update_stats_from_dict(_bound_stats.to_dict())


## Injeta opcionalmente o LocalizationManager para atualizar rótulos em tempo real (Ciclo 5).
func set_localization(loc: LocalizationManager) -> void:
	ensure_ui_built()
	if _localization != null and _localization.locale_changed.is_connected(_on_locale_changed):
		_localization.locale_changed.disconnect(_on_locale_changed)
	_localization = loc
	if _localization != null:
		_localization.locale_changed.connect(_on_locale_changed)
	if not _last_snapshot.is_empty():
		update_stats_from_dict(_last_snapshot)


func _on_locale_changed(_new_locale: String) -> void:
	if not _last_snapshot.is_empty():
		update_stats_from_dict(_last_snapshot)


func _tr_label(key: String, fallback: String) -> String:
	if _localization == null:
		return fallback
	var val: String = _localization.tr_ui(key)
	return fallback if val.begins_with("[MISSING:") else val


## Atualiza todas as barras e textos a partir de um dicionário de atributos.
func update_stats_from_dict(snapshot: Dictionary) -> void:
	ensure_ui_built()
	_last_snapshot = snapshot.duplicate(true)

	var hp_lbl: String = _tr_label("UI_HUD_HP", "HP")
	var stm_lbl: String = _tr_label("UI_HUD_STAMINA", "Stamina")
	var san_lbl: String = _tr_label("UI_HUD_SANITY", "Sanidade")
	var ap_lbl: String = _tr_label("UI_HUD_AP", "AP")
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
			var col_lbl: String = _tr_label("UI_SANITY_COLLAPSE", SanityRules.get_state_label(san_state))
			_sanity_state_label.text = "%s: %s (-1 %s)" % [state_prefix, col_lbl, ap_lbl]
			_sanity_state_label.modulate = Color(0.96, 0.44, 0.38)
		SanityRules.SanityState.CONTAMINATED:
			var cont_lbl: String = _tr_label("UI_SANITY_CONTAMINATED", SanityRules.get_state_label(san_state))
			_sanity_state_label.text = "%s: %s" % [state_prefix, cont_lbl]
			_sanity_state_label.modulate = Color(0.95, 0.78, 0.40)
		_:
			var luc_lbl: String = _tr_label("UI_SANITY_LUCID", SanityRules.get_state_label(san_state))
			_sanity_state_label.text = "%s: %s" % [state_prefix, luc_lbl]
			_sanity_state_label.modulate = Color(0.68, 0.88, 0.76)

	var ap: int = int(snapshot.get("ap", PlayerStats.DEFAULT_MAX_AP))
	var max_ap: int = maxi(1, int(snapshot.get("max_ap", PlayerStats.DEFAULT_MAX_AP)))
	_ap_bar.max_value = float(max_ap)
	_ap_bar.value = float(ap)
	_ap_label.text = "%s: %d / %d" % [ap_lbl, ap, max_ap]


## Define uma mensagem curta na barra inferior do HUD.
func set_status_message(message: String) -> void:
	ensure_ui_built()
	_status_label.text = message


## Alterna a visibilidade das dicas visuais de controle por toque (mobile).
func set_touch_controls_visible(is_visible: bool) -> void:
	ensure_ui_built()
	_touch_overlay.visible = is_visible


## Expõe o estado visual atual para inspeção limpa e desacoplada nos testes do GUT.
func get_displayed_values() -> Dictionary:
	ensure_ui_built()
	return {
		"hp_text": _hp_label.text,
		"stamina_text": _stamina_label.text,
		"sanity_text": _sanity_label.text,
		"sanity_state_text": _sanity_state_label.text,
		"ap_text": _ap_label.text,
		"hp_value": int(_hp_bar.value),
		"stamina_value": int(_stamina_bar.value),
		"sanity_value": int(_sanity_bar.value),
		"ap_value": int(_ap_bar.value),
		"status_text": _status_label.text,
		"touch_visible": _touch_overlay.visible,
	}


func _create_stat_row(stat_name: String, fill_color: Color) -> Dictionary:
	var row: VBoxContainer = VBoxContainer.new()
	row.name = stat_name + "Row"
	row.add_theme_constant_override("separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var label: Label = Label.new()
	label.name = stat_name + "Label"
	label.text = stat_name
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)

	var bar: ProgressBar = ProgressBar.new()
	bar.name = stat_name + "Bar"
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(240.0, 12.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg_style: StyleBoxFlat = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.16, 0.17, 0.20, 0.9)
	bg_style.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg_style)

	var fill_style: StyleBoxFlat = StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill_style)

	row.add_child(bar)

	return {
		"container": row,
		"label": label,
		"bar": bar,
	}


func _build_touch_overlay() -> Control:
	var overlay: Control = Control.new()
	overlay.name = "TouchOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var move_hint: Label = Label.new()
	move_hint.name = "TouchMoveHint"
	move_hint.text = "[Arraste aqui: Mover]"
	move_hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	move_hint.offset_left = 24.0
	move_hint.offset_top = -96.0
	move_hint.offset_right = 240.0
	move_hint.offset_bottom = -64.0
	move_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(move_hint)

	var look_hint: Label = Label.new()
	look_hint.name = "TouchLookHint"
	look_hint.text = "[Arraste aqui: Olhar]"
	look_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	look_hint.offset_left = -220.0
	look_hint.offset_top = -96.0
	look_hint.offset_right = -24.0
	look_hint.offset_bottom = -64.0
	look_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(look_hint)

	return overlay
