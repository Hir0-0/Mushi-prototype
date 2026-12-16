class_name DetectiveNotebookUI
extends CanvasLayer

## Caderno do Detetive Unificado — UI_UX_SPEC.md v2.0 §3 (Issue #10).
##
## Substitui visualmente os 3 painéis soltos antigos (Diário, Inventário/Mapa, Mundo/Idioma)
## por um único menu em papel pautado amarelado (ui_notebook_paper.png NEAREST, #E6DEC8 / #1F1D1A):
## - Aba 0 ([Tab]/[J]): Quadro de Dedução (2–3 pistas + barbante #8C2D2D + manchas Letes).
## - Aba 1 ([I]): Pasta & Inventário 4x4 (filtros, custo colateral vermelho, Equipar [Q], Bancada).
## - Aba 2 ([M]): Mapa de Ashpine (20 locais canônicos, 6 distritos, ala procedural, Confiança
##   Comunitária, Rádio AM 91.4, descanso no Hub e Seletor de Idioma em tempo real).
## - Aba 3 ([K]): As 12 Vozes em 4 colunas (LÚCIDA vs CONTAMINADA — ACTÉON < 50% + retrato Mercer).
## - 100% dos botões usam Control.FOCUS_NONE.

signal notebook_close_requested
signal tab_changed(tab_index: int)

# Aba 0 — Dedução
signal deduction_combine_requested(clue_a_id: String, clue_b_id: String)
signal deduction_combine_many_requested(clue_ids: Array[String])

# Aba 1 — Pasta & Inventário / Bancada
signal use_item_requested(item_id: String)
signal equip_pharmakon_requested(item_id: String)
signal combine_items_requested(item_a_id: String, item_b_id: String)

# Aba 2 — Mapa, Comunidade, Mundo & Idioma
signal locale_selected(locale_code: String)
signal district_selected(district_id: String)
signal rest_requested(location_id: String)
signal enter_corrupted_wing_requested(district_id: String)
signal navigate_room_requested(target_room_id: String)
signal enter_or_exit_dungeon_requested

enum Tab {
	DEDUCTION = 0,
	INVENTORY = 1,
	MAP = 2,
	VOICES = 3,
}

const NOTEBOOK_PAPER_PATH: String = "res://assets/final/ui/ui_notebook_paper.png"
const MERCER_PORTRAIT_PATH: String = "res://assets/final/ui/por_john_mercer.png"

## 20 locais oficiais de Ashpine (CANON_MASTER.md §2).
const ASHPINE_20_LOCATIONS: Array[Dictionary] = [
	{"id": 1, "name": "1. Carro do Detetive", "demo_open": true},
	{"id": 2, "name": "2. Motel da Beira de Estrada (Hub)", "demo_open": true},
	{"id": 3, "name": "3. Bar Local (The Rusty Lantern)", "demo_open": true},
	{"id": 4, "name": "4. Delegacia", "demo_open": true},
	{"id": 5, "name": "5. Igreja", "demo_open": false},
	{"id": 6, "name": "6. Escola", "demo_open": false},
	{"id": 7, "name": "7. Posto de Gasolina", "demo_open": false},
	{"id": 8, "name": "8. Mercearia (Delgado's)", "demo_open": true},
	{"id": 9, "name": "9. Estação de Rádio AM 91.4", "demo_open": false},
	{"id": 10, "name": "10. Floresta", "demo_open": false},
	{"id": 11, "name": "11. Bosque", "demo_open": false},
	{"id": 12, "name": "12. Minas Abandonadas (Trilha)", "demo_open": true},
	{"id": 13, "name": "13. Centro de Pesquisa Hesperia", "demo_open": false},
	{"id": 14, "name": "14. Pátio Industrial Abandonado", "demo_open": false},
	{"id": 15, "name": "15. Vila", "demo_open": false},
	{"id": 16, "name": "16. Praça Central", "demo_open": false},
	{"id": 17, "name": "17. Prefeitura", "demo_open": false},
	{"id": 18, "name": "18. Biblioteca", "demo_open": false},
	{"id": 19, "name": "19. Posto Médico da Serra", "demo_open": true},
	{"id": 20, "name": "20. Galpão da Cooperativa Agrícola", "demo_open": true},
]

var _ui_built: bool = false
var _backdrop: ColorRect = null
var _notebook_frame: PanelContainer = null
var _paper_bg: TextureRect = null
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = Tab.DEDUCTION
var _workbench_mode: bool = false

# Aba 0 — Dedução + Manchas Letes
var _clues_vbox: VBoxContainer = null
var _deductions_vbox: VBoxContainer = null
var _lethe_smudges_vbox: VBoxContainer = null
var _combine_clues_button: Button = null
var _deduction_feedback_label: Label = null
var _clue_buttons: Dictionary = {}
var _selected_clue_ids: Array[String] = []
var _last_deduction_titles: Array[String] = []
var _lethe_erased_titles: Array[String] = []

# Aba 1 — Pasta & Inventário 4x4 + Equipar [Q] + Bancada
var _inv_grid: GridContainer = null
var _inv_filter_buttons: Dictionary = {}
var _active_inv_filter: String = "ALL"
var _inv_selected_item_ids: Array[String] = []
var _inv_combine_button: Button = null
var _inv_feedback_label: Label = null
var _workbench_banner: Label = null
var _inv_last_items: Array[Dictionary] = []
var _equipped_pharmakon_id: String = "corrosive_chitin_serum"

