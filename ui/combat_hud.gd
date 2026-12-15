class_name CombatHUD
extends CanvasLayer

## Camada leve de feedback de combate em tempo real estilo Sulfur (Canon v4 — Issue #10).
##
## Construída 100% via código, SEM barra de AP, SEM botão de turno e SEM botão fixo de debug [C]:
## - Exibe lista discreta dos infectados ativos no encontro (Carapaça, Postura, IA WINDUP/ATORDOADO),
##   banner de VITÓRIA / DERROTA e log curto da última ação tática.
## - 100% dos botões (quando presentes) usam Control.FOCUS_NONE.

signal dismiss_result_requested

var _ui_built: bool = false
var _combat_root: Control = null
var _status_banner_label: Label = null
var _enemies_vbox: VBoxContainer = null
var _log_label: Label = null
var _dismiss_button: Button = null
var _last_enemy_lines: Array[String] = []


func _ready() -> void:
	name = "CombatHUD"
	layer = 12
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	var outer_root: Control = Control.new()
	outer_root.name = "CombatOuterRoot"
	outer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_root)

	_combat_root = Control.new()
	_combat_root.name = "ActiveCombatRoot"
	_combat_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_combat_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.visible = false
	outer_root.add_child(_combat_root)

	# Banner discreto superior central (apenas em combate ativo ou VITÓRIA/DERROTA)
	_status_banner_label = Label.new()
	_status_banner_label.name = "CombatStatusBanner"
	_status_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_banner_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_status_banner_label.offset_top = 14.0
	_status_banner_label.offset_bottom = 42.0
	_status_banner_label.modulate = Color("#E09F3E")
	_status_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.add_child(_status_banner_label)

	# Painel compacto superior direito listando ameaças ativas (sem sobrepor GameHUD)
	var enemy_panel: PanelContainer = _create_styled_panel("EnemyThreatPanel")
	enemy_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	enemy_panel.offset_left = -360.0
	enemy_panel.offset_top = 14.0
	enemy_panel.offset_right = -16.0
	enemy_panel.offset_bottom = 186.0
	enemy_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.add_child(enemy_panel)

	var panel_vbox: VBoxContainer = VBoxContainer.new()
	panel_vbox.add_theme_constant_override("separation", 5)
	panel_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_panel.add_child(panel_vbox)

	_enemies_vbox = VBoxContainer.new()
	_enemies_vbox.name = "EnemiesVBox"
	_enemies_vbox.add_theme_constant_override("separation", 4)
	_enemies_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_vbox.add_child(_enemies_vbox)

	_log_label = Label.new()
	_log_label.name = "CombatLogLabel"
	_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_label.modulate = Color("#E6DEC8")
	_log_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_vbox.add_child(_log_label)

	_dismiss_button = Button.new()
	_dismiss_button.name = "DismissCombatResultButton"
	_dismiss_button.text = "Continuar"
	_dismiss_button.focus_mode = Control.FOCUS_NONE
	_dismiss_button.visible = false
	_dismiss_button.set_anchors_preset(Control.PRESET_CENTER)
	_dismiss_button.offset_left = -90.0
	_dismiss_button.offset_top = 100.0
	_dismiss_button.offset_right = 90.0
	_dismiss_button.offset_bottom = 136.0
	_dismiss_button.pressed.connect(func() -> void: dismiss_result_requested.emit())
	_combat_root.add_child(_dismiss_button)

	_ui_built = true


