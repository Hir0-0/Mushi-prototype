extends GutTest

## Testes unitários dedicados do Combate em Tempo Real estilo Sulfur (Patch 2 — Issue #10):
## - Recarga manual [R] desacelerada em Colapso (< 30%), cancelamento ao trocar arma sem perder cartucho.
## - Esquiva com i-frames anulando golpe inimigo + Barra de Ferro cancelando WINDUP + regen de Stamina.
## - Contagem PTSD [C] 15->0 restaurando Sanidade + foco calmo sem apagar deduções, e cancelamento por dano.
## - Extração [Segurar E] cancelada ao soltar, sair de alcance ou sofrer dano.

var _stats: PlayerStats = null
var _skills: MentalSkills = null
var _inv: InventoryManager = null
var _journal: InvestigationJournal = null
var _combat: CombatManager = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_skills = MentalSkills.new()
	_inv = InventoryManager.new()
	LootTable.populate_default_catalog(_inv)
	_journal = InvestigationJournal.new()
	Act1DemoData.populate_journal_catalog(_journal)
	_combat = CombatManager.new()
	_combat.set_combat_context(_skills, _inv, _stats)


func test_manual_reload_under_collapse_slowdown_and_cancel_on_weapon_swap() -> void:
	var worker: CombatEnemy = CombatEnemy.create_sporling_worker("w1")
	worker.world_position = Vector3(0.0, 0.0, -10.0)
	_inv.add_item("ammo_38_cartridge", 4)
	_stats.set_sanity(20) # Colapso (< 30%): multiplicador 1.5x na recarga!
	_combat.start_combat(_stats, [worker], 2)

	var reload_res: Dictionary = _combat.start_reload()
	assert_true(bool(reload_res["ok"]))
	assert_almost_eq(
		float(reload_res["data"]["duration"]),
		CombatManager.BASE_RELOAD_DURATION_SEC * 1.5,
		0.01,
		"Em Colapso (< 30%), recarga manual [R] deve durar 1.5x."
	)

	# Avança 1.6s (insuficiente em Colapso) -> ainda recarregando; trocar para Barra [3] cancela sem perder reserva!
	_combat.step(1.6, Vector3.ZERO)
	assert_true(_combat.is_reloading())
	assert_true(bool(_combat.equip_slot(CombatTypes.WeaponSlot.CROWBAR)["ok"]))
	assert_false(_combat.is_reloading(), "Trocar arma deve cancelar a recarga em andamento.")
	assert_eq(_combat.get_ammo(), 2)
	assert_eq(_inv.get_item_count("ammo_38_cartridge"), 4, "Cancelar recarga não pode consumir cartuchos da reserva.")

	# Volta para .38, inicia recarga e completa 2.5s -> tambor cheio (6/6) e reserva zerada.
	_combat.equip_slot(CombatTypes.WeaponSlot.REVOLVER_38)
	assert_true(bool(_combat.start_reload()["ok"]))
	_combat.step(2.5, Vector3.ZERO)
	assert_false(_combat.is_reloading())
	assert_eq(_combat.get_ammo(), 6)
	assert_eq(_inv.get_item_count("ammo_38_cartridge"), 0)


func test_dodge_iframes_prevent_enemy_attack_and_melee_cancels_windup() -> void:
	var worker: CombatEnemy = CombatEnemy.create_sporling_worker("w_dodge")
	worker.world_position = Vector3(0.0, 0.0, -2.0)
	_combat.start_combat(_stats, [worker], 2)

	# 1) Avança até WINDUP iminente e executa esquiva lateral (i-frames 0.28s): golpe deve ser esquivado (0 dano)!
	_combat.step(0.1, Vector3.ZERO)
	assert_eq(worker.ai_state, CombatTypes.EnemyAIState.WINDUP)
	_combat.step(0.5, Vector3.ZERO) # faltam ~0.15s para o golpe
	var dodge_res: Dictionary = _combat.try_dodge(Vector2.LEFT)
	assert_true(bool(dodge_res["ok"]))
	assert_eq(_stats.stamina, 100 - CombatManager.DODGE_STAMINA_COST)
	assert_true(_combat.is_dodging())

	var hit_step: Dictionary = _combat.step(0.2, Vector3.ZERO)
	var attacks: Array = hit_step["data"]["enemy_attacks"] as Array
	assert_eq(attacks.size(), 1)
	assert_true(bool((attacks[0] as Dictionary)["dodged"]), "Esquiva com i-frames deve anular o ataque inimigo.")
	assert_eq(_stats.hp, 100)

	# 2) Avança cooldown de ataque até o próximo WINDUP e interrompe com Barra de Ferro!
	_combat.step(1.6, Vector3.ZERO)
	_combat.step(0.1, Vector3.ZERO)
	assert_eq(worker.ai_state, CombatTypes.EnemyAIState.WINDUP)
	var melee_res: Dictionary = _combat.perform_melee_swing("w_dodge", 2.0)
	assert_true(bool(melee_res["ok"]))
	assert_true(worker.is_stunned(), "Barra de Ferro deve interromper WINDUP e atordoar o alvo.")
	assert_eq(worker.ai_state, CombatTypes.EnemyAIState.STUNNED)


