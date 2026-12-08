class_name InventoryManager
extends RefCounted

## Dono único do inventário persistente da campanha contínua (Ciclo 4).
##
## Princípios REA + Ressalva 1 do Diretor/PO:
## - Domínio puro (RefCounted) sem dependência de UI ou cena 3D.
## - Uso em combate delega ao CombatManager.execute_external_card() e só consome o item
##   se a execução retornar ok == true (fail-closed, respeitando encapsulamento de domínio).
## - Combinação independente da ordem (A + B == B + A) e serialização pronta para Save v3.

signal inventory_changed(items_snapshot: Array[Dictionary])
signal item_used(result: Dictionary)
signal item_combined(result: Dictionary)

var _catalog: Dictionary = {} # item_id -> ItemData
var _quantities: Dictionary = {} # item_id -> int (> 0)
var _recipes: Dictionary = {} # recipe_id -> Dictionary


## Registra a definição de um item no catálogo conhecido.
func register_item_definition(item: ItemData) -> bool:
	if item == null or not item.is_valid():
		return false
	_catalog[item.item_id] = item
	return true


## Registra uma receita de combinação entre dois itens distintos.
func register_combine_recipe(recipe: Dictionary) -> bool:
	var recipe_id: String = str(recipe.get("recipe_id", ""))
	var a_id: String = str(recipe.get("item_a_id", ""))
	var b_id: String = str(recipe.get("item_b_id", ""))
	var res_id: String = str(recipe.get("result_item_id", ""))
	var res_qty: int = int(recipe.get("result_quantity", 1))
	# Causa raiz (fix): combine_items() proíbe combinar o mesmo item (CANNOT_COMBINE_SAME_ITEM),
	# logo receitas com item_a_id == item_b_id não devem ser registradas silenciosamente.
	if recipe_id.is_empty() or a_id.is_empty() or b_id.is_empty() or a_id == b_id or res_id.is_empty() or res_qty < 1:
		return false

	_recipes[recipe_id] = {
		"recipe_id": recipe_id,
		"item_a_id": a_id,
		"item_b_id": b_id,
		"result_item_id": res_id,
		"result_quantity": res_qty,
	}
	return true


## Adiciona uma quantidade positiva de um item registrado ao inventário.
func add_item(item_id: String, quantity: int = 1) -> Dictionary:
	if item_id.is_empty() or not _catalog.has(item_id):
		return _fail("UNKNOWN_ITEM_ID:" + item_id)
	if quantity < 1:
		return _fail("INVALID_QUANTITY")

	var current: int = int(_quantities.get(item_id, 0))
	_quantities[item_id] = current + quantity
	inventory_changed.emit(get_all_items())
	return _ok({
		"item_id": item_id,
		"quantity": int(_quantities[item_id]),
		"added": quantity,
	})


## Remove uma quantidade positiva de um item, falhando se não houver saldo suficiente.
func remove_item(item_id: String, quantity: int = 1) -> Dictionary:
	if item_id.is_empty() or not _catalog.has(item_id):
		return _fail("UNKNOWN_ITEM_ID:" + item_id)
	if quantity < 1:
		return _fail("INVALID_QUANTITY")

	var current: int = int(_quantities.get(item_id, 0))
	if current < quantity:
		return _fail("INSUFFICIENT_ITEM_QUANTITY")

	var remaining: int = current - quantity
	if remaining <= 0:
		_quantities.erase(item_id)
	else:
		_quantities[item_id] = remaining

	inventory_changed.emit(get_all_items())
	return _ok({
		"item_id": item_id,
		"remaining": remaining,
		"removed": quantity,
	})


func has_item(item_id: String, min_quantity: int = 1) -> bool:
	if min_quantity < 1:
		return true
	return get_item_count(item_id) >= min_quantity


func get_item_count(item_id: String) -> int:
	return int(_quantities.get(item_id, 0))


func get_item_definition(item_id: String) -> ItemData:
	if _catalog.has(item_id):
		return _catalog[item_id] as ItemData
	return null


## Retorna a lista ordenada de itens atualmente possuídos para UI e testes.
func get_all_items() -> Array[Dictionary]:
	var keys: Array = _quantities.keys()
	keys.sort()
	var list: Array[Dictionary] = []
	for key_variant: Variant in keys:
		var item_id: String = str(key_variant)
		if not _catalog.has(item_id):
			continue
		var item: ItemData = _catalog[item_id] as ItemData
		var entry: Dictionary = item.to_dict()
		entry["quantity"] = int(_quantities[item_id])
		list.append(entry)
	return list


