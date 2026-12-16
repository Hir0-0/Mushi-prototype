class_name InteractiveDoor3D
extends Node3D

## Porta arquitetônica 3D interativa construída 100% via código (Demo MVP — Frente A, Issue #9).
##
## Anatomia (DEMO_MVP_ARCHITECTURE_AND_ROOMS.md §2):
## - Batente/moldura recuada de 0.25m de profundidade × 1.3m de largura × 2.3m de altura.
## - Folha central usando env_door_wood_analog.png ou env_door_metal_coop.png com TEXTURE_FILTER_NEAREST.
## - Maçaneta/barra metálica e arandela âmbar opcional.
## - ZERO Label3D flutuante no espaço 3D (prompt apenas no retículo ao mirar com [E]).
## - Colisão na camada 2 (InteractionCaster), desativável durante combate/diálogo/modais (Ajuste 4).

enum DoorState {
	OPEN_INTRA = 0,
	OPEN_INTER = 1,
	LOCKED_KEY = 2,
	LOCKED_MIASMA = 3,
	LOCKED_CLOSED = 4,
}

const FRAME_WIDTH: float = 1.3
const FRAME_HEIGHT: float = 2.3
const FRAME_DEPTH: float = 0.25
const JAMB_THICKNESS: float = 0.14
const LEAF_THICKNESS: float = 0.08

const YOHAKU_INTRA_SECONDS: float = 0.35
const YOHAKU_INTER_SECONDS: float = 0.45
const MIASMA_SANITY_PENALTY: int = -5

var door_id: String = ""
var display_name: String = "Porta"
var door_state: int = DoorState.OPEN_INTRA
var unlocked_state: int = DoorState.OPEN_INTRA
var target_scene_id: String = ""
var target_spawn_position: Vector3 = Vector3(0.0, 0.1, 2.0)
var target_spawn_yaw: float = 0.0
var target_district_id: String = ""
var required_key_id: String = ""
var required_deduction_id: String = ""
var unlock_flag_id: String = ""
var door_style: String = "wood" # "wood" ou "metal"
var has_sconce: bool = false
var action_kind: String = "transition" # "transition", "rest_motel", "day_only_shop", "demo_ending_barrier"
var locked_message: String = "A porta está trancada."
var miasma_message: String = "A parede de esporos queima os pulmões (-5 Sanidade). Você precisa de um filtro."
var open_sfx_id: String = "door_bar_bell"

var _hitbox: StaticBody3D = null
var _leaf_mesh: MeshInstance3D = null
var _sconce_light: SpotLight3D = null
var _rig_built: bool = false
var _interaction_enabled: bool = true


func _ready() -> void:
	ensure_rig_built()
	_sync_state()


## Configura a porta a partir de um dicionário estruturado e reconstrói propriedades visuais.
func configure(config: Dictionary) -> void:
	door_id = str(config.get("door_id", ""))
	display_name = str(config.get("display_name", "Porta"))
	door_state = int(config.get("door_state", DoorState.OPEN_INTRA))
	unlocked_state = int(config.get("unlocked_state", DoorState.OPEN_INTRA))
	target_scene_id = str(config.get("target_scene_id", ""))
	if config.has("target_spawn_position") and config["target_spawn_position"] is Vector3:
		target_spawn_position = config["target_spawn_position"] as Vector3
	target_spawn_yaw = float(config.get("target_spawn_yaw", 0.0))
	target_district_id = str(config.get("target_district_id", ""))
	required_key_id = str(config.get("required_key_id", ""))
	required_deduction_id = str(config.get("required_deduction_id", ""))
	unlock_flag_id = str(config.get("unlock_flag_id", ""))
	door_style = str(config.get("door_style", "wood"))
	has_sconce = bool(config.get("has_sconce", false))
	action_kind = str(config.get("action_kind", "transition"))
	locked_message = str(config.get("locked_message", locked_message))
	miasma_message = str(config.get("miasma_message", miasma_message))
	open_sfx_id = str(config.get("open_sfx_id", open_sfx_id))

	name = "Door_" + (door_id if not door_id.is_empty() else "Unbound")
	ensure_rig_built()
	_apply_leaf_material()
	if _sconce_light != null:
		_sconce_light.visible = has_sconce
	_sync_state()


