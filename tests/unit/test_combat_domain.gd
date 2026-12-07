extends GutTest

## Testes unitários do domínio de combate (CombatTypes e CombatEnemy):
## - Multiplicadores elementais (fraqueza 1.5x, resistência 0.5x, neutro 1.0x).
## - Multiplicador de ponto fraco (2.0x) e penalidades de Sanidade (AP e dano).


func test_elemental_multipliers_cover_weakness_resistance_and_neutral() -> void:
	var weaknesses: Array[int] = [CombatTypes.Element.FIRE]
	var resistances: Array[int] = [CombatTypes.Element.PHYSICAL]

	assert_almost_eq(
		CombatTypes.get_element_multiplier(CombatTypes.Element.FIRE, weaknesses, resistances),
		1.5,
		0.001,
		"Elemento em fraquezas deve multiplicar dano por 1.5x."
	)
	assert_almost_eq(
		CombatTypes.get_element_multiplier(CombatTypes.Element.PHYSICAL, weaknesses, resistances),
		0.5,
		0.001,
		"Elemento em resistências deve multiplicar dano por 0.5x."
	)
	assert_almost_eq(
		CombatTypes.get_element_multiplier(CombatTypes.Element.ELECTRIC, weaknesses, resistances),
		1.0,
		0.001,
		"Elemento neutro deve manter 1.0x."
	)


func test_sanity_penalties_reduce_ap_and_damage() -> void:
	assert_eq(CombatTypes.get_sanity_ap_penalty(100), 0)
	assert_almost_eq(CombatTypes.get_sanity_damage_multiplier(100), 1.0, 0.001)

	assert_eq(CombatTypes.get_sanity_ap_penalty(40), 1, "Sanidade abaixo de 50 deve reduzir 1 AP.")
	assert_almost_eq(CombatTypes.get_sanity_damage_multiplier(40), 0.75, 0.001)

	assert_eq(CombatTypes.get_sanity_ap_penalty(15), 2, "Sanidade crítica (< 25) deve reduzir 2 AP.")
	assert_almost_eq(CombatTypes.get_sanity_damage_multiplier(15), 0.5, 0.001)


func test_enemy_damage_combines_weak_point_element_and_sanity() -> void:
	var sporling: CombatEnemy = CombatEnemy.create_sporling_worker("sporling_test")

	# Tiro físico normal (20 * 1.0 * 1.0 * 1.0 = 20)
	var body_hit: Dictionary = sporling.apply_damage(20, CombatTypes.Element.PHYSICAL, false, 1.0)
	assert_eq(int(body_hit["final_damage"]), 20)
	assert_eq(sporling.hp, 40)
	assert_false(bool(body_hit["killed"]))

	# Acerto de Fogo (1.5x) em ponto fraco (2.0x) com sanidade reduzida (0.75x):
	# 20 * 1.5 * 2.0 * 0.75 = 45 -> mata o inimigo (40 - 45 = 0).
	var weak_fire_hit: Dictionary = sporling.apply_damage(20, CombatTypes.Element.FIRE, true, 0.75)
	assert_eq(int(weak_fire_hit["final_damage"]), 45)
	assert_true(bool(weak_fire_hit["killed"]))
	assert_false(sporling.is_alive())
