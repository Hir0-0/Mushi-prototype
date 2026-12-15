class_name PadlockPuzzleOverlay
extends CanvasLayer

## Modal leve do cadeado analógico de 3 discos numéricos (74-09-13) da Cooperativa (Canon v4 — Patch 1).
##
## Todos os botões usam focus_mode = Control.FOCUS_NONE para nunca interceptar Espaço/Enter.
## Exibe sussurro contaminado de Actéon ("76") em Sanidade < 50% sem alterar a solução real 74-09-13.

signal unlock_requested(dial_1: String, dial_2: String, dial_3: String)
signal close_requested

var _panel: PanelContainer = null
var _dial_buttons: Array[Button] = []
var _hint_label: Label = null
var _feedback_label: Label = null
var _ui_built: bool = false
var _puzzle_ref: CoopPadlockPuzzle = null


func _ready() -> void:
	name = "PadlockPuzzleOverlay"
	layer = 30
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	_panel = PanelContainer.new()
	_panel.name = "PadlockPanel"
	_panel.visible = false
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -240.0
	_panel.offset_right = 240.0
	_panel.offset_top = -165.0
	_panel.offset_bottom = 165.0
	add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.name = "PadlockTitle"
	title.text = "CADEADO DO ARQUIVO — COOPERATIVA (ANO · LOTE · TOTAL)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	_hint_label = Label.new()
	_hint_label.name = "PadlockHintLabel"
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_hint_label)

	var dials_row: HBoxContainer = HBoxContainer.new()
	dials_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dials_row.add_theme_constant_override("separation", 14)
	vbox.add_child(dials_row)

	_dial_buttons.clear()
	for idx: int in range(3):
		var col: VBoxContainer = VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 4)
		dials_row.add_child(col)

		var dial_lbl: Label = Label.new()
		dial_lbl.name = "DialCaption_%d" % idx
		dial_lbl.text = CoopPadlockPuzzle.DIAL_LABELS[idx]
		dial_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(dial_lbl)

		var btn: Button = Button.new()
		btn.name = "DialButton_%d" % idx
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(96.0, 48.0)
		var dial_idx: int = idx
		btn.pressed.connect(func() -> void: _on_dial_clicked(dial_idx))
		col.add_child(btn)
		_dial_buttons.append(btn)

	_feedback_label = Label.new()
	_feedback_label.name = "PadlockFeedbackLabel"
	_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_feedback_label)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	vbox.add_child(actions)

	var confirm_btn: Button = Button.new()
	confirm_btn.name = "PadlockConfirmButton"
	confirm_btn.text = "Tentar Abrir"
	confirm_btn.focus_mode = Control.FOCUS_NONE
	confirm_btn.pressed.connect(_on_confirm_pressed)
	actions.add_child(confirm_btn)

	var close_btn: Button = Button.new()
	close_btn.name = "PadlockCloseButton"
	close_btn.text = "Fechar"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(func() -> void: close_requested.emit())
	actions.add_child(close_btn)

	_ui_built = true


func open_puzzle(puzzle: CoopPadlockPuzzle, sanity: int, max_sanity: int = 100) -> void:
	ensure_ui_built()
	_puzzle_ref = puzzle
	_feedback_label.text = ""
	var hint_info: Dictionary = puzzle.get_hint_for_sanity(sanity, max_sanity)
	_hint_label.text = str(hint_info.get("text", ""))
	_hint_label.modulate = Color(0.95, 0.56, 0.44) if bool(hint_info.get("unreliable", false)) else Color(0.84, 0.86, 0.82)
	_refresh_dial_labels()
	_panel.visible = true


func close_modal() -> void:
	ensure_ui_built()
	_panel.visible = false
	_feedback_label.text = ""


func is_modal_open() -> bool:
	return _ui_built and _panel != null and _panel.visible


func set_feedback(text: String) -> void:
	ensure_ui_built()
	_feedback_label.text = text


func _on_dial_clicked(dial_idx: int) -> void:
	if _puzzle_ref == null:
		return
	_puzzle_ref.cycle_dial(dial_idx, 1)
	_refresh_dial_labels()


func _on_confirm_pressed() -> void:
	if _puzzle_ref == null:
		return
	var dials: Array[String] = _puzzle_ref.get_dials()
	unlock_requested.emit(dials[0], dials[1], dials[2])


func _refresh_dial_labels() -> void:
	if _puzzle_ref == null:
		return
	var dials: Array[String] = _puzzle_ref.get_dials()
	for idx: int in range(mini(3, _dial_buttons.size())):
		_dial_buttons[idx].text = "[ %s ]" % dials[idx]
