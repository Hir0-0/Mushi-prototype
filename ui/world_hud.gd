class_name WorldHUD
extends CanvasLayer

## Camada de interface dedicada aos Estados do Mundo (Relógio + 6 Distritos + Rádio AM)
## e ao Seletor de Idioma em tempo real (Ciclo 5 — Issue #7).
##
## Princípios REA + Ressalvas 1 e 3 do Diretor/PO:
## - Construída 100% via código e independente das demais camadas de HUD.
## - Layout na SEGUNDA LINHA alinhada à direita (offset_top = 56.0, abaixo de [C]/[J]/[I]/[M]),
##   evitando qualquer colisão com GameHUD mesmo em janelas 1024px ou mobile; oculta durante combate
##   para não sobrepor EnemyListPanel.
## - Todos os botões usam focus_mode = Control.FOCUS_NONE (hardening 21e587f).
## - Ao fechar o modal, limpa feedback obsoleto (7bec73c) e bloqueia helpers de clique fechado.

signal world_panel_toggle_requested
signal locale_selected(locale_code: String)
signal travel_district_requested(district_id: String)
signal rest_requested(location_id: String)
signal enter_district_procedural_requested(district_id: String)
signal synthesis_session_requested

var _ui_built: bool = false
var _world_toggle_btn: Button = null
var _banner_panel: PanelContainer = null
var _banner_label: Label = null

var _world_panel: PanelContainer = null
var _panel_title_label: Label = null
var _close_panel_btn: Button = null
var _lang_header_label: Label = null
var _lang_hbox: HBoxContainer = null
var _locale_buttons: Dictionary = {} # locale_code -> Button
var _districts_vbox: VBoxContainer = null
var _travel_buttons: Dictionary = {} # district_id -> Button
var _proc_buttons: Dictionary = {} # district_id -> Button
var _rest_bar_btn: Button = null
var _rest_motel_btn: Button = null
var _synthesis_btn: Button = null
var _radio_title_label: Label = null
var _radio_body_label: Label = null
var _world_feedback_label: Label = null

var _last_district_lines: Array[String] = []


func _ready() -> void:
	name = "WorldHUD"
	layer = 16
	ensure_ui_built()


