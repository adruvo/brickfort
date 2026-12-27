class_name RoadGoals
extends RefCounted
## The two quiet goals under the big card of the menu (docs/road.md): what this evening can bring
## and what the month is for. Never a list, nothing has a date and nothing runs out.


## The next door and what is missing for it, then the next night. "" when nothing fits.
static func evening(data: Dictionary, full_game: bool, translate: Callable) -> String:
	if not full_game:
		return ""
	var door: int = Road.next_door(data, full_game)
	if door >= 0:
		var values: Dictionary = {
			"room": translate.call(RoomCatalog.name_key(door)),
			"have": Road.keys(data),
			"need": Road.DOORS[door],
		}
		return str(translate.call("GOAL_DOOR")).format(values)
	if NightCatalog.is_open(data, full_game):
		var night: Dictionary = {"night": NightCatalog.next(data)}
		return str(translate.call("GOAL_NIGHT")).format(night)
	return str(translate.call("GOAL_GARDEN"))


## The golden house, and once it shines the last step of the ladder in every room.
static func month(data: Dictionary, full_game: bool, translate: Callable) -> String:
	if not full_game:
		return ""
	var values: Dictionary = {"have": MetaProgress.golden_rooms(data), "need": RoomCatalog.COUNT}
	if not MetaProgress.house_is_golden(data):
		return str(translate.call("GOAL_HOUSE")).format(values)
	var top: int = 0
	for room: int in RoomCatalog.COUNT:
		top += int(MetaProgress.room_rung(data, room) >= LadderCatalog.MAX)
	values["have"] = top
	return str(translate.call("GOAL_TOP" if top < RoomCatalog.COUNT else "GOAL_ALL")).format(values)
