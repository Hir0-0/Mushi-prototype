class_name DemoEndingOverlay
extends CanvasLayer

## Banner leve de encerramento da Demo MVP (Fim do Ato 1 na Barreira de Miasma — Issue #9).
##
## Todos os botões usam focus_mode = Control.FOCUS_NONE.

signal continue_exploring_requested

var _panel: PanelContainer = null
var _summary_label: Label = null
var _ui_built: bool = false


func _ready() -> void:
	name = "DemoEndingOverlay"
	layer = 35
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	_panel = PanelContainer.new()
	_panel.name = "DemoEndingPanel"
	_panel.visible = false
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -280.0
	_panel.offset_right = 280.0
	_panel.offset_top = -150.0
	_panel.offset_bottom = 150.0
	add_child(_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title: Label = Label.new()
	title.name = "DemoEndingTitle"
	title.text = "MUSHI — FIM DO ATO 1 (DEMO MVP)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate = Color(0.92, 0.80, 0.56)
	vbox.add_child(title)

	_summary_label = Label.new()
	_summary_label.name = "DemoEndingSummary"
	_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_summary_label)

	var btn: Button = Button.new()
	btn.name = "ContinueExploringButton"
	btn.text = "Continuar Explorando Ashpine"
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func() -> void: continue_exploring_requested.emit())
	vbox.add_child(btn)

	_ui_built = true


func show_ending(summary_text: String) -> void:
	ensure_ui_built()
	_summary_label.text = summary_text
	_panel.visible = true


func close_modal() -> void:
	ensure_ui_built()
	_panel.visible = false


func is_modal_open() -> bool:
	return _ui_built and _panel != null and _panel.visible
