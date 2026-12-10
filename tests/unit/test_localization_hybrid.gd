extends GutTest

## Testes unitários da Localização Híbrida (Ciclo 5 — Issue #7):
## - Carregamento dinâmico de res://locales/ui_strings.csv no TranslationServer (sem project.godot).
## - 100% de paridade de chaves entre as 5 colunas do CSV (incluindo TODAS as 66 chaves-base de
##   CYCLE5_PACING_AND_L10N.md §3) e entre os 5 arquivos res://locales/<lang>/narrative.json.
## - Normalização pt-BR/pt_BR e jp/ja validada diretamente com TranslationServer.translate().
## - Fallback fail-closed determinístico: idioma_ativo -> en -> pt-BR -> "[MISSING:" + key + "]".
## - Variantes narrativas Lúcido (>= 50%) vs Actéon (< 50%) e integração opcional no DialogueEngine.

const REQUIRED_66_CSV_KEYS: Array[String] = [
	"UI_HUD_HP", "UI_HUD_STAMINA", "UI_HUD_SANITY", "UI_HUD_AP",
	"UI_SANITY_LUCID", "UI_SANITY_CONTAMINATED", "UI_SANITY_COLLAPSE",
	"UI_TIME_MORNING", "UI_TIME_AFTERNOON", "UI_TIME_DUSK", "UI_TIME_LATE_NIGHT",
	"UI_PERIOD_DAY", "UI_PERIOD_NIGHT",
	"UI_DISTRICT_NORMAL", "UI_DISTRICT_WARNING", "UI_DISTRICT_CORRUPTED",
	"UI_ACTION_REST_BAR", "UI_ACTION_REST_MOTEL", "UI_LANG_SELECT",
	"DISTRICT_NAME_1", "DISTRICT_NAME_2", "DISTRICT_NAME_3",
	"DISTRICT_NAME_4", "DISTRICT_NAME_5", "DISTRICT_NAME_6",
	"ROOM_NAME_MAIN_STREET", "ROOM_NAME_BAR_LOCAL", "ROOM_NAME_COOP_SHED", "ROOM_NAME_HILLSIDE_TRAIL",
	"SKILL_CAT_INTELLECT", "SKILL_CAT_PSYCHE", "SKILL_CAT_PHYSIQUE", "SKILL_CAT_MOTORICS",
	"SKILL_NAME_MYCELIUM_TRAIL", "SKILL_NAME_PLAGUE_TAXONOMY", "SKILL_NAME_ASH_MEMORY",
	"SKILL_NAME_PACK_SCENT", "SKILL_NAME_HIVE_HUM", "SKILL_NAME_BADGE_VOICE",
	"SKILL_NAME_SUBSOIL_BREATH", "SKILL_NAME_CARAPACE_AND_BONE", "SKILL_NAME_CHEMICAL_THIRST",
	"SKILL_NAME_LANTERN_REFLEX", "SKILL_NAME_SURGICAL_HAND", "SKILL_NAME_SHADOW_STEP",
	"COMBAT_EQUIP_REVOLVER", "COMBAT_EQUIP_FLASHLIGHT", "COMBAT_EQUIP_CROWBAR",
	"COMBAT_EQUIP_EXTRACTION_KIT", "COMBAT_EQUIP_STEADY_BREATH",
	"COMBAT_INTERACT_BALLISTIC", "COMBAT_INTERACT_BLUNT", "COMBAT_INTERACT_CORROSIVE",
	"COMBAT_INTERACT_RESONANCE", "COMBAT_INTERACT_PHOTO",
	"COMBAT_CARAPACE_LIGHT", "COMBAT_CARAPACE_ARMORED", "COMBAT_CARAPACE_CORRODED",
	"COMBAT_END_TURN",
	"ITEM_NAME_RESPIRATORY_FILTER", "ITEM_NAME_STABILIZING_ANTIDOTE", "ITEM_NAME_LUCID_TONIC",
	"ITEM_NAME_CORROSIVE_SERUM", "ITEM_NAME_RESONANCE_LURE", "ITEM_NAME_WHISKEY",
	"ITEM_NAME_NIGHT_FLORA", "ITEM_NAME_HIVE_RESIN", "ITEM_NAME_CHITINOUS_ICHOR",
	"ITEM_NAME_PALE_SPORE", "ITEM_NAME_MURKY_WATER",
]

var _loc: LocalizationManager = null


func before_each() -> void:
	_loc = LocalizationManager.new(true)


func after_each() -> void:
	if _loc != null:
		_loc.unregister_from_translation_server()