# Aba 2 — Mapa 20 Locais + 6 Distritos + Ala Procedural + Confiança Comunitária + Idioma
var _locations_vbox: VBoxContainer = null
var _districts_vbox: VBoxContainer = null
var _trust_vbox: VBoxContainer = null
var _radio_label: Label = null
var _proc_map_vbox: VBoxContainer = null
var _locale_buttons: Dictionary = {}
var _rest_bar_btn: Button = null
var _rest_motel_btn: Button = null
var _exit_dungeon_btn: Button = null
var _map_feedback_label: Label = null
var _last_active_locale: String = LocalizationManager.DEFAULT_LOCALE
var _last_district_lines: Array[String] = []

# Aba 3 — As 12 Vozes (4 colunas + retrato Mercer)
var _voices_header_label: Label = null
var _mercer_portrait_rect: TextureRect = null
var _voices_columns_hbox: HBoxContainer = null
var _last_voices_lines: Array[String] = []


func _ready() -> void:
	name = "DetectiveNotebookUI"
	layer = 16
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	_backdrop = ColorRect.new()
	_backdrop.name = "NotebookBackdrop"
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.06, 0.07, 0.08, 0.72)
	_backdrop.visible = false
	add_child(_backdrop)

	_notebook_frame = PanelContainer.new()
	_notebook_frame.name = "NotebookPaperPanel"
	_notebook_frame.set_anchors_preset(Control.PRESET_CENTER)
	_notebook_frame.offset_left = -490.0
	_notebook_frame.offset_top = -305.0
	_notebook_frame.offset_right = 490.0
	_notebook_frame.offset_bottom = 305.0
	var frame_style: StyleBoxFlat = StyleBoxFlat.new()
	frame_style.bg_color = Color("#E6DEC8")
	frame_style.border_color = Color("#5A3E2B")
	frame_style.set_border_width_all(3)
	frame_style.set_corner_radius_all(4)
	frame_style.content_margin_left = 14.0
	frame_style.content_margin_right = 14.0
	frame_style.content_margin_top = 12.0
	frame_style.content_margin_bottom = 12.0
	_notebook_frame.add_theme_stylebox_override("panel", frame_style)
	_backdrop.add_child(_notebook_frame)

	# Fundo de papel pautado pixel art (ui_notebook_paper.png NEAREST, tileable).
	var layered_root: Control = Control.new()
	layered_root.name = "NotebookLayeredRoot"
	layered_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layered_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_notebook_frame.add_child(layered_root)

	_paper_bg = TextureRect.new()
	_paper_bg.name = "NotebookPaperTexture"
	_paper_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_paper_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_paper_bg.stretch_mode = TextureRect.STRETCH_TILE
	_paper_bg.modulate = Color(1.0, 1.0, 1.0, 0.35)
	_paper_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper_tex: Texture2D = DemoRoomAssets.load_texture(NOTEBOOK_PAPER_PATH)
	if paper_tex != null:
		_paper_bg.texture = paper_tex
	layered_root.add_child(_paper_bg)

	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.name = "NotebookMainVBox"
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.add_theme_constant_override("separation", 8)
	layered_root.add_child(main_vbox)

	# Barra superior com as 4 abas físicas + botão Fechar
	var tabs_row: HBoxContainer = HBoxContainer.new()
	tabs_row.name = "NotebookTabsRow"
	tabs_row.add_theme_constant_override("separation", 6)
	main_vbox.add_child(tabs_row)

	var tab_titles: Array[String] = [
		"[J] Quadro de Dedução",
		"[I] Pasta & Inventário",
		"[M] Mapa & Comunidade",
		"[K] As 12 Vozes",
	]
	for idx: int in range(tab_titles.size()):
		var t_btn: Button = _create_ink_button("NotebookTab_%d" % idx, tab_titles[idx])
		t_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured_idx: int = idx
		t_btn.pressed.connect(func() -> void: select_tab(captured_idx))
		tabs_row.add_child(t_btn)
		_tab_buttons.append(t_btn)

	var close_btn: Button = _create_ink_button("CloseNotebookButton", "[Tab] Fechar")
	close_btn.custom_minimum_size = Vector2(110.0, 32.0)
	close_btn.pressed.connect(func() -> void: notebook_close_requested.emit())
	tabs_row.add_child(close_btn)

	# Contêiner de conteúdo das 4 páginas
	var page_holder: Control = Control.new()
	page_holder.name = "NotebookPagesHolder"
	page_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(page_holder)

	_tab_pages.append(_build_deduction_tab())
	_tab_pages.append(_build_inventory_tab())
	_tab_pages.append(_build_map_tab())
	_tab_pages.append(_build_voices_tab())

	for page: Control in _tab_pages:
		page.set_anchors_preset(Control.PRESET_FULL_RECT)
		page_holder.add_child(page)

	_ui_built = true
	select_tab(Tab.DEDUCTION)


func open_tab(tab_index: int, workbench_mode: bool = false) -> void:
	ensure_ui_built()
	_workbench_mode = workbench_mode
	_workbench_banner.visible = workbench_mode
	_backdrop.visible = true
	select_tab(tab_index)


func close_notebook() -> void:
	ensure_ui_built()
	_backdrop.visible = false
	_workbench_mode = false
	_workbench_banner.visible = false
	_clear_clue_selection()
	_inv_selected_item_ids.clear()
	_deduction_feedback_label.text = ""
	_inv_feedback_label.text = ""
	_map_feedback_label.text = ""


