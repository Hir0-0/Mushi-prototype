class_name InvestigationJournal
extends RefCounted

## Dono único das pistas coletadas, receitas de dedução (2 ou 3 pistas) e conclusões desbloqueadas.
##
## Princípios REA aplicados (Ciclo 3 + Canon v4 Patch 1 — Issue #12):
## - Domínio puro (RefCounted) desacoplado de UI e cena 3D.
## - Combinação manual de 2 ou 3 pistas independente da ordem (A+B == B+A; A+B+C == C+A+B).
## - Suporta deduções corretas e incorretas (com consequence_tag), além do efeito Letes
##   (erase_recent_deductions) que permite reconstruir a dedução recombinando as pistas.
## - Operações fail-closed retornam { "ok": bool, "error": String, "data": Variant }.

signal clue_added(clue: ClueData)
signal deduction_unlocked(deduction: Dictionary)
signal deduction_erased(deduction_id: String)
signal journal_reset

const MIN_DEDUCTION_CLUES: int = 2
const MAX_DEDUCTION_CLUES: int = 3

var _clue_catalog: Dictionary = {}
var _collected_clue_ids: Array[String] = []
var _deduction_recipes: Dictionary = {}
var _unlocked_deduction_ids: Array[String] = []


## Registra uma pista conhecida no catálogo do caso (permite restaurar por ID ao carregar save v2+).
func register_clue_definition(clue: ClueData) -> bool:
	if clue == null or not clue.is_valid():
		return false
	_clue_catalog[clue.clue_id] = clue
	return true


## Registra uma receita de dedução ligando 2 ou 3 pistas distintas a uma conclusão.
## Aceita formato legado {clue_a_id, clue_b_id} (e opcional clue_c_id) ou {clue_ids: Array[String]}.
func register_deduction_recipe(recipe: Dictionary) -> bool:
	var deduction_id: String = str(recipe.get("deduction_id", ""))
	if deduction_id.is_empty():
		return false

	var required_ids: Array[String] = []
	if recipe.has("clue_ids") and recipe["clue_ids"] is Array:
		for raw_id: Variant in (recipe["clue_ids"] as Array):
			var cid: String = str(raw_id)
			if cid.is_empty() or required_ids.has(cid):
				return false
			required_ids.append(cid)
	else:
		var clue_a: String = str(recipe.get("clue_a_id", ""))
		var clue_b: String = str(recipe.get("clue_b_id", ""))
		var clue_c: String = str(recipe.get("clue_c_id", ""))
		if clue_a.is_empty() or clue_b.is_empty() or clue_a == clue_b:
			return false
		required_ids.append(clue_a)
		required_ids.append(clue_b)
		if not clue_c.is_empty():
			if required_ids.has(clue_c):
				return false
			required_ids.append(clue_c)

	if required_ids.size() < MIN_DEDUCTION_CLUES or required_ids.size() > MAX_DEDUCTION_CLUES:
		return false

	var entry: Dictionary = {
		"deduction_id": deduction_id,
		"clue_ids": required_ids.duplicate(),
		"clue_a_id": required_ids[0],
		"clue_b_id": required_ids[1],
		"title": str(recipe.get("title", "Dedução")),
		"conclusion": str(recipe.get("conclusion", "")),
		"is_correct": bool(recipe.get("is_correct", true)),
		"consequence_tag": str(recipe.get("consequence_tag", "")),
	}
	if required_ids.size() >= 3:
		entry["clue_c_id"] = required_ids[2]

	_deduction_recipes[deduction_id] = entry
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


## Retorna os IDs das pistas coletadas (para persistência em SaveSlotData v2+).
func get_collected_clue_ids() -> Array[String]:
	return _collected_clue_ids.duplicate()


## Retorna cópias das deduções já concluídas pelo jogador.
func get_unlocked_deductions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for deduction_id: String in _unlocked_deduction_ids:
		if _deduction_recipes.has(deduction_id):
			result.append((_deduction_recipes[deduction_id] as Dictionary).duplicate(true))
	return result


## Retorna os IDs das deduções desbloqueadas (para persistência em SaveSlotData v2+).
func get_unlocked_deduction_ids() -> Array[String]:
	return _unlocked_deduction_ids.duplicate()


## Combina manualmente duas pistas coletadas procurando uma receita de dedução compatível.
## Contrato público do Ciclo 3 preservado integralmente (delega para combine_clue_list).
func combine_clues(clue_a_id: String, clue_b_id: String) -> Dictionary:
	return combine_clue_list([clue_a_id, clue_b_id])


## Combina manualmente 2 ou 3 pistas coletadas independente da ordem (Canon v4 — Patch 1).
## Rejeita fail-closed listas com tamanho < 2 ou > 3 e preserva todos os códigos de erro do Ciclo 3.
func combine_clue_list(clue_ids: Array[String]) -> Dictionary:
	if clue_ids.size() < MIN_DEDUCTION_CLUES or clue_ids.size() > MAX_DEDUCTION_CLUES:
		return _fail("INVALID_CLUE_COUNT")

	var normalized: Array[String] = []
	for cid: String in clue_ids:
		if cid.is_empty():
			return _fail("EMPTY_CLUE_ID")
		if normalized.has(cid):
			return _fail("CANNOT_COMBINE_SAME_CLUE")
		normalized.append(cid)

	for cid: String in normalized:
		if not has_clue(cid):
			return _fail("CLUE_NOT_COLLECTED:" + cid)

	var target_sorted: Array[String] = normalized.duplicate()
	target_sorted.sort()

	var matched: Dictionary = {}
	for recipe_variant: Variant in _deduction_recipes.values():
		var recipe: Dictionary = recipe_variant as Dictionary
		var req_raw: Array = recipe.get("clue_ids", []) as Array
		if req_raw.size() != target_sorted.size():
			continue
		var req_sorted: Array[String] = []
		for r_id: Variant in req_raw:
			req_sorted.append(str(r_id))
		req_sorted.sort()
		if req_sorted == target_sorted:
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


## Efeito Letes (Anti-Phármakon / Uísque): apaga até `count` deduções mais recentes sem destruir pistas,
## permitindo que o jogador reconstrua a conexão combinando as pistas novamente depois (Ressalva 2).
func erase_recent_deductions(count: int = 1) -> Array[String]:
	if count <= 0 or _unlocked_deduction_ids.is_empty():
		return []

	var erased: Array[String] = []
	var to_remove: int = mini(count, _unlocked_deduction_ids.size())
	for _i: int in range(to_remove):
		var removed_id: String = _unlocked_deduction_ids.pop_back()
		erased.append(removed_id)
		deduction_erased.emit(removed_id)
	return erased


## Limpa progresso coletado mantendo catálogo e receitas registrados.
func clear_progress() -> void:
	_collected_clue_ids.clear()
	_unlocked_deduction_ids.clear()
	journal_reset.emit()


## Exporta o estado persistível do diário (compatível com SaveSlotData v2–v4).
func export_state() -> Dictionary:
	return {
		"clues": _collected_clue_ids.duplicate(),
		"deductions": _unlocked_deduction_ids.duplicate(),
	}


## Restaura pistas e deduções a partir de um SaveSlotData v2–v4, filtrando apenas IDs válidos do catálogo.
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
