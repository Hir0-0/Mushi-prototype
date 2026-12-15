extends GutTest

## Testes de integração do movimento FPS, esquiva com Stamina, regeneração contínua e
## isolamento de pausa/modais no combate tempo real estilo Sulfur (Issue #10).

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	_main.initial_scene_id = MainScene.SCENE_TEST_ROOM
	add_child_autofree(_main)


func after_each() -> void:
	await get_tree().process_frame


func test_sulfur_combat_free_movement_dodge_stamina_regen_and_notebook_block() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame

	# 1) Inicia combate tempo real via [F8] (combat_toggle_pressed): movimento WASD livre + headbob OFF na .38.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_eq(_main.combat_manager.get_state(), CombatTypes.CombatState.ACTIVE)
	assert_false(_main.player.is_movement_locked(), "Combate Sulfur permite movimentação FPS livre.")
	assert_true(_main.player.is_aiming_fps(), "Mira .38 ativa desliga headbob automaticamente.")

	# Ressalva 1: abrir Caderno Unificado ([Tab]/[J]/[I]/[M]/[K]) durante combate ACTIVE deve ser BLOQUEADO!
	_main.unified_input.journal_toggle_pressed.emit()
	_main.unified_input.inventory_toggle_pressed.emit()
	_main.unified_input.map_toggle_pressed.emit()
	_main.unified_input.voices_tab_pressed.emit()
	assert_false(_main.notebook_ui.is_open(), "Ressalva 1: DetectiveNotebookUI não pode abrir em combate ACTIVE.")

	# 2) Esquiva lateral ([Shift]/[Espaço]) consome 22 Stamina e move o personagem via move_and_slide().
	var pos_before_dodge: Vector3 = _main.player.global_position
	var stm_before_dodge: int = _main.player_stats.stamina
	_main.unified_input.inject_move_vector(Vector2(1.0, 0.0))
	_main.unified_input.dodge_pressed.emit()
	_main.unified_input.clear_injected_input()

	assert_eq(_main.player_stats.stamina, stm_before_dodge - CombatManager.DODGE_STAMINA_COST)
	assert_true(_main.combat_manager.is_dodging())
	var dodged_dist: float = Vector2(
		_main.player.global_position.x - pos_before_dodge.x,
		_main.player.global_position.z - pos_before_dodge.z
	).length()
	assert_gt(dodged_dist, 0.5, "Esquiva lateral deve deslocar o protagonista com segurança física.")

	# 3) Regeneração contínua de Stamina após o delay de 0.75s.
	_main.combat_manager.step(0.85, _main.player.global_position)
	_main.combat_manager.step(1.0, _main.player.global_position)
	assert_gt(_main.player_stats.stamina, stm_before_dodge - CombatManager.DODGE_STAMINA_COST, "Stamina deve regenerar continuamente fora de esquiva/melee.")


func test_pause_menu_pauses_combat_resets_holds_and_blocks_dodge() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame

	_main.unified_input.combat_toggle_pressed.emit()
	_main.inventory_manager.add_item("ammo_38_cartridge", 4)
	_main.unified_input.reload_pressed.emit()
	assert_true(_main.combat_manager.is_reloading())
	_main.unified_input.set_injected_hold("ptsd", true)
	_main.unified_input.set_injected_hold("extract", true)

	# Ressalva 1: abrir pausa [ESC] zera holds, cancela recarga em curso e restaura FOV 75°.
	_main.unified_input.toggle_cursor_pressed.emit()
	assert_true(_main.pause_menu.is_pause_open())
	assert_false(_main.combat_manager.is_reloading(), "Pausa ESC deve cancelar recarga em curso.")
	assert_false(_main.unified_input.is_ptsd_held(), "Pausa ESC deve limpar hold de PTSD.")
	assert_false(_main.unified_input.is_extract_held(), "Pausa ESC deve limpar hold de extração.")
	assert_almost_eq(_main.player.get_camera().fov, PlayerController.DEFAULT_FOV, 0.05)

	# Ressalva 1: enquanto pausa está aberta, inimigos não avançam nem causam dano em _physics_process.
	var hp_paused: int = _main.player_stats.hp
	var e1: CombatEnemy = _main.combat_manager.get_enemy_by_id("sporling_1")
	e1.world_position = _main.player.global_position + Vector3(0.0, 0.0, -1.8)
	for _i: int in range(15):
		await get_tree().physics_frame
	assert_eq(_main.player_stats.hp, hp_paused, "Pausa ESC deve congelar combat_manager.step(delta).")

	# Ressalva 2: dodge_pressed deve ser ignorado enquanto PauseMenuOverlay está aberto.
	var stm_before: int = _main.player_stats.stamina
	_main.unified_input.dodge_pressed.emit()
	assert_eq(_main.player_stats.stamina, stm_before, "Esquiva deve ser ignorada com modal de pausa aberto.")
