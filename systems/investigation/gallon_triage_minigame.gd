class_name GallonTriageMinigame
extends RefCounted

## Minigame Comunitário 2 — Triagem de Galões de Água com Clara no Bar (Canon v4 Patch 3).
##
## Princípio REA:
## - Domínio 100% puro (RefCounted), 5 galões determinísticos.
## - O jogador ilumina o galão atual com a lanterna para revelar o laudo visual e decide
##   entre Aprovar (Limpo) ou Descartar (Contaminado).
## - Passa com >= 4/5 acertos; em caso de falha, permite reiniciar sem soft-lock.

signal state_changed(snapshot: Dictionary)
signal completed(succeeded: bool)

enum TriageState {
	IDLE = 0,
	ACTIVE = 1,
	SUCCEEDED = 2,
	FAILED = 3,
}

const PASS_THRESHOLD: int = 4

const GALLONS: Array[Dictionary] = [
	{
		"id": "gallon_1",
		"label": "Galão #1 — Tampa Verde (Poço Leste)",
		"is_clean": false,
		"surface_note": "Água turva sob a luz fraca do balcão.",
		"lantern_note": "Sob o feixe da lanterna: filamentos translúcidos e cheiro adocicado (CONTAMINADO).",
	},
	{
		"id": "gallon_2",
		"label": "Galão #2 — Lacre de Metal (Reserva do Bar)",
		"is_clean": true,
		"surface_note": "Recipiente antigo, poeira por fora.",
		"lantern_note": "Sob o feixe da lanterna: água totalmente límpida, zero esporos (LIMPO).",
	},
	{
		"id": "gallon_3",
		"label": "Galão #3 — Bombona Azul (Entrega Hesperia)",
		"is_clean": false,
		"surface_note": "Parece normal à primeira vista.",
		"lantern_note": "Sob o feixe da lanterna: sedimento âmbar e brilho esverdeado no fundo (CONTAMINADO).",
	},
	{
		"id": "gallon_4",
		"label": "Galão #4 — Garrafão de Vidro (Cisterna Sul)",
		"is_clean": true,
		"surface_note": "Vidro frio e condensado.",
		"lantern_note": "Sob o feixe da lanterna: transparência limpa, sem odor nem partículas (LIMPO).",
	},
	{
		"id": "gallon_5",
		"label": "Galão #5 — Tambor Pequeno (Água de Chuva)",
		"is_clean": true,
		"surface_note": "Fervido ontem à noite por Clara.",
		"lantern_note": "Sob o feixe da lanterna: sem filamentos, seguro para os moradores (LIMPO).",
	},
]

var _state: int = TriageState.IDLE
var _current_index: int = 0
var _correct_count: int = 0
var _lantern_inspected: bool = false
var _last_feedback: String = ""


func start() -> Dictionary:
	_state = TriageState.ACTIVE
	_current_index = 0
	_correct_count = 0
	_lantern_inspected = false
	_last_feedback = "Use a lanterna para inspecionar cada um dos 5 galões e separe os limpos dos contaminados."
	var snap: Dictionary = get_snapshot()
	state_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}


func reset() -> Dictionary:
	return start()


func is_active() -> bool:
	return _state == TriageState.ACTIVE


func is_succeeded() -> bool:
	return _state == TriageState.SUCCEEDED


func is_failed() -> bool:
	return _state == TriageState.FAILED


func get_state() -> int:
	return _state


func get_current_index() -> int:
	return _current_index


func get_total_count() -> int:
	return GALLONS.size()


func get_correct_count() -> int:
	return _correct_count


func is_current_inspected() -> bool:
	return _lantern_inspected


## Ilumina o galão atual com a lanterna de John revelando sinais de contaminação.
func inspect_current_with_lantern() -> Dictionary:
	if _state != TriageState.ACTIVE:
		return {"ok": false, "error": "MINIGAME_NOT_ACTIVE", "data": null}
	_lantern_inspected = true
	var cur: Dictionary = GALLONS[_current_index]
	_last_feedback = str(cur["lantern_note"])
	var snap: Dictionary = get_snapshot()
	state_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}


## Registra a decisão do jogador para o galão atual (true = Aprovar Limpo, false = Descartar Contaminado).
func decide_current(approve_clean: bool) -> Dictionary:
	if _state != TriageState.ACTIVE:
		return {"ok": false, "error": "MINIGAME_NOT_ACTIVE", "data": null}

	var cur: Dictionary = GALLONS[_current_index]
	var expected_clean: bool = bool(cur["is_clean"])
	var was_correct: bool = (approve_clean == expected_clean)
	if was_correct:
		_correct_count += 1
		_last_feedback = "Acertou (%s)." % ("Água limpa aprovada" if expected_clean else "Galão contaminado descartado")
	else:
		_last_feedback = "Engano em %s." % str(cur["label"])

	_current_index += 1
	_lantern_inspected = false

	if _current_index >= GALLONS.size():
		if _correct_count >= PASS_THRESHOLD:
			_state = TriageState.SUCCEEDED
			_last_feedback = "Triagem concluída (%d/%d)! Clara suspira aliviada e desliza as chaves da Cooperativa." % [
				_correct_count,
				GALLONS.size(),
			]
			var win_snap: Dictionary = get_snapshot()
			state_changed.emit(win_snap)
			completed.emit(true)
			return {"ok": true, "error": "", "data": win_snap}

		_state = TriageState.FAILED
		_last_feedback = "Triagem insuficiente (%d/%d; mínimo %d). Clara pede para refazer com a lanterna." % [
			_correct_count,
			GALLONS.size(),
			PASS_THRESHOLD,
		]
		var fail_snap: Dictionary = get_snapshot()
		state_changed.emit(fail_snap)
		completed.emit(false)
		return {"ok": true, "error": "", "data": fail_snap}

	var snap: Dictionary = get_snapshot()
	state_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}


func get_snapshot() -> Dictionary:
	var current_gallon: Dictionary = {}
	if _current_index >= 0 and _current_index < GALLONS.size():
		current_gallon = (GALLONS[_current_index] as Dictionary).duplicate(true)
	return {
		"state": _state,
		"current_index": _current_index,
		"total_count": GALLONS.size(),
		"correct_count": _correct_count,
		"pass_threshold": PASS_THRESHOLD,
		"lantern_inspected": _lantern_inspected,
		"current_gallon": current_gallon,
		"feedback": _last_feedback,
	}
