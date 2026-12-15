class_name Act1DemoData
extends RefCounted

## Catálogo narrativo e investigativo do Ato 1 — Canon Master v4 (Patch 1 — Issue #12).
##
## Alinhado integralmente a:
## - docs/design/CANON_MASTER.md
## - docs/design/DIALOGUES/demo_ato1_completo.md (Cenas 1–5)
## - docs/design/ROOMS/galpao_cooperativa.md (Puzzle 74-09-13)
## - docs/design/ITEMS_AND_SYNTHESIS.md (v3 — rituais chiclete/café 2,5 colheres, .38 2+4)
##
## Retrocompatibilidade (Confirmação 2): mantém clue_coop_lot_84/07/tk registradas silenciosamente
## no catálogo para que saves v4 pré-Patch 1 não percam pistas no InvestigationJournal.import_state().

const STARTING_REVOLVER_AMMO: int = 2
const PRECINCT_EXTRA_AMMO: int = 4


## Registra todas as pistas e deduções (2 e 3 pistas) do Ato 1 v4 no InvestigationJournal.
static func populate_journal_catalog(journal: InvestigationJournal) -> void:
	if journal == null:
		return

	# --- Pistas canônicas do Ato 1 (Canon Master v4) ---
	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_emily_letter",
		"title": "Carta Amassada de Emily",
		"description": "Emily avisa que achou algo nas minas velhas, que a Hesperia não está só analisando solo e pede para não confiar no xerife.",
		"source": "Sedã do John (Estrada Única)",
		"tags": ["emily", "hesperia", "minas"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_delayed_postmark",
		"title": "Carta com Atraso Postal",
		"description": "O carimbo postal tem seis dias de atraso e a tinta borrou com suor frio — a estrada única de Ashpine esteve controlada.",
		"source": "Sedã do John (Cena 1)",
		"tags": ["emily", "estrada", "atraso"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_dream_buzz",
		"title": "Jovens com Zumbidos nos Sonhos",
		"description": "Amigos de Clara subiram até a cerca das minas, voltaram ouvindo zumbidos nos sonhos e sumiram deixando os sapatos na varanda.",
		"source": "The Rusty Lantern (Clara Kowalski)",
		"tags": ["bar", "clara", "minas", "sintomas"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_capital_omission",
		"title": "Omissão da Capital",
		"description": "O Cap. Miller confirma que a Hesperia pressionou a capital para arquivar inquéritos e deixaram John subir sem reforço.",
		"source": "Telefone de Disco (Cap. Frank Miller)",
		"tags": ["capital", "hesperia", "miller"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_thursday_trucks",
		"title": "Caminhões de Quinta-Feira",
		"description": "Martha revela que o irmão sumiu perto do pátio industrial e que o Xerife Graves assina a passagem dos caminhões da Hesperia toda quinta à noite.",
		"source": "The Rusty Lantern (Retorno Pós-Cooperativa)",
		"tags": ["bar", "martha", "graves", "caminhoes"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_precinct_truck_permits",
		"title": "Autorizações da Estrada Única",
		"description": "Guias assinadas pelo Xerife Graves e pelo Chefe de Segurança da Hesperia liberando carga biológica lacrada para as Minas Abandonadas entre 23h e 03h.",
		"source": "Delegacia de Ashpine (Sala de Evidências)",
		"tags": ["delegacia", "graves", "minas", "hesperia"],
	}))

	# --- Estações oficiais do Puzzle 74-09-13 (galpao_cooperativa.md §§3 e 6) ---
	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_drilling_news",
		"title": "Recorte de Jornal — Ano 74",
		"description": "Manchete na mesa de triagem: 'Acidente misterioso fecha a mineradora em 74 após descoberta nas escavações pré-Carboníferas'. (Disco 1: 74)",
		"source": "Galpão da Cooperativa (I1)",
		"tags": ["cooperativa", "codigo", "mineradora"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_chemical_batch",
		"title": "Guia de Entrega Química — Lote 09",
		"description": "Guia manchada de lama verde na doca: 'Descarga noturna autorizada pelo Condado — Lote 09 — Destino: Minas Abandonadas'. (Disco 2: 09)",
		"source": "Galpão da Cooperativa (I2)",
		"tags": ["cooperativa", "codigo", "hesperia"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_ledger_names",
		"title": "Livro de Ponto Agrícola — Total 13",
		"description": "Última página antes do fechamento: 13 trabalhadores não assinaram saída na última quinzena, incluindo o irmão de Martha Kowalski. (Disco 3: 13)",
		"source": "Galpão da Cooperativa (I3)",
		"tags": ["cooperativa", "codigo", "kowalski"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_drain_to_wells",
		"title": "Ralo da Doca com Lama Verde",
		"description": "Poça viscosa escorrendo de um tambor tombado da Hesperia direto para a tubulação que aponta para os poços e minas.",
		"source": "Galpão da Cooperativa (I4)",
		"tags": ["cooperativa", "agua", "hesperia"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_missing_persons_files",
		"title": "Fichas dos Desaparecidos",
		"description": "Pastas do arquivo 74-09-13 descrevendo o Ciclo Clínico de 3 Dias (febre, olhos vermelhos, hidrofobia e ruídos noturnos) em dezenas de moradores.",
		"source": "Armário 74-09-13 (Cooperativa)",
		"tags": ["desaparecidos", "kowalski", "hesperia", "ciclo_3_dias"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_bar_interrogation",
		"title": "Confissão de Martha Kowalski",
		"description": "Os caminhões da Hesperia despejavam tambores perto do canal toda quinta à noite com aval do Xerife Graves.",
		"source": "The Rusty Lantern",
		"tags": ["bar", "despejo", "graves"],
	}))

	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_miasma_barrier",
		"title": "Hiperoxigenação & Barreira de Miasma",
		"description": "O ar perto da entrada das minas está denso e hiperoxigenado — arde na garganta e exige síntese de filtro respiratório.",
		"source": "Trilha da Encosta / Entrada das Minas",
		"tags": ["miasma", "minas"],
	}))

	# --- Retrocompatibilidade silenciosa para saves v4 pré-Patch 1 (Confirmação 2) ---
	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_lot_84",
		"title": "Etiqueta de Lote (Arquivo Legado)",
		"description": "Registro antigo de armazenamento interno da Cooperativa.",
		"source": "Galpão da Cooperativa",
		"tags": ["cooperativa", "legado"],
	}))
	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_lot_07",
		"title": "Registro de Entrega (Arquivo Legado)",
		"description": "Canhoto antigo arquivado no escritório da Cooperativa.",
		"source": "Galpão da Cooperativa",
		"tags": ["cooperativa", "legado"],
	}))
	journal.register_clue_definition(ClueData.new({
		"clue_id": "clue_coop_lot_tk",
		"title": "Crachá Quebrado (Arquivo Legado)",
		"description": "Crachá metálico arquivado da Cooperativa.",
		"source": "Galpão da Cooperativa",
		"tags": ["cooperativa", "legado"],
	}))

	# --- Dedução canônica de 3 pistas do Ato 1 v4 (demo_ato1_completo.md §5.2) ---
	journal.register_deduction_recipe({
		"deduction_id": "deduction_mines_origin",
		"clue_ids": [
			"clue_emily_letter",
			"clue_precinct_truck_permits",
			"clue_missing_persons_files",
		],
		"title": "Origem nas Minas Abandonadas",
		"conclusion": "Os desaparecidos não foram para a capital. Os caminhões da Hesperia levaram moradores e cargas biológicas para as Minas Abandonadas — onde Emily despertou o fungo.",
		"is_correct": true,
		"consequence_tag": "mines_origin_unlocked",
	})

	# --- Dedução de 2 pistas preservada para retrocompatibilidade ---
	journal.register_deduction_recipe({
		"deduction_id": "deduction_hesperia_coverup",
		"clue_a_id": "clue_missing_persons_files",
		"clue_b_id": "clue_bar_interrogation",
		"title": "Acordo de Silêncio: Hesperia e Xerife Graves",
		"conclusion": "O desaparecimento de moradores está ligado aos despejos noturnos da Hesperia cobertos pelo Xerife Graves.",
		"is_correct": true,
		"consequence_tag": "act1_hesperia_coverup_confirmed",
	})


