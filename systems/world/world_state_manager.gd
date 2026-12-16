class_name WorldStateManager
extends RefCounted

## Dono único dos Estados do Mundo: Relógio + 6 Distritos + Rádio AM + Seeds Procedurais (Ciclo 5).
##
## Princípios REA + CYCLE5_PACING_AND_L10N.md + LEVEL_DESIGN.md (§§2–5):
## - Domínio 100% puro (RefCounted), sem dependência de SceneTree ou UI.
## - 0 blocos: intra-distrito, leitura de pistas, dedução e diálogo.
## - +1 bloco: viagem inter-distrito, combate completo, sessão de bancada ou ala procedural.
## - Descanso voluntário no Hub (Bar / Motel): pula para a próxima virada de período, restaura
##   100% Stamina, +30 HP, estabiliza erosão leve de Sanidade e aplica pressão de corrupção.
## - Trava anti-frustração: nenhum distrito periférico pula NORMAL -> CORRUPTED sem antes passar
##   pelo menos 1 ciclo noturno completo em WARNING (anunciado na Rádio AM por Nora Bell).
## - Distrito 6 nasce permanentemente CORRUPTED; Distrito 1 permanece NORMAL durante todo o Ato 1.
## - Seeds das zonas mutáveis (systems/roguelike/) só giram ao corromper ou em nova onda noturna.

signal world_state_changed(snapshot: Dictionary)
signal district_changed(previous_district_id: String, new_district_id: String)
signal district_state_changed(district_id: String, previous_state: int, new_state: int)
signal am_bulletin_broadcast(district_id: String, narrative_key: String)
signal community_trust_changed(faction_id: String, new_value: int)

const REST_HP_RECOVERY: int = 30
const REST_SANITY_RECOVERY_STABLE: int = 15
const REST_SANITY_RECOVERY_COLLAPSE: int = 10

const COMMUNITY_TRUST_KEYS: Array[String] = ["bar_motel", "clara", "precinct", "general_store"]
const DEFAULT_COMMUNITY_TRUST: int = 50
const MIN_COMMUNITY_TRUST: int = 0
const MAX_COMMUNITY_TRUST: int = 100

var _clock: WorldClock = null
var _act_number: int = 1
var _active_district_id: String = WorldTypes.HUB_DISTRICT_ID
var _district_states: Dictionary = {} # district_id -> DistrictState
var _warning_started_night: Dictionary = {} # district_id -> night_cycles_elapsed quando entrou em WARNING
var _district_seeds: Dictionary = {} # district_id -> int (seed atual estável para zona procedural)
var _district_seed_wave: Dictionary = {} # district_id -> int (último ciclo noturno que girou a seed)
var _latest_am_bulletin_key: String = "dlg_radio_night1_intro"
var _community_trust: Dictionary = {} # faction_id -> int (0..100)


func _init(
	initial_day: int = 1,
	initial_block: int = WorldTypes.TimeBlock.DUSK,
	initial_act: int = 1,
	initial_minutes_in_day: int = -1
) -> void:
	_clock = WorldClock.new(initial_day, initial_block, 0, initial_minutes_in_day)
	_act_number = clampi(initial_act, 1, 3)
	_reset_districts_to_defaults()
	_reset_community_trust_to_defaults()


func get_clock() -> WorldClock:
	return _clock


func get_act_number() -> int:
	return _act_number


func set_act_number(act: int) -> void:
	_act_number = clampi(act, 1, 3)
	world_state_changed.emit(get_snapshot())


func get_active_district_id() -> String:
	return _active_district_id


func get_district_state(district_id: String) -> int:
	if _district_states.has(district_id):
		return int(_district_states[district_id])
	return WorldTypes.DistrictState.NORMAL


func get_latest_am_bulletin_key() -> String:
	return _latest_am_bulletin_key


func get_visual_quadrant(district_id: String = "") -> int:
	var target_id: String = district_id if not district_id.is_empty() else _active_district_id
	return WorldTypes.resolve_visual_quadrant(_clock.get_period(), get_district_state(target_id))


func get_active_visual_profile() -> Dictionary:
	return WorldTypes.get_visual_profile(_clock.get_period(), get_district_state(_active_district_id))


