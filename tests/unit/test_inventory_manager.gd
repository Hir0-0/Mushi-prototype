extends GutTest

## Testes unitários do InventoryManager (Ciclo 4):
## - Adição, remoção, uso no mundo (PlayerStats) e combinação A+B == B+A.
## - Ressalva 1: uso em combate encapsulado via CombatManager.execute_external_card() (fail-closed).
## - Integração opcional de itens exigidos/consumidos em DialogueEngine.

var _inv: InventoryManager = null
var _stats: PlayerStats = null


func before_each() -> void:
	_inv = InventoryManager.new()
	LootTable.populate_default_catalog(_inv)
	_stats = PlayerStats.new()


func test_world_item_usage_and_order_independent_crafting() -> void:
	_stats.set_hp(50)
	_stats.set_stamina(40)
	_inv.add_item("field_bandage", 1)
	_inv.add_item("energy_ration", 1)

	var use_hp: Dictionary = _inv.use_item_in_world("field_bandage", _stats)
	assert_true(bool(use_hp["ok"]))
	assert_eq(_stats.hp, 75)
	assert_eq(_inv.get_item_count("field_bandage"), 0)

	var use_stm: Dictionary = _inv.use_item_in_world("energy_ration", _stats)
	assert_true(bool(use_stm["ok"]))
	assert_eq(_stats.stamina, 70)

	# Combinação independente da ordem: dry_cloth + alcohol_flask == molotov_improvised.
	_inv.add_item("alcohol_flask", 1)
	_inv.add_item("dry_cloth", 1)
	var crafted: Dictionary = _inv.combine_items("dry_cloth", "alcohol_flask")
	assert_true(bool(crafted["ok"]))
	assert_eq(str(crafted["data"]["result_item_id"]), "molotov_improvised")
	assert_eq(_inv.get_item_count("alcohol_flask"), 0)
	assert_eq(_inv.get_item_count("dry_cloth"), 0)
	assert_eq(_inv.get_item_count("molotov_improvised"), 1)

	# Materiais/ferramentas de combate não podem ser usados no mundo.
	var blocked_world: Dictionary = _inv.use_item_in_world("molotov_improvised", _stats)
	assert_false(bool(blocked_world["ok"]))
	assert_eq(blocked_world["error"], "ITEM_NOT_USABLE_IN_WORLD")
	assert_eq(_inv.get_item_count("molotov_improvised"), 1, "Falha não pode consumir o item.")


func test_combat_item_usage_delegates_to_combat_manager_and_is_fail_closed() -> void:
	var combat: CombatManager = CombatManager.new()
	var sporling: CombatEnemy = CombatEnemy.create_sporling_worker("s1")
	sporling.hp = 30 # Coquetel corrosivo causa 30 em Carapaça Leve -> abate e gera VICTORY!
	combat.start_combat(_stats, [sporling])

	_inv.add_item("molotov_improvised", 1)

	# Se faltar AP (1 < 2 AP), CombatManager recusa e o inventário NÃO consome o item.
	_stats.set_ap(1)
	var fail_ap: Dictionary = _inv.use_item_in_combat("molotov_improvised", combat, "s1")
	assert_false(bool(fail_ap["ok"]))
	assert_eq(fail_ap["error"], "INSUFFICIENT_AP")
	assert_eq(_inv.get_item_count("molotov_improvised"), 1, "Item não pode ser consumido quando CombatManager recusa por AP.")

	# Com AP suficiente, CombatManager resolve dano elemental, emite sinais e decreta VICTORY.
	_stats.set_ap(4)
	watch_signals(combat)
	var ok_use: Dictionary = _inv.use_item_in_combat("molotov_improvised", combat, "s1")
	assert_true(bool(ok_use["ok"]))
	assert_eq(_inv.get_item_count("molotov_improvised"), 0, "Item deve ser consumido após execução bem-sucedida.")
	assert_eq(_stats.ap, 2, "AP deve ser consumido pelo CombatManager.")
	assert_eq(combat.get_state(), CombatTypes.CombatState.VICTORY)
	assert_signal_emitted(combat, "action_resolved")
	assert_signal_emitted(combat, "combat_ended")


