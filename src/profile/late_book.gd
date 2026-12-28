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


## Somebody new for the middle of a long night: the late bug that would creep in with this run, or
## the second boss of a room that was not met yet, or else the next late bug before its time. When
## all have been met the night is as it always was.
static func invite(data: Dictionary, plan: NightPlan) -> void:
	var next: int = arrived(data)
	plan.whims_known = WhimBook.known(data)
	plan.take(plan.route)
	plan.stranger = LateCatalog.ORDER[next] if _is_due(data) else _strange_boss(data)
	if plan.stranger < 0 and next < LateCatalog.COUNT:
		plan.stranger = LateCatalog.ORDER[next]


static func _is_due(data: Dictionary) -> bool:
	var runs: int = MetaProgress.record(data, RUNS) + 1
	return runs % LateCatalog.EVERY == 0 and arrived(data) < LateCatalog.COUNT


static func _strange_boss(data: Dictionary) -> int:
	for room: int in RoomCatalog.HOUSE:
		if _visits(data, room) == 0:
			return WaveTable.boss_of(room, true)
	return -1


## What a night with a stranger in it changes: the boss does not wait in its room any more, and a
## bug before its time is in the house from now on.
static func _meet_stranger(data: Dictionary, plan: NightPlan) -> void:
	for room: int in RoomCatalog.HOUSE:
		if WaveTable.boss_of(room, true) == plan.stranger:
			MetaProgress.add_record(data, _visit_key(room), 1)
	var place: int = LateCatalog.ORDER.find(plan.stranger)
	var short: int = place * LateCatalog.EVERY - MetaProgress.record(data, RUNS)
	if place > 0 and short > 0:
		MetaProgress.add_record(data, RUNS, short)


## Books a run that was started after the ending. Returns the kind that arrives with it, -1 without
## one.
static func book(data: Dictionary, sim: TdSim, was_home: bool) -> int:
	var before: int = arrived(data) if was_home else 0
	if was_home:
		MetaProgress.add_record(data, RUNS, 1)
		var night: NightPlan = NightRun.plan_of(sim)
		if night != null and night.met_stranger(sim.waves_cleared + 1):
			_meet_stranger(data, night)
		if sim.plan.late > 0:
			MetaProgress.add_record(data, _visit_key(sim.room), 1)
	var now: int = arrived(data)
	return LateCatalog.newest(now) if now > before else -1


static func _visits(data: Dictionary, room: int) -> int:
	return MetaProgress.record(data, _visit_key(room))


static func _visit_key(room: int) -> String:
	return "late_%s" % RoomCatalog.IDS[room]