## CENA 1 — Abertura no Sedã do John (Estrada Única, Carta, .38 c/ 2 balas e Crise PTSD 15->0 vs Letes).
static func build_car_opening_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_car_opening",
		"start_node": "sedan_arrival",
		"nodes": {
			"sedan_arrival": {
				"speaker": "Sedã do John — Estrada Única de Ashpine",
				"text_key": "dlg_act1_car_intro",
				"text": "Chuva no para-brisa. Neblina branca engolindo a placa 'BEM-VINDO A ASHPINE — POP. 412'. John masca um chiclete e segura a Carta Amassada de Emily: 'Eu achei algo nas minas velhas que não devia ter acordado. Não confie no xerife.'",
				"grant_clue_ids": ["clue_emily_letter"],
				"grant_item_ids": ["emily_letter", "chewing_gum"],
				"passive_checks": [
					{
						"skill_id": "ash_memory",
						"difficulty": 7,
						"text": "A caligrafia de Emily treme na última linha — exatamente como a sua mão quando você deixou a capital.",
					},
					{
						"skill_id": "lantern_reflex",
						"difficulty": 8,
						"text": "Há poeira esverdeada seca nos pneus dianteiros antes mesmo da placa da cidade. Isso não é lama comum de carvão.",
					},
				],
				"choices": [
					{
						"text": "Examinar o papel e o carimbo da carta de perto.",
						"active_check": {
							"skill_id": "mycelium_trail",
							"difficulty": 8,
							"failure_sanity_delta": 0,
						},
						"success_next_id": "letter_postmark_found",
						"failure_next_id": "glovebox_ptsd_crisis",
					},
					{
						"text": "Abrir direto o porta-luvas para pegar o Revólver .38.",
						"next_node_id": "glovebox_ptsd_crisis",
					},
				],
			},
			"letter_postmark_found": {
				"speaker": "Rastro de Micélio",
				"text": "«A tinta não borrou com chuva — borrou com suor frio. E o carimbo postal tem seis dias de atraso porque a estrada única esteve fechada ou controlada.»",
				"grant_clue_ids": ["clue_delayed_postmark"],
				"set_flags": {"found_delayed_postmark": true},
				"choices": [
					{
						"text": "Abrir o porta-luvas e recolher o Revólver .38 (2 balas no tambor).",
						"next_node_id": "glovebox_ptsd_crisis",
					},
				],
			},
			"glovebox_ptsd_crisis": {
				"speaker": "Crise de PTSD — As Botas Infantis na Lama",
				"text": "Você recolhe o Revólver .38 com apenas 2 balas no tambor. A lanterna ilumina um par de botas infantis no acostamento — o pulso dispara lembrando a cabana de caçador há dez anos.",
				"grant_item_ids": ["revolver_38"],
				"grant_items": [{"item_id": "ammo_38_cartridge", "quantity": STARTING_REVOLVER_AMMO}],
				"set_flags": {"retrieved_revolver_38": true},
				"passive_checks": [
					{
						"skill_id": "pack_scent",
						"difficulty": 6,
						"text_key_base": "dlg_act1_car_ptsd",
						"text": "Pulso a 140. O cheiro de terra molhada e pinheiro é igual ao daquela cabana de caçador há dez anos.",
					},
				],
				"choices": [
					{
						"text": "[PTSD: 15→0] Fechar os olhos e contar regressivamente mascando o chiclete.",
						"next_node_id": "ptsd_countdown_ok",
						"set_flags": {"car_ptsd_method": "countdown"},
					},
					{
						"text": "[UÍSQUE / LETES] Virar um gole do frasco de bolso (+15 Sanidade, apaga 1 conexão).",
						"next_node_id": "ptsd_whiskey_lethe",
						"sanity_delta": 15,
						"erase_recent_deductions": 1,
						"set_flags": {"car_ptsd_method": "whiskey", "used_lethe_whiskey": true},
					},
					{
						"text": "Ignorar o tremor e sair direto para a chuva (-8 Sanidade).",
						"next_node_id": "",
						"sanity_delta": -8,
						"set_flags": {"car_ptsd_method": "ignored"},
					},
				],
			},
			"ptsd_countdown_ok": {
				"speaker": "John Mercer",
				"text_key": "dlg_act1_car_countdown",
				"text": "«Quinze, quatorze, treze... não é a cabana. É Ashpine. Doze, onze...» A respiração firma e sua memória investigativa permanece intacta.",
				"choices": [
					{"text": "Trancar o sedã e seguir para a rua.", "next_node_id": ""},
				],
			},
			"ptsd_whiskey_lethe": {
				"speaker": "John Mercer (Efeito Letes)",
				"text_key": "dlg_act1_car_whiskey",
				"text": "«Cala a boca, memória.» O calor firma a mão no .38, mas o contorno de uma anotação recente no seu quadro mental borra na hora.",
				"choices": [
					{"text": "Trancar o sedã e seguir para a rua.", "next_node_id": ""},
				],
			},
		},
	}


