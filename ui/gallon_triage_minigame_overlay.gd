class_name GallonTriageMinigameOverlay
extends CanvasLayer

## Overlay tátil do Minigame 2 — Triagem de Galões de Água no The Rusty Lantern (Canon v4 Patch 3).
##
## Princípios REA + UI_UX_SPEC.md:
## - 100% construído via código com Control.FOCUS_NONE em todos os botões.

signal minigame_completed(succeeded: bool)
signal closed()

var _minigame: GallonTriageMinigame = null
var _is_open: bool = false
var _result_emitted: bool = false

var _backdrop: ColorRect = null
var _panel: PanelContainer = null
var _progress_label: Label = null
var _gallon_label: Label = null
var _note_label: Label = null
var _feedback_label: Label = null
var _lantern_btn: Button = null
var _approve_btn: Button = null
var _discard_btn: Button = null
var _retry_btn: Button = null
var _close_btn: Button = null


func _ready() -> void:
	layer = 20
	_build_ui()
	visible = false


func open_minigame(game: GallonTriageMinigame) -> void:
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
	return [_lantern_btn, _approve_btn, _discard_btn, _retry_btn, _close_btn]


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.name = "GallonBackdrop"
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.05, 0.04, 0.04, 0.78)
	add_child(_backdrop)

	_panel = PanelContainer.new()
	_panel.name = "GallonPanel"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -280.0
	_panel.offset_right = 280.0
	_panel.offset_top = -195.0
	_panel.offset_bottom = 195.0
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#18191B")
	style.border_color = Color("#6C8A7A")
	style.set_border_width_all(2)
	style.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	var title: Label = Label.new()
	title.text = "TRIAGEM DE GALÕES DE ÁGUA — CLARA KOWALSKI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#C9DFC7"))
	vbox.add_child(title)

	_progress_label = Label.new()
	_progress_label.text = "Galão 1/5 | Acertos: 0 (mínimo 4)"
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_progress_label)

	_gallon_label = Label.new()
	_gallon_label.text = ""
	_gallon_label.add_theme_color_override("font_color", Color("#E6C79C"))
	vbox.add_child(_gallon_label)

	_note_label = Label.new()
	_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note_label.custom_minimum_size = Vector2(0.0, 48.0)
	vbox.add_child(_note_label)

	_lantern_btn = _make_button("Inspecionar com Lanterna")
	_lantern_btn.pressed.connect(_on_lantern_pressed)
	vbox.add_child(_lantern_btn)

	var decision_row: HBoxContainer = HBoxContainer.new()
	decision_row.add_theme_constant_override("separation", 12)
	decision_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(decision_row)

	_approve_btn = _make_button("Aprovar (Água Limpa)")
	_approve_btn.pressed.connect(_on_decide_pressed.bind(true))
	decision_row.add_child(_approve_btn)

	_discard_btn = _make_button("Descartar (Contaminado)")
	_discard_btn.pressed.connect(_on_decide_pressed.bind(false))
	decision_row.add_child(_discard_btn)

	_feedback_label = Label.new()
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_label.custom_minimum_size = Vector2(0.0, 42.0)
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
	btn.custom_minimum_size = Vector2(180.0, 34.0)
	return btn


func _on_lantern_pressed() -> void:
	if _minigame == null:
		return
	_minigame.inspect_current_with_lantern()
	_refresh_ui()


func _on_decide_pressed(approve_clean: bool) -> void:
	if _minigame == null:
		return
	_minigame.decide_current(approve_clean)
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
	var idx: int = int(snap["current_index"])
	var total: int = int(snap["total_count"])
	var correct: int = int(snap["correct_count"])
	var active: bool = _minigame.is_active()
	var cur: Dictionary = snap["current_gallon"] as Dictionary

	_progress_label.text = "Galão %d/%d | Acertos: %d (mínimo %d)" % [
		mini(idx + 1, total),
		total,
		correct,
		int(snap["pass_threshold"]),
	]
	if not cur.is_empty():
		_gallon_label.text = str(cur["label"])
		if bool(snap["lantern_inspected"]):
			_note_label.text = str(cur["lantern_note"])
		else:
			_note_label.text = str(cur["surface_note"])
	else:
		_gallon_label.text = "Triagem finalizada"
		_note_label.text = ""

	_feedback_label.text = str(snap["feedback"])
	_lantern_btn.disabled = (not active) or bool(snap["lantern_inspected"])
	_approve_btn.disabled = not active
	_discard_btn.disabled = not active
	_retry_btn.visible = _minigame.is_failed()
	_close_btn.text = "Concluir" if _minigame.is_succeeded() else "Fechar [ESC]"
