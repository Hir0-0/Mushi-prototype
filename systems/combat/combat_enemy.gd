class_name CombatEnemy
extends RefCounted

## Modelo de domínio de um inimigo participante de um encontro 1vN (Ciclo 2).
##
## Mantém vida, dano físico e mental (Sanidade), multiplicador de ponto fraco e
## afinidades elementais (fraquezas e resistências).

var enemy_id: String = ""
var display_name: String = ""
var max_hp: int = 50
var hp: int = 50
var attack_damage: int = 10
var sanity_damage: int = 8
var weak_point_multiplier: float = CombatTypes.DEFAULT_WEAK_POINT_MULTIPLIER
var weaknesses: Array[int] = []
var resistances: Array[int] = []


func _init(config: Dictionary = {}) -> void:
	enemy_id = str(config.get("enemy_id", "enemy_0"))
	display_name = str(config.get("display_name", "Inimigo"))
	max_hp = maxi(1, int(config.get("max_hp", 50)))
	hp = clampi(int(config.get("hp", max_hp)), 0, max_hp)
	attack_damage = maxi(0, int(config.get("attack_damage", 10)))
	sanity_damage = maxi(0, int(config.get("sanity_damage", 8)))
	weak_point_multiplier = maxf(1.0, float(config.get("weak_point_multiplier", CombatTypes.DEFAULT_WEAK_POINT_MULTIPLIER)))

	var raw_weaknesses: Variant = config.get("weaknesses", [])
	if raw_weaknesses is Array:
		for item: Variant in raw_weaknesses:
			weaknesses.append(int(item))

	var raw_resistances: Variant = config.get("resistances", [])
	if raw_resistances is Array:
		for item: Variant in raw_resistances:
			resistances.append(int(item))


## Indica se o inimigo ainda está ativo no combate.
func is_alive() -> bool:
	return hp > 0


## Aplica dano considerando elemento, ponto fraco FPS e penalidade de sanidade do atacante.
## Retorna um breakdown detalhado para UI, logs e testes automatizados.
func apply_damage(
	base_damage: int,
	element: int,
	hit_weak_point: bool,
	sanity_multiplier: float = 1.0
) -> Dictionary:
	if not is_alive():
		return {
			"final_damage": 0,
			"hit_weak_point": hit_weak_point,
			"element_multiplier": 1.0,
			"sanity_multiplier": sanity_multiplier,
			"remaining_hp": 0,
			"killed": false,
		}

	var element_mult: float = CombatTypes.get_element_multiplier(element, weaknesses, resistances)
	var weak_mult: float = weak_point_multiplier if hit_weak_point else 1.0
	var raw_damage: float = float(maxi(0, base_damage)) * element_mult * weak_mult * maxf(0.0, sanity_multiplier)
	var final_damage: int = maxi(1, int(round(raw_damage))) if base_damage > 0 else 0

	hp = maxi(0, hp - final_damage)
	return {
		"final_damage": final_damage,
		"hit_weak_point": hit_weak_point,
		"element_multiplier": element_mult,
		"sanity_multiplier": sanity_multiplier,
		"remaining_hp": hp,
		"killed": hp == 0,
	}


## Exporta um snapshot seguro do inimigo para a UI e testes.
func to_dict() -> Dictionary:
	var weakness_labels: Array[String] = []
	for w: int in weaknesses:
		weakness_labels.append(CombatTypes.element_to_label(w))
	var resistance_labels: Array[String] = []
	for r: int in resistances:
		resistance_labels.append(CombatTypes.element_to_label(r))

	return {
		"enemy_id": enemy_id,
		"display_name": display_name,
		"hp": hp,
		"max_hp": max_hp,
		"alive": is_alive(),
		"attack_damage": attack_damage,
		"sanity_damage": sanity_damage,
		"weaknesses": weaknesses.duplicate(),
		"resistances": resistances.duplicate(),
		"weakness_labels": weakness_labels,
		"resistance_labels": resistance_labels,
	}


## Fábrica stub: Operário Esporulado (fraco a Fogo, resistente a Tóxico).
static func create_sporling_worker(id: String = "sporling_1") -> CombatEnemy:
	return CombatEnemy.new({
		"enemy_id": id,
		"display_name": "Operário Esporulado",
		"max_hp": 60,
		"attack_damage": 12,
		"sanity_damage": 10,
		"weak_point_multiplier": 2.0,
		"weaknesses": [CombatTypes.Element.FIRE],
		"resistances": [CombatTypes.Element.TOXIC],
	})


## Fábrica stub: Carapaça Espreitadora (resistente a Físico, fraco a Elétrico).
static func create_carapace_stalker(id: String = "stalker_1") -> CombatEnemy:
	return CombatEnemy.new({
		"enemy_id": id,
		"display_name": "Carapaça Espreitadora",
		"max_hp": 70,
		"attack_damage": 16,
		"sanity_damage": 12,
		"weak_point_multiplier": 2.0,
		"weaknesses": [CombatTypes.Element.ELECTRIC],
		"resistances": [CombatTypes.Element.PHYSICAL],
	})