func is_open() -> bool:
	ensure_ui_built()
	return _backdrop.visible


func get_active_tab() -> int:
	return _active_tab


func select_tab(tab_index: int) -> void:
	ensure_ui_built()
	var next_tab: int = clampi(tab_index, Tab.DEDUCTION, Tab.VOICES)
	# Causa raiz (fix): limpa feedbacks transitórios ao alternar abas para evitar mensagens obsoletas.
	if next_tab != _active_tab:
		_deduction_feedback_label.text = ""
		_inv_feedback_label.text = ""
		_map_feedback_label.text = ""
	_active_tab = next_tab
	for i: int in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
		_tab_buttons[i].modulate = Color("#8C2D2D") if i == _active_tab else Color("#1F1D1A")
	tab_changed.emit(_active_tab)


## Registra mancha borrada de álcool/tinta (efeito Letes) na Aba 1.
func record_lethe_smudge(erased_title: String) -> void:
	ensure_ui_built()
	if erased_title.is_empty():
		return
	_lethe_erased_titles.append(erased_title)
	_rebuild_lethe_smudges()


func clear_lethe_smudges() -> void:
	_lethe_erased_titles.clear()
	_rebuild_lethe_smudges()


## Atualiza Aba 0 (Dedução) e Aba 3 (As 12 Vozes).
func update_investigation_and_voices(
	skills: MentalSkills,
	journal: InvestigationJournal,
	sanity: int = 100,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> void:
	ensure_ui_built()
	_rebuild_clues_and_deductions(journal)
	_rebuild_voices_columns(skills, sanity, max_sanity)


## Atualiza Aba 1 (Pasta & Inventário 4x4 + Equipar [Q]).
func update_inventory(
	inventory: InventoryManager,
	equipped_pharmakon_id: String = "corrosive_chitin_serum"
) -> void:
	ensure_ui_built()
	_equipped_pharmakon_id = equipped_pharmakon_id
	_inv_last_items = inventory.get_all_items() if inventory != null else []
	_rebuild_inventory_grid()


## Atualiza Aba 2 (Mapa 20 locais + 6 distritos + Ala Procedural + Confiança Comunitária + Idioma).
func update_world_and_map(
	world_snapshot: Dictionary,
	localization: LocalizationManager,
	dungeon: Dictionary = {},
	current_room_id: String = "",
	visited_rooms: Array[String] = [],
	cleared_rooms: Array[String] = [],
	community_trust: Dictionary = {}
) -> void:
	ensure_ui_built()
	_rebuild_districts_and_radio(world_snapshot, localization)
	_rebuild_community_trust(community_trust)
	_rebuild_procedural_map(dungeon, current_room_id, visited_rooms, cleared_rooms)
	_update_locale_buttons(localization)


func set_deduction_feedback(msg: String) -> void:
	ensure_ui_built()
	_deduction_feedback_label.text = msg


func set_inventory_feedback(msg: String) -> void:
	ensure_ui_built()
	_inv_feedback_label.text = msg


func set_map_feedback(msg: String) -> void:
	ensure_ui_built()
	_map_feedback_label.text = msg


# --- Helpers determinísticos para testes GUT ---

func select_clue_for_deduction(clue_id: String) -> bool:
	ensure_ui_built()
	# Causa raiz (fix): impede seleção/combinação com o Caderno fechado (fail-closed).
	if not is_open() or not _clue_buttons.has(clue_id):
		return false
	_toggle_clue_selection(clue_id)
	return true


func press_combine_clues_button() -> bool:
	ensure_ui_built()
	if not is_open() or _combine_clues_button.disabled:
		return false
	_combine_clues_button.pressed.emit()
	return true


func select_item_for_combine(item_id: String) -> bool:
	ensure_ui_built()
	if not is_open() or item_id.is_empty() or not _has_item_in_snapshot(item_id):
		return false
	if _inv_selected_item_ids.has(item_id):
		_inv_selected_item_ids.erase(item_id)
	else:
		if _inv_selected_item_ids.size() >= 2:
			_inv_selected_item_ids.remove_at(0)
		_inv_selected_item_ids.append(item_id)
	_inv_combine_button.disabled = _inv_selected_item_ids.size() != 2
	return true


func press_combine_items_button() -> bool:
	ensure_ui_built()
	if not is_open() or _inv_combine_button.disabled or _inv_selected_item_ids.size() != 2:
		return false
	combine_items_requested.emit(_inv_selected_item_ids[0], _inv_selected_item_ids[1])
	_inv_selected_item_ids.clear()
	_inv_combine_button.disabled = true
	return true


func press_locale_button(locale_code: String) -> bool:
	ensure_ui_built()
	if not is_open() or not _locale_buttons.has(locale_code):
		return false
	var btn: Button = _locale_buttons[locale_code] as Button
	if btn == null or btn.disabled:
		return false
	btn.pressed.emit()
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
		"open": _backdrop.visible,
		"active_tab": _active_tab,
		"workbench_mode": _workbench_mode,
		"paper_has_texture": _paper_bg.texture != null,
		"paper_filter": _paper_bg.texture_filter,
		"mercer_portrait_has_texture": _mercer_portrait_rect.texture != null,
		"mercer_portrait_filter": _mercer_portrait_rect.texture_filter,
		"selected_clues": _selected_clue_ids.duplicate(),
		"combine_clues_disabled": _combine_clues_button.disabled,
		"deduction_titles": _last_deduction_titles.duplicate(),
		"lethe_smudges": _lethe_erased_titles.duplicate(),
		"deduction_feedback": _deduction_feedback_label.text,
		"inventory_count": _inv_last_items.size(),
		"equipped_pharmakon_id": _equipped_pharmakon_id,
		"inventory_feedback": _inv_feedback_label.text,
		"locations_count": ASHPINE_20_LOCATIONS.size(),
		"district_lines": _last_district_lines.duplicate(),
		"active_locale": _last_active_locale,
		"radio_text": _radio_label.text,
		"rest_bar_disabled": _rest_bar_btn.disabled,
		"rest_motel_disabled": _rest_motel_btn.disabled,
		"map_feedback": _map_feedback_label.text,
		"voices_header": _voices_header_label.text,
		"voices_lines": _last_voices_lines.duplicate(),
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


# --- Construção das 4 Abas ---

func _build_deduction_tab() -> Control:
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.name = "TabDeduction"
	hbox.add_theme_constant_override("separation", 14)

	# Coluna esquerda: Pistas Físicas & Químicas
	var left_col: VBoxContainer = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 6)
	hbox.add_child(left_col)

	left_col.add_child(_create_ink_label("PISTAS COLETADAS (selecione 2 ou 3 para conectar):", Color("#1F1D1A")))
	var clues_scroll: ScrollContainer = ScrollContainer.new()
	clues_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(clues_scroll)

	_clues_vbox = VBoxContainer.new()
	_clues_vbox.name = "NotebookCluesVBox"
	_clues_vbox.add_theme_constant_override("separation", 4)
	clues_scroll.add_child(_clues_vbox)

	# Coluna direita: Mesa de Combinação (barbante #8C2D2D) + Manchas Letes
	var right_col: VBoxContainer = VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 6)
	hbox.add_child(right_col)

	_combine_clues_button = _create_ink_button("NotebookCombineCluesBtn", "Conectar Pistas com Barbante (2–3)")
	_combine_clues_button.disabled = true
	_combine_clues_button.pressed.connect(_on_combine_clues_pressed)
	right_col.add_child(_combine_clues_button)

	_deduction_feedback_label = _create_ink_label("", Color("#8C2D2D"))
	_deduction_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right_col.add_child(_deduction_feedback_label)

	right_col.add_child(_create_ink_label("DEDUÇÕES CONCLUÍDAS (BARBANTE VERMELHO):", Color("#8C2D2D")))
	_deductions_vbox = VBoxContainer.new()
	_deductions_vbox.name = "NotebookDeductionsVBox"
	_deductions_vbox.add_theme_constant_override("separation", 4)
	right_col.add_child(_deductions_vbox)

	right_col.add_child(_create_ink_label("MANCHAS DE ÁLCOOL / LETES:", Color("#2B4F38")))
	_lethe_smudges_vbox = VBoxContainer.new()
	_lethe_smudges_vbox.name = "LetheSmudgesVBox"
	_lethe_smudges_vbox.add_theme_constant_override("separation", 3)
	right_col.add_child(_lethe_smudges_vbox)

	return hbox


