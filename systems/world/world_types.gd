class_name WorldTypes
extends RefCounted

## Definições de domínio dos Estados do Mundo (Ciclo 5 — Issue #7).
##
## Alinhado integralmente a:
## - docs/design/CYCLE5_PACING_AND_L10N.md (§1.1 e §1.2)
## - docs/design/LEVEL_DESIGN.md (§§2, 3, 4 e 5)
## - docs/design/ART_DIRECTION.md (§3 — Paletas Hex & Distance Fog da Matriz 2×2)

enum TimeBlock {
	MORNING = 0,
	AFTERNOON = 1,
	DUSK = 2,
	LATE_NIGHT = 3,
}

enum DayPeriod {
	DAY = 0,
	NIGHT = 1,
}

enum DistrictState {
	NORMAL = 0,
	WARNING = 1,
	CORRUPTED = 2,
}

enum VisualQuadrant {
	DAY_NORMAL = 0,
	NIGHT_NORMAL = 1,
	DAY_CORRUPTED = 2,
	NIGHT_CORRUPTED = 3,
}

const BLOCKS_PER_DAY: int = 4
const HUB_DISTRICT_ID: String = "district_1"
const CORE_DISTRICT_ID: String = "district_6"

const REST_LOCATION_BAR: String = "bar_backroom"
const REST_LOCATION_MOTEL: String = "pinecrest_motel"

## Ordem canônica dos 6 distritos de Ashpine (LEVEL_DESIGN.md §§5–6).
const DISTRICT_IDS: Array[String] = [
	"district_1",
	"district_2",
	"district_3",
	"district_4",
	"district_5",
	"district_6",
]

## Metadados imutáveis dos 6 distritos oficiais.
const DISTRICT_DEFINITIONS: Dictionary = {
	"district_1": {
		"name_key": "DISTRICT_NAME_1",
		"default_state": DistrictState.NORMAL,
		"always_corrupted": false,
		"locked_normal_in_act_1": true,
		"has_procedural_zone": false,
		"procedural_room_count": 0,
		"base_seed": 1101,
		"am_warning_key": "dlg_radio_warning_district_1",
		"neighbors": ["district_2", "district_3", "district_4"],
	},
	"district_2": {
		"name_key": "DISTRICT_NAME_2",
		"default_state": DistrictState.NORMAL,
		"always_corrupted": false,
		"locked_normal_in_act_1": false,
		"has_procedural_zone": false,
		"procedural_room_count": 0,
		"base_seed": 2202,
		"am_warning_key": "dlg_radio_warning_district_2",
		"neighbors": ["district_1", "district_3", "district_4"],
	},
	"district_3": {
		"name_key": "DISTRICT_NAME_3",
		"default_state": DistrictState.NORMAL,
		"always_corrupted": false,
		"locked_normal_in_act_1": false,
		"has_procedural_zone": true,
		"procedural_room_count": 6,
		"base_seed": 3303,
		"am_warning_key": "dlg_radio_warning_district_3",
		"neighbors": ["district_1", "district_2", "district_4"],
	},
	"district_4": {
		"name_key": "DISTRICT_NAME_4",
		"default_state": DistrictState.NORMAL,
		"always_corrupted": false,
		"locked_normal_in_act_1": false,
		"has_procedural_zone": false,
		"procedural_room_count": 0,
		"base_seed": 4404,
		"am_warning_key": "dlg_radio_warning_district_4",
		"neighbors": ["district_1", "district_2", "district_3", "district_5"],
	},
	"district_5": {
		"name_key": "DISTRICT_NAME_5",
		"default_state": DistrictState.NORMAL,
		"always_corrupted": false,
		"locked_normal_in_act_1": false,
		"has_procedural_zone": true,
		"procedural_room_count": 7,
		"base_seed": 5505,
		"am_warning_key": "dlg_radio_warning_district_2",
		"neighbors": ["district_4", "district_6"],
	},
	"district_6": {
		"name_key": "DISTRICT_NAME_6",
		"default_state": DistrictState.CORRUPTED,
		"always_corrupted": true,
		"locked_normal_in_act_1": false,
		"has_procedural_zone": true,
		"procedural_room_count": 8,
		"base_seed": 6606,
		"am_warning_key": "dlg_radio_signal_lost",
		"neighbors": ["district_5"],
	},
}


static func is_valid_district_id(district_id: String) -> bool:
	return DISTRICT_DEFINITIONS.has(district_id)


static func is_valid_time_block(block: int) -> bool:
	return block >= TimeBlock.MORNING and block <= TimeBlock.LATE_NIGHT


static func is_valid_district_state(state: int) -> bool:
	return state >= DistrictState.NORMAL and state <= DistrictState.CORRUPTED


## Agrupa os 4 blocos nos 2 períodos visuais/mecânicos oficiais (DIA vs NOITE).
static func block_to_period(block: int) -> int:
	if block == TimeBlock.MORNING or block == TimeBlock.AFTERNOON:
		return DayPeriod.DAY
	return DayPeriod.NIGHT


