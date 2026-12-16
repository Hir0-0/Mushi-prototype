class_name CharcoalFilterMinigame
extends RefCounted

## Minigame Comunitário 1 — Vedação do Filtro de Carvão no Pinecrest Motel (Canon v4 Patch 3).
##
## Princípio REA:
## - Domínio 100% puro (RefCounted), testável via step(delta) sem SceneTree nem timers reais.
## - Ordem estrita das 3 camadas: Malha Metálica -> Carvão Mineral -> Tecido Grosso.
## - Após as 3 camadas, apertar os 2 grampos antes de a poeira atingir 100%.
## - Fail-closed: rejeita delta não-finito/negativo e permite reiniciar em caso de falha.

signal state_changed(snapshot: Dictionary)
signal completed(succeeded: bool)

enum MinigameState {
	IDLE = 0,
	ACTIVE = 1,
	SUCCEEDED = 2,
	FAILED = 3,
}

const REQUIRED_ORDER: Array[String] = ["wire_mesh", "mine_charcoal", "thick_cloth"]
const LAYER_LABELS: Dictionary = {
	"wire_mesh": "Malha Metálica",
	"mine_charcoal": "Carvão Mineral",
	"thick_cloth": "Tecido Grosso",
}
const REQUIRED_CLAMPS: int = 2
const MAX_DUST_LEVEL: float = 100.0
const DUST_RATE_PER_SECOND: float = 4.0
const WRONG_LAYER_DUST_PENALTY: float = 12.0

var _state: int = MinigameState.IDLE
var _placed_layers: Array[String] = []
var _clamps_tightened: int = 0
var _dust_level: float = 0.0
var _last_feedback: String = ""


func start() -> Dictionary:
	_state = MinigameState.ACTIVE
	_placed_layers.clear()
	_clamps_tightened = 0
	_dust_level = 0.0
	_last_feedback = "Monte na ordem: Malha Metálica -> Carvão Mineral -> Tecido Grosso, depois aperte os 2 grampos."
	var snap: Dictionary = get_snapshot()
	state_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}


func reset() -> Dictionary:
	return start()


func is_active() -> bool:
	return _state == MinigameState.ACTIVE


func is_succeeded() -> bool:
	return _state == MinigameState.SUCCEEDED


func is_failed() -> bool:
	return _state == MinigameState.FAILED


func get_state() -> int:
	return _state


func get_dust_level() -> float:
	return _dust_level


func get_placed_layers() -> Array[String]:
	return _placed_layers.duplicate()


func get_clamps_tightened() -> int:
	return _clamps_tightened


## Avança o acúmulo de poeira na tubulação de forma determinística e fail-closed.
func step(delta: float) -> Dictionary:
	if not is_finite(delta) or delta < 0.0:
		return {"ok": false, "error": "INVALID_DELTA", "data": null}
	if _state != MinigameState.ACTIVE:
		return {"ok": true, "error": "", "data": get_snapshot()}

	if delta > 0.0:
		_dust_level = minf(MAX_DUST_LEVEL, _dust_level + delta * DUST_RATE_PER_SECOND)
		if _dust_level >= MAX_DUST_LEVEL:
			_state = MinigameState.FAILED
			_last_feedback = "A poeira obstruiu a válvula antes da vedação. Respire e tente novamente."
			var fail_snap: Dictionary = get_snapshot()
			state_changed.emit(fail_snap)
			completed.emit(false)
			return {"ok": true, "error": "", "data": fail_snap}
		state_changed.emit(get_snapshot())

	return {"ok": true, "error": "", "data": get_snapshot()}


