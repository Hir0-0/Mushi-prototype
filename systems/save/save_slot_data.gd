class_name SaveSlotData
extends RefCounted

## Estrutura serializável que representa o estado salvo em um slot específico.
##
## Princípio REA: valida os dados na fronteira de entrada (from_dict) retornando
## um resultado estruturado {ok, error, data} em vez de aceitar JSON inválido silenciosamente.

const CURRENT_SCHEMA_VERSION: int = 1

var schema_version: int = CURRENT_SCHEMA_VERSION
var slot_id: int = 1
var saved_at_unix: int = 0
var scene_id: String = "test_room"
var player_position: Vector3 = Vector3.ZERO
var stats: Dictionary = {}


## Converte os dados do slot em um dicionário pronto para serialização JSON.
func to_dict() -> Dictionary:
	return {
		"schema_version": schema_version,
		"slot_id": slot_id,
		"saved_at_unix": saved_at_unix,
		"scene_id": scene_id,
		"player_position": {
			"x": player_position.x,
			"y": player_position.y,
			"z": player_position.z,
		},
		"stats": stats.duplicate(true),
	}


## Valida e reconstrói SaveSlotData a partir de um dicionário lido do disco.
## Retorna { "ok": bool, "error": String, "data": SaveSlotData }.
static func from_dict(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return {
			"ok": false,
			"error": "INVALID_PAYLOAD_TYPE",
			"data": null,
		}

	var dict: Dictionary = raw as Dictionary
	var required_keys: Array[String] = [
		"schema_version",
		"slot_id",
		"scene_id",
		"player_position",
		"stats",
	]
	for key: String in required_keys:
		if not dict.has(key):
			return {
				"ok": false,
				"error": "MISSING_FIELD:" + key,
				"data": null,
			}

	# Causa raiz (fix): validar tipos antes de converter com int()/float() evita erros de runtime com JSON corrompido.
	if not _is_number(dict["schema_version"]):
		return {
			"ok": false,
			"error": "INVALID_SCHEMA_VERSION",
			"data": null,
		}
	var version: int = int(dict["schema_version"])
	if version != CURRENT_SCHEMA_VERSION:
		return {
			"ok": false,
			"error": "UNSUPPORTED_SCHEMA_VERSION:" + str(version),
			"data": null,
		}

	if not _is_number(dict["slot_id"]) or int(dict["slot_id"]) < 1:
		return {
			"ok": false,
			"error": "INVALID_SLOT_ID",
			"data": null,
		}

	if dict.has("saved_at_unix") and not _is_number(dict["saved_at_unix"]):
		return {
			"ok": false,
			"error": "INVALID_TIMESTAMP",
			"data": null,
		}

	if not (dict["scene_id"] is String) or (dict["scene_id"] as String).is_empty():
		return {
			"ok": false,
			"error": "INVALID_SCENE_ID",
			"data": null,
		}

	var pos_raw: Variant = dict["player_position"]
	if not (pos_raw is Dictionary):
		return {
			"ok": false,
			"error": "INVALID_PLAYER_POSITION",
			"data": null,
		}
	var pos_dict: Dictionary = pos_raw as Dictionary
	if not (pos_dict.has("x") and pos_dict.has("y") and pos_dict.has("z")):
		return {
			"ok": false,
			"error": "INCOMPLETE_PLAYER_POSITION",
			"data": null,
		}
	if not (_is_number(pos_dict["x"]) and _is_number(pos_dict["y"]) and _is_number(pos_dict["z"])):
		return {
			"ok": false,
			"error": "INVALID_PLAYER_POSITION_COORDS",
			"data": null,
		}

	var stats_raw: Variant = dict["stats"]
	if not (stats_raw is Dictionary):
		return {
			"ok": false,
			"error": "INVALID_STATS_PAYLOAD",
			"data": null,
		}

	var slot: SaveSlotData = SaveSlotData.new()
	slot.schema_version = version
	slot.slot_id = int(dict["slot_id"])
	slot.saved_at_unix = int(dict.get("saved_at_unix", 0))
	slot.scene_id = dict["scene_id"] as String
	slot.player_position = Vector3(
		float(pos_dict["x"]),
		float(pos_dict["y"]),
		float(pos_dict["z"])
	)
	slot.stats = (stats_raw as Dictionary).duplicate(true)

	return {
		"ok": true,
		"error": "",
		"data": slot,
	}


static func _is_number(value: Variant) -> bool:
	return (value is int) or (value is float and is_finite(value as float))
