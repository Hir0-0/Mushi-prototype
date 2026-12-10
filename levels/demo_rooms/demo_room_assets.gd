class_name DemoRoomAssets
extends RefCounted

## Utilitário centralizado das 4 salas-âncora da Demo MVP (Frente A — Issue #9).
##
## Garante que TODOS os 11 PNGs de ambiente e 5 sprites billboard de personagem em
## res://assets/final/ sejam carregados com BaseMaterial3D.TEXTURE_FILTER_NEAREST
## (estética PS1/N64 sem blur/mipmaps) e degradação segura caso algum asset falte.

# 11 PNGs finais de ambiente integrados no commit 1572ed7 (assets_manifest.json v2.1.0)
const ENV_ASPHALT_WET: String = "res://assets/final/environment/env_asphalt_wet.png"
const ENV_WOOD_BAR_FLOOR: String = "res://assets/final/environment/env_wood_bar_floor.png"
const ENV_WOOD_BAR_WALL: String = "res://assets/final/environment/env_wood_bar_wall.png"
const ENV_CONCRETE_COOP_FLOOR: String = "res://assets/final/environment/env_concrete_coop_floor.png"
const ENV_CORRUGATED_METAL_WALL: String = "res://assets/final/environment/env_corrugated_metal_wall.png"
const ENV_FOREST_MUD_ROOTS: String = "res://assets/final/environment/env_forest_mud_roots.png"
const ENV_BARK_PINE_MOSS: String = "res://assets/final/environment/env_bark_pine_moss.png"
const ENV_DOOR_WOOD_ANALOG: String = "res://assets/final/environment/env_door_wood_analog.png"
const ENV_DOOR_METAL_COOP: String = "res://assets/final/environment/env_door_metal_coop.png"
const SPR_FERN_SWORD_CROSS: String = "res://assets/final/environment/spr_fern_sword_cross.png"
const SPR_FLORA_NIGHT_BIOLUM: String = "res://assets/final/environment/spr_flora_night_biolum.png"

# 5 PNGs finais de personagens/inimigo billboard integrados no commit 1572ed7
const SPR_MARTHA_BAR: String = "res://assets/final/character/spr_martha_bar.png"
const SPR_CLARA_BAR: String = "res://assets/final/character/spr_clara_bar.png"
const SPR_SHERIFF_GRAVES: String = "res://assets/final/character/spr_sheriff_graves.png"
const SPR_NPC_SAM_STORE: String = "res://assets/final/character/spr_npc_sam_store.png"
const SPR_ENEMY_WORKER_STAGE3: String = "res://assets/final/character/spr_enemy_worker_stage3.png"

const ALL_ENVIRONMENT_TEXTURES: Array[String] = [
	ENV_ASPHALT_WET,
	ENV_WOOD_BAR_FLOOR,
	ENV_WOOD_BAR_WALL,
	ENV_CONCRETE_COOP_FLOOR,
	ENV_CORRUGATED_METAL_WALL,
	ENV_FOREST_MUD_ROOTS,
	ENV_BARK_PINE_MOSS,
	ENV_DOOR_WOOD_ANALOG,
	ENV_DOOR_METAL_COOP,
	SPR_FERN_SWORD_CROSS,
	SPR_FLORA_NIGHT_BIOLUM,
]

const ALL_CHARACTER_TEXTURES: Array[String] = [
	SPR_MARTHA_BAR,
	SPR_CLARA_BAR,
	SPR_SHERIFF_GRAVES,
	SPR_NPC_SAM_STORE,
	SPR_ENEMY_WORKER_STAGE3,
]


## Carrega textura 2D de forma segura via ResourceLoader (nunca gera erro se ausente).
static func load_texture(res_path: String) -> Texture2D:
	if res_path.is_empty() or not ResourceLoader.exists(res_path):
		return null
	return ResourceLoader.load(res_path) as Texture2D