func _build_inventory_tab() -> Control:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "TabInventory"
	vbox.add_theme_constant_override("separation", 6)

	_workbench_banner = _create_ink_label("MODO BANCADA DE PHÁRMAKON — Selecione 2 insumos para sintetizar (A + B).", Color("#8C2D2D"))
	_workbench_banner.visible = false
	vbox.add_child(_workbench_banner)

	var filter_row: HBoxContainer = HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	vbox.add_child(filter_row)

	for filter_pair: Array in [
		["ALL", "Todos"],
		["EQUIP", "Equipamentos / Provas"],
		["MATERIAL", "Insumos"],
		["PHARMAKON", "Phármakon & Consumíveis"],
	]:
		var f_id: String = str(filter_pair[0])
		var f_btn: Button = _create_ink_button("InvFilter_" + f_id, str(filter_pair[1]))
		f_btn.pressed.connect(func() -> void:
			_active_inv_filter = f_id
			_rebuild_inventory_grid()
		)
		filter_row.add_child(f_btn)
		_inv_filter_buttons[f_id] = f_btn

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_inv_grid = GridContainer.new()
	_inv_grid.name = "InventoryGrid4x4"
	_inv_grid.columns = 4
	_inv_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_grid.add_theme_constant_override("h_separation", 8)
	_inv_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_inv_grid)

	var footer: HBoxContainer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	vbox.add_child(footer)

	_inv_combine_button = _create_ink_button("NotebookCombineItemsBtn", "Sintetizar 2 Itens Selecionados")
	_inv_combine_button.disabled = true
	_inv_combine_button.pressed.connect(func() -> void: press_combine_items_button())
	footer.add_child(_inv_combine_button)

	_inv_feedback_label = _create_ink_label("", Color("#8C2D2D"))
	_inv_feedback_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.add_child(_inv_feedback_label)

	return vbox


