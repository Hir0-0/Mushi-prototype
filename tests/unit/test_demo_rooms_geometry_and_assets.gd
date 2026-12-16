extends GutTest

## Testes unitários de geometria, iluminação, assets finais e conformidade PS1/N64 das 4 salas-âncora (Issue #9):
## - Todos os 11 PNGs de ambiente + 5 PNGs billboard de personagem existem em res://assets/final/.
## - Todos os materiais com textura nas 4 salas usam TEXTURE_FILTER_NEAREST.
## - Zero OmniLight3D branca central, presença de SpotLight3D âmbar, AmbientLight <= 0.30,
##   exatamente 1 WorldEnvironment reutilizado após WorldAtmosphereApplier e 0 Label3D flutuantes.
## - Ajuste 1: HillsideTrail mapeada para district_4 com rampa contínua de +4.0m.
## - Ajuste 3: MainStreet com as 4 fachadas oficiais (Pinecrest Motel, Rusty Lantern, Delgado's, Posto Médico).


func test_all_16_demo_mvp_final_png_assets_exist_on_disk() -> void:
	for env_path: String in DemoRoomAssets.ALL_ENVIRONMENT_TEXTURES:
		assert_true(ResourceLoader.exists(env_path), "Asset de ambiente ausente: %s" % env_path)
	for char_path: String in DemoRoomAssets.ALL_CHARACTER_TEXTURES:
		assert_true(ResourceLoader.exists(char_path), "Asset de personagem ausente: %s" % char_path)


func test_four_anchor_rooms_lighting_nearest_filter_zero_labels_and_single_env() -> void:
	var builders: Array[Callable] = [
		Callable(MainStreetBuilder, "build_room"),
		Callable(BarLocalBuilder, "build_room"),
		Callable(CoopShedBuilder, "build_room"),
		Callable(HillsideTrailBuilder, "build_room"),
	]
	var night_profile: Dictionary = WorldTypes.get_visual_profile(
		WorldTypes.DayPeriod.NIGHT,
		WorldTypes.DistrictState.NORMAL
	)

	for builder: Callable in builders:
		var room: Node3D = builder.call() as Node3D
		add_child_autofree(room)

		# 1) Zero OmniLight3D branca central; presença obrigatória de bolsões SpotLight3D.
		var omni_lights: Array[Node] = room.find_children("*", "OmniLight3D", true, false)
		assert_eq(omni_lights.size(), 0, "%s não deve conter OmniLight3D central." % room.name)
		var spot_lights: Array[Node] = room.find_children("*", "SpotLight3D", true, false)
		assert_gt(spot_lights.size(), 0, "%s deve conter bolsões SpotLight3D." % room.name)

		# 2) Zero Label3D flutuantes no espaço 3D das salas Demo.
		var labels_3d: Array[Node] = room.find_children("*", "Label3D", true, false)
		assert_eq(labels_3d.size(), 0, "%s não deve conter Label3D flutuantes." % room.name)

		# 3) WorldAtmosphereApplier reutiliza o único WorldEnvironment e preserva AmbientLight baixa (<= 0.30).
		var res: Dictionary = WorldAtmosphereApplier.apply_to_room(room, night_profile)
		assert_true(bool(res["ok"]))
		assert_eq(WorldAtmosphereApplier.count_world_environments(room), 1)
		var world_env: WorldEnvironment = room.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment
		assert_lte(world_env.environment.ambient_light_energy, 0.30, "%s deve manter AmbientLight baixa (<= 0.30)." % room.name)

		# 4) Todos os MeshInstance3D com StandardMaterial3D texturizado usam TEXTURE_FILTER_NEAREST.
		var textured_count: int = 0
		for mi_node: Node in room.find_children("*", "MeshInstance3D", true, false):
			var mi: MeshInstance3D = mi_node as MeshInstance3D
			if mi != null and mi.material_override is StandardMaterial3D:
				var mat: StandardMaterial3D = mi.material_override as StandardMaterial3D
				if mat.albedo_texture != null:
					textured_count += 1
					assert_eq(
						mat.texture_filter,
						BaseMaterial3D.TEXTURE_FILTER_NEAREST,
						"%s/%s deve usar TEXTURE_FILTER_NEAREST." % [room.name, mi.name]
					)
		assert_gt(textured_count, 0, "%s deve aplicar texturas reais de res://assets/final/environment/." % room.name)


