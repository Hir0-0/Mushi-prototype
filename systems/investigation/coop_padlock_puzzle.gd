class_name CoopPadlockPuzzle
extends RefCounted

## Domínio puro (RefCounted) do puzzle analógico de 3 discos numéricos da Cooperativa: código 74-09-13.
##
## Alinhado ao Canon Master v4 (docs/design/ROOMS/galpao_cooperativa.md §3 e DIALOGUES/demo_ato1_completo.md §5.1):
## - Solução imutável (3 discos numéricos):
##   - Disco 1 (Ano do acidente na mineradora): "74"
##   - Disco 2 (Lote noturno Hesperia): "09"
##   - Disco 3 (Trabalhadores sem baixa no livro de ponto): "13"
## - Em Sanidade < 50% (Contaminação de Actéon), gera uma dica distorcida sugerindo "76" (memória
##   intrusiva do caso da capital) em vez de "74", sem alterar a solução verdadeira do cadeado físico.

const SOLUTION_DIAL_1: String = "74"
const SOLUTION_DIAL_2: String = "09"
const SOLUTION_DIAL_3: String = "13"
const SOLUTION_CODE: String = "74-09-13"
const ACTEON_FALSE_DIAL_1: String = "76"

const DIAL_1_OPTIONS: Array[String] = ["71", "74", "76", "79"]
const DIAL_2_OPTIONS: Array[String] = ["04", "09", "11", "15"]
const DIAL_3_OPTIONS: Array[String] = ["08", "13", "16", "21"]
const DIAL_LABELS: Array[String] = ["Ano", "Lote", "Total"]

var _dials: Array[String] = ["71", "04", "08"]
var _unlocked: bool = false
var _attempts: int = 0


## Define diretamente os 3 discos numéricos validando contra as opções suportadas.
func set_dials(dial_1: String, dial_2: String, dial_3: String) -> Dictionary:
	var d1: String = dial_1.strip_edges().to_upper()
	var d2: String = dial_2.strip_edges().to_upper()
	var d3: String = dial_3.strip_edges().to_upper()
	if not DIAL_1_OPTIONS.has(d1) or not DIAL_2_OPTIONS.has(d2) or not DIAL_3_OPTIONS.has(d3):
		return {
			"ok": false,
			"error": "INVALID_DIAL_VALUE",
			"code": get_code_string(),
		}
	_dials = [d1, d2, d3]
	return {
		"ok": true,
		"error": "",
		"code": get_code_string(),
	}


## Avança ou retrocede um disco específico (índice 0..2).
func cycle_dial(dial_index: int, step: int = 1) -> String:
	var options: Array[String] = get_options_for_dial(dial_index)
	if options.is_empty():
		return ""
	var cur_idx: int = options.find(_dials[dial_index])
	if cur_idx < 0:
		cur_idx = 0
	var next_idx: int = posmod(cur_idx + step, options.size())
	_dials[dial_index] = options[next_idx]
	return _dials[dial_index]


func get_options_for_dial(dial_index: int) -> Array[String]:
	match dial_index:
		0:
			return DIAL_1_OPTIONS.duplicate()
		1:
			return DIAL_2_OPTIONS.duplicate()
		2:
			return DIAL_3_OPTIONS.duplicate()
		_:
			return []


func get_dials() -> Array[String]:
	return _dials.duplicate()


func get_code_string() -> String:
	return "%s-%s-%s" % [_dials[0], _dials[1], _dials[2]]


## Tenta destrancar o cadeado com o código atual (ou valores passados explicitamente).
func try_unlock(dial_1: String = "", dial_2: String = "", dial_3: String = "") -> Dictionary:
	if _unlocked:
		return {
			"ok": true,
			"unlocked": true,
			"already_unlocked": true,
			"code": SOLUTION_CODE,
			"attempts": _attempts,
			"error": "",
		}

	if not dial_1.is_empty() or not dial_2.is_empty() or not dial_3.is_empty():
		var set_res: Dictionary = set_dials(dial_1, dial_2, dial_3)
		if not bool(set_res.get("ok", false)):
			return {
				"ok": false,
				"unlocked": false,
				"already_unlocked": false,
				"code": get_code_string(),
				"attempts": _attempts,
				"error": "INVALID_DIAL_VALUE",
			}

	_attempts += 1
	var code: String = get_code_string()
	if code == SOLUTION_CODE:
		_unlocked = true
		return {
			"ok": true,
			"unlocked": true,
			"already_unlocked": false,
			"code": code,
			"attempts": _attempts,
			"error": "",
		}

	return {
		"ok": false,
		"unlocked": false,
		"already_unlocked": false,
		"code": code,
		"attempts": _attempts,
		"error": "WRONG_COMBINATION",
	}


## Gera nota contextual do detetive; em Sanidade < 50% (Actéon) sugere o número falso "76".
func get_hint_for_sanity(sanity: int, max_sanity: int = 100) -> Dictionary:
	var state: int = SanityRules.get_state(sanity, max_sanity)
	if state == SanityRules.SanityState.LUCID:
		return {
			"unreliable": false,
			"suggested_dial_1": SOLUTION_DIAL_1,
			"text": "Bilhete colado no arquivo: Ano do acidente na mina / Lote noturno Hesperia / Trabalhadores sem baixa.",
		}
	return {
		"unreliable": true,
		"suggested_dial_1": ACTEON_FALSE_DIAL_1,
		"text": "[ACTÉON — NÃO CONFIÁVEL] Os números do caso antigo invadem sua mente: você tem quase certeza de que o ano no jornal era 76, não 74.",
	}


func is_unlocked() -> bool:
	return _unlocked


func set_unlocked(unlocked: bool) -> void:
	_unlocked = unlocked
	if unlocked:
		_dials = [SOLUTION_DIAL_1, SOLUTION_DIAL_2, SOLUTION_DIAL_3]


func get_attempts() -> int:
	return _attempts


func reset() -> void:
	_dials = ["71", "04", "08"]
	_unlocked = false
	_attempts = 0