func _build_map_tab() -> Control:
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.name = "TabMap"
	hbox.add_theme_constant_override("separation", 12)

	# Coluna 1: 20 Locais Oficiais de Ashpine
	var left_col: VBoxContainer = VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(280.0, 0.0)
	left_col.add_theme_constant_override("separation", 4)
	hbox.add_child(left_col)

	left_col.add_child(_create_ink_label("MAPA DE ASHPINE (20 LOCAIS):", Color("#1F1D1A")))
	var loc_scroll: ScrollContainer = ScrollContainer.new()
	loc_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(loc_scroll)

	_locations_vbox = VBoxContainer.new()
	_locations_vbox.name = "Ashpine20LocationsVBox"
	_locations_vbox.add_theme_constant_override("separation", 2)
	loc_scroll.add_child(_locations_vbox)
	for loc_entry: Dictionary in ASHPINE_20_LOCATIONS:
		var is_open_demo: bool = bool(loc_entry["demo_open"])
		var suffix: String = " [ABERTO]" if is_open_demo else " [Bloqueado]"
		var lbl: Label = _create_ink_label(
			str(loc_entry["name"]) + suffix,
			Color("#1F1D1A") if is_open_demo else Color(0.35, 0.33, 0.30)
		)
		_locations_vbox.add_child(lbl)

	# Coluna 2: 6 Distritos + Ala Procedural + Rádio AM 91.4
	var mid_col: VBoxContainer = VBoxContainer.new()
	mid_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_col.add_theme_constant_override("separation", 6)
	hbox.add_child(mid_col)

	mid_col.add_child(_create_ink_label("6 DISTRITOS & ESTADO:", Color("#1F1D1A")))
	_districts_vbox = VBoxContainer.new()
	_districts_vbox.name = "NotebookDistrictsVBox"
	_districts_vbox.add_theme_constant_override("separation", 3)
	mid_col.add_child(_districts_vbox)

	_radio_label = _create_ink_label("Rádio AM 91.4: —", Color("#8C2D2D"))
	_radio_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mid_col.add_child(_radio_label)

	mid_col.add_child(_create_ink_label("ALA PROCEDURAL (SE ATIVA):", Color("#2B4F38")))
	_proc_map_vbox = VBoxContainer.new()
	_proc_map_vbox.name = "NotebookProceduralMapVBox"
	_proc_map_vbox.add_theme_constant_override("separation", 3)
	mid_col.add_child(_proc_map_vbox)

	_exit_dungeon_btn = _create_ink_button("NotebookExitDungeonBtn", "Sair da Ala Procedural")
	_exit_dungeon_btn.visible = false
	_exit_dungeon_btn.pressed.connect(func() -> void: enter_or_exit_dungeon_requested.emit())
	mid_col.add_child(_exit_dungeon_btn)

	# Coluna 3: Confiança Comunitária + Descanso Hub + Idioma (5 línguas)
	var right_col: VBoxContainer = VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(265.0, 0.0)
	right_col.add_theme_constant_override("separation", 6)
	hbox.add_child(right_col)

	right_col.add_child(_create_ink_label("CONFIANÇA COMUNITÁRIA:", Color("#1F1D1A")))
	_trust_vbox = VBoxContainer.new()
	_trust_vbox.name = "CommunityTrustVBox"
	_trust_vbox.add_theme_constant_override("separation", 4)
	right_col.add_child(_trust_vbox)

	right_col.add_child(_create_ink_label("DESCANSO NO HUB:", Color("#1F1D1A")))
	_rest_bar_btn = _create_ink_button("NotebookRestBarBtn", "Descansar — Bar Local")
	_rest_bar_btn.pressed.connect(func() -> void: rest_requested.emit(WorldTypes.REST_LOCATION_BAR))
	right_col.add_child(_rest_bar_btn)

	_rest_motel_btn = _create_ink_button("NotebookRestMotelBtn", "Descansar — Pinecrest Motel")
	_rest_motel_btn.pressed.connect(func() -> void: rest_requested.emit(WorldTypes.REST_LOCATION_MOTEL))
	right_col.add_child(_rest_motel_btn)

	right_col.add_child(_create_ink_label("IDIOMA (TEMPO REAL):", Color("#1F1D1A")))
	var lang_row: HBoxContainer = HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 4)
	right_col.add_child(lang_row)
	for code: String in LocalizationManager.SUPPORTED_LOCALES:
		var l_btn: Button = _create_ink_button("NotebookLang_" + code, code)
		var captured_code: String = code
		l_btn.pressed.connect(func() -> void: locale_selected.emit(captured_code))
		lang_row.add_child(l_btn)
		_locale_buttons[code] = l_btn

	_map_feedback_label = _create_ink_label("", Color("#8C2D2D"))
	_map_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right_col.add_child(_map_feedback_label)

	return hbox


func _build_voices_tab() -> Control:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.name = "TabVoices"
	vbox.add_theme_constant_override("separation", 10)

	var top_row: HBoxContainer = HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	vbox.add_child(top_row)

	_mercer_portrait_rect = TextureRect.new()
	_mercer_portrait_rect.name = "MercerVoicesPortrait"
	_mercer_portrait_rect.custom_minimum_size = Vector2(96.0, 96.0)
	_mercer_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mercer_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_mercer_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var mercer_tex: Texture2D = DemoRoomAssets.load_texture(MERCER_PORTRAIT_PATH)
	if mercer_tex != null:
		_mercer_portrait_rect.texture = mercer_tex
	top_row.add_child(_mercer_portrait_rect)

	_voices_header_label = _create_ink_label("JOHN MERCER — AS 12 VOZES (LÚCIDA)", Color("#1F1D1A"))
	_voices_header_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_voices_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(_voices_header_label)

	_voices_columns_hbox = HBoxContainer.new()
	_voices_columns_hbox.name = "Voices4ColumnsHBox"
	_voices_columns_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_voices_columns_hbox.add_theme_constant_override("separation", 10)
	vbox.add_child(_voices_columns_hbox)

	return vbox


