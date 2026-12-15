extends GutTest

## Testes unitários de Carapaça & Exposição, Phármakon [Q] e Extração em Tempo Real [Segurar E] (Issue #10).

var _stats: PlayerStats = null
var _skills: MentalSkills = null
var _inv: InventoryManager = null
var _combat: CombatManager = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_skills = MentalSkills.new()
	_inv = InventoryManager.new()
	LootTable.populate_default_catalog(_inv)
	_combat = CombatManager.new()
	_combat.set_combat_context(_skills, _inv, _stats)


func test_ballistic_vs_armored_closed_corrosive_dissolve_and_photo_exposure() -> void:
	var stalker: CombatEnemy = CombatEnemy.create_carapace_stalker("stalker_1")
	stalker.world_position = Vector3(0.0, 0.0, -8.0)
	_inv.add_item("corrosive_chitin_serum", 1)
	_combat.start_combat(_stats, [stalker], 6)

	# 1) Balístico contra Carapaça Fechada sofre -60% (0.4x -> round(22 * 0.4) = 9).
	var blocked_shot: Dictionary = _combat.fire_revolver({
		"hit": true,
		"enemy_id": "stalker_1",
		"is_weak_point": false,
	})
	assert_true(bool(blocked_shot["ok"]))
	assert_eq(int(blocked_shot["data"]["final_damage"]), 9)
	assert_eq(stalker.carapace_state, CombatTypes.CarapaceState.ARMORED_CLOSED)

	# 2) [Q] Soro Corrosivo dissolve ARMORED_CLOSED -> CORRODED com gore #6B1D24 e rebote -5 Sanidade.
	watch_signals(_combat)
	_combat.set_equipped_pharmakon("corrosive_chitin_serum")
	var corr_res: Dictionary = _combat.use_equipped_pharmakon("stalker_1")
	assert_true(bool(corr_res["ok"]))
	assert_eq(stalker.carapace_state, CombatTypes.CarapaceState.CORRODED)
	assert_eq(_stats.sanity, 95)
	assert_signal_emitted(_combat, "gore_triggered")

	# 3) Lanterna expõe ponto fraco; tiro em ponto fraco + carapaça corroída = round(22 * 1.5 * 2.5) = 83!
	assert_true(bool(_combat.apply_lantern_exposure("stalker_1")["ok"]))
	assert_true(stalker.exposed)
	_combat.step(0.5, Vector3.ZERO)
	stalker.hp = 120
	var weak_shot: Dictionary = _combat.fire_revolver({
		"hit": true,
		"enemy_id": "stalker_1",
		"is_weak_point": true,
	})
	assert_true(bool(weak_shot["ok"]))
	assert_eq(int(weak_shot["data"]["final_damage"]), 83)


func test_blunt_posture_break_stun_and_realtime_hold_extraction() -> void:
	var sporling: CombatEnemy = CombatEnemy.create_sporling_worker("s1")
	sporling.world_position = Vector3(0.0, 0.0, -5.0)
	_combat.start_combat(_stats, [sporling], 2)

	# Barra de Ferro fora de alcance (> 3.5m) falha com OUT_OF_RANGE sem gastar Stamina.
	var far_blunt: Dictionary = _combat.perform_melee_swing("s1", 5.0)
	assert_false(bool(far_blunt["ok"]))
	assert_eq(far_blunt["error"], "OUT_OF_RANGE")
	assert_eq(_stats.stamina, 100)

	# Extração segurando [E] em alvo NÃO atordoado falha com TARGET_NOT_STUNNED sem gastar Stamina.
	var not_stunned: Dictionary = _combat.update_extraction_hold(0.5, true, "s1", 1.5)
	assert_false(bool(not_stunned["ok"]))
	assert_eq(not_stunned["error"], "TARGET_NOT_STUNNED")
	assert_eq(_stats.stamina, 100)

	# Golpe de Barra de Ferro em alcance quebra postura (35 >= 30) e atordoa por 3.5s.
	var hit1: Dictionary = _combat.perform_melee_swing("s1", 2.0)
	assert_true(bool(hit1["ok"]))
	assert_true(sporling.is_stunned())
	assert_eq(_stats.stamina, 100 - CombatManager.MELEE_STAMINA_COST)

	# Segurar [E] por 0.9s (50%) ainda não conclui; completar 1.8s extrai +2 doses e consome 15 Stamina.
	var mid_ext: Dictionary = _combat.update_extraction_hold(0.9, true, "s1", 1.8)
	assert_true(bool(mid_ext["ok"]))
	assert_false(bool(mid_ext["data"]["completed"]))
	assert_almost_eq(float(mid_ext["data"]["progress"]), 0.5, 0.05)

	var done_ext: Dictionary = _combat.update_extraction_hold(1.0, true, "s1", 1.8)
	assert_true(bool(done_ext["ok"]))
	assert_true(bool(done_ext["data"]["completed"]))
	assert_true(bool(done_ext["data"]["extracted"]))
	assert_eq(_inv.get_item_count("altered_hive_resin"), 2)

	# Tentar extrair novamente falha com SPECIMEN_ALREADY_EXTRACTED.
	var dup_ext: Dictionary = _combat.update_extraction_hold(0.5, true, "s1", 1.8)
	assert_false(bool(dup_ext["ok"]))
	assert_eq(dup_ext["error"], "SPECIMEN_ALREADY_EXTRACTED")


