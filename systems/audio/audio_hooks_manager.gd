class_name AudioHooksManager
extends Node

## Gerenciador de ganchos silenciosos de áudio para a Demo MVP (Frente A — Issue #9).
##
## Princípio REA & resiliência ao Lote Áudio CC0 pendente:
## - Todos os caminhos oficiais de res://assets/final/audio/*.ogg são validados via
##   ResourceLoader.exists() ANTES de qualquer load().
## - Enquanto os arquivos .ogg permanecerem com status "pending", cada gancho degrada
##   silenciosamente com 0 erros e 0 warnings, retornando telemetria estruturada para testes GUT.

const AUDIO_BASE_DIR: String = "res://assets/final/audio/"

const SFX_PATHS: Dictionary = {
	"door_bar_bell": AUDIO_BASE_DIR + "sfx_door_bar_bell.ogg",
	"door_locked_rattle": AUDIO_BASE_DIR + "sfx_door_locked_rattle.ogg",
	"door_unlock_key": AUDIO_BASE_DIR + "sfx_door_unlock_key.ogg",
	"flashlight_click": AUDIO_BASE_DIR + "sfx_flashlight_click.ogg",
	"step_asphalt": AUDIO_BASE_DIR + "sfx_step_asphalt.ogg",
	"step_wood": AUDIO_BASE_DIR + "sfx_step_wood.ogg",
	"step_mud": AUDIO_BASE_DIR + "sfx_step_mud.ogg",
	"step_concrete": AUDIO_BASE_DIR + "sfx_step_concrete.ogg",
	"radio_static_burst": AUDIO_BASE_DIR + "sfx_radio_static_burst.ogg",
	"revolver_shot": AUDIO_BASE_DIR + "sfx_revolver_shot.ogg",
	"crowbar_hit": AUDIO_BASE_DIR + "sfx_crowbar_hit.ogg",
	"extraction_syringe": AUDIO_BASE_DIR + "sfx_extraction_syringe.ogg",
}

const ROOM_AMBIENCE_PATHS: Dictionary = {
	"ashpine_main_street": AUDIO_BASE_DIR + "amb_rain_fog_loop.ogg",
	"rusty_lantern_bar": AUDIO_BASE_DIR + "amb_bar_radio_static_loop.ogg",
	"coop_archive_shed": AUDIO_BASE_DIR + "amb_rain_fog_loop.ogg",
	"hillside_trail": AUDIO_BASE_DIR + "amb_rain_fog_loop.ogg",
}

var _sfx_player: AudioStreamPlayer = null
var _ambience_player: AudioStreamPlayer = null
var _current_ambience_path: String = ""
var _last_event: Dictionary = {}
var _players_built: bool = false


func _ready() -> void:
	name = "AudioHooksManager"
	ensure_players_built()


## Constrói os tocadores leves via código (idempotente, sem nós órfãos).
func ensure_players_built() -> void:
	if _players_built:
		return

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "SfxPlayer"
	add_child(_sfx_player)

	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "AmbiencePlayer"
	add_child(_ambience_player)

	_players_built = true


## Verifica de forma segura se um asset de áudio já está integrado no disco.
func has_audio_asset(res_path: String) -> bool:
	if res_path.is_empty():
		return false
	return ResourceLoader.exists(res_path)


## Resolve o caminho final de SFX, aplicando fallback oficial (concrete -> asphalt se ausente).
func resolve_sfx_path(sfx_id: String) -> String:
	if not SFX_PATHS.has(sfx_id):
		return ""
	var primary_path: String = str(SFX_PATHS[sfx_id])
	if sfx_id == "step_concrete" and not has_audio_asset(primary_path):
		return str(SFX_PATHS["step_asphalt"])
	return primary_path


## Dispara um efeito sonoro pelo ID canônico; degrada silenciosamente se o .ogg estiver pendente.
func play_sfx(sfx_id: String) -> Dictionary:
	ensure_players_built()
	var path: String = resolve_sfx_path(sfx_id)
	if path.is_empty():
		_last_event = {"ok": false, "played": false, "reason": "UNKNOWN_SFX_ID", "sfx_id": sfx_id, "path": ""}
		return _last_event.duplicate()

	if not has_audio_asset(path):
		_last_event = {"ok": true, "played": false, "reason": "ASSET_PENDING", "sfx_id": sfx_id, "path": path}
		return _last_event.duplicate()

	var stream: AudioStream = ResourceLoader.load(path) as AudioStream
	if stream == null:
		_last_event = {"ok": true, "played": false, "reason": "LOAD_FAILED", "sfx_id": sfx_id, "path": path}
		return _last_event.duplicate()

	_sfx_player.stream = stream
	_sfx_player.play()
	_last_event = {"ok": true, "played": true, "reason": "PLAYING", "sfx_id": sfx_id, "path": path}
	return _last_event.duplicate()


## Dispara passo de acordo com o piso da sala (asphalt, wood, concrete -> asphalt, mud).
func play_footstep(surface_type: String) -> Dictionary:
	var normalized: String = surface_type.strip_edges().to_lower()
	var sfx_id: String = "step_asphalt"
	match normalized:
		"wood":
			sfx_id = "step_wood"
		"mud":
			sfx_id = "step_mud"
		"concrete":
			sfx_id = "step_concrete"
		_:
			sfx_id = "step_asphalt"
	return play_sfx(sfx_id)


## Ajusta o loop ambiente da sala ativa; degrada silenciosamente se o .ogg estiver pendente.
func set_room_ambience(room_id: String) -> Dictionary:
	ensure_players_built()
	var path: String = str(ROOM_AMBIENCE_PATHS.get(room_id, ""))
	if path.is_empty():
		_ambience_player.stop()
		_current_ambience_path = ""
		_last_event = {"ok": true, "played": false, "reason": "NO_AMBIENCE_MAPPED", "room_id": room_id, "path": ""}
		return _last_event.duplicate()

	if not has_audio_asset(path):
		_ambience_player.stop()
		_current_ambience_path = ""
		_last_event = {"ok": true, "played": false, "reason": "ASSET_PENDING", "room_id": room_id, "path": path}
		return _last_event.duplicate()

	if _current_ambience_path == path and _ambience_player.playing:
		_last_event = {"ok": true, "played": true, "reason": "ALREADY_PLAYING", "room_id": room_id, "path": path}
		return _last_event.duplicate()

	var stream: AudioStream = ResourceLoader.load(path) as AudioStream
	if stream == null:
		_last_event = {"ok": true, "played": false, "reason": "LOAD_FAILED", "room_id": room_id, "path": path}
		return _last_event.duplicate()

	_ambience_player.stream = stream
	_ambience_player.play()
	_current_ambience_path = path
	_last_event = {"ok": true, "played": true, "reason": "PLAYING", "room_id": room_id, "path": path}
	return _last_event.duplicate()


## Interrompe todos os tocadores ativos.
func stop_all() -> void:
	if _sfx_player != null:
		_sfx_player.stop()
	if _ambience_player != null:
		_ambience_player.stop()
	_current_ambience_path = ""


## Retorna o último evento de áudio processado (útil para inspeção determinística em testes GUT).
func get_last_event() -> Dictionary:
	return _last_event.duplicate()
