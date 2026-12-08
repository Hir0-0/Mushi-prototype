class_name ProceduralRoomBuilder
extends RefCounted

## Construtor 3D via código das salas procedurais geradas pelo DungeonGenerator (Ciclo 4).
##
## Reutiliza exclusivamente as texturas placeholder já catalogadas em assets/placeholders/
## (sem adicionar ou modificar arquivos em assets/placeholders/ nem assets_manifest.json).
## Adiciona marcadores visuais de portas apenas nas paredes que possuem saídas conectadas.

const ROOM_WIDTH: float = 12.0
const ROOM_DEPTH: float = 12.0
const ROOM_HEIGHT: float = 4.0
const WALL_THICKNESS: float = 0.5


## Constrói o nó 3D completo de uma sala procedural com base nos metadados do grafo.
static func build_room(room_data: Dictionary) -> Node3D:
	var room_id: String = str(room_data.get("room_id", "proc_room_0"))
	var room_type: int = int(room_data.get("room_type", DungeonTypes.RoomType.EXPLORATION))
	var exits: Dictionary = room_data.get("exits", {}) as Dictionary

	var palette: Dictionary = _get_room_palette(room_type)

	var root: Node3D = Node3D.new()
	root.name = "ProcRoom_" + room_id
	root.set_meta("room_id", room_id)
	root.set_meta("room_type", room_type)

	var half_w: float = ROOM_WIDTH * 0.5
	var half_d: float = ROOM_DEPTH * 0.5
	var half_t: float = WALL_THICKNESS * 0.5

	var floor_mat: StandardMaterial3D = _make_material(
		TestRoomBuilder.FLOOR_TEXTURE_PATH, palette["floor"] as Color
	)
	var wall_mat: StandardMaterial3D = _make_material(
		TestRoomBuilder.WALL_TEXTURE_PATH, palette["wall"] as Color
	)
	var ceiling_mat: StandardMaterial3D = _make_material(
		TestRoomBuilder.CEILING_TEXTURE_PATH, Color(0.65, 0.67, 0.72)
	)

	# Piso, Teto e 4 Paredes sólidas fechadas (camada 1 para colisão do PlayerController).
	root.add_child(_create_box(
		"Floor",
		Vector3(ROOM_WIDTH + WALL_THICKNESS * 2.0, WALL_THICKNESS, ROOM_DEPTH + WALL_THICKNESS * 2.0),
		Vector3(0.0, -half_t, 0.0),
		floor_mat
	))
	root.add_child(_create_box(
		"Ceiling",
		Vector3(ROOM_WIDTH + WALL_THICKNESS * 2.0, WALL_THICKNESS, ROOM_DEPTH + WALL_THICKNESS * 2.0),
		Vector3(0.0, ROOM_HEIGHT + half_t, 0.0),
		ceiling_mat
	))
	root.add_child(_create_box(
		"NorthWall",
		Vector3(ROOM_WIDTH + WALL_THICKNESS * 2.0, ROOM_HEIGHT, WALL_THICKNESS),
		Vector3(0.0, ROOM_HEIGHT * 0.5, -half_d - half_t),
		wall_mat
	))
	root.add_child(_create_box(
		"SouthWall",
		Vector3(ROOM_WIDTH + WALL_THICKNESS * 2.0, ROOM_HEIGHT, WALL_THICKNESS),
		Vector3(0.0, ROOM_HEIGHT * 0.5, half_d + half_t),
		wall_mat
	))
	root.add_child(_create_box(
		"WestWall",
		Vector3(WALL_THICKNESS, ROOM_HEIGHT, ROOM_DEPTH),
		Vector3(-half_w - half_t, ROOM_HEIGHT * 0.5, 0.0),
		wall_mat
	))
	root.add_child(_create_box(
		"EastWall",
		Vector3(WALL_THICKNESS, ROOM_HEIGHT, ROOM_DEPTH),
		Vector3(half_w + half_t, ROOM_HEIGHT * 0.5, 0.0),
		wall_mat
	))

	# Marcadores visuais de porta apenas onde existem saídas conectadas no grafo.
	var door_mat: StandardMaterial3D = _make_material(
		TestRoomBuilder.DOOR_TEXTURE_PATH, Color(1.0, 0.92, 0.85)
	)
	for dir_key: String in DungeonTypes.DIRECTION_KEYS:
		if not exits.has(dir_key):
			continue
		root.add_child(_create_door_marker(dir_key, str(exits[dir_key]), half_w, half_d, door_mat))

	# Iluminação interna com tonalidade indicando o tipo da sala.
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.name = "RoomLight"
	lamp.position = Vector3(0.0, ROOM_HEIGHT - 0.6, 0.0)
	lamp.light_color = palette["light"] as Color
	lamp.light_energy = 1.65
	lamp.omni_range = maxf(ROOM_WIDTH, ROOM_DEPTH) * 1.4
	root.add_child(lamp)

	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = "RoomEnvironment"
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.07, 0.08, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = (palette["light"] as Color) * 0.42
	env.ambient_light_energy = 0.85
	world_env.environment = env
	root.add_child(world_env)

	return root


