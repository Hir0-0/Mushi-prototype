class_name TransitionFadeOverlay
extends CanvasLayer

## Corte preto cinematográfico "yohaku" (0.35s intra-distrito / 0.45s inter-distrito).
##
## Construído 100% via código (CanvasLayer + ColorRect #080A0C).
## Em modo headless ou com instant_mode = true, executa o callback imediatamente sem travar
## testes automatizados GUT, registrando a duração solicitada para verificação.

signal transition_completed(duration: float)

var instant_mode: bool = false

var _fade_rect: ColorRect = null
var _ui_built: bool = false
var _transitioning: bool = false
var _last_duration: float = 0.0
var _active_tween: Tween = null


func _ready() -> void:
	name = "TransitionFadeOverlay"
	layer = 50
	ensure_ui_built()


func _exit_tree() -> void:
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
		_active_tween = null


func ensure_ui_built() -> void:
	if _ui_built:
		return
	_fade_rect = ColorRect.new()
	_fade_rect.name = "YohakuFadeRect"
	_fade_rect.color = Color(0.03, 0.04, 0.05, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)
	_ui_built = true


## Executa corte preto -> midpoint_callable -> fade-in.
func run_yohaku_cut(duration_seconds: float, midpoint_callable: Callable) -> void:
	ensure_ui_built()
	var safe_duration: float = maxf(0.05, duration_seconds)
	_last_duration = safe_duration

	if instant_mode or DisplayServer.get_name() == "headless" or not is_inside_tree():
		_transitioning = true
		if midpoint_callable.is_valid():
			midpoint_callable.call()
		_fade_rect.color.a = 0.0
		_transitioning = false
		transition_completed.emit(safe_duration)
		return

	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()

	_transitioning = true
	var half: float = safe_duration * 0.5
	_active_tween = create_tween()
	_active_tween.tween_property(_fade_rect, "color:a", 1.0, half)
	_active_tween.tween_callback(func() -> void:
		if midpoint_callable.is_valid():
			midpoint_callable.call()
	)
	_active_tween.tween_property(_fade_rect, "color:a", 0.0, half)
	_active_tween.tween_callback(func() -> void:
		_transitioning = false
		transition_completed.emit(safe_duration)
	)


func is_transitioning() -> bool:
	return _transitioning


## Cancela imediatamente qualquer fade yohaku pendente (evita callback obsoleto após F6/F9 ou combate).
func cancel_transition() -> void:
	# Causa raiz (fix): um Tween de porta pendente não pode disparar _execute_door_room_change()
	# depois de um quick-load ou início de combate.
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
		_active_tween = null
	_transitioning = false
	if _fade_rect != null:
		_fade_rect.color.a = 0.0


func get_last_duration() -> float:
	return _last_duration
