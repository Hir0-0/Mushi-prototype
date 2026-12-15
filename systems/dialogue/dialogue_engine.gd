class_name DialogueEngine
extends RefCounted

## Motor de diálogo ramificado orientado a dados (compatível com JSON do Ciclo 5).
##
## Suporta:
## - Interjeições passivas das 12 skills mentais ao entrar em cada nó (Disco Elysium-like).
## - Escolhas com testes ativos de skill (2d6 + nível - penalidade de Sanidade) ramificando
##   entre success_next_id e failure_next_id.
## - Concessão automática de pistas no InvestigationJournal, flags narrativas e impacto em Sanidade.

signal dialogue_started(snapshot: Dictionary)
signal node_entered(snapshot: Dictionary)
signal check_resolved(check_result: Dictionary)
signal dialogue_ended(dialogue_id: String, flags: Dictionary)

var _active: bool = false
var _dialogue_id: String = ""
var _nodes: Dictionary = {}
var _current_node_id: String = ""
var _skills: MentalSkills = null
var _stats: PlayerStats = null
var _journal: InvestigationJournal = null
var _inventory: InventoryManager = null
var _localization: LocalizationManager = null
var _flags: Dictionary = {}
var _current_interjections: Array[Dictionary] = []
var _last_check_summary: String = ""


## Configura as referências de domínio injetadas (dependências fluem para dentro).
func configure(
	skills: MentalSkills,
	stats: PlayerStats,
	journal: InvestigationJournal = null
) -> void:
	_skills = skills
	_stats = stats
	_journal = journal


## Injeta opcionalmente o InventoryManager para escolhas que exigem ou consomem itens (Ciclo 4).
func set_inventory_provider(inventory: InventoryManager) -> void:
	_inventory = inventory


## Injeta opcionalmente o LocalizationManager para resolver chaves JSON narrativas (Ciclo 5).
func set_localization_provider(localization: LocalizationManager) -> void:
	_localization = localization


## Inicia uma árvore de diálogo a partir de um Dictionary estruturado.
## Formato esperado: { "dialogue_id": String, "start_node": String, "nodes": Dictionary }.
func start_dialogue(dialogue_data: Dictionary) -> Dictionary:
	if _skills == null or _stats == null:
		return _fail("DIALOGUE_ENGINE_NOT_CONFIGURED")

	var d_id: String = str(dialogue_data.get("dialogue_id", ""))
	var start_id: String = str(dialogue_data.get("start_node", ""))
	var nodes_raw: Variant = dialogue_data.get("nodes", null)

	if d_id.is_empty() or start_id.is_empty() or not (nodes_raw is Dictionary):
		return _fail("INVALID_DIALOGUE_PAYLOAD")

	var nodes_dict: Dictionary = nodes_raw as Dictionary
	if not nodes_dict.has(start_id):
		return _fail("MISSING_START_NODE:" + start_id)

	_dialogue_id = d_id
	_nodes = nodes_dict.duplicate(true)
	_active = true
	_last_check_summary = ""

	# Causa raiz (fix): prepara o nó inicial e emite dialogue_started antes de node_entered (ordem lógica de eventos).
	var snapshot: Dictionary = _enter_node(start_id, false)
	dialogue_started.emit(snapshot)
	node_entered.emit(snapshot)
	return _ok(snapshot)


