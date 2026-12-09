class_name WorldClock
extends RefCounted

## Relógio tático determinístico de 4 blocos por dia (Ciclo 5 — Issue #7).
##
## Princípios REA + CYCLE5_PACING_AND_L10N.md §1.1:
## - ZERO timer em tempo real: o tempo só avança em ações maiores, transições entre distritos
##   ou descanso voluntário no Hub.
## - 4 blocos: MORNING (0), AFTERNOON (1) [DIA] -> DUSK (2), LATE_NIGHT (3) [NOITE] -> MORNING (Dia + 1).
## - Rastreia night_cycles_elapsed (incrementado toda vez que um bloco noturno fecha virando MORNING)
##   para sustentar a trava anti-frustração de 1 ciclo noturno em WARNING.

signal time_changed(snapshot: Dictionary)
signal period_changed(new_period: int, day_number: int)
signal day_rolled_over(new_day_number: int)

var _day_number: int = 1
var _current_block: int = WorldTypes.TimeBlock.MORNING
var _night_cycles_elapsed: int = 0


func _init(
	initial_day: int = 1,
	initial_block: int = WorldTypes.TimeBlock.MORNING,
	initial_night_cycles: int = 0
) -> void:
	_day_number = maxi(1, initial_day)
	_current_block = (
		initial_block
		if WorldTypes.is_valid_time_block(initial_block)
		else WorldTypes.TimeBlock.MORNING
	)
	_night_cycles_elapsed = maxi(0, initial_night_cycles)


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


## Avança o relógio exatamente N blocos (0 é no-op seguro; negativos falham fail-closed).
func advance_blocks(count: int, reason: String = "") -> Dictionary:
	if count < 0:
		return {"ok": false, "error": "NEGATIVE_BLOCK_DELTA", "data": null}

	var prev_day: int = _day_number
	var prev_block: int = _current_block
	var prev_period: int = get_period()
	var prev_nights: int = _night_cycles_elapsed

	if count == 0:
		return {
			"ok": true,
			"error": "",
			"data": {
				"blocks_advanced": 0,
				"reason": reason,
				"period_changed": false,
				"day_rolled_over": false,
				"night_cycles_completed": 0,
				"snapshot": to_dict(),
			},
		}

	var total_index: int = _current_block + count
	var day_increments: int = int(floor(float(total_index) / float(WorldTypes.BLOCKS_PER_DAY)))
	_current_block = posmod(total_index, WorldTypes.BLOCKS_PER_DAY)
	_day_number += day_increments
	# Cada virada LATE_NIGHT -> MORNING fecha 1 ciclo noturno completo.
	_night_cycles_elapsed += day_increments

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

	_day_number = int(data["day_number"])
	_current_block = next_block
	_night_cycles_elapsed = next_nights
	var snap: Dictionary = to_dict()
	time_changed.emit(snap)
	return {"ok": true, "error": "", "data": snap}
