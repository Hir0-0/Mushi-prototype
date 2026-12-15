extends GutTest

## Suíte dedicada ao Canon Master v4 — Patch 1 (Issue #12):
## - Puzzle da Cooperativa 74-09-13 (3 discos numéricos + dica falsa Actéon "76").
## - Dedução de 3 pistas (deduction_mines_origin) independente de ordem, limites <2 / >3 fail-closed,
##   efeito Letes (erase_recent_deductions, no-op <=0, reconstrução pós-Letes) e retrocompatibilidade v4.
## - Itens de ritual (chewing_gum, coffee_cup 2,5 colheres) e munição .38 (2 no Carro + 4 na Delegacia = 6).
## - Roteiro oficial Ato 1 v4 (Cenas 1–5): PTSD 15->0 vs Uísque/Letes, variantes Actéon <50% e 4 novas pistas.
## - Paridade 100% nas novas chaves CSV e JSON nos 5 idiomas (pt-BR, en, fr, jp, es), 0 vazias e [MISSING:key].

const PATCH1_CSV_KEYS: Array[String] = [
	"ITEM_NAME_CHEWING_GUM",
	"ITEM_NAME_COFFEE_CUP",
	"ITEM_NAME_AMMO_38",
	"UI_PADLOCK_TITLE",
	"UI_PADLOCK_DIAL_YEAR",
	"UI_PADLOCK_DIAL_LOT",
	"UI_PADLOCK_DIAL_COUNT",
	"UI_PTSD_COUNTDOWN",
	"UI_LETHE_WARNING",
	"UI_DEDUCTION_SELECT_HINT",
]

const PATCH1_NARRATIVE_KEYS: Array[String] = [
	"dlg_act1_car_intro",
	"dlg_act1_car_ptsd_lucid",
	"dlg_act1_car_ptsd_acteon",
	"dlg_act1_car_countdown",
	"dlg_act1_car_whiskey",
	"dlg_act1_motel_checkin",
	"dlg_act1_motel_coffee",
	"dlg_act1_bar_martha_clara",
	"dlg_act1_bar_pack_skill_lucid",
	"dlg_act1_bar_pack_skill_acteon",
	"dlg_act1_bar_sheriff_entry",
	"dlg_act1_radio_oxygen_warning",
	"dlg_act1_precinct_permits",
	"dlg_act1_precinct_dossier",
	"dlg_act1_coop_padlock_lucid",
	"dlg_act1_coop_padlock_acteon",
	"dlg_act1_mines_worker_intro",
	"dlg_act1_mines_surgical_skill_lucid",
	"dlg_act1_mines_surgical_skill_acteon",
	"dlg_act1_mines_cliffhanger",
	"clue_delayed_postmark_desc",
	"clue_dream_buzz_desc",
	"clue_precinct_truck_permits_desc",
	"clue_thursday_trucks_desc",
	"deduction_mines_origin_desc",
]


