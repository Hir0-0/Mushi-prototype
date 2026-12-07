class_name SaveManager
extends RefCounted

## Gerenciador de save multi-slot (stub funcional do Ciclo 1 usando JSON).
##
## Princípios REA aplicados:
## - Dono único de leitura/escrita/remoção de arquivos de save.
## - Diretório base injetável no construtor, permitindo testes isolados sem sujar saves reais.
## - Falha explícita (fail-closed): toda operação retorna { "ok", "error", "data" }.

const DEFAULT_SAVE_DIR: String = "user://saves"
const DEFAULT_MAX_SLOTS: int = 3

var base_dir: String = DEFAULT_SAVE_DIR
var max_slots: int = DEFAULT_MAX_SLOTS


func _init(save_dir: String = DEFAULT_SAVE_DIR, slot_limit: int = DEFAULT_MAX_SLOTS) -> void:
	base_dir = save_dir.trim_suffix("/")
	max_slots = maxi(1, slot_limit)


## Verifica se o número do slot está dentro do intervalo permitido [1, max_slots].
func is_valid_slot(slot_id: int) -> bool:
	return slot_id >= 1 and slot_id <= max_slots


## Monta o caminho absoluto (user://...) do arquivo JSON correspondente ao slot.
func get_slot_path(slot_id: int) -> String:
	return "%s/slot_%d.json" % [base_dir, slot_id]


## Retorna true se o arquivo físico daquele slot existe no disco.
func slot_exists(slot_id: int) -> bool:
	if not is_valid_slot(slot_id):
		return false
	return FileAccess.file_exists(get_slot_path(slot_id))


## Grava os dados do slot em JSON formatado.
## Retorna { "ok": bool, "error": String, "data": SaveSlotData }.
func save_slot(slot_id: int, slot_data: SaveSlotData) -> Dictionary:
	if not is_valid_slot(slot_id):
		return {
			"ok": false,
			"error": "INVALID_SLOT_ID",
			"data": null,
		}

	if slot_data == null:
		return {
			"ok": false,
			"error": "NULL_SLOT_DATA",
			"data": null,
		}

	var dir_err: Error = DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(base_dir)
	)
	if dir_err != OK:
		return {
			"ok": false,
			"error": "DIR_CREATE_FAILED:" + error_string(dir_err),
			"data": null,
		}

	slot_data.slot_id = slot_id
	slot_data.schema_version = SaveSlotData.CURRENT_SCHEMA_VERSION
	if slot_data.saved_at_unix <= 0:
		slot_data.saved_at_unix = int(Time.get_unix_time_from_system())

	var payload_json: String = JSON.stringify(slot_data.to_dict(), "\t")
	var path: String = get_slot_path(slot_id)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {
			"ok": false,
			"error": "FILE_OPEN_WRITE_FAILED:" + error_string(FileAccess.get_open_error()),
			"data": null,
		}

	file.store_string(payload_json)
	file.flush()
	file.close()

	return {
		"ok": true,
		"error": "",
		"data": slot_data,
	}


## Lê e valida um slot salvo no disco.
## Retorna { "ok": bool, "error": String, "data": SaveSlotData }.
func load_slot(slot_id: int) -> Dictionary:
	if not is_valid_slot(slot_id):
		return {
			"ok": false,
			"error": "INVALID_SLOT_ID",
			"data": null,
		}

	var path: String = get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return {
			"ok": false,
			"error": "SLOT_NOT_FOUND",
			"data": null,
		}

	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {
			"ok": false,
			"error": "FILE_OPEN_READ_FAILED:" + error_string(FileAccess.get_open_error()),
			"data": null,
		}

	var raw_text: String = file.get_as_text()
	file.close()

	var json: JSON = JSON.new()
	var parse_err: Error = json.parse(raw_text)
	if parse_err != OK:
		return {
			"ok": false,
			"error": "CORRUPTED_JSON:" + json.get_error_message(),
			"data": null,
		}

	return SaveSlotData.from_dict(json.data)


## Remove o arquivo de save de um slot (mesmo que o conteúdo esteja corrompido).
## Retorna { "ok": bool, "error": String, "data": Dictionary }.
func delete_slot(slot_id: int) -> Dictionary:
	if not is_valid_slot(slot_id):
		return {
			"ok": false,
			"error": "INVALID_SLOT_ID",
			"data": null,
		}

	var path: String = get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return {
			"ok": true,
			"error": "",
			"data": {"deleted": false},
		}

	var remove_err: Error = DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if remove_err != OK:
		return {
			"ok": false,
			"error": "DELETE_FAILED:" + error_string(remove_err),
			"data": null,
		}

	return {
		"ok": true,
		"error": "",
		"data": {"deleted": true},
	}


## Carrega um slot existente, aplica migração de schema se necessário e regrava no formato atual (v2).
## Retorna { "ok": bool, "error": String, "data": SaveSlotData }.
func migrate_slot_on_disk(slot_id: int) -> Dictionary:
	var loaded: Dictionary = load_slot(slot_id)
	if not bool(loaded.get("ok", false)):
		return loaded
	var slot_data: SaveSlotData = loaded["data"] as SaveSlotData
	return save_slot(slot_id, slot_data)


## Lista o resumo de todos os slots configurados (1..max_slots), útil para tela de Load/Save.
func list_slots() -> Array[Dictionary]:
	var summaries: Array[Dictionary] = []
	for slot_id: int in range(1, max_slots + 1):
		if not slot_exists(slot_id):
			summaries.append({
				"slot_id": slot_id,
				"exists": false,
				"corrupted": false,
				"schema_version": 0,
				"saved_at_unix": 0,
				"scene_id": "",
				"error": "",
			})
			continue

		var loaded: Dictionary = load_slot(slot_id)
		if loaded["ok"]:
			var data: SaveSlotData = loaded["data"] as SaveSlotData
			summaries.append({
				"slot_id": slot_id,
				"exists": true,
				"corrupted": false,
				"schema_version": data.schema_version,
				"saved_at_unix": data.saved_at_unix,
				"scene_id": data.scene_id,
				"error": "",
			})
		else:
			summaries.append({
				"slot_id": slot_id,
				"exists": true,
				"corrupted": true,
				"schema_version": 0,
				"saved_at_unix": 0,
				"scene_id": "",
				"error": str(loaded["error"]),
			})
	return summaries
