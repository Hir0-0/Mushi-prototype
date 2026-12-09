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
