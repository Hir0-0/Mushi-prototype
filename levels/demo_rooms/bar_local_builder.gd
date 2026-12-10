class_name BarLocalBuilder
extends RefCounted

## Construtor 3D da Sala-Âncora 2: The Rusty Lantern (Bar Local — Distrito 1).
##
## Alinhado a DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (§4.2) e Ajuste 2:
## - 12m × 10m × 3.4m em madeira quente (env_wood_bar_floor.png / env_wood_bar_wall.png, NEAREST).
## - 4 vigas de madeira no teto, lambril escuro, janela frontal Engawa, balcão em L.
## - Fundos com Bancada de Síntese 1 e Quarto de Descanso (WorldTypes.REST_LOCATION_BAR).
## - 3 luminárias pendentes SpotLight3D âmbar + AmbientLight baixa (0.24), zero OmniLight3D central e zero Label3D.

const SCENE_ID: String = "rusty_lantern_bar"
const DISTRICT_ID: String = "district_1"
const SURFACE_TYPE: String = "wood"
const DEFAULT_SPAWN: Vector3 = Vector3(0.0, 0.1, 3.6)


static func build_room() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "RustyLanternBar"
	root.set_meta("demo_room", true)
	root.set_meta("scene_id", SCENE_ID)
	root.set_meta("district_id", DISTRICT_ID)
	root.set_meta("surface_type", SURFACE_TYPE)
	root.set_meta("ambient_energy_override", 0.24)

	var floor_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_FLOOR,
		Color("#463122"),
		Vector3(5.0, 4.0, 1.0),
		0.84
	)
	var wall_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_WALL,
		Color("#503A29"),
		Vector3(5.0, 1.8, 1.0),
		0.88
	)
	var dark_wood_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_FLOOR,
		Color("#2D1E15"),
		Vector3(2.0, 1.0, 1.0),
		0.9,
		Color("#7E6552")
	)

	# 1) Piso, teto e paredes (12m × 10m × 3.4m).
	root.add_child(DemoRoomAssets.create_solid_box("BarFloor", Vector3(12.0, 0.4, 10.0), Vector3(0.0, -0.2, 0.0), floor_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BarCeiling", Vector3(12.0, 0.3, 10.0), Vector3(0.0, 3.55, 0.0), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BarWallNorth", Vector3(12.0, 3.4, 0.4), Vector3(0.0, 1.7, -5.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BarWallSouth", Vector3(12.0, 3.4, 0.4), Vector3(0.0, 1.7, 5.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BarWallWest", Vector3(0.4, 3.4, 10.0), Vector3(-6.0, 1.7, 0.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BarWallEast", Vector3(0.4, 3.4, 10.0), Vector3(6.0, 1.7, 0.0), wall_mat))

	# Lambril escuro inferior e 4 vigas estruturais no teto.
	root.add_child(DemoRoomAssets.create_visual_box("WainscotNorth", Vector3(11.6, 1.05, 0.08), Vector3(0.0, 0.525, -4.78), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_visual_box("WainscotWest", Vector3(0.08, 1.05, 9.6), Vector3(-5.78, 0.525, 0.0), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_visual_box("WainscotEast", Vector3(0.08, 1.05, 9.6), Vector3(5.78, 0.525, 0.0), dark_wood_mat))

	for b_idx: int in range(4):
		var z_beam: float = -3.4 + float(b_idx) * 2.25
		root.add_child(DemoRoomAssets.create_visual_box(
			"CeilingBeam_%d" % b_idx,
			Vector3(11.6, 0.24, 0.26),
			Vector3(0.0, 3.28, z_beam),
			dark_wood_mat
		))

	# Janela frontal Engawa voltada para a neblina da rua.
	var engawa_glass_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		"",
		Color("#3A4750"),
		Vector3.ONE,
		0.3,
		Color.WHITE,
		Color("#3D5360"),
		0.55
	)
	root.add_child(DemoRoomAssets.create_visual_box("EngawaFrontWindow", Vector3(3.4, 1.5, 0.12), Vector3(-3.3, 1.75, 4.78), engawa_glass_mat))

	# 2) Balcão em L (foco de interrogatório de Martha e Clara).
	root.add_child(DemoRoomAssets.create_solid_box("BarCounterFront", Vector3(5.6, 1.05, 0.75), Vector3(-1.2, 0.525, -1.6), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BarCounterReturn", Vector3(0.75, 1.05, 2.4), Vector3(-3.65, 0.525, -2.8), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_visual_box("BottleShelf", Vector3(4.8, 1.6, 0.3), Vector3(-1.2, 1.4, -4.65), dark_wood_mat))

	# Bancada de Síntese 1 e nicho de descanso nos fundos (Leste-Norte).
	root.add_child(DemoRoomAssets.create_solid_box("BackroomPartition", Vector3(0.25, 3.0, 3.6), Vector3(2.4, 1.5, -3.2), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("WorkbenchTable", Vector3(1.8, 0.9, 0.8), Vector3(4.4, 0.45, -4.2), dark_wood_mat))
	var cot_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material("", Color("#4B554D"), Vector3.ONE, 0.92)
	root.add_child(DemoRoomAssets.create_solid_box("BackroomCot", Vector3(1.1, 0.55, 2.0), Vector3(4.8, 0.275, -1.8), cot_mat))

	# Mesas e bancos do salão.
	root.add_child(DemoRoomAssets.create_solid_box("BoothTableA", Vector3(1.4, 0.8, 1.0), Vector3(-4.2, 0.4, 1.6), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BoothTableB", Vector3(1.4, 0.8, 1.0), Vector3(3.6, 0.4, 2.0), dark_wood_mat))

	# 3) Porta de saída InteractiveDoor3D (OPEN_INTRA -> ashpine_main_street, 0 blocos).
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "Doors"
	root.add_child(doors_root)

	var door_exit: InteractiveDoor3D = InteractiveDoor3D.new()
	door_exit.position = Vector3(0.0, 0.0, 4.78)
	door_exit.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	door_exit.configure({
		"door_id": "door_bar_exit",
		"display_name": "Saída — Rua Principal",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"target_scene_id": "ashpine_main_street",
		"target_spawn_position": Vector3(-5.8, 0.2, -3.5),
		"target_spawn_yaw": -PI * 0.5,
		"target_district_id": "district_1",
		"door_style": "wood",
		"has_sconce": false,
		"open_sfx_id": "door_bar_bell",
	})
	doors_root.add_child(door_exit)

	# 4) 3 luminárias pendentes com bolsões SpotLight3D âmbar (sem OmniLight3D branca central).
	var pendant_positions: Array[Vector3] = [
		Vector3(-1.2, 2.95, -1.6),
		Vector3(-4.0, 2.95, 1.6),
		Vector3(4.2, 2.95, -3.2),
	]
	for p_idx: int in range(pendant_positions.size()):
		var p: Vector3 = pendant_positions[p_idx]
		root.add_child(DemoRoomAssets.create_spot_pocket(
			"BarPendantSpot_%d" % p_idx,
			p,
			Vector3(-90.0, 0.0, 0.0),
			Color("#E0A154"),
			3.8,
			9.5,
			58.0
		))

	# 5) Único WorldEnvironment com AmbientLight baixa (0.24).
	root.add_child(DemoRoomAssets.create_demo_environment(
		Color("#3A2B20"),
		0.24,
		Color("#140E0A"),
		Color("#241B14"),
		10.0
	))

	return root