## CENA 2 — Motel da Beira de Estrada (Hub Principal — Check-in com Martha & Café 2,5 colheres).
static func build_motel_checkin_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_motel_checkin",
		"start_node": "motel_desk",
		"nodes": {
			"motel_desk": {
				"speaker": "Martha Kowalski — Pinecrest Motel",
				"text_key": "dlg_act1_motel_checkin",
				"text": "Quarto 4. Vinte dólares a diária, adiantado. Desde que a mineradora fechou e a Hesperia assumiu a serra, quem vem para Ashpine não fica muito tempo — ou não volta para devolver a chave.",
				"passive_checks": [
					{
						"skill_id": "chemical_thirst",
						"difficulty": 7,
						"text": "Ela fuma dois cigarros seguidos tentando matar um cheiro doce e ácido que sobe dos ralos do pátio.",
					},
					{
						"skill_id": "subsoil_breath",
						"difficulty": 8,
						"text": "O filtro de ar do aquecedor está entupido com poeira verde trazida da montanha.",
					},
				],
				"choices": [
					{
						"text": "Perguntar sobre o cheiro nos ralos e oferecer ajuda com o filtro de carvão.",
						"next_node_id": "motel_coffee_reward",
						"set_flags": {"motel_filter_hook_unlocked": true},
					},
					{
						"text": "Mostrar o distintivo antigo e pressionar por informações.",
						"active_check": {
							"skill_id": "badge_voice",
							"difficulty": 10,
							"failure_sanity_delta": -4,
						},
						"success_next_id": "motel_badge_success",
						"failure_next_id": "motel_badge_fail",
					},
					{
						"text": "Pegar a chave do Quarto 4 e encerrar.",
						"next_node_id": "",
					},
				],
			},
			"motel_coffee_reward": {
				"speaker": "Martha Kowalski & John Mercer",
				"text_key": "dlg_act1_motel_coffee",
				"text": "MARTHA: «Tem carvão e pano nos fundos. Eu pago com café fresco e sossego.»\nJOHN (colocando exatamente duas colheres e meia de açúcar): «Amargo do jeito que eu preciso.»",
				"grant_item_ids": ["coffee_cup"],
				"set_flags": {"motel_trust_gained": true},
				"choices": [
					{"text": "Agradecer pelo café e seguir para o Quarto 4.", "next_node_id": ""},
				],
			},
			"motel_badge_success": {
				"speaker": "Martha Kowalski",
				"text": "«Guarde isso antes que o xerife Graves veja. Se quiser saber quem sumiu, apareça no Bar mais tarde — mas não diga que mandei.»",
				"set_flags": {"motel_early_bar_tip": true},
				"choices": [
					{"text": "Guardar o distintivo e sair.", "next_node_id": ""},
				],
			},
			"motel_badge_fail": {
				"speaker": "Martha Kowalski",
				"text": "«Quarto 4, no fim do corredor. Não incomode os hóspedes que não existem.»",
				"set_flags": {"motel_extra_closed": true},
				"choices": [
					{"text": "Assentir e sair.", "next_node_id": ""},
				],
			},
		},
	}