func test_extraction_tremor_failure_in_low_sanity_applies_minus_12_sanity() -> void:
	var stalker: CombatEnemy = CombatEnemy.create_carapace_stalker("st1")
	stalker.stun_timer = 4.0
	_stats.set_sanity(40) # Actéon (< 50%): exige teste de surgical_hand (Dif 10).
	_skills.set_skill("surgical_hand", 2)
	_combat.start_combat(_stats, [stalker])

	var ext_fail: Dictionary = _combat.update_extraction_hold(CombatManager.EXTRACTION_HOLD_DURATION_SEC + 0.1, true, "st1", 1.5, 4)
	assert_true(bool(ext_fail["ok"]))
	assert_false(bool(ext_fail["data"]["extracted"]))
	assert_true(bool(ext_fail["data"]["tremor_failure"]))
	assert_eq(_stats.stamina, 100 - CombatManager.EXTRACTION_STAMINA_COST)
	assert_eq(_stats.sanity, 28, "Falha por tremor deve aplicar -12 Sanidade.")
	assert_eq(_inv.get_item_count("chitinous_ichor"), 0)


func test_resonance_aoe_disorients_swarm_and_lucid_tonic_applies_reload_rebound() -> void:
	var s1: CombatEnemy = CombatEnemy.create_sporling_worker("s1")
	var s2: CombatEnemy = CombatEnemy.create_sporling_worker("s2")
	_inv.add_item("resonance_lure", 1)
	_inv.add_item("lucid_awakening_tonic", 1)
	_inv.add_item("ammo_38_cartridge", 4)
	_stats.set_sanity(35)
	_combat.start_combat(_stats, [s1, s2], 2)

	# Isca de Ressonância desorienta ambos em tempo real (6.0s).
	assert_true(bool(_inv.use_item_in_combat("resonance_lure", _combat)["ok"]))
	assert_true(s1.is_disoriented())
	assert_true(s2.is_disoriented())

	# Tônico de Lúcido Despertar restaura Sanidade (35 -> 70) com rebote de recarga mais lenta.
	assert_true(bool(_inv.use_item_in_combat("lucid_awakening_tonic", _combat)["ok"]))
	assert_eq(_stats.sanity, 70)
	var reload_res: Dictionary = _combat.start_reload()
	assert_true(bool(reload_res["ok"]))
	assert_gt(float(reload_res["data"]["duration"]), CombatManager.BASE_RELOAD_DURATION_SEC, "Rebote do tônico deve desacelerar recarga em tempo real.")


func test_pharmakon_synthesis_recipes_work_order_independently() -> void:
	_inv.add_item("chitinous_ichor", 1)
	_inv.add_item("battery_acid", 1)
	assert_true(bool(_inv.combine_items("battery_acid", "chitinous_ichor")["ok"]))
	assert_eq(_inv.get_item_count("corrosive_chitin_serum"), 1)

	_inv.add_item("conductive_mycelium", 1)
	_inv.add_item("altered_hive_resin", 1)
	assert_true(bool(_inv.combine_items("altered_hive_resin", "conductive_mycelium")["ok"]))
	assert_eq(_inv.get_item_count("resonance_lure"), 1)

	_inv.add_item("nocturnal_flora", 1)
	_inv.add_item("coffee_herbs", 1)
	assert_true(bool(_inv.combine_items("coffee_herbs", "nocturnal_flora")["ok"]))
	assert_eq(_inv.get_item_count("lucid_awakening_tonic"), 1)