## Posiciona uma camada filtrante. Exige ordem estrita; erro aumenta a poeira sem travar.
func place_layer(layer_id: String) -> Dictionary:
	if _state != MinigameState.ACTIVE:
		return {"ok": false, "error": "MINIGAME_NOT_ACTIVE", "data": null}
	if not LAYER_LABELS.has(layer_id):
		return {"ok": false, "error": "UNKNOWN_LAYER:" + layer_id, "data": null}
	if _placed_layers.size() >= REQUIRED_ORDER.size():
		return {"ok": false, "error": "LAYERS_ALREADY_COMPLETE", "data": null}

	var expected: String = REQUIRED_ORDER[_placed_layers.size()]
	if layer_id != expected:
		_dust_level = minf(MAX_DUST_LEVEL, _dust_level + WRONG_LAYER_DUST_PENALTY)
		_last_feedback = "Ordem incorreta! Próxima camada esperada: %s (+%.0f%% poeira)." % [
			str(LAYER_LABELS[expected]),
			WRONG_LAYER_DUST_PENALTY,
		]
		if _dust_level >= MAX_DUST_LEVEL:
			_state = MinigameState.FAILED
			_last_feedback = "A poeira tomou o duto com a montagem fora de ordem. Tente novamente."
			var fail_snap: Dictionary = get_snapshot()
			state_changed.emit(fail_snap)
			completed.emit(false)
			return {"ok": false, "error": "DUST_OVERFLOW", "data": fail_snap}
		var err_snap: Dictionary = get_snapshot()
		state_changed.emit(err_snap)
		return {"ok": false, "error": "WRONG_LAYER_ORDER", "data": err_snap}

	_placed_layers.append(layer_id)
	if _placed_layers.size() < REQUIRED_ORDER.size():
		var next_expected: String = REQUIRED_ORDER[_placed_layers.size()]
		_last_feedback = "Camada %d/3 instalada (%s). Próxima: %s." % [
			_placed_layers.size(),
			str(LAYER_LABELS[layer_id]),
			str(LAYER_LABELS[next_expected]),
		]
	else:
		_last_feedback = "Todas as 3 camadas instaladas! Agora aperte os 2 grampos de vedação."

	var snap: Dictionary = get_snapshot()
	state_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}


## Aperta um dos 2 grampos finais após todas as 3 camadas estarem instaladas.
func tighten_clamp() -> Dictionary:
	if _state != MinigameState.ACTIVE:
		return {"ok": false, "error": "MINIGAME_NOT_ACTIVE", "data": null}
	if _placed_layers.size() < REQUIRED_ORDER.size():
		_last_feedback = "Instale as 3 camadas filtrantes antes de apertar os grampos."
		var snap_early: Dictionary = get_snapshot()
		state_changed.emit(snap_early)
		return {"ok": false, "error": "LAYERS_INCOMPLETE", "data": snap_early}

	_clamps_tightened = mini(REQUIRED_CLAMPS, _clamps_tightened + 1)
	if _clamps_tightened >= REQUIRED_CLAMPS:
		_state = MinigameState.SUCCEEDED
		_last_feedback = "Filtro de Carvão vedado! Martha prepara um Filtro \"Ramo de Ouro\" para você."
		var win_snap: Dictionary = get_snapshot()
		state_changed.emit(win_snap)
		completed.emit(true)
		return {"ok": true, "error": "", "data": win_snap}

	_last_feedback = "Grampo %d/%d travado. Aperte o último grampo!" % [_clamps_tightened, REQUIRED_CLAMPS]
	var snap: Dictionary = get_snapshot()
	state_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}


func get_snapshot() -> Dictionary:
	var next_layer: String = ""
	if _placed_layers.size() < REQUIRED_ORDER.size():
		next_layer = REQUIRED_ORDER[_placed_layers.size()]
	return {
		"state": _state,
		"placed_layers": _placed_layers.duplicate(),
		"layers_count": _placed_layers.size(),
		"required_layers": REQUIRED_ORDER.size(),
		"next_expected_layer": next_layer,
		"clamps_tightened": _clamps_tightened,
		"required_clamps": REQUIRED_CLAMPS,
		"dust_level": _dust_level,
		"max_dust_level": MAX_DUST_LEVEL,
		"feedback": _last_feedback,
	}
