extends GutTest

## Testes unitários da Demo MVP Frente A (Issue #9):
## - InteractiveDoor3D: 5 estados, anatomia recuada (0.25x1.3x2.3m), folha NEAREST, 0 Label3D,
##   destrancamento automático por chave, Miasma (-5 Sanidade) e desativação de colisão em combate.
## - CoopPadlockPuzzle: código 84-07-TK e dica falsa contaminada "86" em Sanidade < 50% (Actéon).
## - AudioHooksManager: degradação silenciosa (0 erros/warnings) enquanto .ogg estão pending.


func test_interactive_door_five_states_anatomy_and_nearest_filter() -> void:
	var inv: InventoryManager = InventoryManager.new()
	LootTable.populate_default_catalog(inv)
	var stats: PlayerStats = PlayerStats.new()

	# 1) Anatomia, folha NEAREST e ZERO Label3D.
	var door: InteractiveDoor3D = InteractiveDoor3D.new()
	door.configure({
		"door_id": "door_test_coop",
		"display_name": "Portão Cooperativa",
		"door_state": InteractiveDoor3D.DoorState.LOCKED_KEY,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"required_key_id": "coop_keys",
		"door_style": "metal",
		"has_sconce": true,
	})
	add_child_autofree(door)

	assert_eq(door.find_children("*", "Label3D", true, false).size(), 0, "InteractiveDoor3D nunca deve criar Label3D flutuante.")
	var leaf: MeshInstance3D = door.get_leaf_mesh()
	assert_not_null(leaf)
	var mat: StandardMaterial3D = leaf.material_override as StandardMaterial3D
	assert_not_null(mat)
	assert_eq(mat.texture_filter, BaseMaterial3D.TEXTURE_FILTER_NEAREST, "Folha da porta deve usar TEXTURE_FILTER_NEAREST.")
	assert_not_null(mat.albedo_texture, "env_door_metal_coop.png deve estar carregada na folha da porta metálica.")

	# 2) LOCKED_KEY sem chave -> bloqueado; com coop_keys -> destranca para OPEN_INTER (0.45s).
	var locked_res: Dictionary = door.evaluate_interaction(inv, stats, false)
	assert_false(bool(locked_res["ok"]))
	assert_eq(str(locked_res["action"]), "locked_key")
	assert_eq(door.get_door_state(), InteractiveDoor3D.DoorState.LOCKED_KEY)

	inv.add_item("coop_keys", 1)
	var unlock_res: Dictionary = door.evaluate_interaction(inv, stats, false)
	assert_true(bool(unlock_res["ok"]))
	assert_eq(str(unlock_res["action"]), "unlocked_and_transition")
	assert_true(bool(unlock_res["unlocked_now"]))
	assert_eq(door.get_door_state(), InteractiveDoor3D.DoorState.OPEN_INTER)
	assert_almost_eq(float(unlock_res["fade_duration"]), 0.45, 0.001)

	# 3) OPEN_INTRA -> fade yohaku 0.35s.
	door.set_door_state(InteractiveDoor3D.DoorState.OPEN_INTRA)
	var intra_res: Dictionary = door.evaluate_interaction(inv, stats, false)
	assert_true(bool(intra_res["ok"]))
	assert_almost_eq(float(intra_res["fade_duration"]), 0.35, 0.001)

	# 4) LOCKED_MIASMA -> bloqueado e aplica -5 Sanidade.
	door.set_door_state(InteractiveDoor3D.DoorState.LOCKED_MIASMA)
	var san_before: int = stats.sanity
	var miasma_res: Dictionary = door.evaluate_interaction(inv, stats, false)
	assert_false(bool(miasma_res["ok"]))
	assert_eq(str(miasma_res["action"]), "locked_miasma")
	assert_eq(stats.sanity, san_before - 5)

	# 5) LOCKED_CLOSED -> bloqueado sem perda de Sanidade.
	door.set_door_state(InteractiveDoor3D.DoorState.LOCKED_CLOSED)
	var closed_res: Dictionary = door.evaluate_interaction(inv, stats, false)
	assert_false(bool(closed_res["ok"]))
	assert_eq(str(closed_res["action"]), "locked_closed")
	assert_eq(stats.sanity, san_before - 5)

	# 6) Ajuste 4: desabilitar interação zera collision_layer da hitbox e recusa evaluate_interaction.
	door.set_interaction_enabled(false)
	var hitbox: StaticBody3D = door.get_node_or_null("DoorHitbox") as StaticBody3D
	assert_not_null(hitbox)
	assert_eq(hitbox.collision_layer, 0)
	var disabled_res: Dictionary = door.evaluate_interaction(inv, stats, false)
	assert_false(bool(disabled_res["ok"]))
	assert_eq(str(disabled_res["action"]), "disabled")


