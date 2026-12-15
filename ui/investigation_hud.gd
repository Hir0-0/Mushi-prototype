class_name InvestigationHUD
extends CanvasLayer

## Camada de Diálogo Noir em 1ª Pessoa — UI_UX_SPEC.md v2.0 §4 (Issue #10).
##
## Evoluído da camada do Ciclo 3:
## - Remove botão fixo de debug [J] do topo-direito (substituído por DetectiveNotebookUI).
## - Terço inferior Noir (#14171A 90%): Retrato 128x128 em moldura polaroid à esquerda
##   (por_john_mercer, por_martha, por_clara, por_sheriff_graves — TEXTURE_FILTER_NEAREST)
##   + nome em âmbar #E09F3E + falas curtas + opções numeradas ([TESTE ATIVO], Item, [PTSD] vs [UÍSQUE]).
## - Coluna lateral de Vozes (passivas Disco Elysium) com borda tarashikomi #2B4F38 e selo
##   [ACTÉON] em Sanidade < 50%.
## - 100% dos botões usam Control.FOCUS_NONE.

signal journal_toggle_requested
signal interact_button_pressed
signal dialogue_choice_selected(option_index: int)
signal dialogue_close_requested
signal deduction_combine_requested(clue_a_id: String, clue_b_id: String)
signal deduction_combine_many_requested(clue_ids: Array[String])

const PORTRAIT_PATHS: Dictionary = {
	"john": "res://assets/final/ui/por_john_mercer.png",
	"mercer": "res://assets/final/ui/por_john_mercer.png",
	"martha": "res://assets/final/ui/por_martha.png",
	"clara": "res://assets/final/ui/por_clara.png",
	"graves": "res://assets/final/ui/por_sheriff_graves.png",
	"xerife": "res://assets/final/ui/por_sheriff_graves.png",
	"sheriff": "res://assets/final/ui/por_sheriff_graves.png",
}

var _ui_built: bool = false
var _dialogue_container: Control = null
var _dialogue_panel: PanelContainer = null
var _portrait_frame: PanelContainer = null
var _portrait_rect: TextureRect = null
var _speaker_label: Label = null
var _dialogue_text_label: Label = null
var _check_summary_label: Label = null
var _choices_vbox: VBoxContainer = null
var _choice_buttons: Array[Button] = []

# Coluna lateral de Vozes Passivas (Disco Elysium)
var _passive_panel: PanelContainer = null
var _interjections_vbox: VBoxContainer = null
var _last_interjection_texts: Array[String] = []
var _last_portrait_path: String = ""

# Prompt legado opcional mantido oculto quando GameHUD v2.0 assume o retículo central
var _prompt_text_mirror: String = ""
var _prompt_visible_mirror: bool = false