func test_main_street_official_four_facades_and_district_portals() -> void:
	var street: Node3D = MainStreetBuilder.build_room()
	add_child_autofree(street)

	# Ajuste 3: as 4 fachadas oficiais da Rua Principal (sem Delegacia na Rua Principal).
	assert_not_null(street.find_child("Facade_PinecrestMotel", true, false))
	assert_not_null(street.find_child("Facade_RustyLantern", true, false))
	assert_not_null(street.find_child("Facade_DelgadoStore", true, false))
	assert_not_null(street.find_child("Facade_MedicalPost", true, false))
	assert_null(street.find_child("Facade_PoliceStation", true, false))

	# Confirmação 1 (Patch 3) + Ajuste 1: door_trail_east exige dedução manual de 3 pistas deduction_mines_origin e aponta para district_4.
	var trail_door: InteractiveDoor3D = street.find_child("Door_door_trail_east", true, false) as InteractiveDoor3D
	assert_not_null(trail_door)
	assert_eq(trail_door.door_state, InteractiveDoor3D.DoorState.LOCKED_KEY)
	assert_eq(trail_door.required_deduction_id, "deduction_mines_origin")
	assert_eq(trail_door.target_district_id, "district_4")


func test_hillside_trail_district4_ramp_plus_4m_and_bioluminescent_flora() -> void:
	var trail: Node3D = HillsideTrailBuilder.build_room()
	add_child_autofree(trail)

	# Ajuste 1: Trilha da Encosta pertence ao Distrito 4 (Trilha da Encosta & Cemitério).
	assert_eq(str(trail.get_meta("district_id", "")), "district_4")
	assert_almost_eq(HillsideTrailBuilder.sample_elevation_at_z(HillsideTrailBuilder.TRAIL_START_Z), 0.0, 0.001)
	assert_almost_eq(HillsideTrailBuilder.sample_elevation_at_z(HillsideTrailBuilder.TRAIL_END_Z), 4.0, 0.001)

	# Barreira de Miasma posicionada no topo (+4.0m) como LOCKED_MIASMA.
	var barrier: InteractiveDoor3D = trail.find_child("Door_door_miasma_barrier", true, false) as InteractiveDoor3D
	assert_not_null(barrier)
	assert_eq(barrier.door_state, InteractiveDoor3D.DoorState.LOCKED_MIASMA)
	assert_almost_eq(barrier.position.y, 4.0, 0.05)

	# Flora bioluminescente noturna acende em Noite e apaga em Dia/Normal.
	var biolum_nodes: Array[Node] = []
	for child: Node in trail.find_children("*", "Node3D", true, false):
		if child.has_meta("night_biolum_flora"):
			biolum_nodes.append(child)
	assert_gte(biolum_nodes.size(), 6)

	var day_profile: Dictionary = WorldTypes.get_visual_profile(WorldTypes.DayPeriod.DAY, WorldTypes.DistrictState.NORMAL)
	WorldAtmosphereApplier.apply_to_room(trail, day_profile)
	var day_mi: MeshInstance3D = biolum_nodes[0].find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	assert_false((day_mi.material_override as StandardMaterial3D).emission_enabled)

	var night_profile: Dictionary = WorldTypes.get_visual_profile(WorldTypes.DayPeriod.NIGHT, WorldTypes.DistrictState.NORMAL)
	WorldAtmosphereApplier.apply_to_room(trail, night_profile)
	assert_true((day_mi.material_override as StandardMaterial3D).emission_enabled)
