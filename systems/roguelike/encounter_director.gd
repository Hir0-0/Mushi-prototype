class_name EncounterDirector
extends RefCounted

## Diretor de encontros aleatórios periódicos determinísticos por seed (Ciclo 4).
##
## Princípio REA: usa RandomNumberGenerator local derivado de (base_seed, encounter_seed, step_index),
## gera listas de CombatEnemy prontas para o CombatManager (Ciclo 2) e aplica cooldown
## para evitar encontros consecutivos punitivos a cada porta.

var _steps_since_last_encounter: int = 99
var cooldown_steps: int = 1


func _init(min_steps_between_encounters: int = 1) -> void:
	cooldown_steps = maxi(0, min_steps_between_encounters)
	_steps_since_last_encounter = cooldown_steps + 1


## Reinicia o cooldown interno (útil ao iniciar nova masmorra ou carregar save).
func reset_cooldown() -> void:
	_steps_since_last_encounter = cooldown_steps + 1


## Avalia deterministicamente se a entrada em uma sala dispara um encontro de combate.
## Retorna { "triggered": bool, "enemies": Array[CombatEnemy], "encounter_id": String, "reason": String }.
func evaluate_room_entry(
	room_data: Dictionary,
	base_seed: int,
	step_index: int,
	already_cleared: bool = false
) -> Dictionary:
	var room_type: int = int(room_data.get("room_type", DungeonTypes.RoomType.SAFE_HUB))
	var room_id: String = str(room_data.get("room_id", "unknown"))

	if room_type == DungeonTypes.RoomType.SAFE_HUB:
		_steps_since_last_encounter += 1
		return _no_encounter("SAFE_HUB")

	if already_cleared and room_type == DungeonTypes.RoomType.BOSS_LAIR:
		_steps_since_last_encounter += 1
		return _no_encounter("BOSS_ALREADY_CLEARED")

	# Boss Lair dispara encontro garantido na primeira entrada (ignora cooldown).
	if room_type == DungeonTypes.RoomType.BOSS_LAIR:
		_steps_since_last_encounter = 0
		return {
			"triggered": true,
			"enemies": _build_boss_encounter(room_id),
			"encounter_id": "boss_" + room_id,
			"reason": "BOSS_LAIR_FIRST_ENTRY",
		}

	if _steps_since_last_encounter < cooldown_steps:
		_steps_since_last_encounter += 1
		return _no_encounter("COOLDOWN_ACTIVE")

	var chance: float = _get_trigger_chance(room_type, already_cleared)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var room_enc_seed: int = int(room_data.get("encounter_seed", 0))
	rng.seed = int(base_seed) * 313 + room_enc_seed + int(step_index) * 79

	var roll: float = rng.randf()
	if roll >= chance:
		_steps_since_last_encounter += 1
		return _no_encounter("ROLL_PASSED_SAFELY")

	_steps_since_last_encounter = 0
	var enemies: Array[CombatEnemy] = _roll_enemy_group(room_type, room_id, rng)
	return {
		"triggered": true,
		"enemies": enemies,
		"encounter_id": "enc_%s_s%d" % [room_id, step_index],
		"reason": "PERIODIC_ENCOUNTER_TRIGGERED",
	}


func _get_trigger_chance(room_type: int, already_cleared: bool) -> float:
	var base_chance: float = 0.25
	match room_type:
		DungeonTypes.RoomType.DANGER_ZONE:
			base_chance = 0.65
		DungeonTypes.RoomType.LOOT_CHAMBER:
			base_chance = 0.35
		DungeonTypes.RoomType.EXPLORATION:
			base_chance = 0.25
	return base_chance * 0.5 if already_cleared else base_chance


func _roll_enemy_group(room_type: int, room_id: String, rng: RandomNumberGenerator) -> Array[CombatEnemy]:
	if room_type == DungeonTypes.RoomType.DANGER_ZONE:
		var e1: CombatEnemy = CombatEnemy.create_sporling_worker(room_id + "_sporling_a")
		var e2: CombatEnemy = CombatEnemy.create_carapace_stalker(room_id + "_stalker_b")
		return [e1, e2]

	if rng.randf() < 0.5:
		return [CombatEnemy.create_sporling_worker(room_id + "_sporling")]
	return [CombatEnemy.create_carapace_stalker(room_id + "_stalker")]


func _build_boss_encounter(room_id: String) -> Array[CombatEnemy]:
	var matriarch: CombatEnemy = CombatEnemy.new({
		"enemy_id": room_id + "_matriarch",
		"display_name": "Matriarca Micelial",
		"max_hp": 110,
		"attack_damage": 18,
		"sanity_damage": 15,
		"weak_point_multiplier": 2.0,
		"weaknesses": [CombatTypes.Element.FIRE],
		"resistances": [CombatTypes.Element.TOXIC],
	})
	var guard: CombatEnemy = CombatEnemy.create_sporling_worker(room_id + "_guard")
	return [matriarch, guard]


func _no_encounter(reason: String) -> Dictionary:
	var empty_list: Array[CombatEnemy] = []
	return {
		"triggered": false,
		"enemies": empty_list,
		"encounter_id": "",
		"reason": reason,
	}
