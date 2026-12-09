extends GutTest

## Testes unitários do Sistema de Carapaça & Exposição, Barra de Equipamentos, Phármakon e Extração Ativa (Issue #6).
## Cobre:
## - Todas as 5 interações (Balístico, Contundente, Corrosivo, Ressonância, Foto-exposição).
## - Ressalva 3: validação fail-closed de OUT_OF_RANGE e TARGET_NOT_STUNNED ANTES de gastar AP/Stamina.
## - Extração Ativa com Pureza Alta (2x espécime no inventário) e falha por tremor (< 50% -> -12 Sanidade).
## - Tambor .38 (6 munições, AMMO_EMPTY, Recarregar / Firmar Fôlego) e rebote de Phármakon (-1 AP próx. turno).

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
	_combat.set_combat_context(_skills, _inv)


func test_ballistic_vs_armored_closed_corrosive_dissolve_and_photo_exposure() -> void:
	var stalker: CombatEnemy = CombatEnemy.create_carapace_stalker("stalker_1")
	_inv.add_item("corrosive_chitin_serum", 1)
	_combat.start_combat(_stats, [stalker])

	# 1) Balístico contra Carapaça Fechada sofre -60% (0.4x -> 20 * 0.4 = 8 de dano).
	var blocked_shot: Dictionary = _combat.execute_fps_shot(0, {
		"hit": true,
		"enemy_id": "stalker_1",
		"is_weak_point": false,
	})
	assert_true(bool(blocked_shot["ok"]))
	assert_eq(int(blocked_shot["data"]["final_damage"]), 8, "Balístico em carapaça fechada deve causar -60% (0.4x).")
	assert_eq(stalker.carapace_state, CombatTypes.CarapaceState.ARMORED_CLOSED)

	# 2) Soro Corrosivo (1 AP, Phármakon) dissolve a carapaça (ARMORED_CLOSED -> CORRODED) e aplica -5 Sanidade de rebote.
	var corr_res: Dictionary = _inv.use_item_in_combat("corrosive_chitin_serum", _combat, "stalker_1")
	assert_true(bool(corr_res["ok"]))
	assert_eq(stalker.carapace_state, CombatTypes.CarapaceState.CORRODED, "Soro Corrosivo deve dissolver a carapaça fechada.")
	assert_eq(_stats.sanity, 95, "Rebote cáustico do Soro Corrosivo deve aplicar -5 Sanidade.")

	# 3) Lanterna Analógica (1 AP) expõe ponto fraco; próximo turno, tiro em ponto fraco exposto + carapaça corroída:
	# 20 * 1.5 (corroída) * 2.5 (exposto) = 75 de dano!
	assert_true(bool(_combat.play_card(1, "stalker_1")["ok"]))
	assert_true(stalker.exposed)
	_stats.set_ap(4)
	stalker.hp = 100
	var weak_shot: Dictionary = _combat.execute_fps_shot(0, {
		"hit": true,
		"enemy_id": "stalker_1",
		"is_weak_point": true,
	})
	assert_true(bool(weak_shot["ok"]))
	assert_eq(int(weak_shot["data"]["final_damage"]), 75, "Carapaça corroída (1.5x) + ponto fraco iluminado (2.5x) deve causar 75.")


