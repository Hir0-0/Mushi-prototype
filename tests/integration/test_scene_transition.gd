extends GutTest

## Testes de integração para transição controlada de cenas via SceneRouter.
## Valida troca entre salas, emissão de sinais, tratamento de cena desconhecida
## e limpeza correta da sala anterior (sem vazamento de nós órfãos).

var _container: Node3D = null
var _router: SceneRouter = null


func before_each() -> void:
	_container = Node3D.new()
	_container.name = "TestWorldContainer"
	add_child_autofree(_container)

	_router = SceneRouter.new()
	_router.configure(_container)
	_router.register_scene("test_room", Callable(TestRoomBuilder, "build_test_room"))
	_router.register_scene("secondary_room", Callable(TestRoomBuilder, "build_secondary_room"))
	add_child_autofree(_router)


func test_transition_between_rooms_replaces_active_scene_cleanly() -> void:
	watch_signals(_router)

	var first: Dictionary = _router.transition_to("test_room")
	assert_true(first["ok"], "Transição inicial para test_room deve ter sucesso.")
	assert_eq(_router.get_current_scene_id(), "test_room")
	assert_eq(_container.get_child_count(), 1, "Contêiner deve manter exatamente 1 sala ativa.")
	assert_signal_emitted_with_parameters(_router, "scene_changed", ["", "test_room", first["node"]])

	var second: Dictionary = _router.transition_to("secondary_room")
	await get_tree().process_frame

	assert_true(second["ok"], "Transição para secondary_room deve ter sucesso.")
	assert_eq(_router.get_current_scene_id(), "secondary_room")
	assert_eq(_container.get_child_count(), 1, "Sala anterior deve ser removida antes de anexar a nova.")
	assert_false(is_instance_valid(first["node"]), "Sala anterior deve ser liberada da memória.")
	assert_signal_emit_count(_router, "scene_changed", 2)


func test_transition_to_unknown_scene_fails_without_breaking_current_scene() -> void:
	var initial: Dictionary = _router.transition_to("test_room")
	assert_true(initial["ok"])

	var failed: Dictionary = _router.transition_to("non_existent_room")
	assert_false(failed["ok"], "Cena não registrada deve falhar explicitamente.")
	assert_string_starts_with(str(failed["error"]), "UNKNOWN_SCENE_ID:")
	assert_eq(_router.get_current_scene_id(), "test_room", "Sala ativa anterior deve ser preservada.")
	assert_eq(_container.get_child_count(), 1)
