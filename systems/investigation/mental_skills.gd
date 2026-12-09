class_name MentalSkills
extends RefCounted

## Modelo de domínio das 12 skills mentais contaminadas oficiais (GAMEPLAY.md §5).
##
## 4 Pilares × 3 Skills:
## - Intelecto (O Cálculo na Ruína): mycelium_trail, plague_taxonomy, ash_memory
## - Psique (O Espelho da Culpa): pack_scent, hive_hum, badge_voice
## - Físico (A Carne no Limiar): subsoil_breath, carapace_and_bone, chemical_thirst
## - Motor (O Gesto e a Retícula): lantern_reflex, surgical_hand, shadow_step
##
## Princípio REA + Ressalva 2 (Issue #6):
## - Preserva retrocompatibilidade total com saves v1/v2/v3 via LEGACY_SKILL_ALIASES e resolve_skill_id().
## - Em apply_dict(), chaves canônicas sempre têm precedência sobre aliases legados.
## - to_dict() exporta exclusivamente as 12 chaves canônicas oficiais.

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

## Catálogo imutável das 12 skills contaminadas oficiais do Ciclo Criativo 0.
const SKILL_DEFINITIONS: Dictionary = {
	"mycelium_trail": {"category": Category.INTELLECT, "label": "Rastro de Micélio"},
	"plague_taxonomy": {"category": Category.INTELLECT, "label": "Taxonomia da Praga"},
	"ash_memory": {"category": Category.INTELLECT, "label": "Memória de Cinza"},
	"pack_scent": {"category": Category.PSYCHE, "label": "Faro de Matilha"},
	"hive_hum": {"category": Category.PSYCHE, "label": "Zumbido de Colmeia"},
	"badge_voice": {"category": Category.PSYCHE, "label": "Voz de Distintivo"},
	"subsoil_breath": {"category": Category.PHYSIQUE, "label": "Fôlego de Subsolo"},
	"carapace_and_bone": {"category": Category.PHYSIQUE, "label": "Couraça e Osso"},
	"chemical_thirst": {"category": Category.PHYSIQUE, "label": "Sede Química"},
	"lantern_reflex": {"category": Category.MOTORICS, "label": "Reflexo de Lanterna"},
	"surgical_hand": {"category": Category.MOTORICS, "label": "Mão Cirúrgica"},
	"shadow_step": {"category": Category.MOTORICS, "label": "Passo de Sombra"},
}

## Mapa de aliases legados (Ciclo 3) -> IDs canônicos oficiais para retrocompatibilidade de saves v1/v2/v3.
const LEGACY_SKILL_ALIASES: Dictionary = {
	"logic": "mycelium_trail",
	"encyclopedia": "plague_taxonomy",
	"rhetoric": "ash_memory",
	"empathy": "pack_scent",
	"spiritual": "hive_hum",
	"authority": "badge_voice",
	"endurance": "subsoil_breath",
	"pain_threshold": "carapace_and_bone",
	"strength": "chemical_thirst",
	"reaction_speed": "lantern_reflex",
	"perception": "surgical_hand",
	"haunting": "shadow_step",
}

var _levels: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(initial_levels: Dictionary = {}) -> void:
	_rng.randomize()
	for skill_id: String in SKILL_DEFINITIONS.keys():
		_levels[skill_id] = DEFAULT_SKILL_LEVEL
	if not initial_levels.is_empty():
		apply_dict(initial_levels)


## Normaliza qualquer ID de skill (canônico ou alias legado do Ciclo 3) na fronteira.
## Retorna "" caso o ID não pertença às 12 skills oficiais nem aos aliases legados.
static func resolve_skill_id(skill_id: String) -> String:
	if SKILL_DEFINITIONS.has(skill_id):
		return skill_id
	if LEGACY_SKILL_ALIASES.has(skill_id):
		return str(LEGACY_SKILL_ALIASES[skill_id])
	return ""


## Retorna a lista ordenada das 12 chaves canônicas oficiais.
static func get_all_skill_ids() -> Array[String]:
	var ids: Array[String] = []
	for key: Variant in SKILL_DEFINITIONS.keys():
		ids.append(str(key))
	return ids


## Verifica se um identificador (canônico ou alias legado) corresponde a uma skill válida.
static func is_valid_skill(skill_id: String) -> bool:
	return not resolve_skill_id(skill_id).is_empty()


## Retorna o rótulo oficial em português da skill (aceitando canônico ou alias legado).
static func get_skill_label(skill_id: String) -> String:
	var canonical: String = resolve_skill_id(skill_id)
	if not canonical.is_empty():
		return str(SKILL_DEFINITIONS[canonical]["label"])
	return skill_id


## Retorna o nome do pilar em português para agrupamento no painel de skills.
static func get_category_label(category: int) -> String:
	match category:
		Category.INTELLECT:
			return "Intelecto (O Cálculo na Ruína)"
		Category.PSYCHE:
			return "Psique (O Espelho da Culpa)"
		Category.PHYSIQUE:
			return "Físico (A Carne no Limiar)"
		Category.MOTORICS:
			return "Motor (O Gesto e a Retícula)"
		_:
			return "Outros"


