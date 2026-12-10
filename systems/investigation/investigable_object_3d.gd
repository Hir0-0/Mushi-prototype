class_name InvestigableObject3D
extends Node3D

## Objeto ou NPC 3D investigável (placeholder construído 100% via código — Ciclo 3).
##
## Isolamento físico (ressalva do Diretor/PO + hardening 40cbc95):
## - Usa collision_layer própria (bit 2) com collision_mask = 0, não bloqueando o movimento
##   do PlayerController (camada 1).
## - Inicia com colisões desativadas quando sem vínculo (investigable_id vazio).
## - Pode ter sua colisão desligada em combate via set_interaction_enabled(false) para
##   nunca obstruir o raycast de FpsAimCaster.

const INTERACTION_COLLISION_LAYER: int = 2
const DEFAULT_BOX_SIZE: Vector3 = Vector3(0.7, 0.7, 0.7)

var investigable_id: String = ""
var display_name: String = ""
var interaction_kind: String = "clue" # "clue", "dialogue", "loot", "action" ou "pickup"
var clue_id: String = ""
var passive_skill_id: String = ""
var passive_difficulty: int = 8
var passive_note: String = ""
var object_color: Color = Color(0.24, 0.62, 0.72)
var object_size: Vector3 = DEFAULT_BOX_SIZE
var show_floating_label: bool = true
var billboard_texture_path: String = ""
var billboard_height: float = 1.75
var dialogue_id: String = ""
var custom_action: String = ""
var pickup_item_id: String = ""
var pickup_quantity: int = 1
var hide_visual_mesh: bool = false

var _hitbox: StaticBody3D = null
var _mesh_instance: MeshInstance3D = null
var _sprite_3d: Sprite3D = null
var _label_3d: Label3D = null
var _rig_built: bool = false
var _interaction_enabled: bool = true


func _ready() -> void:
	ensure_rig_built()
	_sync_state()


## Configura o objeto investigável com metadados, aparência e vínculo de pista/diálogo.
func configure(config: Dictionary) -> void:
	investigable_id = str(config.get("investigable_id", ""))
	display_name = str(config.get("display_name", "Objeto"))
	interaction_kind = str(config.get("interaction_kind", "clue"))
	clue_id = str(config.get("clue_id", ""))
	passive_skill_id = str(config.get("passive_skill_id", ""))
	passive_difficulty = int(config.get("passive_difficulty", 8))
	passive_note = str(config.get("passive_note", ""))
	show_floating_label = bool(config.get("show_floating_label", true))
	billboard_texture_path = str(config.get("billboard_texture_path", ""))
	billboard_height = float(config.get("billboard_height", 1.75))
	dialogue_id = str(config.get("dialogue_id", ""))
	custom_action = str(config.get("custom_action", ""))
	pickup_item_id = str(config.get("pickup_item_id", ""))
	pickup_quantity = int(config.get("pickup_quantity", 1))
	hide_visual_mesh = bool(config.get("hide_visual_mesh", false))
	if config.has("color") and config["color"] is Color:
		object_color = config["color"] as Color
	if config.has("size") and config["size"] is Vector3:
		object_size = config["size"] as Vector3

	name = "Investigable_" + (investigable_id if not investigable_id.is_empty() else "Unbound")
	ensure_rig_built()
	_apply_visual_properties()
	_sync_state()


## Constrói a malha, colisão e rótulo 3D via código (idempotente).
func ensure_rig_built() -> void:
	if _rig_built:
		return

	_hitbox = StaticBody3D.new()
	_hitbox.name = "InvestigableHitbox"
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = 0
	add_child(_hitbox)

	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.name = "InvestigableCollision"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = object_size
	collision.shape = shape
	collision.position = Vector3(0.0, object_size.y * 0.5, 0.0)
	_hitbox.add_child(collision)

	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "InvestigableMesh"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = object_size
	_mesh_instance.mesh = mesh
	_mesh_instance.position = Vector3(0.0, object_size.y * 0.5, 0.0)
	_hitbox.add_child(_mesh_instance)

	if show_floating_label:
		_create_label_3d()

	_rig_built = true
	_apply_visual_properties()