## Ação de custo 0 blocos (mover-se no mesmo distrito, ler pista, dedução, diálogo).
func record_minor_action(reason: String = "minor_action") -> Dictionary:
	return _ok({
		"blocks_advanced": 0,
		"reason": reason,
		"clock": {
			"blocks_advanced": 0,
			"reason": reason,
			"period_changed": false,
			"day_rolled_over": false,
			"night_cycles_completed": 0,
			"snapshot": _clock.to_dict(),
		},
		"snapshot": get_snapshot(),
	})


## Viaja para outro distrito (+1 bloco se distinto; 0 blocos se permanecer no mesmo distrito).
func travel_to_district(target_district_id: String) -> Dictionary:
	if not WorldTypes.is_valid_district_id(target_district_id):
		return _fail("UNKNOWN_DISTRICT_ID:" + target_district_id)

	if target_district_id == _active_district_id:
		return record_minor_action("intra_district_move")

	var prev_district: String = _active_district_id
	_active_district_id = target_district_id
	var clock_res: Dictionary = _advance_time_and_process_waves(1, "district_travel:" + target_district_id)

	district_changed.emit(prev_district, _active_district_id)
	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok({
		"previous_district_id": prev_district,
		"active_district_id": _active_district_id,
		"blocks_advanced": 1,
		"clock": clock_res["data"],
		"snapshot": snap,
	})


## Resolução de combate completo 1vN (+1 bloco — CYCLE5_PACING_AND_L10N.md §1.1).
func on_combat_completed() -> Dictionary:
	var clock_res: Dictionary = _advance_time_and_process_waves(1, "combat_completed")
	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok({
		"blocks_advanced": 1,
		"clock": clock_res["data"],
		"snapshot": snap,
	})


## Sessão de bancada de síntese Phármakon (+1 bloco por sessão, desacoplado de InventoryManager).
func on_synthesis_session_completed() -> Dictionary:
	var clock_res: Dictionary = _advance_time_and_process_waves(1, "synthesis_session")
	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok({
		"blocks_advanced": 1,
		"clock": clock_res["data"],
		"snapshot": snap,
	})


## Tick determinístico do Relógio Híbrido (pausado durante diálogos, Caderno, Pausa, cadeado, minigames e combate).
func step_realtime(delta: float, paused: bool = false) -> Dictionary:
	if not is_finite(delta) or delta < 0.0:
		return _fail("INVALID_REALTIME_DELTA")

	var tick_res: Dictionary = _clock.step_realtime(delta, paused)
	if not bool(tick_res.get("ok", false)):
		return tick_res

	var tick_data: Dictionary = tick_res["data"] as Dictionary
	var completed_nights: int = int(tick_data.get("night_cycles_completed", 0))
	var promoted: Array[String] = _process_night_waves(completed_nights)
	if int(tick_data.get("minutes_advanced", 0)) > 0 or not promoted.is_empty():
		world_state_changed.emit(get_snapshot())

	return _ok({
		"minutes_advanced": int(tick_data.get("minutes_advanced", 0)),
		"paused": bool(tick_data.get("paused", false)),
		"block_changed": bool(tick_data.get("block_changed", false)),
		"period_changed": bool(tick_data.get("period_changed", false)),
		"day_rolled_over": bool(tick_data.get("day_rolled_over", false)),
		"promoted_to_corrupted": promoted,
		"clock": tick_data,
		"snapshot": get_snapshot(),
	})


## Conclusão de um minigame comunitário (+1 bloco tático no relógio híbrido).
func on_minigame_completed(minigame_id: String = "community_minigame") -> Dictionary:
	var label: String = minigame_id if not minigame_id.is_empty() else "community_minigame"
	var clock_res: Dictionary = _advance_time_and_process_waves(1, "minigame:" + label)
	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok({
		"minigame_id": label,
		"blocks_advanced": 1,
		"clock": clock_res["data"],
		"snapshot": snap,
	})