## Constrói toda a interface de Mundo & Idioma via código (idempotente).
func ensure_ui_built() -> void:
	if _ui_built:
		return

	var outer_root: Control = Control.new()
	outer_root.name = "WorldOuterRoot"
	outer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_root)

	# Ressalva 1: Segunda linha alinhada à direita (abaixo de [C]/[J]/[I]/[M], sem colidir com GameHUD).
	_world_toggle_btn = _create_button("WorldToggleButton", "[L] Mundo & Idioma")
	_world_toggle_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_world_toggle_btn.offset_left = -220.0
	_world_toggle_btn.offset_top = 56.0
	_world_toggle_btn.offset_right = -16.0
	_world_toggle_btn.offset_bottom = 90.0
	_world_toggle_btn.pressed.connect(func() -> void: world_panel_toggle_requested.emit())
	outer_root.add_child(_world_toggle_btn)

	_banner_panel = _create_panel("WorldBannerPanel")
	_banner_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_banner_panel.offset_left = -640.0
	_banner_panel.offset_top = 56.0
	_banner_panel.offset_right = -232.0
	_banner_panel.offset_bottom = 90.0
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer_root.add_child(_banner_panel)

	_banner_label = Label.new()
	_banner_label.name = "WorldBannerLabel"
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_label.text = "Dia 1 — Anoitecer (Noite) | Rua Principal (Hub) [Normal] | pt-BR"
	_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(_banner_label)

	# Painel modal centralizado de Estados do Mundo & Localização.
	_world_panel = _create_panel("WorldPanel")
	_world_panel.set_anchors_preset(Control.PRESET_CENTER)
	_world_panel.offset_left = -450.0
	_world_panel.offset_top = -260.0
	_world_panel.offset_right = 450.0
	_world_panel.offset_bottom = 260.0
	_world_panel.visible = false
	outer_root.add_child(_world_panel)

	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	_world_panel.add_child(main_vbox)

	var header: HBoxContainer = HBoxContainer.new()
	main_vbox.add_child(header)

	_panel_title_label = Label.new()
	_panel_title_label.name = "WorldPanelTitle"
	_panel_title_label.text = "RELÓGIO DE ASHPINE — DISTRITOS & IDIOMA"
	_panel_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_title_label.modulate = Color(0.86, 0.90, 0.72)
	header.add_child(_panel_title_label)

	_close_panel_btn = _create_button("CloseWorldPanelButton", "[L] Fechar")
	_close_panel_btn.pressed.connect(func() -> void: world_panel_toggle_requested.emit())
	header.add_child(_close_panel_btn)

	# 1) Seletor de Idioma em tempo real (5 códigos canônicos).
	var lang_row: HBoxContainer = HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	main_vbox.add_child(lang_row)

	_lang_header_label = Label.new()
	_lang_header_label.name = "LangHeaderLabel"
	_lang_header_label.text = "Idioma:"
	lang_row.add_child(_lang_header_label)

	_lang_hbox = HBoxContainer.new()
	_lang_hbox.name = "LocaleButtonsHBox"
	_lang_hbox.add_theme_constant_override("separation", 6)
	lang_row.add_child(_lang_hbox)

	for loc_code: String in LocalizationManager.SUPPORTED_LOCALES:
		var lbtn: Button = _create_button("LocaleBtn_" + loc_code, loc_code)
		var captured_loc: String = loc_code
		lbtn.pressed.connect(func() -> void: locale_selected.emit(captured_loc))
		_lang_hbox.add_child(lbtn)
		_locale_buttons[loc_code] = lbtn

	# 2) Lista dos 6 Distritos (estado, viagem +1 bloco e entrada em ala procedural quando CORRUPTED).
	var dist_scroll: ScrollContainer = ScrollContainer.new()
	dist_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dist_scroll.custom_minimum_size = Vector2(840.0, 210.0)
	main_vbox.add_child(dist_scroll)

	_districts_vbox = VBoxContainer.new()
	_districts_vbox.name = "DistrictsVBox"
	_districts_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_districts_vbox.add_theme_constant_override("separation", 5)
	dist_scroll.add_child(_districts_vbox)

	# 3) Ações táticas de Relógio no Hub: Descanso Bar / Motel + Sessão de Bancada Phármakon.
	var actions_row: HBoxContainer = HBoxContainer.new()
	actions_row.add_theme_constant_override("separation", 8)
	main_vbox.add_child(actions_row)

	_rest_bar_btn = _create_button("RestBarButton", "Descansar nos Fundos do Bar")
	_rest_bar_btn.pressed.connect(func() -> void: rest_requested.emit(WorldTypes.REST_LOCATION_BAR))
	actions_row.add_child(_rest_bar_btn)

	_rest_motel_btn = _create_button("RestMotelButton", "Descansar no Quarto 4 (Motel)")
	_rest_motel_btn.pressed.connect(func() -> void: rest_requested.emit(WorldTypes.REST_LOCATION_MOTEL))
	actions_row.add_child(_rest_motel_btn)

	_synthesis_btn = _create_button("SynthesisSessionButton", "Sessão de Bancada Phármakon (+1 bloco)")
	_synthesis_btn.pressed.connect(func() -> void: synthesis_session_requested.emit())
	actions_row.add_child(_synthesis_btn)

	# 4) Visor da Rádio AM 91.4 (boletim traduzido no idioma ativo).
	_radio_title_label = Label.new()
	_radio_title_label.name = "RadioTitleLabel"
	_radio_title_label.text = "Rádio AM 91.4 — Nora Bell"
	_radio_title_label.modulate = Color(0.95, 0.78, 0.42)
	main_vbox.add_child(_radio_title_label)

	_radio_body_label = Label.new()
	_radio_body_label.name = "RadioBodyLabel"
	_radio_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_radio_body_label.text = ""
	main_vbox.add_child(_radio_body_label)

	_world_feedback_label = Label.new()
	_world_feedback_label.name = "WorldFeedbackLabel"
	_world_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_world_feedback_label.modulate = Color(0.75, 0.92, 0.80)
	_world_feedback_label.text = ""
	main_vbox.add_child(_world_feedback_label)

	_ui_built = true


## Oculta a faixa/botão de segunda linha durante combate para não sobrepor EnemyListPanel.
func set_combat_suppressed(in_combat: bool) -> void:
	ensure_ui_built()
	_world_toggle_btn.visible = not in_combat
	_banner_panel.visible = not in_combat
	if in_combat and _world_panel.visible:
		close_all_modals()


func set_world_panel_visible(is_visible: bool) -> void:
	ensure_ui_built()
	_world_panel.visible = is_visible
	if not is_visible:
		_world_feedback_label.text = ""


func is_modal_open() -> bool:
	ensure_ui_built()
	return _world_panel.visible


func close_all_modals() -> void:
	ensure_ui_built()
	_world_panel.visible = false
	_world_feedback_label.text = ""


