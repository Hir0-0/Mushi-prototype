extends GutTest

## Testes unitários do controlador FPS (PlayerController):
## - Construção automática do rig via código (CollisionShape3D + HeadPivot + Camera3D).
## - Deslocamento horizontal via UnifiedInput.
## - Rotação de câmera (yaw/pitch) e limite vertical (clamp em [-80°, +80°]).

var _input: UnifiedInput = null
var _player: PlayerController = null


func before_each() -> void:
	_input = UnifiedInput.new()
	add_child_autofree(_input)

	_player = PlayerController.new()
	_player.gravity = 0.0
	_player.configure(_input, PlayerStats.new())
	add_child_autofree(_player)
	_player.set_spawn_position(Vector3.ZERO, 0.0)


func test_rig_is_built_via_code() -> void:
	assert_not_null(_player.get_camera(), "Camera3D deve ser criada via código.")
	assert_not_null(_player.get_node_or_null("PlayerCollision"), "CollisionShape3D deve existir.")
	assert_not_null(_player.get_node_or_null("HeadPivot"), "HeadPivot deve existir.")


func test_forward_and_strafe_movement_follow_unified_input() -> void:
	# Vetor (0, -1) representa andar para frente (-Z no espaço local 3D do Godot).
	# CharacterBody3D.move_and_slide() usa o passo fixo do motor (60 Hz), então avançamos 20 frames (~1.66m).
	_input.inject_move_vector(Vector2(0.0, -1.0))
	for _step: int in range(20):
		await get_tree().physics_frame
	assert_lt(_player.global_position.z, -1.0, "Andar para frente deve reduzir a coordenada Z.")
	assert_almost_eq(_player.global_position.x, 0.0, 0.01, "Sem strafe, X deve permanecer próximo de 0.")

	# Vetor (1, 0) representa strafe para a direita (+X).
	var x_before: float = _player.global_position.x
	_input.inject_move_vector(Vector2(1.0, 0.0))
	for _step: int in range(20):
		await get_tree().physics_frame
	assert_gt(_player.global_position.x, x_before + 1.0, "Strafe para direita deve aumentar X.")


func test_look_rotation_applies_yaw_and_clamps_pitch() -> void:
	# Olhar para a direita (delta.x positivo) rotaciona yaw negativamente no eixo Y.
	_input.inject_look_delta(Vector2(0.4, 0.0))
	_player.step_movement(0.016)
	assert_almost_eq(_player.rotation.y, -0.4, 0.001, "Yaw deve refletir o delta horizontal.")

	# Tentar olhar muito para cima deve respeitar MAX_PITCH_RAD (+80°).
	_input.inject_look_delta(Vector2(0.0, -5.0))
	_player.step_movement(0.016)
	assert_almost_eq(
		_player.get_pitch_radians(),
		PlayerController.MAX_PITCH_RAD,
		0.001,
		"Pitch superior deve ser limitado a +80 graus."
	)

	# Tentar olhar muito para baixo deve respeitar MIN_PITCH_RAD (-80°).
	_input.inject_look_delta(Vector2(0.0, 10.0))
	_player.step_movement(0.016)
	assert_almost_eq(
		_player.get_pitch_radians(),
		PlayerController.MIN_PITCH_RAD,
		0.001,
		"Pitch inferior deve ser limitado a -80 graus."
	)


func test_movement_and_look_locks_behave_independently() -> void:
	# 1) Modo combate: movimento travado, mira FPS livre.
	_player.set_movement_locked(true)
	_player.set_look_locked(false)
	_input.inject_move_vector(Vector2(1.0, -1.0))
	_input.inject_look_delta(Vector2(0.3, -0.2))
	for _step: int in range(12):
		await get_tree().physics_frame

	assert_almost_eq(_player.global_position.x, 0.0, 0.001, "WASD travado não deve alterar X.")
	assert_almost_eq(_player.global_position.z, 0.0, 0.001, "WASD travado não deve alterar Z.")
	assert_almost_eq(_player.rotation.y, -0.3, 0.001, "Mira FPS (yaw) deve continuar livre em combate.")
	assert_almost_eq(_player.get_pitch_radians(), 0.2, 0.001, "Mira FPS (pitch) deve continuar livre em combate.")

	# 2) Modo modal (Diálogo/Diário): ambos travados e look_delta descartado sem salto ao destravar.
	_player.set_look_locked(true)
	_input.inject_look_delta(Vector2(0.8, 0.5))
	_player.step_movement(0.016)
	assert_almost_eq(_player.rotation.y, -0.3, 0.001, "Com look travado, yaw não pode mudar.")
	assert_almost_eq(_player.get_pitch_radians(), 0.2, 0.001, "Com look travado, pitch não pode mudar.")

	# Destravar look não deve aplicar delta acumulado enquanto o modal estava aberto.
	_player.set_look_locked(false)
	_player.step_movement(0.016)
	assert_almost_eq(_player.rotation.y, -0.3, 0.001, "Delta descartado durante modal não pode causar salto.")

	# Destravar movimento devolve deslocamento normal.
	_player.set_movement_locked(false)
	for _step: int in range(15):
		await get_tree().physics_frame
	assert_lt(_player.global_position.z, -0.5, "Após destravar movimento, jogador deve voltar a andar.")
