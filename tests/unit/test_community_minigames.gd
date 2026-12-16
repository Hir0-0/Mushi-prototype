extends GutTest

## Testes unitários dos 2 Minigames Comunitários (Canon v4 Patch 3 — Issue #13):
## - CharcoalFilterMinigame (ordem das 3 camadas, 2 grampos, poeira via step(delta), is_finite, replay).
## - GallonTriageMinigame (5 galões determinísticos, lanterna, >= 4/5 acertos, replay).
## - Overlays UI 100% Control.FOCUS_NONE e 0 nós órfãos.


func after_each() -> void:
	await get_tree().process_frame


func test_charcoal_filter_minigame_strict_order_clamps_dust_fail_and_replay() -> void:
	var mg: CharcoalFilterMinigame = CharcoalFilterMinigame.new()
	mg.start()
	assert_true(mg.is_active())

	# Fail-closed para deltas inválidos.
	assert_false(bool(mg.step(NAN)["ok"]))
	assert_false(bool(mg.step(INF)["ok"]))
	assert_false(bool(mg.step(-0.5)["ok"]))

	# Ordem incorreta aumenta poeira sem avançar camadas; grampo antes das 3 camadas falha.
	var wrong: Dictionary = mg.place_layer("thick_cloth")
	assert_false(bool(wrong["ok"]))
	assert_eq(str(wrong["error"]), "WRONG_LAYER_ORDER")
	assert_gt(mg.get_dust_level(), 0.0)
	assert_false(bool(mg.tighten_clamp()["ok"]))

	# Poeira até 100% falha e permite replay via reset().
	mg.step(30.0)
	assert_true(mg.is_failed())
	mg.reset()
	assert_true(mg.is_active())
	assert_almost_eq(mg.get_dust_level(), 0.0, 0.001)

	# Sequência correta + 2 grampos vence.
	assert_true(bool(mg.place_layer("wire_mesh")["ok"]))
	assert_true(bool(mg.place_layer("mine_charcoal")["ok"]))
	assert_true(bool(mg.place_layer("thick_cloth")["ok"]))
	assert_true(bool(mg.tighten_clamp()["ok"]))
	assert_true(mg.is_active())
	assert_true(bool(mg.tighten_clamp()["ok"]))
	assert_true(mg.is_succeeded())


func test_gallon_triage_minigame_lantern_threshold_fail_and_replay() -> void:
	var mg: GallonTriageMinigame = GallonTriageMinigame.new()
	mg.start()
	assert_eq(mg.get_total_count(), 5)

	# Errando todos os 5 -> falha e permite replay.
	for i: int in range(5):
		var cur_clean: bool = bool(GallonTriageMinigame.GALLONS[i]["is_clean"])
		mg.decide_current(not cur_clean)
	assert_true(mg.is_failed())
	assert_eq(mg.get_correct_count(), 0)

	# Replay acertando 4 de 5 (com uso da lanterna) -> vence.
	mg.reset()
	assert_true(mg.is_active())
	for i: int in range(5):
		assert_true(bool(mg.inspect_current_with_lantern()["ok"]))
		assert_true(mg.is_current_inspected())
		var expected_clean: bool = bool(GallonTriageMinigame.GALLONS[i]["is_clean"])
		var decision: bool = expected_clean if i < 4 else (not expected_clean)
		mg.decide_current(decision)
	assert_true(mg.is_succeeded())
	assert_eq(mg.get_correct_count(), 4)


func test_minigame_overlays_are_100_percent_focus_none() -> void:
	var ov1: CharcoalFilterMinigameOverlay = CharcoalFilterMinigameOverlay.new()
	add_child_autofree(ov1)
	var mg1: CharcoalFilterMinigame = CharcoalFilterMinigame.new()
	ov1.open_minigame(mg1)
	assert_true(ov1.is_open())
	for btn: Button in ov1.get_interactive_buttons():
		assert_not_null(btn)
		assert_eq(btn.focus_mode, Control.FOCUS_NONE)
	ov1.close_minigame()
	assert_false(ov1.is_open())

	var ov2: GallonTriageMinigameOverlay = GallonTriageMinigameOverlay.new()
	add_child_autofree(ov2)
	var mg2: GallonTriageMinigame = GallonTriageMinigame.new()
	ov2.open_minigame(mg2)
	assert_true(ov2.is_open())
	for btn: Button in ov2.get_interactive_buttons():
		assert_not_null(btn)
		assert_eq(btn.focus_mode, Control.FOCUS_NONE)
	ov2.close_minigame()
	assert_false(ov2.is_open())
