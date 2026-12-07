class_name TestRoomBuilder
extends RefCounted

## Construtor procedural (em código) dos cômodos fechados usados no MVP (Ciclo 1).
##
## Todos os blocos possuem StaticBody3D + CollisionShape3D + MeshInstance3D com
## materiais placeholder (texturas de grade em assets/placeholders/ com fallback colorido),
## garantindo um espaço fechado testável em headless e jogável imediatamente após o pull.

const ROOM_WIDTH: float = 12.0
const ROOM_DEPTH: float = 12.0
const ROOM_HEIGHT: float = 4.0
const WALL_THICKNESS: float = 0.5

const FLOOR_TEXTURE_PATH: String = "res://assets/placeholders/floor_grid.png"
const WALL_TEXTURE_PATH: String = "res://assets/placeholders/wall_grid.png"
const CEILING_TEXTURE_PATH: String = "res://assets/placeholders/ceiling_grid.png"
const DOOR_TEXTURE_PATH: String = "res://assets/placeholders/door_marker.png"


## Retorna os limites internos navegáveis de um cômodo construído por este builder.
## Usado tanto na lógica de spawn quanto nos testes de colisão (evita números mágicos).
static func get_room_inner_bounds(
	width: float = ROOM_WIDTH,
	depth: float = ROOM_DEPTH,
	height: float = ROOM_HEIGHT
) -> Dictionary:
	return {
		"min_x": -width * 0.5,
		"max_x": width * 0.5,
		"min_z": -depth * 0.5,
		"max_z": depth * 0.5,
		"floor_y": 0.0,
		"ceiling_y": height,
	}


## Constrói o cômodo principal fechado de investigação/teste do Ciclo 1.
static func build_test_room() -> Node3D:
	return _build_enclosed_room(
		"TestRoom",
		"test_room",
		ROOM_WIDTH,
		ROOM_DEPTH,
		ROOM_HEIGHT,
		Color(0.78, 0.84, 0.80),
		Color(0.85, 0.88, 0.92),
		Color(0.95, 0.92, 0.84)
	)


## Constrói uma segunda sala fechada com paleta distinta para validar transições de cena.
static func build_secondary_room() -> Node3D:
	return _build_enclosed_room(
		"SecondaryRoom",
		"secondary_room",
		10.0,
		10.0,
		4.0,
		Color(0.68, 0.72, 0.84),
		Color(0.76, 0.72, 0.84),
		Color(0.78, 0.86, 1.0)
	)


static func _build_enclosed_room(
	node_name: String,
	room_id: String,
	width: float,
	depth: float,
	height: float,
	floor_tint: Color,
	wall_tint: Color,
	light_color: Color
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.set_meta("room_id", room_id)

	var half_w: float = width * 0.5
	var half_d: float = depth * 0.5
	var half_t: float = WALL_THICKNESS * 0.5

	var floor_mat: StandardMaterial3D = _create_placeholder_material(
		FLOOR_TEXTURE_PATH, floor_tint, Vector3(width * 0.5, depth * 0.5, 1.0)
	)
	var wall_mat: StandardMaterial3D = _create_placeholder_material(
		WALL_TEXTURE_PATH, wall_tint, Vector3(width * 0.5, height * 0.5, 1.0)
	)
	var ceiling_mat: StandardMaterial3D = _create_placeholder_material(
		CEILING_TEXTURE_PATH, Color(0.7, 0.72, 0.76), Vector3(width * 0.5, depth * 0.5, 1.0)
	)

	# Piso (face superior exatamente em y = 0.0)
	root.add_child(_create_solid_box(
		"Floor",
		Vector3(width + WALL_THICKNESS * 2.0, WALL_THICKNESS, depth + WALL_THICKNESS * 2.0),
		Vector3(0.0, -half_t, 0.0),
		floor_mat
	))

	# Teto (face inferior exatamente em y = height)
	root.add_child(_create_solid_box(
		"Ceiling",
		Vector3(width + WALL_THICKNESS * 2.0, WALL_THICKNESS, depth + WALL_THICKNESS * 2.0),
		Vector3(0.0, height + half_t, 0.0),
		ceiling_mat
	))

	# Parede Norte (face interna em z = -half_d)
	root.add_child(_create_solid_box(
		"NorthWall",
		Vector3(width + WALL_THICKNESS * 2.0, height, WALL_THICKNESS),
		Vector3(0.0, height * 0.5, -half_d - half_t),
		wall_mat
	))

	# Parede Sul (face interna em z = +half_d)
	root.add_child(_create_solid_box(
		"SouthWall",
		Vector3(width + WALL_THICKNESS * 2.0, height, WALL_THICKNESS),
		Vector3(0.0, height * 0.5, half_d + half_t),
		wall_mat
	))

	# Parede Oeste (face interna em x = -half_w)
	root.add_child(_create_solid_box(
		"WestWall",
		Vector3(WALL_THICKNESS, height, depth),
		Vector3(-half_w - half_t, height * 0.5, 0.0),
		wall_mat
	))

	# Parede Leste (face interna em x = +half_w)
	root.add_child(_create_solid_box(
		"EastWall",
		Vector3(WALL_THICKNESS, height, depth),
		Vector3(half_w + half_t, height * 0.5, 0.0),
		wall_mat
	))

	# Marcador visual de porta na parede Norte (apenas visual, sem alterar os limites de colisão)
	var door_marker: MeshInstance3D = MeshInstance3D.new()
	door_marker.name = "NorthDoorMarker"
	var door_mesh: BoxMesh = BoxMesh.new()
	door_mesh.size = Vector3(1.6, 2.4, 0.06)
	door_marker.mesh = door_mesh
	door_marker.material_override = _create_placeholder_material(
		DOOR_TEXTURE_PATH, Color(1.0, 0.92, 0.85), Vector3(1.0, 1.0, 1.0)
	)
	door_marker.position = Vector3(0.0, 1.2, -half_d + 0.03)
	root.add_child(door_marker)

	# Iluminação interna simples e ambiente neutro para leitura clara no MVP
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.name = "RoomLight"
	lamp.position = Vector3(0.0, height - 0.6, 0.0)
	lamp.light_color = light_color
	lamp.light_energy = 1.6
	lamp.omni_range = maxf(width, depth) * 1.4
	root.add_child(lamp)

	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "RoomEnvironment"
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.11)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.35, 0.38)
	env.ambient_light_energy = 0.85
	world_env.environment = env
	root.add_child(world_env)

	return root


static func _create_solid_box(
	box_name: String,
	size: Vector3,
	pos: Vector3,
	material: Material
) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = box_name
	body.position = pos

	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = box_name + "Collision"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = box_name + "Mesh"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	return body


static func _create_placeholder_material(
	texture_path: String,
	tint: Color,
	uv_scale: Vector3
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.85
	if ResourceLoader.exists(texture_path):
		var tex: Resource = ResourceLoader.load(texture_path)
		if tex is Texture2D:
			mat.albedo_texture = tex as Texture2D
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3(0.5, 0.5, 0.5)
	else:
		mat.uv1_scale = uv_scale
	return mat