## Constrói o batente recuado (0.25 × 1.3 × 2.3), folha NEAREST, maçaneta e hitbox (idempotente).
func ensure_rig_built() -> void:
	if _rig_built:
		return

	var frame_mat: StandardMaterial3D = StandardMaterial3D.new()
	frame_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	frame_mat.albedo_color = Color("#2C241E") if door_style == "wood" else Color("#2A2F33")
	frame_mat.roughness = 0.9

	var metal_mat: StandardMaterial3D = StandardMaterial3D.new()
	metal_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	metal_mat.albedo_color = Color("#8F7B58")
	metal_mat.metallic = 0.65
	metal_mat.roughness = 0.4

	# 1) Batente recuado (0.25m profundidade × 1.3m largura × 2.3m altura).
	var half_w: float = FRAME_WIDTH * 0.5
	var left_jamb: MeshInstance3D = DemoRoomAssets.create_visual_box(
		"LeftJamb",
		Vector3(JAMB_THICKNESS, FRAME_HEIGHT, FRAME_DEPTH),
		Vector3(-half_w + JAMB_THICKNESS * 0.5, FRAME_HEIGHT * 0.5, 0.0),
		frame_mat
	)
	add_child(left_jamb)

	var right_jamb: MeshInstance3D = DemoRoomAssets.create_visual_box(
		"RightJamb",
		Vector3(JAMB_THICKNESS, FRAME_HEIGHT, FRAME_DEPTH),
		Vector3(half_w - JAMB_THICKNESS * 0.5, FRAME_HEIGHT * 0.5, 0.0),
		frame_mat
	)
	add_child(right_jamb)

	var top_header: MeshInstance3D = DemoRoomAssets.create_visual_box(
		"TopHeader",
		Vector3(FRAME_WIDTH, JAMB_THICKNESS, FRAME_DEPTH),
		Vector3(0.0, FRAME_HEIGHT - JAMB_THICKNESS * 0.5, 0.0),
		frame_mat
	)
	add_child(top_header)

	# 2) Folha central recuada dentro do batente.
	var leaf_w: float = FRAME_WIDTH - JAMB_THICKNESS * 2.0
	var leaf_h: float = FRAME_HEIGHT - JAMB_THICKNESS
	_leaf_mesh = MeshInstance3D.new()
	_leaf_mesh.name = "DoorLeaf"
	var leaf_box: BoxMesh = BoxMesh.new()
	leaf_box.size = Vector3(leaf_w, leaf_h, LEAF_THICKNESS)
	_leaf_mesh.mesh = leaf_box
	_leaf_mesh.position = Vector3(0.0, leaf_h * 0.5, -0.04)
	add_child(_leaf_mesh)

	# 3) Maçaneta / barra metálica diegética (dois lados da folha).
	var handle: MeshInstance3D = DemoRoomAssets.create_visual_box(
		"DoorHandle",
		Vector3(0.14, 0.05, 0.14),
		Vector3(leaf_w * 0.36, 1.02, -0.02),
		metal_mat
	)
	add_child(handle)

	# 4) Arandela âmbar opcional acima do batente.
	_sconce_light = DemoRoomAssets.create_spot_pocket(
		"DoorSconceLight",
		Vector3(0.0, FRAME_HEIGHT + 0.35, 0.45),
		Vector3(-72.0, 0.0, 0.0),
		Color("#D6A060"),
		2.2,
		6.5,
		52.0
	)
	_sconce_light.visible = has_sconce
	add_child(_sconce_light)

	# 5) Hitbox de interação na camada 2 (nunca bloqueia FpsAimCaster na camada 1).
	_hitbox = StaticBody3D.new()
	_hitbox.name = "DoorHitbox"
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = 0
	add_child(_hitbox)

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "DoorCollision"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(FRAME_WIDTH, FRAME_HEIGHT, FRAME_DEPTH + 0.12)
	col.shape = shape
	col.position = Vector3(0.0, FRAME_HEIGHT * 0.5, 0.0)
	_hitbox.add_child(col)

	_rig_built = true
	_apply_leaf_material()


func set_door_state(new_state: int) -> void:
	door_state = new_state
	ensure_rig_built()
	_apply_leaf_material()
	_sync_state()


func get_door_state() -> int:
	return door_state


## Ativa ou desativa a detecção por raycast (Ajuste 4: desligado durante combate/VICTORY/DEFEAT).
func set_interaction_enabled(enabled: bool) -> void:
	_interaction_enabled = enabled
	ensure_rig_built()
	_sync_state()


func is_interaction_enabled() -> bool:
	return _interaction_enabled


## Retorna o tempo de corte preto yohaku (0.35s intra-distrito / 0.45s inter-distrito).
func get_fade_duration() -> float:
	if door_state == DoorState.OPEN_INTER or unlocked_state == DoorState.OPEN_INTER:
		if door_state == DoorState.OPEN_INTER:
			return YOHAKU_INTER_SECONDS
	return YOHAKU_INTRA_SECONDS


## Retorna o centro geométrico global da porta (útil para testes determinísticos de mira).
func get_world_center() -> Vector3:
	return global_position + Vector3(0.0, FRAME_HEIGHT * 0.5, 0.0)


## Retorna a folha MeshInstance3D para inspeção de material/textura nos testes GUT.
func get_leaf_mesh() -> MeshInstance3D:
	ensure_rig_built()
	return _leaf_mesh


