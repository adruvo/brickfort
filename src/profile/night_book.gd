class_name NightBook
extends RefCounted
## What a profile knows of the long nights (NightCatalog): whether they are open, how many were held
## and how far the next one went.


static func is_open(data: Dictionary, full_game: bool) -> bool:
	return full_game and MetaProgress.room_wins(data, RoomCatalog.Room.GARDEN) > 0


## Nights held from the first room to the last.
static func held(data: Dictionary) -> int:
	@warning_ignore("integer_division")
	return MetaProgress.record(data, NightCatalog.RECORD) / NightCatalog.ROOMS


## The night to play next.
static func next(data: Dictionary) -> int:
	return held(data) + 1


## Rooms held in the next night so far.
static func rooms_in_next(data: Dictionary) -> int:
	return MetaProgress.record(data, NightCatalog.RECORD) % NightCatalog.ROOMS