## Retorna a Confiança Comunitária (0..100) de uma facção/núcleo de Ashpine.
func get_community_trust(faction_id: String) -> int:
	if _community_trust.has(faction_id):
		return int(_community_trust[faction_id])
	return DEFAULT_COMMUNITY_TRUST


## Ajusta a Confiança Comunitária de uma facção válida (clamp 0..100), fail-closed para ID desconhecido.
func adjust_community_trust(faction_id: String, delta: int) -> Dictionary:
	if not COMMUNITY_TRUST_KEYS.has(faction_id):
		return _fail("UNKNOWN_COMMUNITY_FACTION:" + faction_id)
	var before: int = get_community_trust(faction_id)
	var after: int = clampi(before + delta, MIN_COMMUNITY_TRUST, MAX_COMMUNITY_TRUST)
	_community_trust[faction_id] = after
	if after != before:
		community_trust_changed.emit(faction_id, after)
		world_state_changed.emit(get_snapshot())
	return _ok({
		"faction_id": faction_id,
		"before": before,
		"after": after,
		"delta": after - before,
	})


## Retorna cópia imutável do mapa completo de Confiança Comunitária para UI e testes.
func get_all_community_trust() -> Dictionary:
	return _community_trust.duplicate(true)


## Exploração de uma ala procedural do Ciclo 4 (+1 bloco).
func on_procedural_wing_explored(district_id: String = "") -> Dictionary:
	var target_id: String = district_id if not district_id.is_empty() else _active_district_id
	if not WorldTypes.is_valid_district_id(target_id):
		return _fail("UNKNOWN_DISTRICT_ID:" + target_id)

	# Causa raiz (fix): entrar na ala procedural de outro distrito (ex.: Distrito 6) deve sincronizar
	# o distrito ativo para que WorldAtmosphereApplier aplique o quadrante CORRUPTED correto.
	var prev_district: String = _active_district_id
	_active_district_id = target_id
	var clock_res: Dictionary = _advance_time_and_process_waves(1, "procedural_wing:" + target_id)
	if prev_district != _active_district_id:
		district_changed.emit(prev_district, _active_district_id)
	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok({
		"district_id": target_id,
		"blocks_advanced": 1,
		"clock": clock_res["data"],
		"snapshot": snap,
	})


## Descanso Voluntário no Hub (Bar Local ou Pinecrest Motel):
## - Pula para a próxima virada de período (Dia -> DUSK; Noite -> MORNING).
## - Recupera 100% Stamina, +30 HP e estabiliza erosão leve de Sanidade.
## - Se Distrito 1 estiver CORRUPTED, o Bar fecha (BAR_CLOSED_HUB_CORRUPTED) e o Motel segue disponível.
func rest_at_hub(location_id: String, player_stats: PlayerStats) -> Dictionary:
	if location_id != WorldTypes.REST_LOCATION_BAR and location_id != WorldTypes.REST_LOCATION_MOTEL:
		return _fail("INVALID_REST_LOCATION:" + location_id)
	if player_stats == null:
		return _fail("NULL_PLAYER_STATS")
	# Causa raiz (fix): LEVEL_DESIGN.md §2.1 — Bar fecha se o Hub (district_1) corromper; Motel permanece aberto.
	if (
		location_id == WorldTypes.REST_LOCATION_BAR
		and get_district_state(WorldTypes.HUB_DISTRICT_ID) == WorldTypes.DistrictState.CORRUPTED
	):
		return _fail("BAR_CLOSED_HUB_CORRUPTED")

	var rest_res: Dictionary = _clock.rest_until_next_period("rest:" + location_id)
	if not bool(rest_res.get("ok", false)):
		return rest_res

	# Recuperação tática calibrada (LEVEL_DESIGN.md §2.1).
	var hp_before: int = player_stats.hp
	var stm_before: int = player_stats.stamina
	var san_before: int = player_stats.sanity
	var san_state: int = SanityRules.get_state(player_stats.sanity, player_stats.max_sanity)
	var san_gain: int = (
		REST_SANITY_RECOVERY_COLLAPSE
		if san_state == SanityRules.SanityState.COLLAPSE
		else REST_SANITY_RECOVERY_STABLE
	)

	player_stats.set_stamina(player_stats.max_stamina)
	player_stats.set_hp(player_stats.hp + REST_HP_RECOVERY)
	player_stats.set_sanity(player_stats.sanity + san_gain)

	# Aplica pressão de corrupção / ondas noturnas caso o descanso tenha virado a noite.
	var completed_nights: int = int(rest_res["data"]["night_cycles_completed"])
	var promoted: Array[String] = _process_night_waves(completed_nights)

	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok({
		"location_id": location_id,
		"hp_recovered": player_stats.hp - hp_before,
		"stamina_recovered": player_stats.stamina - stm_before,
		"sanity_recovered": player_stats.sanity - san_before,
		"promoted_to_corrupted": promoted,
		"clock": rest_res["data"],
		"snapshot": snap,
	})