## CENA 3 — The Rusty Lantern: Martha, Clara (entrega coop_keys + clue_dream_buzz), Xerife Graves & PTSD vs Letes.
static func build_bar_arrival_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_bar_arrival",
		"start_node": "martha_greeting",
		"nodes": {
			"martha_greeting": {
				"speaker": "Martha & Clara Kowalski",
				"text_key": "dlg_act1_bar_martha_clara",
				"text": "JOHN: Boa noite. Estou procurando Emily Vance, da Hesperia Agroquímica.\nCLARA (nervosa): Ninguém do centro de pesquisa desce desde que os caminhões começaram a subir para as minas antigas...\nMARTHA: Para os fundos, Clara. Em Ashpine ninguém faz pergunta sobre a Hesperia.",
				"passive_checks": [
					{
						"skill_id": "hive_hum",
						"difficulty": 8,
						"text": "A cidade já sangrou com cem anos de mineradora e o fechamento do drive-in — Martha tenta proteger a filha antes que o xerife apareça.",
					},
					{
						"skill_id": "pack_scent",
						"difficulty": 7,
						"text_key_base": "dlg_act1_bar_pack_skill",
						"text": "As pupilas da menina estão dilatadas sob a luz amarela. Ela evita olhar para o copo d'água na pia — hidrofobia leve, Dia 1.",
					},
				],
				"choices": [
					{
						"text": "[Conciliador] Não quero trazer mais sangue para Ashpine. Só quero saber se Emily está segura.",
						"next_node_id": "clara_drops_keys",
						"set_flags": {"bar_tone_conciliatory": true},
					},
					{
						"text": "[Mostrar Carta Amassada] Ela escreveu antes de sumir pedindo minha ajuda.",
						"required_item_id": "emily_letter",
						"next_node_id": "clara_drops_keys",
						"set_flags": {"showed_emily_letter": true},
					},
					{
						"text": "[PTSD: 15→0] Respirar fundo, mascar chiclete e manter a memória lúcida antes de falar.",
						"next_node_id": "clara_drops_keys",
						"set_flags": {"bar_ptsd_method": "countdown"},
					},
					{
						"text": "[UÍSQUE / LETES] Virar uma dose no balcão (+15 Sanidade, apaga 1 conexão recente).",
						"next_node_id": "clara_drops_keys",
						"sanity_delta": 15,
						"erase_recent_deductions": 1,
						"set_flags": {"bar_ptsd_method": "whiskey", "used_lethe_whiskey": true},
					},
					{
						"text": "[Autoridade] Pressionar Martha sobre o silêncio da cidade.",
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
				"text_key": "dlg_act1_bar_sheriff_entry",
				"text": "CLARA (deixando cair o Molho de Chaves COOPERATIVA): «Alguns amigos subiram até a cerca das minas e voltaram falando de zumbidos no sonho. Os sapatos deles ficaram na varanda.»\nO sino bate. XERIFE GRAVES: «John Mercer. Dez anos afastado por quase espancar um suspeito na capital — fique no motel ou eu te escolto até a saída da serra.»",
				"grant_item_ids": ["coop_keys"],
				"grant_clue_ids": ["clue_dream_buzz"],
				"set_flags": {
					"got_coop_keys": true,
					"met_sheriff_graves": true,
				},
				"passive_checks": [
					{
						"skill_id": "badge_voice",
						"difficulty": 8,
						"text": "Tosse seca e ele evita tirar as luvas dentro do bar aquecido. Olhou duas vezes para o telefone de disco antes de falar.",
					},
				],
				"choices": [
					{
						"text": "Recolher discretamente as chaves da Cooperativa e encerrar.",
						"next_node_id": "",
					},
				],
			},
		},
	}


## CENA 3.5 — Retorno Opcional ao Bar pós-Cooperativa (com Fichas dos Desaparecidos -> clue_thursday_trucks).
static func build_bar_post_coop_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_bar_post_coop",
		"start_node": "martha_confrontation",
		"nodes": {
			"martha_confrontation": {
				"speaker": "Martha Kowalski",
				"text": "JOHN: Tem um sobrenome igual ao seu na terceira pasta, Martha. Sinto muito.\nMARTHA (desaba na banqueta): Meu irmão subiu para checar o canal perto do pátio industrial há duas semanas... O xerife assina os papéis dos caminhões da Hesperia toda quinta à noite. Se a Clara falar dos sonhos com asas, não deixe ela subir às minas.",
				"grant_clue_ids": ["clue_thursday_trucks", "clue_bar_interrogation"],
				"set_flags": {"bar_interrogated_post_coop": true},
				"passive_checks": [
					{
						"skill_id": "plague_taxonomy",
						"difficulty": 8,
						"text": "Pupilas de Clara dilatadas sob a lâmpada âmbar; sintomas compatíveis com Dia 1→2 do Ciclo Clínico.",
					},
				],
				"choices": [
					{
						"text": "Prometer proteger Clara e investigar as Minas Abandonadas.",
						"next_node_id": "",
						"set_flags": {"bar_ally_secured": true},
					},
				],
			},
		},
	}


