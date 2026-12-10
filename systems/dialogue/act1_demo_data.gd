class_name Act1DemoData
extends RefCounted

## Catálogo narrativo e investigativo do Ato 1 da Demo MVP (Frente A — Issue #9).
##
## Alinhado a docs/design/DIALOGUES/bar_local.md, npc_cotidianos_hub.md,
## radio_am_e_telefone.md e DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (§5).
## Aditivo sobre SampleCaseData: não altera nenhuma pista/diálogo legado dos Ciclos 3–5.


## Registra as pistas e deduções oficiais do Ato 1 no InvestigationJournal.
static func populate_journal_catalog(journal: InvestigationJournal) -> void:
	if journal == null:
		return

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_emily_letter",
		"title": "Carta de Emily Vance",
		"description": "Emily menciona caminhões da Hesperia subindo a serra à noite e pede que John procure respostas em Ashpine.",
		"source": "Chegada em Ashpine",
		"tags": ["emily", "hesperia"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_lot_84",
		"title": "Etiqueta de Lote: 84",
		"description": "Prancheta manchada junto aos tambores químicos no Galpão da Cooperativa: 'LOTE 84 — ARMAZENAMENTO INTERNO'.",
		"source": "Galpão da Cooperativa",
		"tags": ["cooperativa", "codigo"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_lot_07",
		"title": "Registro de Entrega: Mês 07",
		"description": "Canhoto na mesa do escritório com carimbo de julho ('07') e assinatura rubricada do Xerife Graves.",
		"source": "Galpão da Cooperativa",
		"tags": ["cooperativa", "codigo"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_lot_tk",
		"title": "Crachá Quebrado: TK",
		"description": "Crachá metálico caído perto do ralo de resina com as iniciais gravadas 'TK'.",
		"source": "Galpão da Cooperativa",
		"tags": ["cooperativa", "codigo"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_missing_persons_files",
		"title": "Fichas dos Desaparecidos",
		"description": "Dezenas de moradores sumidos em Ashpine — incluindo um Kowalski e clientes da Delgado's General Store.",
		"source": "Armário 84-07-TK",
		"tags": ["desaparecidos", "kowalski", "hesperia"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_bar_interrogation",
		"title": "Confissão de Martha Kowalski",
		"description": "Os caminhões da Hesperia despejavam tambores perto da nascente toda quinta à noite com aval do Xerife Graves.",
		"source": "The Rusty Lantern",
		"tags": ["bar", "despejo", "graves"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_miasma_barrier",
		"title": "Barreira de Miasma da Encosta",
		"description": "Uma névoa verde-âmbar densa fecha a subida além da Trilha da Encosta. Exige síntese de filtro respiratório.",
		"source": "Trilha da Encosta",
		"tags": ["miasma", "trilha"],
	}))

	journal.register_deduction_recipe({
		"deduction_id": "deduction_hesperia_coverup",
		"clue_a_id": "clue_missing_persons_files",
		"clue_b_id": "clue_bar_interrogation",
		"title": "Acordo de Silêncio: Hesperia e Xerife Graves",
		"conclusion": "O desaparecimento de moradores está ligado aos despejos noturnos da Hesperia cobertos pelo Xerife Graves.",
		"is_correct": true,
		"consequence_tag": "act1_hesperia_coverup_confirmed",
	})


## Interação 1 no The Rusty Lantern: Martha, Clara (entrega coop_keys) e chegada do Xerife Graves.
static func build_bar_arrival_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_bar_arrival",
		"start_node": "martha_greeting",
		"nodes": {
			"martha_greeting": {
				"speaker": "Martha & Clara Kowalski",
				"text": "MARTHA: Não conhecemos nenhuma Emily, forasteiro. Aqui dentro você bebe ou vai embora.\nCLARA (sussurrando atrás do balcão): Ninguém da Hesperia desce até a rua desde que os caminhões começaram a subir à noite...",
				"passive_checks": [
					{
						"skill_id": "hive_hum",
						"difficulty": 8,
						"text": "Martha está apavorada, não cúmplice — ela tenta proteger a filha antes que o xerife apareça.",
					},
					{
						"skill_id": "pack_scent",
						"difficulty": 9,
						"text": "Clara observa sua reação pelo reflexo das garrafas; ela quer entregar algo sem que a mãe veja.",
					},
				],
				"choices": [
					{
						"text": "[Conciliador] Não quero problema com a cidade. Só preciso saber se Emily está segura.",
						"next_node_id": "clara_drops_keys",
						"set_flags": {"bar_tone_conciliatory": true},
					},
					{
						"text": "[Mostrar Carta de Emily] Ela pediu minha ajuda antes de sumir.",
						"required_item_id": "emily_letter",
						"next_node_id": "clara_drops_keys",
						"set_flags": {"showed_emily_letter": true},
					},
					{
						"text": "[Autoridade] Já lidei com muita gente escondendo o óbvio. Onde ela está?",
						"active_check": {
							"skill_id": "badge_voice",
							"difficulty": 10,
							"failure_sanity_delta": -5,
						},
						"success_next_id": "clara_drops_keys",
						"failure_next_id": "clara_drops_keys",
						"set_flags": {"bar_hostility": 1},
					},
				],
			},
			"clara_drops_keys": {
				"speaker": "Clara Kowalski & Xerife Arthur Graves",
				"text": "Clara deixa cair um molho de chaves com a etiqueta 'COOPERATIVA - ARQUIVO': «Veja os arquivos antigos ao norte antes que ele volte.»\nO sino da porta bate com força. XERIFE GRAVES: «Eu sei quem você é, John Mercer. Volte para a capital amanhã de manhã.»",
				"grant_item_ids": ["coop_keys"],
				"set_flags": {
					"got_coop_keys": true,
					"met_sheriff_graves": true,
				},
				"choices": [
					{
						"text": "Recolher discretamente as chaves da Cooperativa e encerrar.",
						"next_node_id": "",
					},
				],
			},
		},
	}


## Interação 2 no Bar após resolver 84-07-TK e trazer as Fichas dos Desaparecidos.
static func build_bar_post_coop_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_bar_post_coop",
		"start_node": "martha_confrontation",
		"nodes": {
			"martha_confrontation": {
				"speaker": "Martha Kowalski",
				"text": "JOHN: Há dezenas de nomes no arquivo da cooperativa, Martha — inclusive um Kowalski.\nMARTHA (a voz falha): Abaixe a voz... Meu irmão subiu para checar os poços há três semanas. Os caminhões da Hesperia despejavam tambores perto da nascente com assinatura do Arthur.",
				"grant_clue_ids": ["clue_bar_interrogation"],
				"set_flags": {"bar_interrogated_post_coop": true},
				"passive_checks": [
					{
						"skill_id": "plague_taxonomy",
						"difficulty": 8,
						"text": "Pupilas de Clara dilatadas sob a lâmpada âmbar; poeira pálida na barra do avental (Estágio 1->2).",
					},
				],
				"choices": [
					{
						"text": "Prometer investigar a Trilha da Encosta e manter o Bar e a Bancada abertos.",
						"next_node_id": "",
						"set_flags": {"bar_ally_secured": true},
					},
				],
			},
		},
	}


## Telefone de Disco do Bar: ligação com o Capitão Frank Miller (Tirésias).
static func build_bar_phone_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_bar_phone_miller",
		"start_node": "miller_line",
		"nodes": {
			"miller_line": {
				"speaker": "Telefone de Disco — Cap. Frank Miller",
				"text": "CAP. MILLER (chiado forte): «John? Essa linha está quase morta. O que você encontrou em Ashpine?»",
				"choices": [
					{
						"text": "Contar a verdade sobre Emily, a Hesperia e os esporos.",
						"next_node_id": "miller_truth",
						"set_flags": {"miller_told_truth": true, "called_captain_miller": true},
					},
					{
						"text": "Minimizar — dizer que é apenas um desaparecimento local.",
						"next_node_id": "miller_minimize",
						"set_flags": {"miller_told_truth": false, "called_captain_miller": true},
					},
				],
			},
			"miller_truth": {
				"speaker": "Cap. Frank Miller",
				"text": "«A Hesperia pressionou a capital para enterrar qualquer inquérito. Eles deixaram a carta chegar até você para culpar um ex-detetive se algo vazasse. Saia antes que fechem a estrada.»",
				"choices": [
					{"text": "Desligar o telefone de disco.", "next_node_id": ""},
				],
			},
			"miller_minimize": {
				"speaker": "Cap. Frank Miller",
				"text": "«Não minta para quem te tirou da sarjeta, garoto. Sem fatos claros não consigo segurar a quarentena estadual.»",
				"choices": [
					{"text": "Desligar o telefone de disco.", "next_node_id": ""},
				],
			},
		},
	}


