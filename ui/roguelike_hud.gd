class_name RoguelikeHUD
extends CanvasLayer

## Interface de Inventário Persistente e Mapa Procedural Metroidvania (Ciclo 4).
##
## Princípios REA + Hardening pós-Ciclo 3:
## - Construída 100% via código e independente de GameHUD, CombatHUD e InvestigationHUD.
## - Todos os botões usam focus_mode = Control.FOCUS_NONE (21e587f).
## - Ao fechar modais, limpa seleções, feedback e widgets obsoletos (7bec73c).

signal inventory_toggle_requested
signal map_toggle_requested
signal use_item_requested(item_id: String)
signal combine_items_requested(item_a_id: String, item_b_id: String)
signal enter_or_exit_dungeon_requested
signal navigate_room_requested(target_room_id: String)

var _ui_built: bool = false
var _inventory_toggle_btn: Button = null
var _map_toggle_btn: Button = null

# Painel de Inventário
var _inventory_panel: PanelContainer = null
var _items_vbox: VBoxContainer = null
var _combine_items_btn: Button = null
var _inventory_feedback_label: Label = null
var _item_select_buttons: Dictionary = {} # item_id -> Button
var _item_use_buttons: Dictionary = {} # item_id -> Button
var _selected_item_ids: Array[String] = []

# Painel de Mapa Metroidvania
var _map_panel: PanelContainer = null
var _map_header_label: Label = null
var _map_rooms_vbox: VBoxContainer = null
var _map_exits_hbox: HBoxContainer = null
var _dungeon_mode_btn: Button = null
var _map_feedback_label: Label = null
var _exit_buttons: Dictionary = {} # dir_key -> Button
var _last_map_lines: Array[String] = []


func _ready() -> void:
	name = "RoguelikeHUD"
	layer = 15
	ensure_ui_built()