## Seleciona uma opção do nó atual. Aceita fixed_roll (2..12) para testes GUT determinísticos.
func choose_option(option_index: int, fixed_roll: int = -1) -> Dictionary:
	if not _active:
		return _fail("DIALOGUE_NOT_ACTIVE")

	var node: Dictionary = _nodes.get(_current_node_id, {}) as Dictionary
	var choices: Array = node.get("choices", []) as Array
	if option_index < 0 or option_index >= choices.size():
		return _fail("INVALID_CHOICE_INDEX")

	var choice: Dictionary = choices[option_index] as Dictionary
	var next_id: String = str(choice.get("next_node_id", ""))
	var check_info: Dictionary = {}
	var has_active_check: bool = choice.has("active_check") and choice["active_check"] is Dictionary
	var fail_sanity: int = 0
	var check_summary: String = ""

	# Causa raiz (fix): valida required_item_id e consume_item_id de forma independente ANTES de
	# mutar estado ou rolar skill, evitando ignorar o item-chave quando ambos estão presentes.
	var required_item_id: String = str(choice.get("required_item_id", ""))
	var consume_item_id: String = str(choice.get("consume_item_id", ""))
	if not required_item_id.is_empty():
		if _inventory == null or not _inventory.has_item(required_item_id, 1):
			return _fail("MISSING_REQUIRED_ITEM:" + required_item_id)
	if not consume_item_id.is_empty():
		if _inventory == null or not _inventory.has_item(consume_item_id, 1):
			return _fail("MISSING_REQUIRED_ITEM:" + consume_item_id)

	# Causa raiz (fix): valida skill_id e nó de destino ANTES de mutar flags ou Sanidade (princípio fail-closed).
	var choice_sanity_delta: int = int(choice.get("sanity_delta", 0))
	var effective_sanity: int = clampi(_stats.sanity + choice_sanity_delta, 0, _stats.max_sanity)

	if has_active_check:
		var req: Dictionary = choice["active_check"] as Dictionary
		var skill_id: String = str(req.get("skill_id", ""))
		var difficulty: int = int(req.get("difficulty", 10))
		check_info = _skills.roll_active_check(skill_id, difficulty, effective_sanity, fixed_roll, _stats.max_sanity)
		if not bool(check_info.get("ok", false)):
			return _fail(str(check_info.get("error", "INVALID_SKILL_CHECK")))

		var passed: bool = bool(check_info["passed"])
		# Causa raiz (fix): propaga marcador Actéon (< 50%) também no resumo de testes ativos.
		var acteon_tag: String = " | ACTÉON" if bool(check_info.get("unreliable", false)) else ""
		check_summary = "[%s: %s (%d vs %d)%s]" % [
			str(check_info["skill_label"]),
			"SUCESSO" if passed else "FALHA",
			int(check_info["total"]),
			difficulty,
			acteon_tag,
		]
		if passed:
			next_id = str(choice.get("success_next_id", next_id))
		else:
			next_id = str(choice.get("failure_next_id", next_id))
			fail_sanity = int(req.get("failure_sanity_delta", 0))

	if not next_id.is_empty() and not _nodes.has(next_id):
		return _fail("UNKNOWN_NEXT_NODE:" + next_id)

	# Todas as validações passaram: consome item (se houver) e aplica efeitos colaterais de forma consistente.
	if not consume_item_id.is_empty() and _inventory != null:
		_inventory.remove_item(consume_item_id, 1)

	_apply_flags(choice.get("set_flags", {}) as Dictionary)
	if choice_sanity_delta != 0:
		_stats.set_sanity(_stats.sanity + choice_sanity_delta)
	var choice_erase_count: int = int(choice.get("erase_recent_deductions", 0))
	if choice_erase_count > 0 and _journal != null:
		_journal.erase_recent_deductions(choice_erase_count)

	if has_active_check:
		_last_check_summary = check_summary
		check_resolved.emit(check_info)
		if fail_sanity != 0:
			_stats.set_sanity(_stats.sanity + fail_sanity)
	else:
		_last_check_summary = ""

	# Se o destino for vazio, encerra o diálogo normalmente.
	if next_id.is_empty():
		var finished_id: String = _dialogue_id
		end_dialogue()
		return _ok({
			"ended": true,
			"dialogue_id": finished_id,
			"check_result": check_info,
			"snapshot": get_current_snapshot(),
		})

	var next_snapshot: Dictionary = _enter_node(next_id)
	return _ok({
		"ended": false,
		"dialogue_id": _dialogue_id,
		"check_result": check_info,
		"snapshot": next_snapshot,
	})


