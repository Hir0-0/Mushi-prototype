class_name InteractionCaster
extends RefCounted

## Raycast de interação curta a partir da câmera do protagonista para detectar objetos investigáveis.
##
## Princípio REA: interpreta colisões 3D uma única vez na fronteira física e ignora
## colisores sem investigable_id válido (consistente com o hardening 40cbc95).
## Usa máscara (1 | INTERACTION_COLLISION_LAYER) para que paredes sólidas na camada 1
## ainda ocluam objetos atrás delas, enquanto alvos investigáveis residem na camada 2.

const DEFAULT_MAX_RANGE: float = 4.5
const RAYCAST_MASK: int = 1 | InvestigableObject3D.INTERACTION_COLLISION_LAYER


## Dispara um raio curto a partir do centro da Camera3D na direção em que o jogador olha.
static func cast_from_camera(
	camera: Camera3D,
	max_range: float = DEFAULT_MAX_RANGE,
	exclude_rids: Array[RID] = []
) -> Dictionary:
	if camera == null or not camera.is_inside_tree():
		return _empty_result()

	var world_3d: World3D = camera.get_world_3d()
	if world_3d == null:
		return _empty_result()

	var origin: Vector3 = camera.global_position
	var forward: Vector3 = -camera.global_transform.basis.z.normalized()
	return cast_ray(world_3d, origin, forward, max_range, exclude_rids)


## Dispara um raio 3D e verifica se o primeiro corpo atingido é um InvestigableObject3D válido.
static func cast_ray(
	world_3d: World3D,
	origin: Vector3,
	direction: Vector3,
	max_range: float = DEFAULT_MAX_RANGE,
	exclude_rids: Array[RID] = []
) -> Dictionary:
	if world_3d == null or direction.length_squared() <= 0.00001:
		return _empty_result()

	var space_state: PhysicsDirectSpaceState3D = world_3d.direct_space_state
	if space_state == null:
		return _empty_result()

	var target: Vector3 = origin + direction.normalized() * maxf(0.1, max_range)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, target)
	query.collision_mask = RAYCAST_MASK
	query.exclude = exclude_rids
	query.collide_with_bodies = true
	query.collide_with_areas = false

	var hit: Dictionary = space_state.intersect_ray(query)
	if hit.is_empty():
		return _empty_result()

	var collider_variant: Variant = hit.get("collider", null)
	if not (collider_variant is Object):
		return _empty_result()

	var collider: Object = collider_variant as Object
	var hit_pos: Vector3 = hit.get("position", origin) as Vector3
	var dist: float = origin.distance_to(hit_pos)

	# Suporte aditivo a InteractiveDoor3D (Demo MVP — Frente A, Issue #9).
	if collider.has_meta("door_id"):
		var d_id: String = str(collider.get_meta("door_id", ""))
		if not d_id.is_empty():
			return {
				"hit": true,
				"investigable_id": "",
				"door_id": d_id,
				"door_state": int(collider.get_meta("door_state", 0)),
				"display_name": str(collider.get_meta("display_name", d_id)),
				"interaction_kind": "door",
				"custom_action": "",
				"clue_id": "",
				"distance": dist,
			}

	if not collider.has_meta("investigable_id"):
		return _empty_result()

	var inv_id: String = str(collider.get_meta("investigable_id", ""))
	if inv_id.is_empty():
		return _empty_result()

	return {
		"hit": true,
		"investigable_id": inv_id,
		"door_id": "",
		"door_state": -1,
		"display_name": str(collider.get_meta("display_name", inv_id)),
		"interaction_kind": str(collider.get_meta("interaction_kind", "clue")),
		# Causa raiz (fix): propaga custom_action do InvestigableObject3D para GameHUD selecionar o ícone correto do retículo.
		"custom_action": str(collider.get_meta("custom_action", "")),
		"clue_id": str(collider.get_meta("clue_id", "")),
		"distance": dist,
	}


static func _empty_result() -> Dictionary:
	return {
		"hit": false,
		"investigable_id": "",
		"door_id": "",
		"door_state": -1,
		"display_name": "",
		"interaction_kind": "",
		"custom_action": "",
		"clue_id": "",
		"distance": 0.0,
	}
