extends GutTest

## Testes unitários dos Estados do Mundo (Ciclo 5 — Issue #7):
## - Relógio determinístico de 4 blocos (sem timer), 0 blocos intra-distrito, +1 bloco ações maiores.
## - Descanso voluntário no Bar e Motel (Dia -> DUSK / Noite -> MORNING + recuperação + pressão).
## - Máquina NORMAL -> WARNING (Rádio AM + trava 1 ciclo noturno) -> CORRUPTED nos 6 distritos.
## - Matriz Visual 2×2 (paletas hex e distance fog 18m / 10m / 10m / 6m) e seeds procedurais estáveis.


func test_clock_4_blocks_zero_block_minor_actions_and_plus_one_major_actions() -> void:
	# Nova campanha começa em DUSK (Noite 1) conforme CYCLE5_PACING_AND_L10N.md §1.3.
	var world: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.DUSK, 1)
	var clock: WorldClock = world.get_clock()

	assert_eq(clock.get_day_number(), 1)
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(clock.get_period(), WorldTypes.DayPeriod.NIGHT)

	# 0 blocos: intra-distrito, ler pista, dedução, diálogo NÃO avançam o relógio.
	var minor: Dictionary = world.record_minor_action("read_clue_and_dialogue")
	assert_true(bool(minor["ok"]))
	assert_eq(int(minor["data"]["blocks_advanced"]), 0)
	var same_dist: Dictionary = world.travel_to_district("district_1")
	assert_true(bool(same_dist["ok"]))
	assert_eq(int(same_dist["data"]["blocks_advanced"]), 0)
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.DUSK)

	# +1 bloco: viagem inter-distrito (DUSK -> LATE_NIGHT)
	var tr1: Dictionary = world.travel_to_district("district_2")
	assert_true(bool(tr1["ok"]))
	assert_eq(world.get_active_district_id(), "district_2")
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.LATE_NIGHT)
	assert_eq(clock.get_day_number(), 1)

	# +1 bloco: resolução de combate (LATE_NIGHT Dia 1 -> MORNING Dia 2, fecha 1 ciclo noturno)
	var cb: Dictionary = world.on_combat_completed()
	assert_true(bool(cb["ok"]))
	assert_eq(clock.get_day_number(), 2)
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.MORNING)
	assert_eq(clock.get_period(), WorldTypes.DayPeriod.DAY)
	assert_eq(clock.get_night_cycles_elapsed(), 1)

	# +1 bloco: sessão de bancada Phármakon (MORNING -> AFTERNOON)
	var synth: Dictionary = world.on_synthesis_session_completed()
	assert_true(bool(synth["ok"]))
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.AFTERNOON)

	# +1 bloco: ala procedural (AFTERNOON -> DUSK)
	var wing: Dictionary = world.on_procedural_wing_explored("district_3")
	assert_true(bool(wing["ok"]))
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.DUSK)


