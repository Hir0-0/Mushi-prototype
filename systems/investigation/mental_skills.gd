class_name MentalSkills
extends RefCounted

## Modelo de domínio das 12 skills mentais (Disco Elysium-like) divididas em 4 categorias.
##
## Categorias oficiais do GDD:
## - Intelecto (INTELLECT): logic (Lógica), encyclopedia (Enciclopédia), rhetoric (Retórica)
## - Psique (PSYCHE): empathy (Empatia), authority (Autoridade), spiritual (Espiritual)
## - Físico (PHYSIQUE): endurance (Resistência), pain_threshold (Dor), strength (Força)
## - Motor (MOTORICS): haunting (Assombração), reaction_speed (Reação), perception (Percepção)
##
## Princípio REA: RefCounted puro, leitura defensiva em apply_dict() e rolagem determinística
## injetável (fixed_roll) para testes GUT reproduzíveis.

signal skills_changed(snapshot: Dictionary)

enum Category {
	INTELLECT,
	PSYCHE,
	PHYSIQUE,
	MOTORICS,
}

const DEFAULT_SKILL_LEVEL: int = 3
const MIN_SKILL_LEVEL: int = 1
const MAX_SKILL_LEVEL: int = 12

const LOW_SANITY_THRESHOLD: int = 50
const CRITICAL_SANITY_THRESHOLD: int = 25

## Catálogo imutável das 12 skills com categoria e nome em português para exibição.
const SKILL_DEFINITIONS: Dictionary = {
	"logic": {"category": Category.INTELLECT, "label": "Lógica"},
	"encyclopedia": {"category": Category.INTELLECT, "label": "Enciclopédia"},
	"rhetoric": {"category": Category.INTELLECT, "label": "Retórica"},
	"empathy": {"category": Category.PSYCHE, "label": "Empatia"},
	"authority": {"category": Category.PSYCHE, "label": "Autoridade"},
	"spiritual": {"category": Category.PSYCHE, "label": "Espiritual"},
	"endurance": {"category": Category.PHYSIQUE, "label": "Resistência"},
	"pain_threshold": {"category": Category.PHYSIQUE, "label": "Dor"},
	"strength": {"category": Category.PHYSIQUE, "label": "Força"},
	"haunting": {"category": Category.MOTORICS, "label": "Assombração"},
	"reaction_speed": {"category": Category.MOTORICS, "label": "Reação"},
	"perception": {"category": Category.MOTORICS, "label": "Percepção"},
}

var _levels: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(initial_levels: Dictionary = {}) -> void:
	_rng.randomize()
	for skill_id: String in SKILL_DEFINITIONS.keys():
		_levels[skill_id] = DEFAULT_SKILL_LEVEL
	if not initial_levels.is_empty():
		apply_dict(initial_levels)


## Retorna a lista ordenada das 12 chaves de skills oficiais.
static func get_all_skill_ids() -> Array[String]:
	var ids: Array[String] = []
	for key: Variant in SKILL_DEFINITIONS.keys():
		ids.append(str(key))
	return ids


## Verifica se um identificador de skill pertence ao catálogo oficial das 12 skills.
static func is_valid_skill(skill_id: String) -> bool:
	return SKILL_DEFINITIONS.has(skill_id)


## Retorna o rótulo legível da skill em português (ou o próprio ID como fallback).
static func get_skill_label(skill_id: String) -> String:
	if SKILL_DEFINITIONS.has(skill_id):
		return str(SKILL_DEFINITIONS[skill_id]["label"])
	return skill_id


## Retorna o nome da categoria em português para agrupamento no painel de skills.
static func get_category_label(category: int) -> String:
	match category:
		Category.INTELLECT:
			return "Intelecto"
		Category.PSYCHE:
			return "Psique"
		Category.PHYSIQUE:
			return "Físico"
		Category.MOTORICS:
			return "Motor"
		_:
			return "Outros"


## Retorna as 3 skills pertencentes a uma categoria específica.
static func get_skills_in_category(category: int) -> Array[String]:
	var result: Array[String] = []
	for skill_id: String in SKILL_DEFINITIONS.keys():
		if int(SKILL_DEFINITIONS[skill_id]["category"]) == category:
			result.append(skill_id)
	return result