## Atualiza toda a camada de ameaça/resultado a partir do snapshot tempo real do CombatManager.
func update_from_snapshot(snapshot: Dictionary) -> void:
	ensure_ui_built()
	var state: int = int(snapshot.get("state", CombatTypes.CombatState.INACTIVE))
	var visible_combat: bool = state != CombatTypes.CombatState.INACTIVE
	_combat_root.visible = visible_combat

	if not visible_combat:
		_clear_enemy_list()
		_status_banner_label.text = ""
		_log_label.text = ""
		_dismiss_button.visible = false
		return

	var ammo: int = int(snapshot.get("ammo", CombatManager.DEFAULT_INITIAL_AMMO))
	var max_ammo: int = int(snapshot.get("max_ammo", CombatManager.MAX_CYLINDER_AMMO))
	var slot_label: String = str(snapshot.get("active_slot_label", "Revólver .38"))
	var san_label: String = str(snapshot.get("sanity_state_label", "Lúcido"))

	match state:
		CombatTypes.CombatState.ACTIVE:
			var reloading_tag: String = " | RECARREGANDO..." if bool(snapshot.get("reloading", false)) else ""
			var calm_tag: String = " | [FOCO 15→0]" if bool(snapshot.get("calm_focus_active", false)) else ""
			_status_banner_label.text = "EM PERIGO · %s · .38: %d/%d · %s%s%s" % [
				slot_label, ammo, max_ammo, san_label, reloading_tag, calm_tag
			]
			_status_banner_label.modulate = Color("#E09F3E")
			_dismiss_button.visible = false
		CombatTypes.CombatState.VICTORY:
			_status_banner_label.text = "AMEAÇA NEUTRALIZADA — VITÓRIA"
			_status_banner_label.modulate = Color("#9ED9B6")
			_dismiss_button.text = "Continuar Investigação"
			_dismiss_button.visible = true
		CombatTypes.CombatState.DEFEAT:
			_status_banner_label.text = "VOCÊ CAIU — DERROTA"
			_status_banner_label.modulate = Color("#C94A4A")
			_dismiss_button.text = "Encerrar / Recarregar"
			_dismiss_button.visible = true

	_log_label.text = str(snapshot.get("last_log", ""))
	_rebuild_enemy_list(snapshot.get("enemies", []) as Array)


func are_all_buttons_focus_none() -> bool:
	ensure_ui_built()
	var buttons: Array[Node] = find_children("*", "Button", true, false)
	for node: Node in buttons:
		var btn: Button = node as Button
		if btn != null and btn.focus_mode != Control.FOCUS_NONE:
			return false
	return true


func get_displayed_combat_state() -> Dictionary:
	ensure_ui_built()
	return {
		"combat_visible": _combat_root.visible,
		"banner_text": _status_banner_label.text,
		"log_text": _log_label.text,
		"enemy_lines": _last_enemy_lines.duplicate(),
		"dismiss_visible": _dismiss_button.visible,
		"has_ap_or_turn_ui": false,
		"all_buttons_focus_none": are_all_buttons_focus_none(),
	}


func _clear_enemy_list() -> void:
	for child: Node in _enemies_vbox.get_children():
		_enemies_vbox.remove_child(child)
		child.queue_free()
	_last_enemy_lines.clear()


func _rebuild_enemy_list(enemies: Array) -> void:
	_clear_enemy_list()

	var header: Label = Label.new()
	header.text = "INFECTADOS (%d)" % enemies.size()
	header.modulate = Color("#E09F3E")
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemies_vbox.add_child(header)

	for item: Variant in enemies:
		if not (item is Dictionary):
			continue
		var enemy_dict: Dictionary = item as Dictionary
		var alive: bool = bool(enemy_dict.get("alive", false))
		var status: String = (
			"%d/%d HP | %s" % [
				int(enemy_dict.get("hp", 0)),
				int(enemy_dict.get("max_hp", 1)),
				str(enemy_dict.get("ai_state_label", "")),
			]
			if alive
			else "ABATIDO"
		)
		var carapace_text: String = str(enemy_dict.get("carapace_label", "Leve"))
		var flags: Array[String] = []
		if bool(enemy_dict.get("exposed", false)):
			flags.append("EXPOSTO")
		if bool(enemy_dict.get("stunned", false)):
			flags.append("ATORDOADO")
		if bool(enemy_dict.get("disoriented", false)):
			flags.append("DESORIENTADO")
		if bool(enemy_dict.get("specimen_extracted", false)):
			flags.append("EXTRAÍDO")
		var flags_str: String = (" [" + ", ".join(PackedStringArray(flags)) + "]") if not flags.is_empty() else ""

		var line: String = "%s | %s | %s%s" % [
			str(enemy_dict.get("display_name", "Infectado")),
			status,
			carapace_text,
			flags_str,
		]
		_last_enemy_lines.append(line)

		var lbl: Label = Label.new()
		lbl.text = line
		lbl.modulate = Color("#E6DEC8") if alive else Color(0.55, 0.55, 0.58)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_enemies_vbox.add_child(lbl)


func _create_styled_panel(panel_name: String) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#14171A")
	style.bg_color.a = 0.88
	style.border_color = Color("#8C2D2D")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", style)
	return panel