## Rádio AM 91.4 no Bar: boletim dinâmico de Nora Bell (integrado ao WorldStateManager).
static func build_bar_radio_dialogue(
	world_state: WorldStateManager,
	l10n: LocalizationManager
) -> Dictionary:
	var bulletin_key: String = (
		world_state.get_latest_am_bulletin_key()
		if world_state != null
		else "dlg_radio_night1_intro"
	)
	var bulletin_text: String = (
		l10n.tr_narrative(bulletin_key)
		if l10n != null
		else "Nora Bell na 91.4 AM: estática subindo nos arredores de Ashpine."
	)
	return {
		"dialogue_id": "act1_bar_radio_am",
		"start_node": "radio_broadcast",
		"nodes": {
			"radio_broadcast": {
				"speaker": "Rádio AM 91.4 — Nora Bell",
				"text": "%s\n\nCLARA: «Toda vez que o zumbido sobe no rádio da Nora, um pedaço da cidade amanhece tomado.»" % bulletin_text,
				"set_flags": {"listened_am_radio": true},
				"choices": [
					{"text": "Afastar-se do rádio.", "next_node_id": ""},
				],
			},
		},
	}


## Delgado's General Store — Sam Delgado (Ajuste 3: fechado à Noite, aberto de Dia).
static func build_sam_delgado_dialogue(is_day_period: bool) -> Dictionary:
	if not is_day_period:
		return {
			"dialogue_id": "act1_sam_delgado_night",
			"start_node": "sam_closed",
			"nodes": {
				"sam_closed": {
					"speaker": "Sam Delgado (atrás da grade)",
					"text": "«Fechado até clarear, forasteiro! Não abro a Delgado's General Store enquanto a neblina noturna estiver na rua. Volte de dia se quiser café ou notícias.»",
					"choices": [
						{"text": "Assentir e voltar para a rua.", "next_node_id": ""},
					],
				},
			},
		}
	return {
		"dialogue_id": "act1_sam_delgado_day",
		"start_node": "sam_open",
		"nodes": {
			"sam_open": {
				"speaker": "Sam Delgado — Delgado's General Store",
				"text": "«Bom dia, detetive. De dia ainda dá para respirar sem o zumbido. Metade dos meus clientes antigos sumiu depois que a Cooperativa fechou as portas — leve esse pacote de café forte e ervas secas por conta da casa.»",
				"grant_item_ids": ["coffee_herbs"],
				"set_flags": {"talked_sam_day": true},
				"choices": [
					{"text": "Agradecer ao Sam e encerrar.", "next_node_id": ""},
				],
			},
		},
	}