## Coloca um distrito NORMAL em estado WARNING e dispara o boletim preditivo da Rádio AM 91.4.
## Trava anti-frustração: nunca promove NORMAL diretamente para CORRUPTED e bloqueia Distrito 1 no Ato 1.
func trigger_district_warning(district_id: String) -> Dictionary:
	if not WorldTypes.is_valid_district_id(district_id):
		return _fail("UNKNOWN_DISTRICT_ID:" + district_id)

	var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[district_id] as Dictionary
	if bool(def["always_corrupted"]):
		return _fail("DISTRICT_ALWAYS_CORRUPTED:" + district_id)
	if bool(def["locked_normal_in_act_1"]) and _act_number == 1:
		return _fail("HUB_LOCKED_NORMAL_IN_ACT_1")

	var cur_state: int = get_district_state(district_id)
	if cur_state == WorldTypes.DistrictState.CORRUPTED:
		return _fail("DISTRICT_ALREADY_CORRUPTED:" + district_id)
	if cur_state == WorldTypes.DistrictState.WARNING:
		return _ok({
			"district_id": district_id,
			"state": WorldTypes.DistrictState.WARNING,
			"already_warning": true,
			"am_bulletin_key": str(def["am_warning_key"]),
		})

	_district_states[district_id] = WorldTypes.DistrictState.WARNING
	_warning_started_night[district_id] = _clock.get_night_cycles_elapsed()
	var bulletin_key: String = str(def["am_warning_key"])
	_latest_am_bulletin_key = bulletin_key

	district_state_changed.emit(district_id, cur_state, WorldTypes.DistrictState.WARNING)
	am_bulletin_broadcast.emit(district_id, bulletin_key)
	world_state_changed.emit(get_snapshot())
	return _ok({
		"district_id": district_id,
		"state": WorldTypes.DistrictState.WARNING,
		"already_warning": false,
		"am_bulletin_key": bulletin_key,
	})


## Tenta promover um distrito em WARNING para CORRUPTED respeitando a trava de 1 ciclo noturno.
func promote_district_to_corrupted(district_id: String) -> Dictionary:
	if not WorldTypes.is_valid_district_id(district_id):
		return _fail("UNKNOWN_DISTRICT_ID:" + district_id)

	var cur_state: int = get_district_state(district_id)
	if cur_state == WorldTypes.DistrictState.CORRUPTED:
		return _ok({"district_id": district_id, "state": WorldTypes.DistrictState.CORRUPTED, "changed": false})
	if cur_state == WorldTypes.DistrictState.NORMAL:
		return _fail("MUST_PASS_THROUGH_WARNING_FIRST")

	var warned_at_night: int = int(_warning_started_night.get(district_id, _clock.get_night_cycles_elapsed()))
	if _clock.get_night_cycles_elapsed() <= warned_at_night:
		return _fail("WARNING_GRACE_NIGHT_REQUIRED")

	_apply_district_corruption(district_id)
	world_state_changed.emit(get_snapshot())
	return _ok({
		"district_id": district_id,
		"state": WorldTypes.DistrictState.CORRUPTED,
		"changed": true,
		"procedural_seed": get_procedural_seed_for_district(district_id),
	})


