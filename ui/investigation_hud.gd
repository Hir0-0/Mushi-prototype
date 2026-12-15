class_name InvestigationHUD
extends CanvasLayer

## Camada de interface dedicada à investigação, 12 skills mentais, dedução e diálogos (Ciclo 3).
##
## Princípios REA + hardening 21e587f:
## - Construída 100% via código e totalmente independente de GameHUD e CombatHUD.
## - Todos os botões usam focus_mode = Control.FOCUS_NONE para nunca sequestrar Space/Tab.
## - Suporta mouse (PC) e toque (mobile) em todos os painéis e no botão contextual de examinar.

signal journal_toggle_requested
signal interact_button_pressed
signal dialogue_choice_selected(option_index: int)
signal dialogue_close_requested
signal deduction_combine_requested(clue_a_id: String, clue_b_id: String)
signal deduction_combine_many_requested(clue_ids: Array[String])

var _ui_built: bool = false
var _journal_toggle_button: Button = null
var _prompt_button: Button = null

# Painel de Diálogo
var _dialogue_panel: PanelContainer = null
var _speaker_label: Label = null
var _dialogue_text_label: Label = null
var _interjections_vbox: VBoxContainer = null
var _check_summary_label: Label = null
var _choices_vbox: VBoxContainer = null
var _choice_buttons: Array[Button] = []

# Painel de Diário / Dedução / 12 Skills
var _journal_panel: PanelContainer = null
var _skills_vbox: VBoxContainer = null
var _clues_vbox: VBoxContainer = null
var _deductions_vbox: VBoxContainer = null
var _combine_button: Button = null
var _journal_feedback_label: Label = null
var _close_journal_button: Button = null

var _clue_buttons: Dictionary = {} # clue_id -> Button
var _selected_clue_ids: Array[String] = []
var _last_interjection_texts: Array[String] = []
var _last_deduction_titles: Array[String] = []


func _ready() -> void:
	name = "InvestigationHUD"
	layer = 14
	ensure_ui_built()


