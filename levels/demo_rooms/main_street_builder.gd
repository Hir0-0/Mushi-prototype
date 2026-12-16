class_name MainStreetBuilder
extends RefCounted

## Construtor 3D da Sala-Âncora 1: Rua Principal de Ashpine (Hub — Distrito 1).
##
## Alinhado a DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (§4.1) e Ajuste 3 do Diretor/PO:
## - 44m × 18m em asfalto úmido (env_asphalt_wet.png) + calçadas elevadas (+0.15m).
## - 4 fachadas false-front oficiais escalonadas:
##   1. Pinecrest Motel (descanso alternativo REST_LOCATION_MOTEL)
##   2. The Rusty Lantern (entrada aberta OPEN_INTRA -> rusty_lantern_bar)
##   3. Delgado's General Store (LOCKED_CLOSED à Noite / interativa de Dia)
##   4. Posto Médico da Serra (LOCKED_CLOSED no Ato 1)
## - Portão Norte da Cooperativa (LOCKED_KEY -> coop_keys -> OPEN_INTER district_2)
## - Passagem Leste da Trilha (LOCKED_KEY -> rural_map -> OPEN_INTER district_4)
## - Bolsões SpotLight3D âmbar + AmbientLight baixa (0.22), zero OmniLight3D branca central e zero Label3D.

const SCENE_ID: String = "ashpine_main_street"
const DISTRICT_ID: String = "district_1"
const SURFACE_TYPE: String = "asphalt"
const DEFAULT_SPAWN: Vector3 = Vector3(0.0, 0.1, 13.0)
const STREET_WIDTH: float = 18.0
const STREET_LENGTH: float = 44.0


