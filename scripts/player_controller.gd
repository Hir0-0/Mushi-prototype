class_name PlayerController
extends CharacterBody3D

## Controlador em primeira pessoa (FPS) do protagonista, construído 100% via código.
##
## Responsabilidades:
## - Montar sua própria cápsula de colisão (CollisionShape3D) e pivô de câmera (Camera3D).
## - Consumir o contrato normalizado de UnifiedInput (sem ler teclado/touch diretamente).
## - Aplicar movimento horizontal relativo à rotação do corpo, gravidade e colisão via move_and_slide().

signal footstep_triggered(surface_type: String)

const DEFAULT_MOVE_SPEED: float = 5.0
const DEFAULT_GRAVITY: float = 18.0
const DEFAULT_STAMINA_COST_PER_METER: float = 8.0
const CAPSULE_RADIUS: float = 0.4
const CAPSULE_HEIGHT: float = 1.8
const EYE_HEIGHT: float = 1.6
const MIN_PITCH_RAD: float = deg_to_rad(-80.0)
const MAX_PITCH_RAD: float = deg_to_rad(80.0)

# Game Feel (Demo MVP — Frente A, Issue #9) + Zoom Diálogo Noir (Frente B, Issue #10)
const HEADBOB_AMPLITUDE_Y: float = 0.035
const HEADBOB_AMPLITUDE_X: float = 0.015
const HEADBOB_FREQUENCY: float = 8.5
const FLASHLIGHT_SWAY_LAG_SEC: float = 0.06
const DEFAULT_FOV: float = 75.0
const DIALOGUE_FOV: float = 62.0
const FOV_LERP_SPEED: float = 8.0

var move_speed: float = DEFAULT_MOVE_SPEED
var gravity: float = DEFAULT_GRAVITY
var stamina_cost_per_meter: float = DEFAULT_STAMINA_COST_PER_METER
var input_source: UnifiedInput = null
var stats: PlayerStats = null
## Quando true (VICTORY, DEFEAT ou modais abertos), bloqueia deslocamento WASD/touch.
var movement_locked: bool = false
## Modo opcional de gasto de Stamina por metro (mantido para testes legados; no combate Sulfur usa esquiva/melee).
var stamina_movement_mode: bool = false
## Quando true (diálogo, caderno ou pausa aberto), pausa rotação de câmera FPS para clique/touch limpo.
var look_locked: bool = false
## Toggle de acessibilidade do headbob sutil (±0.035m).
var headbob_enabled: bool = true
## Quando true (mira FPS .38 em combate), desliga automaticamente o headbob para precisão total.
var aiming_fps: bool = false
## Superfície atual sob os pés ("asphalt", "wood", "concrete", "mud") para hooks de áudio.
var current_surface_type: String = "asphalt"

var _collision_shape: CollisionShape3D = null
var _head_pivot: Node3D = null
var _camera: Camera3D = null
var _flashlight_pivot: Node3D = null
var _flashlight_light: SpotLight3D = null
var _flashlight_enabled: bool = false
var _flashlight_sway_offset: Vector2 = Vector2.ZERO
var _headbob_phase: float = 0.0
var _last_step_half_cycle: int = 0
var _rig_built: bool = false
var _dialogue_zoom_active: bool = false
# Ressalva 1: acumulador decimal evita que passos < 1.0 a 60 FPS andem sem gastar Stamina.
var _stamina_cost_accum: float = 0.0


func _ready() -> void:
	name = "PlayerController"
	ensure_rig_built()


## Injeta as dependências de entrada e atributos seguindo inversão de dependência (REA).
func configure(unified_input: UnifiedInput, player_stats: PlayerStats = null) -> void:
	input_source = unified_input
	stats = player_stats if player_stats != null else PlayerStats.new()


## Ativa ou desativa o bloqueio de deslocamento horizontal (WASD/touch).
func set_movement_locked(locked: bool) -> void:
	movement_locked = locked
	if locked:
		velocity.x = 0.0
		velocity.z = 0.0
		_stamina_cost_accum = 0.0


## Indica se a locomoção horizontal do personagem está travada no momento.
func is_movement_locked() -> bool:
	return movement_locked


## Ativa ou desativa o modo de movimento por Stamina em combate (PLAYER_TURN), zerando o acumulador.
func set_stamina_movement_mode(enabled: bool) -> void:
	if stamina_movement_mode != enabled:
		_stamina_cost_accum = 0.0
	stamina_movement_mode = enabled
	if not enabled:
		_stamina_cost_accum = 0.0


## Indica se o deslocamento horizontal está consumindo Stamina (reposicionamento em combate).
func is_stamina_movement_mode() -> bool:
	return stamina_movement_mode


