class_name HillsideTrailBuilder
extends RefCounted

## Construtor 3D da Sala-Âncora 4: Trilha da Encosta (Distrito 4 — Ajuste 1).
##
## Alinhado a DEMO_MVP_ARCHITECTURE_AND_ROOMS.md (§4.4), ROOMS/trilha_encosta.md e Ajuste 1:
## - Corredor orgânico de 56m em curva S (z: +28 -> -28) subindo rampa contínua de y = 0.0m até y = +4.0m.
## - Lama e raízes (env_forest_mud_roots.png), troncos de pinheiro (env_bark_pine_moss.png),
##   20+ samambaias X-plane (spr_fern_sword_cross.png), Nurse Log de cobertura tática e
##   flora bioluminescente noturna (spr_flora_night_biolum.png).
## - Barreira de Miasma no topo (+4.0m) como InteractiveDoor3D LOCKED_MIASMA (desfecho da Demo MVP).
## - Bolsões SpotLight3D + AmbientLight baixa (0.18), zero OmniLight3D central e zero Label3D.

const SCENE_ID: String = "hillside_trail"
const DISTRICT_ID: String = "district_4" # Ajuste 1: Distrito 4 = Trilha da Encosta & Cemitério
const SURFACE_TYPE: String = "mud"
const DEFAULT_SPAWN: Vector3 = Vector3(0.0, 0.15, 25.0)

const TRAIL_START_Z: float = 26.0
const TRAIL_END_Z: float = -24.0
const TOTAL_ELEVATION_GAIN: float = 4.0


## Amostra a elevação física Y da trilha em qualquer coordenada Z (0.0m na entrada -> +4.0m no topo).
static func sample_elevation_at_z(z: float) -> float:
	var t: float = clampf((TRAIL_START_Z - z) / (TRAIL_START_Z - TRAIL_END_Z), 0.0, 1.0)
	return t * TOTAL_ELEVATION_GAIN


## Amostra o centro horizontal X da curva em S ao longo do corredor de 56m.
static func sample_center_x_at_z(z: float) -> float:
	var t: float = clampf((TRAIL_START_Z - z) / (TRAIL_START_Z - TRAIL_END_Z), 0.0, 1.0)
	return sin(t * PI * 1.5) * 2.2


