class_name CombatHUD
extends CanvasLayer

## Camada de interface dedicada ao combate 1vN (Ciclo 2), construída 100% via código.
##
## Princípio REA: camada independente do GameHUD (preserva todos os contratos do Ciclo 1).
## Exibe estado do turno, lista dos N inimigos com fraquezas, indicador de mira FPS
## (ponto fraco vs corpo), barra de cartas/ações clicáveis (mouse/touch) e log da última ação.

signal card_button_pressed(slot_index: int)
signal end_turn_button_pressed
signal toggle_combat_button_pressed

var _ui_built: bool = false
var _combat_root: Control = null
var _turn_label: Label = null
var _aim_indicator_label: Label = null
var _enemies_vbox: VBoxContainer = null
var _cards_hbox: HBoxContainer = null
var _end_turn_button: Button = null
var _log_label: Label = null
var _toggle_button: Button = null

var _card_buttons: Array[Button] = []
var _last_enemy_lines: Array[String] = []


func _ready() -> void:
	name = "CombatHUD"
	layer = 12
	ensure_ui_built()


## Constrói toda a interface de combate via código (idempotente).
func ensure_ui_built() -> void:
	if _ui_built:
		return

	var outer_root: Control = Control.new()
	outer_root.name = "CombatOuterRoot"
	outer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(outer_root)

	# Botão sempre acessível no topo-direito para iniciar/encerrar o encontro de teste (útil em mobile/touch).
	_toggle_button = Button.new()
	_toggle_button.name = "ToggleCombatButton"
	_toggle_button.text = "[C] Testar Combate 1v2"
	# Causa raiz (fix): desabilita foco de teclado para não sequestrar Espaço (ui_accept) e Tab (ui_focus_next).
	_toggle_button.focus_mode = Control.FOCUS_NONE
	_toggle_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toggle_button.offset_left = -220.0
	_toggle_button.offset_top = 16.0
	_toggle_button.offset_right = -16.0
	_toggle_button.offset_bottom = 50.0
	_toggle_button.pressed.connect(func() -> void: toggle_combat_button_pressed.emit())
	outer_root.add_child(_toggle_button)

	# Contêiner visível apenas quando há combate ativo ou recém-finalizado.
	_combat_root = Control.new()
	_combat_root.name = "ActiveCombatRoot"
	_combat_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_combat_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.visible = false
	outer_root.add_child(_combat_root)

	# Banner superior central com turno atual e penalidade de sanidade.
	_turn_label = Label.new()
	_turn_label.name = "TurnLabel"
	_turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_turn_label.offset_top = 16.0
	_turn_label.offset_bottom = 44.0
	_turn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.add_child(_turn_label)

	# Indicador abaixo da mira central para feedback instantâneo de ponto fraco FPS.
	_aim_indicator_label = Label.new()
	_aim_indicator_label.name = "AimIndicatorLabel"
	_aim_indicator_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aim_indicator_label.set_anchors_preset(Control.PRESET_CENTER)
	_aim_indicator_label.offset_left = -160.0
	_aim_indicator_label.offset_top = 14.0
	_aim_indicator_label.offset_right = 160.0
	_aim_indicator_label.offset_bottom = 42.0
	_aim_indicator_label.text = "[SEM ALVO]"
	_aim_indicator_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.add_child(_aim_indicator_label)

	# Painel superior direito (abaixo do botão toggle) listando todos os inimigos do encontro 1vN.
	var enemy_panel: PanelContainer = _create_styled_panel("EnemyListPanel")
	enemy_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	enemy_panel.offset_left = -380.0
	enemy_panel.offset_top = 60.0
	enemy_panel.offset_right = -16.0
	enemy_panel.offset_bottom = 240.0
	enemy_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combat_root.add_child(enemy_panel)

	_enemies_vbox = VBoxContainer.new()
	_enemies_vbox.name = "EnemiesVBox"
	_enemies_vbox.add_theme_constant_override("separation", 6)
	_enemies_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_panel.add_child(_enemies_vbox)

	# Painel inferior central com log da ação + barra de equipamentos analógicos + Passar Turno.
	var action_panel: PanelContainer = _create_styled_panel("ActionBarPanel")
	action_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	action_panel.offset_left = 16.0
	action_panel.offset_top = -148.0
	action_panel.offset_right = -16.0
	action_panel.offset_bottom = -46.0
	_combat_root.add_child(action_panel)

	var action_vbox: VBoxContainer = VBoxContainer.new()
	action_vbox.name = "ActionVBox"
	action_vbox.add_theme_constant_override("separation", 8)
	action_panel.add_child(action_vbox)

	_log_label = Label.new()
	_log_label.name = "CombatLogLabel"
	_log_label.text = "Combate pronto."
	action_vbox.add_child(_log_label)

	var controls_row: HBoxContainer = HBoxContainer.new()
	controls_row.name = "ControlsRow"
	controls_row.add_theme_constant_override("separation", 8)
	action_vbox.add_child(controls_row)

	_cards_hbox = HBoxContainer.new()
	_cards_hbox.name = "CardsHBox"
	_cards_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_hbox.add_theme_constant_override("separation", 6)
	controls_row.add_child(_cards_hbox)

	_end_turn_button = Button.new()
	_end_turn_button.name = "EndTurnButton"
	_end_turn_button.text = "[Espaço] Passar Turno"
	# Causa raiz (fix): evita retenção de foco de teclado após clique no botão.
	_end_turn_button.focus_mode = Control.FOCUS_NONE
	_end_turn_button.custom_minimum_size = Vector2(170.0, 42.0)
	_end_turn_button.pressed.connect(func() -> void: end_turn_button_pressed.emit())
	controls_row.add_child(_end_turn_button)

	_ui_built = true