## Zera o acumulador fracionário de Stamina (chamado em trocas de turno ou saída do modo).
func reset_stamina_accumulator() -> void:
	_stamina_cost_accum = 0.0


## Expõe o acumulador fracionário atual para inspeção limpa em testes GUT.
func get_stamina_cost_accumulator() -> float:
	return _stamina_cost_accum


## Ativa ou desativa a pausa da rotação da câmera FPS (usado em modais de Diálogo/Diário/Inventário/Mapa).
func set_look_locked(locked: bool) -> void:
	look_locked = locked


## Indica se a rotação de câmera FPS está pausada no momento.
func is_look_locked() -> bool:
	return look_locked


## Alterna a lanterna analógica na mão ([F]) e retorna o novo estado.
func toggle_flashlight() -> bool:
	set_flashlight_enabled(not _flashlight_enabled)
	return _flashlight_enabled


func set_flashlight_enabled(enabled: bool) -> void:
	_flashlight_enabled = enabled
	ensure_rig_built()
	if _flashlight_light != null:
		_flashlight_light.visible = enabled


func is_flashlight_enabled() -> bool:
	return _flashlight_enabled


func get_flashlight() -> SpotLight3D:
	ensure_rig_built()
	return _flashlight_light


## Liga/desliga modo de mira FPS (.38): desativa headbob instantaneamente quando ativo.
func set_aiming_fps(enabled: bool) -> void:
	aiming_fps = enabled
	if enabled and _camera != null:
		_camera.position = Vector3.ZERO


func is_aiming_fps() -> bool:
	return aiming_fps


func set_headbob_enabled(enabled: bool) -> void:
	headbob_enabled = enabled
	if not enabled and _camera != null:
		_camera.position = Vector3.ZERO


func is_headbob_enabled() -> bool:
	return headbob_enabled


func get_camera_bob_offset() -> Vector3:
	ensure_rig_built()
	return _camera.position


func set_surface_type(surface_type: String) -> void:
	current_surface_type = surface_type


## Aplica recuo físico seguro (ex.: Barreira de Miasma) via move_and_slide() (Ajuste 4),
## garantindo respeito total às colisões das paredes e taludes da sala.
func apply_pushback(direction: Vector3, distance: float = 1.0) -> Vector3:
	ensure_rig_built()
	var horiz: Vector3 = Vector3(direction.x, 0.0, direction.z)
	if horiz.length_squared() <= 0.0001:
		horiz = transform.basis.z # recua para trás da câmera se vetor for nulo
		horiz.y = 0.0
	horiz = horiz.normalized()

	var start_pos: Vector3 = global_position
	var safe_distance: float = clampf(distance, 0.0, 2.5)
	var steps: int = 4
	var step_speed: float = safe_distance / (0.05 * float(steps))
	var saved_velocity: Vector3 = velocity
	for _i: int in range(steps):
		velocity = Vector3(horiz.x * step_speed, 0.0, horiz.z * step_speed)
		move_and_slide()
	velocity = Vector3(0.0, saved_velocity.y, 0.0)
	return global_position - start_pos


## Aplica esquiva lateral (strafe/dash) no combate Sulfur respeitando paredes via move_and_slide().
func apply_dodge_impulse(local_move_dir: Vector2, distance: float = 2.0) -> Vector3:
	ensure_rig_built()
	var dir_2d: Vector2 = local_move_dir.normalized() if local_move_dir.length_squared() > 0.001 else Vector2.RIGHT
	var world_dir: Vector3 = transform.basis * Vector3(dir_2d.x, 0.0, dir_2d.y)
	world_dir.y = 0.0
	if world_dir.length_squared() <= 0.0001:
		world_dir = transform.basis.x
		world_dir.y = 0.0
	return apply_pushback(world_dir.normalized(), clampf(distance, 0.5, 2.5))


## Ativa ou desativa o zoom suave de câmera em diálogos Noir (75° -> 62° — UI_UX_SPEC §4).
func set_dialogue_zoom(active: bool, immediate: bool = false) -> void:
	ensure_rig_built()
	_dialogue_zoom_active = active
	if immediate and _camera != null:
		_camera.fov = DIALOGUE_FOV if active else DEFAULT_FOV


## Restaura imediatamente o FOV padrão (75.0°) em pausa ESC, troca de sala ou quick-load (Ressalva 1).
func reset_dialogue_zoom() -> void:
	set_dialogue_zoom(false, true)


func is_dialogue_zoom_active() -> bool:
	return _dialogue_zoom_active