# --- Atualizadores internos ---

func _rebuild_clues_and_deductions(journal: InvestigationJournal) -> void:
	_clear_container(_clues_vbox)
	_clear_container(_deductions_vbox)
	_clue_buttons.clear()
	_selected_clue_ids.clear()
	_last_deduction_titles.clear()
	_combine_clues_button.disabled = true

	if journal == null:
		return

	var clues: Array[ClueData] = journal.get_collected_clues()
	if clues.is_empty():
		_clues_vbox.add_child(_create_ink_label("Nenhuma pista coletada ainda.", Color(0.35, 0.33, 0.30)))
	else:
		for clue: ClueData in clues:
			var btn: Button = _create_ink_button("NbClueBtn_" + clue.clue_id, clue.title)
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var cid: String = clue.clue_id
			btn.pressed.connect(func() -> void: _toggle_clue_selection(cid))
			_clues_vbox.add_child(btn)
			_clue_buttons[cid] = btn

	var deds: Array[Dictionary] = journal.get_unlocked_deductions()
	if deds.is_empty():
		_deductions_vbox.add_child(_create_ink_label("Nenhuma dedução fechada.", Color(0.35, 0.33, 0.30)))
	else:
		for d: Dictionary in deds:
			var title: String = str(d.get("title", ""))
			# Causa raiz (fix): InvestigationJournal armazena o texto da dedução em "conclusion" (não "summary").
			var body_text: String = str(d.get("conclusion", d.get("summary", "")))
			_last_deduction_titles.append(title)
			var line_text: String = "● %s — %s" % [title, body_text] if not body_text.is_empty() else "● %s" % title
			var lbl: Label = _create_ink_label(line_text, Color("#8C2D2D"))
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_deductions_vbox.add_child(lbl)

	_rebuild_lethe_smudges()


func _rebuild_lethe_smudges() -> void:
	_clear_container(_lethe_smudges_vbox)
	if _lethe_erased_titles.is_empty():
		_lethe_smudges_vbox.add_child(_create_ink_label("Nenhuma conexão apagada por álcool.", Color(0.35, 0.33, 0.30)))
		return
	for erased: String in _lethe_erased_titles:
		var lbl: Label = _create_ink_label("[MANCHA LETES — BORRADO]: %s" % erased, Color("#2B4F38"))
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lethe_smudges_vbox.add_child(lbl)


func _rebuild_inventory_grid() -> void:
	_clear_container(_inv_grid)
	# Causa raiz (fix): remove da seleção de síntese itens já consumidos/ausentes e ressincroniza o botão.
	var valid_selected: Array[String] = []
	for sel_id: String in _inv_selected_item_ids:
		if _has_item_in_snapshot(sel_id) and not valid_selected.has(sel_id):
			valid_selected.append(sel_id)
	_inv_selected_item_ids = valid_selected
	if _inv_combine_button != null:
		_inv_combine_button.disabled = _inv_selected_item_ids.size() != 2
	var shown_count: int = 0
	for item_dict: Dictionary in _inv_last_items:
		var cat: int = int(item_dict.get("category", DungeonTypes.ItemCategory.CONSUMABLE))
		if not _matches_inv_filter(cat):
			continue
		shown_count += 1
		var item_id: String = str(item_dict.get("item_id", ""))
		var disp: String = str(item_dict.get("display_name", item_id))
		var qty: int = int(item_dict.get("quantity", 1))
		var usable_world: bool = bool(item_dict.get("usable_in_world", false))
		var usable_combat: bool = bool(item_dict.get("usable_in_combat", false))
		var rebound: int = int(item_dict.get("next_turn_ap_rebound", 0))

		var card: PanelContainer = PanelContainer.new()
		var st: StyleBoxFlat = StyleBoxFlat.new()
		st.bg_color = Color("#CBBFA4")
		st.border_color = Color("#8C2D2D") if item_id == _equipped_pharmakon_id else Color("#5A3E2B")
		st.set_border_width_all(2 if item_id == _equipped_pharmakon_id else 1)
		st.content_margin_left = 6.0
		st.content_margin_right = 6.0
		st.content_margin_top = 6.0
		st.content_margin_bottom = 6.0
		card.add_theme_stylebox_override("panel", st)

		var cv: VBoxContainer = VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var name_lbl: Label = _create_ink_label("%s (x%d)" % [disp, qty], Color("#1F1D1A"))
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(name_lbl)

		if rebound > 0 or item_id == "whiskey_flask":
			var cost_text: String = "Colateral: Letes (apaga dedução)" if item_id == "whiskey_flask" else "Colateral: recarga lenta"
			cv.add_child(_create_ink_label(cost_text, Color("#8C2D2D")))

		var btn_row: HBoxContainer = HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 3)
		cv.add_child(btn_row)

		var sel_btn: Button = _create_ink_button("InvSel_" + item_id, "Sint.")
		sel_btn.pressed.connect(func() -> void: select_item_for_combine(item_id))
		btn_row.add_child(sel_btn)

		if usable_world:
			var use_btn: Button = _create_ink_button("InvUse_" + item_id, "Usar")
			use_btn.pressed.connect(func() -> void: use_item_requested.emit(item_id))
			btn_row.add_child(use_btn)

		if usable_combat:
			var eq_text: String = "[Q] Ativo" if item_id == _equipped_pharmakon_id else "Equipar [Q]"
			var eq_btn: Button = _create_ink_button("InvEquipQ_" + item_id, eq_text)
			eq_btn.pressed.connect(func() -> void: equip_pharmakon_requested.emit(item_id))
			btn_row.add_child(eq_btn)

		_inv_grid.add_child(card)

	if shown_count == 0:
		_inv_grid.add_child(_create_ink_label("Pasta vazia neste filtro.", Color(0.35, 0.33, 0.30)))


