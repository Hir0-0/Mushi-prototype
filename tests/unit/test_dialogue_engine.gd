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
