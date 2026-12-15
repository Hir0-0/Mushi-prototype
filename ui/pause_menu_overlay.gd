class_name PauseMenuOverlay
extends CanvasLayer

## Menu de Pausa & Guia de Controles ([ESC]) — UI_UX_SPEC v2.0 (Issue #10).
##
## Substitui a antiga barra fixa de atalhos de debug na tela:
## - Pausa estritamente o combate tempo real (Ressalva 1) e libera o cursor.
## - Lista controles analógicos Sulfur + Caderno Unificado, Quick Save/Load, acessibilidade (headbob)
##   e botão de combate sandbox visível apenas em test_room / secondary_room (Confirmação 1).
## - 100% dos botões usam Control.FOCUS_NONE.

signal resume_requested
signal quick_save_requested
signal quick_load_requested
signal headbob_toggled(enabled: bool)
signal sandbox_combat_toggle_requested

var _ui_built: bool = false
var _backdrop: ColorRect = null
var _panel: PanelContainer = null
var _controls_label: Label = null
var _headbob_button: Button = null
var _sandbox_combat_button: Button = null
var _feedback_label: Label = null
var _headbob_state: bool = true


func _ready() -> void:
	name = "PauseMenuOverlay"
	layer = 22
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	_backdrop = ColorRect.new()
	_backdrop.name = "PauseBackdrop"
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.08, 0.09, 0.10, 0.80)
	_backdrop.visible = false
	add_child(_backdrop)

	_panel = PanelContainer.new()
	_panel.name = "PauseMenuPanel"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -280.0
	_panel.offset_top = -245.0
	_panel.offset_right = 280.0
	_panel.offset_bottom = 245.0
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#14171A")
	style.bg_color.a = 0.96
	style.border_color = Color("#CBBFA4")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 22.0
	style.content_margin_right = 22.0
	style.content_margin_top = 18.0
	style.content_margin_bottom = 18.0
	_panel.add_theme_stylebox_override("panel", style)
	_backdrop.add_child(_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "PauseVBox"
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	var title: Label = Label.new()
	title.name = "PauseTitleLabel"
	title.text = "PAUSA — CONTROLES & REGISTRO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate = Color("#E09F3E")
	vbox.add_child(title)

	_controls_label = Label.new()
	_controls_label.name = "ControlsGuideLabel"
	_controls_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_controls_label.modulate = Color("#E6DEC8")
	_controls_label.text = (
		"WASD / Mouse: Mover e Mirar | [E] Interagir / Segurar Extrair\n"
		+ "[1] .38  [2] Lanterna [F]  [3] Barra  [4] Kit  |  Clique Esq: Atacar\n"
		+ "[R] Recarregar .38 | [Q] Phármakon | [Shift/Espaço] Esquivar\n"
		+ "[C] Segurar Contagem PTSD 15→0 (acalma sem apagar deduções)\n"
		+ "[Tab] Caderno ([J] Dedução  [I] Pasta  [M] Mapa/Idioma  [K] 12 Vozes)\n"
		+ "[F5] Salvar Rápido | [F6/F9] Carregar Rápido | [ESC] Pausar"
	)
	vbox.add_child(_controls_label)

	var resume_btn: Button = _create_button("ResumeButton", "[ESC] Retomar Investigação")
	resume_btn.pressed.connect(func() -> void: resume_requested.emit())
	vbox.add_child(resume_btn)

	var save_row: HBoxContainer = HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 8)
	vbox.add_child(save_row)

	var save_btn: Button = _create_button("PauseQuickSaveButton", "[F5] Salvar Slot 1")
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.pressed.connect(func() -> void: quick_save_requested.emit())
	save_row.add_child(save_btn)

	var load_btn: Button = _create_button("PauseQuickLoadButton", "[F6] Carregar Slot 1")
	load_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	load_btn.pressed.connect(func() -> void: quick_load_requested.emit())
	save_row.add_child(load_btn)

	_headbob_button = _create_button("HeadbobToggleButton", "Acessibilidade — Headbob: Ligado")
	_headbob_button.pressed.connect(_on_headbob_pressed)
	vbox.add_child(_headbob_button)

	_sandbox_combat_button = _create_button("SandboxCombatButton", "[F8] Alternar Combate Sandbox")
	_sandbox_combat_button.visible = false
	_sandbox_combat_button.pressed.connect(func() -> void: sandbox_combat_toggle_requested.emit())
	vbox.add_child(_sandbox_combat_button)

	_feedback_label = Label.new()
	_feedback_label.name = "PauseFeedbackLabel"
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_label.modulate = Color("#9ED9B6")
	_feedback_label.text = ""
	vbox.add_child(_feedback_label)

	_ui_built = true


func set_pause_visible(is_visible: bool, is_sandbox_room: bool = false, headbob_enabled: bool = true) -> void:
	ensure_ui_built()
	_backdrop.visible = is_visible
	_sandbox_combat_button.visible = is_sandbox_room
	_headbob_state = headbob_enabled
	_headbob_button.text = "Acessibilidade — Headbob: %s" % ("Ligado" if _headbob_state else "Desligado")
	if not is_visible:
		_feedback_label.text = ""


func is_pause_open() -> bool:
	ensure_ui_built()
	return _backdrop.visible


func set_feedback(message: String) -> void:
	ensure_ui_built()
	_feedback_label.text = message


func get_displayed_state() -> Dictionary:
	ensure_ui_built()
	return {
		"visible": _backdrop.visible,
		"sandbox_button_visible": _sandbox_combat_button.visible,
		"controls_text": _controls_label.text,
		"feedback_text": _feedback_label.text,
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	var buttons: Array[Node] = find_children("*", "Button", true, false)
	for node: Node in buttons:
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


func _on_headbob_pressed() -> void:
	_headbob_state = not _headbob_state
	_headbob_button.text = "Acessibilidade — Headbob: %s" % ("Ligado" if _headbob_state else "Desligado")
	headbob_toggled.emit(_headbob_state)


func _create_button(btn_name: String, label_text: String) -> Button:
	var btn: Button = Button.new()
	btn.name = btn_name
	btn.text = label_text
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0.0, 34.0)
	return btn