func _rebuild_districts_and_radio(world_snapshot: Dictionary, localization: LocalizationManager) -> void:
	_clear_container(_districts_vbox)
	_last_district_lines.clear()

	var active_d: String = str(world_snapshot.get("active_district_id", WorldTypes.HUB_DISTRICT_ID))
	var district_states: Dictionary = {}
	var raw_districts: Variant = world_snapshot.get("districts", [])
	if raw_districts is Array:
		for item_var: Variant in (raw_districts as Array):
			if item_var is Dictionary:
				var item: Dictionary = item_var as Dictionary
				var did: String = str(item.get("district_id", ""))
				if not did.is_empty():
					district_states[did] = int(item.get("state", WorldTypes.DistrictState.NORMAL))
	elif raw_districts is Dictionary:
		var raw_map: Dictionary = raw_districts as Dictionary
		for k_var: Variant in raw_map.keys():
			district_states[str(k_var)] = int(raw_map[k_var])

	var hub_state: int = int(district_states.get(WorldTypes.HUB_DISTRICT_ID, WorldTypes.DistrictState.NORMAL))
	_rest_bar_btn.disabled = hub_state == WorldTypes.DistrictState.CORRUPTED
	_rest_motel_btn.disabled = false

	var radio_key: String = str(world_snapshot.get("latest_am_bulletin_key", "dlg_radio_night1_intro"))
	var radio_text: String = localization.tr_narrative(radio_key) if localization != null else radio_key
	_radio_label.text = "Rádio AM 91.4: %s" % radio_text

	for d_id: String in WorldTypes.DISTRICT_IDS:
		var st: int = int(district_states.get(d_id, WorldTypes.DistrictState.NORMAL))
		var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[d_id] as Dictionary
		var name_key: String = str(def["name_key"])
		var d_name: String = localization.tr_ui(name_key) if localization != null else d_id
		var st_key: String = WorldTypes.district_state_to_csv_key(st)
		var st_name: String = localization.tr_ui(st_key) if localization != null else st_key
		var marker: String = "* " if d_id == active_d else "  "
		var line: String = "%s%s [%s]" % [marker, d_name, st_name]
		_last_district_lines.append(line)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var d_btn: Button = _create_ink_button("NbDistrict_" + d_id, line)
		d_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var captured_d: String = d_id
		d_btn.pressed.connect(func() -> void: district_selected.emit(captured_d))
		row.add_child(d_btn)

		if st == WorldTypes.DistrictState.CORRUPTED and bool(def["has_procedural_zone"]):
			var wing_btn: Button = _create_ink_button("NbWing_" + d_id, "Ala")
			wing_btn.pressed.connect(func() -> void: enter_corrupted_wing_requested.emit(captured_d))
			row.add_child(wing_btn)
		_districts_vbox.add_child(row)


func _rebuild_community_trust(community_trust: Dictionary) -> void:
	_clear_container(_trust_vbox)
	var entries: Array[Array] = [
		["Pinecrest Motel / Bar (Martha)", int(community_trust.get("bar_motel", WorldStateManager.DEFAULT_COMMUNITY_TRUST))],
		["Clara Kowalski (The Rusty Lantern)", int(community_trust.get("clara", WorldStateManager.DEFAULT_COMMUNITY_TRUST))],
		["Delegacia (Xerife Graves)", int(community_trust.get("precinct", WorldStateManager.DEFAULT_COMMUNITY_TRUST))],
		["Mercearia (Sam Delgado)", int(community_trust.get("general_store", WorldStateManager.DEFAULT_COMMUNITY_TRUST))],
	]
	for entry: Array in entries:
		var val: int = clampi(int(entry[1]), 0, 100)
		_trust_vbox.add_child(_create_ink_label("%s: %d%%" % [str(entry[0]), val], Color("#1F1D1A")))


func _rebuild_procedural_map(
	dungeon: Dictionary,
	current_room_id: String,
	visited_rooms: Array[String],
	cleared_rooms: Array[String]
) -> void:
	_clear_container(_proc_map_vbox)
	var in_dungeon: bool = not dungeon.is_empty() and dungeon.has("rooms")
	_exit_dungeon_btn.visible = in_dungeon
	if not in_dungeon:
		_proc_map_vbox.add_child(_create_ink_label("Nenhuma ala procedural aberta.", Color(0.35, 0.33, 0.30)))
		return

	var rooms: Dictionary = dungeon["rooms"] as Dictionary
	var cur_room: Dictionary = rooms.get(current_room_id, {}) as Dictionary
	# Causa raiz (fix): DungeonGenerator grava as saídas da sala na chave "exits" (não "neighbors");
	# manter fallback preserva compatibilidade sem deixar a ala procedural sem botões de navegação.
	var exits_dict: Dictionary = (
		cur_room.get("exits", {}) as Dictionary
		if cur_room.has("exits")
		else cur_room.get("neighbors", {}) as Dictionary
	)
	if exits_dict.is_empty():
		_proc_map_vbox.add_child(_create_ink_label("Entre na ala procedural para navegar pelas salas.", Color(0.35, 0.33, 0.30)))
		return
	var dir_keys: Array = exits_dict.keys()
	dir_keys.sort()
	for dir_key_var: Variant in dir_keys:
		var target_id: String = str(exits_dict[dir_key_var])
		var visited_tag: String = " [V]" if visited_rooms.has(target_id) else ""
		var cleared_tag: String = " [L]" if cleared_rooms.has(target_id) else ""
		var btn: Button = _create_ink_button(
			"NbProcNav_" + target_id,
			"%s → %s%s%s" % [DungeonTypes.direction_key_to_label(str(dir_key_var)), target_id, visited_tag, cleared_tag]
		)
		btn.pressed.connect(func() -> void: navigate_room_requested.emit(target_id))
		_proc_map_vbox.add_child(btn)


