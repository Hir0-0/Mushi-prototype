class_name PrecinctBuilder
extends RefCounted

## Construtor 3D do Interior da Delegacia de Ashpine — Distrito 2 (Canon v4 Patch 3, Issue #13).
##
## Alinhado a CANON_MASTER.md e DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (v2.0):
## - 16m × 12m × 3.6m reutilizando apenas texturas finais já em res://assets/final/environment/
##   (TEXTURE_FILTER_NEAREST, zero novos PNGs, zero Label3D, zero OmniLight3D branca central).
## - 3 rotas não-bloqueantes (zero soft-lock) para a Sala de Evidências:
##   - Rota A (Furtiva): Janela lateral (shadow_step; bônus com lanterna apagada).
##   - Rota B (Social): Balcão da Recepção (badge_voice).
##   - Rota C (Força): Porta metálica dos fundos (crowbar; -5 confiança precinct).
## - Sala de Evidências com gaveta de apreensões (+4 cartuchos .38 + Autorizações de Caminhões).

const SCENE_ID: String = "ashpine_precinct"
const DISTRICT_ID: String = "district_2"
const SURFACE_TYPE: String = "concrete"
const DEFAULT_SPAWN: Vector3 = Vector3(0.0, 0.1, 4.6)


static func build_room() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "AshpinePrecinct"
	root.set_meta("demo_room", true)
	root.set_meta("scene_id", SCENE_ID)
	root.set_meta("district_id", DISTRICT_ID)
	root.set_meta("surface_type", SURFACE_TYPE)
	root.set_meta("ambient_energy_override", 0.22)

	var floor_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CONCRETE_COOP_FLOOR,
		Color("#3B3F42"),
		Vector3(6.0, 5.0, 1.0),
		0.90
	)
	var wall_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_WALL,
		Color("#4C4C46"),
		Vector3(5.0, 2.0, 1.0),
		0.90,
		Color("#A9B0AC")
	)
	var metal_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_CORRUGATED_METAL_WALL,
		Color("#3E464B"),
		Vector3(3.0, 2.0, 1.0),
		0.84
	)
	var desk_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_WOOD_BAR_FLOOR,
		Color("#3A2B1F"),
		Vector3(2.0, 1.0, 1.0),
		0.88
	)

	# 1) Estrutura física fechada (16m × 12m × 3.6m).
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctFloor", Vector3(16.0, 0.4, 12.0), Vector3(0.0, -0.2, 0.0), floor_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctCeiling", Vector3(16.0, 0.3, 12.0), Vector3(0.0, 3.75, 0.0), metal_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctWallNorth", Vector3(16.0, 3.6, 0.4), Vector3(0.0, 1.8, -6.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctWallSouth", Vector3(16.0, 3.6, 0.4), Vector3(0.0, 1.8, 6.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctWallWest", Vector3(0.4, 3.6, 12.0), Vector3(-8.0, 1.8, 0.0), wall_mat))
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctWallEast", Vector3(0.4, 3.6, 12.0), Vector3(8.0, 1.8, 0.0), wall_mat))

	# 2) Balcão da Recepção (Rota B — Social) + divisória da Sala de Evidências (Norte).
	root.add_child(DemoRoomAssets.create_solid_box("PrecinctReceptionDesk", Vector3(4.8, 1.05, 0.85), Vector3(0.0, 0.525, 1.2), desk_mat))
	root.add_child(DemoRoomAssets.create_solid_box("EvidencePartitionWest", Vector3(5.0, 3.4, 0.3), Vector3(-5.3, 1.7, -1.6), metal_mat))
	root.add_child(DemoRoomAssets.create_solid_box("EvidencePartitionEast", Vector3(5.0, 3.4, 0.3), Vector3(5.3, 1.7, -1.6), metal_mat))

	# 3) Pontos visuais das 3 rotas + Sala de Evidências (Gaveta de Apreensões).
	root.add_child(DemoRoomAssets.create_solid_box("StealthWindowSill", Vector3(0.6, 1.0, 1.8), Vector3(-7.4, 0.5, -0.2), metal_mat))
	root.add_child(DemoRoomAssets.create_solid_box("BackDoorFrameProp", Vector3(0.5, 2.2, 1.4), Vector3(7.45, 1.1, -0.2), metal_mat))
	root.add_child(DemoRoomAssets.create_solid_box("EvidenceLockerProp", Vector3(2.8, 1.5, 0.9), Vector3(0.0, 0.75, -5.0), metal_mat))
	root.add_child(DemoRoomAssets.create_solid_box("EvidenceTable", Vector3(1.8, 0.85, 0.9), Vector3(-3.8, 0.425, -4.4), desk_mat))

	# 4) Porta de saída InteractiveDoor3D (OPEN_INTER -> ashpine_main_street, district_1).
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "Doors"
	root.add_child(doors_root)

	var door_exit: InteractiveDoor3D = InteractiveDoor3D.new()
	door_exit.position = Vector3(0.0, 0.0, 5.78)
	door_exit.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	door_exit.configure({
		"door_id": "door_precinct_exit",
		"display_name": "Saída — Rua Principal (Distrito 1)",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"target_scene_id": "ashpine_main_street",
		"target_spawn_position": Vector3(5.8, 0.2, -11.5),
		"target_spawn_yaw": PI * 0.5,
		"target_district_id": "district_1",
		"door_style": "metal",
		"has_sconce": true,
		"open_sfx_id": "door_unlock_key",
	})
	doors_root.add_child(door_exit)

	# 5) 3 bolsões SpotLight3D frios/âmbar (Recepção, Corredor Lateral, Sala de Evidências).
	root.add_child(DemoRoomAssets.create_spot_pocket("PrecinctSpotReception", Vector3(0.0, 3.2, 1.5), Vector3(-86.0, 0.0, 0.0), Color("#D4C29A"), 3.8, 11.0, 58.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("PrecinctSpotStealth", Vector3(-5.8, 3.1, -0.2), Vector3(-84.0, 0.0, 0.0), Color("#8FA8B8"), 2.8, 9.0, 52.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("PrecinctSpotEvidence", Vector3(0.0, 3.2, -4.2), Vector3(-88.0, 0.0, 0.0), Color("#C9B484"), 3.6, 10.5, 58.0))

	# 6) Único WorldEnvironment com AmbientLight baixa (0.22).
	root.add_child(DemoRoomAssets.create_demo_environment(
		Color("#252D32"),
		0.22,
		Color("#0E1316"),
		Color("#1B2328"),
		11.0
	))

	return root