func test_voluntary_rest_bar_and_motel_jumps_period_and_recovers_stats() -> void:
	var stats: PlayerStats = PlayerStats.new()
	stats.set_hp(50)
	stats.set_stamina(20)
	stats.set_sanity(60)

	# Descanso no Motel durante NOITE (DUSK Noite 1 -> MORNING Dia 2).
	var world: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.DUSK, 1)
	var rest_night: Dictionary = world.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, stats)
	assert_true(bool(rest_night["ok"]))
	assert_eq(world.get_clock().get_day_number(), 2)
	assert_eq(world.get_clock().get_block(), WorldTypes.TimeBlock.MORNING)
	assert_eq(stats.stamina, stats.max_stamina, "Descanso deve restaurar 100% Stamina.")
	assert_eq(stats.hp, 80, "Descanso deve recuperar HP parcial (+30).")
	assert_eq(stats.sanity, 75, "Descanso deve estabilizar erosão leve de Sanidade (+15).")

	# Descanso nos Fundos do Bar durante DIA (MORNING Dia 2 -> DUSK Noite 2).
	stats.set_stamina(30)
	var rest_day: Dictionary = world.rest_at_hub(WorldTypes.REST_LOCATION_BAR, stats)
	assert_true(bool(rest_day["ok"]))
	assert_eq(world.get_clock().get_day_number(), 2)
	assert_eq(world.get_clock().get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(stats.stamina, stats.max_stamina)

	# Local inválido falha fail-closed.
	var bad_rest: Dictionary = world.rest_at_hub("unknown_bench", stats)
	assert_false(bool(bad_rest["ok"]))
	assert_string_starts_with(str(bad_rest["error"]), "INVALID_REST_LOCATION:")


func test_district_3_stage_machine_anti_frustration_lock_and_am_radio_bulletin() -> void:
	var world: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.DUSK, 1)
	var stats: PlayerStats = PlayerStats.new()

	# Distrito 6 nasce permanentemente CORRUPTED; Distrito 1 permanece NORMAL no Ato 1.
	assert_eq(world.get_district_state("district_6"), WorldTypes.DistrictState.CORRUPTED)
	assert_eq(world.get_district_state("district_1"), WorldTypes.DistrictState.NORMAL)
	var hub_blocked: Dictionary = world.trigger_district_warning("district_1")
	assert_false(bool(hub_blocked["ok"]))
	assert_eq(hub_blocked["error"], "HUB_LOCKED_NORMAL_IN_ACT_1")

	# Trava anti-frustração: não pode pular NORMAL -> CORRUPTED diretamente.
	var skip_fail: Dictionary = world.promote_district_to_corrupted("district_3")
	assert_false(bool(skip_fail["ok"]))
	assert_eq(skip_fail["error"], "MUST_PASS_THROUGH_WARNING_FIRST")

	# Entra em WARNING (dispara boletim Rádio AM de Nora Bell).
	watch_signals(world)
	var warn_res: Dictionary = world.trigger_district_warning("district_3")
	assert_true(bool(warn_res["ok"]))
	assert_eq(world.get_district_state("district_3"), WorldTypes.DistrictState.WARNING)
	assert_eq(world.get_latest_am_bulletin_key(), "dlg_radio_warning_district_3")
	assert_signal_emitted_with_parameters(world, "am_bulletin_broadcast", ["district_3", "dlg_radio_warning_district_3"])

	# No mesmo ciclo noturno, ainda NÃO pode virar CORRUPTED (exige 1 ciclo noturno completo).
	var early_corrupt: Dictionary = world.promote_district_to_corrupted("district_3")
	assert_false(bool(early_corrupt["ok"]))
	assert_eq(early_corrupt["error"], "WARNING_GRACE_NIGHT_REQUIRED")
	assert_eq(world.get_procedural_seed_for_district("district_3"), 0, "Distrito em WARNING ainda não ativa seed corrompida.")

	# Ao completar o ciclo noturno (DUSK -> descanso -> MORNING Dia 2), promove automaticamente para CORRUPTED!
	var rest_res: Dictionary = world.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, stats)
	assert_true(bool(rest_res["ok"]))
	assert_eq(world.get_district_state("district_3"), WorldTypes.DistrictState.CORRUPTED)

	# Seed procedural estável durante o mesmo ciclo, mas gira em nova onda noturna!
	var seed_wave_1: int = world.get_procedural_seed_for_district("district_3")
	assert_gt(seed_wave_1, 0)
	world.on_synthesis_session_completed() # MORNING -> AFTERNOON (mesma onda)
	assert_eq(world.get_procedural_seed_for_district("district_3"), seed_wave_1, "Seed não pode girar sem nova onda noturna.")

	# Avança mais 1 ciclo noturno completo (AFTERNOON -> DUSK -> MORNING Dia 3).
	world.rest_at_hub(WorldTypes.REST_LOCATION_BAR, stats) # -> DUSK
	world.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, stats) # -> MORNING Dia 3 (nova onda noturna)
	var seed_wave_2: int = world.get_procedural_seed_for_district("district_3")
	assert_ne(seed_wave_2, seed_wave_1, "Seed do distrito corrompido deve girar em nova onda noturna.")