func _update_locale_buttons(localization: LocalizationManager) -> void:
	_last_active_locale = localization.get_locale() if localization != null else LocalizationManager.DEFAULT_LOCALE
	for code: String in _locale_buttons.keys():
		var btn: Button = _locale_buttons[code] as Button
		btn.modulate = Color("#8C2D2D") if code == _last_active_locale else Color("#1F1D1A")


func _rebuild_voices_columns(skills: MentalSkills, sanity: int, max_sanity: int) -> void:
	_clear_container(_voices_columns_hbox)
	_last_voices_lines.clear()

	var is_acteon: bool = SanityRules.are_skills_unreliable(sanity, max_sanity)
	var seal: String = "CONTAMINADA — ACTÉON (< 50%)" if is_acteon else "LÚCIDA (≥ 50%)"
	var penalty: int = MentalSkills.get_sanity_check_penalty(sanity, max_sanity)
	_voices_header_label.text = "JOHN MERCER — AS 12 VOZES | Selo: %s | Penalidade Mental: -%d" % [seal, penalty]
	_voices_header_label.modulate = Color("#2B4F38") if is_acteon else Color("#1F1D1A")

	if skills == null:
		return

	var categories: Array[int] = [
		MentalSkills.Category.INTELLECT,
		MentalSkills.Category.PSYCHE,
		MentalSkills.Category.PHYSIQUE,
		MentalSkills.Category.MOTORICS,
	]
	for cat: int in categories:
		var col: VBoxContainer = VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 6)
		col.add_child(_create_ink_label(MentalSkills.get_category_label(cat).to_upper(), Color("#8C2D2D")))
		for sid: String in MentalSkills.get_skills_in_category(cat):
			var lvl: int = skills.get_skill(sid)
			var status_tag: String = " [ACTÉON]" if is_acteon else " [LÚCIDA]"
			var line: String = "%s: Nv.%d%s" % [MentalSkills.get_skill_label(sid), lvl, status_tag]
			_last_voices_lines.append(line)
			var lbl: Label = _create_ink_label(line, Color("#2B4F38") if is_acteon else Color("#1F1D1A"))
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(lbl)
		_voices_columns_hbox.add_child(col)


func _toggle_clue_selection(clue_id: String) -> void:
	if _selected_clue_ids.has(clue_id):
		_selected_clue_ids.erase(clue_id)
	else:
		if _selected_clue_ids.size() >= 3:
			_selected_clue_ids.remove_at(0)
		_selected_clue_ids.append(clue_id)
	for cid: String in _clue_buttons.keys():
		var btn: Button = _clue_buttons[cid] as Button
		var clean_text: String = btn.text.replace("[X] ", "")
		btn.text = ("[X] " + clean_text) if _selected_clue_ids.has(cid) else clean_text
	_combine_clues_button.disabled = _selected_clue_ids.size() < 2 or _selected_clue_ids.size() > 3


func _on_combine_clues_pressed() -> void:
	if _selected_clue_ids.size() == 2:
		deduction_combine_requested.emit(_selected_clue_ids[0], _selected_clue_ids[1])
		_clear_clue_selection()
	elif _selected_clue_ids.size() == 3:
		deduction_combine_many_requested.emit(_selected_clue_ids.duplicate())
		_clear_clue_selection()


func _clear_clue_selection() -> void:
	_selected_clue_ids.clear()
	for cid: String in _clue_buttons.keys():
		var btn: Button = _clue_buttons[cid] as Button
		if is_instance_valid(btn):
			btn.text = btn.text.replace("[X] ", "")
	if _combine_clues_button != null:
		_combine_clues_button.disabled = true


func _matches_inv_filter(cat: int) -> bool:
	match _active_inv_filter:
		"EQUIP":
			return cat == DungeonTypes.ItemCategory.KEY_ITEM
		"MATERIAL":
			return cat == DungeonTypes.ItemCategory.MATERIAL
		"PHARMAKON":
			return cat == DungeonTypes.ItemCategory.CONSUMABLE or cat == DungeonTypes.ItemCategory.COMBAT_TOOL
		_:
			return true


func _create_ink_label(text_val: String, color_val: Color) -> Label:
	var lbl: Label = Label.new()
	lbl.text = text_val
	lbl.modulate = color_val
	return lbl


func _create_ink_button(btn_name: String, text_val: String) -> Button:
	var btn: Button = Button.new()
	btn.name = btn_name
	btn.text = text_val
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0.0, 28.0)
	return btn


func _has_item_in_snapshot(item_id: String) -> bool:
	for entry: Dictionary in _inv_last_items:
		if str(entry.get("item_id", "")) == item_id and int(entry.get("quantity", 0)) > 0:
			return true
	return false


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
