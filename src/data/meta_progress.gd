class_name MetaProgress
extends RefCounted
## Stars, unlocks, the saved run, daily bests and seen hints inside the save data.
## Views use this instead of raw keys.

const WIN_STARS: int = 5


static func stars(data: Dictionary) -> int:
	return _profile_int(data, "stars")


static func wins(data: Dictionary) -> int:
	return _profile_int(data, "wins")


static func best_wave(data: Dictionary) -> int:
	return _profile_int(data, "best_wave")


static func unlocked(data: Dictionary) -> Array:
	return SimJson.array_of(data.get("unlocked"))


static func is_unlocked(data: Dictionary, id: String) -> bool:
	return unlocked(data).has(id)


static func room_best_wave(data: Dictionary, room: int) -> int:
	return SimJson.int_of(_room(data, room).get("best_wave"))


static func room_wins(data: Dictionary, room: int) -> int:
	return SimJson.int_of(_room(data, room).get("wins"))


## The highest ladder step won in a room, -1 when the room was never won.
static func room_rung(data: Dictionary, room: int) -> int:
	return SimJson.int_of(_room(data, room).get("rung"), -1)


## Room and ladder step the player started last, to offer them again.
static func last_choice(data: Dictionary) -> Vector2i:
	var last: Dictionary = SimJson.dict_of(data.get("last"))
	var room: int = RoomCatalog.room_of(str(last.get("room", RoomCatalog.IDS[0])))
	return Vector2i(maxi(room, 0), clampi(SimJson.int_of(last.get("rung")), 0, LadderCatalog.MAX))


static func set_last_choice(data: Dictionary, room: int, rung: int) -> void:
	data["last"] = {"room": RoomCatalog.IDS[room], "rung": rung}


## One star per two cleared waves, five for the win, up to four for lives kept and two per
## ladder step of a won run.
static func stars_for_run(waves_cleared: int, won: bool, lives: int, rung: int = 0) -> int:
	@warning_ignore("integer_division")
	var total: int = maxi(waves_cleared, 0) / 2
	if won:
		@warning_ignore("integer_division")
		total += WIN_STARS + clampi(lives, 0, 20) / 5
		total += rung * LadderCatalog.STARS_PER_STEP
	return total


static func can_buy(data: Dictionary, id: String, full_game: bool) -> bool:
	if not MetaCatalog.has_item(id) or is_unlocked(data, id):
		return false
	if MetaCatalog.needs_full_game(id) and not full_game:
		return false
	return stars(data) >= MetaCatalog.cost(id)


static func buy(data: Dictionary, id: String, full_game: bool) -> bool:
	if not can_buy(data, id, full_game):
		return false
	_set_profile(data, "stars", stars(data) - MetaCatalog.cost(id))
	var list: Array = unlocked(data).duplicate()
	list.append(id)
	data["unlocked"] = list
	return true


## Books a finished run. Returns the stars it earned.
static func record_run(
	data: Dictionary,
	waves_cleared: int,
	won: bool,
	lives: int,
	score: int,
	room: int = RoomCatalog.Room.BEDROOM,
	rung: int = 0
) -> int:
	var earned: int = stars_for_run(waves_cleared, won, lives, maxi(rung, 0))
	var rooms: Dictionary = SimJson.dict_of(data.get("rooms")).duplicate()
	rooms[RoomCatalog.IDS[room]] = {
		"best_wave": maxi(room_best_wave(data, room), waves_cleared),
		"wins": room_wins(data, room) + (1 if won else 0),
		# A daily run has no step (-1): it opens nothing on the ladder.
		"rung": maxi(room_rung(data, room), rung if won else -1),
	}
	data["rooms"] = rooms
	SaveProfile.record_run(data, score, 0)
	_set_profile(data, "stars", stars(data) + earned)
	_set_profile(data, "best_wave", maxi(best_wave(data), waves_cleared))
	if won:
		_set_profile(data, "wins", wins(data) + 1)
	return earned


static func has_saved_run(data: Dictionary) -> bool:
	return SimJson.dict_of(saved_run(data).get("sim")).has("seed")


static func saved_run(data: Dictionary) -> Dictionary:
	return SimJson.dict_of(data.get("run"))


static func saved_run_is_daily(data: Dictionary) -> bool:
	return str(saved_run(data).get("daily", "")) != ""


## daily_key is "" for a normal run, otherwise the date of the daily run.
static func save_run(data: Dictionary, sim_data: Dictionary, daily_key: String) -> void:
	data["run"] = {"sim": sim_data, "daily": daily_key}


static func clear_run(data: Dictionary) -> void:
	data["run"] = {}


static func date_key(year: int, month: int, day: int) -> String:
	return "%04d-%02d-%02d" % [year, month, day]


static func daily_best(data: Dictionary, key: String) -> int:
	return SimJson.int_of(SimJson.dict_of(data.get("daily")).get(key))


## Returns true when the score is a new best for that day.
static func record_daily(data: Dictionary, key: String, score: int) -> bool:
	if score <= daily_best(data, key):
		return false
	var daily: Dictionary = SimJson.dict_of(data.get("daily")).duplicate()
	daily[key] = score
	data["daily"] = daily
	return true


static func hint_seen(data: Dictionary, id: String) -> bool:
	return SimJson.array_of(data.get("hints")).has(id)


static func mark_hint(data: Dictionary, id: String) -> void:
	if hint_seen(data, id):
		return
	var list: Array = SimJson.array_of(data.get("hints")).duplicate()
	list.append(id)
	data["hints"] = list


static func _room(data: Dictionary, room: int) -> Dictionary:
	if not RoomCatalog.is_valid(room):
		return {}
	return SimJson.dict_of(SimJson.dict_of(data.get("rooms")).get(RoomCatalog.IDS[room]))


static func _profile_int(data: Dictionary, key: String) -> int:
	return SimJson.int_of(SimJson.dict_of(data.get("profile")).get(key))


static func _set_profile(data: Dictionary, key: String, value: int) -> void:
	var profile: Dictionary = SimJson.dict_of(data.get("profile")).duplicate()
	profile[key] = value
	data["profile"] = profile
