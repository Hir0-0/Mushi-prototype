class_name UnifiedInput
extends Node

## Camada de abstração de input unificado para PC (teclado/mouse) e Mobile (touch).
##
## Princípio REA ("normalizar uma única vez na fronteira"):
## Nenhum outro sistema (jogador, câmera, UI) deve consultar diretamente eventos crus
## de teclado ou toque. Tudo passa por este contrato público normalizado:
## - get_move_vector(): Vector2 em [-1, 1], sendo y = -1 para frente (W) e x = +1 para direita (D).
## - consume_look_delta(): Vector2 em radianos (x = yaw horizontal, y = pitch vertical).
## - Sinais discretos e estados segurados (holds) determinísticos para GUT headless.

signal interact_pressed
signal toggle_cursor_pressed
signal switch_room_pressed
signal quick_save_pressed
signal quick_load_pressed
signal touch_stick_updated(origin: Vector2, current: Vector2, active: bool)

# Sinais preservados de combate (Confirmação 1: combat_toggle_pressed mantido em [F8] no sandbox).
signal primary_fire_pressed
signal combat_toggle_pressed
signal end_turn_pressed
signal combat_card_pressed(slot_index: int)

# Sinais do Caderno Unificado (abas [J], [I], [M], [K]) e painel legado [L].
signal journal_toggle_pressed
signal inventory_toggle_pressed
signal map_toggle_pressed
signal voices_tab_pressed
signal world_panel_toggle_pressed

# Lanterna [F] + Sinais aditivos do Combate Tempo Real Sulfur (Issue #10 — Ressalva 2).
signal flashlight_toggle_pressed
signal weapon_slot_pressed(slot_index: int)
signal reload_pressed
signal quick_pharmakon_pressed
signal dodge_pressed

const ACTION_MOVE_FORWARD: StringName = &"move_forward"
const ACTION_MOVE_BACK: StringName = &"move_back"
const ACTION_MOVE_LEFT: StringName = &"move_left"
const ACTION_MOVE_RIGHT: StringName = &"move_right"
const ACTION_INTERACT: StringName = &"interact"
const ACTION_TOGGLE_CURSOR: StringName = &"toggle_cursor"
const ACTION_SWITCH_ROOM: StringName = &"switch_room"
const ACTION_QUICK_SAVE: StringName = &"quick_save"
const ACTION_QUICK_LOAD: StringName = &"quick_load"

## Sensibilidade do mouse (radianos por pixel).
var mouse_sensitivity: float = 0.0025
## Sensibilidade do arraste touch na metade direita da tela (radianos por pixel).
var touch_look_sensitivity: float = 0.005
## Raio máximo em pixels do joystick virtual esquerdo no touch.
var touch_move_radius: float = 80.0
## Permite forçar modo touch em testes ou depuração no desktop.
var touch_mode_forced: bool = false
## Quando falso, movimento do mouse só gira a câmera se o cursor estiver capturado.
var allow_uncaptured_mouse_look: bool = false

var _look_delta_accumulator: Vector2 = Vector2.ZERO
var _has_injected_move: bool = false
var _injected_move_vector: Vector2 = Vector2.ZERO

# Estados segurados (holds) para Extração [E] e Contagem PTSD [C] 15->0.
var _extract_held: bool = false
var _ptsd_held: bool = false
var _injected_extract_hold: int = -1 # -1 = hardware, 0 = false, 1 = true
var _injected_ptsd_hold: int = -1 # -1 = hardware, 0 = false, 1 = true

# Rastreamento dos dedos no touch: metade esquerda = movimento, metade direita = câmera.
var _move_touch_index: int = -1
var _move_touch_origin: Vector2 = Vector2.ZERO
var _move_touch_current: Vector2 = Vector2.ZERO
var _touch_move_vector: Vector2 = Vector2.ZERO
var _look_touch_index: int = -1