## Atualiza toda a UI de combate a partir do snapshot produzido pelo CombatManager.
func update_from_snapshot(snapshot: Dictionary) -> void:
	ensure_ui_built()

	var state: int = int(snapshot.get("state", CombatTypes.CombatState.INACTIVE))
	var visible_combat: bool = state != CombatTypes.CombatState.INACTIVE
	_combat_root.visible = visible_combat
	_toggle_button.text = "[C] Sair do Combate" if visible_combat else "[C] Testar Combate 1v2"

	if not visible_combat:
		# Causa raiz (fix): limpa indicador de mira, turno, log, botões e lista de inimigos ao sair do combate para não reter estado obsoleto.
		for child: Node in _enemies_vbox.get_children():
			_enemies_vbox.remove_child(child)
			child.queue_free()
		_last_enemy_lines.clear()
		for child: Node in _cards_hbox.get_children():
			_cards_hbox.remove_child(child)
			child.queue_free()
		_card_buttons.clear()
		_turn_label.text = ""
		_log_label.text = ""
		_end_turn_button.disabled = true
		update_aim_indicator({})
		return

	var turn_num: int = int(snapshot.get("turn_number", 1))
	var eff_ap: int = int(snapshot.get("effective_max_ap", PlayerStats.DEFAULT_MAX_AP))
	var ammo: int = int(snapshot.get("ammo", CombatManager.MAX_CYLINDER_AMMO))
	var max_ammo: int = int(snapshot.get("max_ammo", CombatManager.MAX_CYLINDER_AMMO))
	var steady: bool = bool(snapshot.get("steady_aim_active", false))
	var tremor: bool = bool(snapshot.get("has_aim_tremor", false))
	var san_label: String = str(snapshot.get("sanity_state_label", "Lúcido"))

	var aim_tag: String = ""
	if steady:
		aim_tag = " | [MIRA FIRME]"
	elif tremor:
		aim_tag = " | [TREMOR ACTÉON]"

	match state:
		CombatTypes.CombatState.PLAYER_TURN:
			_turn_label.text = "SEU TURNO #%d | AP Máx: %d | .38: %d/%d | %s%s" % [
				turn_num, eff_ap, ammo, max_ammo, san_label, aim_tag
			]
		CombatTypes.CombatState.ENEMY_TURN:
			_turn_label.text = "TURNO DOS INFECTADOS #%d" % turn_num
		CombatTypes.CombatState.VICTORY:
			_turn_label.text = "VITÓRIA! (Pressione C para encerrar)"
			# Causa raiz (fix): em VICTORY/DEFEAT o raycast em _physics_process para; limpa o rótulo para não congelar alvo morto.
			update_aim_indicator({})
		CombatTypes.CombatState.DEFEAT:
			_turn_label.text = "DERROTA! (Pressione C para reiniciar)"
			update_aim_indicator({})

	_log_label.text = str(snapshot.get("last_log", ""))
	_rebuild_enemy_list(snapshot.get("enemies", []) as Array)
	_rebuild_card_buttons(
		snapshot.get("deck", []) as Array,
		state == CombatTypes.CombatState.PLAYER_TURN
	)
	_end_turn_button.disabled = state != CombatTypes.CombatState.PLAYER_TURN