func test_ptsd_15_to_0_countdown_restores_sanity_preserves_deductions_and_cancels_on_hit() -> void:
	# Registra e desbloqueia dedução de 3 pistas para provar que PTSD 15->0 NÃO apaga deduções.
	_journal.add_clue_by_id("clue_emily_letter")
	_journal.add_clue_by_id("clue_precinct_truck_permits")
	_journal.add_clue_by_id("clue_missing_persons_files")
	assert_true(bool(_journal.combine_clue_list([
		"clue_emily_letter", "clue_precinct_truck_permits", "clue_missing_persons_files"
	])["ok"]))
	assert_true(_journal.has_deduction("deduction_mines_origin"))

	_stats.set_sanity(38) # Actéon (< 50%)
	var mid_ptsd: Dictionary = _combat.update_ptsd_countdown(1.5, true)
	assert_true(bool(mid_ptsd["ok"]))
	assert_true(bool(mid_ptsd["data"]["active"]))
	assert_lt(int(mid_ptsd["data"]["current_number"]), 15)
	assert_gt(int(mid_ptsd["data"]["current_number"]), 0)

	var done_ptsd: Dictionary = _combat.update_ptsd_countdown(1.6, true)
	assert_true(bool(done_ptsd["ok"]))
	assert_true(bool(done_ptsd["data"]["completed"]))
	assert_eq(int(done_ptsd["data"]["deductions_erased"]), 0)
	assert_eq(_stats.sanity, 38 + CombatManager.PTSD_SANITY_RESTORE)
	assert_true(_combat.is_calm_focus_active(), "PTSD 15->0 deve ativar foco calmo anulando tremor.")
	assert_true(_journal.has_deduction("deduction_mines_origin"), "PTSD 15->0 não pode apagar deduções do quadro.")

	# Cooldown do PTSD impede spam imediato; após cooldown, sofrer dano em combate interrompe a contagem.
	assert_eq(_combat.update_ptsd_countdown(0.2, true)["error"], "PTSD_ON_COOLDOWN")
	_combat.step(CombatManager.PTSD_COOLDOWN_SEC + 1.0, Vector3.ZERO)

	var attacker: CombatEnemy = CombatEnemy.create_sporling_worker("ptsd_interrupter")
	attacker.world_position = Vector3(0.0, 0.0, -2.0)
	_combat.start_combat(_stats, [attacker], 2)
	_combat.update_ptsd_countdown(0.5, true)
	assert_true(_combat.is_ptsd_active())
	for _i: int in range(15):
		_combat.step(0.1, Vector3.ZERO)
		if not _combat.is_ptsd_active():
			break
	assert_false(_combat.is_ptsd_active(), "Sofrer dano inimigo deve interromper a contagem PTSD em andamento.")


func test_extraction_hold_cancels_on_release_out_of_range_or_damage() -> void:
	var s1: CombatEnemy = CombatEnemy.create_sporling_worker("stunned_1")
	var s2: CombatEnemy = CombatEnemy.create_sporling_worker("attacker_2")
	s1.stun_timer = 5.0
	s1.world_position = Vector3(0.0, 0.0, -2.0)
	s2.world_position = Vector3(0.5, 0.0, -2.0)
	_combat.start_combat(_stats, [s1, s2], 2)

	# Inicia hold -> solta antes de terminar -> zera progresso sem gastar Stamina.
	_combat.update_extraction_hold(0.8, true, "stunned_1", 1.8)
	assert_true(_combat.is_extraction_active())
	_combat.update_extraction_hold(0.1, false, "stunned_1", 1.8)
	assert_false(_combat.is_extraction_active())
	assert_eq(_stats.stamina, 100)

	# Inicia hold -> afasta além de 3.5m -> falha OUT_OF_RANGE e cancela sem gastar Stamina.
	_combat.update_extraction_hold(0.8, true, "stunned_1", 1.8)
	var far_res: Dictionary = _combat.update_extraction_hold(0.2, true, "stunned_1", 4.5)
	assert_false(bool(far_res["ok"]))
	assert_eq(far_res["error"], "OUT_OF_RANGE")
	assert_false(_combat.is_extraction_active())
	assert_eq(_stats.stamina, 100)

	# Inicia hold -> inimigo 2 ataca e interrompe a extração em tempo real!
	_combat.update_extraction_hold(0.8, true, "stunned_1", 1.8)
	assert_true(_combat.is_extraction_active())
	for _i: int in range(15):
		_combat.step(0.1, Vector3.ZERO)
		if not _combat.is_extraction_active():
			break
	assert_false(_combat.is_extraction_active(), "Sofrer dano de outro inimigo deve interromper a extração.")
	assert_eq(_inv.get_item_count("altered_hive_resin"), 0)