func set_world_feedback(message: String) -> void:
	ensure_ui_built()
	if not _world_panel.visible:
		return
	_world_feedback_label.text = message


## Atualiza textos, botões e lista dos 6 distritos a partir do snapshot de WorldStateManager + LocalizationManager.
func update_world_view(snapshot: Dictionary, loc: LocalizationManager) -> void:
	ensure_ui_built()
	if snapshot.is_empty():
		return

	var active_loc: String = loc.get_locale() if loc != null else LocalizationManager.DEFAULT_LOCALE
	var clock_dict: Dictionary = snapshot.get("clock", {}) as Dictionary
	var day_num: int = int(clock_dict.get("day_number", 1))
	var day_word: String = _t_ui(loc, "UI_WORLD_DAY", "Dia")
	var block_label: String = _t_ui(loc, str(snapshot.get("time_block_key", "UI_TIME_DUSK")), "Anoitecer")
	var period_label: String = _t_ui(loc, str(snapshot.get("period_key", "UI_PERIOD_NIGHT")), "Noite")
	var active_dist_label: String = _t_ui(loc, str(snapshot.get("active_district_name_key", "DISTRICT_NAME_1")), "Rua Principal")
	var active_state_label: String = _t_ui(loc, str(snapshot.get("active_district_state_key", "UI_DISTRICT_NORMAL")), "Normal")

	_world_toggle_btn.text = _t_ui(loc, "UI_WORLD_BUTTON", "[L] Mundo & Idioma")
	_panel_title_label.text = _t_ui(loc, "UI_WORLD_TITLE", "RELÓGIO DE ASHPINE — DISTRITOS & IDIOMA")
	_close_panel_btn.text = _t_ui(loc, "UI_WORLD_CLOSE", "[L] Fechar")
	_lang_header_label.text = _t_ui(loc, "UI_LANG_SELECT", "Idioma") + ":"
	_rest_bar_btn.text = _t_ui(loc, "UI_ACTION_REST_BAR", "Descansar nos Fundos do Bar")
	_rest_motel_btn.text = _t_ui(loc, "UI_ACTION_REST_MOTEL", "Descansar no Quarto 4 (Motel)")
	_synthesis_btn.text = _t_ui(loc, "UI_WORLD_SYNTHESIS_SESSION", "Sessão de Bancada Phármakon (+1 bloco)")
	_radio_title_label.text = _t_ui(loc, "UI_WORLD_RADIO_TITLE", "Rádio AM 91.4 — Nora Bell")

	var bulletin_key: String = str(snapshot.get("latest_am_bulletin_key", "dlg_radio_night1_intro"))
	_radio_body_label.text = loc.tr_narrative(bulletin_key) if loc != null else bulletin_key

	_banner_label.text = "%s %d — %s (%s) | %s [%s] | %s" % [
		day_word, day_num, block_label, period_label, active_dist_label, active_state_label, active_loc
	]

	for code_var: Variant in _locale_buttons.keys():
		var code: String = str(code_var)
		var btn: Button = _locale_buttons[code] as Button
		btn.text = ("[%s]" % code) if code == active_loc else code

	var districts_arr: Array = snapshot.get("districts", []) as Array
	var hub_corrupted: bool = false
	for item: Variant in districts_arr:
		if item is Dictionary and str((item as Dictionary).get("district_id", "")) == WorldTypes.HUB_DISTRICT_ID:
			hub_corrupted = int((item as Dictionary).get("state", WorldTypes.DistrictState.NORMAL)) == WorldTypes.DistrictState.CORRUPTED
			break
	# Causa raiz (fix): quando district_1 entra em CORRUPTED, o Bar fecha e apenas o Motel segue disponível.
	_rest_bar_btn.disabled = hub_corrupted
	_rest_motel_btn.disabled = false

	_rebuild_districts_list(districts_arr, loc)


