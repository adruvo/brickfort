class_name LateBook
extends RefCounted
## What an ending opens beside the nights (docs/second-half.md): how many of the late bugs have
## arrived, which boss waits in a room and whether the way down to the cellar is known.

const RUNS: String = "late_runs"


## Did the garden end the story of the house?
static func is_home(data: Dictionary) -> bool:
	return MetaProgress.room_wins(data, RoomCatalog.Room.GARDEN) > 0


## How many of LateCatalog.ORDER are in the house.
static func arrived(data: Dictionary) -> int:
	if not is_home(data):
		return 0
	@warning_ignore("integer_division")
	return mini(1 + MetaProgress.record(data, RUNS) / LateCatalog.EVERY, LateCatalog.COUNT)


## The second boss of a room waits in the first run there after the ending, then they take turns.
static func has_second_boss(data: Dictionary, room: int) -> bool:
	return is_home(data) and room < RoomCatalog.HOUSE and _visits(data, room) % 2 == 0


## Tells the plan of a normal run who has arrived.
static func let_in(data: Dictionary, plan: WavePlan) -> void:
	plan.late = arrived(data)
	plan.second = has_second_boss(data, plan.room)


## Books a run that was started after the ending. Returns the kind that arrives with it, -1 without
## one.
static func book(data: Dictionary, sim: TdSim, was_home: bool) -> int:
	var before: int = arrived(data) if was_home else 0
	if was_home:
		MetaProgress.add_record(data, RUNS, 1)
		if sim.plan.late > 0:
			MetaProgress.add_record(data, _visit_key(sim.room), 1)
	var now: int = arrived(data)
	return LateCatalog.newest(now) if now > before else -1


static func _visits(data: Dictionary, room: int) -> int:
	return MetaProgress.record(data, _visit_key(room))


static func _visit_key(room: int) -> String:
	return "late_%s" % RoomCatalog.IDS[room]