## Expõe sway de câmera e headbob atuais para sincronizar o Viewmodel 2D no GameHUD.
func get_viewmodel_motion() -> Dictionary:
	ensure_rig_built()
	return {
		"sway": _flashlight_sway_offset,
		"bob": Vector2(_camera.position.x, _camera.position.y) if _camera != null else Vector2.ZERO,
	}


## Constrói a hierarquia interna do personagem via código (CollisionShape3D + HeadPivot + Camera3D + Lanterna).
## Pode ser chamado antes ou durante _ready(); é idempotente.
func ensure_rig_built() -> void:
	if _rig_built:
		return

	# 1) Cápsula física centrada em metade da altura para que os pés fiquem em y = 0.
	_collision_shape = CollisionShape3D.new()
	_collision_shape.name = "PlayerCollision"
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = CAPSULE_RADIUS
	capsule.height = CAPSULE_HEIGHT
	_collision_shape.shape = capsule
	_collision_shape.position = Vector3(0.0, CAPSULE_HEIGHT * 0.5, 0.0)
	add_child(_collision_shape)

	# 2) Pivô da cabeça responsável exclusivamente pelo pitch (olhar cima/baixo).
	_head_pivot = Node3D.new()
	_head_pivot.name = "HeadPivot"
	_head_pivot.position = Vector3(0.0, EYE_HEIGHT, 0.0)
	add_child(_head_pivot)

	# 3) Câmera FPS acoplada ao pivô da cabeça.
	_camera = Camera3D.new()
	_camera.name = "FirstPersonCamera"
	_camera.fov = 75.0
	_camera.near = 0.05
	_camera.far = 150.0
	_camera.current = true
	_head_pivot.add_child(_camera)

	# 4) Lanterna analógica na mão ([F]) com pivô de sway (lag suave de 0.06s).
	_flashlight_pivot = Node3D.new()
	_flashlight_pivot.name = "FlashlightPivot"
	_flashlight_pivot.position = Vector3(0.22, -0.18, -0.25)
	_head_pivot.add_child(_flashlight_pivot)

	_flashlight_light = SpotLight3D.new()
	_flashlight_light.name = "HandheldFlashlight"
	_flashlight_light.light_color = Color("#F2E5C6")
	_flashlight_light.light_energy = 2.6
	_flashlight_light.spot_range = 14.0
	_flashlight_light.spot_angle = 34.0
	_flashlight_light.spot_attenuation = 1.15
	_flashlight_light.shadow_enabled = false
	_flashlight_light.visible = _flashlight_enabled
	_flashlight_pivot.add_child(_flashlight_light)

	_rig_built = true


func _physics_process(delta: float) -> void:
	step_movement(delta)


## Executa um passo determinístico de rotação, movimento, headbob, sway da lanterna e física.
## Em combate (stamina_movement_mode == true), desconta Stamina proporcional à distância percorrida
## usando acumulador fracionário e bloqueia deslocamento quando stamina == 0.
func step_movement(delta: float) -> void:
	ensure_rig_built()

	var move_input: Vector2 = Vector2.ZERO
	var applied_look: Vector2 = Vector2.ZERO
	if input_source != null:
		# Sempre consome look_delta para evitar acúmulo e salto súbito ao fechar modais.
		var look_delta: Vector2 = input_source.consume_look_delta()
		if not look_locked and look_delta != Vector2.ZERO:
			apply_look_delta(look_delta)
			applied_look = look_delta
		if not movement_locked:
			move_input = input_source.get_move_vector()

	# Em combate livre sem grid, Stamina == 0 impede novo deslocamento horizontal.
	if stamina_movement_mode and stats != null and stats.stamina <= 0:
		move_input = Vector2.ZERO
		# Causa raiz (fix): zera acumulador fracionário ao atingir Stamina 0 para não cobrar resíduo após recarga.
		_stamina_cost_accum = 0.0

	# Aplica gravidade vertical quando o jogador não está apoiado no chão.
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	# Converte o vetor 2D (x = direita/esquerda, y = frente/trás) para o espaço local 3D.
	var direction: Vector3 = transform.basis * Vector3(move_input.x, 0.0, move_input.y)
	direction.y = 0.0
	if direction.length() > 1.0:
		direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	var prev_pos: Vector3 = global_position
	move_and_slide()

	var moved_horiz: float = Vector2(
		global_position.x - prev_pos.x,
		global_position.z - prev_pos.z
	).length()

	if not movement_locked and stamina_movement_mode and stats != null and move_input != Vector2.ZERO:
		if moved_horiz > 0.0:
			_stamina_cost_accum += moved_horiz * stamina_cost_per_meter
			if _stamina_cost_accum >= 1.0:
				var spend: int = int(floor(_stamina_cost_accum))
				_stamina_cost_accum -= float(spend)
				stats.set_stamina(stats.stamina - spend)
				if stats.stamina <= 0:
					_stamina_cost_accum = 0.0

	_update_headbob_and_footsteps(delta, moved_horiz, move_input)
	_update_flashlight_sway(delta, applied_look)
	_update_dialogue_fov(delta)