func test_blunt_posture_break_stun_and_fail_closed_range_and_extraction() -> void:
	var sporling: CombatEnemy = CombatEnemy.create_sporling_worker("s1") # max_posture = 45
	_combat.start_combat(_stats, [sporling])

	# Ressalva 3: Barra de Ferro (slot 2) fora de alcance (> 3.5m) falha com OUT_OF_RANGE SEM gastar AP nem Stamina!
	var far_blunt: Dictionary = _combat.play_card(2, "s1", false, 5.0)
	assert_false(bool(far_blunt["ok"]))
	assert_eq(far_blunt["error"], "OUT_OF_RANGE")
	assert_eq(_stats.ap, 4, "OUT_OF_RANGE não pode consumir AP.")
	assert_eq(_stats.stamina, 100, "OUT_OF_RANGE não pode consumir Stamina.")

	# Ressalva 3: Kit de Extração (slot 3) em alvo NÃO atordoado falha com TARGET_NOT_STUNNED SEM gastar AP nem Stamina!
	var not_stunned: Dictionary = _combat.play_card(3, "s1", false, 1.5)
	assert_false(bool(not_stunned["ok"]))
	assert_eq(not_stunned["error"], "TARGET_NOT_STUNNED")
	assert_eq(_stats.ap, 4, "TARGET_NOT_STUNNED não pode consumir AP.")
	assert_eq(_stats.stamina, 100, "TARGET_NOT_STUNNED não pode consumir Stamina.")

	# 1 golpe de Barra de Ferro (35 >= 30 postura de Carapaça Leve) quebra a postura e atordoa s1 imediatamente!
	var hit1: Dictionary = _combat.play_card(2, "s1", false, 2.0)
	assert_true(bool(hit1["ok"]))
	assert_true(sporling.is_stunned(), "Quebra de postura por Contundente deve atordoar o Operário Esporulado.")
	assert_eq(_stats.ap, 2)
	assert_eq(_stats.stamina, 85)

	# Avança turno mantendo 2 turnos de atordoamento: inimigo atordoado pula ataque e ainda permite extração no turno 2.
	sporling.stunned_turns = 2
	var turn_res: Dictionary = _combat.end_player_turn()
	assert_true(bool(turn_res["ok"]))
	assert_true(bool((turn_res["data"]["enemy_attacks"] as Array)[0]["skipped_stunned"]), "Inimigo atordoado deve perder o ataque.")
	assert_eq(_stats.hp, 100, "Inimigo atordoado não pode causar dano ao jogador.")
	assert_eq(_stats.stamina, 100, "Início do próximo turno deve recuperar +25 Stamina (limitado a max_stamina).")

	# Extração Ativa fora de alcance falha ANTES de gastar recursos.
	var far_ext: Dictionary = _combat.play_card(3, "s1", false, 4.0)
	assert_false(bool(far_ext["ok"]))
	assert_eq(far_ext["error"], "OUT_OF_RANGE")
	assert_eq(_stats.ap, 4)

	# Extração Ativa em alcance (<= 3.5m) com Sanidade Lúcida (>= 50%): rende 2x altered_hive_resin no inventário!
	var ext_ok: Dictionary = _combat.play_card(3, "s1", false, 1.8)
	assert_true(bool(ext_ok["ok"]))
	assert_true(bool(ext_ok["data"]["extracted"]))
	assert_eq(int(ext_ok["data"]["yield_quantity"]), 2)
	assert_eq(_inv.get_item_count("altered_hive_resin"), 2, "Extração de Pureza Alta deve render 2 doses no inventário.")
	assert_eq(_stats.ap, 2)
	assert_eq(_stats.stamina, 85)

	# Tentar extrair novamente o mesmo alvo falha com SPECIMEN_ALREADY_EXTRACTED sem gastar AP/Stamina.
	var ext_dup: Dictionary = _combat.play_card(3, "s1", false, 1.8)
	assert_false(bool(ext_dup["ok"]))
	assert_eq(ext_dup["error"], "SPECIMEN_ALREADY_EXTRACTED")
	assert_eq(_stats.ap, 2)
	assert_eq(_stats.stamina, 85)