## Constrói toda a árvore de UI de investigação e diálogo via código (idempotente).
func ensure_ui_built() -> void:
	if _ui_built:
		return

	var outer_root: Control = Control.new()
	outer_root.name = "InvestigationOuterRoot"
	outer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_root)

	# Botão no topo-direito ao lado do botão de Combate (sem sobreposição).
	_journal_toggle_button = _create_button("JournalToggleButton", "[J] Diário & Skills")
	_journal_toggle_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_journal_toggle_button.offset_left = -424.0
	_journal_toggle_button.offset_top = 16.0
	_journal_toggle_button.offset_right = -232.0
	_journal_toggle_button.offset_bottom = 50.0
	_journal_toggle_button.pressed.connect(func() -> void: journal_toggle_requested.emit())
	outer_root.add_child(_journal_toggle_button)

	# Prompt contextual centralizado abaixo da mira (clicável no mobile/touch ou acionado por E).
	_prompt_button = _create_button("InteractPromptButton", "")
	_prompt_button.set_anchors_preset(Control.PRESET_CENTER)
	_prompt_button.offset_left = -190.0
	_prompt_button.offset_top = 48.0
	_prompt_button.offset_right = 190.0
	_prompt_button.offset_bottom = 84.0
	_prompt_button.visible = false
	_prompt_button.pressed.connect(func() -> void: interact_button_pressed.emit())
	outer_root.add_child(_prompt_button)

	# 1) Painel de Diálogo ramificado (rodapé central)
	_dialogue_panel = _create_panel("DialoguePanel")
	_dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dialogue_panel.offset_left = 120.0
	_dialogue_panel.offset_top = -340.0
	_dialogue_panel.offset_right = -120.0
	_dialogue_panel.offset_bottom = -52.0
	_dialogue_panel.visible = false
	outer_root.add_child(_dialogue_panel)

	var dlg_vbox: VBoxContainer = VBoxContainer.new()
	dlg_vbox.name = "DialogueVBox"
	dlg_vbox.add_theme_constant_override("separation", 8)
	_dialogue_panel.add_child(dlg_vbox)

	var dlg_header: HBoxContainer = HBoxContainer.new()
	dlg_vbox.add_child(dlg_header)

	_speaker_label = Label.new()
	_speaker_label.name = "SpeakerLabel"
	_speaker_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speaker_label.modulate = Color(0.95, 0.82, 0.45)
	dlg_header.add_child(_speaker_label)

	var close_dlg_btn: Button = _create_button("CloseDialogueButton", "Fechar")
	close_dlg_btn.pressed.connect(func() -> void: dialogue_close_requested.emit())
	dlg_header.add_child(close_dlg_btn)

	_dialogue_text_label = Label.new()
	_dialogue_text_label.name = "DialogueTextLabel"
	_dialogue_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dlg_vbox.add_child(_dialogue_text_label)

	_interjections_vbox = VBoxContainer.new()
	_interjections_vbox.name = "InterjectionsVBox"
	_interjections_vbox.add_theme_constant_override("separation", 4)
	dlg_vbox.add_child(_interjections_vbox)

	_check_summary_label = Label.new()
	_check_summary_label.name = "CheckSummaryLabel"
	_check_summary_label.modulate = Color(0.62, 0.88, 1.0)
	dlg_vbox.add_child(_check_summary_label)

	_choices_vbox = VBoxContainer.new()
	_choices_vbox.name = "ChoicesVBox"
	_choices_vbox.add_theme_constant_override("separation", 6)
	dlg_vbox.add_child(_choices_vbox)

	# 2) Painel de Diário, Dedução e 12 Skills Mentais (centralizado)
	_journal_panel = _create_panel("JournalPanel")
	_journal_panel.set_anchors_preset(Control.PRESET_CENTER)
	_journal_panel.offset_left = -460.0
	_journal_panel.offset_top = -250.0
	_journal_panel.offset_right = 460.0
	_journal_panel.offset_bottom = 250.0
	_journal_panel.visible = false
	outer_root.add_child(_journal_panel)

	var journal_root_vbox: VBoxContainer = VBoxContainer.new()
	journal_root_vbox.add_theme_constant_override("separation", 10)
	_journal_panel.add_child(journal_root_vbox)

	var journal_header: HBoxContainer = HBoxContainer.new()
	journal_root_vbox.add_child(journal_header)

	var journal_title: Label = Label.new()
	journal_title.text = "DIÁRIO DE INVESTIGAÇÃO — 12 SKILLS & QUADRO DE DEDUÇÃO"
	journal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_title.modulate = Color(0.75, 0.92, 0.84)
	journal_header.add_child(journal_title)

	_close_journal_button = _create_button("CloseJournalButton", "[J] Fechar")
	_close_journal_button.pressed.connect(func() -> void: journal_toggle_requested.emit())
	journal_header.add_child(_close_journal_button)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 16)
	journal_root_vbox.add_child(columns)

	# Coluna esquerda: 12 Skills Mentais por categoria
	var skills_scroll: ScrollContainer = ScrollContainer.new()
	skills_scroll.custom_minimum_size = Vector2(280.0, 360.0)
	columns.add_child(skills_scroll)

	_skills_vbox = VBoxContainer.new()
	_skills_vbox.name = "SkillsVBox"
	_skills_vbox.add_theme_constant_override("separation", 4)
	skills_scroll.add_child(_skills_vbox)

	# Coluna direita: Pistas coletadas + Botão combinar + Deduções concluídas
	var right_col: VBoxContainer = VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	columns.add_child(right_col)

	var clues_header: Label = Label.new()
	clues_header.text = "PISTAS COLETADAS (selecione 2 para deduzir):"
	right_col.add_child(clues_header)

	_clues_vbox = VBoxContainer.new()
	_clues_vbox.name = "CluesVBox"
	_clues_vbox.add_theme_constant_override("separation", 6)
	right_col.add_child(_clues_vbox)

	_combine_button = _create_button("CombineCluesButton", "Combinar 2 Pistas (Deduzir)")
	_combine_button.disabled = true
	_combine_button.pressed.connect(_on_combine_button_pressed)
	right_col.add_child(_combine_button)

	_journal_feedback_label = Label.new()
	_journal_feedback_label.name = "JournalFeedbackLabel"
	_journal_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_journal_feedback_label.modulate = Color(0.95, 0.85, 0.52)
	right_col.add_child(_journal_feedback_label)

	var deductions_header: Label = Label.new()
	deductions_header.text = "DEDUÇÕES CONCLUÍDAS:"
	right_col.add_child(deductions_header)

	_deductions_vbox = VBoxContainer.new()
	_deductions_vbox.name = "DeductionsVBox"
	_deductions_vbox.add_theme_constant_override("separation", 4)
	right_col.add_child(_deductions_vbox)

	_ui_built = true