func get_displayed_state() -> Dictionary:
	ensure_ui_built()
	return {
		"world_panel_visible": _world_panel.visible,
		"banner_visible": _banner_panel.visible,
		"toggle_visible": _world_toggle_btn.visible,
		"banner_text": _banner_label.text,
		"title_text": _panel_title_label.text,
		"radio_text": _radio_body_label.text,
		"feedback_text": _world_feedback_label.text,
		"district_lines": _last_district_lines.duplicate(),
		"toggle_offset_top": _world_toggle_btn.offset_top,
		"banner_offset_top": _banner_panel.offset_top,
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


## Helpers determinísticos para testes GUT (respeitam guarda de modal aberto).
func press_locale_button(locale_code: String) -> bool:
	ensure_ui_built()
	if not _world_panel.visible or not _locale_buttons.has(locale_code):
		return false
	var btn: Button = _locale_buttons[locale_code] as Button
	if btn.disabled:
		return false
	btn.pressed.emit()
	return true


func press_travel_button(district_id: String) -> bool:
	ensure_ui_built()
	if not _world_panel.visible or not _travel_buttons.has(district_id):
		return false
	var btn: Button = _travel_buttons[district_id] as Button
	if btn.disabled:
		return false
	btn.pressed.emit()
	return true


func press_enter_procedural_button(district_id: String) -> bool:
	ensure_ui_built()
	if not _world_panel.visible or not _proc_buttons.has(district_id):
		return false
	var btn: Button = _proc_buttons[district_id] as Button
	if btn.disabled:
		return false
	btn.pressed.emit()
	return true


func press_rest_button(location_id: String) -> bool:
	ensure_ui_built()
	if not _world_panel.visible:
		return false
	if location_id == WorldTypes.REST_LOCATION_BAR:
		if _rest_bar_btn.disabled:
			return false
		_rest_bar_btn.pressed.emit()
		return true
	if location_id == WorldTypes.REST_LOCATION_MOTEL:
		if _rest_motel_btn.disabled:
			return false
		_rest_motel_btn.pressed.emit()
		return true
	return false


func press_synthesis_session_button() -> bool:
	ensure_ui_built()
	if not _world_panel.visible or _synthesis_btn.disabled:
		return false
	_synthesis_btn.pressed.emit()
	return true


func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	for node: Node in find_children("*", "Button", true, false):
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


func _rebuild_districts_list(districts: Array, loc: LocalizationManager) -> void:
	_clear_container(_districts_vbox)
	_travel_buttons.clear()
	_proc_buttons.clear()
	_last_district_lines.clear()

	var travel_lbl: String = _t_ui(loc, "UI_WORLD_TRAVEL", "Viajar (+1 bloco)")
	var proc_lbl: String = _t_ui(loc, "UI_WORLD_ENTER_PROCEDURAL", "Explorar Ala Mutável (+1 bloco)")

	for item: Variant in districts:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var d_id: String = str(d["district_id"])
		var name_text: String = _t_ui(loc, str(d["name_key"]), d_id)
		var state_text: String = _t_ui(loc, str(d["state_key"]), "Normal")
		var is_active: bool = bool(d.get("is_active", false))
		var proc_avail: bool = bool(d.get("procedural_available", false))

		var prefix: String = "[ATUAL] " if is_active else ""
		var line: String = "%s%s — %s" % [prefix, name_text, state_text]
		_last_district_lines.append(line)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)

		var lbl: Label = Label.new()
		lbl.text = line
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var st_int: int = int(d.get("state", WorldTypes.DistrictState.NORMAL))
		match st_int:
			WorldTypes.DistrictState.CORRUPTED:
				lbl.modulate = Color(0.68, 0.92, 0.72)
			WorldTypes.DistrictState.WARNING:
				lbl.modulate = Color(0.96, 0.78, 0.42)
			_:
				lbl.modulate = Color(0.92, 0.94, 0.96)
		row.add_child(lbl)

		var tbtn: Button = _create_button("TravelBtn_" + d_id, travel_lbl)
		tbtn.disabled = is_active
		var captured_id: String = d_id
		tbtn.pressed.connect(func() -> void: travel_district_requested.emit(captured_id))
		row.add_child(tbtn)
		_travel_buttons[d_id] = tbtn

		if bool(d.get("has_procedural_zone", false)):
			var pbtn: Button = _create_button("ProcBtn_" + d_id, proc_lbl)
			pbtn.disabled = not proc_avail
			pbtn.pressed.connect(func() -> void: enter_district_procedural_requested.emit(captured_id))
			row.add_child(pbtn)
			_proc_buttons[d_id] = pbtn

		_districts_vbox.add_child(row)


func _t_ui(loc: LocalizationManager, key: String, fallback: String) -> String:
	if loc == null:
		return fallback
	var res: String = loc.tr_ui(key)
	return fallback if res.begins_with("[MISSING:") else res


func _create_button(btn_name: String, label_text: String) -> Button:
	var btn: Button = Button.new()
	btn.name = btn_name
	btn.text = label_text
	btn.focus_mode = Control.FOCUS_NONE
	return btn


func _create_panel(panel_name: String) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.88)
	style.border_color = Color(0.36, 0.46, 0.42, 0.92)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