func test_three_clue_deduction_lethe_erasure_reconstruction_and_fail_closed_limits() -> void:
	var journal: InvestigationJournal = InvestigationJournal.new()
	SampleCaseData.populate_journal_catalog(journal)
	Act1DemoData.populate_journal_catalog(journal)
	watch_signals(journal)

	# 1) Limites fail-closed (Ressalva 2): tamanho < 2 ou > 3 rejeitado; erros do Ciclo 3 preservados.
	var too_few: Dictionary = journal.combine_clue_list(["clue_emily_letter"])
	assert_false(bool(too_few["ok"]))
	assert_eq(str(too_few["error"]), "INVALID_CLUE_COUNT")

	var too_many: Dictionary = journal.combine_clue_list([
		"clue_emily_letter",
		"clue_precinct_truck_permits",
		"clue_missing_persons_files",
		"clue_dream_buzz",
	])
	assert_false(bool(too_many["ok"]))
	assert_eq(str(too_many["error"]), "INVALID_CLUE_COUNT")

	journal.add_clue_by_id("clue_emily_letter")
	var dup: Dictionary = journal.combine_clue_list(["clue_emily_letter", "clue_emily_letter", "clue_emily_letter"])
	assert_false(bool(dup["ok"]))
	assert_eq(str(dup["error"]), "CANNOT_COMBINE_SAME_CLUE")

	var missing: Dictionary = journal.combine_clue_list([
		"clue_emily_letter",
		"clue_precinct_truck_permits",
		"clue_missing_persons_files",
	])
	assert_false(bool(missing["ok"]))
	assert_string_starts_with(str(missing["error"]), "CLUE_NOT_COLLECTED:")

	# 2) Combinação de 3 pistas independente da ordem -> deduction_mines_origin.
	journal.add_clue_by_id("clue_precinct_truck_permits")
	journal.add_clue_by_id("clue_missing_persons_files")
	var res3: Dictionary = journal.combine_clue_list([
		"clue_missing_persons_files",
		"clue_emily_letter",
		"clue_precinct_truck_permits",
	])
	assert_true(bool(res3["ok"]))
	assert_true(bool(res3["data"]["newly_unlocked"]))
	assert_eq(str(res3["data"]["deduction"]["deduction_id"]), "deduction_mines_origin")
	assert_eq(str(res3["data"]["deduction"]["consequence_tag"]), "mines_origin_unlocked")

	# 3) Retrocompatibilidade total de receitas de 2 pistas + efeito Letes (Ressalva 2).
	journal.add_clue_by_id("clue_bar_interrogation")
	var res2: Dictionary = journal.combine_clues("clue_bar_interrogation", "clue_missing_persons_files")
	assert_true(bool(res2["ok"]))
	assert_eq(str(res2["data"]["deduction"]["deduction_id"]), "deduction_hesperia_coverup")
	assert_eq(journal.get_unlocked_deduction_ids().size(), 2)

	# count <= 0 é no-op seguro ([]).
	assert_eq(journal.erase_recent_deductions(0).size(), 0)
	assert_eq(journal.erase_recent_deductions(-2).size(), 0)
	assert_eq(journal.get_unlocked_deduction_ids().size(), 2)

	# Apaga a dedução mais recente (deduction_hesperia_coverup) preservando pistas e permitindo reconstrução.
	var erased: Array[String] = journal.erase_recent_deductions(1)
	assert_eq(erased, ["deduction_hesperia_coverup"])
	assert_false(journal.has_deduction("deduction_hesperia_coverup"))
	assert_true(journal.has_deduction("deduction_mines_origin"))
	assert_true(journal.has_clue("clue_missing_persons_files"), "Letes nunca apaga pistas físicas coletadas.")
	assert_signal_emitted_with_parameters(journal, "deduction_erased", ["deduction_hesperia_coverup"])

	# Reconstrução pós-Letes funciona normalmente combinando as pistas outra vez.
	var rebuilt: Dictionary = journal.combine_clues("clue_missing_persons_files", "clue_bar_interrogation")
	assert_true(bool(rebuilt["ok"]))
	assert_true(bool(rebuilt["data"]["newly_unlocked"]))
	assert_true(journal.has_deduction("deduction_hesperia_coverup"))

	# Confirmação 2: saves v4 pré-Patch 1 com clue_coop_lot_84/07/tk continuam restaurando sem perda.
	journal.import_state(["clue_coop_lot_84", "clue_coop_lot_07", "clue_coop_lot_tk"], ["deduction_mines_origin"])
	assert_true(journal.has_clue("clue_coop_lot_84"))
	assert_true(journal.has_clue("clue_coop_lot_07"))
	assert_true(journal.has_clue("clue_coop_lot_tk"))
	assert_true(journal.has_deduction("deduction_mines_origin"))