## Aplica rotação de câmera em radianos:
## - delta.x gira o corpo no eixo Y (yaw).
## - delta.y gira apenas o HeadPivot no eixo X (pitch), com limite seguro [-80°, +80°].
func apply_look_delta(delta: Vector2) -> void:
	ensure_rig_built()
	rotation.y -= delta.x
	var next_pitch: float = clampf(_head_pivot.rotation.x - delta.y, MIN_PITCH_RAD, MAX_PITCH_RAD)
	_head_pivot.rotation.x = next_pitch


## Posiciona o jogador em um ponto de spawn e zera velocidade residual.
func set_spawn_position(pos: Vector3, yaw_rad: float = 0.0) -> void:
	ensure_rig_built()
	global_position = pos
	rotation = Vector3(0.0, yaw_rad, 0.0)
	_head_pivot.rotation = Vector3.ZERO
	_camera.position = Vector3.ZERO
	_dialogue_zoom_active = false
	_camera.fov = DEFAULT_FOV
	_headbob_phase = 0.0
	_last_step_half_cycle = 0
	_flashlight_sway_offset = Vector2.ZERO
	if _flashlight_pivot != null:
		_flashlight_pivot.rotation = Vector3.ZERO
	velocity = Vector3.ZERO
	# Causa raiz (fix): limpa acumulador decimal ao reposicionar/trocar sala/carregar save (F6/F9).
	_stamina_cost_accum = 0.0


func _update_dialogue_fov(delta: float) -> void:
	if _camera == null:
		return
	var target_fov: float = DIALOGUE_FOV if _dialogue_zoom_active else DEFAULT_FOV
	if absf(_camera.fov - target_fov) <= 0.05:
		_camera.fov = target_fov
	else:
		_camera.fov = lerpf(_camera.fov, target_fov, clampf(delta * FOV_LERP_SPEED, 0.0, 1.0))


## Retorna a referência da Camera3D ativa do personagem.
func get_camera() -> Camera3D:
	ensure_rig_built()
	return _camera


## Retorna o ângulo vertical atual da câmera em radianos.
func get_pitch_radians() -> float:
	ensure_rig_built()
	return _head_pivot.rotation.x


func _update_headbob_and_footsteps(delta: float, moved_horiz: float, move_input: Vector2) -> void:
	if _camera == null:
		return
	var is_walking: bool = (
		not movement_locked
		and move_input.length_squared() > 0.01
		and moved_horiz > 0.001
	)
	if aiming_fps or not headbob_enabled:
		_camera.position = Vector3.ZERO
		if not is_walking:
			_headbob_phase = 0.0
			_last_step_half_cycle = 0
		return

	if is_walking:
		_headbob_phase += delta * HEADBOB_FREQUENCY
		var bob_y: float = sin(_headbob_phase) * HEADBOB_AMPLITUDE_Y
		var bob_x: float = cos(_headbob_phase * 0.5) * HEADBOB_AMPLITUDE_X
		_camera.position = Vector3(bob_x, bob_y, 0.0)
		var half_cycle: int = int(floor(_headbob_phase / PI))
		if half_cycle > _last_step_half_cycle:
			_last_step_half_cycle = half_cycle
			footstep_triggered.emit(current_surface_type)
	else:
		_camera.position = _camera.position.lerp(Vector3.ZERO, clampf(delta * 12.0, 0.0, 1.0))
		if _camera.position.length() < 0.0005:
			_camera.position = Vector3.ZERO
			_headbob_phase = 0.0
			_last_step_half_cycle = 0


func _update_flashlight_sway(delta: float, applied_look: Vector2) -> void:
	if _flashlight_pivot == null:
		return
	# Lag tátil de ~0.06s acompanhando suavemente a rotação da cabeça/mão.
	_flashlight_sway_offset.x = clampf(_flashlight_sway_offset.x - applied_look.x * 0.45, -0.14, 0.14)
	_flashlight_sway_offset.y = clampf(_flashlight_sway_offset.y - applied_look.y * 0.45, -0.10, 0.10)
	var decay: float = 1.0 - exp(-delta / maxf(0.001, FLASHLIGHT_SWAY_LAG_SEC))
	_flashlight_sway_offset = _flashlight_sway_offset.lerp(Vector2.ZERO, clampf(decay, 0.0, 1.0))
	_flashlight_pivot.rotation = Vector3(_flashlight_sway_offset.y, _flashlight_sway_offset.x, 0.0)