## Intercepta eventos globais não tratados pela UI e converte para o contrato unificado.
func _unhandled_input(event: InputEvent) -> void:
	# 1) Movimento do mouse (PC)
	if event is InputEventMouseMotion:
		var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
		var is_captured: bool = Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
		if is_captured or allow_uncaptured_mouse_look:
			_look_delta_accumulator += mouse_motion.relative * mouse_sensitivity
		return

	# 2) Clique esquerdo com cursor capturado dispara a ação primária (.38 / Barra de Ferro).
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				primary_fire_pressed.emit()
		return

	# 3) Eventos de toque (Mobile)
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		var viewport_width: float = 1280.0
		var vp: Viewport = get_viewport()
		if vp != null:
			viewport_width = vp.get_visible_rect().size.x
		handle_touch_event(event, viewport_width)
		return

	# 4) Rastreamento de soltar tecla para holds ([E] Extração e [C] PTSD 15->0).
	if event is InputEventKey:
		var key_hold: InputEventKey = event as InputEventKey
		if not key_hold.pressed:
			if key_hold.physical_keycode == KEY_E:
				_extract_held = false
			elif key_hold.physical_keycode == KEY_C:
				_ptsd_held = false
			return

	# 5) Ações discretas (InputMap do Ciclo 1)
	if _is_action_just_pressed(event, ACTION_INTERACT):
		_extract_held = true
		interact_pressed.emit()
		return
	if _is_action_just_pressed(event, ACTION_TOGGLE_CURSOR):
		toggle_cursor_pressed.emit()
		return
	if _is_action_just_pressed(event, ACTION_SWITCH_ROOM):
		switch_room_pressed.emit()
		return
	if _is_action_just_pressed(event, ACTION_QUICK_SAVE):
		quick_save_pressed.emit()
		return
	if _is_action_just_pressed(event, ACTION_QUICK_LOAD):
		quick_load_pressed.emit()
		return

	# 6) Atalhos Canon v4 Sulfur + Caderno Unificado (Ressalva 2: R exclusivo para recarga).
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			match key_ev.physical_keycode:
				KEY_F6:
					quick_load_pressed.emit()
				KEY_F8:
					# Confirmação 1: toggle de combate sandbox em [F8], preservando sinal público.
					combat_toggle_pressed.emit()
				KEY_C:
					# Confirmação 1: [C] dedicado a segurar Contagem PTSD 15->0.
					_ptsd_held = true
				KEY_R:
					# Ressalva 2: KEY_R exclusivo para recarga manual do .38.
					reload_pressed.emit()
				KEY_Q:
					quick_pharmakon_pressed.emit()
				KEY_F:
					flashlight_toggle_pressed.emit()
				KEY_J:
					journal_toggle_pressed.emit()
				KEY_I:
					inventory_toggle_pressed.emit()
				KEY_M:
					map_toggle_pressed.emit()
				KEY_K:
					voices_tab_pressed.emit()
				KEY_L:
					world_panel_toggle_pressed.emit()
				KEY_SHIFT, KEY_SPACE:
					dodge_pressed.emit()
				KEY_1:
					weapon_slot_pressed.emit(CombatTypes.WeaponSlot.REVOLVER_38)
					combat_card_pressed.emit(0)
				KEY_2:
					weapon_slot_pressed.emit(CombatTypes.WeaponSlot.FLASHLIGHT)
					combat_card_pressed.emit(1)
				KEY_3:
					weapon_slot_pressed.emit(CombatTypes.WeaponSlot.CROWBAR)
					combat_card_pressed.emit(2)
				KEY_4:
					weapon_slot_pressed.emit(CombatTypes.WeaponSlot.EXTRACTION_KIT)
					combat_card_pressed.emit(3)


## Processa eventos de toque separando a tela ao meio:
## - Metade esquerda: joystick virtual de movimento (WASD equivalente).
## - Metade direita: arraste de câmera (mouse look equivalente).
func handle_touch_event(event: InputEvent, viewport_width: float) -> void:
	var split_x: float = maxf(1.0, viewport_width * 0.5)

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			if touch.position.x < split_x and _move_touch_index == -1:
				_move_touch_index = touch.index
				_move_touch_origin = touch.position
				_move_touch_current = touch.position
				_touch_move_vector = Vector2.ZERO
				touch_stick_updated.emit(_move_touch_origin, _move_touch_current, true)
			elif touch.position.x >= split_x and _look_touch_index == -1:
				_look_touch_index = touch.index
		else:
			if touch.index == _move_touch_index:
				_move_touch_index = -1
				_touch_move_vector = Vector2.ZERO
				touch_stick_updated.emit(_move_touch_origin, _move_touch_origin, false)
			elif touch.index == _look_touch_index:
				_look_touch_index = -1
		return

	if event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _move_touch_index:
			_move_touch_current = drag.position
			var offset: Vector2 = drag.position - _move_touch_origin
			var normalized: Vector2 = offset / maxf(1.0, touch_move_radius)
			if normalized.length() > 1.0:
				normalized = normalized.normalized()
			_touch_move_vector = normalized
			touch_stick_updated.emit(_move_touch_origin, _move_touch_current, true)
		elif drag.index == _look_touch_index:
			_look_delta_accumulator += drag.relative * touch_look_sensitivity