## Retorna a seed procedural determinística de um distrito CORRUPTED com zona mutável (0 caso contrário).
## A seed permanece estável durante toda a expedição e só gira ao corromper ou em nova onda noturna.
func get_procedural_seed_for_district(district_id: String) -> int:
	if not WorldTypes.is_valid_district_id(district_id):
		return 0
	var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[district_id] as Dictionary
	if not bool(def["has_procedural_zone"]):
		return 0
	if get_district_state(district_id) != WorldTypes.DistrictState.CORRUPTED:
		return 0
	if not _district_seeds.has(district_id) or int(_district_seeds[district_id]) <= 0:
		_rotate_district_seed(district_id)
	return int(_district_seeds[district_id])


func get_procedural_room_count_for_district(district_id: String) -> int:
	if not WorldTypes.is_valid_district_id(district_id):
		return DungeonGenerator.DEFAULT_ROOM_COUNT
	var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[district_id] as Dictionary
	var count: int = int(def.get("procedural_room_count", DungeonGenerator.DEFAULT_ROOM_COUNT))
	return maxi(DungeonGenerator.MIN_ROOM_COUNT, count) if count > 0 else DungeonGenerator.DEFAULT_ROOM_COUNT


func can_enter_procedural_zone(district_id: String = "") -> bool:
	var target_id: String = district_id if not district_id.is_empty() else _active_district_id
	return get_procedural_seed_for_district(target_id) > 0


## Exporta fotografia completa do mundo para UI e testes GUT.
func get_snapshot() -> Dictionary:
	var districts_list: Array[Dictionary] = []
	for d_id: String in WorldTypes.DISTRICT_IDS:
		var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[d_id] as Dictionary
		var st: int = get_district_state(d_id)
		districts_list.append({
			"district_id": d_id,
			"name_key": str(def["name_key"]),
			"state": st,
			"state_key": WorldTypes.district_state_to_csv_key(st),
			"is_active": d_id == _active_district_id,
			"has_procedural_zone": bool(def["has_procedural_zone"]),
			"procedural_available": can_enter_procedural_zone(d_id),
			"procedural_seed": get_procedural_seed_for_district(d_id),
		})

	return {
		"act_number": _act_number,
		"active_district_id": _active_district_id,
		"active_district_name_key": WorldTypes.get_district_name_key(_active_district_id),
		"active_district_state": get_district_state(_active_district_id),
		"active_district_state_key": WorldTypes.district_state_to_csv_key(get_district_state(_active_district_id)),
		"clock": _clock.to_dict(),
		"time_block_key": WorldTypes.time_block_to_csv_key(_clock.get_block()),
		"period_key": WorldTypes.period_to_csv_key(_clock.get_period()),
		"visual_profile": get_active_visual_profile(),
		"latest_am_bulletin_key": _latest_am_bulletin_key,
		"districts": districts_list,
		"community_trust": _community_trust.duplicate(true),
	}


## Serializa o estado de mundo para SaveSlotData v4.
func export_state() -> Dictionary:
	return {
		"day_number": _clock.get_day_number(),
		"time_block": _clock.get_block(),
		"minutes_in_day": _clock.get_minutes_in_day(),
		"night_cycles_elapsed": _clock.get_night_cycles_elapsed(),
		"act_number": _act_number,
		"active_district_id": _active_district_id,
		"districts": _district_states.duplicate(true),
		"warning_started_night": _warning_started_night.duplicate(true),
		"district_seeds": _district_seeds.duplicate(true),
		"district_seed_wave": _district_seed_wave.duplicate(true),
		"latest_am_bulletin_key": _latest_am_bulletin_key,
		"community_trust": _community_trust.duplicate(true),
	}


