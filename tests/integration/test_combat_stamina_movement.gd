extends GutTest

## Testes de integração do movimento em 1ª pessoa com consumo de Stamina em combate (Issue #6 — Ressalva 1):
## - Em PLAYER_TURN, caminhar em 60 FPS acumula custo fracionário (_stamina_cost_accum) e desconta Stamina inteira.
## - Quando Stamina chega a 0, o jogador para de se deslocar horizontalmente.
## - Sair do modo ou trocar de turno zera o acumulador fracionário.
## - Fora de combate, caminhar não consome Stamina; em VICTORY/DEFEAT/modais, WASD permanece travado.

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	add_child_autofree(_main)


func after_each() -> void:
	await get_tree().process_frame


func test_combat_player_turn_movement_accumulates_fractional_stamina_and_stops_at_zero() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame

	# 1) Fora de combate: mover para frente NÃO consome Stamina.
	var stm_before_explore: int = _main.player_stats.stamina
	_main.unified_input.inject_move_vector(Vector2(0.0, -1.0))
	for _i: int in range(15):
		await get_tree().physics_frame
	_main.unified_input.clear_injected_input()
	assert_eq(_main.player_stats.stamina, stm_before_explore, "Exploração fora de combate não pode consumir Stamina.")

	# 2) Inicia combate (PLAYER_TURN): modo Stamina ativo, movement_locked false.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_true(_main.player.is_stamina_movement_mode())
	assert_false(_main.player.is_movement_locked())

	var start_pos: Vector3 = _main.player.global_position
	var start_stm: int = _main.player_stats.stamina

	# Caminha ~18 frames a 60 FPS (~1.5m -> ~12 de Stamina usando o acumulador fracionário).
	_main.unified_input.inject_move_vector(Vector2(0.0, -1.0))
	for _i: int in range(18):
		await get_tree().physics_frame
	_main.unified_input.clear_injected_input()

	var moved_dist: float = Vector2(
		_main.player.global_position.x - start_pos.x,
		_main.player.global_position.z - start_pos.z
	).length()
	assert_gt(moved_dist, 0.8, "Em PLAYER_TURN o protagonista deve conseguir se reposicionar em 1ª pessoa.")
	assert_lt(_main.player_stats.stamina, start_stm, "Acumulador decimal deve descontar Stamina inteira a 60 FPS.")

	# 3) Troca de turno zera o acumulador fracionário e recupera +25 Stamina.
	_main.unified_input.end_turn_pressed.emit()
	assert_almost_eq(_main.player.get_stamina_cost_accumulator(), 0.0, 0.0001, "Troca de turno deve zerar _stamina_cost_accum.")

	# 4) Quando Stamina chega a 0, o jogador NÃO pode mais se mover horizontalmente durante PLAYER_TURN.
	_main.player_stats.set_stamina(0)
	var zero_pos: Vector3 = _main.player.global_position
	_main.unified_input.inject_move_vector(Vector2(1.0, 0.0))
	for _i: int in range(12):
		await get_tree().physics_frame
	_main.unified_input.clear_injected_input()

	var zero_moved: float = Vector2(
		_main.player.global_position.x - zero_pos.x,
		_main.player.global_position.z - zero_pos.z
	).length()
	assert_almost_eq(zero_moved, 0.0, 0.01, "Com Stamina == 0, o jogador não pode continuar se movendo em combate.")

	# 5) Abrir Inventário (I) durante PLAYER_TURN trava WASD e desliga modo Stamina até fechar.
	_main.unified_input.inventory_toggle_pressed.emit()
	assert_true(_main.player.is_movement_locked(), "Inventário aberto em combate deve travar WASD.")
	assert_false(_main.player.is_stamina_movement_mode())
	_main.unified_input.inventory_toggle_pressed.emit()
	assert_false(_main.player.is_movement_locked())
	assert_true(_main.player.is_stamina_movement_mode())


func test_stamina_accumulator_resets_at_zero_and_quick_load_and_huds_sync_immediately() -> void:
	var test_save_dir: String = "user://gut_hardening_issue6_saves"
	_main.save_manager = SaveManager.new(test_save_dir, 3)

	await get_tree().physics_frame
	await get_tree().physics_frame

	# 1) Salva fora de combate (test_room) para testar F6 quick-load durante PLAYER_TURN.
	_main.unified_input.quick_save_pressed.emit()

	# 2) Inicia combate, deixa Stamina = 1 e caminha até zerar: acumulador decimal deve zerar em 0.0.
	_main.unified_input.combat_toggle_pressed.emit()
	_main.player_stats.set_stamina(1)
	_main.unified_input.inject_move_vector(Vector2(0.0, -1.0))
	for _i: int in range(6):
		await get_tree().physics_frame
	_main.unified_input.clear_injected_input()
	assert_eq(_main.player_stats.stamina, 0)
	assert_almost_eq(
		_main.player.get_stamina_cost_accumulator(),
		0.0,
		0.0001,
		"Ao zerar Stamina em movimento, acumulador decimal não deve reter fração residual."
	)

	# 3) Mudança de Sanidade (< 30% Colapso) deve sincronizar GameHUD, CombatHUD e InvestigationHUD imediatamente.
	_main.player_stats.set_sanity(20)
	assert_true(str(_main.hud.get_displayed_values()["sanity_state_text"]).contains("Colapso"))
	var combat_snap: Dictionary = _main.combat_hud.get_displayed_combat_state()
	assert_true(str(combat_snap["turn_text"]).contains("Colapso"), "CombatHUD deve refletir Colapso imediatamente.")
	assert_true(str(combat_snap["turn_text"]).contains("AP Máx: 3"), "CombatHUD deve refletir AP Máx: 3 em Colapso.")
	assert_true(str(combat_snap["turn_text"]).contains("TREMOR ACTÉON"))
	var skills_vbox: VBoxContainer = _main.investigation_hud.find_child("SkillsVBox", true, false) as VBoxContainer
	assert_not_null(skills_vbox)
	assert_true((skills_vbox.get_child(0) as Label).text.contains("Colapso"), "InvestigationHUD deve sincronizar Colapso imediatamente.")

	# 4) Distância para alvo 3D inexistente deve ser fail-closed (INF), nunca 0.0.
	assert_true(is_inf(_main._compute_distance_to_enemy("nonexistent_enemy")), "Alvo 3D ausente deve retornar INF (fail-closed).")

	# 5) Acumula fração de Stamina em combate e dispara quick-load (F6): combate fecha, acumulador zera e CombatHUD limpa.
	_main.player_stats.set_stamina(50)
	_main.unified_input.inject_move_vector(Vector2(0.0, -1.0))
	await get_tree().physics_frame
	_main.unified_input.clear_injected_input()
	_main.unified_input.quick_load_pressed.emit()

	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.INACTIVE)
	assert_false(_main.player.is_stamina_movement_mode())
	assert_false(_main.player.is_movement_locked())
	assert_almost_eq(_main.player.get_stamina_cost_accumulator(), 0.0, 0.0001, "Quick-load deve zerar _stamina_cost_accum.")
	var inactive_hud: Dictionary = _main.combat_hud.get_displayed_combat_state()
	assert_eq(str(inactive_hud["turn_text"]), "", "Quick-load deve limpar turn_text do CombatHUD.")
	assert_eq(str(inactive_hud["log_text"]), "", "Quick-load deve limpar log_text do CombatHUD.")

	if _main.save_manager.slot_exists(MainScene.QUICK_SAVE_SLOT):
		_main.save_manager.delete_slot(MainScene.QUICK_SAVE_SLOT)

