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
	# 1) Mira no centro do corpo (y = 0.675) -> acerto normal (22 dano).
	_camera.look_at(_enemy_target.get_body_world_center(), Vector3.UP)
	var body_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_true(bool(body_aim["hit"]), "Raycast mirando no tronco deve acertar o inimigo.")
	assert_eq(str(body_aim["enemy_id"]), "target_3d_1")
	assert_false(bool(body_aim["is_weak_point"]), "Acerto no tronco não deve ser marcado como ponto fraco.")

	var body_shot: Dictionary = _combat.fire_revolver(body_aim)
	assert_true(body_shot["ok"])
	assert_eq(int(body_shot["data"]["final_damage"]), CombatManager.REVOLVER_BASE_DAMAGE)
	assert_eq(_enemy_data.hp, 60 - CombatManager.REVOLVER_BASE_DAMAGE)

	# Avança cooldown de disparo para o 2º tiro.
	_combat.step(0.5, Vector3.ZERO)

	# 2) Mira no ponto fraco exposto (y = 1.62) -> acerto crítico 2x (44 dano -> abate o inimigo).
	_camera.look_at(_enemy_target.get_weak_point_world_center(), Vector3.UP)
	var weak_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_true(bool(weak_aim["hit"]), "Raycast mirando no ponto fraco deve acertar o inimigo.")
	assert_true(bool(weak_aim["is_weak_point"]), "Acerto na caixa superior deve detectar ponto fraco.")

	var weak_shot: Dictionary = _combat.fire_revolver(weak_aim)
	assert_true(weak_shot["ok"])
	assert_eq(int(weak_shot["data"]["final_damage"]), CombatManager.REVOLVER_BASE_DAMAGE * 2)
	assert_true(bool(weak_shot["data"]["killed"]))

	# 3) Após sincronizar o alvo 3D abatido, suas hitboxes são desativadas e novos raios passam direto.
	_enemy_target.sync_from_enemy()
	await get_tree().physics_frame
	var post_death_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_false(bool(post_death_aim["hit"]), "Inimigo abatido não deve continuar bloqueando a mira FPS.")


func test_fps_raycast_miss_still_consumes_ammo_in_combat() -> void:
	# Mira para o lado oposto (+Z), onde não há nenhum inimigo.
	_camera.look_at(Vector3(0.0, 1.6, 10.0), Vector3.UP)
	var miss_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_false(bool(miss_aim["hit"]))

	var ammo_before: int = _combat.get_ammo()
	var shot: Dictionary = _combat.fire_revolver(miss_aim)
	assert_true(shot["ok"])
	assert_true(bool(shot["data"]["missed"]))
	assert_eq(_combat.get_ammo(), ammo_before - 1, "Mesmo errando o tiro FPS, 1 munição do tambor deve ser gasta.")
	assert_eq(_enemy_data.hp, 60, "Inimigo não deve sofrer dano quando o tiro erra.")


func test_unbound_enemy_target_disables_collision_and_updates_body_color_on_rebind() -> void:
	# 1) Rebind após _ready() deve atualizar a cor do material do corpo.
	var custom_color: Color = Color(0.9, 0.15, 0.25)
	_enemy_target.bind_enemy(_enemy_data, custom_color)
	var body_mesh: MeshInstance3D = _enemy_target.find_child("BodyHitboxMesh", true, false) as MeshInstance3D
	assert_not_null(body_mesh)
	var body_mat: StandardMaterial3D = body_mesh.material_override as StandardMaterial3D
	assert_not_null(body_mat)
	assert_eq(body_mat.albedo_color, custom_color, "bind_enemy após _ready deve aplicar a cor customizada ao corpo.")

	# 2) bind_enemy(null) deve ocultar o alvo e desativar colisões, impedindo hit com enemy_id vazio.
	_enemy_target.bind_enemy(null)
	await get_tree().physics_frame
	assert_false(_enemy_target.visible, "EnemyTarget3D sem inimigo vinculado deve ficar oculto.")
	_camera.look_at(_enemy_target.get_body_world_center(), Vector3.UP)
	var null_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_false(bool(null_aim["hit"]), "Alvo sem inimigo vinculado não pode ser acertado pelo raycast FPS.")

	# 3) Mesmo se um colisor tiver meta enemy_id vazia, FpsAimCaster deve ignorar (hit = false).
	var dummy_body: StaticBody3D = StaticBody3D.new()
	dummy_body.set_meta("enemy_id", "")
	var dummy_col: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(2.0, 2.0, 2.0)
	dummy_col.shape = box
	dummy_body.add_child(dummy_col)
	add_child_autofree(dummy_body)
	dummy_body.global_position = Vector3(0.0, 1.6, -4.0)
	await get_tree().physics_frame
	await get_tree().physics_frame

	_camera.look_at(dummy_body.global_position, Vector3.UP)
	var empty_id_aim: Dictionary = FpsAimCaster.cast_from_camera(_camera)
	assert_false(bool(empty_id_aim["hit"]), "FpsAimCaster não deve reportar hit quando enemy_id for vazio.")