static func build_room() -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "HillsideTrail"
	root.set_meta("demo_room", true)
	root.set_meta("scene_id", SCENE_ID)
	root.set_meta("district_id", DISTRICT_ID)
	root.set_meta("surface_type", SURFACE_TYPE)
	root.set_meta("ambient_energy_override", 0.18)
	root.set_meta("ramp_elevation_gain", TOTAL_ELEVATION_GAIN)

	var mud_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_FOREST_MUD_ROOTS,
		Color("#3B3228"),
		Vector3(3.0, 3.0, 1.0),
		0.94
	)
	var embankment_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_FOREST_MUD_ROOTS,
		Color("#2B261E"),
		Vector3(2.0, 2.0, 1.0),
		0.96,
		Color("#7E7A6E")
	)
	var bark_mat: StandardMaterial3D = DemoRoomAssets.make_nearest_material(
		DemoRoomAssets.ENV_BARK_PINE_MOSS,
		Color("#3A3126"),
		Vector3(1.0, 3.0, 1.0),
		0.92
	)

	# 1) Platô inferior de entrada (y = 0.0m, z: +28..+24.5).
	root.add_child(DemoRoomAssets.create_solid_box(
		"TrailLowerLanding",
		Vector3(10.0, 0.4, 4.5),
		Vector3(0.0, -0.2, 26.2),
		mud_mat
	))

	# 2) Rampa caminhável contínua em 5 segmentos suaves de y = 0.0m até y = +4.0m (50m de subida).
	var segment_count: int = 5
	var seg_len_z: float = (TRAIL_START_Z - TRAIL_END_Z) / float(segment_count) # 10m por segmento
	var seg_rise_y: float = TOTAL_ELEVATION_GAIN / float(segment_count) # +0.8m por segmento
	var slope_deg: float = rad_to_deg(atan2(seg_rise_y, seg_len_z))
	var hypotenuse_len: float = sqrt(seg_len_z * seg_len_z + seg_rise_y * seg_rise_y) + 0.35

	for idx: int in range(segment_count):
		var z_mid: float = TRAIL_START_Z - (float(idx) + 0.5) * seg_len_z
		var y_mid: float = (float(idx) + 0.5) * seg_rise_y
		var x_center: float = sample_center_x_at_z(z_mid)
		# Inclinação positiva em X faz a face -Z subir conforme o jogador caminha para o Norte (-Z).
		root.add_child(DemoRoomAssets.create_solid_box(
			"TrailRampSegment_%d" % idx,
			Vector3(10.0, 0.45, hypotenuse_len),
			Vector3(x_center, y_mid - 0.22, z_mid),
			mud_mat,
			Vector3(slope_deg, 0.0, 0.0)
		))
		# Taludes laterais físicos acompanhando a curva em S (impedem saída do corredor).
		root.add_child(DemoRoomAssets.create_solid_box(
			"TrailEmbankmentWest_%d" % idx,
			Vector3(1.8, 5.0, seg_len_z + 1.0),
			Vector3(x_center - 5.4, y_mid + 2.0, z_mid),
			embankment_mat
		))
		root.add_child(DemoRoomAssets.create_solid_box(
			"TrailEmbankmentEast_%d" % idx,
			Vector3(1.8, 5.0, seg_len_z + 1.0),
			Vector3(x_center + 5.4, y_mid + 2.0, z_mid),
			embankment_mat
		))

	# 3) Platô superior da Barreira de Miasma (y = +4.0m, z: -24..-28).
	var top_x: float = sample_center_x_at_z(TRAIL_END_Z)
	root.add_child(DemoRoomAssets.create_solid_box(
		"TrailUpperPlateau",
		Vector3(10.0, 0.4, 5.0),
		Vector3(top_x, TOTAL_ELEVATION_GAIN - 0.2, -26.0),
		mud_mat
	))
	root.add_child(DemoRoomAssets.create_solid_box(
		"TrailBackstopNorth",
		Vector3(12.0, 5.0, 0.6),
		Vector3(top_x, TOTAL_ELEVATION_GAIN + 2.5, -28.4),
		embankment_mat
	))
	root.add_child(DemoRoomAssets.create_solid_box(
		"TrailBackstopSouth",
		Vector3(12.0, 5.0, 0.6),
		Vector3(0.0, 2.5, 28.4),
		embankment_mat
	))

	# 4) Nurse Log (tronco caído de cobertura tática no meio da trilha, ~z = 2.0).
	var log_z: float = 2.0
	var log_y: float = sample_elevation_at_z(log_z)
	var log_x: float = sample_center_x_at_z(log_z)
	root.add_child(DemoRoomAssets.create_solid_box(
		"NurseLogCover",
		Vector3(3.4, 1.05, 0.9),
		Vector3(log_x - 1.2, log_y + 0.5, log_z),
		bark_mat,
		Vector3(0.0, 14.0, 0.0)
	))

	# 5) 14 troncos low-poly de pinheiro (env_bark_pine_moss.png) ao longo dos taludes.
	for p_idx: int in range(14):
		var z_tree: float = 22.0 - float(p_idx) * 3.4
		var side: float = -1.0 if p_idx % 2 == 0 else 1.0
		var x_tree: float = sample_center_x_at_z(z_tree) + side * (3.7 + float(p_idx % 3) * 0.35)
		var y_tree: float = sample_elevation_at_z(z_tree)
		root.add_child(DemoRoomAssets.create_solid_box(
			"PineTrunk_%d" % p_idx,
			Vector3(0.62, 6.2, 0.62),
			Vector3(x_tree, y_tree + 3.0, z_tree),
			bark_mat
		))

	# 6) 20 samambaias X-plane (spr_fern_sword_cross.png) + 6 floras bioluminescentes (spr_flora_night_biolum.png).
	for f_idx: int in range(20):
		var z_fern: float = 23.0 - float(f_idx) * 2.35
		var side_f: float = -1.0 if f_idx % 2 == 0 else 1.0
		var x_fern: float = sample_center_x_at_z(z_fern) + side_f * (2.6 + float(f_idx % 3) * 0.45)
		var y_fern: float = sample_elevation_at_z(z_fern)
		root.add_child(DemoRoomAssets.create_foliage_x_plane(
			"TrailFern_%d" % f_idx,
			DemoRoomAssets.SPR_FERN_SWORD_CROSS,
			1.15,
			0.95,
			Vector3(x_fern, y_fern, z_fern),
			float(f_idx) * 29.0,
			false
		))

	for b_idx: int in range(6):
		var z_bio: float = 14.0 - float(b_idx) * 7.2
		var side_b: float = 1.0 if b_idx % 2 == 0 else -1.0
		var x_bio: float = sample_center_x_at_z(z_bio) + side_b * 2.3
		var y_bio: float = sample_elevation_at_z(z_bio)
		root.add_child(DemoRoomAssets.create_foliage_x_plane(
			"NightBiolumFlora_%d" % b_idx,
			DemoRoomAssets.SPR_FLORA_NIGHT_BIOLUM,
			0.85,
			0.85,
			Vector3(x_bio, y_bio, z_bio),
			float(b_idx) * 43.0,
			true
		))

	# 7) Portas InteractiveDoor3D: Retorno ao Hub + Barreira de Miasma no topo (+4.0m).
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "Doors"
	root.add_child(doors_root)

	var door_return: InteractiveDoor3D = InteractiveDoor3D.new()
	door_return.position = Vector3(0.0, 0.0, 27.6)
	door_return.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	door_return.configure({
		"door_id": "door_trail_return",
		"display_name": "Retorno — Rua Principal (Distrito 1)",
		"door_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"unlocked_state": InteractiveDoor3D.DoorState.OPEN_INTER,
		"target_scene_id": "ashpine_main_street",
		"target_spawn_position": Vector3(5.8, 0.2, -15.5),
		"target_spawn_yaw": PI * 0.5,
		"target_district_id": "district_1",
		"door_style": "wood",
		"has_sconce": true,
		"open_sfx_id": "door_unlock_key",
	})
	doors_root.add_child(door_return)

	var door_miasma: InteractiveDoor3D = InteractiveDoor3D.new()
	door_miasma.position = Vector3(top_x, TOTAL_ELEVATION_GAIN, -26.4)
	door_miasma.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	door_miasma.configure({
		"door_id": "door_miasma_barrier",
		"display_name": "Barreira de Miasma (Topo da Encosta)",
		"door_state": InteractiveDoor3D.DoorState.LOCKED_MIASMA,
		"action_kind": "demo_ending_barrier",
		"door_style": "metal",
		"has_sconce": false,
		"miasma_message": "A Barreira de Miasma queima seus pulmões (-5 Sanidade) e empurra você de volta. Sem um filtro respiratório sintetizado, o caminho além do Ato 1 está selado.",
	})
	doors_root.add_child(door_miasma)

	# 8) 4 bolsões SpotLight3D guiando a leitura do corredor sem lavar a floresta.
	root.add_child(DemoRoomAssets.create_spot_pocket("TrailSpotEntry", Vector3(0.0, 4.6, 23.0), Vector3(-76.0, 0.0, 0.0), Color("#C9A16B"), 3.4, 14.0, 54.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("TrailSpotNurseLog", Vector3(log_x, log_y + 4.8, log_z + 1.5), Vector3(-78.0, 0.0, 0.0), Color("#B89668"), 3.2, 14.0, 52.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("TrailSpotUpperSlope", Vector3(sample_center_x_at_z(-12.0), sample_elevation_at_z(-12.0) + 4.6, -12.0), Vector3(-78.0, 0.0, 0.0), Color("#85A894"), 3.0, 13.0, 52.0))
	root.add_child(DemoRoomAssets.create_spot_pocket("TrailSpotMiasma", Vector3(top_x, TOTAL_ELEVATION_GAIN + 4.2, -24.6), Vector3(-74.0, 0.0, 0.0), Color("#63C982"), 4.0, 12.0, 56.0))

	# 9) Único WorldEnvironment com AmbientLight baixa (0.18).
	root.add_child(DemoRoomAssets.create_demo_environment(
		Color("#1D2824"),
		0.18,
		Color("#0A100E"),
		Color("#1B2822"),
		10.0
	))

	return root