func test_extraction_tremor_failure_in_low_sanity_spends_resources_and_applies_minus_12_sanity() -> void:
	var stalker: CombatEnemy = CombatEnemy.create_carapace_stalker("st1")
	stalker.stunned_turns = 1
	_stats.set_sanity(40) # Contaminado (< 50%): exige teste de surgical_hand (Dif 10).
	_skills.set_skill("surgical_hand", 2)
	_combat.start_combat(_stats, [stalker])

	# Rolagem fixa 4: 4 + 2 - 1 (penalidade Sanidade) = 5 < 10 -> falha por tremor!
	var ext_fail: Dictionary = _combat.play_card(3, "st1", false, 1.5, 4)
	assert_true(bool(ext_fail["ok"]), "Falha por tremor resolve como ação concluída com penalidade.")
	assert_false(bool(ext_fail["data"]["extracted"]))
	assert_true(bool(ext_fail["data"]["tremor_failure"]))
	assert_eq(_stats.ap, 2, "Falha por tremor deve consumir os 2 AP da tentativa.")
	assert_eq(_stats.stamina, 85, "Falha por tremor deve consumir os 15 Stamina da tentativa.")
	assert_eq(_stats.sanity, 28, "Falha por tremor na extração deve aplicar -12 Sanidade.")
	assert_eq(_inv.get_item_count("chitinous_ichor"), 0)


func test_resonance_aoe_breaks_swarm_bonus_and_lucid_tonic_applies_next_turn_ap_rebound() -> void:
	var s1: CombatEnemy = CombatEnemy.create_sporling_worker("s1")
	var s2: CombatEnemy = CombatEnemy.create_sporling_worker("s2")
	_inv.add_item("resonance_lure", 1)
	_inv.add_item("lucid_awakening_tonic", 1)
	_stats.set_sanity(35)
	_combat.start_combat(_stats, [s1, s2])

	# Isca de Ressonância (1 AP, AoE) desorienta ambos os enxames e quebra bônus de coordenação.
	var res_lure: Dictionary = _inv.use_item_in_combat("resonance_lure", _combat)
	assert_true(bool(res_lure["ok"]))
	assert_true(s1.is_disoriented())
	assert_true(s2.is_disoriented())

	# Tônico de Lúcido Despertar (1 AP): restaura +35 Sanidade (35 -> 70 Lúcido) com rebote de -1 AP no próximo turno.
	var tonic_res: Dictionary = _inv.use_item_in_combat("lucid_awakening_tonic", _combat)
	assert_true(bool(tonic_res["ok"]))
	assert_eq(_stats.sanity, 70)

	# Encerra turno: inimigos desorientados causam dano reduzido (round(12 * 0.7) = 8 cada -> 16 total, sem bônus de enxame)
	# e o rebote de -1 AP reduz o AP inicial do turno 2 de 4 para 3 mesmo estando Lúcido!
	var end_res: Dictionary = _combat.end_player_turn()
	assert_true(bool(end_res["ok"]))
	assert_eq(_stats.hp, 100 - 8 - 8, "Ressonância deve quebrar bônus de enxame e reduzir dano para 70%.")
	assert_eq(int(end_res["data"]["applied_rebound"]), 1)
	assert_eq(_stats.ap, 3, "Rebote do Tônico Lúcido deve aplicar -1 AP no turno seguinte.")


func test_revolver_ammo_empty_and_reload_steady_aim_negates_tremor() -> void:
	var dummy: CombatEnemy = CombatEnemy.new({
		"enemy_id": "dummy",
		"display_name": "Hospedeiro",
		"max_hp": 300,
		"carapace_state": CombatTypes.CarapaceState.LIGHT,
	})
	_stats.set_sanity(40) # Contaminado (0.85x sem Firmar Fôlego).
	_combat.start_combat(_stats, [dummy])

	# Consome as 6 munições do tambor (recarregando AP entre disparos para testar o tambor).
	for _i: int in range(6):
		_stats.set_ap(4)
		var shot: Dictionary = _combat.execute_fps_shot(0, {"hit": true, "enemy_id": "dummy", "is_weak_point": false})
		assert_true(bool(shot["ok"]))
	assert_eq(_combat.get_ammo(), 0)

	# 7º disparo deve falhar com AMMO_EMPTY sem gastar AP.
	_stats.set_ap(4)
	var empty_shot: Dictionary = _combat.execute_fps_shot(0, {"hit": true, "enemy_id": "dummy", "is_weak_point": false})
	assert_false(bool(empty_shot["ok"]))
	assert_eq(empty_shot["error"], "AMMO_EMPTY")
	assert_eq(_stats.ap, 4)

	# Slot 4: Recarregar / Firmar Fôlego (1 AP) enche tambor (6/6) e ativa steady_aim (1.0x mesmo em Sanidade 40).
	var reload_res: Dictionary = _combat.play_card(4)
	assert_true(bool(reload_res["ok"]))
	assert_eq(_combat.get_ammo(), 6)
	assert_true(_combat.is_steady_aim_active())

	var steady_shot: Dictionary = _combat.execute_fps_shot(0, {"hit": true, "enemy_id": "dummy", "is_weak_point": false})
	assert_true(bool(steady_shot["ok"]))
	assert_eq(int(steady_shot["data"]["final_damage"]), 20, "Firmar Fôlego deve anular a penalidade de tremor (1.0x).")
	assert_false(_combat.is_steady_aim_active(), "Firmar Fôlego deve ser consumido no próximo disparo.")