static func time_block_to_csv_key(block: int) -> String:
	match block:
		TimeBlock.MORNING:
			return "UI_TIME_MORNING"
		TimeBlock.AFTERNOON:
			return "UI_TIME_AFTERNOON"
		TimeBlock.DUSK:
			return "UI_TIME_DUSK"
		TimeBlock.LATE_NIGHT:
			return "UI_TIME_LATE_NIGHT"
		_:
			return "UI_TIME_MORNING"


static func period_to_csv_key(period: int) -> String:
	return "UI_PERIOD_DAY" if period == DayPeriod.DAY else "UI_PERIOD_NIGHT"


static func district_state_to_csv_key(state: int) -> String:
	match state:
		DistrictState.WARNING:
			return "UI_DISTRICT_WARNING"
		DistrictState.CORRUPTED:
			return "UI_DISTRICT_CORRUPTED"
		_:
			return "UI_DISTRICT_NORMAL"


static func get_district_name_key(district_id: String) -> String:
	if DISTRICT_DEFINITIONS.has(district_id):
		return str((DISTRICT_DEFINITIONS[district_id] as Dictionary)["name_key"])
	return "DISTRICT_NAME_1"


## Resolve o quadrante da Matriz 2×2 (WARNING preserva leitura visual Normal + alerta AM).
static func resolve_visual_quadrant(period: int, district_state: int) -> int:
	var is_corrupted: bool = district_state == DistrictState.CORRUPTED
	if period == DayPeriod.DAY:
		return VisualQuadrant.DAY_CORRUPTED if is_corrupted else VisualQuadrant.DAY_NORMAL
	return VisualQuadrant.NIGHT_CORRUPTED if is_corrupted else VisualQuadrant.NIGHT_NORMAL


## Retorna o perfil visual oficial (paletas hex, fog e iluminação) de ART_DIRECTION.md §3.
static func get_visual_profile(period: int, district_state: int) -> Dictionary:
	var quadrant: int = resolve_visual_quadrant(period, district_state)
	var am_alert: bool = district_state == DistrictState.WARNING
	match quadrant:
		VisualQuadrant.DAY_NORMAL:
			return {
				"quadrant": VisualQuadrant.DAY_NORMAL,
				"quadrant_id": "day_normal",
				"am_alert_active": am_alert,
				"palette_hex": ["#4B5259", "#787E82", "#594639", "#283830", "#BCC4C7"],
				"background_color": Color("#4B5259"),
				"fog_color": Color("#BCC4C7"),
				"fog_depth_begin": 3.0,
				"fog_depth_end": 18.0,
				"fog_density": 0.035,
				"ambient_color": Color("#787E82"),
				"ambient_energy": 0.85,
				"light_color": Color("#E4E8EA"),
				"light_energy": 1.65,
			}
		VisualQuadrant.NIGHT_NORMAL:
			return {
				"quadrant": VisualQuadrant.NIGHT_NORMAL,
				"quadrant_id": "night_normal",
				"am_alert_active": am_alert,
				"palette_hex": ["#161E2B", "#222730", "#E09F3E", "#5A3E2B", "#424E59"],
				"background_color": Color("#161E2B"),
				"fog_color": Color("#424E59"),
				"fog_depth_begin": 1.5,
				"fog_depth_end": 10.0,
				"fog_density": 0.075,
				"ambient_color": Color("#222730"),
				"ambient_energy": 0.45,
				"light_color": Color("#E09F3E"),
				"light_energy": 1.35,
			}
		VisualQuadrant.DAY_CORRUPTED:
			return {
				"quadrant": VisualQuadrant.DAY_CORRUPTED,
				"quadrant_id": "day_corrupted",
				"am_alert_active": false,
				"palette_hex": ["#4D6632", "#8A7E42", "#6E3B2B", "#536154", "#6B8068"],
				"background_color": Color("#536154"),
				"fog_color": Color("#6B8068"),
				"fog_depth_begin": 1.5,
				"fog_depth_end": 10.0,
				"fog_density": 0.078,
				"ambient_color": Color("#4D6632"),
				"ambient_energy": 0.65,
				"light_color": Color("#8A7E42"),
				"light_energy": 1.30,
			}
		_:
			# VisualQuadrant.NIGHT_CORRUPTED (Averno / Carbonífero — ~6m fog)
			return {
				"quadrant": VisualQuadrant.NIGHT_CORRUPTED,
				"quadrant_id": "night_corrupted",
				"am_alert_active": false,
				"palette_hex": ["#0B0F10", "#2B4F38", "#9ED9B6", "#C8F2D6", "#262129", "#E6F7B2"],
				"background_color": Color("#0B0F10"),
				"fog_color": Color("#2B4F38"),
				"fog_depth_begin": 0.8,
				"fog_depth_end": 6.0,
				"fog_density": 0.14,
				"ambient_color": Color("#2B4F38"),
				"ambient_energy": 0.30,
				"light_color": Color("#9ED9B6"),
				"light_energy": 1.05,
			}
