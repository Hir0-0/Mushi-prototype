extends GutTest

## Testes unitários do Tempo Híbrido (WorldClock.step_realtime), Confiança Comunitária
## (WorldStateManager) e persistência fail-closed v4 (Canon v4 Patch 3 — Issue #13).


func test_world_clock_step_realtime_determinism_pause_and_rollover() -> void:
	# Começa em Dia 1 · 17:45 (1065 min, AFTERNOON) com 0.25 min/s real (4s = 1 min in-game).
	var clock: WorldClock = WorldClock.new(1, WorldTypes.TimeBlock.AFTERNOON, 0, 1065)
	assert_eq(clock.get_formatted_time(), "17:45")
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.AFTERNOON)

	# Delta inválido (NaN, INF, negativo) falha fail-closed sem mutar.
	assert_false(bool(clock.step_realtime(NAN, false)["ok"]))
	assert_false(bool(clock.step_realtime(INF, false)["ok"]))
	assert_false(bool(clock.step_realtime(-2.0, false)["ok"]))
	assert_eq(clock.get_minutes_in_day(), 1065)

	# Pausado congela o relógio sem avançar minutos.
	var paused_res: Dictionary = clock.step_realtime(120.0, true)
	assert_true(bool(paused_res["ok"]))
	assert_eq(int(paused_res["data"]["minutes_advanced"]), 0)
	assert_eq(clock.get_formatted_time(), "17:45")

	# 60s reais * 0.25 min/s = 15 min in-game -> 17:45 vira 18:00 (DUSK, mudança de período!).
	var dusk_res: Dictionary = clock.step_realtime(60.0, false)
	assert_true(bool(dusk_res["ok"]))
	assert_eq(int(dusk_res["data"]["minutes_advanced"]), 15)
	assert_true(bool(dusk_res["data"]["period_changed"]))
	assert_eq(clock.get_formatted_time(), "18:00")
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(clock.get_day_number(), 1)

	# +12 horas (720 min = 2880s reais) vira 06:00 (MORNING, Dia 2, 1 ciclo noturno completo).
	var next_day_res: Dictionary = clock.step_realtime(2880.0, false)
	assert_true(bool(next_day_res["ok"]))
	assert_true(bool(next_day_res["data"]["day_rolled_over"]))
	assert_eq(int(next_day_res["data"]["night_cycles_completed"]), 1)
	assert_eq(clock.get_formatted_time(), "06:00")
	assert_eq(clock.get_block(), WorldTypes.TimeBlock.MORNING)
	assert_eq(clock.get_day_number(), 2)
	assert_eq(clock.get_night_cycles_elapsed(), 1)


func test_world_state_manager_hybrid_step_minigame_jump_and_community_trust() -> void:
	var wsm: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.AFTERNOON, 1, 1065)
	assert_eq(wsm.get_clock().get_formatted_time(), "17:45")
	assert_eq(wsm.get_community_trust("bar_motel"), 50)
	assert_eq(wsm.get_community_trust("clara"), 50)

	# Delta não-finito falha fail-closed no WorldStateManager também.
	assert_false(bool(wsm.step_realtime(NAN, false)["ok"]))
	assert_false(bool(wsm.step_realtime(-1.0, false)["ok"]))

	# Minigame concluído avança +1 bloco (AFTERNOON 17:45 -> DUSK 18:00).
	var mg_res: Dictionary = wsm.on_minigame_completed("charcoal_filter")
	assert_true(bool(mg_res["ok"]))
	assert_eq(wsm.get_clock().get_block(), WorldTypes.TimeBlock.DUSK)
	assert_eq(wsm.get_clock().get_formatted_time(), "18:00")

	# Confiança Comunitária respeita clamp [0, 100] e rejeita facção desconhecida.
	assert_true(bool(wsm.adjust_community_trust("bar_motel", 20)["ok"]))
	assert_eq(wsm.get_community_trust("bar_motel"), 70)
	assert_true(bool(wsm.adjust_community_trust("bar_motel", 999)["ok"]))
	assert_eq(wsm.get_community_trust("bar_motel"), 100)
	assert_true(bool(wsm.adjust_community_trust("precinct", -999)["ok"]))
	assert_eq(wsm.get_community_trust("precinct"), 0)
	assert_false(bool(wsm.adjust_community_trust("unknown_faction", 10)["ok"]))


func test_save_v4_roundtrip_and_fail_closed_validation_for_minutes_and_trust() -> void:
	var wsm: WorldStateManager = WorldStateManager.new(1, WorldTypes.TimeBlock.AFTERNOON, 1, 1065)
	wsm.adjust_community_trust("clara", 20)
	wsm.adjust_community_trust("precinct", -5)
	var exported: Dictionary = wsm.export_state()
	assert_eq(int(exported["minutes_in_day"]), 1065)
	assert_eq(int((exported["community_trust"] as Dictionary)["clara"]), 70)
	assert_eq(int((exported["community_trust"] as Dictionary)["precinct"]), 45)

	# Round-trip limpo restaura minutos e confiança.
	var wsm2: WorldStateManager = WorldStateManager.new()
	assert_true(bool(wsm2.import_state(exported)["ok"]))
	assert_eq(wsm2.get_clock().get_formatted_time(), "17:45")
	assert_eq(wsm2.get_community_trust("clara"), 70)
	assert_eq(wsm2.get_community_trust("precinct"), 45)

	# Retrocompatibilidade: payload v4 antigo sem minutes_in_day e sem community_trust importa sem erro.
	var legacy_v4: Dictionary = exported.duplicate(true)
	legacy_v4.erase("minutes_in_day")
	legacy_v4.erase("community_trust")
	var wsm_legacy: WorldStateManager = WorldStateManager.new()
	assert_true(bool(wsm_legacy.import_state(legacy_v4)["ok"]))
	assert_eq(wsm_legacy.get_clock().get_formatted_time(), "12:00")
	assert_eq(wsm_legacy.get_community_trust("clara"), WorldStateManager.DEFAULT_COMMUNITY_TRUST)

	# Fail-closed: minutes_in_day fora de [0..1439] ou fração -> rejeitado.
	var bad_min: Dictionary = exported.duplicate(true)
	bad_min["minutes_in_day"] = 1440
	assert_false(bool(SaveSchemaMigrator.validate_world_state_dict(bad_min)["ok"]))

	# Fail-closed: community_trust com chave desconhecida ou valor > 100 -> rejeitado.
	var bad_trust_key: Dictionary = exported.duplicate(true)
	(bad_trust_key["community_trust"] as Dictionary)["hacker"] = 99
	assert_false(bool(SaveSchemaMigrator.validate_world_state_dict(bad_trust_key)["ok"]))

	var bad_trust_val: Dictionary = exported.duplicate(true)
	(bad_trust_val["community_trust"] as Dictionary)["clara"] = 150
	assert_false(bool(SaveSchemaMigrator.validate_world_state_dict(bad_trust_val)["ok"]))