func test_pharmakon_synthesis_recipes_work_order_independently() -> void:
	_inv.add_item("chitinous_ichor", 1)
	_inv.add_item("battery_acid", 1)
	var r1: Dictionary = _inv.combine_items("battery_acid", "chitinous_ichor")
	assert_true(bool(r1["ok"]))
	assert_eq(_inv.get_item_count("corrosive_chitin_serum"), 1)

	_inv.add_item("conductive_mycelium", 1)
	_inv.add_item("altered_hive_resin", 1)
	var r2: Dictionary = _inv.combine_items("altered_hive_resin", "conductive_mycelium")
	assert_true(bool(r2["ok"]))
	assert_eq(_inv.get_item_count("resonance_lure"), 1)

	_inv.add_item("nocturnal_flora", 1)
	_inv.add_item("coffee_herbs", 1)
	var r3: Dictionary = _inv.combine_items("coffee_herbs", "nocturnal_flora")
	assert_true(bool(r3["ok"]))
	assert_eq(_inv.get_item_count("lucid_awakening_tonic"), 1)


func test_collapse_plus_pharmakon_rebound_stacking_keeps_ap_safe_and_synced() -> void:
	var dummy: CombatEnemy = CombatEnemy.new({
		"enemy_id": "dummy",
		"display_name": "Hospedeiro",
		"max_hp": 200,
		"attack_damage": 2,
		"sanity_damage": 40,
	})
	_inv.add_item("lucid_awakening_tonic", 3)
	_stats.set_sanity(20) # Colapso (< 30%): -1 AP -> começa com 3 AP.
	_combat.start_combat(_stats, [dummy])
	assert_eq(_combat.get_effective_max_ap(), 3)
	assert_eq(_stats.ap, 3)

	# Usa Tônico (+35 Sanidade -> 55, rebote -1 AP). No turno inimigo toma -40 Sanidade -> 15 (Colapso -1 AP).
	# Empilhamento no Turno 2: 4 - 1 (Colapso) - 1 (Rebote) = 2 AP (sincronizado em stats.ap e effective_max_ap).
	assert_true(bool(_inv.use_item_in_combat("lucid_awakening_tonic", _combat)["ok"]))
	var t2: Dictionary = _combat.end_player_turn()
	assert_true(bool(t2["ok"]))
	assert_eq(_stats.sanity, 15)
	assert_eq(_stats.ap, 2, "Colapso (-1 AP) + Rebote (-1 AP) deve resultar em 2 AP.")
	assert_eq(_combat.get_effective_max_ap(), 2, "effective_max_ap deve refletir o rebote ativo no turno.")

	# Empilhamento extremo: 2 tônicos (rebote -2 AP) + max_ap=2 + Colapso (-1 AP) nunca pode gerar AP <= 0.
	_stats.max_ap = 2
	_stats.set_ap(2)
	assert_true(bool(_inv.use_item_in_combat("lucid_awakening_tonic", _combat)["ok"]))
	assert_true(bool(_inv.use_item_in_combat("lucid_awakening_tonic", _combat)["ok"]))
	_stats.set_sanity(10)
	var t3: Dictionary = _combat.end_player_turn()
	assert_true(bool(t3["ok"]))
	assert_eq(_stats.ap, 1, "Empilhamento extremo nunca pode deixar AP <= 0.")
	assert_eq(_combat.get_effective_max_ap(), 1)