## Encerra o diálogo atual preservando as flags narrativas acumuladas na campanha.
func end_dialogue() -> void:
	if not _active:
		return
	var finished_id: String = _dialogue_id
	_active = false
	_current_node_id = ""
	_current_interjections.clear()
	# Causa raiz (fix): limpa o resumo do último teste ao encerrar para não vazar no snapshot inativo.
	_last_check_summary = ""
	dialogue_ended.emit(finished_id, _flags.duplicate(true))


func is_active() -> bool:
	return _active


func get_flags() -> Dictionary:
	return _flags.duplicate(true)


## Define uma única flag narrativa validando o valor primitivo (fail-closed).
func set_flag(key: String, value: Variant) -> bool:
	if key.is_empty() or not SaveSchemaMigrator.is_primitive_flag_value(value):
		return false
	_flags[key] = value
	return true


## Lê o valor de uma flag narrativa com fallback seguro.
func get_flag(key: String, default_value: Variant = null) -> Variant:
	if _flags.has(key):
		return _flags[key]
	return default_value


## Restaura flags narrativas (ex.: ao carregar SaveSlotData v2), aceitando apenas primitivos válidos.
func set_flags(saved_flags: Dictionary) -> void:
	_flags.clear()
	for key_variant: Variant in saved_flags.keys():
		if key_variant is String and not (key_variant as String).is_empty():
			var val: Variant = saved_flags[key_variant]
			if SaveSchemaMigrator.is_primitive_flag_value(val):
				_flags[key_variant as String] = val


## Retorna o estado atual do diálogo pronto para renderização no InvestigationHUD e testes GUT.
func get_current_snapshot() -> Dictionary:
	var san_state: int = (
		SanityRules.get_state(_stats.sanity, _stats.max_sanity)
		if _stats != null
		else SanityRules.SanityState.LUCID
	)
	if not _active or not _nodes.has(_current_node_id):
		return {
			"active": false,
			"dialogue_id": "",
			"node_id": "",
			"speaker": "",
			"text": "",
			"interjections": [],
			"choices": [],
			"last_check_summary": _last_check_summary,
			"sanity_state": san_state,
		}

	var node: Dictionary = _nodes[_current_node_id] as Dictionary
	var formatted_choices: Array[Dictionary] = []
	var raw_choices: Array = node.get("choices", []) as Array
	for idx: int in range(raw_choices.size()):
		var c: Dictionary = raw_choices[idx] as Dictionary
		var label_text: String = _resolve_localized_text(c, "text", "Continuar")
		var has_check: bool = c.has("active_check") and c["active_check"] is Dictionary
		if has_check:
			var req: Dictionary = c["active_check"] as Dictionary
			var sk_label: String = MentalSkills.get_skill_label(str(req.get("skill_id", "")))
			label_text = "[%s Dif %d] %s" % [sk_label, int(req.get("difficulty", 10)), label_text]
		formatted_choices.append({
			"index": idx,
			"text": label_text,
			"has_active_check": has_check,
		})

	return {
		"active": true,
		"dialogue_id": _dialogue_id,
		"node_id": _current_node_id,
		"speaker": str(node.get("speaker", "")),
		"text": _resolve_localized_text(node, "text", ""),
		"interjections": _current_interjections.duplicate(true),
		"choices": formatted_choices,
		"last_check_summary": _last_check_summary,
		"sanity_state": san_state,
	}