func test_csv_has_100_percent_key_parity_across_all_5_locales_and_all_66_base_keys() -> void:
	assert_true(_loc.is_loaded(), "LocalizationManager deve carregar CSV e JSONs oficiais sem erros.")
	assert_eq(REQUIRED_66_CSV_KEYS.size(), 70, "Tabela oficial de CYCLE5_PACING_AND_L10N.md §3 contém 70 chaves-base.")

	var base_keys: Array[String] = _loc.get_ui_keys_for_locale("pt-BR")
	assert_gte(base_keys.size(), REQUIRED_66_CSV_KEYS.size())

	# Verifica que todas as chaves-base obrigatórias estão presentes em TODOS os 5 idiomas.
	for loc_code: String in LocalizationManager.SUPPORTED_LOCALES:
		var keys_for_loc: Array[String] = _loc.get_ui_keys_for_locale(loc_code)
		assert_eq(
			keys_for_loc,
			base_keys,
			"Coluna CSV de %s deve ter 100%% de paridade de chaves com pt-BR." % loc_code
		)
		for req_key: String in REQUIRED_66_CSV_KEYS:
			assert_true(keys_for_loc.has(req_key), "Chave obrigatória ausente em %s: %s" % [loc_code, req_key])


func test_narrative_jsons_have_100_percent_key_parity_across_all_5_locales() -> void:
	var base_keys: Array[String] = _loc.get_narrative_keys_for_locale("pt-BR")
	assert_gt(base_keys.size(), 25, "JSON narrativo deve conter boletins AM, telefone, NPCs e pistas.")
	assert_true(base_keys.has("dlg_radio_night1_intro"))
	assert_true(base_keys.has("dlg_helen_day_normal"))
	assert_true(base_keys.has("dlg_helen_skill_lucid"))
	assert_true(base_keys.has("dlg_helen_skill_acteon"))

	for loc_code: String in LocalizationManager.SUPPORTED_LOCALES:
		var keys_for_loc: Array[String] = _loc.get_narrative_keys_for_locale(loc_code)
		assert_eq(
			keys_for_loc,
			base_keys,
			"narrative.json de %s deve ter 100%% de paridade de chaves com pt-BR." % loc_code
		)


func test_translation_server_live_switching_and_canonical_locale_codes() -> void:
	watch_signals(_loc)
	assert_eq(_loc.get_locale(), "pt-BR")
	assert_eq(String(TranslationServer.translate(&"UI_HUD_SANITY")), "Sanidade")

	assert_true(bool(_loc.set_locale("en")["ok"]))
	assert_eq(_loc.get_locale(), "en")
	assert_eq(String(TranslationServer.translate(&"UI_HUD_SANITY")), "Sanity")
	assert_signal_emitted_with_parameters(_loc, "locale_changed", ["en"])

	assert_true(bool(_loc.set_locale("fr")["ok"]))
	assert_eq(String(TranslationServer.translate(&"UI_HUD_SANITY")), "Santé mentale")

	assert_true(bool(_loc.set_locale("jp")["ok"]))
	assert_eq(_loc.get_locale(), "jp", "Código canônico exposto deve continuar sendo jp.")
	assert_eq(String(TranslationServer.translate(&"UI_HUD_SANITY")), "正気度")

	assert_true(bool(_loc.set_locale("es")["ok"]))
	assert_eq(String(TranslationServer.translate(&"UI_HUD_SANITY")), "Cordura")

	assert_true(bool(_loc.set_locale("pt-BR")["ok"]))
	assert_eq(_loc.get_locale(), "pt-BR")
	assert_eq(String(TranslationServer.translate(&"UI_HUD_SANITY")), "Sanidade")

	# Idioma não suportado falha fail-closed mantendo pt-BR ativo.
	var bad_res: Dictionary = _loc.set_locale("de-DE")
	assert_false(bool(bad_res["ok"]))
	assert_eq(bad_res["error"], "UNSUPPORTED_LOCALE:de-DE")
	assert_eq(_loc.get_locale(), "pt-BR")


