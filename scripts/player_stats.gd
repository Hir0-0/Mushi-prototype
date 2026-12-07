class_name PlayerStats
extends RefCounted

## Modelo de domínio que concentra os recursos principais do protagonista:
## HP (vida), Stamina (energia física), Sanidade (estabilidade mental) e AP (Action Points).
##
## Princípio REA: este objeto é o dono único desses valores e não depende da árvore de cenas
## (SceneTree) nem de UI, permitindo testes unitários puros e reutilização entre sistemas.

signal stats_changed(snapshot: Dictionary)

const DEFAULT_MAX_HP: int = 100
const DEFAULT_MAX_STAMINA: int = 100
const DEFAULT_MAX_SANITY: int = 100
const DEFAULT_MAX_AP: int = 4

var max_hp: int = DEFAULT_MAX_HP
var hp: int = DEFAULT_MAX_HP

var max_stamina: int = DEFAULT_MAX_STAMINA
var stamina: int = DEFAULT_MAX_STAMINA

var max_sanity: int = DEFAULT_MAX_SANITY
var sanity: int = DEFAULT_MAX_SANITY

var max_ap: int = DEFAULT_MAX_AP
var ap: int = DEFAULT_MAX_AP


## Atualiza o HP garantindo que fique sempre no intervalo [0, max_hp] e notifica ouvintes.
func set_hp(value: int) -> void:
	var clamped: int = clampi(value, 0, max_hp)
	if clamped == hp:
		return
	hp = clamped
	stats_changed.emit(to_dict())


## Atualiza a Stamina garantindo que fique sempre no intervalo [0, max_stamina].
func set_stamina(value: int) -> void:
	var clamped: int = clampi(value, 0, max_stamina)
	if clamped == stamina:
		return
	stamina = clamped
	stats_changed.emit(to_dict())


## Atualiza a Sanidade garantindo que fique sempre no intervalo [0, max_sanity].
func set_sanity(value: int) -> void:
	var clamped: int = clampi(value, 0, max_sanity)
	if clamped == sanity:
		return
	sanity = clamped
	stats_changed.emit(to_dict())


## Atualiza os pontos de ação (AP) garantindo que fiquem no intervalo [0, max_ap].
func set_ap(value: int) -> void:
	var clamped: int = clampi(value, 0, max_ap)
	if clamped == ap:
		return
	ap = clamped
	stats_changed.emit(to_dict())


## Retorna uma cópia estruturada dos atributos para UI, combate e persistência de save.
func to_dict() -> Dictionary:
	return {
		"hp": hp,
		"max_hp": max_hp,
		"stamina": stamina,
		"max_stamina": max_stamina,
		"sanity": sanity,
		"max_sanity": max_sanity,
		"ap": ap,
		"max_ap": max_ap,
	}


## Aplica um dicionário (ex.: vindo de um arquivo de save) respeitando limites seguros.
func apply_dict(data: Dictionary) -> void:
	# Causa raiz (fix): evita erro de runtime ao converter campos nulos ou não numéricos vindos de JSON.
	max_hp = maxi(1, _read_int(data, "max_hp", DEFAULT_MAX_HP))
	hp = clampi(_read_int(data, "hp", max_hp), 0, max_hp)

	max_stamina = maxi(1, _read_int(data, "max_stamina", DEFAULT_MAX_STAMINA))
	stamina = clampi(_read_int(data, "stamina", max_stamina), 0, max_stamina)

	max_sanity = maxi(1, _read_int(data, "max_sanity", DEFAULT_MAX_SANITY))
	sanity = clampi(_read_int(data, "sanity", max_sanity), 0, max_sanity)

	max_ap = maxi(1, _read_int(data, "max_ap", DEFAULT_MAX_AP))
	ap = clampi(_read_int(data, "ap", max_ap), 0, max_ap)

	stats_changed.emit(to_dict())


## Cria uma nova instância de PlayerStats já preenchida a partir de um dicionário.
static func from_dict(data: Dictionary) -> PlayerStats:
	var stats: PlayerStats = PlayerStats.new()
	stats.apply_dict(data)
	return stats


func _read_int(data: Dictionary, key: String, fallback: int) -> int:
	if not data.has(key):
		return fallback
	var raw: Variant = data[key]
	if raw is int or (raw is float and is_finite(raw as float)):
		return int(raw)
	return fallback
