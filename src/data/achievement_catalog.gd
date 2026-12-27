class_name AchievementCatalog
extends RefCounted
## The achievements: what each one counts and how far a profile is. Everything is read from
## the save data, so an old profile gets what it already earned and the local list works
## without a platform. AchievementBook hands the new ones to the platform.

## What an achievement counts. Records are kept by MetaProgress.add_record and raise_record.
enum Source {
	RECORD,
	ROOM_BEST,
	ROOM_WIN,
	ROOMS_WON,
	RUNG,
	RUNG_ALL_ROOMS,
	SHELF,
	ENDLESS,
	PUZZLES,
	PUZZLES_CLEAN,
	GOLDEN,
	ENDLESS_ALL_ROOMS,
	DEEDS,
}

## id, api name on the platform, what is counted, its argument and the goal.
const ITEMS: Array[Dictionary] = [
	{"id": "first_wave", "from": Source.RECORD, "arg": "waves", "goal": 1},
	{"id": "kitchen_open", "from": Source.ROOM_BEST, "arg": "bedroom", "goal": 10},
	{"id": "first_win", "from": Source.ROOM_WIN, "arg": "bedroom", "goal": 1},
	{"id": "kitchen_win", "from": Source.ROOM_WIN, "arg": "kitchen", "goal": 1},
	{"id": "bathroom_win", "from": Source.ROOM_WIN, "arg": "bathroom", "goal": 1},
	{"id": "attic_win", "from": Source.ROOM_WIN, "arg": "attic", "goal": 1},
	{"id": "garden_win", "from": Source.ROOM_WIN, "arg": "garden", "goal": 1},
	{"id": "ladder_2", "from": Source.RUNG, "arg": "", "goal": 2},
	{"id": "ladder_5", "from": Source.RUNG, "arg": "", "goal": 5},
	{"id": "ladder_10", "from": Source.RUNG, "arg": "", "goal": 10},
	{"id": "ladder_all", "from": Source.RUNG_ALL_ROOMS, "arg": "", "goal": 10},
	{"id": "clean_win", "from": Source.RECORD, "arg": "clean_wins", "goal": 1},
	{"id": "few_toys", "from": Source.RECORD, "arg": "few_toys_wins", "goal": 1},
	{"id": "maze_50", "from": Source.RECORD, "arg": "longest_walk", "goal": 50},
	{"id": "maze_70", "from": Source.RECORD, "arg": "longest_walk", "goal": 70},
	{"id": "pops_1000", "from": Source.RECORD, "arg": "pops", "goal": 1000},
	{"id": "jack_100", "from": Source.RECORD, "arg": "jack_pops", "goal": 100},
	{"id": "train_200", "from": Source.RECORD, "arg": "train_pops", "goal": 200},
	{"id": "pops_10000", "from": Source.RECORD, "arg": "pops", "goal": 10000},
	{"id": "bosses_10", "from": Source.RECORD, "arg": "bosses", "goal": 10},
	{"id": "bosses_all", "from": Source.ROOMS_WON, "arg": "", "goal": 5},
	{"id": "golden_1", "from": Source.GOLDEN, "arg": "", "goal": 1},
	{"id": "golden_all", "from": Source.GOLDEN, "arg": "", "goal": 5},
	{"id": "shelf_5", "from": Source.SHELF, "arg": "", "goal": 5},
	{"id": "shelf_all", "from": Source.SHELF, "arg": "", "goal": 19},
	{"id": "endless_8", "from": Source.ENDLESS, "arg": "", "goal": 8},
	{"id": "endless_14", "from": Source.ENDLESS, "arg": "", "goal": 14},
	{"id": "puzzle_1", "from": Source.PUZZLES, "arg": "", "goal": 1},
	{"id": "puzzle_8", "from": Source.PUZZLES, "arg": "", "goal": 8},
	{"id": "puzzle_15", "from": Source.PUZZLES, "arg": "", "goal": 15},
	{"id": "puzzle_25", "from": Source.PUZZLES, "arg": "", "goal": 25},
	{"id": "puzzle_40", "from": Source.PUZZLES, "arg": "", "goal": 40},
	{"id": "puzzle_clean", "from": Source.PUZZLES_CLEAN, "arg": "", "goal": 10},
	{"id": "daily_5", "from": Source.RECORD, "arg": "dailies", "goal": 5},
	{"id": "weekly_1", "from": Source.RECORD, "arg": "weeklies", "goal": 1},
	{"id": "endless_20", "from": Source.ENDLESS, "arg": "", "goal": 20},
	{"id": "endless_rooms", "from": Source.ENDLESS_ALL_ROOMS, "arg": "", "goal": 10},
	{"id": "daily_win", "from": Source.RECORD, "arg": "daily_wins", "goal": 1},
	{"id": "daily_20", "from": Source.RECORD, "arg": "dailies", "goal": 20},
	{"id": "weekly_5", "from": Source.RECORD, "arg": "weeklies", "goal": 5},
	{"id": "night_1", "from": Source.RECORD, "arg": NightCatalog.RECORD, "goal": 5},
	{"id": "night_3", "from": Source.RECORD, "arg": NightCatalog.RECORD, "goal": 15},
	{"id": "night_7", "from": Source.RECORD, "arg": NightCatalog.RECORD, "goal": 35},
	{"id": "deed_1", "from": Source.DEEDS, "arg": "", "goal": 1},
	{"id": "deed_all", "from": Source.DEEDS, "arg": "", "goal": DeedCatalog.COUNT},
]
## A win with this many toys or fewer counts as "few".
const FEW_TOYS: int = 12