## Constrói os painéis de Inventário e Mapa via código (idempotente).
func ensure_ui_built() -> void:
	if _ui_built:
		return

	var outer_root: Control = Control.new()
	outer_root.name = "RoguelikeOuterRoot"
	outer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_root)

	# Botões no topo-direito, à esquerda de [J] Diário & Skills (sem sobreposição).
	_inventory_toggle_btn = _create_button("InventoryToggleButton", "[I] Inventário")
	_inventory_toggle_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_inventory_toggle_btn.offset_left = -576.0
	_inventory_toggle_btn.offset_top = 16.0
	_inventory_toggle_btn.offset_right = -436.0
	_inventory_toggle_btn.offset_bottom = 50.0
	_inventory_toggle_btn.pressed.connect(func() -> void: inventory_toggle_requested.emit())
	outer_root.add_child(_inventory_toggle_btn)

	_map_toggle_btn = _create_button("MapToggleButton", "[M] Mapa")
	_map_toggle_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_map_toggle_btn.offset_left = -700.0
	_map_toggle_btn.offset_top = 16.0
	_map_toggle_btn.offset_right = -588.0
	_map_toggle_btn.offset_bottom = 50.0
	_map_toggle_btn.pressed.connect(func() -> void: map_toggle_requested.emit())
	outer_root.add_child(_map_toggle_btn)

	# 1) Painel de Inventário (centralizado)
	_inventory_panel = _create_panel("InventoryPanel")
	_inventory_panel.set_anchors_preset(Control.PRESET_CENTER)
	_inventory_panel.offset_left = -420.0
	_inventory_panel.offset_top = -230.0
	_inventory_panel.offset_right = 420.0
	_inventory_panel.offset_bottom = 230.0
	_inventory_panel.visible = false
	outer_root.add_child(_inventory_panel)

	var inv_vbox: VBoxContainer = VBoxContainer.new()
	inv_vbox.add_theme_constant_override("separation", 8)
	_inventory_panel.add_child(inv_vbox)

	var inv_header: HBoxContainer = HBoxContainer.new()
	inv_vbox.add_child(inv_header)

	var inv_title: Label = Label.new()
	inv_title.text = "INVENTÁRIO PERSISTENTE (clique em Usar ou selecione 2 para Combinar)"
	inv_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_title.modulate = Color(0.84, 0.92, 0.72)
	inv_header.add_child(inv_title)

	var close_inv_btn: Button = _create_button("CloseInventoryButton", "[I] Fechar")
	close_inv_btn.pressed.connect(func() -> void: inventory_toggle_requested.emit())
	inv_header.add_child(close_inv_btn)

	var items_scroll: ScrollContainer = ScrollContainer.new()
	items_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	items_scroll.custom_minimum_size = Vector2(780.0, 280.0)
	inv_vbox.add_child(items_scroll)

	_items_vbox = VBoxContainer.new()
	_items_vbox.name = "ItemsVBox"
	_items_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_vbox.add_theme_constant_override("separation", 6)
	items_scroll.add_child(_items_vbox)

	_combine_items_btn = _create_button("CombineItemsButton", "Combinar 2 Itens Selecionados")
	_combine_items_btn.disabled = true
	_combine_items_btn.pressed.connect(_on_combine_pressed)
	inv_vbox.add_child(_combine_items_btn)

	_inventory_feedback_label = Label.new()
	_inventory_feedback_label.name = "InventoryFeedbackLabel"
	_inventory_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inventory_feedback_label.modulate = Color(0.95, 0.85, 0.52)
	inv_vbox.add_child(_inventory_feedback_label)

	# 2) Painel de Mapa Metroidvania (centralizado)
	_map_panel = _create_panel("MapPanel")
	_map_panel.set_anchors_preset(Control.PRESET_CENTER)
	_map_panel.offset_left = -400.0
	_map_panel.offset_top = -230.0
	_map_panel.offset_right = 400.0
	_map_panel.offset_bottom = 230.0
	_map_panel.visible = false
	outer_root.add_child(_map_panel)

	var map_vbox: VBoxContainer = VBoxContainer.new()
	map_vbox.add_theme_constant_override("separation", 10)
	_map_panel.add_child(map_vbox)

	var map_header_row: HBoxContainer = HBoxContainer.new()
	map_vbox.add_child(map_header_row)

	_map_header_label = Label.new()
	_map_header_label.text = "MAPA PROCEDURAL METROIDVANIA"
	_map_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_header_label.modulate = Color(0.72, 0.86, 0.98)
	map_header_row.add_child(_map_header_label)

	var close_map_btn: Button = _create_button("CloseMapButton", "[M] Fechar")
	close_map_btn.pressed.connect(func() -> void: map_toggle_requested.emit())
	map_header_row.add_child(close_map_btn)

	_dungeon_mode_btn = _create_button("ToggleDungeonModeButton", "Entrar na Masmorra Procedural")
	_dungeon_mode_btn.pressed.connect(func() -> void: enter_or_exit_dungeon_requested.emit())
	map_vbox.add_child(_dungeon_mode_btn)

	var rooms_scroll: ScrollContainer = ScrollContainer.new()
	rooms_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rooms_scroll.custom_minimum_size = Vector2(740.0, 220.0)
	map_vbox.add_child(rooms_scroll)

	_map_rooms_vbox = VBoxContainer.new()
	_map_rooms_vbox.name = "MapRoomsVBox"
	_map_rooms_vbox.add_theme_constant_override("separation", 4)
	rooms_scroll.add_child(_map_rooms_vbox)

	var exits_lbl: Label = Label.new()
	exits_lbl.text = "SAÍDAS CONECTADAS DA SALA ATUAL:"
	map_vbox.add_child(exits_lbl)

	_map_exits_hbox = HBoxContainer.new()
	_map_exits_hbox.name = "MapExitsHBox"
	_map_exits_hbox.add_theme_constant_override("separation", 8)
	map_vbox.add_child(_map_exits_hbox)

	_map_feedback_label = Label.new()
	_map_feedback_label.name = "MapFeedbackLabel"
	_map_feedback_label.modulate = Color(0.95, 0.85, 0.52)
	map_vbox.add_child(_map_feedback_label)

	_ui_built = true


## Define visibilidade do painel de Inventário, limpando seleções/feedback ao fechar (7bec73c).
func set_inventory_visible(is_visible: bool) -> void:
	ensure_ui_built()
	_inventory_panel.visible = is_visible
	if is_visible:
		_map_panel.visible = false
		# Causa raiz (fix): alternar direto do Mapa para o Inventário deve limpar feedback obsoleto do Mapa.
		_map_feedback_label.text = ""
	else:
		_clear_inventory_transient_state()


## Define visibilidade do painel de Mapa, limpando feedback ao fechar (7bec73c).
func set_map_visible(is_visible: bool) -> void:
	ensure_ui_built()
	_map_panel.visible = is_visible
	if is_visible:
		_inventory_panel.visible = false
		_clear_inventory_transient_state()
	else:
		_map_feedback_label.text = ""