## Atualiza o prompt contextual ao mirar ou deixar de mirar um objeto investigável.
func update_interaction_prompt(cast_result: Dictionary) -> void:
	ensure_ui_built()
	var hit: bool = bool(cast_result.get("hit", false))
	if not hit or is_modal_open():
		_prompt_button.visible = false
		_prompt_button.text = ""
		return

	var kind: String = str(cast_result.get("interaction_kind", "clue"))
	var verb: String = "Examinar"
	if kind == "dialogue":
		verb = "Conversar com"
	elif kind == "door":
		verb = "Abrir / Interagir"
	elif kind == "pickup":
		verb = "Pegar"
	elif kind == "action":
		verb = "Usar"
	_prompt_button.text = "[E] %s: %s" % [verb, str(cast_result.get("display_name", "Objeto"))]
	_prompt_button.visible = true


## Atualiza a janela de diálogo com o snapshot atual do DialogueEngine.
func update_dialogue_from_snapshot(snapshot: Dictionary) -> void:
	ensure_ui_built()
	var active: bool = bool(snapshot.get("active", false))
	_dialogue_panel.visible = active
	if not active:
		# Causa raiz (fix): limpa também rótulos de fala e interjeições para não reter texto do diálogo anterior.
		_clear_dialogue_widgets()
		return

	_prompt_button.visible = false
	_speaker_label.text = str(snapshot.get("speaker", ""))
	_dialogue_text_label.text = str(snapshot.get("text", ""))
	_check_summary_label.text = str(snapshot.get("last_check_summary", ""))

	_clear_container(_interjections_vbox)
	_last_interjection_texts.clear()
	for item: Variant in (snapshot.get("interjections", []) as Array):
		if not (item is Dictionary):
			continue
		var interj: Dictionary = item as Dictionary
		var is_unreliable: bool = bool(interj.get("unreliable", false))
		var tag: String = "Passivo | ACTÉON INSTÁVEL" if is_unreliable else "Passivo"
		var line: String = "[%s - %s]: %s" % [
			str(interj.get("skill_label", "")),
			tag,
			str(interj.get("text", "")),
		]
		_last_interjection_texts.append(line)
		var lbl: Label = Label.new()
		lbl.text = line
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.modulate = Color(0.95, 0.72, 0.42) if is_unreliable else Color(0.66, 0.92, 0.72)
		_interjections_vbox.add_child(lbl)

	_clear_container(_choices_vbox)
	_choice_buttons.clear()
	for choice_variant: Variant in (snapshot.get("choices", []) as Array):
		if not (choice_variant is Dictionary):
			continue
		var choice: Dictionary = choice_variant as Dictionary
		var idx: int = int(choice.get("index", 0))
		var btn: Button = _create_button("ChoiceButton_%d" % idx, str(choice.get("text", "Continuar")))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void: dialogue_choice_selected.emit(idx))
		_choices_vbox.add_child(btn)
		_choice_buttons.append(btn)


## Alterna ou define explicitamente a visibilidade do painel de Diário & 12 Skills.
func set_journal_visible(is_visible: bool) -> void:
	ensure_ui_built()
	_journal_panel.visible = is_visible
	if is_visible:
		_prompt_button.visible = false
	else:
		_clear_clue_selection()


