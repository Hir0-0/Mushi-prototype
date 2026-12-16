class_name WorldClock
extends RefCounted

## Relógio Híbrido determinístico de 4 blocos + minutos em tempo real (Ciclo 5 + Canon v4 Patch 3).
##
## Princípios REA + CANON_MASTER.md / UI_UX_SPEC.md:
## - Tempo Híbrido: tick determinístico em minutos via step_realtime(delta, paused) durante
##   exploração ativa (pausado em diálogos, Caderno, Pausa, cadeado, minigames e combate),
##   combinado com saltos de bloco em viagens inter-distrito, combates, bancada, minigames e descanso.
## - 4 blocos: MORNING (06:00), AFTERNOON (12:00) [DIA] -> DUSK (18:00), LATE_NIGHT (23:00) [NOITE]
##   -> MORNING (06:00 do Dia + 1).
## - Rastreia night_cycles_elapsed (incrementado toda vez que um bloco noturno fecha virando MORNING)
##   para sustentar a trava anti-frustração de 1 ciclo noturno em WARNING.

signal time_changed(snapshot: Dictionary)
signal period_changed(new_period: int, day_number: int)
signal day_rolled_over(new_day_number: int)

const MINUTES_PER_DAY: int = 1440
const MORNING_START_MINUTE: int = 360 # 06:00
const AFTERNOON_START_MINUTE: int = 720 # 12:00
const DUSK_START_MINUTE: int = 1080 # 18:00
const LATE_NIGHT_START_MINUTE: int = 1380 # 23:00
const DEFAULT_MINUTES_PER_REAL_SECOND: float = 0.25 # 15 min in-game por 60s reais

var _day_number: int = 1
var _current_block: int = WorldTypes.TimeBlock.MORNING
var _night_cycles_elapsed: int = 0
var _minutes_in_day: int = MORNING_START_MINUTE
var _minute_accum: float = 0.0
var _minutes_per_real_second: float = DEFAULT_MINUTES_PER_REAL_SECOND


func _init(
	initial_day: int = 1,
	initial_block: int = WorldTypes.TimeBlock.MORNING,
	initial_night_cycles: int = 0,
	initial_minutes_in_day: int = -1
) -> void:
	_day_number = maxi(1, initial_day)
	_current_block = (
		initial_block
		if WorldTypes.is_valid_time_block(initial_block)
		else WorldTypes.TimeBlock.MORNING
	)
	_night_cycles_elapsed = maxi(0, initial_night_cycles)
	if initial_minutes_in_day >= 0 and initial_minutes_in_day < MINUTES_PER_DAY:
		_minutes_in_day = initial_minutes_in_day
		_current_block = minutes_to_block(_minutes_in_day)
	else:
		_minutes_in_day = block_to_start_minutes(_current_block)
	_minute_accum = 0.0


static func block_to_start_minutes(block: int) -> int:
	match block:
		WorldTypes.TimeBlock.MORNING:
			return MORNING_START_MINUTE
		WorldTypes.TimeBlock.AFTERNOON:
			return AFTERNOON_START_MINUTE
		WorldTypes.TimeBlock.DUSK:
			return DUSK_START_MINUTE
		WorldTypes.TimeBlock.LATE_NIGHT:
			return LATE_NIGHT_START_MINUTE
		_:
			return MORNING_START_MINUTE


static func minutes_to_block(minutes: int) -> int:
	var m: int = posmod(minutes, MINUTES_PER_DAY)
	if m >= MORNING_START_MINUTE and m < AFTERNOON_START_MINUTE:
		return WorldTypes.TimeBlock.MORNING
	if m >= AFTERNOON_START_MINUTE and m < DUSK_START_MINUTE:
		return WorldTypes.TimeBlock.AFTERNOON
	if m >= DUSK_START_MINUTE and m < LATE_NIGHT_START_MINUTE:
		return WorldTypes.TimeBlock.DUSK
	return WorldTypes.TimeBlock.LATE_NIGHT


func get_day_number() -> int:
	return _day_number


func get_block() -> int:
	return _current_block


func get_period() -> int:
	return WorldTypes.block_to_period(_current_block)


