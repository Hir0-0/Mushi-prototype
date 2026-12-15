extends GutTest

## Testes unitários do domínio de combate Sulfur (CombatTypes e CombatEnemy — Issue #10):
## - Multiplicadores de Carapaça & Exposição, compatibilidade legada Element e gore #6B1D24.
## - IA em tempo real step_ai(delta) com stop_distance < attack_range (Ressalva 3) e WINDUP cancelável.


func test_carapace_and_legacy_element_multipliers() -> void:
	assert_almost_eq(
		CombatTypes.get_carapace_damage_multiplier(CombatTypes.InteractionType.BALLISTIC, CombatTypes.CarapaceState.ARMORED_CLOSED, false),
		0.4, 0.001, "Balístico contra placa fechada deve reduzir dano (-60%)."
	)
	assert_almost_eq(
		CombatTypes.get_carapace_damage_multiplier(CombatTypes.InteractionType.BALLISTIC, CombatTypes.CarapaceState.CORRODED, false),
		1.5, 0.001, "Carapaça corroída deve ampliar dano em 1.5x."
	)
	assert_almost_eq(
		CombatTypes.get_carapace_damage_multiplier(CombatTypes.InteractionType.BALLISTIC, CombatTypes.CarapaceState.ARMORED_CLOSED, true),
		1.0, 0.001, "Tiro direto nos Olhos Compostos ignora redução de placa fechada."
	)
	var weaknesses: Array[int] = [CombatTypes.Element.FIRE]
	var resistances: Array[int] = [CombatTypes.Element.PHYSICAL]
	assert_almost_eq(CombatTypes.get_element_multiplier(CombatTypes.Element.FIRE, weaknesses, resistances), 1.5, 0.001)
	assert_almost_eq(CombatTypes.get_element_multiplier(CombatTypes.Element.PHYSICAL, weaknesses, resistances), 0.5, 0.001)


func test_enemy_damage_combines_weak_point_exposure_gore_and_sanity() -> void:
	var sporling: CombatEnemy = CombatEnemy.create_sporling_worker("sporling_test")

	# Tiro balístico normal em carapaça leve (20 * 1.0 * 1.0 * 1.0 = 20)
	var body_hit: Dictionary = sporling.apply_damage(20, CombatTypes.Element.PHYSICAL, false, 1.0)
	assert_eq(int(body_hit["final_damage"]), 20)
	assert_eq(sporling.hp, 40)
	assert_false(bool(body_hit["killed"]))

	# Foto-exposição marca ponto fraco (2.5x); disparo em ponto fraco com sanidade 0.85x -> 43 + gore_triggered.
	sporling.apply_interaction(0, 0, CombatTypes.InteractionType.PHOTO_EXPOSURE, false, 1.0, true)
	assert_true(sporling.exposed)
	var weak_hit: Dictionary = sporling.apply_interaction(20, 0, CombatTypes.InteractionType.BALLISTIC, true, 0.85)
	assert_eq(int(weak_hit["final_damage"]), 43)
	assert_true(bool(weak_hit["gore_triggered"]), "Acerto crítico/abate deve acionar feedback de gore #6B1D24.")
	assert_true(bool(weak_hit["killed"]))
	assert_false(sporling.is_alive())
	assert_eq(sporling.ai_state, CombatTypes.EnemyAIState.DEAD)


func test_enemy_realtime_ai_respects_stop_distance_and_windup_attack() -> void:
	var worker: CombatEnemy = CombatEnemy.create_sporling_worker("ai_worker")
	worker.world_position = Vector3(0.0, 0.0, -5.0)
	var player_pos: Vector3 = Vector3(0.0, 0.0, 0.0)

	# Aproxima-se por 3s em passos de 0.1s: nunca pode ficar mais perto que stop_distance (1.65m).
	var saw_windup: bool = false
	var saw_attack: bool = false
	for _i: int in range(30):
		var step_res: Dictionary = worker.step_ai(0.1, player_pos, false)
		var dist: float = Vector2(worker.world_position.x - player_pos.x, worker.world_position.z - player_pos.z).length()
		assert_gte(dist, worker.stop_distance - 0.01, "Ressalva 3: IA nunca pode atravessar stop_distance e invadir a câmera.")
		if int(step_res["ai_state"]) == CombatTypes.EnemyAIState.WINDUP:
			saw_windup = true
		if bool(step_res["attacked"]):
			saw_attack = true
			assert_eq(int(step_res["hp_damage"]), worker.attack_damage)

	assert_true(saw_windup, "Inimigo em attack_range deve entrar em telegrafia WINDUP.")
	assert_true(saw_attack, "Após concluir WINDUP em alcance, inimigo deve disparar o ataque.")
