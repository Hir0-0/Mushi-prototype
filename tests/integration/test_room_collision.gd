extends GutTest

## Testes de integração de colisão dentro do cômodo fechado (TestRoomBuilder + PlayerController).
## Garante que o personagem permanece sobre o piso e não atravessa as paredes sólidas.

var _room: Node3D = null
var _input: UnifiedInput = null
var _player: PlayerController = null


func before_each() -> void:
	_room = TestRoomBuilder.build_test_room()
	add_child_autofree(_room)

	_input = UnifiedInput.new()
	add_child_autofree(_input)

	_player = PlayerController.new()
	_player.configure(_input, PlayerStats.new())
	add_child_autofree(_player)


func test_player_stands_on_floor_and_cannot_pass_north_wall() -> void:
	var bounds: Dictionary = TestRoomBuilder.get_room_inner_bounds()
	# Posiciona próximo à parede Norte (z = -6.0) e ligeiramente acima do piso.
	_player.set_spawn_position(Vector3(0.0, 0.3, -4.5), 0.0)

	# Aguarda o servidor de física registrar os corpos estáticos do cômodo.
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Anda continuamente para frente (-Z) em direção à parede Norte.
	_input.inject_move_vector(Vector2(0.0, -1.0))
	for _step: int in range(40):
		await get_tree().physics_frame

	var min_allowed_z: float = float(bounds["min_z"]) + PlayerController.CAPSULE_RADIUS - 0.1
	assert_gte(
		_player.global_position.z,
		min_allowed_z,
		"Jogador não pode atravessar a parede Norte do cômodo fechado."
	)
	assert_gte(
		_player.global_position.y,
		float(bounds["floor_y"]) - 0.05,
		"Jogador não pode cair abaixo do piso."
	)
	assert_true(_player.is_on_floor(), "Jogador deve estar apoiado no piso do cômodo.")


func test_player_cannot_pass_east_wall() -> void:
	var bounds: Dictionary = TestRoomBuilder.get_room_inner_bounds()
	# Posiciona próximo à parede Leste (x = +6.0).
	_player.set_spawn_position(Vector3(4.5, 0.1, 0.0), 0.0)

	await get_tree().physics_frame
	await get_tree().physics_frame

	# Anda continuamente para a direita (+X) contra a parede Leste.
	_input.inject_move_vector(Vector2(1.0, 0.0))
	for _step: int in range(40):
		await get_tree().physics_frame

	var max_allowed_x: float = float(bounds["max_x"]) - PlayerController.CAPSULE_RADIUS + 0.1
	assert_lte(
		_player.global_position.x,
		max_allowed_x,
		"Jogador não pode atravessar a parede Leste do cômodo fechado."
	)