func is_night() -> bool:
	return get_period() == WorldTypes.DayPeriod.NIGHT


func get_night_cycles_elapsed() -> int:
	return _night_cycles_elapsed


func get_minutes_in_day() -> int:
	return _minutes_in_day


func get_formatted_time() -> String:
	var hours: int = int(floor(float(_minutes_in_day) / 60.0))
	var mins: int = _minutes_in_day % 60
	return "%02d:%02d" % [hours, mins]


func set_minutes_per_real_second(rate: float) -> void:
	if is_finite(rate) and rate > 0.0:
		_minutes_per_real_second = rate


func get_minutes_per_real_second() -> float:
	return _minutes_per_real_second


## Avança o relógio híbrido de forma determinística via delta real (pausável em diálogos/modais/combate).
## Fail-closed: rejeita delta não-finito (NaN/INF) ou negativo sem mutar estado.
func step_realtime(delta: float, paused: bool = false) -> Dictionary:
	if not is_finite(delta) or delta < 0.0:
		return {"ok": false, "error": "INVALID_REALTIME_DELTA", "data": null}

	if paused or delta == 0.0:
		return {
			"ok": true,
			"error": "",
			"data": {
				"minutes_advanced": 0,
				"paused": paused,
				"block_changed": false,
				"period_changed": false,
				"day_rolled_over": false,
				"night_cycles_completed": 0,
				"snapshot": to_dict(),
			},
		}

	_minute_accum += delta * _minutes_per_real_second
	var mins_to_add: int = int(floor(_minute_accum))
	if mins_to_add <= 0:
		return {
			"ok": true,
			"error": "",
			"data": {
				"minutes_advanced": 0,
				"paused": false,
				"block_changed": false,
				"period_changed": false,
				"day_rolled_over": false,
				"night_cycles_completed": 0,
				"snapshot": to_dict(),
			},
		}

	_minute_accum -= float(mins_to_add)
	var prev_day: int = _day_number
	var prev_block: int = _current_block
	var prev_period: int = get_period()
	var prev_nights: int = _night_cycles_elapsed

	# Desloca o eixo para 06:00 = 0 para contar viradas de dia/ciclo noturno em O(1).
	var shifted: int = posmod(_minutes_in_day - MORNING_START_MINUTE, MINUTES_PER_DAY)
	var new_shifted: int = shifted + mins_to_add
	var day_increments: int = int(floor(float(new_shifted) / float(MINUTES_PER_DAY)))
	_minutes_in_day = posmod(MORNING_START_MINUTE + posmod(new_shifted, MINUTES_PER_DAY), MINUTES_PER_DAY)
	_current_block = minutes_to_block(_minutes_in_day)
	_day_number += day_increments
	_night_cycles_elapsed += day_increments

	var new_period: int = get_period()
	var did_block_change: bool = _current_block != prev_block or day_increments > 0
	var did_period_change: bool = new_period != prev_period or day_increments > 0
	var did_day_rollover: bool = _day_number > prev_day
	var snap: Dictionary = to_dict()

	if did_day_rollover:
		day_rolled_over.emit(_day_number)
	if did_period_change:
		period_changed.emit(new_period, _day_number)
	time_changed.emit(snap)

	return {
		"ok": true,
		"error": "",
		"data": {
			"minutes_advanced": mins_to_add,
			"paused": false,
			"block_changed": did_block_change,
			"period_changed": did_period_change,
			"day_rolled_over": did_day_rollover,
			"night_cycles_completed": _night_cycles_elapsed - prev_nights,
			"snapshot": snap,
		},
	}


