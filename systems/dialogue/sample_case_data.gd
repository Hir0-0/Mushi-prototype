class_name SampleCaseData
extends RefCounted

## Dados do caso demonstrativo do Ciclo 3 (pistas, receitas de dedução e diálogo de NPC).
##
## Estruturado em dicionários puros compatíveis com o futuro carregamento via JSON
## localizado no Ciclo 5.


## Registra todas as pistas e receitas de dedução do caso demonstrativo no diário.
static func populate_journal_catalog(journal: InvestigationJournal) -> void:
	if journal == null:
		return

	journal.register_clue_definition(ClueData.new({
		"clue_id": "mycelium_sample",
		"title": "Amostra de Micélio Dourado",
		"description": "Esporos densos colhidos no batente da porta. Reagem violentamente ao calor.",
		"source": "Sala de Teste",
		"tags": ["biologico", "fungo"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "torn_note",
		"title": "Bilhete Rasgado do Médico",
		"description": "Anota que os infectados evitam a caldeira do subsolo e perdem coordenação com fumaça quente.",
		"source": "Sala de Teste",
		"tags": ["documento", "calor"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "survivor_testimony",
		"title": "Depoimento do Sobrevivente",
		"description": "Ele afirma que o zumbido começou perto da caixa d'água, horas antes da neblina.",
		"source": "Sobrevivente Assustado",
		"tags": ["testemunho", "agua"],
	}))

	# Dedução CORRETA: Amostra de Micélio + Bilhete Rasgado -> vulnerabilidade térmica confirmada.
	journal.register_deduction_recipe({
		"deduction_id": "thermal_vulnerability",
		"clue_a_id": "mycelium_sample",
		"clue_b_id": "torn_note",
		"title": "Vulnerabilidade Térmica do Fungo",
		"conclusion": "O micélio entra em colapso sob calor intenso — armas incendiárias amplificam o dano contra operários esporulados.",
		"is_correct": true,
		"consequence_tag": "fire_weakness_confirmed",
	})

	# Dedução INCORRETA (prevista no GDD): Micélio + Depoimento -> hipótese precipitada.
	journal.register_deduction_recipe({
		"deduction_id": "hasty_water_theory",
		"clue_a_id": "mycelium_sample",
		"clue_b_id": "survivor_testimony",
		"title": "Hipótese Precipitada da Caixa d'Água",
		"conclusion": "Você concluiu que o contágio vem apenas da água potável — subestimar os esporos no ar pode tornar o próximo encontro mais perigoso.",
		"is_correct": false,
		"consequence_tag": "harder_encounter_risk",
	})


## Retorna a árvore de diálogo ramificada do NPC sobrevivente da sala de teste.
static func build_survivor_dialogue() -> Dictionary:
	return {
		"dialogue_id": "survivor_intro_case",
		"start_node": "greeting",
		"nodes": {
			"greeting": {
				"speaker": "Sobrevivente Assustado",
				"text": "Não chegue perto! Se você respirou a poeira lá fora, já está ouvindo o estalo dentro dos ossos...",
				"passive_checks": [
					{
						"skill_id": "perception",
						"difficulty": 8,
						"text": "As unhas dele estão manchadas de ferrugem da tubulação — ele subiu até a caixa d'água recentemente.",
					},
					{
						"skill_id": "logic",
						"difficulty": 9,
						"text": "Ele não apresenta micélio visível nas pupilas. Ainda está lúcido, apenas em choque.",
					},
				],
				"choices": [
					{
						"text": "Acalmar o sobrevivente e perguntar onde o zumbido começou.",
						"active_check": {
							"skill_id": "empathy",
							"difficulty": 9,
							"failure_sanity_delta": -5,
						},
						"success_next_id": "calm_confession",
						"failure_next_id": "panicked_refusal",
					},
					{
						"text": "Exigir respostas imediatamente mostrando o distintivo.",
						"active_check": {
							"skill_id": "authority",
							"difficulty": 10,
							"failure_sanity_delta": -5,
						},
						"success_next_id": "calm_confession",
						"failure_next_id": "panicked_refusal",
					},
					{
						"text": "Recuar em silêncio por enquanto.",
						"next_node_id": "",
					},
				],
			},
			"calm_confession": {
				"speaker": "Sobrevivente Assustado",
				"text": "Certo... certo, detetive. Tudo começou perto da caixa d'água antes da neblina descer. Ouvi passos com casca raspando no metal.",
				"grant_clue_ids": ["survivor_testimony"],
				"set_flags": {"survivor_cooperated": true},
				"choices": [
					{
						"text": "Anotar no diário e encerrar a conversa.",
						"next_node_id": "",
					},
				],
			},
			"panicked_refusal": {
				"speaker": "Sobrevivente Assustado",
				"text": "Você fala exatamente como eles! Fique longe de mim — o fungo já está falando pela sua boca!",
				"set_flags": {"survivor_cooperated": false},
				"choices": [
					{
						"text": "Respirar fundo e encerrar a conversa.",
						"next_node_id": "",
					},
				],
			},
		},
	}