func _ready() -> void:
	name = "InvestigationHUD"
	layer = 14
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	var outer_root: Control = Control.new()
	outer_root.name = "InvestigationOuterRoot"
	outer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_root)

	_dialogue_container = Control.new()
	_dialogue_container.name = "NoirDialogueContainer"
	_dialogue_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialogue_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_container.visible = false
	outer_root.add_child(_dialogue_container)

	# 1) Terço Inferior Noir (#14171A 90%): Moldura Polaroid 128x128 + Fala + Opções Numeradas
	_dialogue_panel = _create_noir_panel("DialoguePanel", Color("#CBBFA4"))
	_dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dialogue_panel.offset_left = 48.0
	_dialogue_panel.offset_top = -270.0
	_dialogue_panel.offset_right = -340.0
	_dialogue_panel.offset_bottom = -20.0
	_dialogue_container.add_child(_dialogue_panel)

	var dlg_hbox: HBoxContainer = HBoxContainer.new()
	dlg_hbox.name = "DialogueMainHBox"
	dlg_hbox.add_theme_constant_override("separation", 14)
	_dialogue_panel.add_child(dlg_hbox)

	# Moldura polaroid para retrato 128x128 NEAREST
	_portrait_frame = PanelContainer.new()
	_portrait_frame.name = "PolaroidPortraitFrame"
	_portrait_frame.custom_minimum_size = Vector2(142.0, 152.0)
	_portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var pol_style: StyleBoxFlat = StyleBoxFlat.new()
	pol_style.bg_color = Color("#E6DEC8")
	pol_style.border_color = Color("#1F1D1A")
	pol_style.set_border_width_all(2)
	pol_style.content_margin_left = 7.0
	pol_style.content_margin_right = 7.0
	pol_style.content_margin_top = 7.0
	pol_style.content_margin_bottom = 17.0
	_portrait_frame.add_theme_stylebox_override("panel", pol_style)
	dlg_hbox.add_child(_portrait_frame)

	_portrait_rect = TextureRect.new()
	_portrait_rect.name = "SpeakerPortraitRect"
	_portrait_rect.custom_minimum_size = Vector2(128.0, 128.0)
	_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_frame.add_child(_portrait_rect)

	var dlg_vbox: VBoxContainer = VBoxContainer.new()
	dlg_vbox.name = "DialogueVBox"
	dlg_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dlg_vbox.add_theme_constant_override("separation", 6)
	dlg_hbox.add_child(dlg_vbox)

	var dlg_header: HBoxContainer = HBoxContainer.new()
	dlg_vbox.add_child(dlg_header)

	_speaker_label = Label.new()
	_speaker_label.name = "SpeakerLabel"
	_speaker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speaker_label.modulate = Color("#E09F3E")
	dlg_header.add_child(_speaker_label)

	var close_dlg_btn: Button = _create_button("CloseDialogueButton", "Encerrar")
	close_dlg_btn.pressed.connect(func() -> void: dialogue_close_requested.emit())
	dlg_header.add_child(close_dlg_btn)

	_dialogue_text_label = Label.new()
	_dialogue_text_label.name = "DialogueTextLabel"
	_dialogue_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text_label.modulate = Color("#E6DEC8")
	dlg_vbox.add_child(_dialogue_text_label)

	_check_summary_label = Label.new()
	_check_summary_label.name = "CheckSummaryLabel"
	_check_summary_label.modulate = Color("#9ED9B6")
	dlg_vbox.add_child(_check_summary_label)

	_choices_vbox = VBoxContainer.new()
	_choices_vbox.name = "ChoicesVBox"
	_choices_vbox.add_theme_constant_override("separation", 5)
	dlg_vbox.add_child(_choices_vbox)

	# 2) Coluna Lateral de Vozes Passivas (Disco Elysium — direita)
	_passive_panel = _create_noir_panel("PassiveVoicesColumn", Color("#2B4F38"))
	_passive_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_passive_panel.offset_left = -324.0
	_passive_panel.offset_top = 80.0
	_passive_panel.offset_right = -24.0
	_passive_panel.offset_bottom = -20.0
	_dialogue_container.add_child(_passive_panel)

	var passive_vbox: VBoxContainer = VBoxContainer.new()
	passive_vbox.add_theme_constant_override("separation", 8)
	_passive_panel.add_child(passive_vbox)

	var passive_title: Label = Label.new()
	passive_title.name = "PassiveVoicesTitle"
	passive_title.text = "VOZES INTERNAS (PASSIVAS)"
	passive_title.modulate = Color("#E09F3E")
	passive_vbox.add_child(passive_title)

	var passive_scroll: ScrollContainer = ScrollContainer.new()
	passive_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	passive_vbox.add_child(passive_scroll)

	_interjections_vbox = VBoxContainer.new()
	_interjections_vbox.name = "InterjectionsVBox"
	_interjections_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_interjections_vbox.add_theme_constant_override("separation", 8)
	passive_scroll.add_child(_interjections_vbox)

	_ui_built = true


## Mantém espelho de estado do prompt para compatibilidade de testes legados (visual fica no GameHUD).
func update_interaction_prompt(cast_result: Dictionary) -> void:
	ensure_ui_built()
	var hit: bool = bool(cast_result.get("hit", false))
	if not hit or is_modal_open():
		_prompt_visible_mirror = false
		_prompt_text_mirror = ""
		return
	_prompt_visible_mirror = true
	_prompt_text_mirror = "[E] %s" % str(cast_result.get("display_name", "Objeto"))


