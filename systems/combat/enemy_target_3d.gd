class_name EnemyTarget3D
extends Node3D

## Representação 3D de um infectado em combate tempo real Sulfur (Issue #10).
##
## Regras UI_UX_SPEC v2.0 + ART_DIRECTION v2:
## - ZERO Label3D flutuando no espaço 3D (leitura ocorre no retículo central).
## - Duas hitboxes StaticBody3D independentes (BodyHitbox e WeakPointHitbox) na camada 1.
## - Sincroniza posição espacial com CombatEnemy.world_position e exibe feedback visual
##   de gore (#6B1D24), telegrafia de WINDUP e estado STUNNED no sprite billboard.

const BODY_SIZE: Vector3 = Vector3(0.85, 1.35, 0.55)
const BODY_CENTER_Y: float = 0.675
const WEAK_POINT_SIZE: Vector3 = Vector3(0.42, 0.42, 0.42)
const WEAK_POINT_CENTER_Y: float = 1.62

var enemy_id: String = ""
var body_color: Color = Color(0.28, 0.38, 0.30)
var weak_point_color: Color = Color(1.0, 0.52, 0.14)

var _enemy_data: CombatEnemy = null
var _body_hitbox: StaticBody3D = null
var _weak_point_hitbox: StaticBody3D = null
var _body_material: StandardMaterial3D = null
var _billboard_sprite: Sprite3D = null
var _rig_built: bool = false


func _ready() -> void:
	ensure_rig_built()
	sync_from_enemy()


## Vincula este alvo 3D ao modelo de domínio CombatEnemy correspondente.
func bind_enemy(enemy: CombatEnemy, custom_body_color: Color = Color(0.28, 0.38, 0.30)) -> void:
	_enemy_data = enemy
	enemy_id = enemy.enemy_id if enemy != null else ""
	body_color = custom_body_color
	name = "EnemyTarget_" + (enemy_id if not enemy_id.is_empty() else "Stub")
	ensure_rig_built()
	if _body_material != null:
		_body_material.albedo_color = body_color
	_apply_metadata()
	sync_from_enemy()


## Configura visualização 2.5D billboard (ex.: spr_enemy_worker_stage3.png) com TEXTURE_FILTER_NEAREST,
## preservando intactas as hitboxes BodyHitbox e WeakPointHitbox na camada 1.
func configure_billboard(texture_path: String, sprite_height: float = 1.95, _hide_label: bool = true) -> void:
	ensure_rig_built()
	var tex: Texture2D = DemoRoomAssets.load_texture(texture_path)
	if tex != null:
		if _billboard_sprite == null or not is_instance_valid(_billboard_sprite):
			_billboard_sprite = Sprite3D.new()
			_billboard_sprite.name = "EnemyBillboardSprite3D"
			add_child(_billboard_sprite)
		_billboard_sprite.texture = tex
		_billboard_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_billboard_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		_billboard_sprite.shaded = true
		_billboard_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		var tex_h: float = maxf(1.0, float(tex.get_height()))
		_billboard_sprite.pixel_size = sprite_height / tex_h
		_billboard_sprite.position = Vector3(0.0, sprite_height * 0.5, 0.0)
		_billboard_sprite.visible = true

		# Oculta as caixas visuais placeholder mantendo os CollisionShape3D ativos para FpsAimCaster.
		var body_mesh: Node = _body_hitbox.get_node_or_null("BodyHitboxMesh")
		if body_mesh is Node3D:
			(body_mesh as Node3D).visible = false
		var weak_mesh: Node = _weak_point_hitbox.get_node_or_null("WeakPointHitboxMesh")
		if weak_mesh is Node3D:
			(weak_mesh as Node3D).visible = false


func get_billboard_sprite() -> Sprite3D:
	return _billboard_sprite


## Constrói malhas e hitboxes via código (idempotente; ZERO Label3D).
func ensure_rig_built() -> void:
	if _rig_built:
		return

	_body_material = StandardMaterial3D.new()
	_body_material.albedo_color = body_color
	_body_material.roughness = 0.8

	_body_hitbox = _create_hitbox_part(
		"BodyHitbox",
		BODY_SIZE,
		Vector3(0.0, BODY_CENTER_Y, 0.0),
		_body_material,
		false
	)
	add_child(_body_hitbox)

	var weak_mat: StandardMaterial3D = StandardMaterial3D.new()
	weak_mat.albedo_color = weak_point_color
	weak_mat.emission_enabled = true
	weak_mat.emission = weak_point_color
	weak_mat.emission_energy_multiplier = 1.4
	weak_mat.roughness = 0.35

	_weak_point_hitbox = _create_hitbox_part(
		"WeakPointHitbox",
		WEAK_POINT_SIZE,
		Vector3(0.0, WEAK_POINT_CENTER_Y, 0.0),
		weak_mat,
		true
	)
	add_child(_weak_point_hitbox)

	_rig_built = true
	_apply_metadata()


## Atualiza visibilidade, posição 3D, colisão e feedback visual (gore #6B1D24 / WINDUP / STUNNED).
func sync_from_enemy(sync_position: bool = false) -> void:
	ensure_rig_built()
	if _enemy_data == null:
		visible = false
		_body_hitbox.collision_layer = 0
		_body_hitbox.collision_mask = 0
		_weak_point_hitbox.collision_layer = 0
		_weak_point_hitbox.collision_mask = 0
		return

	var alive: bool = _enemy_data.is_alive()
	visible = alive
	var layer_bits: int = 1 if alive else 0
	_body_hitbox.collision_layer = layer_bits
	_body_hitbox.collision_mask = layer_bits
	_weak_point_hitbox.collision_layer = layer_bits
	_weak_point_hitbox.collision_mask = layer_bits

	if sync_position and alive and is_inside_tree():
		global_position = Vector3(_enemy_data.world_position.x, global_position.y, _enemy_data.world_position.z)

	# Feedback diegético no sprite/material (gore #6B1D24, telegrafia WINDUP âmbar, STUNNED esverdeado).
	var tint: Color = Color.WHITE
	if _enemy_data.gore_flash_timer > 0.0:
		tint = Color("#6B1D24").lightened(0.35)
	elif _enemy_data.is_stunned():
		tint = Color("#9ED9B6")
	elif _enemy_data.is_winding_up():
		tint = Color("#E09F3E")

	if _billboard_sprite != null and is_instance_valid(_billboard_sprite):
		_billboard_sprite.modulate = tint
	elif _body_material != null:
		_body_material.albedo_color = body_color.lerp(tint, 0.55) if tint != Color.WHITE else body_color


func get_body_world_center() -> Vector3:
	return global_position + Vector3(0.0, BODY_CENTER_Y, 0.0)


func get_weak_point_world_center() -> Vector3:
	return global_position + Vector3(0.0, WEAK_POINT_CENTER_Y, 0.0)


func _apply_metadata() -> void:
	if _body_hitbox != null:
		_body_hitbox.set_meta("enemy_id", enemy_id)
		_body_hitbox.set_meta("is_weak_point", false)
	if _weak_point_hitbox != null:
		_weak_point_hitbox.set_meta("enemy_id", enemy_id)
		_weak_point_hitbox.set_meta("is_weak_point", true)


func _create_hitbox_part(
	part_name: String,
	size: Vector3,
	pos: Vector3,
	material: Material,
	is_weak: bool
) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = part_name
	body.position = pos
	body.set_meta("enemy_id", enemy_id)
	body.set_meta("is_weak_point", is_weak)

	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = part_name + "Collision"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = part_name + "Mesh"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	return body