func test_reload_progresses_outside_combat_blocks_in_ended_states_and_ptsd_blocks_when_defeated() -> void:
	# 1) Recarga manual [R] fora de combate (INACTIVE) deve avançar e completar em step() (nunca congelar em 0%).
	_inv.add_item("ammo_38_cartridge", 4)
	assert_eq(_combat.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_eq(_combat.get_ammo(), 2)
	assert_true(bool(_combat.equip_slot(CombatTypes.WeaponSlot.CROWBAR)["ok"]))
	assert_eq(_combat.start_reload()["error"], "REVOLVER_NOT_EQUIPPED")

	assert_true(bool(_combat.equip_slot(CombatTypes.WeaponSlot.REVOLVER_38)["ok"]))
	assert_true(bool(_combat.start_reload()["ok"]))
	assert_true(_combat.is_reloading())
	var step_out: Dictionary = _combat.step(CombatManager.BASE_RELOAD_DURATION_SEC + 0.2, Vector3.ZERO)
	assert_true(bool(step_out["data"]["reload_completed"]), "Recarga [R] fora de combate deve concluir em step().")
	assert_false(_combat.is_reloading())
	assert_eq(_combat.get_ammo(), 6)
	assert_eq(_inv.get_item_count("ammo_38_cartridge"), 0)

	# 2) Se a reserva zerar no meio da recarga, _finish_reload deve falhar fail-closed.
	_combat.set_ammo(1)
	_inv.add_item("ammo_38_cartridge", 2)
	assert_true(bool(_combat.start_reload()["ok"]))
	_inv.remove_item("ammo_38_cartridge", 2)
	var empty_finish: Dictionary = _combat.step(CombatManager.BASE_RELOAD_DURATION_SEC + 0.2, Vector3.ZERO)
	assert_false(bool(empty_finish["data"]["reload_completed"]))
	assert_eq(_combat.get_ammo(), 1)

	# 3) Em DEFEAT (hp == 0), start_reload e PTSD [C] devem ser bloqueados fail-closed; NaN delta é seguro.
	var enemy: CombatEnemy = CombatEnemy.create_sporling_worker("killer_1")
	enemy.world_position = Vector3(0.0, 0.0, -1.8)
	_inv.add_item("ammo_38_cartridge", 3)
	_combat.start_combat(_stats, [enemy], 2)
	_combat.step(NAN, Vector3.ZERO)
	assert_true(is_finite(enemy.world_position.x) and is_finite(enemy.world_position.z))

	_stats.set_hp(1)
	_stats.set_sanity(40)
	for _i: int in range(25):
		_combat.step(0.1, Vector3.ZERO)
		if _combat.get_state() == CombatTypes.CombatState.DEFEAT:
			break
	assert_eq(_combat.get_state(), CombatTypes.CombatState.DEFEAT)
	assert_eq(_combat.start_reload()["error"], "COMBAT_ENDED")
	var san_at_defeat: int = _stats.sanity
	var ptsd_defeat: Dictionary = _combat.update_ptsd_countdown(3.5, true)
	assert_false(bool(ptsd_defeat["ok"]))
	assert_eq(str(ptsd_defeat["error"]), "PTSD_BLOCKED_IN_CURRENT_STATE")
	assert_eq(_stats.sanity, san_at_defeat, "Jogador derrotado não pode restaurar Sanidade via PTSD.")

	# 4) reset_for_save_load limpa cooldown PTSD e foco calmo de outra linha do tempo.
	_combat.stop_combat()
	_stats.set_hp(100)
	_stats.set_sanity(40)
	assert_true(bool(_combat.update_ptsd_countdown(CombatManager.PTSD_HOLD_DURATION_SEC + 0.1, true)["ok"]))
	assert_true(_combat.is_calm_focus_active())
	assert_eq(_combat.update_ptsd_countdown(0.1, true)["error"], "PTSD_ON_COOLDOWN")
	_combat.reset_for_save_load()
	assert_false(_combat.is_calm_focus_active())
	assert_true(bool(_combat.update_ptsd_countdown(0.2, true)["ok"]))