## Atualiza a lista de itens do Inventário a partir do InventoryManager.
func update_inventory(inventory: InventoryManager, in_combat: bool = false) -> void:
	ensure_ui_built()
	_clear_container(_items_vbox)
	_item_select_buttons.clear()
	_item_use_buttons.clear()
	_selected_item_ids.clear()

	if inventory == null:
		_update_combine_state()
		return

	var items: Array[Dictionary] = inventory.get_all_items()
	if items.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "(Inventário vazio. Colete baús nas salas procedurais.)"
		empty_lbl.modulate = Color(0.70, 0.72, 0.76)
		_items_vbox.add_child(empty_lbl)
		_update_combine_state()
		return

	for item_dict: Dictionary in items:
		var item_id: String = str(item_dict["item_id"])
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_items_vbox.add_child(row)

		var select_btn: Button = _create_button(
			"SelectItem_" + item_id,
			"[ ] %s (x%d) [%s] — %s" % [
				str(item_dict["display_name"]),
				int(item_dict["quantity"]),
				str(item_dict["category_label"]),
				str(item_dict["description"]),
			]
		)
		select_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var captured_id: String = item_id
		select_btn.pressed.connect(func() -> void: _toggle_item_selection(captured_id))
		row.add_child(select_btn)
		_item_select_buttons[item_id] = select_btn

		var can_use: bool = (
			bool(item_dict["usable_in_combat"])
			if in_combat
			else bool(item_dict["usable_in_world"])
		)
		var use_btn: Button = _create_button("UseItem_" + item_id, "Usar")
		use_btn.custom_minimum_size = Vector2(90.0, 0.0)
		use_btn.disabled = not can_use
		use_btn.pressed.connect(func() -> void: use_item_requested.emit(captured_id))
		row.add_child(use_btn)
		_item_use_buttons[item_id] = use_btn

	_update_combine_state()


## Atualiza o painel de Mapa com o grafo procedural, sala atual e saídas navegáveis.
func update_map(
	dungeon: Dictionary,
	current_scene_id: String,
	visited_rooms: Array[String],
	looted_rooms: Array[String]
) -> void:
	ensure_ui_built()
	_clear_container(_map_rooms_vbox)
	_clear_container(_map_exits_hbox)
	_exit_buttons.clear()
	_last_map_lines.clear()

	var in_dungeon: bool = DungeonTypes.is_procedural_room_id(current_scene_id)
	_dungeon_mode_btn.text = (
		"Voltar para Sala Fixa (test_room)"
		if in_dungeon
		else "Entrar na Masmorra Procedural"
	)

	if dungeon.is_empty() or not dungeon.has("rooms"):
		_map_header_label.text = "MAPA PROCEDURAL (Nenhuma masmorra ativa)"
		var hint: Label = Label.new()
		hint.text = "Clique em 'Entrar na Masmorra Procedural' para gerar salas conectadas por seed."
		_map_rooms_vbox.add_child(hint)
		return

	var seed_val: int = int(dungeon.get("seed", 0))
	var rooms: Dictionary = dungeon["rooms"] as Dictionary
	var ordered: Array = dungeon.get("ordered_room_ids", []) as Array
	_map_header_label.text = "MAPA PROCEDURAL | Seed: %d | Salas: %d | Atual: %s" % [
		seed_val,
		rooms.size(),
		current_scene_id,
	]

	for rid_var: Variant in ordered:
		var rid: String = str(rid_var)
		var room: Dictionary = rooms[rid] as Dictionary
		var pos: Vector2i = room["grid_pos"] as Vector2i
		var rtype_label: String = DungeonTypes.room_type_to_label(int(room["room_type"]))
		var marker: String = ">> " if rid == current_scene_id else "   "
		var status_tags: Array[String] = []
		if visited_rooms.has(rid):
			status_tags.append("Visitada")
		if looted_rooms.has(rid):
			status_tags.append("Saqueada")
		var status_str: String = (" | " + ", ".join(PackedStringArray(status_tags))) if not status_tags.is_empty() else ""
		var exits: Dictionary = room.get("exits", {}) as Dictionary
		var exit_dirs: Array[String] = []
		for dir_key: String in DungeonTypes.DIRECTION_KEYS:
			if exits.has(dir_key):
				exit_dirs.append(DungeonTypes.direction_key_to_label(dir_key))

		var line: String = "%s%s (%d,%d) [%s] Saídas: %s%s" % [
			marker,
			rid,
			pos.x,
			pos.y,
			rtype_label,
			", ".join(PackedStringArray(exit_dirs)),
			status_str,
		]
		_last_map_lines.append(line)
		var lbl: Label = Label.new()
		lbl.text = line
		lbl.modulate = Color(1.0, 0.92, 0.52) if rid == current_scene_id else Color(0.86, 0.90, 0.94)
		_map_rooms_vbox.add_child(lbl)

	# Botões direcionais para navegar a partir da sala procedural atual.
	if in_dungeon and rooms.has(current_scene_id):
		var cur_exits: Dictionary = (rooms[current_scene_id] as Dictionary).get("exits", {}) as Dictionary
		for dir_key: String in DungeonTypes.DIRECTION_KEYS:
			if not cur_exits.has(dir_key):
				continue
			var target_id: String = str(cur_exits[dir_key])
			var btn: Button = _create_button(
				"ExitBtn_" + dir_key,
				"Ir %s (%s)" % [DungeonTypes.direction_key_to_label(dir_key), target_id]
			)
			var captured_target: String = target_id
			btn.pressed.connect(func() -> void: navigate_room_requested.emit(captured_target))
			_map_exits_hbox.add_child(btn)
			_exit_buttons[dir_key] = btn


