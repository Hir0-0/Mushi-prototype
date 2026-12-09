extends GutTest

## Testes unitários do motor de diálogo ramificado (DialogueEngine):
## - Interjeições passivas das 12 skills ao entrar no nó.
## - Ramificação real entre sucesso e falha em testes ativos (determinísticos via fixed_roll).
## - Entrega de pistas no InvestigationJournal, flags narrativas e impacto em Sanidade.

var _skills: MentalSkills = null
var _stats: PlayerStats = null
var _journal: InvestigationJournal = null
var _engine: DialogueEngine = null


func before_each() -> void:
	_skills = MentalSkills.new({"perception": 4, "logic": 4, "empathy": 3})
	_stats = PlayerStats.new()
	_journal = InvestigationJournal.new()
	SampleCaseData.populate_journal_catalog(_journal)

	_engine = DialogueEngine.new()
	_engine.configure(_skills, _stats, _journal)


func test_passive_interjections_and_success_branch_grant_clue_and_flag() -> void:
	var start_res: Dictionary = _engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
	assert_true(bool(start_res["ok"]))
	assert_true(_engine.is_active())

	var snap: Dictionary = start_res["data"] as Dictionary
	var interjections: Array = snap["interjections"] as Array
	# perception (4+6=10 >= 8) e logic (4+6=10 >= 9) devem disparar ambas as interjeições passivas.
	assert_eq(interjections.size(), 2, "Ambas as interjeições passivas devem disparar com skills >= 4.")

	# Opção 0 = teste ativo de Empatia (dif 9). fixed_roll = 8 -> 8 + 3 = 11 >= 9 (sucesso).
	var choice_res: Dictionary = _engine.choose_option(0, 8)
	assert_true(bool(choice_res["ok"]))
	assert_false(bool(choice_res["data"]["ended"]))
	assert_eq(str(choice_res["data"]["snapshot"]["node_id"]), "calm_confession")
	assert_true(_journal.has_clue("survivor_testimony"), "Sucesso na conversa deve entregar a pista do sobrevivente.")
	assert_true(bool(_engine.get_flags().get("survivor_cooperated", false)))

	# Encerra o diálogo escolhendo a opção 0 do nó final.
	var end_res: Dictionary = _engine.choose_option(0)
	assert_true(bool(end_res["ok"]))
	assert_true(bool(end_res["data"]["ended"]))
	assert_false(_engine.is_active())


func test_failed_active_check_branches_to_failure_node_and_reduces_sanity() -> void:
	_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())

	# Opção 0 = teste de Empatia (dif 9). fixed_roll = 3 -> 3 + 3 = 6 < 9 (falha, -5 Sanidade).
	var fail_res: Dictionary = _engine.choose_option(0, 3)
	assert_true(bool(fail_res["ok"]))
	assert_eq(str(fail_res["data"]["snapshot"]["node_id"]), "panicked_refusal")
	assert_false(_journal.has_clue("survivor_testimony"), "Falha na persuasão não deve entregar a pista.")
	assert_eq(_stats.sanity, 95, "Falha no teste deve aplicar penalidade de -5 Sanidade.")
	assert_false(bool(_engine.get_flags().get("survivor_cooperated", true)))


func test_dialogue_fail_closed_choice_signal_order_and_check_summary_cleanup() -> void:
	# 1) start_dialogue deve emitir dialogue_started ANTES de node_entered.
	var signal_order: Array[String] = []
	_engine.dialogue_started.connect(func(_snap: Dictionary) -> void: signal_order.append("started"))
	_engine.node_entered.connect(func(_snap: Dictionary) -> void: signal_order.append("entered"))

	var malformed_dialogue: Dictionary = {
		"dialogue_id": "broken_case",
		"start_node": "n1",
		"nodes": {
			"n1": {
				"speaker": "Teste",
				"text": "Nó inicial",
				"choices": [
					{
						"text": "Escolha com skill inválida",
						"set_flags": {"should_not_persist": true},
						"sanity_delta": -10,
						"active_check": {"skill_id": "nonexistent_skill", "difficulty": 8},
						"success_next_id": "n1",
						"failure_next_id": "n1",
					},
					{
						"text": "Escolha com nó destino inexistente",
						"set_flags": {"should_not_persist_2": true},
						"sanity_delta": -10,
						"next_node_id": "missing_node",
					},
				],
			},
		},
	}

	assert_true(bool(_engine.start_dialogue(malformed_dialogue)["ok"]))
	assert_eq(signal_order, ["started", "entered"], "dialogue_started deve ser emitido antes de node_entered.")

	# 2) Escolha inválida (skill inexistente) não pode mutar flags nem Sanidade (fail-closed).
	var bad_skill_res: Dictionary = _engine.choose_option(0, 8)
	assert_false(bool(bad_skill_res["ok"]))
	assert_eq(_stats.sanity, 100, "Escolha falha por skill inválida não pode alterar Sanidade.")
	assert_false(_engine.get_flags().has("should_not_persist"), "Escolha falha não pode gravar flags.")

	# 3) Escolha com next_node_id inexistente não pode mutar flags nem Sanidade (fail-closed).
	var bad_next_res: Dictionary = _engine.choose_option(1)
	assert_false(bool(bad_next_res["ok"]))
	assert_eq(_stats.sanity, 100, "Escolha falha por nó destino inexistente não pode alterar Sanidade.")
	assert_false(_engine.get_flags().has("should_not_persist_2"), "Escolha falha não pode gravar flags.")

	# 4) Após encerrar um diálogo com active_check, last_check_summary deve ser limpo no snapshot inativo.
	_engine.end_dialogue()
	_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
	_engine.choose_option(0, 10)
	assert_ne(str(_engine.get_current_snapshot()["last_check_summary"]), "")
	_engine.end_dialogue()
	assert_eq(
		str(_engine.get_current_snapshot()["last_check_summary"]),
		"",
		"end_dialogue deve limpar last_check_summary para não vazar resultado de diálogo anterior."
	)


func test_dialogue_legacy_aliases_and_acteon_marker_below_50_percent() -> void:
	# 1) Mistura de chaves legadas, canônicas e valores inválidos (bool, null, float, NaN).
	_skills.apply_dict({
		"logic": 2,
		"mycelium_trail": 8,
		"empathy": 5,
		"pack_scent": true, # bool inválido não deve sobrescrever o alias legado válido (5)
		"perception": NAN,
		"surgical_hand": 6,
	})
	assert_eq(_skills.get_skill("mycelium_trail"), 8)
	assert_eq(_skills.get_skill("pack_scent"), 5)
	assert_eq(_skills.get_skill("surgical_hand"), 6)

	# 2) Em Sanidade < 50% (Actéon), interjeição passiva marca unreliable == true e resumo de teste ativo inclui ACTÉON.
	_stats.set_sanity(40)
	var start_res: Dictionary = _engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
	assert_true(bool(start_res["ok"]))
	var interjections: Array = (start_res["data"] as Dictionary)["interjections"] as Array
	assert_gt(interjections.size(), 0)
	assert_true(bool((interjections[0] as Dictionary)["unreliable"]), "Interjeição passiva em < 50% deve carregar unreliable == true.")

	var choice_res: Dictionary = _engine.choose_option(0, 8)
	assert_true(bool(choice_res["ok"]))
	assert_true(
		str((choice_res["data"]["snapshot"] as Dictionary)["last_check_summary"]).contains("ACTÉON"),
		"Resumo de teste ativo em Sanidade < 50% deve exibir marcador ACTÉON."
	)