## CENA 3.4a — Telefone de Disco do Bar: ligação com o Capitão Frank Miller (Tirésias).
static func build_bar_phone_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_bar_phone_miller",
		"start_node": "miller_line",
		"nodes": {
			"miller_line": {
				"speaker": "Telefone de Disco — Cap. Frank Miller",
				"text": "CAP. MILLER (chiado forte): «John? Essa linha está horrível... O que você foi fazer nessa cidade de mina velha?»",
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
				"text": "«O nome da Hesperia já apareceu em relatórios fechados aqui na capital e mandaram arquivar. Deixaram você subir porque ninguém quer abrir esse túmulo. Se cavar fundo demais, não vão mandar reforço — vão fechar a estrada.»",
				"grant_clue_ids": ["clue_capital_omission"],
				"choices": [
					{"text": "Desligar o telefone de disco.", "next_node_id": ""},
				],
			},
			"miller_minimize": {
				"speaker": "Cap. Frank Miller",
				"text": "«Não minta para quem te tirou da sarjeta, John. Se der merda aí em cima, eu não vou saber a tempo.»",
				"choices": [
					{"text": "Desligar o telefone de disco.", "next_node_id": ""},
				],
			},
		},
	}


## CENA 3.4b — Rádio AM 91.4 no Bar: boletim dinâmico de Nora Bell (oxigênio alto + alertas de distrito).
static func build_bar_radio_dialogue(
	world_state: WorldStateManager,
	l10n: LocalizationManager
) -> Dictionary:
	var bulletin_key: String = (
		world_state.get_latest_am_bulletin_key()
		if world_state != null
		else "dlg_act1_radio_oxygen_warning"
	)
	if bulletin_key == "dlg_radio_night1_intro":
		bulletin_key = "dlg_act1_radio_oxygen_warning"
	var bulletin_text: String = (
		l10n.tr_narrative(bulletin_key)
		if l10n != null
		else "Nora Bell na 91.4 AM: o ar perto da encosta e das minas está pesado — oxigênio alto demais."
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


## CENA 4 — Delegacia de Ashpine (3 Rotas + Sala de Evidências: Autorizações + Ofício PTSD + 4 cartuchos .38).
static func build_precinct_evidence_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_precinct_evidence",
		"start_node": "precinct_approach",
		"nodes": {
			"precinct_approach": {
				"speaker": "Delegacia de Ashpine — Acesso à Sala de Evidências",
				"text": "As luzes da recepção estão baixas. Três rotas levam à Sala de Evidências nos fundos.",
				"choices": [
					{
						"text": "[Rota A — Janela Lateral] Contornar o beco enevoado sem ruído.",
						"active_check": {
							"skill_id": "shadow_step",
							"difficulty": 9,
							"failure_sanity_delta": -3,
						},
						"success_next_id": "evidence_room",
						"failure_next_id": "precinct_alert_escape",
						"set_flags": {"precinct_route": "stealth_window"},
					},
					{
						"text": "[Rota B — Recepção] Enganar o auxiliar citando os registros de quinta-feira.",
						"active_check": {
							"skill_id": "badge_voice",
							"difficulty": 10,
							"failure_sanity_delta": -4,
						},
						"success_next_id": "evidence_room",
						"failure_next_id": "precinct_alert_escape",
						"set_flags": {"precinct_route": "reception_bluff"},
					},
					{
						"text": "[Rota C — Força Bruta] Arrombar a trava metálica com a Barra de Ferro.",
						"required_item_id": "crowbar",
						"next_node_id": "evidence_room",
						"set_flags": {"precinct_route": "crowbar_breach", "precinct_alert_raised": true},
					},
				],
			},
			"precinct_alert_escape": {
				"speaker": "Policial Auxiliar",
				"text": "O auxiliar tranca a porta interna e aciona o rádio — você recua pelo beco antes da ronda do xerife.",
				"set_flags": {"precinct_alert_raised": true},
				"choices": [
					{"text": "Recuar para tentar outra rota.", "next_node_id": ""},
				],
			},
			"evidence_room": {
				"speaker": "Sala de Evidências — Delegacia de Ashpine",
				"text_key": "dlg_act1_precinct_permits",
				"text": "Na gaveta de apreensões há 4 cartuchos extras de .38. As Autorizações da Estrada Única levam assinatura do Xerife Graves e do Chefe de Segurança da Hesperia liberando carga biológica para as Minas Abandonadas entre 23h e 03h.",
				"grant_clue_ids": ["clue_precinct_truck_permits"],
				"grant_items": [{"item_id": "ammo_38_cartridge", "quantity": PRECINCT_EXTRA_AMMO}],
				"set_flags": {"looted_precinct_evidence": true},
				"passive_checks": [
					{
						"skill_id": "mycelium_trail",
						"difficulty": 7,
						"text": "Eles estão usando os túneis antigos das minas como extensão do laboratório.",
					},
				],
				"choices": [
					{
						"text": "Examinar a segunda pasta: Ofício Disciplinar — John Mercer.",
						"next_node_id": "disciplinary_dossier",
					},
				],
			},
			"disciplinary_dossier": {
				"speaker": "Ofício Disciplinar — John Mercer",
				"text_key": "dlg_act1_precinct_dossier",
				"text": "Cópia do seu afastamento de 10 anos com bilhete do Chefe de Segurança: 'Se o ex-detetive aparecer procurando a Dra. Emily, contenham na estrada.' A foto do caso antigo faz suas mãos tremerem.",
				"passive_checks": [
					{
						"skill_id": "ash_memory",
						"difficulty": 7,
						"text": "Eles já sabiam que você vinha. E a carta dela tinha seis dias de atraso.",
					},
				],
				"choices": [
					{
						"text": "[PTSD: 15→0] Contar de 15 a 0 mantendo a pasta e as deduções intactas.",
						"next_node_id": "",
						"set_flags": {"precinct_ptsd_method": "countdown"},
					},
					{
						"text": "[UÍSQUE / LETES] Beber para anestesiar (+15 Sanidade, apaga 1 conexão recente).",
						"next_node_id": "",
						"sanity_delta": 15,
						"erase_recent_deductions": 1,
						"set_flags": {"precinct_ptsd_method": "whiskey", "used_lethe_whiskey": true},
					},
				],
			},
		},
	}


