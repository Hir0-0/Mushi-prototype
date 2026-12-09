class_name PlayerController
extends CharacterBody3D

## Controlador em primeira pessoa (FPS) do protagonista, construído 100% via código.
##
## Responsabilidades:
## - Montar sua própria cápsula de colisão (CollisionShape3D) e pivô de câmera (Camera3D).
## - Consumir o contrato normalizado de UnifiedInput (sem ler teclado/touch diretamente).
## - Aplicar movimento horizontal relativo à rotação do corpo, gravidade e colisão via move_and_slide().

const DEFAULT_MOVE_SPEED: float = 5.0
const DEFAULT_GRAVITY: float = 18.0
const DEFAULT_STAMINA_COST_PER_METER: float = 8.0
const CAPSULE_RADIUS: float = 0.4
const CAPSULE_HEIGHT: float = 1.8
const EYE_HEIGHT: float = 1.6
const MIN_PITCH_RAD: float = deg_to_rad(-80.0)
const MAX_PITCH_RAD: float = deg_to_rad(80.0)

var move_speed: float = DEFAULT_MOVE_SPEED
var gravity: float = DEFAULT_GRAVITY
var stamina_cost_per_meter: float = DEFAULT_STAMINA_COST_PER_METER
var input_source: UnifiedInput = null
var stats: PlayerStats = null
## Quando true (ENEMY_TURN, VICTORY, DEFEAT ou modais abertos), bloqueia deslocamento WASD/touch.
var movement_locked: bool = false
## Quando true (PLAYER_TURN em combate livre sem grid), reposicionamento consome Stamina por metro.
var stamina_movement_mode: bool = false
## Quando true (diálogo, diário, inventário ou mapa aberto), pausa rotação de câmera FPS para clique/touch limpo.
var look_locked: bool = false

var _collision_shape: CollisionShape3D = null
var _head_pivot: Node3D = null
var _camera: Camera3D = null
var _rig_built: bool = false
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


## Constrói a hierarquia interna do personagem via código (CollisionShape3D + HeadPivot + Camera3D).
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

	_rig_built = true


func _physics_process(delta: float) -> void:
	step_movement(delta)


## Executa um passo determinístico de rotação, movimento e física.
## Em combate (stamina_movement_mode == true), desconta Stamina proporcional à distância percorrida
## usando acumulador fracionário e bloqueia deslocamento quando stamina == 0.
func step_movement(delta: float) -> void:
	ensure_rig_built()

	var move_input: Vector2 = Vector2.ZERO
	if input_source != null:
		# Sempre consome look_delta para evitar acúmulo e salto súbito ao fechar modais.
		var look_delta: Vector2 = input_source.consume_look_delta()
		if not look_locked and look_delta != Vector2.ZERO:
			apply_look_delta(look_delta)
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

	if not movement_locked and stamina_movement_mode and stats != null and move_input != Vector2.ZERO:
		var moved_horiz: float = Vector2(
			global_position.x - prev_pos.x,
			global_position.z - prev_pos.z
		).length()
		if moved_horiz > 0.0:
			_stamina_cost_accum += moved_horiz * stamina_cost_per_meter
			if _stamina_cost_accum >= 1.0:
				var spend: int = int(floor(_stamina_cost_accum))
				_stamina_cost_accum -= float(spend)
				stats.set_stamina(stats.stamina - spend)
				if stats.stamina <= 0:
					_stamina_cost_accum = 0.0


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
	velocity = Vector3.ZERO
	# Causa raiz (fix): limpa acumulador decimal ao reposicionar/trocar sala/carregar save (F6/F9).
	_stamina_cost_accum = 0.0


## Retorna a referência da Camera3D ativa do personagem.
func get_camera() -> Camera3D:
	ensure_rig_built()
	return _camera


## Retorna o ângulo vertical atual da câmera em radianos.
func get_pitch_radians() -> float:
	ensure_rig_built()
	return _head_pivot.rotation.x