static func _create_door_marker(
	dir_key: String,
	target_room_id: String,
	half_w: float,
	half_d: float,
	mat: Material
) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.name = "DoorMarker_" + dir_key

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	var pos: Vector3 = Vector3.ZERO
	var lbl_offset: Vector3 = Vector3.ZERO

	match dir_key:
		"north":
			box.size = Vector3(1.6, 2.4, 0.08)
			pos = Vector3(0.0, 1.2, -half_d + 0.04)
			lbl_offset = Vector3(0.0, 1.5, 0.12)
		"south":
			box.size = Vector3(1.6, 2.4, 0.08)
			pos = Vector3(0.0, 1.2, half_d - 0.04)
			lbl_offset = Vector3(0.0, 1.5, -0.12)
		"east":
			box.size = Vector3(0.08, 2.4, 1.6)
			pos = Vector3(half_w - 0.04, 1.2, 0.0)
			lbl_offset = Vector3(-0.12, 1.5, 0.0)
		"west":
			box.size = Vector3(0.08, 2.4, 1.6)
			pos = Vector3(-half_w + 0.04, 1.2, 0.0)
			lbl_offset = Vector3(0.12, 1.5, 0.0)

	mesh_inst.mesh = box
	mesh_inst.material_override = mat
	holder.position = pos
	holder.add_child(mesh_inst)

	var label: Label3D = Label3D.new()
	label.text = "%s -> %s" % [DungeonTypes.direction_key_to_label(dir_key), target_room_id]
	label.position = lbl_offset
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 22
	label.outline_size = 6
	holder.add_child(label)

	return holder


static func _create_box(box_name: String, size: Vector3, pos: Vector3, mat: Material) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = box_name
	body.position = pos

	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_inst.mesh = mesh
	mesh_inst.material_override = mat
	body.add_child(mesh_inst)

	return body


static func _make_material(texture_path: String, tint: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.85
	if ResourceLoader.exists(texture_path):
		var tex: Resource = ResourceLoader.load(texture_path)
		if tex is Texture2D:
			mat.albedo_texture = tex as Texture2D
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3(0.5, 0.5, 0.5)
	return mat


static func _get_room_palette(room_type: int) -> Dictionary:
	match room_type:
		DungeonTypes.RoomType.SAFE_HUB:
			return {
				"floor": Color(0.72, 0.86, 0.78),
				"wall": Color(0.78, 0.88, 0.84),
				"light": Color(0.88, 1.0, 0.92),
			}
		DungeonTypes.RoomType.LOOT_CHAMBER:
			return {
				"floor": Color(0.86, 0.82, 0.66),
				"wall": Color(0.88, 0.84, 0.72),
				"light": Color(1.0, 0.92, 0.72),
			}
		DungeonTypes.RoomType.DANGER_ZONE:
			return {
				"floor": Color(0.78, 0.64, 0.64),
				"wall": Color(0.76, 0.62, 0.66),
				"light": Color(1.0, 0.74, 0.70),
			}
		DungeonTypes.RoomType.BOSS_LAIR:
			return {
				"floor": Color(0.66, 0.52, 0.72),
				"wall": Color(0.62, 0.48, 0.68),
				"light": Color(0.95, 0.62, 1.0),
			}
		_:
			return {
				"floor": Color(0.74, 0.78, 0.84),
				"wall": Color(0.80, 0.82, 0.88),
				"light": Color(0.90, 0.94, 1.0),
			}