## Restaura o estado de mundo a partir de um SaveSlotData v4 de forma fail-closed e transacional.
func import_state(data: Dictionary) -> Dictionary:
	var validation: Dictionary = SaveSchemaMigrator.validate_world_state_dict(data)
	if not bool(validation.get("ok", false)):
		return _fail(str(validation.get("error", "INVALID_WORLD_STATE_PAYLOAD")))

	var clean: Dictionary = validation["data"] as Dictionary
	var clock_res: Dictionary = _clock.apply_dict({
		"day_number": int(clean["day_number"]),
		"time_block": int(clean["time_block"]),
		"minutes_in_day": int(clean["minutes_in_day"]),
		"night_cycles_elapsed": int(clean["night_cycles_elapsed"]),
	})
	if not bool(clock_res.get("ok", false)):
		return clock_res

	_act_number = int(clean["act_number"])
	_active_district_id = str(clean["active_district_id"])
	_district_states = (clean["districts"] as Dictionary).duplicate(true)
	_warning_started_night = (clean["warning_started_night"] as Dictionary).duplicate(true)
	_district_seeds = (clean["district_seeds"] as Dictionary).duplicate(true)
	_district_seed_wave = (clean["district_seed_wave"] as Dictionary).duplicate(true)
	_latest_am_bulletin_key = str(clean["latest_am_bulletin_key"])
	_community_trust = (clean["community_trust"] as Dictionary).duplicate(true)

	var snap: Dictionary = get_snapshot()
	world_state_changed.emit(snap)
	return _ok(snap)


func _reset_community_trust_to_defaults() -> void:
	_community_trust.clear()
	for faction_id: String in COMMUNITY_TRUST_KEYS:
		_community_trust[faction_id] = DEFAULT_COMMUNITY_TRUST


func _reset_districts_to_defaults() -> void:
	_district_states.clear()
	_warning_started_night.clear()
	_district_seeds.clear()
	_district_seed_wave.clear()
	for d_id: String in WorldTypes.DISTRICT_IDS:
		var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[d_id] as Dictionary
		var default_st: int = int(def["default_state"])
		_district_states[d_id] = default_st
		if default_st == WorldTypes.DistrictState.CORRUPTED and bool(def["has_procedural_zone"]):
			_rotate_district_seed(d_id)
		else:
			_district_seeds[d_id] = 0
			_district_seed_wave[d_id] = 0


func _advance_time_and_process_waves(blocks: int, reason: String) -> Dictionary:
	var res: Dictionary = _clock.advance_blocks(blocks, reason)
	if bool(res.get("ok", false)):
		var completed_nights: int = int(res["data"]["night_cycles_completed"])
		_process_night_waves(completed_nights)
	return res


## Quando pelo menos 1 ciclo noturno completa (LATE_NIGHT -> MORNING):
## 1) Distritos em WARNING há >= 1 ciclo noturno são promovidos para CORRUPTED (girando seed).
## 2) Distritos já CORRUPTED com zona procedural giram a seed para a nova onda noturna.
func _process_night_waves(completed_nights: int) -> Array[String]:
	var promoted: Array[String] = []
	if completed_nights <= 0:
		return promoted

	var cur_night: int = _clock.get_night_cycles_elapsed()
	for d_id: String in WorldTypes.DISTRICT_IDS:
		var st: int = get_district_state(d_id)
		if st == WorldTypes.DistrictState.WARNING:
			var warned_at: int = int(_warning_started_night.get(d_id, cur_night))
			if cur_night > warned_at:
				_apply_district_corruption(d_id)
				promoted.append(d_id)
		elif st == WorldTypes.DistrictState.CORRUPTED:
			var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[d_id] as Dictionary
			if bool(def["has_procedural_zone"]) and int(_district_seed_wave.get(d_id, -1)) < cur_night:
				_rotate_district_seed(d_id)
	return promoted


func _apply_district_corruption(district_id: String) -> void:
	var prev_state: int = get_district_state(district_id)
	_district_states[district_id] = WorldTypes.DistrictState.CORRUPTED
	_warning_started_night.erase(district_id)
	var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[district_id] as Dictionary
	if bool(def["has_procedural_zone"]):
		_rotate_district_seed(district_id)
	district_state_changed.emit(district_id, prev_state, WorldTypes.DistrictState.CORRUPTED)


func _rotate_district_seed(district_id: String) -> void:
	var def: Dictionary = WorldTypes.DISTRICT_DEFINITIONS[district_id] as Dictionary
	var base_seed: int = int(def["base_seed"])
	var wave: int = _clock.get_night_cycles_elapsed()
	# Fórmula puramente determinística a partir do distrito e da onda noturna atual.
	_district_seeds[district_id] = base_seed + (wave + 1) * 97
	_district_seed_wave[district_id] = wave


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
