class_name SceneRouter
extends Node

## Gerenciador central de transição de cenas/salas construídas via código.
##
## Princípio REA: dono único do ciclo de vida da sala ativa dentro de um nó contêiner,
## evitando duplicação de salas ou nós órfãos durante transições.

signal scene_changed(previous_scene_id: String, new_scene_id: String, scene_node: Node)

var _container: Node = null
var _registry: Dictionary = {}
var _current_scene_id: String = ""
var _current_scene_node: Node = null


## Define o nó contêiner onde as cenas ativas serão anexadas.
func configure(container: Node) -> void:
	_container = container


## Registra um construtor (Callable que retorna Node) para um identificador de cena.
func register_scene(scene_id: String, builder: Callable) -> void:
	if scene_id.is_empty() or not builder.is_valid():
		return
	_registry[scene_id] = builder


## Remove um identificador específico do registro de cenas (sem alterar a sala ativa em exibição).
func unregister_scene(scene_id: String) -> bool:
	if not _registry.has(scene_id):
		return false
	_registry.erase(scene_id)
	return true


## Remove todas as cenas registradas cujo ID inicia com prefix (ex.: "proc_room_"),
## evitando salas fantasma ao trocar de seed e preservando test_room/secondary_room.
func unregister_scenes_with_prefix(prefix: String) -> int:
	if prefix.is_empty():
		return 0
	var to_remove: Array[String] = []
	for key_var: Variant in _registry.keys():
		var key: String = str(key_var)
		if key.begins_with(prefix):
			to_remove.append(key)
	for key: String in to_remove:
		_registry.erase(key)
	return to_remove.size()


## Verifica se determinado identificador de cena está registrado.
func has_scene(scene_id: String) -> bool:
	return _registry.has(scene_id)


## Realiza a transição controlada para a cena solicitada.
## Retorna resultado estruturado: { "ok": bool, "error": String, "scene_id": String, "node": Node }.
func transition_to(scene_id: String) -> Dictionary:
	if _container == null:
		return {
			"ok": false,
			"error": "ROUTER_CONTAINER_NOT_CONFIGURED",
			"scene_id": _current_scene_id,
			"node": null,
		}

	if not _registry.has(scene_id):
		return {
			"ok": false,
			"error": "UNKNOWN_SCENE_ID:" + scene_id,
			"scene_id": _current_scene_id,
			"node": null,
		}

	var builder: Callable = _registry[scene_id] as Callable
	var next_node_variant: Variant = builder.call()
	if not (next_node_variant is Node):
		return {
			"ok": false,
			"error": "INVALID_SCENE_BUILDER_RESULT",
			"scene_id": _current_scene_id,
			"node": null,
		}

	var next_node: Node = next_node_variant as Node
	var previous_id: String = _current_scene_id

	# Remove e agenda liberação segura da cena anterior antes de anexar a nova.
	clear_current_scene()

	_container.add_child(next_node)
	_current_scene_id = scene_id
	_current_scene_node = next_node

	scene_changed.emit(previous_id, _current_scene_id, _current_scene_node)

	return {
		"ok": true,
		"error": "",
		"scene_id": _current_scene_id,
		"node": _current_scene_node,
	}


## Remove a cena ativa do contêiner e libera sua memória de forma segura.
func clear_current_scene() -> void:
	if _current_scene_node != null and is_instance_valid(_current_scene_node):
		if _current_scene_node.get_parent() != null:
			_current_scene_node.get_parent().remove_child(_current_scene_node)
		_current_scene_node.queue_free()
	_current_scene_node = null
	_current_scene_id = ""


## Retorna o identificador da cena atualmente ativa (ou string vazia se nenhuma).
func get_current_scene_id() -> String:
	return _current_scene_id


## Retorna o nó raiz da cena atualmente ativa (ou null).
func get_current_scene_node() -> Node:
	return _current_scene_node