func test_extraction_null_inventory_max_sanity_nan_distance_and_stop_combat_reset() -> void:
	# 1) Distâncias NaN e negativas devem falhar fail-closed com OUT_OF_RANGE sem gastar AP/Stamina.
	var sporling: CombatEnemy = CombatEnemy.create_sporling_worker("s1")
	sporling.stunned_turns = 2
	_combat.start_combat(_stats, [sporling])

	var nan_res: Dictionary = _combat.play_card(2, "s1", false, NAN)
	assert_false(bool(nan_res["ok"]))
	assert_eq(nan_res["error"], "OUT_OF_RANGE")
	assert_eq(_stats.ap, 4)
	assert_eq(_stats.stamina, 100)

	var neg_res: Dictionary = _combat.play_card(3, "s1", false, -1.0)
	assert_false(bool(neg_res["ok"]))
	assert_eq(neg_res["error"], "OUT_OF_RANGE")
	assert_eq(_stats.ap, 4)

	# 2) max_sanity != 100 (200) com sanity = 80 (40% Contaminado): extração deve propagar max_sanity ao teste surgical_hand!
	_stats.max_sanity = 200
	_stats.set_sanity(80)
	_skills.set_skill("surgical_hand", 3)
	# Com max_sanity = 200 (40% Contaminado, penalidade -1): fixed_roll 7 + 3 - 1 = 9 < 10 -> falha por tremor (-12 Sanidade).
	# Sem propagar max_sanity, 80/100 seria Lúcido (penalidade 0 -> 7 + 3 = 10 >= 10 -> passaria erroneamente!).
	var prop_res: Dictionary = _combat.play_card(3, "s1", false, 1.5, 7)
	assert_true(bool(prop_res["ok"]))
	assert_true(bool(prop_res["data"]["tremor_failure"]), "Extração deve propagar max_sanity para aplicar penalidade -1 em 40%.")
	assert_eq(_stats.sanity, 68)

	# 3) Falha por tremor segura mesmo se inventory_manager == null e skills == null.
	var bare_combat: CombatManager = CombatManager.new()
	var bare_stats: PlayerStats = PlayerStats.new()
	bare_stats.set_sanity(40)
	var stunned_target: CombatEnemy = CombatEnemy.create_sporling_worker("bare_1")
	stunned_target.stunned_turns = 2
	bare_combat.start_combat(bare_stats, [stunned_target])
	var bare_ext: Dictionary = bare_combat.play_card(3, "bare_1", false, 1.5)
	assert_true(bool(bare_ext["ok"]))
	assert_true(bool(bare_ext["data"]["tremor_failure"]))
	assert_eq(bare_stats.sanity, 28)

	# 4) play_card(0) consome steady_aim e stop_combat() restaura tambor .38 (6/6) e steady_aim = false.
	_stats.max_sanity = 100
	_stats.set_sanity(40)
	_stats.set_ap(4)
	assert_true(bool(_combat.play_card(4)["ok"]))
	assert_true(_combat.is_steady_aim_active())
	var direct_shot: Dictionary = _combat.play_card(0, "s1")
	assert_true(bool(direct_shot["ok"]))
	assert_true(bool(direct_shot["data"]["steady_aim_used"]), "play_card(0) deve aplicar e consumir steady_aim.")
	assert_false(_combat.is_steady_aim_active())
	assert_eq(_combat.get_ammo(), 5)

	_combat.stop_combat()
	assert_eq(_combat.get_ammo(), CombatManager.MAX_CYLINDER_AMMO, "stop_combat() deve restaurar o tambor .38 para 6/6.")
	assert_false(_combat.is_steady_aim_active())