## Usa um item fora de combate (no mundo), aplicando efeitos em PlayerStats e consumindo 1 unidade.
func use_item_in_world(item_id: String, player_stats: PlayerStats) -> Dictionary:
	if player_stats == null:
		return _fail("NULL_PLAYER_STATS")
	if not _catalog.has(item_id):
		return _fail("UNKNOWN_ITEM_ID:" + item_id)
	if not has_item(item_id, 1):
		return _fail("ITEM_NOT_OWNED")

	var item: ItemData = _catalog[item_id] as ItemData
	if not item.usable_in_world:
		return _fail("ITEM_NOT_USABLE_IN_WORLD")

	var removed: Dictionary = remove_item(item_id, 1)
	if not bool(removed["ok"]):
		return removed

	if item.heal_hp > 0:
		player_stats.set_hp(player_stats.hp + item.heal_hp)
	if item.restore_stamina > 0:
		player_stats.set_stamina(player_stats.stamina + item.restore_stamina)
	if item.restore_sanity > 0:
		player_stats.set_sanity(player_stats.sanity + item.restore_sanity)

	var res_data: Dictionary = {
		"item_id": item_id,
		"display_name": item.display_name,
		"mode": "world",
		"heal_hp": item.heal_hp,
		"restore_stamina": item.restore_stamina,
		"restore_sanity": item.restore_sanity,
		"remaining": get_item_count(item_id),
	}
	item_used.emit(res_data)
	return _ok(res_data)


## Usa um item em combate delegando inteiramente a validação/resolução ao CombatManager (REA).
## Só consome o item do inventário se CombatManager.execute_external_card() retornar ok == true.
func use_item_in_combat(
	item_id: String,
	combat_manager: CombatManager,
	target_enemy_id: String = ""
) -> Dictionary:
	if combat_manager == null:
		return _fail("NULL_COMBAT_MANAGER")
	if not _catalog.has(item_id):
		return _fail("UNKNOWN_ITEM_ID:" + item_id)
	if not has_item(item_id, 1):
		return _fail("ITEM_NOT_OWNED")

	var item: ItemData = _catalog[item_id] as ItemData
	if not item.usable_in_combat:
		return _fail("ITEM_NOT_USABLE_IN_COMBAT")

	var card: CombatCard = item.to_combat_card()
	var exec_res: Dictionary = combat_manager.execute_external_card(card, target_enemy_id)
	if not bool(exec_res.get("ok", false)):
		return exec_res

	# Fail-closed: só remove do inventário após o CombatManager confirmar a execução.
	remove_item(item_id, 1)

	var res_data: Dictionary = {
		"item_id": item_id,
		"display_name": item.display_name,
		"mode": "combat",
		"combat_result": exec_res["data"],
		"remaining": get_item_count(item_id),
	}
	item_used.emit(res_data)
	return _ok(res_data)


## Combina dois itens possuídos de forma independente da ordem (A + B == B + A).
func combine_items(item_a_id: String, item_b_id: String) -> Dictionary:
	if item_a_id.is_empty() or item_b_id.is_empty():
		return _fail("EMPTY_ITEM_ID")
	if item_a_id == item_b_id:
		return _fail("CANNOT_COMBINE_SAME_ITEM")
	if not has_item(item_a_id, 1):
		return _fail("ITEM_NOT_OWNED:" + item_a_id)
	if not has_item(item_b_id, 1):
		return _fail("ITEM_NOT_OWNED:" + item_b_id)

	var matched: Dictionary = {}
	for recipe_variant: Variant in _recipes.values():
		var r: Dictionary = recipe_variant as Dictionary
		var ra: String = str(r["item_a_id"])
		var rb: String = str(r["item_b_id"])
		if (ra == item_a_id and rb == item_b_id) or (ra == item_b_id and rb == item_a_id):
			matched = r
			break

	if matched.is_empty():
		return _fail("NO_COMBINE_RECIPE")

	var result_id: String = str(matched["result_item_id"])
	var result_qty: int = int(matched["result_quantity"])
	if not _catalog.has(result_id):
		return _fail("UNKNOWN_RESULT_ITEM:" + result_id)

	# Validação concluída: consome ingredientes e entrega resultado.
	remove_item(item_a_id, 1)
	remove_item(item_b_id, 1)
	add_item(result_id, result_qty)

	var result_item: ItemData = _catalog[result_id] as ItemData
	var payload: Dictionary = {
		"recipe_id": str(matched["recipe_id"]),
		"consumed": [item_a_id, item_b_id],
		"result_item_id": result_id,
		"result_display_name": result_item.display_name,
		"result_quantity": result_qty,
	}
	item_combined.emit(payload)
	return _ok(payload)


func clear_inventory() -> void:
	_quantities.clear()
	inventory_changed.emit(get_all_items())


## Exporta o mapa { item_id: quantity } para persistência no SaveSlotData v3.
func export_state() -> Dictionary:
	return _quantities.duplicate(true)


## Restaura o inventário a partir de um SaveSlotData v3, ignorando itens desconhecidos ou inválidos.
func import_state(saved_quantities: Dictionary) -> void:
	_quantities.clear()
	for key_variant: Variant in saved_quantities.keys():
		if not (key_variant is String):
			continue
		var item_id: String = key_variant as String
		if not _catalog.has(item_id):
			continue
		var qty_variant: Variant = saved_quantities[key_variant]
		if SaveSchemaMigrator.is_integer_number(qty_variant) and int(qty_variant) >= 1:
			_quantities[item_id] = int(qty_variant)
	inventory_changed.emit(get_all_items())


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