func test_ritual_items_revolver_2_plus_4_ammo_and_act1_v4_scenes_script() -> void:
	var inv: InventoryManager = InventoryManager.new()
	LootTable.populate_default_catalog(inv)
	var stats: PlayerStats = PlayerStats.new()
	var skills: MentalSkills = MentalSkills.new({"mycelium_trail": 4, "pack_scent": 5, "surgical_hand": 5, "shadow_step": 5})
	var journal: InvestigationJournal = InvestigationJournal.new()
	Act1DemoData.populate_journal_catalog(journal)
	var loc: LocalizationManager = LocalizationManager.new(true)

	var dlg: DialogueEngine = DialogueEngine.new()
	dlg.configure(skills, stats, journal)
	dlg.set_inventory_provider(inv)
	dlg.set_localization_provider(loc)

	# 1) Itens de ritual (chiclete + café 2,5 colheres) aliviam tensão/stamina sem apagar deduções.
	stats.set_sanity(70)
	stats.set_stamina(60)
	inv.add_item("chewing_gum", 1)
	inv.add_item("coffee_cup", 1)
	assert_true(bool(inv.use_item_in_world("chewing_gum", stats)["ok"]))
	assert_eq(stats.sanity, 75)
	assert_true(bool(inv.use_item_in_world("coffee_cup", stats)["ok"]))
	assert_eq(stats.sanity, 83)
	assert_eq(stats.stamina, 75)

	# 2) Cena 1 (Sedã): teste ativo mycelium_trail -> clue_delayed_postmark + .38 com 2 balas + PTSD 15->0.
	assert_true(bool(dlg.start_dialogue(Act1DemoData.build_car_opening_dialogue())["ok"]))
	assert_true(bool(dlg.choose_option(0, 10)["ok"])) # Sucesso garantido (roll 10 + 4 >= 8)
	assert_true(journal.has_clue("clue_delayed_postmark"))
	assert_true(bool(dlg.choose_option(0)["ok"])) # Abre porta-luvas -> .38 + 2 cartuchos
	assert_true(inv.has_item("revolver_38", 1))
	assert_eq(inv.get_item_count("ammo_38_cartridge"), 2, "Sedã deve entregar exatamente 2 balas iniciais de .38.")
	assert_true(bool(dlg.choose_option(0)["ok"])) # [PTSD: 15->0] preserva memória
	assert_true(bool(dlg.choose_option(0)["ok"])) # Encerra Cena 1

	# 3) Cena 2 (Motel): check-in com Martha entrega coffee_cup (2,5 colheres).
	assert_true(bool(dlg.start_dialogue(Act1DemoData.build_motel_checkin_dialogue())["ok"]))
	assert_true(bool(dlg.choose_option(0)["ok"]))
	assert_true(inv.has_item("coffee_cup", 1))
	dlg.end_dialogue()

	# 4) Cena 3 (Bar): variante Actéon (<50% Sanidade) + entrega de coop_keys & clue_dream_buzz.
	stats.set_sanity(40)
	var bar_snap: Dictionary = dlg.start_dialogue(Act1DemoData.build_bar_arrival_dialogue())["data"] as Dictionary
	var found_acteon_pack: bool = false
	for inter: Dictionary in (bar_snap["interjections"] as Array):
		if str(inter["skill_id"]) == "pack_scent" and bool(inter["unreliable"]):
			found_acteon_pack = true
	assert_true(found_acteon_pack, "Em Sanidade < 50%, Faro de Matilha deve disparar variante contaminada Actéon.")
	assert_true(bool(dlg.choose_option(0)["ok"])) # Conciliador -> Clara entrega chaves + clue_dream_buzz
	assert_true(inv.has_item("coop_keys", 1))
	assert_true(journal.has_clue("clue_dream_buzz"))
	dlg.end_dialogue()

	# Retorno pós-Cooperativa entrega clue_thursday_trucks.
	assert_true(bool(dlg.start_dialogue(Act1DemoData.build_bar_post_coop_dialogue())["ok"]))
	assert_true(journal.has_clue("clue_thursday_trucks"))
	dlg.end_dialogue()

	# 5) Cena 4 (Delegacia): Rota A -> clue_precinct_truck_permits + 4 cartuchos extras (total 2+4 = 6) + Letes no diálogo.
	journal.add_clue_by_id("clue_missing_persons_files")
	assert_true(bool(journal.combine_clue_list(["clue_emily_letter", "clue_missing_persons_files", "clue_bar_interrogation"])["ok"]) == false)
	assert_true(bool(journal.combine_clues("clue_missing_persons_files", "clue_bar_interrogation")["ok"]))
	assert_true(journal.has_deduction("deduction_hesperia_coverup"))

	assert_true(bool(dlg.start_dialogue(Act1DemoData.build_precinct_evidence_dialogue())["ok"]))
	assert_true(bool(dlg.choose_option(0, 10)["ok"])) # Rota A shadow_step sucesso
	assert_true(journal.has_clue("clue_precinct_truck_permits"))
	assert_eq(inv.get_item_count("ammo_38_cartridge"), 6, "Delegacia deve somar +4 cartuchos (total 6 = 2+4).")
	assert_true(bool(dlg.choose_option(0)["ok"])) # Ofício Disciplinar
	assert_true(bool(dlg.choose_option(1)["ok"])) # [UÍSQUE / LETES] apaga 1 dedução recente
	assert_false(journal.has_deduction("deduction_hesperia_coverup"), "Escolha [UÍSQUE / LETES] no diálogo deve apagar dedução recente.")

	# 6) Cena 5 (Entrada das Minas): variante Actéon em Mão Cirúrgica (<50% Sanidade).
	stats.set_sanity(35)
	var mines_snap: Dictionary = dlg.start_dialogue(Act1DemoData.build_mines_entrance_dialogue())["data"] as Dictionary
	var found_acteon_surgical: bool = false
	for inter: Dictionary in (mines_snap["interjections"] as Array):
		if str(inter["skill_id"]) == "surgical_hand" and bool(inter["unreliable"]):
			found_acteon_surgical = true
	assert_true(found_acteon_surgical, "Cena 5 deve exibir variante Actéon de Mão Cirúrgica sob Sanidade < 50%.")
	dlg.end_dialogue()

	loc.unregister_from_translation_server()