func test_visual_matrix_2x2_matches_art_direction_palettes_and_fog_distances() -> void:
	var day_norm: Dictionary = WorldTypes.get_visual_profile(WorldTypes.DayPeriod.DAY, WorldTypes.DistrictState.NORMAL)
	assert_eq(day_norm["quadrant_id"], "day_normal")
	assert_almost_eq(float(day_norm["fog_depth_end"]), 18.0, 0.01)
	assert_eq(day_norm["fog_color"], Color("#BCC4C7"))
	assert_false(bool(day_norm["am_alert_active"]))

	# WARNING preserva leitura visual Normal + sinalizador am_alert_active = true.
	var night_warn: Dictionary = WorldTypes.get_visual_profile(WorldTypes.DayPeriod.NIGHT, WorldTypes.DistrictState.WARNING)
	assert_eq(night_warn["quadrant_id"], "night_normal")
	assert_almost_eq(float(night_warn["fog_depth_end"]), 10.0, 0.01)
	assert_eq(night_warn["fog_color"], Color("#424E59"))
	assert_true(bool(night_warn["am_alert_active"]))

	var day_corr: Dictionary = WorldTypes.get_visual_profile(WorldTypes.DayPeriod.DAY, WorldTypes.DistrictState.CORRUPTED)
	assert_eq(day_corr["quadrant_id"], "day_corrupted")
	assert_almost_eq(float(day_corr["fog_depth_end"]), 10.0, 0.01)
	assert_eq(day_corr["fog_color"], Color("#6B8068"))

	var night_corr: Dictionary = WorldTypes.get_visual_profile(WorldTypes.DayPeriod.NIGHT, WorldTypes.DistrictState.CORRUPTED)
	assert_eq(night_corr["quadrant_id"], "night_corrupted")
	assert_almost_eq(float(night_corr["fog_depth_end"]), 6.0, 0.01)
	assert_eq(night_corr["fog_color"], Color("#2B4F38"))


func test_clock_advance_blocks_non_positive_and_bar_closed_when_hub_corrupted() -> void:
	# 1) WorldClock.advance_blocks(0) e negativo devem falhar fail-closed sem mutar nem emitir sinais.
	var clock: WorldClock = WorldClock.new(1, WorldTypes.TimeBlock.DUSK, 0)
	watch_signals(clock)
	var zero_res: Dictionary = clock.advance_blocks(0, "invalid_zero")
	assert_false(bool(zero_res["ok"]), "advance_blocks(0) deve falhar fail-closed.")
	assert_eq(zero_res["error"], "INVALID_BLOCK_DELTA")

	var neg_res: Dictionary = clock.advance_blocks(-2, "invalid_neg")
	assert_false(bool(neg_res["ok"]), "advance_blocks(< 0) deve falhar fail-closed.")
	assert_eq(neg_res["error"], "INVALID_BLOCK_DELTA")
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.DUSK)
	assert_signal_not_emitted(clock, "time_changed")

	# 2) No Ato 2, se district_1 passa por WARNING + 1 ciclo noturno -> CORRUPTED:
	# Bar fecha (BAR_CLOSED_HUB_CORRUPTED) e Motel permanece disponível.
	var world: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.DUSK, 2)
	var stats: PlayerStats = PlayerStats.new()
	stats.set_hp(50)
	stats.set_stamina(20)
	assert_true(bool(world.trigger_district_warning("district_1")["ok"]))
	assert_eq(world.get_district_state("district_1"), WorldTypes.DistrictState.WARNING)
	# Ainda no mesmo ciclo noturno -> promoção prematura bloqueada.
	assert_eq(world.promote_district_to_corrupted("district_1")["error"], "WARNING_GRACE_NIGHT_REQUIRED")
	# Completa 1 ciclo noturno descansando no Motel -> district_1 vira CORRUPTED.
	assert_true(bool(world.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, stats)["ok"]))
	assert_eq(world.get_district_state("district_1"), WorldTypes.DistrictState.CORRUPTED)

	# Agora o Bar deve recusar descanso sem avançar o relógio nem curar.
	stats.set_hp(40)
	stats.set_stamina(10)
	var block_before: int = world.get_clock().get_block()
	var bar_fail: Dictionary = world.rest_at_hub(WorldTypes.REST_LOCATION_BAR, stats)
	assert_false(bool(bar_fail["ok"]), "Bar deve fechar quando district_1 estiver CORRUPTED.")
	assert_eq(bar_fail["error"], "BAR_CLOSED_HUB_CORRUPTED")
	assert_eq(world.get_clock().get_block(), block_before)
	assert_eq(stats.hp, 40)

	# Motel continua disponível permanentemente (LEVEL_DESIGN.md §2.1).
	var motel_ok: Dictionary = world.rest_at_hub(WorldTypes.REST_LOCATION_MOTEL, stats)
	assert_true(bool(motel_ok["ok"]), "Pinecrest Motel deve continuar disponível mesmo com Hub CORRUPTED.")
	assert_eq(stats.stamina, stats.max_stamina)
	assert_eq(stats.hp, 70)

