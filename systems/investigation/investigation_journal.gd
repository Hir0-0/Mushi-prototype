class_name InvestigationJournal
extends RefCounted

## Dono único das pistas coletadas, receitas de dedução e conclusões desbloqueadas (Ciclo 3).
##
## Princípios REA aplicados:
## - Domínio puro (RefCounted) desacoplado de UI e cena 3D.
## - Combinação manual de pistas independente da ordem (A + B == B + A).
## - Suporta deduções corretas e incorretas (com consequence_tag), refletindo o GDD.
## - Operações fail-closed retornam { "ok": bool, "error": String, "data": Variant }.

signal clue_added(clue: ClueData)
signal deduction_unlocked(deduction: Dictionary)
signal journal_reset

var _clue_catalog: Dictionary = {}
var _collected_clue_ids: Array[String] = []
var _deduction_recipes: Dictionary = {}
var _unlocked_deduction_ids: Array[String] = []


## Registra uma pista conhecida no catálogo do caso (permite restaurar por ID ao carregar save v2).
func register_clue_definition(clue: ClueData) -> bool:
	if clue == null or not clue.is_valid():
		return false
	_clue_catalog[clue.clue_id] = clue
	return true


## Registra uma receita de dedução ligando duas pistas distintas a uma conclusão.
## Campos esperados: deduction_id, clue_a_id, clue_b_id, title, conclusion, is_correct, consequence_tag.
func register_deduction_recipe(recipe: Dictionary) -> bool:
	var deduction_id: String = str(recipe.get("deduction_id", ""))
	var clue_a: String = str(recipe.get("clue_a_id", ""))
	var clue_b: String = str(recipe.get("clue_b_id", ""))
	if deduction_id.is_empty() or clue_a.is_empty() or clue_b.is_empty() or clue_a == clue_b:
		return false

	_deduction_recipes[deduction_id] = {
		"deduction_id": deduction_id,
		"clue_a_id": clue_a,
		"clue_b_id": clue_b,
		"title": str(recipe.get("title", "Dedução")),
		"conclusion": str(recipe.get("conclusion", "")),
		"is_correct": bool(recipe.get("is_correct", true)),
		"consequence_tag": str(recipe.get("consequence_tag", "")),
	}
	return true


## Coleta uma pista (também registrando sua definição no catálogo se ainda não existir).
## Evita duplicação retornando { "ok": true, "data": { "added": false, "clue": ClueData } }.
func add_clue(clue: ClueData) -> Dictionary:
	if clue == null or not clue.is_valid():
		return _fail("INVALID_CLUE")

	if not _clue_catalog.has(clue.clue_id):
		_clue_catalog[clue.clue_id] = clue

	if _collected_clue_ids.has(clue.clue_id):
		return _ok({"added": false, "clue": _clue_catalog[clue.clue_id]})

	_collected_clue_ids.append(clue.clue_id)
	clue_added.emit(_clue_catalog[clue.clue_id] as ClueData)
	return _ok({"added": true, "clue": _clue_catalog[clue.clue_id]})


## Coleta uma pista previamente registrada no catálogo usando apenas seu clue_id.
func add_clue_by_id(clue_id: String) -> Dictionary:
	if clue_id.is_empty() or not _clue_catalog.has(clue_id):
		return _fail("UNKNOWN_CLUE_ID:" + clue_id)
	return add_clue(_clue_catalog[clue_id] as ClueData)


func has_clue(clue_id: String) -> bool:
	return _collected_clue_ids.has(clue_id)


func has_deduction(deduction_id: String) -> bool:
	return _unlocked_deduction_ids.has(deduction_id)


## Retorna as instâncias de ClueData já coletadas pelo jogador.
func get_collected_clues() -> Array[ClueData]:
	var clues: Array[ClueData] = []
	for clue_id: String in _collected_clue_ids:
		if _clue_catalog.has(clue_id):
			clues.append(_clue_catalog[clue_id] as ClueData)
	return clues


## Retorna os IDs das pistas coletadas (para persistência em SaveSlotData v2).
func get_collected_clue_ids() -> Array[String]:
	return _collected_clue_ids.duplicate()


## Retorna cópias das deduções já concluídas pelo jogador.
func get_unlocked_deductions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for deduction_id: String in _unlocked_deduction_ids:
		if _deduction_recipes.has(deduction_id):
			result.append((_deduction_recipes[deduction_id] as Dictionary).duplicate(true))
	return result


## Retorna os IDs das deduções desbloqueadas (para persistência em SaveSlotData v2).
func get_unlocked_deduction_ids() -> Array[String]:
	return _unlocked_deduction_ids.duplicate()


## Combina manualmente duas pistas coletadas procurando uma receita de dedução compatível.
## A ordem não importa (combine_clues("a", "b") == combine_clues("b", "a")).
func combine_clues(clue_a_id: String, clue_b_id: String) -> Dictionary:
	if clue_a_id.is_empty() or clue_b_id.is_empty():
		return _fail("EMPTY_CLUE_ID")
	if clue_a_id == clue_b_id:
		return _fail("CANNOT_COMBINE_SAME_CLUE")
	if not has_clue(clue_a_id):
		return _fail("CLUE_NOT_COLLECTED:" + clue_a_id)
	if not has_clue(clue_b_id):
		return _fail("CLUE_NOT_COLLECTED:" + clue_b_id)

	var matched: Dictionary = {}
	for recipe_variant: Variant in _deduction_recipes.values():
		var recipe: Dictionary = recipe_variant as Dictionary
		var ra: String = str(recipe["clue_a_id"])
		var rb: String = str(recipe["clue_b_id"])
		if (ra == clue_a_id and rb == clue_b_id) or (ra == clue_b_id and rb == clue_a_id):
			matched = recipe.duplicate(true)
			break

	if matched.is_empty():
		return _fail("NO_DEDUCTION_MATCH")

	var deduction_id: String = str(matched["deduction_id"])
	var already_unlocked: bool = _unlocked_deduction_ids.has(deduction_id)
	if not already_unlocked:
		_unlocked_deduction_ids.append(deduction_id)
		deduction_unlocked.emit(matched)

	return _ok({
		"newly_unlocked": not already_unlocked,
		"deduction": matched,
	})


## Limpa progresso coletado mantendo catálogo e receitas registrados.
func clear_progress() -> void:
	_collected_clue_ids.clear()
	_unlocked_deduction_ids.clear()
	journal_reset.emit()


## Exporta o estado persistível do diário (compatível com SaveSlotData v2).
func export_state() -> Dictionary:
	return {
		"clues": _collected_clue_ids.duplicate(),
		"deductions": _unlocked_deduction_ids.duplicate(),
	}


## Restaura pistas e deduções a partir de um SaveSlotData v2, filtrando apenas IDs válidos do catálogo.
func import_state(clue_ids: Array[String], deduction_ids: Array[String]) -> void:
	_collected_clue_ids.clear()
	_unlocked_deduction_ids.clear()

	for clue_id: String in clue_ids:
		if _clue_catalog.has(clue_id) and not _collected_clue_ids.has(clue_id):
			_collected_clue_ids.append(clue_id)

	for deduction_id: String in deduction_ids:
		if _deduction_recipes.has(deduction_id) and not _unlocked_deduction_ids.has(deduction_id):
			_unlocked_deduction_ids.append(deduction_id)

	journal_reset.emit()


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