## Avança o relógio exatamente N blocos (valores <= 0 falham fail-closed).
func advance_blocks(count: int, reason: String = "") -> Dictionary:
	# Causa raiz (fix): advance_blocks(<= 0) deve falhar explicitamente (fail-closed) sem mutar nem emitir sinais.
	if count <= 0:
		return {"ok": false, "error": "INVALID_BLOCK_DELTA", "data": null}

	var prev_day: int = _day_number
	var prev_block: int = _current_block
	var prev_period: int = get_period()
	var prev_nights: int = _night_cycles_elapsed

	var total_index: int = _current_block + count
	var day_increments: int = int(floor(float(total_index) / float(WorldTypes.BLOCKS_PER_DAY)))
	_current_block = posmod(total_index, WorldTypes.BLOCKS_PER_DAY)
	_day_number += day_increments
	# Cada virada LATE_NIGHT -> MORNING fecha 1 ciclo noturno completo.
	_night_cycles_elapsed += day_increments
	_minutes_in_day = block_to_start_minutes(_current_block)
	_minute_accum = 0.0

	var new_period: int = get_period()
	var did_period_change: bool = new_period != prev_period or day_increments > 0
	var did_day_rollover: bool = _day_number > prev_day
	var snap: Dictionary = to_dict()

	if did_day_rollover:
		day_rolled_over.emit(_day_number)
	if did_period_change:
		period_changed.emit(new_period, _day_number)
	if _day_number != prev_day or _current_block != prev_block:
		time_changed.emit(snap)

	return {
		"ok": true,
		"error": "",
		"data": {
			"blocks_advanced": count,
			"reason": reason,
			"period_changed": did_period_change,
			"day_rolled_over": did_day_rollover,
			"night_cycles_completed": _night_cycles_elapsed - prev_nights,
			"snapshot": snap,
		},
	}


## Descanso voluntário: pula diretamente para a próxima virada de período:
## - Em DIA (MORNING ou AFTERNOON) -> DUSK do mesmo dia.
## - Em NOITE (DUSK ou LATE_NIGHT) -> MORNING do dia seguinte (completa 1 ciclo noturno).
func rest_until_next_period(reason: String = "voluntary_rest") -> Dictionary:
	var blocks_needed: int = 0
	if get_period() == WorldTypes.DayPeriod.DAY:
		blocks_needed = WorldTypes.TimeBlock.DUSK - _current_block
	else:
		blocks_needed = WorldTypes.BLOCKS_PER_DAY - _current_block
	return advance_blocks(blocks_needed, reason)


func to_dict() -> Dictionary:
	return {
		"day_number": _day_number,
		"time_block": _current_block,
		"period": get_period(),
		"night_cycles_elapsed": _night_cycles_elapsed,
		"minutes_in_day": _minutes_in_day,
		"formatted_time": get_formatted_time(),
	}


## Restaura o estado do relógio a partir de payload validado (Save v4), de forma fail-closed.
func apply_dict(data: Dictionary) -> Dictionary:
	if not data.has("day_number") or not data.has("time_block"):
		return {"ok": false, "error": "MISSING_CLOCK_FIELDS", "data": null}
	if not SaveSchemaMigrator.is_integer_number(data["day_number"]) or int(data["day_number"]) < 1:
		return {"ok": false, "error": "INVALID_DAY_NUMBER", "data": null}
	if not SaveSchemaMigrator.is_integer_number(data["time_block"]):
		return {"ok": false, "error": "INVALID_TIME_BLOCK", "data": null}
	var next_block: int = int(data["time_block"])
	if not WorldTypes.is_valid_time_block(next_block):
		return {"ok": false, "error": "INVALID_TIME_BLOCK", "data": null}

	var next_nights: int = 0
	if data.has("night_cycles_elapsed"):
		if not SaveSchemaMigrator.is_integer_number(data["night_cycles_elapsed"]) or int(data["night_cycles_elapsed"]) < 0:
			return {"ok": false, "error": "INVALID_NIGHT_CYCLES", "data": null}
		next_nights = int(data["night_cycles_elapsed"])

	var next_minutes: int = block_to_start_minutes(next_block)
	if data.has("minutes_in_day"):
		if (
			not SaveSchemaMigrator.is_integer_number(data["minutes_in_day"])
			or int(data["minutes_in_day"]) < 0
			or int(data["minutes_in_day"]) >= MINUTES_PER_DAY
		):
			return {"ok": false, "error": "INVALID_MINUTES_IN_DAY", "data": null}
		next_minutes = int(data["minutes_in_day"])

	_day_number = int(data["day_number"])
	_current_block = next_block
	_night_cycles_elapsed = next_nights
	_minutes_in_day = next_minutes
	_minute_accum = 0.0
	var snap: Dictionary = to_dict()
	time_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}