## Ativa ou desativa a detecção por raycast (usado para isolar completamente durante combate).
func set_interaction_enabled(enabled: bool) -> void:
	_interaction_enabled = enabled
	ensure_rig_built()
	_sync_state()


## Retorna o centro geométrico global do objeto (útil para testes determinísticos de mira).
func get_world_center() -> Vector3:
	return global_position + Vector3(0.0, object_size.y * 0.5, 0.0)


## Retorna o Sprite3D billboard quando configurado (útil para inspeção nos testes GUT).
func get_billboard_sprite() -> Sprite3D:
	return _sprite_3d


func _create_label_3d() -> void:
	if _label_3d != null and is_instance_valid(_label_3d):
		return
	_label_3d = Label3D.new()
	_label_3d.name = "InvestigableLabel3D"
	_label_3d.position = Vector3(0.0, object_size.y + 0.35, 0.0)
	_label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label_3d.font_size = 24
	_label_3d.outline_size = 6
	add_child(_label_3d)


func _apply_visual_properties() -> void:
	if not _rig_built:
		return

	var col_node: CollisionShape3D = _hitbox.get_node_or_null("InvestigableCollision") as CollisionShape3D
	if col_node != null and col_node.shape is BoxShape3D:
		(col_node.shape as BoxShape3D).size = object_size
		col_node.position = Vector3(0.0, object_size.y * 0.5, 0.0)

	# Suporte a sprite billboard real 2.5D com TEXTURE_FILTER_NEAREST (Demo MVP — Frente A).
	var tex: Texture2D = DemoRoomAssets.load_texture(billboard_texture_path) if not billboard_texture_path.is_empty() else null
	if tex != null:
		if _sprite_3d == null or not is_instance_valid(_sprite_3d):
			_sprite_3d = Sprite3D.new()
			_sprite_3d.name = "InvestigableSprite3D"
			add_child(_sprite_3d)
		_sprite_3d.texture = tex
		_sprite_3d.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		_sprite_3d.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		_sprite_3d.shaded = true
		_sprite_3d.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		var tex_h: float = maxf(1.0, float(tex.get_height()))
		_sprite_3d.pixel_size = billboard_height / tex_h
		_sprite_3d.position = Vector3(0.0, billboard_height * 0.5, 0.0)
		_sprite_3d.visible = true
		if _mesh_instance != null:
			_mesh_instance.visible = false
	else:
		if _sprite_3d != null and is_instance_valid(_sprite_3d):
			_sprite_3d.visible = false
		if _mesh_instance != null and _mesh_instance.mesh is BoxMesh:
			_mesh_instance.visible = not hide_visual_mesh
			(_mesh_instance.mesh as BoxMesh).size = object_size
			_mesh_instance.position = Vector3(0.0, object_size.y * 0.5, 0.0)
			var mat: StandardMaterial3D = StandardMaterial3D.new()
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			mat.albedo_color = object_color
			mat.roughness = 0.65
			mat.emission_enabled = true
			mat.emission = object_color * 0.25
			_mesh_instance.material_override = mat

	if show_floating_label:
		_create_label_3d()
		_label_3d.position = Vector3(0.0, object_size.y + 0.35, 0.0)
		# Causa raiz (fix): baús com interaction_kind == "loot" caíam no fallback "[PISTA] ".
		var prefix: String = "[PISTA] "
		if interaction_kind == "dialogue":
			prefix = "[NPC] "
		elif interaction_kind == "loot":
			prefix = "[LOOT] "
		_label_3d.text = prefix + display_name
	elif _label_3d != null and is_instance_valid(_label_3d):
		remove_child(_label_3d)
		_label_3d.queue_free()
		_label_3d = null


func _sync_state() -> void:
	if not _rig_built:
		return

	var is_bound: bool = not investigable_id.is_empty()
	var can_hit: bool = is_bound and _interaction_enabled
	_hitbox.collision_layer = INTERACTION_COLLISION_LAYER if can_hit else 0
	_hitbox.collision_mask = 0
	_hitbox.set_meta("investigable_id", investigable_id)
	_hitbox.set_meta("display_name", display_name)
	_hitbox.set_meta("interaction_kind", interaction_kind)
	_hitbox.set_meta("clue_id", clue_id)