## Calcula a penalidade em testes mentais causada pela queda de Sanidade.
## - Sanidade >= 50: 0
## - Sanidade 25..49: -1
## - Sanidade < 25: -2
static func get_sanity_check_penalty(sanity: int) -> int:
	if sanity < CRITICAL_SANITY_THRESHOLD:
		return 2
	if sanity < LOW_SANITY_THRESHOLD:
		return 1
	return 0


## Consulta o nível atual de uma skill (retorna 0 se skill_id for inválido).
func get_skill(skill_id: String) -> int:
	if not is_valid_skill(skill_id):
		return 0
	return int(_levels.get(skill_id, DEFAULT_SKILL_LEVEL))


## Define o nível de uma skill respeitando o intervalo [MIN_SKILL_LEVEL, MAX_SKILL_LEVEL].
func set_skill(skill_id: String, level: int) -> bool:
	if not is_valid_skill(skill_id):
		return false
	var clamped: int = clampi(level, MIN_SKILL_LEVEL, MAX_SKILL_LEVEL)
	if int(_levels.get(skill_id, DEFAULT_SKILL_LEVEL)) == clamped:
		return true
	_levels[skill_id] = clamped
	skills_changed.emit(to_dict())
	return true


## Executa uma checagem passiva (estilo Disco Elysium: nível + bônus passivo 6 - penalidade >= dificuldade).
## Não usa RNG; dispara automaticamente ao observar pistas ou entrar em nós de diálogo.
func check_passive(skill_id: String, difficulty: int, sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> Dictionary:
	if not is_valid_skill(skill_id):
		return {
			"ok": false,
			"error": "UNKNOWN_SKILL_ID:" + skill_id,
			"passed": false,
			"skill_id": skill_id,
		}

	var level: int = get_skill(skill_id)
	var penalty: int = get_sanity_check_penalty(sanity)
	var effective_score: int = level + 6 - penalty
	var passed: bool = effective_score >= difficulty

	return {
		"ok": true,
		"error": "",
		"passed": passed,
		"skill_id": skill_id,
		"skill_label": get_skill_label(skill_id),
		"skill_level": level,
		"sanity_penalty": penalty,
		"effective_score": effective_score,
		"difficulty": difficulty,
	}


## Executa um teste ativo de skill: 2d6 + nível - penalidade de Sanidade >= dificuldade.
## Passe fixed_roll (entre 2 e 12) em testes automatizados para determinismo total.
func roll_active_check(
	skill_id: String,
	difficulty: int,
	sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	fixed_roll: int = -1
) -> Dictionary:
	if not is_valid_skill(skill_id):
		return {
			"ok": false,
			"error": "UNKNOWN_SKILL_ID:" + skill_id,
			"passed": false,
			"skill_id": skill_id,
		}

	var roll_total: int = 0
	if fixed_roll >= 0:
		roll_total = clampi(fixed_roll, 2, 12)
	else:
		roll_total = _rng.randi_range(1, 6) + _rng.randi_range(1, 6)

	var level: int = get_skill(skill_id)
	var penalty: int = get_sanity_check_penalty(sanity)
	var total: int = roll_total + level - penalty

	# Regra clássica 2d6: 2 (olhos de cobra) sempre falha; 12 (duplo 6) sempre passa.
	var passed: bool = false
	if roll_total == 2:
		passed = false
	elif roll_total == 12:
		passed = true
	else:
		passed = total >= difficulty

	return {
		"ok": true,
		"error": "",
		"passed": passed,
		"skill_id": skill_id,
		"skill_label": get_skill_label(skill_id),
		"roll": roll_total,
		"skill_level": level,
		"sanity_penalty": penalty,
		"total": total,
		"difficulty": difficulty,
	}


## Exporta os níveis das 12 skills como Dictionary pronto para JSON v2.
func to_dict() -> Dictionary:
	return _levels.duplicate(true)


## Restaura os níveis de skills com leitura defensiva (tolera chaves faltantes/inválidas sem crash).
func apply_dict(data: Dictionary) -> void:
	for skill_id: String in SKILL_DEFINITIONS.keys():
		var fallback: int = DEFAULT_SKILL_LEVEL
		if data.has(skill_id) and SaveSchemaMigrator.is_integer_number(data[skill_id]):
			_levels[skill_id] = clampi(int(data[skill_id]), MIN_SKILL_LEVEL, MAX_SKILL_LEVEL)
		else:
			_levels[skill_id] = fallback
	skills_changed.emit(to_dict())
