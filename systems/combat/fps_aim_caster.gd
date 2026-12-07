class_name FpsAimCaster
extends RefCounted

## Responsável pelo raycast de mira FPS a partir da câmera do protagonista (Ciclo 2).
##
## Princípio REA: interpreta colisões 3D uma única vez na fronteira física e entrega um
## resultado estruturado { hit, enemy_id, is_weak_point, hit_position, distance } para
## CombatManager e CombatHUD, sem acoplar o PlayerController ao sistema de combate.

const DEFAULT_MAX_RANGE: float = 40.0


## Dispara um raio reto a partir do centro da Camera3D na direção em que o jogador olha (-Z local).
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


## Dispara um raio 3D genérico no espaço físico e verifica se atingiu uma hitbox de EnemyTarget3D.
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
	if not collider.has_meta("enemy_id"):
		return _empty_result()

	# Causa raiz (fix): rejeita metadado enemy_id vazio para não reportar hit inválido na mira FPS.
	var enemy_id: String = str(collider.get_meta("enemy_id"))
	if enemy_id.is_empty():
		return _empty_result()

	var hit_pos: Vector3 = hit.get("position", origin) as Vector3
	return {
		"hit": true,
		"enemy_id": enemy_id,
		"is_weak_point": bool(collider.get_meta("is_weak_point", false)),
		"hit_position": hit_pos,
		"distance": origin.distance_to(hit_pos),
	}


static func _empty_result() -> Dictionary:
	return {
		"hit": false,
		"enemy_id": "",
		"is_weak_point": false,
		"hit_position": Vector3.ZERO,
		"distance": 0.0,
	}