func set_inventory_feedback(message: String) -> void:
	ensure_ui_built()
	_inventory_feedback_label.text = message


func set_map_feedback(message: String) -> void:
	ensure_ui_built()
	_map_feedback_label.text = message


func is_modal_open() -> bool:
	ensure_ui_built()
	return _inventory_panel.visible or _map_panel.visible


func close_all_modals() -> void:
	ensure_ui_built()
	_inventory_panel.visible = false
	_map_panel.visible = false
	_clear_inventory_transient_state()
	_map_feedback_label.text = ""


func get_displayed_state() -> Dictionary:
	ensure_ui_built()
	return {
		"inventory_visible": _inventory_panel.visible,
		"map_visible": _map_panel.visible,
		"modal_open": is_modal_open(),
		"selected_items": _selected_item_ids.duplicate(),
		"combine_disabled": _combine_items_btn.disabled,
		"inventory_feedback": _inventory_feedback_label.text,
		"map_header": _map_header_label.text,
		"map_lines": _last_map_lines.duplicate(),
		"exit_directions": _exit_buttons.keys(),
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


func select_item_for_combine(item_id: String) -> bool:
	ensure_ui_built()
	# Causa raiz (fix): bloqueia ações de inventário/mapa quando o respectivo modal está fechado.
	if not _inventory_panel.visible or not _item_select_buttons.has(item_id):
		return false
	_toggle_item_selection(item_id)
	return true


func press_combine_items_button() -> bool:
	ensure_ui_built()
	if not _inventory_panel.visible or _combine_items_btn.disabled:
		return false
	_combine_items_btn.pressed.emit()
	return true


func press_use_item_button(item_id: String) -> bool:
	ensure_ui_built()
	if not _inventory_panel.visible or not _item_use_buttons.has(item_id):
		return false
	var btn: Button = _item_use_buttons[item_id] as Button
	if btn.disabled:
		return false
	btn.pressed.emit()
	return true


func press_exit_button(dir_key: String) -> bool:
	ensure_ui_built()
	if not _map_panel.visible or not _exit_buttons.has(dir_key):
		return false
	(_exit_buttons[dir_key] as Button).pressed.emit()
	return true


func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	var buttons: Array[Node] = find_children("*", "Button", true, false)
	for node: Node in buttons:
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


func _toggle_item_selection(item_id: String) -> void:
	if _selected_item_ids.has(item_id):
		_selected_item_ids.erase(item_id)
	else:
		if _selected_item_ids.size() >= 2:
			_selected_item_ids.pop_front()
		_selected_item_ids.append(item_id)

	for id_key: Variant in _item_select_buttons.keys():
		var btn: Button = _item_select_buttons[id_key] as Button
		var selected: bool = _selected_item_ids.has(str(id_key))
		if btn.text.begins_with("[X] ") or btn.text.begins_with("[ ] "):
			btn.text = ("[X] " if selected else "[ ] ") + btn.text.substr(4)

	_update_combine_state()


func _update_combine_state() -> void:
	if _combine_items_btn != null:
		_combine_items_btn.disabled = _selected_item_ids.size() != 2


func _clear_inventory_transient_state() -> void:
	_selected_item_ids.clear()
	_inventory_feedback_label.text = ""
	for id_key: Variant in _item_select_buttons.keys():
		var btn: Button = _item_select_buttons[id_key] as Button
		if is_instance_valid(btn) and btn.text.begins_with("[X] "):
			btn.text = "[ ] " + btn.text.substr(4)
	_update_combine_state()


func _on_combine_pressed() -> void:
	if _selected_item_ids.size() != 2:
		return
	combine_items_requested.emit(_selected_item_ids[0], _selected_item_ids[1])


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
	style.bg_color = Color(0.07, 0.08, 0.11, 0.92)
	style.border_color = Color(0.38, 0.50, 0.40, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()
