class_name CombatTypes
extends RefCounted

## Tipos, enums e regras matemáticas puras do sistema de combate (Ciclo 2).
##
## Princípio REA: nenhuma dependência de SceneTree, nós 3D ou UI — apenas domínio puro
## facilmente testável e reutilizável por CombatEnemy, CombatManager e CombatHUD.

enum Element {
	PHYSICAL,
	FIRE,
	TOXIC,
	ELECTRIC,
}

enum CombatState {
	INACTIVE,
	PLAYER_TURN,
	ENEMY_TURN,
	VICTORY,
	DEFEAT,
}

enum ActionKind {
	FPS_SHOT,
	SKILL_CARD,
	ITEM,
	PASS_TURN,
}

const WEAKNESS_MULTIPLIER: float = 1.5
const RESISTANCE_MULTIPLIER: float = 0.5
const DEFAULT_WEAK_POINT_MULTIPLIER: float = 2.0

const LOW_SANITY_THRESHOLD: int = 50
const CRITICAL_SANITY_THRESHOLD: int = 25


## Retorna o nome legível em português para exibição na UI de combate.
static func element_to_label(element: int) -> String:
	match element:
		Element.PHYSICAL:
			return "Físico"
		Element.FIRE:
			return "Fogo"
		Element.TOXIC:
			return "Tóxico"
		Element.ELECTRIC:
			return "Elétrico"
		_:
			return "Desconhecido"


## Calcula o multiplicador elemental considerando fraquezas e resistências do alvo.
static func get_element_multiplier(
	element: int,
	weaknesses: Array[int],
	resistances: Array[int]
) -> float:
	if weaknesses.has(element):
		return WEAKNESS_MULTIPLIER
	if resistances.has(element):
		return RESISTANCE_MULTIPLIER
	return 1.0


## Calcula quantos pontos de AP máximo o protagonista perde devido à queda de Sanidade.
## - Sanidade >= 50: sem penalidade (0)
## - Sanidade 25..49: -1 AP por turno
## - Sanidade < 25: -2 AP por turno (sempre respeitando mínimo de 1 AP efetivo no CombatManager)
static func get_sanity_ap_penalty(sanity: int) -> int:
	if sanity < CRITICAL_SANITY_THRESHOLD:
		return 2
	if sanity < LOW_SANITY_THRESHOLD:
		return 1
	return 0


## Calcula o multiplicador de dano ofensivo do protagonista com base na Sanidade atual.
static func get_sanity_damage_multiplier(sanity: int) -> float:
	if sanity < CRITICAL_SANITY_THRESHOLD:
		return 0.5
	if sanity < LOW_SANITY_THRESHOLD:
		return 0.75
	return 1.0
