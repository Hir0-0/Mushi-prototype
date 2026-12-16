class_name CharcoalFilterMinigameOverlay
extends CanvasLayer

## Overlay tátil do Minigame 1 — Vedação do Filtro de Carvão (Pinecrest Motel, Canon v4 Patch 3).
##
## Princípios REA + UI_UX_SPEC.md:
## - 100% construído via código com Control.FOCUS_NONE em todos os botões.
## - Avança CharcoalFilterMinigame.step(delta) apenas enquanto aberto e ativo.

signal minigame_completed(succeeded: bool)
signal closed()

var _minigame: CharcoalFilterMinigame = null
var _is_open: bool = false
var _result_emitted: bool = false

var _backdrop: ColorRect = null
var _panel: PanelContainer = null
var _status_label: Label = null
var _dust_label: Label = null
var _dust_bar: ProgressBar = null
var _feedback_label: Label = null
var _wire_btn: Button = null
var _charcoal_btn: Button = null
var _cloth_btn: Button = null
var _clamp_btn: Button = null
var _retry_btn: Button = null
var _close_btn: Button = null


func _ready() -> void:
	layer = 20
	_build_ui()
	visible = false


func _process(delta: float) -> void:
	if not _is_open or _minigame == null:
		return
	if _minigame.is_active():
		_minigame.step(delta)
		_refresh_ui()


func open_minigame(game: CharcoalFilterMinigame) -> void:
	if game == null:
		return
	if _minigame != null and _minigame.completed.is_connected(_on_domain_completed):
		_minigame.completed.disconnect(_on_domain_completed)
	_minigame = game
	_result_emitted = false
	_minigame.completed.connect(_on_domain_completed)
	if not _minigame.is_active():
		_minigame.start()
	_is_open = true
	visible = true
	_refresh_ui()


func close_minigame() -> void:
	if not _is_open and not visible:
		return
	_is_open = false
	visible = false
	if _minigame != null and _minigame.completed.is_connected(_on_domain_completed):
		_minigame.completed.disconnect(_on_domain_completed)
	closed.emit()


func is_open() -> bool:
	return _is_open


func get_interactive_buttons() -> Array[Button]:
	return [_wire_btn, _charcoal_btn, _cloth_btn, _clamp_btn, _retry_btn, _close_btn]


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.name = "CharcoalBackdrop"
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.05, 0.04, 0.04, 0.78)
	add_child(_backdrop)

	_panel = PanelContainer.new()
	_panel.name = "CharcoalPanel"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -270.0
	_panel.offset_right = 270.0
	_panel.offset_top = -185.0
	_panel.offset_bottom = 185.0
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#1A1715")
	style.border_color = Color("#8C6D46")
	style.set_border_width_all(2)
	style.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	var title: Label = Label.new()
	title.text = "VEDAÇÃO DO FILTRO DE CARVÃO — PINECREST MOTEL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#E6C79C"))
	vbox.add_child(title)

	_status_label = Label.new()
	_status_label.text = "Camadas: 0/3 | Grampos: 0/2"
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_status_label)

	_dust_label = Label.new()
	_dust_label.text = "Poeira no duto: 0%"
	vbox.add_child(_dust_label)

	_dust_bar = ProgressBar.new()
	_dust_bar.min_value = 0.0
	_dust_bar.max_value = CharcoalFilterMinigame.MAX_DUST_LEVEL
	_dust_bar.value = 0.0
	_dust_bar.custom_minimum_size = Vector2(0.0, 18.0)
	vbox.add_child(_dust_bar)

	var layers_row: HBoxContainer = HBoxContainer.new()
	layers_row.add_theme_constant_override("separation", 8)
	layers_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(layers_row)

	_wire_btn = _make_button("1. Malha Metálica")
	_wire_btn.pressed.connect(_on_layer_pressed.bind("wire_mesh"))
	layers_row.add_child(_wire_btn)

	_charcoal_btn = _make_button("2. Carvão Mineral")
	_charcoal_btn.pressed.connect(_on_layer_pressed.bind("mine_charcoal"))
	layers_row.add_child(_charcoal_btn)

	_cloth_btn = _make_button("3. Tecido Grosso")
	_cloth_btn.pressed.connect(_on_layer_pressed.bind("thick_cloth"))
	layers_row.add_child(_cloth_btn)

	_clamp_btn = _make_button("Apertar Grampo de Vedação (0/2)")
	_clamp_btn.pressed.connect(_on_clamp_pressed)
	vbox.add_child(_clamp_btn)

	_feedback_label = Label.new()
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_label.custom_minimum_size = Vector2(0.0, 48.0)
	_feedback_label.add_theme_color_override("font_color", Color("#D4C5A9"))
	vbox.add_child(_feedback_label)

	var footer: HBoxContainer = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 10)
	vbox.add_child(footer)

	_retry_btn = _make_button("Tentar Novamente")
	_retry_btn.pressed.connect(_on_retry_pressed)
	footer.add_child(_retry_btn)

	_close_btn = _make_button("Fechar [ESC]")
	_close_btn.pressed.connect(close_minigame)
	footer.add_child(_close_btn)


func _make_button(label_text: String) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(130.0, 34.0)
	return btn


func _on_layer_pressed(layer_id: String) -> void:
	if _minigame == null:
		return
	_minigame.place_layer(layer_id)
	_refresh_ui()


func _on_clamp_pressed() -> void:
	if _minigame == null:
		return
	_minigame.tighten_clamp()
	_refresh_ui()


func _on_retry_pressed() -> void:
	if _minigame == null:
		return
	_result_emitted = false
	_minigame.reset()
	_refresh_ui()


func _on_domain_completed(succeeded: bool) -> void:
	_refresh_ui()
	if succeeded and not _result_emitted:
		_result_emitted = true
		minigame_completed.emit(true)


func _refresh_ui() -> void:
	if _minigame == null:
		return
	var snap: Dictionary = _minigame.get_snapshot()
	var layers_count: int = int(snap["layers_count"])
	var clamps: int = int(snap["clamps_tightened"])
	var dust: float = float(snap["dust_level"])
	var placed: Array = snap["placed_layers"] as Array
	var active: bool = _minigame.is_active()

	_status_label.text = "Camadas: %d/3 | Grampos: %d/2" % [layers_count, clamps]
	_dust_label.text = "Poeira no duto: %d%%" % int(round(dust))
	_dust_bar.value = dust
	_feedback_label.text = str(snap["feedback"])

	_wire_btn.disabled = (not active) or placed.has("wire_mesh")
	_charcoal_btn.disabled = (not active) or placed.has("mine_charcoal")
	_cloth_btn.disabled = (not active) or placed.has("thick_cloth")
	_clamp_btn.disabled = (not active) or (layers_count < CharcoalFilterMinigame.REQUIRED_ORDER.size())
	_clamp_btn.text = "Apertar Grampo de Vedação (%d/2)" % clamps
	_retry_btn.visible = _minigame.is_failed()
	_close_btn.text = "Concluir" if _minigame.is_succeeded() else "Fechar [ESC]"