static func build_room() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "AshpineMainStreet"
	root.set_meta("demo_room", true)
	root.set_meta("scene_id", SCENE_ID)
	root.set_meta("district_id", DISTRICT_ID)
	root.set_meta("surface_type", SURFACE_TYPE)
	root.set_meta("ambient_energy_override", 0.22)

	# 1) Piso de asfalto úmido (44m × 18m) com TEXTURE_FILTER_NEAREST.
	var asphalt_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_ASPHALT_WET,
		Color("#2A2E33"),
		Vector3(6.0, 14.0, 1.0),
		0.72
	)
	root.add_child(DemoRoomAssets.create_solid_box(
		"WetAsphaltFloor",
		Vector3(STREET_WIDTH, 0.4, STREET_LENGTH),
		Vector3(0.0, -0.2, 0.0),
		asphalt_mat
	))

	# Calçadas elevadas (+0.15m) nas laterais Oeste e Leste.
	var sidewalk_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CONCRETE_COOP_FLOOR,
		Color("#4A4C4E"),
		Vector3(2.0, 14.0, 1.0),
		0.92
	)
	root.add_child(DemoRoomAssets.create_solid_box(
		"SidewalkWest",
		Vector3(2.8, 0.15, STREET_LENGTH),
		Vector3(-7.6, 0.075, 0.0),
		sidewalk_mat
	))
	root.add_child(DemoRoomAssets.create_solid_box(
		"SidewalkEast",
		Vector3(2.8, 0.15, STREET_LENGTH),
		Vector3(7.6, 0.075, 0.0),
		sidewalk_mat
	))

	# Limites físicos do corredor urbano (impedem queda no vazio).
	var boundary_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#23282C"),
		Vector3(6.0, 2.0, 1.0),
		0.95
	)
	root.add_child(DemoRoomAssets.create_solid_box("PerimeterWest", Vector3(0.6, 6.0, STREET_LENGTH), Vector3(-9.3, 3.0, 0.0), boundary_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PerimeterEast", Vector3(0.6, 6.0, STREET_LENGTH), Vector3(9.3, 3.0, 0.0), boundary_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PerimeterNorth", Vector3(STREET_WIDTH, 5.0, 0.6), Vector3(0.0, 2.5, -22.2), boundary_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PerimeterSouth", Vector3(STREET_WIDTH, 4.0, 0.6), Vector3(0.0, 2.0, 22.2), boundary_mat))

	# 2) 4 fachadas false-front oficiais escalonadas (Ajuste 3).
	var wood_wall_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_WALL,
		Color("#4C392A"),
		Vector3(4.0, 2.0, 1.0),
		0.90
	)
	var motel_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_WALL,
		Color("#494A40"),
		Vector3(4.0, 2.0, 1.0),
		0.92,
		Color("#AEB4A2")
	)
	var store_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_WALL,
		Color("#59493B"),
		Vector3(4.0, 2.0, 1.0),
		0.88,
		Color("#C9B294")
	)
	var clinic_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CONCRETE_COOP_FLOOR,
		Color("#6B7275"),
		Vector3(3.0, 2.0, 1.0),
		0.86,
		Color("#BFC8CB")
	)
	var warm_window_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		"",
		Color("#C98E46"),
		Vector3.ONE,
		0.4,
		Color.WHITE,
		Color("#D69948"),
		1.2
	)

	# Fachada 1: Pinecrest Motel (Oeste-Sul)
	root.add_child(DemoRoomAssets.create_visual_box("Facade_PinecrestMotel", Vector3(0.5, 4.8, 10.0), Vector3(-8.8, 2.4, 10.0), motel_mat))
	root.add_child(DemoRoomAssets.create_visual_box("Motel_FalseFront", Vector3(0.3, 1.0, 10.2), Vector3(-8.6, 5.2, 10.0), motel_mat))

	# Fachada 2: The Rusty Lantern (Oeste-Norte) + janela âmbar Engawa
	root.add_child(DemoRoomAssets.create_visual_box("Facade_RustyLantern", Vector3(0.5, 5.4, 11.0), Vector3(-8.8, 2.7, -4.0), wood_wall_mat))
	root.add_child(DemoRoomAssets.create_visual_box("Bar_FalseFront", Vector3(0.3, 1.2, 11.2), Vector3(-8.6, 5.9, -4.0), wood_wall_mat))
	root.add_child(DemoRoomAssets.create_visual_box("Bar_EngawaWindow", Vector3(0.12, 1.5, 3.2), Vector3(-8.48, 1.65, -7.2), warm_window_mat))

	# Fachada 3: Delgado's General Store (Leste-Sul)
	root.add_child(DemoRoomAssets.create_visual_box("Facade_DelgadoStore", Vector3(0.5, 4.6, 10.0), Vector3(8.8, 2.3, 8.0), store_mat))
	root.add_child(DemoRoomAssets.create_visual_box("Store_Awning", Vector3(1.6, 0.16, 8.5), Vector3(7.9, 2.8, 8.0), wood_wall_mat))

	# Fachada 4: Posto Médico da Serra (Leste-Norte)
	root.add_child(DemoRoomAssets.create_visual_box("Facade_MedicalPost", Vector3(0.5, 4.4, 9.5), Vector3(8.8, 2.2, -5.5), clinic_mat))
	root.add_child(DemoRoomAssets.create_visual_box("Clinic_FalseFront", Vector3(0.3, 0.9, 9.7), Vector3(8.6, 4.7, -5.5), clinic_mat))

	# 3) Portas InteractiveDoor3D (anatomia 0.25 × 1.3 × 2.3, zero Label3D).
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "Doors"
	root.add_child(doors_root)

	# D1: The Rusty Lantern (OPEN_INTRA -> rusty_lantern_bar, 0 blocos)
	var door_bar: InteractiveDoor3D = InteractiveDoor3D.new()
	door_bar.position = Vector3(-8.45, 0.15, -3.5)
	door_bar.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	door_bar.configure({
		"door_id": "door_bar",
		"display_name": "The Rusty Lantern",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"target_scene_id": "rusty_lantern_bar",
		"target_spawn_position": Vector3(0.0, 0.1, 3.6),
		"target_spawn_yaw": 0.0,
		"target_district_id": "district_1",
		"door_style": "wood",
		"has_sconce": true,
		"open_sfx_id": "door_bar_bell",
	})
	doors_root.add_child(door_bar)

	# D2: Pinecrest Motel (Canon v4 Patch 3: OPEN_INTRA -> motel_hub, Recepção + Quarto 4)
	var door_motel: InteractiveDoor3D = InteractiveDoor3D.new()
	door_motel.position = Vector3(-8.45, 0.15, 10.0)
	door_motel.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	door_motel.configure({
		"door_id": "door_motel",
		"display_name": "Pinecrest Motel (Recepção & Quarto 4)",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTRA,
		"target_scene_id": "motel_hub",
		"target_spawn_position": Vector3(0.0, 0.1, 3.8),
		"target_spawn_yaw": 0.0,
		"target_district_id": "district_1",
		"door_style": "wood",
		"has_sconce": true,
		"open_sfx_id": "door_bar_bell",
	})
	doors_root.add_child(door_motel)

	# D3: Delgado's General Store (Ajuste 3: LOCKED_CLOSED à Noite, interativa de Dia)
	var door_store: InteractiveDoor3D = InteractiveDoor3D.new()
	door_store.position = Vector3(8.45, 0.15, 8.0)
	door_store.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	door_store.configure({
		"door_id": "door_store",
		"display_name": "Delgado's General Store",
		"door_state": InteractiveDoor3D.DoorState.LOCKED_CLOSED,
		"action_kind": "day_only_shop",
		"door_style": "wood",
		"has_sconce": false,
		"locked_message": "Delgado's General Store está fechada à noite. A placa no vidro diz: 'Volte ao amanhecer'.",
	})
	doors_root.add_child(door_store)

	# D4: Posto Médico da Serra (LOCKED_CLOSED no Ato 1)
	var door_clinic: InteractiveDoor3D = InteractiveDoor3D.new()
	door_clinic.position = Vector3(8.45, 0.15, -5.5)
	door_clinic.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	door_clinic.configure({
		"door_id": "door_clinic",
		"display_name": "Posto Médico da Serra",
		"door_state": InteractiveDoor3D.DoorState.LOCKED_CLOSED,
		"door_style": "wood",
		"has_sconce": false,
		"locked_message": "O Posto Médico da Serra está trancado por dentro. Nenhum sinal da enfermeira Ruth nesta noite.",
	})
	doors_root.add_child(door_clinic)

	# D5: Delegacia de Ashpine (Canon v4 Patch 3: OPEN_INTER -> ashpine_precinct, Distrito 2)
	var door_precinct: InteractiveDoor3D = InteractiveDoor3D.new()
	door_precinct.position = Vector3(8.45, 0.15, -11.5)
	door_precinct.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	door_precinct.configure({
		"door_id": "door_precinct",
		"display_name": "Delegacia de Ashpine (Distrito 2)",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"target_scene_id": "ashpine_precinct",
		"target_spawn_position": Vector3(0.0, 0.1, 4.6),
		"target_spawn_yaw": 0.0,
		"target_district_id": "district_2",
		"door_style": "metal",
		"has_sconce": true,
		"open_sfx_id": "door_unlock_key",
	})
	doors_root.add_child(door_precinct)

	# Portão Norte: Galpão da Cooperativa (LOCKED_KEY exigindo coop_keys -> OPEN_INTER district_2)
	var door_coop: InteractiveDoor3D = InteractiveDoor3D.new()
	door_coop.position = Vector3(0.0, 0.0, -21.75)
	door_coop.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	door_coop.configure({
		"door_id": "door_coop_gate",
		"display_name": "Portão da Cooperativa (Distrito 2)",
		"door_state": InteractiveDoor3D.DoorState.LOCKED_KEY,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"target_scene_id": "coop_archive_shed",
		"target_spawn_position": Vector3(0.0, 0.1, 5.4),
		"target_spawn_yaw": 0.0,
		"target_district_id": "district_2",
		"required_key_id": "coop_keys",
		"unlock_flag_id": "door_coop_gate_unlocked",
		"door_style": "metal",
		"has_sconce": true,
		"locked_message": "Cadeado grosso na entrada da Cooperativa. Precisa das chaves do arquivo.",
	})
	doors_root.add_child(door_coop)

	# Passagem Leste: Entrada das Minas Abandonadas (Confirmação 1: exige dedução manual de 3 pistas deduction_mines_origin)
	var door_trail: InteractiveDoor3D = InteractiveDoor3D.new()
	door_trail.position = Vector3(8.55, 0.15, -15.5)
	door_trail.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	door_trail.configure({
		"door_id": "door_trail_east",
		"display_name": "Entrada das Minas Abandonadas (Distrito 4)",
		"door_state": InteractiveDoor3D.DoorState.LOCKED_KEY,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"target_scene_id": "hillside_trail",
		"target_spawn_position": Vector3(0.0, 0.15, 25.0),
		"target_spawn_yaw": 0.0,
		"target_district_id": "district_4",
		"required_deduction_id": "deduction_mines_origin",
		"unlock_flag_id": "door_trail_east_unlocked",
		"door_style": "wood",
		"has_sconce": true,
		"locked_message": "A estrada das Minas está encoberta na neblina. Conecte no Caderno [Tab] as 3 pistas (Carta Amassada + Autorizações da Delegacia + Fichas da Cooperativa) para localizar a entrada.",
	})
	doors_root.add_child(door_trail)

	# 4) Props urbanos marcantes: Sedan do John, Trator Abandonado, Barreiras Policiais (Atos 2-3) e 3 postes.
	var sedan_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material("", Color("#252C34"), Vector3.ONE, 0.55)
	root.add_child(DemoRoomAssets.create_solid_box("JohnSedan_Body", Vector3(1.9, 0.85, 4.3), Vector3(-4.0, 0.45, 16.0), sedan_mat))
	root.add_child(DemoRoomAssets.create_visual_box("JohnSedan_Cabin", Vector3(1.6, 0.65, 2.2), Vector3(-4.0, 1.15, 16.2), sedan_mat))

	var barricade_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material("", Color("#B8893A"), Vector3.ONE, 0.82)
	root.add_child(DemoRoomAssets.create_solid_box("PoliceBarricadeSouth", Vector3(6.0, 1.05, 0.45), Vector3(0.0, 0.525, 20.4), barricade_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PoliceBarricadeNorthWest", Vector3(4.2, 1.05, 0.45), Vector3(-4.8, 0.525, -20.5), barricade_mat))

	var tractor_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#5C3528"),
		Vector3(1.5, 1.5, 1.0),
		0.88,
		Color("#A3634F")
	)
	root.add_child(DemoRoomAssets.create_solid_box("AbandonedTractor", Vector3(2.0, 1.4, 3.0), Vector3(4.5, 0.7, 15.8), tractor_mat))

	var pole_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_BARK_PINE_MOSS,
		Color("#3A2F24"),
		Vector3(1.0, 4.0, 1.0),
		0.94
	)
	var pole_positions: Array[Vector3] = [
		Vector3(-6.2, 0.0, 12.0),
		Vector3(-6.2, 0.0, -5.0),
		Vector3(6.2, 0.0, -14.0),
	]
	for idx: int in range(pole_positions.size()):
		var p: Vector3 = pole_positions[idx]
		root.add_child(DemoRoomAssets.create_visual_box("StreetPole_%d" % idx, Vector3(0.22, 5.2, 0.22), Vector3(p.x, 2.6, p.z), pole_mat))
		root.add_child(DemoRoomAssets.create_spot_pocket(
			"StreetSpotLight_%d" % idx,
			Vector3(p.x * 0.85, 4.9, p.z),
			Vector3(-82.0, 0.0, 0.0),
			Color("#D8A66A"),
			4.2,
			15.0,
			56.0
		))

	# Samambaias X-plane (spr_fern_sword_cross.png) nas bordas norte e leste da rua.
	var fern_coords: Array[Vector3] = [
		Vector3(-5.8, 0.15, -19.5),
		Vector3(5.6, 0.15, -19.2),
		Vector3(6.5, 0.15, -13.2),
		Vector3(6.8, 0.15, -17.4),
		Vector3(-6.2, 0.15, 18.8),
	]
	for f_idx: int in range(fern_coords.size()):
		root.add_child(DemoRoomAssets.create_foliage_x_plane(
			"StreetFern_%d" % f_idx,
			DemoRoomAssets.SPR_FERN_SWORD_CROSS,
			1.1,
			0.95,
			fern_coords[f_idx],
			float(f_idx) * 37.0,
			false
		))

	# 5) Único WorldEnvironment com AmbientLight baixa (0.22) — zero OmniLight3D branca central.
	root.add_child(DemoRoomAssets.create_demo_environment(
		Color("#2A3036"),
		0.22,
		Color("#101418"),
		Color("#20262C"),
		12.0
	))

	return root