## CENA 5 — Entrada das Minas Abandonadas (Primeiro Infectado Estágio 3 & Cliffhanger).
static func build_mines_entrance_dialogue() -> Dictionary:
	return {
		"dialogue_id": "act1_mines_entrance",
		"start_node": "stage3_encounter",
		"nodes": {
			"stage3_encounter": {
				"speaker": "Infectado Estágio 3 — Ex-Trabalhador das Minas",
				"text_key": "dlg_act1_mines_worker_intro",
				"text": "A pele das costas rasgou em hexoplacas quitinosas sujas de sangue fresco; as pupilas romperam-se em olhos compostos. «...o ar... está limpo... lá embaixo... ela disse... não dói mais...»",
				"passive_checks": [
					{
						"skill_id": "subsoil_breath",
						"difficulty": 7,
						"text": "O ar aqui dentro está quente e pesado — oxigênio demais. Sem filtro ninguém aguenta muito tempo nesse túnel.",
					},
					{
						"skill_id": "plague_taxonomy",
						"difficulty": 8,
						"text": "Estágio 3 — ruptura física pré-casulo. Atirar direto nas hexoplacas do tórax desperdiça bala. Mire nos olhos compostos ou dissolva a carapaça!",
					},
					{
						"skill_id": "surgical_hand",
						"difficulty": 6,
						"text_key_base": "dlg_act1_mines_surgical_skill",
						"text": "A glândula dorsal só fica acessível se você quebrar a postura dele primeiro com a Barra de Ferro.",
					},
				],
				"choices": [
					{"text": "Erguer a lanterna e preparar o .38.", "next_node_id": ""},
				],
			},
		},
	}


