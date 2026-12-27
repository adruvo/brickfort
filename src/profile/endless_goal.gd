class_name EndlessGoal
extends RefCounted
## What an endless run leaves to aim for: the best wave of the room, the next endless
## achievement and a toy and a sticker this run did without. Read after RunBook.finish.

const ACHIEVEMENTS: PackedStringArray = ["endless_8", "endless_14", "endless_20", "endless_rooms"]

## The farthest wave of the room, this run included.
var best_wave: int = 0
var new_best: bool = false
## The next endless achievement not earned yet, empty when all are.
var achievement: String = ""
var progress: int = 0
var goal: int = 0
## A toy the run allowed but never placed (or the one that dealt least), -1 if none.
var toy: int = -1
## A sticker of the run's pool that was not taken, -1 if none.
var sticker: int = -1


static func of(data: Dictionary, sim: TdSim, new_best: bool) -> EndlessGoal:
	var result: EndlessGoal = EndlessGoal.new()
	result.best_wave = MetaProgress.endless_room_wave(data, sim.room)
	result.new_best = new_best
	for id: String in ACHIEVEMENTS:
		if not AchievementCatalog.is_earned(data, id):
			result.achievement = id
			result.progress = AchievementCatalog.progress(data, id)
			result.goal = AchievementCatalog.goal(id)
			break
	result.toy = _toy_to_try(sim)
	result.sticker = _sticker_to_try(sim)
	return result


## Unused toys first, picked by the wave count so the advice changes from run to run.
static func _toy_to_try(sim: TdSim) -> int:
	var stats: RunStats = sim.combat.stats
	var unused: Array[int] = []
	var weakest: int = -1
	var weakest_damage: int = -1
	for kind: int in ToyCatalog.COUNT:
		if not sim.setup.allows_toy(kind) or ToyCatalog.is_support(kind):
			continue
		var dealt: int = _damage_of(stats, kind)
		if not stats.toy.has(kind):
			unused.append(kind)
		elif weakest < 0 or dealt < weakest_damage:
			weakest = kind
			weakest_damage = dealt
	if not unused.is_empty():
		return unused[sim.waves_cleared % unused.size()]
	return weakest


static func _damage_of(stats: RunStats, kind: int) -> int:
	var total: int = 0
	for row: int in stats.toy.size():
		if stats.toy[row] == kind:
			total += stats.row_damage(row)
	return total


static func _sticker_to_try(sim: TdSim) -> int:
	var left: Array[int] = []
	for id: int in sim.setup.stickers:
		if not sim.stickers.has(id):
			left.append(id)
	if left.is_empty():
		return -1
	return left[(sim.waves_cleared * 7 + sim.room) % left.size()]
