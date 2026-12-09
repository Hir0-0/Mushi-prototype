extends GutTest

## Testes unitários do dono único SanityRules (Issue #6 — GAMEPLAY.md §5):
## - Limiares oficiais unificados: >= 50% Lúcido, 30%..49% Contaminado (Actéon), < 30% Colapso (-1 AP).
## - Cálculo proporcional para qualquer max_sanity (não acoplado a 100).
## - Tremor de mira, vozes não-confiáveis e anulação do tremor via Firmar Fôlego (steady_aim).


func test_official_50_and_30_percent_thresholds_and_exact_boundaries() -> void:
	# 100% e 50% -> Lúcido
	assert_eq(SanityRules.get_state(100, 100), SanityRules.SanityState.LUCID)
	assert_eq(SanityRules.get_state(50, 100), SanityRules.SanityState.LUCID)
	assert_eq(SanityRules.get_ap_penalty(50, 100), 0)
	assert_eq(SanityRules.get_skill_check_penalty(50, 100), 0)
	assert_false(SanityRules.has_aim_tremor(50, 100))
	assert_false(SanityRules.are_skills_unreliable(50, 100))
	assert_almost_eq(SanityRules.get_damage_multiplier(50, 100), 1.0, 0.001)

	# 49% e 30% -> Contaminado (Actéon): 0 AP de penalidade, -1 em testes mentais, tremor + vozes instáveis
	assert_eq(SanityRules.get_state(49, 100), SanityRules.SanityState.CONTAMINATED)
	assert_eq(SanityRules.get_state(30, 100), SanityRules.SanityState.CONTAMINATED)
	assert_eq(SanityRules.get_ap_penalty(49, 100), 0)
	assert_eq(SanityRules.get_ap_penalty(30, 100), 0)
	assert_eq(SanityRules.get_skill_check_penalty(30, 100), 1)
	assert_true(SanityRules.has_aim_tremor(49, 100))
	assert_true(SanityRules.are_skills_unreliable(30, 100))
	assert_almost_eq(SanityRules.get_damage_multiplier(30, 100), 0.85, 0.001)

	# 29% e 0% -> Colapso: -1 AP, -2 em testes mentais, dano 0.70x
	assert_eq(SanityRules.get_state(29, 100), SanityRules.SanityState.COLLAPSE)
	assert_eq(SanityRules.get_state(0, 100), SanityRules.SanityState.COLLAPSE)
	assert_eq(SanityRules.get_ap_penalty(29, 100), 1)
	assert_eq(SanityRules.get_skill_check_penalty(29, 100), 2)
	assert_true(SanityRules.has_aim_tremor(29, 100))
	assert_true(SanityRules.are_skills_unreliable(0, 100))
	assert_almost_eq(SanityRules.get_damage_multiplier(29, 100), 0.70, 0.001)


func test_proportional_thresholds_for_non_100_max_sanity_and_steady_aim_override() -> void:
	# Com max_sanity = 200: 100 = 50% (Lúcido), 99 = 49.5% (Contaminado), 60 = 30% (Contaminado), 59 = 29.5% (Colapso)
	assert_eq(SanityRules.get_state(100, 200), SanityRules.SanityState.LUCID)
	assert_eq(SanityRules.get_state(99, 200), SanityRules.SanityState.CONTAMINATED)
	assert_eq(SanityRules.get_state(60, 200), SanityRules.SanityState.CONTAMINATED)
	assert_eq(SanityRules.get_state(59, 200), SanityRules.SanityState.COLLAPSE)
	assert_eq(SanityRules.get_ap_penalty(60, 200), 0)
	assert_eq(SanityRules.get_ap_penalty(59, 200), 1)

	# Firmar Fôlego (steady_aim == true) restaura 1.0x de precisão mesmo em Contaminado ou Colapso.
	assert_almost_eq(SanityRules.get_damage_multiplier(40, 100, true), 1.0, 0.001)
	assert_almost_eq(SanityRules.get_damage_multiplier(10, 100, true), 1.0, 0.001)


func test_game_hud_displays_official_sanity_state_preserving_sanity_text_contract() -> void:
	var hud: GameHUD = GameHUD.new()
	add_child_autofree(hud)
	var stats: PlayerStats = PlayerStats.new()
	hud.bind_stats(stats)

	assert_eq(str(hud.get_displayed_values()["sanity_text"]), "Sanidade: 100 / 100")
	assert_string_contains(str(hud.get_displayed_values()["sanity_state_text"]), "Lúcido")

	stats.set_sanity(40)
	assert_eq(str(hud.get_displayed_values()["sanity_text"]), "Sanidade: 40 / 100")
	assert_string_contains(str(hud.get_displayed_values()["sanity_state_text"]), "Actéon")

	stats.set_sanity(20)
	assert_eq(str(hud.get_displayed_values()["sanity_text"]), "Sanidade: 20 / 100")
	assert_string_contains(str(hud.get_displayed_values()["sanity_state_text"]), "Colapso")
