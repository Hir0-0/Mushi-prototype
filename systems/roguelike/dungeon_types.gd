class_name DungeonTypes
extends RefCounted

## Tipos, enums e utilitários puros para geração procedural e inventário (Ciclo 4).
##
## Princípio REA: domínio puro (RefCounted) sem dependência de SceneTree ou UI.

enum RoomType {
	SAFE_HUB,
	EXPLORATION,
	DANGER_ZONE,
	LOOT_CHAMBER,
	BOSS_LAIR,
}

enum Direction {
	NORTH,
	SOUTH,
	EAST,
	WEST,
}

enum ItemCategory {
	CONSUMABLE,
	MATERIAL,
	KEY_ITEM,
	COMBAT_TOOL,
}

const PROC_ROOM_PREFIX: String = "proc_room_"

const DIRECTION_KEYS: Array[String] = ["north", "south", "east", "west"]


## Converte chave textual de direção ("north"/"south"/"east"/"west") na direção oposta.
static func opposite_direction_key(dir_key: String) -> String:
	match dir_key:
		"north":
			return "south"
		"south":
			return "north"
		"east":
			return "west"
		"west":
			return "east"
		_:
			return ""


## Converte chave textual de direção em deslocamento no grid 2D (norte = y - 1, leste = x + 1).
static func direction_key_to_offset(dir_key: String) -> Vector2i:
	match dir_key:
		"north":
			return Vector2i(0, -1)
		"south":
			return Vector2i(0, 1)
		"east":
			return Vector2i(1, 0)
		"west":
			return Vector2i(-1, 0)
		_:
			return Vector2i.ZERO


## Rótulo legível da direção em português para o painel de mapa.
static func direction_key_to_label(dir_key: String) -> String:
	match dir_key:
		"north":
			return "Norte"
		"south":
			return "Sul"
		"east":
			return "Leste"
		"west":
			return "Oeste"
		_:
			return dir_key


## Rótulo legível do tipo de sala em português para o mapa e HUD.
static func room_type_to_label(room_type: int) -> String:
	match room_type:
		RoomType.SAFE_HUB:
			return "Base Segura"
		RoomType.EXPLORATION:
			return "Exploração"
		RoomType.DANGER_ZONE:
			return "Zona de Perigo"
		RoomType.LOOT_CHAMBER:
			return "Sala de Suprimentos"
		RoomType.BOSS_LAIR:
			return "Ninho do Chefe"
		_:
			return "Desconhecida"


## Rótulo legível da categoria de item em português para o Inventário.
static func item_category_to_label(category: int) -> String:
	match category:
		ItemCategory.CONSUMABLE:
			return "Consumível"
		ItemCategory.MATERIAL:
			return "Material"
		ItemCategory.KEY_ITEM:
			return "Item-Chave"
		ItemCategory.COMBAT_TOOL:
			return "Combate"
		_:
			return "Outro"


## Verifica se um identificador de sala pertence à geração procedural.
static func is_procedural_room_id(room_id: String) -> bool:
	return room_id.begins_with(PROC_ROOM_PREFIX)
