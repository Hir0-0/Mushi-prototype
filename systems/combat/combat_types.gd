class_name CombatTypes
extends RefCounted

## Tipos, enums e regras matemáticas puras do combate em tempo real estilo Sulfur (Canon v4 — Issue #10).
##
## Substitui integralmente turnos/AP por estado contínuo (ACTIVE), slots de equipamento
## instantâneos [1]–[4] e máquina de IA em tempo real de inimigos, preservando o Sistema
## de Carapaça & Exposição Anatômica (Balístico, Contundente, Corrosivo, Ressonância, Foto-exposição).

## 5 tipos oficiais de interação anatômica (GAMEPLAY.md §7).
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

## Estados do combate contínuo em tempo real (SEM turnos e SEM AP).
enum CombatState {
	INACTIVE,
	ACTIVE,
	VICTORY,
	DEFEAT,
}

## Slots da Barra Rápida Sulfur ([1] .38, [2] Lanterna, [3] Barra de Ferro, [4] Kit de Extração).
enum WeaponSlot {
	REVOLVER_38 = 0,
	FLASHLIGHT = 1,
	CROWBAR = 2,
	EXTRACTION_KIT = 3,
}

## Estados da IA em tempo real dos infectados.
enum EnemyAIState {
	IDLE,
	CHASE,
	WINDUP,
	ATTACK_RECOVERY,
	STUNNED,
	DISORIENTED,
	DEAD,
}

enum ActionKind {
	FPS_SHOT,
	SKILL_CARD,
	ITEM,
	MELEE,
	EXTRACTION,
}

const WEAKNESS_MULTIPLIER: float = 1.5
const RESISTANCE_MULTIPLIER: float = 0.5
const ARMORED_BALLISTIC_MULTIPLIER: float = 0.4 # -60% contra placas quitinosas fechadas
const ARMORED_BLUNT_MULTIPLIER: float = 0.5
const CORRODED_VULNERABILITY_MULTIPLIER: float = 1.5
const DEFAULT_WEAK_POINT_MULTIPLIER: float = 2.0
const EXPOSED_WEAK_POINT_MULTIPLIER: float = 2.5

## Cor oficial de gore localizado (ART_DIRECTION.md §3 — #6B1D24).
const GORE_COLOR_HEX: String = "#6B1D24"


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


## Rótulo curto para os 4 slots da Barra Rápida Sulfur.
static func weapon_slot_to_label(slot: int) -> String:
	match slot:
		WeaponSlot.REVOLVER_38:
			return "Revólver .38"
		WeaponSlot.FLASHLIGHT:
			return "Lanterna"
		WeaponSlot.CROWBAR:
			return "Barra de Ferro"
		WeaponSlot.EXTRACTION_KIT:
			return "Kit Extração"
		_:
			return "Desconhecido"


## Rótulo legível do estado de IA do infectado.
static func enemy_ai_state_to_label(ai_state: int) -> String:
	match ai_state:
		EnemyAIState.IDLE:
			return "Vigia"
		EnemyAIState.CHASE:
			return "Perseguindo"
		EnemyAIState.WINDUP:
			return "Investida!"
		EnemyAIState.ATTACK_RECOVERY:
			return "Recuperando"
		EnemyAIState.STUNNED:
			return "Atordoado"
		EnemyAIState.DISORIENTED:
			return "Desorientado"
		EnemyAIState.DEAD:
			return "Abatido"
		_:
			return "Desconhecido"


## Calcula o multiplicador de dano do Sistema de Carapaça & Exposição (GAMEPLAY.md §7.1).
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
		Element.FIRE, Element.TOXIC:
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


## Delega ao dono único SanityRules o multiplicador sob tremor/colapso.
static func get_sanity_damage_multiplier(
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	steady_aim: bool = false
) -> float:
	return SanityRules.get_damage_multiplier(sanity, max_sanity, steady_aim)
