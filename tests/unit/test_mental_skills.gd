extends GutTest

## Testes unitários das 12 skills mentais (MentalSkills):
## - Catálogo oficial de 12 skills em 4 categorias (3 cada).
## - Checagens passivas, rolagens ativas 2d6 determinísticas e penalidade de Sanidade.
## - Leitura defensiva em apply_dict() contra tipos inválidos.


func test_catalog_contains_exact_12_skills_across_4_categories() -> void:
	var all_ids: Array[String] = MentalSkills.get_all_skill_ids()
	assert_eq(all_ids.size(), 12, "Devem existir exatamente 12 skills mentais conforme o GDD.")
	assert_eq(MentalSkills.get_skills_in_category(MentalSkills.Category.INTELLECT).size(), 3)
	assert_eq(MentalSkills.get_skills_in_category(MentalSkills.Category.PSYCHE).size(), 3)
	assert_eq(MentalSkills.get_skills_in_category(MentalSkills.Category.PHYSIQUE).size(), 3)
	assert_eq(MentalSkills.get_skills_in_category(MentalSkills.Category.MOTORICS).size(), 3)


func test_passive_and_active_checks_apply_sanity_penalties() -> void:
	var skills: MentalSkills = MentalSkills.new({"logic": 4, "empathy": 3})

	# Passivo: 4 + 6 - 0 = 10 >= 10 (passa com Sanidade cheia).
	var pass_high_sanity: Dictionary = skills.check_passive("logic", 10, 100)
	assert_true(bool(pass_high_sanity["ok"]))
	assert_true(bool(pass_high_sanity["passed"]))

	# Com Sanidade baixa (< 50 -> penalidade -1): 4 + 6 - 1 = 9 < 10 (falha).
	var pass_low_sanity: Dictionary = skills.check_passive("logic", 10, 40)
	assert_false(bool(pass_low_sanity["passed"]))
	assert_eq(int(pass_low_sanity["sanity_penalty"]), 1)

	# Teste ativo determinístico (fixed_roll = 7): 7 + 3 - 0 = 10 >= 10 (passa).
	var active_ok: Dictionary = skills.roll_active_check("empathy", 10, 100, 7)
	assert_true(bool(active_ok["passed"]))
	assert_eq(int(active_ok["total"]), 10)

	# Com Sanidade crítica (< 25 -> penalidade -2): 7 + 3 - 2 = 8 < 10 (falha).
	var active_crit_sanity: Dictionary = skills.roll_active_check("empathy", 10, 20, 7)
	assert_false(bool(active_crit_sanity["passed"]))
	assert_eq(int(active_crit_sanity["sanity_penalty"]), 2)

	# Regra 2d6: rolagem 2 sempre falha; rolagem 12 sempre passa.
	assert_false(bool(skills.roll_active_check("logic", 1, 100, 2)["passed"]))
	assert_true(bool(skills.roll_active_check("logic", 99, 10, 12)["passed"]))


func test_unknown_skill_fails_closed_and_apply_dict_tolerates_bad_values() -> void:
	var skills: MentalSkills = MentalSkills.new()
	var bad_check: Dictionary = skills.check_passive("telepathy", 8, 100)
	assert_false(bool(bad_check["ok"]))
	assert_string_starts_with(str(bad_check["error"]), "UNKNOWN_SKILL_ID:")

	skills.apply_dict({"logic": 8, "empathy": null, "rhetoric": 3.5, "perception": 99})
	assert_eq(skills.get_skill("logic"), 8)
	assert_eq(skills.get_skill("mycelium_trail"), 8, "Alias legado logic deve mapear para mycelium_trail.")
	assert_eq(skills.get_skill("empathy"), MentalSkills.DEFAULT_SKILL_LEVEL)
	assert_eq(skills.get_skill("rhetoric"), MentalSkills.DEFAULT_SKILL_LEVEL)
	assert_eq(skills.get_skill("perception"), MentalSkills.MAX_SKILL_LEVEL)
	assert_eq(skills.get_skill("surgical_hand"), MentalSkills.MAX_SKILL_LEVEL)


func test_canonical_12_contaminated_skills_and_legacy_alias_precedence() -> void:
	var skills: MentalSkills = MentalSkills.new()
	# Ressalva 2: quando payload mistura chave legada e canônica, a chave canônica prevalece sempre.
	skills.apply_dict({
		"logic": 2,
		"mycelium_trail": 9,
		"empathy": 7,
		"pack_scent": 4,
		"strength": 6,
	})
	assert_eq(skills.get_skill("mycelium_trail"), 9, "Chave canônica mycelium_trail deve prevalecer sobre alias legado logic.")
	assert_eq(skills.get_skill("pack_scent"), 4, "Chave canônica pack_scent deve prevalecer sobre alias legado empathy.")
	assert_eq(skills.get_skill("chemical_thirst"), 6, "Alias legado strength sem canônica deve hidratar chemical_thirst.")

	# Exportação to_dict() deve conter EXCLUSIVAMENTE as 12 chaves canônicas novas.
	var exported: Dictionary = skills.to_dict()
	assert_eq(exported.size(), 12)
	assert_true(exported.has("mycelium_trail"))
	assert_true(exported.has("surgical_hand"))
	assert_false(exported.has("logic"), "to_dict() não deve exportar aliases legados.")
	assert_false(exported.has("empathy"), "to_dict() não deve exportar aliases legados.")

	# Sinalizador Actéon (unreliable) deve ser false em >= 50% e true em < 50%.
	assert_false(bool(skills.check_passive("mycelium_trail", 8, 50)["unreliable"]))
	assert_true(bool(skills.check_passive("mycelium_trail", 8, 49)["unreliable"]))
	assert_true(bool(skills.roll_active_check("surgical_hand", 10, 30, 7)["unreliable"]))