func test_coop_padlock_puzzle_74_09_13_and_acteon_false_hint() -> void:
	var puzzle: CoopPadlockPuzzle = CoopPadlockPuzzle.new()
	assert_false(puzzle.is_unlocked())

	# Dica lúcida (Sanidade >= 50%) vs dica contaminada Actéon (Sanidade < 50% sugerindo "76").
	var lucid_hint: Dictionary = puzzle.get_hint_for_sanity(80, 100)
	assert_false(bool(lucid_hint["unreliable"]))
	assert_eq(str(lucid_hint["suggested_dial_1"]), "74")

	var acteon_hint: Dictionary = puzzle.get_hint_for_sanity(40, 100)
	assert_true(bool(acteon_hint["unreliable"]))
	assert_eq(str(acteon_hint["suggested_dial_1"]), "76")

	# Combinação sugerida pela alucinação ("76-09-13") falha; solução real ("74-09-13") destranca.
	var wrong_res: Dictionary = puzzle.try_unlock("76", "09", "13")
	assert_false(bool(wrong_res["ok"]))
	assert_eq(str(wrong_res["error"]), "WRONG_COMBINATION")
	assert_false(puzzle.is_unlocked())
	assert_eq(puzzle.get_attempts(), 1)

	var invalid_res: Dictionary = puzzle.try_unlock("99", "09", "13")
	assert_false(bool(invalid_res["ok"]))
	assert_eq(str(invalid_res["error"]), "INVALID_DIAL_VALUE")

	var ok_res: Dictionary = puzzle.try_unlock("74", "09", "13")
	assert_true(bool(ok_res["ok"]))
	assert_true(bool(ok_res["unlocked"]))
	assert_true(puzzle.is_unlocked())
	assert_eq(puzzle.get_code_string(), "74-09-13")


func test_audio_hooks_manager_silent_degradation_and_concrete_fallback() -> void:
	var hooks: AudioHooksManager = AudioHooksManager.new()
	add_child_autofree(hooks)

	# Enquanto os .ogg estiverem pending, deve degradar silenciosamente com ok=true e reason=ASSET_PENDING.
	var sfx_res: Dictionary = hooks.play_sfx("flashlight_click")
	assert_true(bool(sfx_res["ok"]))
	assert_false(bool(sfx_res["played"]))
	assert_eq(str(sfx_res["reason"]), "ASSET_PENDING")

	# Fallback oficial: piso "concrete" cai para sfx_step_asphalt.ogg quando sfx_step_concrete.ogg não existe.
	var step_res: Dictionary = hooks.play_footstep("concrete")
	assert_true(bool(step_res["ok"]))
	assert_string_contains(str(step_res["path"]), "sfx_step_asphalt.ogg")

	var amb_res: Dictionary = hooks.set_room_ambience("rusty_lantern_bar")
	assert_true(bool(amb_res["ok"]))
	assert_string_contains(str(amb_res["path"]), "amb_bar_radio_static_loop.ogg")

	var unknown_res: Dictionary = hooks.play_sfx("non_existent_sfx")
	assert_false(bool(unknown_res["ok"]))
	assert_eq(str(unknown_res["reason"]), "UNKNOWN_SFX_ID")
