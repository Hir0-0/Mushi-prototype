class_name CoopShedBuilder
extends RefCounted

## Construtor 3D da Sala-Âncora 3: Galpão da Cooperativa (Distrito 2 — Canon v4).
##
## Alinhado a DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (§4.3) e ROOMS/galpao_cooperativa.md:
## - 18m × 14m em concreto úmido (env_concrete_coop_floor.png) e metal corrugado (env_corrugated_metal_wall.png, NEAREST).
## - Telhado em 2 águas + 4 treliças + 3 janelas clerestory + divisória de escritório em vidro sujo.
## - Mesa de triagem (I1 Jornal 74), tambores químicos (I2 Lote 09), escritório (I3 Livro de Ponto 13),
##   ralo de lama verde (I4) e arquivo metálico trancado (puzzle 74-09-13).
## - Bolsões SpotLight3D industriais + AmbientLight baixa (0.18), zero OmniLight3D central e zero Label3D.

const SCENE_ID: String = "coop_archive_shed"
const DISTRICT_ID: String = "district_2"
const SURFACE_TYPE: String = "concrete"
const DEFAULT_SPAWN: Vector3 = Vector3(0.0, 0.1, 5.4)


static func build_room() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "CoopArchiveShed"
	root.set_meta("demo_room", true)
	root.set_meta("scene_id", SCENE_ID)
	root.set_meta("district_id", DISTRICT_ID)
	root.set_meta("surface_type", SURFACE_TYPE)
	root.set_meta("ambient_energy_override", 0.18)

	var floor_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CONCRETE_COOP_FLOOR,
		Color("#3B3F42"),
		Vector3(6.0, 5.0, 1.0),
		0.86
	)
	var metal_wall_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#444B4E"),
		Vector3(6.0, 2.0, 1.0),
		0.82
	)
	var steel_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#2A3034"),
		Vector3(2.0, 1.0, 1.0),
		0.7,
		Color("#7B848A")
	)
	var dirty_glass_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		"",
		Color("#5C6B66"),
		Vector3.ONE,
		0.4,
		Color(0.55, 0.65, 0.60, 0.55)
	)
	dirty_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# 1) Piso de concreto (18m × 14m) e paredes de metal corrugado.
	root.add_child(DemoRoomAssets.create_solid_box("CoopFloor", Vector3(18.0, 0.4, 14.0), Vector3(0.0, -0.2, 0.0), floor_mat))
	root.add_child(DemoRoomAssets.create_solid_box("CoopWallNorth", Vector3(18.0, 5.2, 0.4), Vector3(0.0, 2.6, -7.0), metal_wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("CoopWallSouth", Vector3(18.0, 5.2, 0.4), Vector3(0.0, 2.6, 7.0), metal_wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("CoopWallWest", Vector3(0.4, 5.2, 14.0), Vector3(-9.0, 2.6, 0.0), metal_wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("CoopWallEast", Vector3(0.4, 5.2, 14.0), Vector3(9.0, 2.6, 0.0), metal_wall_mat))

	# Telhado em 2 águas + 4 treliças transversais + 3 janelas clerestory altas.
	root.add_child(DemoRoomAssets.create_visual_box("PitchedRoofWest", Vector3(9.6, 0.25, 14.2), Vector3(-4.5, 5.6, 0.0), metal_wall_mat, Vector3(0.0, 0.0, 16.0)))
	root.add_child(DemoRoomAssets.create_visual_box("PitchedRoofEast", Vector3(9.6, 0.25, 14.2), Vector3(4.5, 5.6, 0.0), metal_wall_mat, Vector3(0.0, 0.0, -16.0)))

	for t_idx: int in range(4):
		var z_truss: float = -4.8 + float(t_idx) * 3.2
		root.add_child(DemoRoomAssets.create_visual_box(
			"SteelTruss_%d" % t_idx,
			Vector3(17.4, 0.24, 0.22),
			Vector3(0.0, 4.75, z_truss),
			steel_mat
		))

	var clerestory_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		"",
		Color("#485762"),
		Vector3.ONE,
		0.3,
		Color.WHITE,
		Color("#4B5F6B"),
		0.7
	)
	for w_idx: int in range(3):
		var x_win: float = -4.5 + float(w_idx) * 4.5
		root.add_child(DemoRoomAssets.create_visual_box(
			"ClerestoryWindow_%d" % w_idx,
			Vector3(2.4, 0.8, 0.1),
			Vector3(x_win, 4.2, -6.78),
			clerestory_mat
		))

	# 2) Divisória de escritório em vidro sujo (Oeste-Norte), mesa de triagem (I1) e arquivo metálico 74-09-13.
	root.add_child(DemoRoomAssets.create_solid_box("OfficeLowWall", Vector3(5.0, 1.0, 0.2), Vector3(-6.3, 0.5, -1.2), steel_mat))
	root.add_child(DemoRoomAssets.create_visual_box("OfficeDirtyGlass", Vector3(4.8, 1.6, 0.08), Vector3(-6.3, 1.8, -1.2), dirty_glass_mat))
	root.add_child(DemoRoomAssets.create_solid_box("OfficeDesk", Vector3(2.2, 0.85, 1.0), Vector3(-6.4, 0.425, -4.0), steel_mat))
	root.add_child(DemoRoomAssets.create_solid_box("SortingTableWest", Vector3(2.0, 0.85, 1.0), Vector3(-5.6, 0.425, 2.2), steel_mat))
	root.add_child(DemoRoomAssets.create_solid_box("ArchiveCabinetBody", Vector3(1.5, 2.0, 0.7), Vector3(-2.4, 1.0, -6.2), steel_mat))

	# Tambores químicos, ralo de resina e prateleiras metálicas (Leste).
	var drum_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#4C5B44"),
		Vector3(1.0, 1.0, 1.0),
		0.78,
		Color("#7E9171")
	)
	root.add_child(DemoRoomAssets.create_solid_box("ChemicalDrumA", Vector3(0.75, 1.05, 0.75), Vector3(5.6, 0.525, -3.5), drum_mat))
	root.add_child(DemoRoomAssets.create_solid_box("ChemicalDrumB", Vector3(0.75, 1.05, 0.75), Vector3(6.5, 0.525, -2.6), drum_mat))
	root.add_child(DemoRoomAssets.create_visual_box("ResinDrainGrate", Vector3(1.6, 0.04, 1.6), Vector3(3.4, 0.02, -1.2), steel_mat))
	root.add_child(DemoRoomAssets.create_solid_box("MetalShelfEast", Vector3(1.0, 2.2, 4.4), Vector3(7.8, 1.1, 2.0), steel_mat))

	# 3) Porta de saída InteractiveDoor3D (OPEN_INTER -> ashpine_main_street, district_1, +1 bloco).
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "Doors"
	root.add_child(doors_root)

	var door_exit: InteractiveDoor3D = InteractiveDoor3D.new()
	door_exit.position = Vector3(0.0, 0.0, 6.78)
	door_exit.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	door_exit.configure({
		"door_id": "door_coop_exit",
		"display_name": "Saída — Rua Principal (Distrito 1)",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"target_scene_id": "ashpine_main_street",
		"target_spawn_position": Vector3(0.0, 0.1, -18.5),
		"target_spawn_yaw": PI,
		"target_district_id": "district_1",
		"door_style": "metal",
		"has_sconce": true,
		"open_sfx_id": "door_unlock_key",
	})
	doors_root.add_child(door_exit)

	# 4) 3 bolsões SpotLight3D industriais (luminária de trabalho âmbar + feixes frios de clerestory).
	root.add_child(DemoRoomAssets.create_spot_pocket("CoopOfficeSpot", Vector3(-6.0, 3.6, -4.0), Vector3(-86.0, 0.0, 0.0), Color("#D8A66C"), 3.6, 11.0, 52.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("CoopCabinetSpot", Vector3(-2.4, 3.8, -5.2), Vector3(-82.0, 0.0, 0.0), Color("#D4A160"), 3.4, 10.5, 48.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("CoopDrumsSpot", Vector3(5.2, 4.1, -2.4), Vector3(-84.0, 0.0, 0.0), Color("#8EA5A0"), 2.8, 12.0, 54.0))

	# 5) Único WorldEnvironment com AmbientLight baixa (0.18).
	root.add_child(DemoRoomAssets.create_demo_environment(
		Color("#232A2E"),
		0.18,
		Color("#0C1013"),
		Color("#1C2327"),
		11.0
	))

	return root
