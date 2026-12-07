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

	var version: int = int(dict["schema_version"])
	if version != CURRENT_SCHEMA_VERSION:
		return {
			"ok": false,
			"error": "UNSUPPORTED_SCHEMA_VERSION:" + str(version),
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
	slot.scene_id = str(dict["scene_id"])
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
