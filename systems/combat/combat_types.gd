class_name CombatTypes
extends RefCounted

## Tipos, enums e regras matemáticas puras do combate 1vN (Ciclo Criativo 0 — Issue #6).
##
## Substitui a fraqueza elemental genérica pelo Sistema de Carapaça & Exposição Anatômica
## (Balístico, Contundente, Corrosivo, Ressonância, Foto-exposição) e delega todos os
## limiares de Sanidade ao dono único SanityRules (50% Lúcido / 30% Colapso).

## 5 tipos oficiais de interação anatômica (GAMEPLAY.md §7.3).
enum InteractionType {
	BALLISTIC,
	BLUNT,
	CORROSIVE,
	RESONANCE,
	PHOTO_EXPOSURE,
}

## Estados estruturais da carapaça quitinosa do hospedeiro.
enum CarapaceState {
	LIGHT,
	ARMORED_CLOSED,
	CORRODED,
}

## Enum legado mantido apenas como compatibilidade de compilação para chamadas antigas.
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
const ARMORED_BALLISTIC_MULTIPLIER: float = 0.4 # -60% contra placas quitinosas fechadas
const ARMORED_BLUNT_MULTIPLIER: float = 0.5
const CORRODED_VULNERABILITY_MULTIPLIER: float = 1.5
const DEFAULT_WEAK_POINT_MULTIPLIER: float = 2.0
const EXPOSED_WEAK_POINT_MULTIPLIER: float = 2.5


## Rótulo em português para os 5 tipos oficiais de Carapaça & Exposição.
static func interaction_type_to_label(interaction_type: int) -> String:
	match interaction_type:
		InteractionType.BALLISTIC:
			return "Balístico"
		InteractionType.BLUNT:
			return "Contundente"
		InteractionType.CORROSIVE:
			return "Corrosivo"
		InteractionType.RESONANCE:
			return "Ressonância"
		InteractionType.PHOTO_EXPOSURE:
			return "Foto-exposição"
		_:
			return "Desconhecido"


## Rótulo em português para o estado atual da carapaça do inimigo.
static func carapace_state_to_label(carapace_state: int) -> String:
	match carapace_state:
		CarapaceState.LIGHT:
			return "Carapaça Leve"
		CarapaceState.ARMORED_CLOSED:
			return "Placa Fechada"
		CarapaceState.CORRODED:
			return "Corroída"
		_:
			return "Desconhecida"


## Calcula o multiplicador de dano do Sistema de Carapaça & Exposição (GAMEPLAY.md §7.3).
static func get_carapace_damage_multiplier(
	interaction_type: int,
	carapace_state: int,
	hit_weak_point: bool = false
) -> float:
	# Acertar diretamente um ponto exposto/olho composto ignora redução de placa fechada.
	if hit_weak_point and interaction_type == InteractionType.BALLISTIC:
		return CORRODED_VULNERABILITY_MULTIPLIER if carapace_state == CarapaceState.CORRODED else 1.0

	match interaction_type:
		InteractionType.BALLISTIC:
			if carapace_state == CarapaceState.ARMORED_CLOSED:
				return ARMORED_BALLISTIC_MULTIPLIER
			if carapace_state == CarapaceState.CORRODED:
				return CORRODED_VULNERABILITY_MULTIPLIER
			return 1.0
		InteractionType.BLUNT:
			if carapace_state == CarapaceState.ARMORED_CLOSED:
				return ARMORED_BLUNT_MULTIPLIER
			if carapace_state == CarapaceState.CORRODED:
				return CORRODED_VULNERABILITY_MULTIPLIER
			return 1.0
		InteractionType.CORROSIVE:
			if carapace_state == CarapaceState.ARMORED_CLOSED:
				return CORRODED_VULNERABILITY_MULTIPLIER
			return 1.0
		_:
			return 1.0


## Compatibilidade legada: traduz Element antigo para rótulo legível.
static func element_to_label(element: int) -> String:
	match element:
		Element.PHYSICAL:
			return "Balístico"
		Element.FIRE:
			return "Corrosivo"
		Element.TOXIC:
			return "Corrosivo"
		Element.ELECTRIC:
			return "Ressonância"
		_:
			return "Desconhecido"


## Compatibilidade legada: mantém cálculo de lista weaknesses/resistances se chamado diretamente.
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


## Delega ao dono único SanityRules (< 30% Colapso = -1 AP; >= 30% = 0).
static func get_sanity_ap_penalty(
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> int:
	return SanityRules.get_ap_penalty(sanity, max_sanity)


## Delega ao dono único SanityRules o multiplicador sob tremor/colapso.
static func get_sanity_damage_multiplier(
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	steady_aim: bool = false
) -> float:
	return SanityRules.get_damage_multiplier(sanity, max_sanity, steady_aim)