## Retorna o vetor de movimento normalizado (comprimento <= 1.0).
func get_move_vector() -> Vector2:
	if _has_injected_move:
		return _clamp_unit_vector(_injected_move_vector)

	if _move_touch_index != -1:
		return _clamp_unit_vector(_touch_move_vector)

	if _has_movement_actions():
		var kb_vec: Vector2 = Input.get_vector(
			ACTION_MOVE_LEFT,
			ACTION_MOVE_RIGHT,
			ACTION_MOVE_FORWARD,
			ACTION_MOVE_BACK
		)
		return _clamp_unit_vector(kb_vec)

	return Vector2.ZERO


## Consome e retorna o deslocamento acumulado de câmera (radianos) desde o último frame.
func consume_look_delta() -> Vector2:
	var delta: Vector2 = _look_delta_accumulator
	_look_delta_accumulator = Vector2.ZERO
	return delta


## Indica se a tecla/ação de extração [E] está sendo segurada no momento.
func is_extract_held() -> bool:
	if _injected_extract_hold != -1:
		return _injected_extract_hold == 1
	return _extract_held


## Indica se a tecla/ação de Contagem PTSD [C] está sendo segurada no momento.
func is_ptsd_held() -> bool:
	if _injected_ptsd_hold != -1:
		return _injected_ptsd_hold == 1
	return _ptsd_held


## Permite injetar holds determinísticos ("extract" ou "ptsd") em testes GUT ou botões touch.
func set_injected_hold(hold_name: String, active: bool) -> void:
	if hold_name == "extract":
		_injected_extract_hold = 1 if active else 0
	elif hold_name == "ptsd":
		_injected_ptsd_hold = 1 if active else 0


## Limpa imediatamente todos os holds ativos (Ressalva 1: pausa ESC, fim de combate, quick-load).
func clear_holds() -> void:
	_extract_held = false
	_ptsd_held = false
	_injected_extract_hold = -1
	_injected_ptsd_hold = -1


## Injeta um vetor de movimento determinístico (ideal para testes headless no GUT).
func inject_move_vector(vector: Vector2) -> void:
	_has_injected_move = true
	_injected_move_vector = _clamp_unit_vector(vector)


## Injeta um deslocamento de câmera em radianos (ideal para testes headless no GUT).
func inject_look_delta(delta: Vector2) -> void:
	_look_delta_accumulator += delta


## Remove qualquer vetor de movimento injetado, devolvendo o controle ao hardware.
func clear_injected_input() -> void:
	_has_injected_move = false
	_injected_move_vector = Vector2.ZERO


## Indica se a interface de controles touch deve estar ativa.
func is_touch_active() -> bool:
	return touch_mode_forced or DisplayServer.is_touchscreen_available()


## Limpa todo o estado transitório (útil ao trocar de cena ou resetar testes).
func reset_state() -> void:
	_look_delta_accumulator = Vector2.ZERO
	_has_injected_move = false
	_injected_move_vector = Vector2.ZERO
	_move_touch_index = -1
	_look_touch_index = -1
	_touch_move_vector = Vector2.ZERO
	clear_holds()


func _has_movement_actions() -> bool:
	return (
		InputMap.has_action(ACTION_MOVE_FORWARD)
		and InputMap.has_action(ACTION_MOVE_BACK)
		and InputMap.has_action(ACTION_MOVE_LEFT)
		and InputMap.has_action(ACTION_MOVE_RIGHT)
	)


func _is_action_just_pressed(event: InputEvent, action_name: StringName) -> bool:
	if not InputMap.has_action(action_name):
		return false
	return event.is_action_pressed(action_name, false, true)


func _clamp_unit_vector(vec: Vector2) -> Vector2:
	if vec.length() > 1.0:
		return vec.normalized()
	return vec
