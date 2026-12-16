class_name MotelHubBuilder
extends RefCounted

## Construtor 3D do Interior do Pinecrest Motel — Recepção + Quarto 4 (Canon v4 Patch 3, Issue #13).
##
## Alinhado a DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (v2.0) e CANON_MASTER.md:
## - 14m × 10m × 3.4m reutilizando apenas texturas finais já integradas em res://assets/final/environment/
##   (TEXTURE_FILTER_NEAREST, zero novos PNGs, zero Label3D, zero OmniLight3D branca central).
## - Recepção (Martha + Filtro de Carvão para o Minigame 1) + divisória do Quarto 4 (Cama de descanso,
##   Quadro de Dedução, Bancada de Síntese 1, Cafeteira 2,5 colheres).
## - Porta de saída InteractiveDoor3D (OPEN_INTRA -> ashpine_main_street, 0 blocos).

const SCENE_ID: String = "motel_hub"
const DISTRICT_ID: String = "district_1"
const SURFACE_TYPE: String = "wood"
const DEFAULT_SPAWN: Vector3 = Vector3(0.0, 0.1, 3.8)


static func build_room() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "PinecrestMotelHub"
	root.set_meta("demo_room", true)
	root.set_meta("scene_id", SCENE_ID)
	root.set_meta("district_id", DISTRICT_ID)
	root.set_meta("surface_type", SURFACE_TYPE)
	root.set_meta("ambient_energy_override", 0.22)

	var floor_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_FLOOR,
		Color("#403125"),
		Vector3(6.0, 4.0, 1.0),
		0.86
	)
	var wall_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_WALL,
		Color("#4F4438"),
		Vector3(5.0, 1.8, 1.0),
		0.90,
		Color("#B8B2A2")
	)
	var dark_wood_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_FLOOR,
		Color("#2A1E16"),
		Vector3(2.0, 1.0, 1.0),
		0.90,
		Color("#7A624E")
	)
	var metal_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#464D50"),
		Vector3(1.5, 1.5, 1.0),
		0.84
	)

	# 1) Caixa física fechada (14m × 10m × 3.4m).
	root.add_child(DemoRoomAssets.create_solid_box("MotelFloor", Vector3(14.0, 0.4, 10.0), Vector3(0.0, -0.2, 0.0), floor_mat))
	root.add_child(DemoRoomAssets.create_solid_box("MotelCeiling", Vector3(14.0, 0.3, 10.0), Vector3(0.0, 3.55, 0.0), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_solid_box("MotelWallNorth", Vector3(14.0, 3.4, 0.4), Vector3(0.0, 1.7, -5.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("MotelWallSouth", Vector3(14.0, 3.4, 0.4), Vector3(0.0, 1.7, 5.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("MotelWallWest", Vector3(0.4, 3.4, 10.0), Vector3(-7.0, 1.7, 0.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("MotelWallEast", Vector3(0.4, 3.4, 10.0), Vector3(7.0, 1.7, 0.0), wall_mat))

	# 2) Recepção (lado Oeste) + letreiro neon "E" piscando suavemente.
	root.add_child(DemoRoomAssets.create_solid_box("ReceptionCounter", Vector3(4.2, 1.05, 0.8), Vector3(-4.2, 0.525, -1.6), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_solid_box("CharcoalFilterAlcove", Vector3(1.3, 1.5, 0.7), Vector3(-5.8, 0.75, 1.6), metal_mat))
	var neon_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		"",
		Color("#D96B43"),
		Vector3.ONE,
		0.35,
		Color.WHITE,
		Color("#E67A4C"),
		1.6
	)
	root.add_child(DemoRoomAssets.create_visual_box("MotelNeonAccent", Vector3(0.14, 0.55, 1.1), Vector3(-6.75, 2.35, -1.6), neon_mat))

	# 3) Divisória aberta para o Quarto 4 (lado Leste: Cama, Quadro de Dedução, Bancada, Cafeteira).
	root.add_child(DemoRoomAssets.create_solid_box("Room4PartitionNorth", Vector3(0.26, 3.2, 3.2), Vector3(0.6, 1.6, -3.2), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("Room4PartitionSouth", Vector3(0.26, 3.2, 2.6), Vector3(0.6, 1.6, 3.5), wall_mat))

	var bed_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material("", Color("#4A564C"), Vector3.ONE, 0.92)
	root.add_child(DemoRoomAssets.create_solid_box("Room4Bed", Vector3(2.1, 0.62, 1.4), Vector3(5.1, 0.31, -3.2), bed_mat))
	root.add_child(DemoRoomAssets.create_solid_box("Room4Workbench", Vector3(1.9, 0.9, 0.8), Vector3(5.2, 0.45, 2.8), dark_wood_mat))
	root.add_child(DemoRoomAssets.create_solid_box("Room4CoffeeCounter", Vector3(1.2, 0.92, 0.65), Vector3(2.5, 0.46, -4.1), dark_wood_mat))
	var board_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material("", Color("#6A533A"), Vector3.ONE, 0.90)
	root.add_child(DemoRoomAssets.create_visual_box("Room4DeductionBoard", Vector3(0.1, 1.25, 1.9), Vector3(6.74, 1.6, -0.2), board_mat))

	# 4) Porta de saída InteractiveDoor3D (OPEN_INTRA -> ashpine_main_street, 0 blocos).
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "Doors"
	root.add_child(doors_root)

	var door_exit: InteractiveDoor3D = InteractiveDoor3D.new()
	door_exit.position = Vector3(0.0, 0.0, 4.78)
	door_exit.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	door_exit.configure({
		"door_id": "door_motel_exit",
		"display_name": "Saída — Rua Principal",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"target_scene_id": "ashpine_main_street",
		"target_spawn_position": Vector3(-5.8, 0.2, 10.0),
		"target_spawn_yaw": -PI * 0.5,
		"target_district_id": "district_1",
		"door_style": "wood",
		"has_sconce": false,
		"open_sfx_id": "door_bar_bell",
	})
	doors_root.add_child(door_exit)

	# 5) 3 bolsões SpotLight3D âmbar (Recepção, Filtro, Quarto 4).
	root.add_child(DemoRoomAssets.create_spot_pocket("MotelSpotReception", Vector3(-4.2, 2.95, -1.6), Vector3(-86.0, 0.0, 0.0), Color("#E09F55"), 3.6, 9.5, 58.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("MotelSpotFilter", Vector3(-5.2, 2.85, 1.6), Vector3(-82.0, 0.0, 0.0), Color("#C98E54"), 3.0, 8.0, 52.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("MotelSpotRoom4", Vector3(4.5, 2.95, -0.5), Vector3(-88.0, 0.0, 0.0), Color("#D8A66A"), 3.8, 10.5, 62.0))

	# 6) Único WorldEnvironment com AmbientLight baixa (0.22).
	root.add_child(DemoRoomAssets.create_demo_environment(
		Color("#342B22"),
		0.22,
		Color("#120E0B"),
		Color("#201A15"),
		10.0
	))

	return root