## Atualiza a janela de Diálogo Noir + Retrato 128x128 + Coluna Lateral de Vozes.
func update_dialogue_from_snapshot(snapshot: Dictionary) -> void:
	ensure_ui_built()
	var active: bool = bool(snapshot.get("active", false))
	_dialogue_container.visible = active
	if not active:
		_clear_dialogue_widgets()
		return

	_prompt_visible_mirror = false
	var speaker: String = str(snapshot.get("speaker", ""))
	_speaker_label.text = speaker
	_dialogue_text_label.text = str(snapshot.get("text", ""))
	_check_summary_label.text = str(snapshot.get("last_check_summary", ""))

	# Resolve retrato 128x128 NEAREST (por_martha, por_clara, por_sheriff_graves, por_john_mercer).
	_last_portrait_path = _resolve_portrait_path(speaker, str(snapshot.get("portrait_path", "")))
	var por_tex: Texture2D = DemoRoomAssets.load_texture(_last_portrait_path) if not _last_portrait_path.is_empty() else null
	_portrait_rect.texture = por_tex
	_portrait_frame.visible = por_tex != null

	_clear_container(_interjections_vbox)
	_last_interjection_texts.clear()
	for item: Variant in (snapshot.get("interjections", []) as Array):
		if not (item is Dictionary):
			continue
		var interj: Dictionary = item as Dictionary
		var is_unreliable: bool = bool(interj.get("unreliable", false))
		var tag: String = "[ACTÉON]" if is_unreliable else "[PASSIVO]"
		var line: String = "%s %s: %s" % [
			tag,
			str(interj.get("skill_label", "")),
			str(interj.get("text", "")),
		]
		_last_interjection_texts.append(line)

		var card: PanelContainer = _create_noir_panel(
			"PassiveVoiceCard",
			Color("#2B4F38") if is_unreliable else Color("#CBBFA4")
		)
		var lbl: Label = Label.new()
		lbl.text = line
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.modulate = Color("#9ED9B6") if is_unreliable else Color("#E6DEC8")
		card.add_child(lbl)
		_interjections_vbox.add_child(card)

	_clear_container(_choices_vbox)
	_choice_buttons.clear()
	var display_num: int = 1
	for choice_variant: Variant in (snapshot.get("choices", []) as Array):
		if not (choice_variant is Dictionary):
			continue
		var choice: Dictionary = choice_variant as Dictionary
		var idx: int = int(choice.get("index", 0))
		var btn: Button = _create_button(
			"ChoiceButton_%d" % idx,
			"%d. %s" % [display_num, str(choice.get("text", "Continuar"))]
		)
		display_num += 1
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void: dialogue_choice_selected.emit(idx))
		_choices_vbox.add_child(btn)
		_choice_buttons.append(btn)


func is_modal_open() -> bool:
	ensure_ui_built()
	return _dialogue_container.visible


func close_all_modals() -> void:
	ensure_ui_built()
	_dialogue_container.visible = false
	_prompt_visible_mirror = false
	_prompt_text_mirror = ""
	_clear_dialogue_widgets()


func press_dialogue_choice(option_index: int) -> bool:
	ensure_ui_built()
	if option_index < 0 or option_index >= _choice_buttons.size():
		return false
	_choice_buttons[option_index].pressed.emit()
	return true


func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	var buttons: Array[Node] = find_children("*", "Button", true, false)
	for node: Node in buttons:
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


func get_displayed_state() -> Dictionary:
	ensure_ui_built()
	return {
		"prompt_visible": _prompt_visible_mirror,
		"prompt_text": _prompt_text_mirror,
		"dialogue_visible": _dialogue_container.visible,
		"speaker_text": _speaker_label.text,
		"dialogue_text": _dialogue_text_label.text,
		"portrait_path": _last_portrait_path,
		"portrait_has_texture": _portrait_rect.texture != null,
		"portrait_filter": _portrait_rect.texture_filter,
		"interjections": _last_interjection_texts.duplicate(),
		"choice_count": _choice_buttons.size(),
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


func _resolve_portrait_path(speaker_name: String, explicit_path: String) -> String:
	if not explicit_path.is_empty():
		return explicit_path
	var lower: String = speaker_name.to_lower()
	for key: String in PORTRAIT_PATHS.keys():
		if lower.contains(key):
			return str(PORTRAIT_PATHS[key])
	return str(PORTRAIT_PATHS["mercer"])


func _clear_dialogue_widgets() -> void:
	_speaker_label.text = ""
	_dialogue_text_label.text = ""
	_check_summary_label.text = ""
	_portrait_rect.texture = null
	_last_portrait_path = ""
	_clear_container(_interjections_vbox)
	_last_interjection_texts.clear()
	_clear_container(_choices_vbox)
	_choice_buttons.clear()


func _create_noir_panel(panel_name: String, border_col: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#14171A")
	style.bg_color.a = 0.92
	style.border_color = border_col
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _create_button(btn_name: String, text_label: String) -> Button:
	var btn: Button = Button.new()
	btn.name = btn_name
	btn.text = text_label
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0.0, 30.0)
	return btn


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