## Delgado's General Store — Sam Delgado (Fechada à Noite, aberta de Dia).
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
				"text": "«Bom dia, detetive. Metade dos meus clientes antigos sumiu depois que a Cooperativa fechou as portas — leve esse pacote de café forte, ervas e chiclete por conta da casa.»",
				"grant_item_ids": ["coffee_herbs", "chewing_gum"],
				"set_flags": {"talked_sam_day": true},
				"choices": [
					{"text": "Agradecer ao Sam e encerrar.", "next_node_id": ""},
				],
			},
		},
	}


## Sedã do John na Rua Principal: dispara a Cena 1 v4 (Carta + .38 com 2 balas + PTSD) ou rechecagem do porta-luvas.
static func build_john_sedan_dialogue(already_equipped: bool) -> Dictionary:
	if not already_equipped:
		return build_car_opening_dialogue()
	return {
		"dialogue_id": "act1_john_sedan_revisit",
		"start_node": "sedan_recheck",
		"nodes": {
			"sedan_recheck": {
				"speaker": "Sedã do John (Porta-luvas)",
				"text": "O Revólver .38 já está no seu sobretudo (2 balas iniciais do porta-luvas). A carta amassada de Emily segue no caderno — mais munição só na Delegacia.",
				"grant_clue_ids": ["clue_emily_letter"],
				"choices": [
					{"text": "Fechar o porta-luvas.", "next_node_id": ""},
				],
			},
		},
	}
