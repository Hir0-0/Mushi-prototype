extends GutTest

## Teste de integração 3D da mira FPS com pontos fracos (FpsAimCaster + EnemyTarget3D + CombatManager).
## Valida raycast real no PhysicsServer3D distinguindo corpo, ponto fraco e erro de tiro.

var _camera: Camera3D = null
var _enemy_data: CombatEnemy = null
var _enemy_target: EnemyTarget3D = null
var _stats: PlayerStats = null
var _combat: CombatManager = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_combat = CombatManager.new()

	_enemy_data = CombatEnemy.create_sporling_worker("target_3d_1")
	_enemy_target = EnemyTarget3D.new()
	_enemy_target.bind_enemy(_enemy_data)
	add_child_autofree(_enemy_target)
	_enemy_target.global_position = Vector3(0.0, 0.0, -5.0)

	_camera = Camera3D.new()
	add_child_autofree(_camera)
	_camera.global_position = Vector3(0.0, 1.6, 0.0)

	_combat.start_combat(_stats, [_enemy_data])

	# Aguarda 2 frames de física para o PhysicsServer3D sincronizar as StaticBody3D do inimigo.
	await get_tree().physics_frame
	await get_tree().physics_frame


func test_fps_raycast_hits_body_and_weak_point_with_different_damage() -> void:
	# 1) Mira no centro do corpo (y = 0.675) -> acerto normal (20 dano).
	_camera.look_at(_enemy_target.get_body_world_center(), Vector3.UP)
	var body_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_true(bool(body_aim["hit"]), "Raycast mirando no tronco deve acertar o inimigo.")
	assert_eq(str(body_aim["enemy_id"]), "target_3d_1")
	assert_false(bool(body_aim["is_weak_point"]), "Acerto no tronco não deve ser marcado como ponto fraco.")

	var body_shot: Dictionary = _combat.execute_fps_shot(0, body_aim)
	assert_true(body_shot["ok"])
	assert_eq(int(body_shot["data"]["final_damage"]), 20)
	assert_eq(_enemy_data.hp, 40)

	# 2) Mira no ponto fraco exposto (y = 1.62) -> acerto crítico 2x (40 dano -> abate o inimigo).
	_camera.look_at(_enemy_target.get_weak_point_world_center(), Vector3.UP)
	var weak_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_true(bool(weak_aim["hit"]), "Raycast mirando no ponto fraco deve acertar o inimigo.")
	assert_true(bool(weak_aim["is_weak_point"]), "Acerto na caixa superior deve detectar ponto fraco.")

	var weak_shot: Dictionary = _combat.execute_fps_shot(0, weak_aim)
	assert_true(weak_shot["ok"])
	assert_eq(int(weak_shot["data"]["final_damage"]), 40)
	assert_true(bool(weak_shot["data"]["killed"]))

	# 3) Após sincronizar o alvo 3D abatido, suas hitboxes são desativadas e novos raios passam direto.
	_enemy_target.sync_from_enemy()
	await get_tree().physics_frame
	var post_death_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_false(bool(post_death_aim["hit"]), "Inimigo abatido não deve continuar bloqueando a mira FPS.")


func test_fps_raycast_miss_still_consumes_ap_in_combat() -> void:
	# Mira para o lado oposto (+Z), onde não há nenhum inimigo.
	_camera.look_at(Vector3(0.0, 1.6, 10.0), Vector3.UP)
	var miss_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_false(bool(miss_aim["hit"]))

	var shot: Dictionary = _combat.execute_fps_shot(0, miss_aim)
	assert_true(shot["ok"])
	assert_true(bool(shot["data"]["missed"]))
	assert_eq(_stats.ap, 2, "Mesmo errando o tiro FPS, os 2 AP do disparo devem ser gastos.")
	assert_eq(_enemy_data.hp, 60, "Inimigo não deve sofrer dano quando o tiro erra.")
