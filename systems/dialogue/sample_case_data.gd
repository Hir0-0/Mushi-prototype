class_name SampleCaseData
extends RefCounted

## Dados do caso demonstrativo (Ciclo 3 + alinhamento às 12 skills contaminadas da Issue #6).
##
## Usa exclusivamente os IDs canônicos oficiais de GAMEPLAY.md §5 (Ressalva 2),
## mantendo compatibilidade com carregamento JSON localizado do Ciclo 5.


## Registra todas as pistas e receitas de dedução do caso demonstrativo no diário.
static func populate_journal_catalog(journal: InvestigationJournal) -> void:
	if journal == null:
		return

	journal.register_clue_definition(ClueData.new({
		"clue_id": "mycelium_sample",
		"title": "Amostra de Micélio Dourado",
		"description": "Esporos densos colhidos no batente da porta. Reagem violentamente a agentes corrosivos.",
		"source": "Sala de Teste",
		"tags": ["biologico", "fungo"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "torn_note",
		"title": "Bilhete Rasgado do Médico",
		"description": "Anota que as placas quitinosas cedem ao soro ácido e que vibrações desorientam o enxame.",
		"source": "Sala de Teste",
		"tags": ["documento", "corrosivo"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "survivor_testimony",
		"title": "Depoimento do Sobrevivente",
		"description": "Ele afirma que o zumbido começou perto da caixa d'água, horas antes da neblina.",
		"source": "Sobrevivente Assustado",
		"tags": ["testemunho", "agua"],
	}))

	# Dedução CORRETA: Amostra de Micélio + Bilhete Rasgado -> vulnerabilidade química confirmada.
	journal.register_deduction_recipe({
		"deduction_id": "thermal_vulnerability",
		"clue_a_id": "mycelium_sample",
		"clue_b_id": "torn_note",
		"title": "Vulnerabilidade da Quitina ao Soro Corrosivo",
		"conclusion": "O micélio quitinoso cede sob agentes corrosivos — o Soro Corrosivo dissolve carapaças fechadas e abre crítico balístico.",
		"is_correct": true,
		"consequence_tag": "corrosive_weakness_confirmed",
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


## Retorna a árvore de diálogo ramificada do NPC sobrevivente usando as 12 skills contaminadas oficiais.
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
						"skill_id": "surgical_hand",
						"difficulty": 8,
						"text": "As unhas dele estão manchadas de ferrugem da tubulação — ele subiu até a caixa d'água recentemente.",
					},
					{
						"skill_id": "mycelium_trail",
						"difficulty": 9,
						"text": "Ele não apresenta micélio visível nas pupilas. Ainda está lúcido, apenas em choque.",
					},
				],
				"choices": [
					{
						"text": "Acalmar o sobrevivente e perguntar onde o zumbido começou.",
						"active_check": {
							"skill_id": "pack_scent",
							"difficulty": 9,
							"failure_sanity_delta": -5,
						},
						"success_next_id": "calm_confession",
						"failure_next_id": "panicked_refusal",
					},
					{
						"text": "Exigir respostas imediatamente mostrando o distintivo.",
						"active_check": {
							"skill_id": "badge_voice",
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