## Retorna as 3 skills canônicas pertencentes a um pilar específico.
static func get_skills_in_category(category: int) -> Array[String]:
	var result: Array[String] = []
	for skill_id: String in SKILL_DEFINITIONS.keys():
		if int(SKILL_DEFINITIONS[skill_id]["category"]) == category:
			result.append(skill_id)
	return result


## Delega ao dono único SanityRules o cálculo da penalidade de Sanidade em testes mentais.
static func get_sanity_check_penalty(
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> int:
	return SanityRules.get_skill_check_penalty(sanity, max_sanity)


## Consulta o nível atual de uma skill (aceita ID canônico ou alias legado).
func get_skill(skill_id: String) -> int:
	var canonical: String = resolve_skill_id(skill_id)
	if canonical.is_empty():
		return 0
	return int(_levels.get(canonical, DEFAULT_SKILL_LEVEL))


## Define o nível de uma skill respeitando [MIN_SKILL_LEVEL, MAX_SKILL_LEVEL].
func set_skill(skill_id: String, level: int) -> bool:
	var canonical: String = resolve_skill_id(skill_id)
	if canonical.is_empty():
		return false
	var clamped: int = clampi(level, MIN_SKILL_LEVEL, MAX_SKILL_LEVEL)
	if int(_levels.get(canonical, DEFAULT_SKILL_LEVEL)) == clamped:
		return true
	_levels[canonical] = clamped
	skills_changed.emit(to_dict())
	return true


## Executa uma checagem passiva (nível + 6 - penalidade de Sanidade >= dificuldade).
## Inclui o sinalizador unreliable (Actéon) quando Sanidade < 50%.
func check_passive(
	skill_id: String,
	difficulty: int,
	sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> Dictionary:
	var canonical: String = resolve_skill_id(skill_id)
	if canonical.is_empty():
		return {
			"ok": false,
			"error": "UNKNOWN_SKILL_ID:" + skill_id,
			"passed": false,
			"skill_id": skill_id,
		}

	var level: int = get_skill(canonical)
	var penalty: int = get_sanity_check_penalty(sanity, max_sanity)
	var effective_score: int = level + 6 - penalty
	var passed: bool = effective_score >= difficulty

	return {
		"ok": true,
		"error": "",
		"passed": passed,
		"skill_id": canonical,
		"skill_label": get_skill_label(canonical),
		"skill_level": level,
		"sanity_penalty": penalty,
		"unreliable": SanityRules.are_skills_unreliable(sanity, max_sanity),
		"effective_score": effective_score,
		"difficulty": difficulty,
	}


## Executa um teste ativo: 2d6 + nível - penalidade de Sanidade >= dificuldade.
## Passe fixed_roll (entre 2 e 12) em testes automatizados para determinismo total.
func roll_active_check(
	skill_id: String,
	difficulty: int,
	sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	fixed_roll: int = -1,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> Dictionary:
	var canonical: String = resolve_skill_id(skill_id)
	if canonical.is_empty():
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

	var level: int = get_skill(canonical)
	var penalty: int = get_sanity_check_penalty(sanity, max_sanity)
	var total: int = roll_total + level - penalty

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
		"skill_id": canonical,
		"skill_label": get_skill_label(canonical),
		"roll": roll_total,
		"skill_level": level,
		"sanity_penalty": penalty,
		"unreliable": SanityRules.are_skills_unreliable(sanity, max_sanity),
		"total": total,
		"difficulty": difficulty,
	}


## Exporta EXCLUSIVAMENTE as 12 chaves canônicas oficiais para persistência JSON v3.
func to_dict() -> Dictionary:
	return _levels.duplicate(true)


## Restaura níveis de skills com leitura defensiva e precedência estrita da chave canônica
## sobre aliases legados quando ambos estiverem presentes no mesmo payload (Ressalva 2).
func apply_dict(data: Dictionary) -> void:
	for skill_id: String in SKILL_DEFINITIONS.keys():
		_levels[skill_id] = DEFAULT_SKILL_LEVEL

	# Passo 1: aplica aliases legados válidos (retrocompatibilidade de saves v1/v2/v3).
	for legacy_key: String in LEGACY_SKILL_ALIASES.keys():
		if data.has(legacy_key) and SaveSchemaMigrator.is_integer_number(data[legacy_key]):
			var canonical: String = str(LEGACY_SKILL_ALIASES[legacy_key])
			_levels[canonical] = clampi(int(data[legacy_key]), MIN_SKILL_LEVEL, MAX_SKILL_LEVEL)

	# Passo 2: aplica chaves canônicas oficiais (sempre vencem sobre qualquer alias legado).
	for skill_id: String in SKILL_DEFINITIONS.keys():
		if data.has(skill_id) and SaveSchemaMigrator.is_integer_number(data[skill_id]):
			_levels[skill_id] = clampi(int(data[skill_id]), MIN_SKILL_LEVEL, MAX_SKILL_LEVEL)

	skills_changed.emit(to_dict())
