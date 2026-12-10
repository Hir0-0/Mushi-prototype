class_name WorldAtmosphereApplier
extends RefCounted

## Adaptador 3D leve que aplica a Matriz Visual 2×2 (ART_DIRECTION.md §3) à sala ativa.
##
## Ressalva 2 do Diretor/PO:
## - Reutiliza e atualiza o único WorldEnvironment já presente na sala ativa (RoomEnvironment),
##   criando-o apenas se estiver ausente, garantindo ZERO empilhamento de nós e ZERO órfãos.
## - Preserva integralmente colisões, geometria e contratos de TestRoomBuilder e ProceduralRoomBuilder.

const ENV_NODE_NAME: String = "RoomEnvironment"
const LIGHT_NODE_NAME: String = "RoomLight"


## Aplica cores de fundo, luz ambiente, distance fog e luz principal ao nó da sala ativa.
## Retorna um resumo estruturado útil para inspeção e testes GUT headless.
static func apply_to_room(room_node: Node, visual_profile: Dictionary) -> Dictionary:
	if room_node == null or not is_instance_valid(room_node) or visual_profile.is_empty():
		return {"ok": false, "error": "INVALID_ROOM_OR_PROFILE", "world_env_count": 0}

	var world_env: WorldEnvironment = _find_or_reuse_world_environment(room_node)
	var env: Environment = world_env.environment
	if env == null:
		env = Environment.new()
		world_env.environment = env

	env.background_mode = Environment.BG_COLOR
	env.background_color = visual_profile.get("background_color", Color("#4B5259")) as Color
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = visual_profile.get("ambient_color", Color("#787E82")) as Color
	if room_node.has_meta("ambient_energy_override"):
		env.ambient_light_energy = float(room_node.get_meta("ambient_energy_override"))
	else:
		env.ambient_light_energy = float(visual_profile.get("ambient_energy", 0.85))

	# Distance fog retrô (gl_compatibility): ~18m Dia/Normal, ~10m Noite/Normal e Dia/Corrompida, ~6m Noite/Corrompida.
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = visual_profile.get("fog_color", Color("#BCC4C7")) as Color
	env.fog_light_energy = 1.0
	env.fog_depth_begin = float(visual_profile.get("fog_depth_begin", 2.0))
	env.fog_depth_end = float(visual_profile.get("fog_depth_end", 18.0))
	env.fog_density = float(visual_profile.get("fog_density", 0.05))

	var room_light: OmniLight3D = room_node.find_child(LIGHT_NODE_NAME, true, false) as OmniLight3D
	if room_light != null:
		room_light.light_color = visual_profile.get("light_color", Color("#E4E8EA")) as Color
		room_light.light_energy = float(visual_profile.get("light_energy", 1.5))

	var quadrant_id: String = str(visual_profile.get("quadrant_id", "day_normal"))
	_update_bioluminescent_flora(room_node, quadrant_id != "day_normal")

	room_node.set_meta("visual_quadrant", quadrant_id)
	room_node.set_meta("fog_depth_end", env.fog_depth_end)

	return {
		"ok": true,
		"error": "",
		"quadrant_id": quadrant_id,
		"fog_depth_end": env.fog_depth_end,
		"fog_color": env.fog_light_color,
		"world_env_count": count_world_environments(room_node),
	}


static func _update_bioluminescent_flora(room_node: Node, glowing: bool) -> void:
	for child: Node in room_node.find_children("*", "Node3D", true, false):
		if not child.has_meta("night_biolum_flora"):
			continue
		for mesh_node: Node in child.find_children("*", "MeshInstance3D", true, false):
			var mi: MeshInstance3D = mesh_node as MeshInstance3D
			if mi != null and mi.material_override is StandardMaterial3D:
				var mat: StandardMaterial3D = mi.material_override as StandardMaterial3D
				mat.emission_enabled = glowing
				mat.emission_energy_multiplier = 1.15 if glowing else 0.0


## Conta quantos WorldEnvironment existem sob a sala (deve ser sempre <= 1).
static func count_world_environments(room_node: Node) -> int:
	if room_node == null or not is_instance_valid(room_node):
		return 0
	return room_node.find_children("*", "WorldEnvironment", true, false).size()


static func _find_or_reuse_world_environment(room_node: Node) -> WorldEnvironment:
	var existing: Array[Node] = room_node.find_children("*", "WorldEnvironment", true, false)
	if not existing.is_empty():
		return existing[0] as WorldEnvironment

	var created: WorldEnvironment = WorldEnvironment.new()
	created.name = ENV_NODE_NAME
	created.environment = Environment.new()
	room_node.add_child(created)
	return created