func _enter_node(node_id: String, emit_signal: bool = true) -> Dictionary:
	_current_node_id = node_id
	_current_interjections.clear()
	var node: Dictionary = _nodes[node_id] as Dictionary

	# 1) Aplica flags, impacto em Sanidade e eventual efeito Letes vinculados ao nó.
	_apply_flags(node.get("set_flags", {}) as Dictionary)
	var node_sanity_delta: int = int(node.get("sanity_delta", 0))
	if node_sanity_delta != 0:
		_stats.set_sanity(_stats.sanity + node_sanity_delta)
	var node_erase_count: int = int(node.get("erase_recent_deductions", 0))
	if node_erase_count > 0 and _journal != null:
		_journal.erase_recent_deductions(node_erase_count)

	# 2) Entrega pistas vinculadas ao nó no diário de investigação.
	if _journal != null and node.has("grant_clue_ids") and node["grant_clue_ids"] is Array:
		for clue_id_variant: Variant in (node["grant_clue_ids"] as Array):
			if clue_id_variant is String:
				_journal.add_clue_by_id(clue_id_variant as String)

	# 2b) Entrega itens-chave vinculados ao nó no inventário (sem duplicar se já possuído).
	if _inventory != null and node.has("grant_item_ids") and node["grant_item_ids"] is Array:
		for item_id_variant: Variant in (node["grant_item_ids"] as Array):
			if item_id_variant is String and not (item_id_variant as String).is_empty():
				var item_id: String = item_id_variant as String
				if not _inventory.has_item(item_id, 1):
					_inventory.add_item(item_id, 1)

	# 2c) Entrega lotes empilháveis (ex.: munição .38: 2 balas no Carro + 4 na Delegacia).
	if _inventory != null and node.has("grant_items") and node["grant_items"] is Array:
		for item_entry_var: Variant in (node["grant_items"] as Array):
			if not (item_entry_var is Dictionary):
				continue
			var item_entry: Dictionary = item_entry_var as Dictionary
			var item_id: String = str(item_entry.get("item_id", ""))
			var qty: int = int(item_entry.get("quantity", 1))
			if not item_id.is_empty() and qty > 0:
				_inventory.add_item(item_id, qty)

	# 3) Avalia interjeições passivas das 12 skills mentais (propagando instabilidade Actéon < 50%).
	if node.has("passive_checks") and node["passive_checks"] is Array:
		for check_variant: Variant in (node["passive_checks"] as Array):
			if not (check_variant is Dictionary):
				continue
			var check_def: Dictionary = check_variant as Dictionary
			var skill_id: String = str(check_def.get("skill_id", ""))
			var difficulty: int = int(check_def.get("difficulty", 8))
			var check_res: Dictionary = _skills.check_passive(skill_id, difficulty, _stats.sanity, _stats.max_sanity)
			if bool(check_res.get("ok", false)) and bool(check_res.get("passed", false)):
				_current_interjections.append({
					"skill_id": str(check_res.get("skill_id", skill_id)),
					"skill_label": str(check_res["skill_label"]),
					"text": _resolve_localized_text(check_def, "text", ""),
					"unreliable": bool(check_res.get("unreliable", false)),
				})
				var bonus_clue: String = str(check_def.get("grant_clue_id", ""))
				if _journal != null and not bonus_clue.is_empty():
					_journal.add_clue_by_id(bonus_clue)

	var snapshot: Dictionary = get_current_snapshot()
	if emit_signal:
		node_entered.emit(snapshot)
	return snapshot


func _resolve_localized_text(entry: Dictionary, text_field: String, default_text: String) -> String:
	if _localization != null:
		var base_key: String = str(entry.get("text_key_base", ""))
		if not base_key.is_empty() and _stats != null:
			return _localization.tr_narrative_for_sanity(base_key, _stats.sanity, _stats.max_sanity)
		var direct_key: String = str(entry.get("text_key", ""))
		if not direct_key.is_empty():
			return _localization.tr_narrative(direct_key)
	return str(entry.get(text_field, default_text))


func _apply_flags(new_flags: Dictionary) -> void:
	for key_variant: Variant in new_flags.keys():
		if key_variant is String and not (key_variant as String).is_empty():
			var val: Variant = new_flags[key_variant]
			if SaveSchemaMigrator.is_primitive_flag_value(val):
				_flags[key_variant as String] = val


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