static func ids() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for item: Dictionary in ITEMS:
		result.append(str(item["id"]))
	return result


## The name of the achievement in Steamworks and on every other platform.
static func api_name(id: String) -> String:
	return "ACH_%s" % id.to_upper()


static func name_key(id: String) -> String:
	return "ACH_%s_NAME" % id.to_upper()


static func text_key(id: String) -> String:
	return "ACH_%s_TEXT" % id.to_upper()


static func goal(id: String) -> int:
	var value: int = _item(id).get("goal", 0)
	return value


## How far the profile is, from 0 to goal().
static func progress(data: Dictionary, id: String) -> int:
	var item: Dictionary = _item(id)
	if item.is_empty():
		return 0
	var from: Source = item["from"]
	var argument: String = item["arg"]
	return clampi(_count(data, from, argument), 0, goal(id))


static func is_earned(data: Dictionary, id: String) -> bool:
	return not _item(id).is_empty() and progress(data, id) >= goal(id)


static func _count(data: Dictionary, from: Source, argument: String) -> int:
	match from:
		Source.RECORD:
			return MetaProgress.record(data, argument)
		Source.ROOM_BEST:
			return MetaProgress.room_best_wave(data, RoomCatalog.room_of(argument))
		Source.ROOM_WIN:
			return MetaProgress.room_wins(data, RoomCatalog.room_of(argument))
		Source.ROOMS_WON:
			var won: int = 0
			for room: int in RoomCatalog.COUNT:
				won += 1 if MetaProgress.room_wins(data, room) > 0 else 0
			return won
		Source.RUNG, Source.RUNG_ALL_ROOMS:
			var rungs: Array[int] = []
			for room: int in RoomCatalog.COUNT:
				rungs.append(MetaProgress.room_rung(data, room))
			var best: int = rungs.max() if from == Source.RUNG else rungs.min()
			return best
		Source.SHELF:
			return MetaProgress.unlocked(data).size()
		Source.ENDLESS:
			return MetaProgress.endless_best_wave(data)
		Source.PUZZLES:
			return MetaProgress.puzzles_solved(data).size()
		Source.DEEDS:
			var deeds: int = 0
			for room: int in RoomCatalog.COUNT:
				deeds += MetaProgress.deeds_done(data, room).size()
			return deeds
		Source.GOLDEN:
			return MetaProgress.golden_rooms(data)
		Source.ENDLESS_ALL_ROOMS:
			var lowest: int = MetaProgress.endless_room_wave(data, 0)
			for room: int in RoomCatalog.COUNT:
				lowest = mini(lowest, MetaProgress.endless_room_wave(data, room))
			return lowest
	return MetaProgress.puzzles_clean(data)


static func _item(id: String) -> Dictionary:
	for item: Dictionary in ITEMS:
		if item["id"] == id:
			return item
	return {}
