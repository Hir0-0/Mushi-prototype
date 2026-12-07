class_name ClueData
extends RefCounted

## Modelo de domínio imutável representando uma pista coletável na investigação (Ciclo 3).

var clue_id: String = ""
var title: String = ""
var description: String = ""
var source: String = ""
var tags: Array[String] = []


func _init(config: Dictionary = {}) -> void:
	clue_id = str(config.get("clue_id", ""))
	title = str(config.get("title", "Pista"))
	description = str(config.get("description", ""))
	source = str(config.get("source", ""))

	var raw_tags: Variant = config.get("tags", [])
	if raw_tags is Array:
		for item: Variant in raw_tags:
			if item is String and not (item as String).is_empty():
				tags.append(item as String)


## Verifica se a pista possui identificador válido.
func is_valid() -> bool:
	return not clue_id.is_empty()


## Retorna representação serializável da pista para UI e testes.
func to_dict() -> Dictionary:
	return {
		"clue_id": clue_id,
		"title": title,
		"description": description,
		"source": source,
		"tags": tags.duplicate(),
	}