## Avalia o efeito da interação [E] nesta porta de forma determinística e fail-closed.
func evaluate_interaction(
	inventory: InventoryManager,
	player_stats: PlayerStats,
	is_day_period: bool = false,
	journal: InvestigationJournal = null
) -> Dictionary:
	if not _interaction_enabled:
		return {
			"ok": false,
			"action": "disabled",
			"sfx_id": "",
			"message": "",
			"fade_duration": 0.0,
			"sanity_delta": 0,
			"unlocked_now": false,
		}

	# Caso especial (Ajuste 3): Delgado's General Store fechada à noite, interativa durante o dia.
	if action_kind == "day_only_shop":
		if is_day_period:
			return {
				"ok": true,
				"action": "day_shop",
				"sfx_id": "door_bar_bell",
				"message": "Delgado's General Store aberta (Dia): Sam Delgado atende atrás do balcão.",
				"fade_duration": 0.0,
				"sanity_delta": 0,
				"unlocked_now": false,
			}
		return {
			"ok": false,
			"action": "locked_closed",
			"sfx_id": "door_locked_rattle",
			"message": locked_message,
			"fade_duration": 0.0,
			"sanity_delta": 0,
			"unlocked_now": false,
		}

	# Caso especial (Ajuste 2): porta do Pinecrest Motel permite descanso alternativo no Hub.
	if action_kind == "rest_motel":
		return {
			"ok": true,
			"action": "rest_motel",
			"sfx_id": "door_unlock_key",
			"message": "Quarto do Pinecrest Motel disponível para descanso.",
			"fade_duration": YOHAKU_INTRA_SECONDS,
			"sanity_delta": 0,
			"unlocked_now": false,
		}

	match door_state:
		DoorState.OPEN_INTRA:
			return {
				"ok": true,
				"action": "transition",
				"sfx_id": open_sfx_id,
				"message": "",
				"fade_duration": YOHAKU_INTRA_SECONDS,
				"sanity_delta": 0,
				"unlocked_now": false,
			}
		DoorState.OPEN_INTER:
			return {
				"ok": true,
				"action": "transition",
				"sfx_id": open_sfx_id,
				"message": "",
				"fade_duration": YOHAKU_INTER_SECONDS,
				"sanity_delta": 0,
				"unlocked_now": false,
			}
		DoorState.LOCKED_KEY:
			var unlocked_by_deduction: bool = (
				not required_deduction_id.is_empty()
				and journal != null
				and journal.has_deduction(required_deduction_id)
			)
			var unlocked_by_key: bool = (
				not required_key_id.is_empty()
				and inventory != null
				and inventory.has_item(required_key_id, 1)
			)
			if unlocked_by_deduction or unlocked_by_key:
				set_door_state(unlocked_state)
				return {
					"ok": true,
					"action": "unlocked_and_transition",
					"sfx_id": "door_unlock_key",
					"message": "Destrancado: %s." % display_name,
					"fade_duration": get_fade_duration(),
					"sanity_delta": 0,
					"unlocked_now": true,
				}
			return {
				"ok": false,
				"action": "locked_key",
				"sfx_id": "door_locked_rattle",
				"message": locked_message,
				"fade_duration": 0.0,
				"sanity_delta": 0,
				"unlocked_now": false,
			}
		DoorState.LOCKED_MIASMA:
			if player_stats != null:
				player_stats.set_sanity(player_stats.sanity + MIASMA_SANITY_PENALTY)
			return {
				"ok": false,
				"action": "locked_miasma",
				"sfx_id": "door_locked_rattle",
				"message": miasma_message,
				"fade_duration": 0.0,
				"sanity_delta": MIASMA_SANITY_PENALTY,
				"unlocked_now": false,
			}
		_:
			return {
				"ok": false,
				"action": "locked_closed",
				"sfx_id": "door_locked_rattle",
				"message": locked_message,
				"fade_duration": 0.0,
				"sanity_delta": 0,
				"unlocked_now": false,
			}


func _apply_leaf_material() -> void:
	if _leaf_mesh == null:
		return
	var tex_path: String = (
		DemoRoomAssets.ENV_DOOR_METAL_COOP
		if door_style == "metal"
		else DemoRoomAssets.ENV_DOOR_WOOD_ANALOG
	)
	var fallback: Color = Color("#4A5054") if door_style == "metal" else Color("#5A3E2A")
	var tint: Color = Color.WHITE
	var emission: Color = Color.BLACK
	var emission_energy: float = 0.0
	if door_state == DoorState.LOCKED_MIASMA:
		tint = Color("#8EB892")
		emission = Color("#3F8A56")
		emission_energy = 0.75

	_leaf_mesh.material_override = DemoRoomAssets.make_nearest_material(
		tex_path,
		fallback,
		Vector3(1.0, 1.0, 1.0),
		0.86,
		tint,
		emission,
		emission_energy
	)


func _sync_state() -> void:
	if not _rig_built or _hitbox == null:
		return
	var is_bound: bool = not door_id.is_empty()
	var can_hit: bool = is_bound and _interaction_enabled
	_hitbox.collision_layer = InvestigableObject3D.INTERACTION_COLLISION_LAYER if can_hit else 0
	_hitbox.collision_mask = 0
	_hitbox.set_meta("door_id", door_id)
	_hitbox.set_meta("door_state", door_state)
	_hitbox.set_meta("display_name", display_name)
	_hitbox.set_meta("interaction_kind", "door")
	_hitbox.set_meta("target_scene_id", target_scene_id)