func test_fail_closed_fallback_chain_and_acteon_sanity_variants() -> void:
	# 1) Chave inexistente retorna exatamente "[MISSING:" + key + "]"
	assert_eq(_loc.tr_ui("NON_EXISTENT_UI_KEY"), "[MISSING:NON_EXISTENT_UI_KEY]")
	assert_eq(_loc.tr_narrative("dlg_non_existent"), "[MISSING:dlg_non_existent]")

	# 2) Testa fallback determinístico ativo -> en -> pt-BR -> [MISSING:key] com tabelas controladas.
	var custom_loc: LocalizationManager = LocalizationManager.new(false)
	custom_loc._ui_tables["en"] = {"ONLY_EN": "English Fallback"}
	custom_loc._ui_tables["pt-BR"] = {"ONLY_PT": "Fallback PT"}
	custom_loc._ui_tables["fr"] = {}
	custom_loc.set_locale("fr")
	assert_eq(custom_loc.tr_ui("ONLY_EN"), "English Fallback", "Idioma sem chave deve cair para en primeiro.")
	assert_eq(custom_loc.tr_ui("ONLY_PT"), "Fallback PT", "Sem ativo nem en, deve cair para pt-BR.")
	assert_eq(custom_loc.tr_ui("NOWHERE"), "[MISSING:NOWHERE]", "Sem nenhuma entrada, deve retornar [MISSING:key].")

	# 3) Variantes Actéon (< 50% Sanidade) vs Lúcido (>= 50% Sanidade) e integração DialogueEngine.
	_loc.set_locale("en")
	var lucid_line: String = _loc.tr_narrative_for_sanity("dlg_helen_skill", 60, 100)
	var acteon_line: String = _loc.tr_narrative_for_sanity("dlg_helen_skill", 40, 100)
	assert_string_contains(lucid_line, "auditors")
	assert_string_contains(acteon_line, "cell")

	var stats: PlayerStats = PlayerStats.new()
	var skills: MentalSkills = MentalSkills.new({"ash_memory": 6})
	var engine: DialogueEngine = DialogueEngine.new()
	engine.configure(skills, stats)
	engine.set_localization_provider(_loc)
	stats.set_sanity(40) # Contaminado (Actéon)
	var dlg: Dictionary = {
		"dialogue_id": "helen_l10n_test",
		"start_node": "intro",
		"nodes": {
			"intro": {
				"speaker": "Helen Park",
				"text_key": "dlg_helen_night_normal",
				"passive_checks": [
					{
						"skill_id": "ash_memory",
						"difficulty": 8,
						"text_key_base": "dlg_helen_skill",
					},
				],
				"choices": [],
			},
		},
	}
	var started: Dictionary = engine.start_dialogue(dlg)
	assert_true(bool(started["ok"]))
	var snap: Dictionary = started["data"] as Dictionary
	assert_string_contains(str(snap["text"]), "Mr. Mercer")
	var interjs: Array = snap["interjections"] as Array
	assert_eq(interjs.size(), 1)
	assert_true(bool((interjs[0] as Dictionary)["unreliable"]))
	assert_string_contains(str((interjs[0] as Dictionary)["text"]), "cell")


func test_repeated_load_all_no_duplication_and_transactional_corrupt_rejection() -> void:
	# 1) Normalização consistente pt-BR/pt_BR e jp/ja.
	assert_eq(LocalizationManager.to_godot_locale("pt-BR"), "pt_BR")
	assert_eq(LocalizationManager.to_godot_locale("pt_BR"), "pt_BR")
	assert_eq(LocalizationManager.to_godot_locale("jp"), "ja")
	assert_eq(LocalizationManager.to_godot_locale("ja"), "ja")
	assert_eq(_loc.tr_narrative_for_sanity("", 50), "[MISSING:]")

	# 2) Recargas repetidas de load_all() não duplicam traduções registradas.
	for _i: int in range(4):
		var reload_res: Dictionary = _loc.load_all()
		assert_true(bool(reload_res["ok"]))
	assert_eq(_loc._registered_translations.size(), 5, "Recargas repetidas devem manter exatamente 5 objetos Translation.")

	# 3) load_all() transacional: JSON com valor não-String falha SEM sobrescrever tabelas válidas nem TranslationServer.
	var tmp_root: String = "user://gut_l10n_corrupt_test"
	var dir: DirAccess = DirAccess.open("user://")
	dir.make_dir_recursive("gut_l10n_corrupt_test")
	for loc_code: String in LocalizationManager.SUPPORTED_LOCALES:
		dir.make_dir_recursive("gut_l10n_corrupt_test/" + loc_code)
		var f: FileAccess = FileAccess.open(tmp_root.path_join(loc_code).path_join("narrative.json"), FileAccess.WRITE)
		if loc_code == "fr":
			f.store_string('{"bad_num_val": 12345}')
		else:
			f.store_string('{"ok_key": "ok"}')
		f.close()

	var bad_csv_path: String = tmp_root.path_join("unclosed.csv")
	var cf: FileAccess = FileAccess.open(bad_csv_path, FileAccess.WRITE)
	cf.store_string('keys,pt-BR,en,fr,jp,es\nUI_TEST,"unclosed,en,fr,jp,es\n')
	cf.close()
	var csv_fail: Dictionary = _loc.load_ui_csv(bad_csv_path)
	assert_false(bool(csv_fail["ok"]), "CSV com aspas não fechadas deve falhar fail-closed.")
	assert_eq(csv_fail["error"], "MALFORMED_CSV_UNCLOSED_QUOTE")

	var trans_fail: Dictionary = _loc.load_all(LocalizationManager.DEFAULT_CSV_PATH, tmp_root)
	assert_false(bool(trans_fail["ok"]), "JSON narrativo com valor não-String deve falhar fail-closed.")
	assert_eq(trans_fail["error"], "INVALID_NARRATIVE_VALUE:bad_num_val")
	# Cache vivo deve permanecer preservado!
	assert_eq(_loc.tr_ui("UI_HUD_SANITY"), "Sanidade")
	assert_true(_loc.get_narrative_keys_for_locale("pt-BR").has("dlg_radio_night1_intro"))

	# Limpeza de arquivos temporários.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(bad_csv_path))
	for loc_code: String in LocalizationManager.SUPPORTED_LOCALES:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_root.path_join(loc_code).path_join("narrative.json")))