## Atualiza as listas de 12 skills, pistas coletadas e deduções no painel de Diário.
func update_journal(
	skills: MentalSkills,
	journal: InvestigationJournal,
	sanity: int = 100,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> void:
	ensure_ui_built()
	_rebuild_skills_column(skills, sanity, max_sanity)
	_rebuild_clues_column(journal)
	_rebuild_deductions_column(journal)


## Exibe feedback curto de resultado de dedução dentro do painel do Diário.
func set_journal_feedback(message: String) -> void:
	ensure_ui_built()
	_journal_feedback_label.text = message


## Indica se alguma janela modal de investigação (Diálogo ou Diário) está aberta.
func is_modal_open() -> bool:
	ensure_ui_built()
	return _dialogue_panel.visible or _journal_panel.visible


## Fecha imediatamente tanto o Diálogo quanto o Diário e limpa o prompt contextual.
func close_all_modals() -> void:
	ensure_ui_built()
	_dialogue_panel.visible = false
	_journal_panel.visible = false
	_prompt_button.visible = false
	# Causa raiz (fix): limpa feedback, botões de diálogo e prefixos [X] de seleção para evitar estado obsoleto após load/troca de sala.
	_clear_dialogue_widgets()
	_clear_clue_selection()
	_journal_feedback_label.text = ""


## Expõe o estado visual atual para asserções limpas no GUT.
func get_displayed_state() -> Dictionary:
	ensure_ui_built()
	return {
		"prompt_visible": _prompt_button.visible,
		"prompt_text": _prompt_button.text,
		"dialogue_visible": _dialogue_panel.visible,
		"speaker_text": _speaker_label.text,
		"dialogue_text": _dialogue_text_label.text,
		"interjections": _last_interjection_texts.duplicate(),
		"choice_count": _choice_buttons.size(),
		"journal_visible": _journal_panel.visible,
		"selected_clues": _selected_clue_ids.duplicate(),
		"combine_disabled": _combine_button.disabled,
		"feedback_text": _journal_feedback_label.text,
		"deduction_titles": _last_deduction_titles.duplicate(),
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


## Aciona uma opção de diálogo via código em testes automatizados.
func press_dialogue_choice(option_index: int) -> bool:
	ensure_ui_built()
	if option_index < 0 or option_index >= _choice_buttons.size():
		return false
	_choice_buttons[option_index].pressed.emit()
	return true


## Seleciona ou desmarca uma pista no quadro de dedução (útil para UI e testes GUT).
func select_clue_for_deduction(clue_id: String) -> bool:
	ensure_ui_built()
	if not _clue_buttons.has(clue_id):
		return false
	_toggle_clue_selection(clue_id)
	return true


## Aciona o botão Combinar Pistas em testes automatizados.
func press_combine_button() -> bool:
	ensure_ui_built()
	if _combine_button.disabled:
		return false
	_combine_button.pressed.emit()
	return true


## Verifica se todos os botões ativos nesta camada respeitam focus_mode = Control.FOCUS_NONE.
func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	var buttons: Array[Node] = find_children("*", "Button", true, false)
	for node: Node in buttons:
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


func _rebuild_skills_column(
	skills: MentalSkills,
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> void:
	_clear_container(_skills_vbox)
	if skills == null:
		return

	# Causa raiz (fix): propaga max_sanity para respeitar limiares proporcionais 50%/30%.
	var penalty: int = MentalSkills.get_sanity_check_penalty(sanity, max_sanity)
	var san_label: String = SanityRules.get_state_label(SanityRules.get_state(sanity, max_sanity))
	var header: Label = Label.new()
	header.text = "12 SKILLS (%s | Penalidade: -%d)" % [san_label, penalty]
	header.modulate = Color(0.95, 0.82, 0.55)
	_skills_vbox.add_child(header)

	var categories: Array[int] = [
		MentalSkills.Category.INTELLECT,
		MentalSkills.Category.PSYCHE,
		MentalSkills.Category.PHYSIQUE,
		MentalSkills.Category.MOTORICS,
	]
	for cat: int in categories:
		var cat_lbl: Label = Label.new()
		cat_lbl.text = "-- %s --" % MentalSkills.get_category_label(cat)
		cat_lbl.modulate = Color(0.68, 0.80, 0.96)
		_skills_vbox.add_child(cat_lbl)

		for skill_id: String in MentalSkills.get_skills_in_category(cat):
			var sk_lbl: Label = Label.new()
			sk_lbl.text = "%s: %d" % [MentalSkills.get_skill_label(skill_id), skills.get_skill(skill_id)]
			_skills_vbox.add_child(sk_lbl)


func _rebuild_clues_column(journal: InvestigationJournal) -> void:
	_clear_container(_clues_vbox)
	_clue_buttons.clear()
	_selected_clue_ids.clear()

	if journal == null:
		_update_combine_button_state()
		return

	var collected: Array[ClueData] = journal.get_collected_clues()
	if collected.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "(Nenhuma pista coletada ainda. Examine objetos com E.)"
		empty_lbl.modulate = Color(0.7, 0.72, 0.76)
		_clues_vbox.add_child(empty_lbl)
		_update_combine_button_state()
		return

	for clue: ClueData in collected:
		var btn: Button = _create_button("ClueBtn_" + clue.clue_id, "[ ] %s — %s" % [clue.title, clue.description])
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var captured_id: String = clue.clue_id
		btn.pressed.connect(func() -> void: _toggle_clue_selection(captured_id))
		_clues_vbox.add_child(btn)
		_clue_buttons[clue.clue_id] = btn

	_update_combine_button_state()


func _rebuild_deductions_column(journal: InvestigationJournal) -> void:
	_clear_container(_deductions_vbox)
	_last_deduction_titles.clear()
	if journal == null:
		return

	var unlocked: Array[Dictionary] = journal.get_unlocked_deductions()
	if unlocked.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "(Nenhuma dedução concluída ainda.)"
		empty_lbl.modulate = Color(0.7, 0.72, 0.76)
		_deductions_vbox.add_child(empty_lbl)
		return

	for ded: Dictionary in unlocked:
		var tag: String = "[CORRETA]" if bool(ded.get("is_correct", true)) else "[HIPÓTESE ARRISCADA]"
		var title: String = "%s %s" % [tag, str(ded.get("title", ""))]
		_last_deduction_titles.append(title)
		var lbl: Label = Label.new()
		lbl.text = "%s\n%s" % [title, str(ded.get("conclusion", ""))]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.modulate = Color(0.65, 0.94, 0.72) if bool(ded.get("is_correct", true)) else Color(0.96, 0.62, 0.48)
		_deductions_vbox.add_child(lbl)


func _toggle_clue_selection(clue_id: String) -> void:
	if _selected_clue_ids.has(clue_id):
		_selected_clue_ids.erase(clue_id)
	else:
		if _selected_clue_ids.size() >= InvestigationJournal.MAX_DEDUCTION_CLUES:
			_selected_clue_ids.pop_front()
		_selected_clue_ids.append(clue_id)

	for id_key: Variant in _clue_buttons.keys():
		var btn: Button = _clue_buttons[id_key] as Button
		var selected: bool = _selected_clue_ids.has(str(id_key))
		if btn.text.begins_with("[X] ") or btn.text.begins_with("[ ] "):
			btn.text = ("[X] " if selected else "[ ] ") + btn.text.substr(4)

	_update_combine_button_state()


func _update_combine_button_state() -> void:
	if _combine_button != null:
		var count: int = _selected_clue_ids.size()
		_combine_button.disabled = (
			count < InvestigationJournal.MIN_DEDUCTION_CLUES
			or count > InvestigationJournal.MAX_DEDUCTION_CLUES
		)


func _on_combine_button_pressed() -> void:
	var count: int = _selected_clue_ids.size()
	if count == 2:
		deduction_combine_requested.emit(_selected_clue_ids[0], _selected_clue_ids[1])
	elif count == 3:
		deduction_combine_many_requested.emit(_selected_clue_ids.duplicate())


func _create_button(btn_name: String, label_text: String) -> Button:
	var btn: Button = Button.new()
	btn.name = btn_name
	btn.text = label_text
	# Hardening 21e587f: impede que botões capturem foco e sequestrem Space/Tab.
	btn.focus_mode = Control.FOCUS_NONE
	return btn


func _create_panel(panel_name: String) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.90)
	style.border_color = Color(0.32, 0.48, 0.44, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _clear_dialogue_widgets() -> void:
	_clear_container(_choices_vbox)
	_clear_container(_interjections_vbox)
	_choice_buttons.clear()
	_last_interjection_texts.clear()
	_speaker_label.text = ""
	_dialogue_text_label.text = ""
	_check_summary_label.text = ""


func _clear_clue_selection() -> void:
	_selected_clue_ids.clear()
	for id_key: Variant in _clue_buttons.keys():
		var btn: Button = _clue_buttons[id_key] as Button
		if is_instance_valid(btn) and btn.text.begins_with("[X] "):
			btn.text = "[ ] " + btn.text.substr(4)
	_update_combine_button_state()


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