func test_dialogue_engine_optional_inventory_requirement_and_consumption() -> void:
	var skills: MentalSkills = MentalSkills.new()
	var engine: DialogueEngine = DialogueEngine.new()
	engine.configure(skills, _stats)
	engine.set_inventory_provider(_inv)

	var dlg: Dictionary = {
		"dialogue_id": "valve_door_test",
		"start_node": "gate",
		"nodes": {
			"gate": {
				"speaker": "Válvula Enferrujada",
				"text": "A passagem exige uma chave.",
				"choices": [
					{
						"text": "Usar Chave da Válvula",
						"consume_item_id": "rusty_valve_key",
						"set_flags": {"valve_opened": true},
						"next_node_id": "",
					},
				],
			},
		},
	}
	engine.start_dialogue(dlg)

	# Sem a chave no inventário: fail-closed sem mutar flags.
	var missing: Dictionary = engine.choose_option(0)
	assert_false(bool(missing["ok"]))
	assert_eq(missing["error"], "MISSING_REQUIRED_ITEM:rusty_valve_key")
	assert_false(engine.get_flags().has("valve_opened"))

	# Com a chave: opção passa, consome item e grava flag.
	_inv.add_item("rusty_valve_key", 1)
	var opened: Dictionary = engine.choose_option(0)
	assert_true(bool(opened["ok"]))
	assert_eq(_inv.get_item_count("rusty_valve_key"), 0)
	assert_true(bool(engine.get_flags().get("valve_opened", false)))


func test_dialogue_engine_validates_both_required_and_consumed_items() -> void:
	var skills: MentalSkills = MentalSkills.new()
	var engine: DialogueEngine = DialogueEngine.new()
	engine.configure(skills, _stats)
	engine.set_inventory_provider(_inv)

	var dlg: Dictionary = {
		"dialogue_id": "seal_ritual_test",
		"start_node": "altar",
		"nodes": {
			"altar": {
				"speaker": "Válvula Selada",
				"text": "Exige possuir a chave e gastar álcool para dissolver o esporo.",
				"choices": [
					{
						"text": "Limpar e abrir",
						"required_item_id": "rusty_valve_key",
						"consume_item_id": "alcohol_flask",
						"set_flags": {"seal_broken": true},
						"next_node_id": "",
					},
				],
			},
		},
	}
	engine.start_dialogue(dlg)

	# Possui apenas o item consumível, mas falta o item-chave obrigatório: deve falhar sem consumir nada.
	_inv.add_item("alcohol_flask", 1)
	var missing_key: Dictionary = engine.choose_option(0)
	assert_false(bool(missing_key["ok"]), "Opção deve falhar quando faltar required_item_id mesmo possuindo consume_item_id.")
	assert_eq(missing_key["error"], "MISSING_REQUIRED_ITEM:rusty_valve_key")
	assert_eq(_inv.get_item_count("alcohol_flask"), 1, "Falha não pode consumir consume_item_id.")
	assert_false(engine.get_flags().has("seal_broken"))

	# Possuindo ambos: passa, consome apenas alcohol_flask e preserva rusty_valve_key.
	_inv.add_item("rusty_valve_key", 1)
	var ok_res: Dictionary = engine.choose_option(0)
	assert_true(bool(ok_res["ok"]))
	assert_eq(_inv.get_item_count("alcohol_flask"), 0)
	assert_eq(_inv.get_item_count("rusty_valve_key"), 1, "required_item_id não deve ser consumido.")
	assert_true(bool(engine.get_flags().get("seal_broken", false)))


func test_register_combine_recipe_rejects_same_item_ids() -> void:
	var registered: bool = _inv.register_combine_recipe({
		"recipe_id": "invalid_self_combine",
		"item_a_id": "alcohol_flask",
		"item_b_id": "alcohol_flask",
		"result_item_id": "molotov_improvised",
		"result_quantity": 1,
	})
	assert_false(registered, "Receita com item_a_id == item_b_id contradiz combine_items() e deve ser rejeitada.")