func test_patch1_l10n_100_percent_parity_no_empty_strings_and_missing_fallback() -> void:
	var loc: LocalizationManager = LocalizationManager.new(true)
	assert_true(loc.is_loaded())

	for code: String in LocalizationManager.SUPPORTED_LOCALES:
		assert_true(bool(loc.set_locale(code)["ok"]))
		for csv_key: String in PATCH1_CSV_KEYS:
			var ui_val: String = loc.tr_ui(csv_key)
			assert_false(ui_val.is_empty(), "Chave CSV vazia em %s: %s" % [code, csv_key])
			assert_false(ui_val.begins_with("[MISSING:"), "Chave CSV ausente em %s: %s" % [code, csv_key])

		for nar_key: String in PATCH1_NARRATIVE_KEYS:
			var nar_val: String = loc.tr_narrative(nar_key)
			assert_false(nar_val.is_empty(), "Chave JSON vazia em %s: %s" % [code, nar_key])
			assert_false(nar_val.begins_with("[MISSING:"), "Chave JSON ausente em %s: %s" % [code, nar_key])

		# Valida pares Lúcido vs Actéon nas 5 línguas.
		var lucid: String = loc.tr_narrative_for_sanity("dlg_act1_car_ptsd", 80, 100)
		var acteon: String = loc.tr_narrative_for_sanity("dlg_act1_car_ptsd", 35, 100)
		assert_ne(lucid, acteon, "Variante Actéon deve diferir da lúcida em %s." % code)

	assert_eq(loc.tr_ui("UNKNOWN_PATCH1_KEY"), "[MISSING:UNKNOWN_PATCH1_KEY]")
	assert_eq(loc.tr_narrative("dlg_unknown_patch1"), "[MISSING:dlg_unknown_patch1]")
	loc.unregister_from_translation_server()