## Sedan do John na Rua Principal: recupera o Revólver .38 no porta-luvas.
static func build_john_sedan_dialogue(has_coop_files: bool) -> Dictionary:
	if not has_coop_files:
		return {
			"dialogue_id": "act1_john_sedan_early",
			"start_node": "sedan_notes",
			"nodes": {
				"sedan_notes": {
					"speaker": "Sedan do John (Porta-luvas)",
					"text": "O Revólver .38 está trancado no porta-luvas junto à carta de Emily. Melhor falar primeiro com as pessoas no The Rusty Lantern antes de sair armado pela rua.",
					"grant_clue_ids": ["clue_emily_letter"],
					"choices": [
						{"text": "Fechar o porta-luvas.", "next_node_id": ""},
					],
				},
			},
		}
	return {
		"dialogue_id": "act1_john_sedan_revolver",
		"start_node": "sedan_equip",
		"nodes": {
			"sedan_equip": {
				"speaker": "Sedan do John (Porta-luvas)",
				"text": "Depois do que você viu nos arquivos da Cooperativa, não há mais dúvida. Você recolhe o Revólver .38 do porta-luvas e verifica o tambor.",
				"grant_item_ids": ["revolver_38"],
				"set_flags": {"retrieved_revolver_38": true},
				"choices": [
					{"text": "Guardar o .38 no sobretudo.", "next_node_id": ""},
				],
			},
		},
	}