## Cria StandardMaterial3D com TEXTURE_FILTER_NEAREST obrigatório e repetição UV limpa.
static func make_nearest_material(
	tex_path: String,
	fallback_color: Color,
	uv_scale: Vector3 = Vector3.ONE,
	roughness: float = 0.88,
	albedo_tint: Color = Color.WHITE,
	emission_color: Color = Color.BLACK,
	emission_energy: float = 0.0
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.roughness = roughness
	var tex: Texture2D = load_texture(tex_path)
	if tex != null:
		mat.albedo_texture = tex
		mat.albedo_color = albedo_tint
		mat.uv1_scale = uv_scale
	else:
		mat.albedo_color = fallback_color

	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission_color
		mat.emission_energy_multiplier = emission_energy
	return mat


## Cria bloco físico estático (camada 1) com BoxMesh e material NEAREST.
static func create_solid_box(
	node_name: String,
	size: Vector3,
	pos: Vector3,
	material: Material,
	rotation_deg: Vector3 = Vector3.ZERO
) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation_degrees = rotation_deg
	body.collision_layer = 1
	body.collision_mask = 1

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = node_name + "_Collision"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.name = node_name + "_Mesh"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_inst.mesh = mesh
	mesh_inst.material_override = material
	body.add_child(mesh_inst)

	return body


## Cria bloco decorativo (sem colisão) para vigas, fachadas altas e molduras.
static func create_visual_box(
	node_name: String,
	size: Vector3,
	pos: Vector3,
	material: Material,
	rotation_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh_inst: MeshInstance3D = MeshInstance3D.new()
	mesh_inst.name = node_name
	mesh_inst.position = pos
	mesh_inst.rotation_degrees = rotation_deg
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_inst.mesh = mesh
	mesh_inst.material_override = material
	return mesh_inst


## Cria folhagem 2.5D em planos cruzados (X-plane) com cutout alpha e TEXTURE_FILTER_NEAREST.
static func create_foliage_x_plane(
	node_name: String,
	tex_path: String,
	width: float,
	height: float,
	pos: Vector3,
	yaw_deg: float = 0.0,
	is_biolum: bool = false
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	if is_biolum:
		root.set_meta("night_biolum_flora", true)

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.42
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.85

	var tex: Texture2D = load_texture(tex_path)
	if tex != null:
		mat.albedo_texture = tex
		mat.albedo_color = Color.WHITE
	else:
		mat.albedo_color = Color("#4F7953") if not is_biolum else Color("#5CE6A0")

	if is_biolum:
		mat.emission_enabled = true
		mat.emission = Color("#48D99B")
		mat.emission_energy_multiplier = 0.9

	for idx: int in range(2):
		var quad_inst: MeshInstance3D = MeshInstance3D.new()
		quad_inst.name = "LeafPlane_%d" % idx
		var quad: QuadMesh = QuadMesh.new()
		quad.size = Vector2(width, height)
		quad_inst.mesh = quad
		quad_inst.position = Vector3(0.0, height * 0.5, 0.0)
		quad_inst.rotation_degrees = Vector3(0.0, 90.0 * float(idx), 0.0)
		quad_inst.material_override = mat
		root.add_child(quad_inst)

	return root


## Cria bolsão de luz quente/focalizada (SpotLight3D) sem lavar a cena com OmniLight3D branca.
static func create_spot_pocket(
	node_name: String,
	pos: Vector3,
	rotation_deg: Vector3,
	color: Color,
	energy: float,
	spot_range: float,
	spot_angle: float = 48.0
) -> SpotLight3D:
	var spot: SpotLight3D = SpotLight3D.new()
	spot.name = node_name
	spot.position = pos
	spot.rotation_degrees = rotation_deg
	spot.light_color = color
	spot.light_energy = energy
	spot.spot_range = spot_range
	spot.spot_angle = spot_angle
	spot.spot_attenuation = 1.25
	spot.shadow_enabled = false
	return spot


## Cria o único WorldEnvironment da sala Demo com AmbientLight baixa (0.18..0.28).
static func create_demo_environment(
	ambient_color: Color,
	ambient_energy: float,
	bg_color: Color,
	fog_color: Color,
	fog_depth_end: float = 12.0
) -> WorldEnvironment:
	var world_env: WorldEnvironment = WorldEnvironment.new()
	world_env.name = WorldAtmosphereApplier.ENV_NODE_NAME
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg_color
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient_color
	env.ambient_light_energy = ambient_energy
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = fog_color
	env.fog_depth_begin = 1.5
	env.fog_depth_end = fog_depth_end
	world_env.environment = env
	return world_env