## Atualiza o indicador visual da mira FPS com base no resultado de FpsAimCaster.
func update_aim_indicator(aim_result: Dictionary) -> void:
	ensure_ui_built()
	var hit: bool = bool(aim_result.get("hit", false))
	if not hit:
		_aim_indicator_label.text = "[SEM ALVO]"
		_aim_indicator_label.modulate = Color(0.82, 0.84, 0.88)
		return

	var is_weak: bool = bool(aim_result.get("is_weak_point", false))
	var target_id: String = str(aim_result.get("enemy_id", ""))
	if is_weak:
		_aim_indicator_label.text = "[PONTO FRACO / EXPOSTO 2x] %s" % target_id
		_aim_indicator_label.modulate = Color(1.0, 0.65, 0.2)
	else:
		_aim_indicator_label.text = "[ALVO] %s" % target_id
		_aim_indicator_label.modulate = Color(0.95, 0.95, 0.95)


## Expõe o estado visual atual para inspeção limpa nos testes do GUT.
func get_displayed_combat_state() -> Dictionary:
	ensure_ui_built()
	return {
		"combat_visible": _combat_root.visible,
		"turn_text": _turn_label.text,
		"aim_text": _aim_indicator_label.text,
		"log_text": _log_label.text,
		"enemy_lines": _last_enemy_lines.duplicate(),
		"card_button_count": _card_buttons.size(),
		"end_turn_disabled": _end_turn_button.disabled,
	}


## Permite acionar o clique de um botão de equipamento em testes sem simular coordenadas de janela.
func press_card_button(slot_index: int) -> bool:
	ensure_ui_built()
	if slot_index < 0 or slot_index >= _card_buttons.size():
		return false
	if _card_buttons[slot_index].disabled:
		return false
	_card_buttons[slot_index].pressed.emit()
	return true


## Permite acionar o botão Passar Turno em testes automatizados.
func press_end_turn_button() -> bool:
	ensure_ui_built()
	if _end_turn_button.disabled:
		return false
	_end_turn_button.pressed.emit()
	return true


func _rebuild_enemy_list(enemies: Array) -> void:
	for child: Node in _enemies_vbox.get_children():
		_enemies_vbox.remove_child(child)
		child.queue_free()
	_last_enemy_lines.clear()

	var header: Label = Label.new()
	header.text = "INFECTADOS (%d)" % enemies.size()
	_enemies_vbox.add_child(header)

	for item: Variant in enemies:
		if not (item is Dictionary):
			continue
		var enemy_dict: Dictionary = item as Dictionary
		var alive: bool = bool(enemy_dict["alive"])
		var status: String = (
			"%d/%d HP | Post %d/%d" % [
				int(enemy_dict["hp"]),
				int(enemy_dict["max_hp"]),
				int(enemy_dict.get("posture", 0)),
				int(enemy_dict.get("max_posture", 50)),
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
			str(enemy_dict["display_name"]),
			status,
			carapace_text,
			flags_str,
		]
		_last_enemy_lines.append(line)

		var lbl: Label = Label.new()
		lbl.text = line
		lbl.modulate = Color(1.0, 1.0, 1.0) if alive else Color(0.55, 0.55, 0.58)
		_enemies_vbox.add_child(lbl)


func _rebuild_card_buttons(deck: Array, enabled: bool) -> void:
	for child: Node in _cards_hbox.get_children():
		_cards_hbox.remove_child(child)
		child.queue_free()
	_card_buttons.clear()

	for idx: int in range(deck.size()):
		var item: Variant = deck[idx]
		if not (item is Dictionary):
			continue
		var card_dict: Dictionary = item as Dictionary
		var btn: Button = Button.new()
		btn.name = "CardButton_%d" % idx
		# Causa raiz (fix): botões da barra usam clique/touch e não devem capturar foco de teclado.
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(130.0, 42.0)
		btn.disabled = not enabled

		var cost_text: String = "%d AP" % int(card_dict["ap_cost"])
		if int(card_dict["stamina_cost"]) > 0:
			cost_text += "/%d STM" % int(card_dict["stamina_cost"])
		btn.text = "[%d] %s (%s)" % [idx + 1, str(card_dict["display_name"]), cost_text]

		var captured_idx: int = idx
		btn.pressed.connect(func() -> void: card_button_pressed.emit(captured_idx))
		_cards_hbox.add_child(btn)
		_card_buttons.append(btn)


func _create_styled_panel(panel_name: String) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = panel_name
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.12, 0.82)
	style.border_color = Color(0.42, 0.34, 0.28, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", style)
	return panel
