class_name SanityRules
extends RefCounted

## Dono único dos limiares universais de Sanidade (docs/design/GAMEPLAY.md §2).
##
## Todos os sistemas (combate, 12 skills, diálogos, mira FPS, extração e HUD) consultam
## esta fonte única para eliminar divergências de regras:
## - >= 50%: Lúcido (confiável, mira estável, 0 penalidade de AP)
## - 30%..49%: Contaminado / Actéon (skills instáveis/paranoia, tremor fino na mira, risco na extração, -1 em testes mentais, 0 penalidade de AP)
## - < 30%: Colapso (-1 AP por turno em combate, tremor severo, -2 em testes mentais)

enum SanityState {
	LUCID,
	CONTAMINATED,
	COLLAPSE,
}

const LUCID_PERCENT_THRESHOLD: float = 50.0
const COLLAPSE_PERCENT_THRESHOLD: float = 30.0


## Calcula o percentual atual de Sanidade no intervalo [0.0, 100.0].
static func get_sanity_percent(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> float:
	var safe_max: int = maxi(1, max_sanity)
	var clamped: int = clampi(sanity, 0, safe_max)
	return (float(clamped) / float(safe_max)) * 100.0


## Retorna o estado oficial de Sanidade (LUCID, CONTAMINATED ou COLLAPSE).
static func get_state(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> int:
	var pct: float = get_sanity_percent(sanity, max_sanity)
	if pct >= LUCID_PERCENT_THRESHOLD:
		return SanityState.LUCID
	if pct >= COLLAPSE_PERCENT_THRESHOLD:
		return SanityState.CONTAMINATED
	return SanityState.COLLAPSE


## Rótulo legível em português para HUD e diagnósticos.
static func get_state_label(state: int) -> String:
	match state:
		SanityState.LUCID:
			return "Lúcido"
		SanityState.CONTAMINATED:
			return "Contaminado (Actéon)"
		SanityState.COLLAPSE:
			return "Colapso"
		_:
			return "Desconhecido"


## Penalidade legada de AP (mantida apenas para compatibilidade de compilação; combate Sulfur não usa AP).
static func get_ap_penalty(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> int:
	return 1 if get_state(sanity, max_sanity) == SanityState.COLLAPSE else 0


## Multiplicador de duração da recarga manual [R] no combate tempo real estilo Sulfur (GAMEPLAY.md §4):
## - >= 50% (Lúcido): 1.0x
## - 30%..49% (Contaminado / Actéon): 1.2x
## - < 30% (Colapso / Crise PTSD): 1.5x
static func get_reload_duration_multiplier(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> float:
	match get_state(sanity, max_sanity):
		SanityState.LUCID:
			return 1.0
		SanityState.CONTAMINATED:
			return 1.2
		_:
			return 1.5


## Penalidade aplicada em testes mentais das 12 skills:
## - Lúcido: 0 | Contaminado (Actéon): 1 | Colapso: 2
static func get_skill_check_penalty(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> int:
	match get_state(sanity, max_sanity):
		SanityState.LUCID:
			return 0
		SanityState.CONTAMINATED:
			return 1
		_:
			return 2


## Indica se a mira FPS sofre tremor fino por contaminação sensorial (< 50%).
static func has_aim_tremor(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> bool:
	return get_state(sanity, max_sanity) != SanityState.LUCID


## Indica se as 12 skills entram no estado Actéon (passam a mentir/superdiagnosticar, < 50%).
static func are_skills_unreliable(sanity: int, max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY) -> bool:
	return get_state(sanity, max_sanity) != SanityState.LUCID


## Multiplicador de efetividade ofensiva sob tremor/colapso (anulado quando steady_aim/calma PTSD == true).
static func get_damage_multiplier(
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	steady_aim: bool = false
) -> float:
	if steady_aim:
		return 1.0
	match get_state(sanity, max_sanity):
		SanityState.LUCID:
			return 1.0
		SanityState.CONTAMINATED:
			return 0.85
		_:
			return 0.70
