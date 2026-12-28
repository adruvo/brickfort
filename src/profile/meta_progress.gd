class_name MetaProgress
extends RefCounted
## Stars, unlocks, the saved run, daily bests and seen hints inside the save data.
## Views use this instead of raw keys.

const WIN_STARS: int = 5
## Rows of the local best list of an endless run.
const ENDLESS_ROWS: int = 8
## Marks of a solved puzzle box, also the stars it paid.
const PUZZLE_HINTED: int = 1
const PUZZLE_CLEAN: int = 2
## So many waves held in a room, won or lost, turn its window golden: four wins, or seven evenings.
const STEADY: int = 80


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


## Rooms won at least once (x) of the rooms this version has (y): the free version counts
## only its own rooms.
static func rooms_won(data: Dictionary, full_game: bool) -> Vector2i:
	var result: Vector2i = Vector2i.ZERO
	for room: int in RoomCatalog.HOUSE:
		if RoomCatalog.needs_full_game(room) and not full_game:
			continue
		result.y += 1
		result.x += 1 if room_wins(data, room) > 0 else 0
	return result


## Lost normal runs in a room since its last win, see HelpParcel.
static func room_losses(data: Dictionary, room: int) -> int:
	return SimJson.int_of(_room(data, room).get("losses"))


## The player wants no gifts from Teddy's parcel.
static func help_off(data: Dictionary) -> bool:
	return is_same(data.get("help_off"), true)


static func set_help_off(data: Dictionary, off: bool) -> void:
	data["help_off"] = off


## The highest ladder step won in a room, -1 when the room was never won.
static func room_rung(data: Dictionary, room: int) -> int:
	return SimJson.int_of(_room(data, room).get("rung"), -1)


## The deeds done in a room (DeedCatalog).
static func deeds_done(data: Dictionary, room: int) -> Array[int]:
	var deeds: Array[int] = []
	for raw: Variant in SimJson.array_of(_room(data, room).get("deeds")):
		var deed: int = DeedCatalog.done_of(str(raw))
		if DeedCatalog.is_valid(deed) and not deeds.has(deed) and DeedCatalog.room_of(deed) == room:
			deeds.append(deed)
	return deeds


## The highest step won in any room, -1 without a win.
static func best_rung(data: Dictionary) -> int:
	var best: int = -1
	for room: int in RoomCatalog.COUNT:
		best = maxi(best, room_rung(data, room))
	return best


## Notes a deed. Returns false when it was done before.
static func mark_deed(data: Dictionary, deed: int) -> bool:
	if not DeedCatalog.is_valid(deed) or deeds_done(data, DeedCatalog.room_of(deed)).has(deed):
		return false
	_add_mark(data, DeedCatalog.room_of(deed), "deeds", DeedCatalog.IDS[deed])
	return true


## Waves held in a room, won or lost. Saves from before 0.26.0 count their wins.
static func room_waves(data: Dictionary, room: int) -> int:
	return SimJson.int_of(_room(data, room).get("waves"), room_wins(data, room) * WaveTable.COUNT)


static func add_waves(data: Dictionary, room: int, many: int) -> void:
	var rooms: Dictionary = SimJson.dict_of(data.get("rooms")).duplicate()
	var fresh: Dictionary = _room(data, room).duplicate()
	fresh["waves"] = room_waves(data, room) + maxi(many, 0)
	rooms[RoomCatalog.IDS[room]] = fresh
	data["rooms"] = rooms


## The window of a room shines golden for a high step of the ladder, for all of its promises or for
## many waves held there.
static func is_golden(data: Dictionary, room: int) -> bool:
	if room_waves(data, room) >= STEADY and room_wins(data, room) > 0:
		return true
	if room_rung(data, room) >= LadderCatalog.GOLD:
		return true
	return deeds_done(data, room).size() == DeedCatalog.PER_ROOM


static func golden_rooms(data: Dictionary) -> int:
	var total: int = 0
	for room: int in RoomCatalog.HOUSE:
		total += int(is_golden(data, room))
	return total


## Every window is golden: a golden star stands at the toy box from now on.
static func house_is_golden(data: Dictionary) -> bool:
	return golden_rooms(data) == RoomCatalog.HOUSE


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
	if not MetaCatalog.has_item(id) or MetaCatalog.is_gift(id) or is_unlocked(data, id):
		return false
	if MetaCatalog.needs_full_game(id) and not full_game:
		return false
	return stars(data) >= MetaCatalog.cost(id)


## The cheapest thing on the shelf this profile could still buy, "" when it has them all.
static func next_unlock(data: Dictionary, full_game: bool) -> String:
	var best: String = ""
	for id: String in MetaCatalog.ids():
		if is_unlocked(data, id) or MetaCatalog.is_gift(id):
			continue
		if MetaCatalog.needs_full_game(id) and not full_game:
			continue
		if best.is_empty() or MetaCatalog.cost(id) < MetaCatalog.cost(best):
			best = id
	return best


static func buy(data: Dictionary, id: String, full_game: bool) -> bool:
	if not can_buy(data, id, full_game):
		return false
	_set_profile(data, "stars", stars(data) - MetaCatalog.cost(id))
	unlock(data, id)
	return true


## Gives something without a price.
static func unlock(data: Dictionary, id: String) -> void:
	if MetaCatalog.has_item(id) and not is_unlocked(data, id):
		var list: Array = unlocked(data).duplicate()
		list.append(id)
		data["unlocked"] = list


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
	var losses: int = room_losses(data, room)
	if won:
		losses = 0
	elif rung == 0:
		losses += 1
	var rooms: Dictionary = SimJson.dict_of(data.get("rooms")).duplicate()
	var fresh: Dictionary = _room(data, room).duplicate()
	fresh["best_wave"] = maxi(room_best_wave(data, room), waves_cleared)
	fresh["wins"] = room_wins(data, room) + (1 if won else 0)
	# A daily run has no step (-1): it opens nothing on the ladder.
	fresh["rung"] = maxi(room_rung(data, room), rung if won else -1)
	fresh["losses"] = losses
	fresh["waves"] = room_waves(data, room) + waves_cleared
	rooms[RoomCatalog.IDS[room]] = fresh
	data["rooms"] = rooms
	SaveProfile.record_run(data, score, 0)
	_set_profile(data, "stars", stars(data) + earned)
	_set_profile(data, "best_wave", maxi(best_wave(data), waves_cleared))
	if won:
		_set_profile(data, "wins", wins(data) + 1)
	return earned


## Was the room won with this keepsake?
static func keepsake_mark(data: Dictionary, room: int, keepsake: int) -> bool:
	if not KeepsakeCatalog.is_valid(keepsake):
		return false
	var marks: Array = SimJson.array_of(_room(data, room).get("keepsakes"))
	return marks.has(KeepsakeCatalog.IDS[keepsake])


## Notes a room that was won with a keepsake.
static func mark_keepsake(data: Dictionary, room: int, keepsake: int) -> void:
	if KeepsakeCatalog.is_valid(keepsake) and not keepsake_mark(data, room, keepsake):
		_add_mark(data, room, "keepsakes", KeepsakeCatalog.IDS[keepsake])


static func has_saved_run(data: Dictionary) -> bool:
	return SimJson.dict_of(saved_run(data).get("sim")).has("seed")


static func saved_run(data: Dictionary) -> Dictionary:
	return SimJson.dict_of(data.get("run"))


static func saved_run_is_daily(data: Dictionary) -> bool:
	return str(saved_run(data).get("daily", "")) != ""


## daily_key is "" for a normal run, otherwise the date of the daily run; week the same for
## the weekly run.
static func save_run(
	data: Dictionary, sim_data: Dictionary, daily_key: String, week: String = ""
) -> void:
	data["run"] = {"sim": sim_data, "daily": daily_key, "weekly": week}


## Name of the ISO week of a date, for example 2026-W51. unix_time is in seconds (UTC).
static func week_key(unix_time: int) -> String:
	@warning_ignore("integer_division")
	var days: int = unix_time / 86400
	# 1970-01-01 was a Thursday; the Thursday of a week decides its year.
	var weekday: int = posmod(days + 3, 7)
	var thursday: int = days - weekday + 3
	var date: Dictionary = Time.get_date_dict_from_unix_time(thursday * 86400)
	var year: int = date["year"]
	var first: int = int(Time.get_unix_time_from_datetime_string("%04d-01-01" % year))
	@warning_ignore("integer_division")
	var week: int = (thursday - first / 86400) / 7 + 1
	return "%04d-W%02d" % [year, week]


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


## Counters of the profile: runs, waves, pops, bosses, dailies, weeklies, clean_wins,
## few_toys_wins and longest_walk.
static func record(data: Dictionary, id: String) -> int:
	return SimJson.int_of(SimJson.dict_of(data.get("records")).get(id))


static func add_record(data: Dictionary, id: String, amount: int) -> void:
	if amount > 0:
		_set_record(data, id, record(data, id) + amount)


static func raise_record(data: Dictionary, id: String, value: int) -> void:
	if value > record(data, id):
		_set_record(data, id, value)


## Stars of an endless run: one per wave. It does not count as a win of the room.
static func record_endless_stars(data: Dictionary, waves: int, score: int) -> int:
	SaveProfile.record_run(data, score, 0)
	_set_profile(data, "stars", stars(data) + waves)
	return waves


## Books a long night and gives its stars. The record counts the rooms held in all nights, the
## short one has a record of its own.
## whole: every room of this night was held, also of a soft one with fewer rooms.
static func record_night(
	data: Dictionary, night: int, rooms: int, score: int, whole: bool = false
) -> int:
	SaveProfile.record_run(data, score, 0)
	var earned: int = rooms * NightCatalog.STARS_ROOM
	if night == NightCatalog.SHORT_NIGHT:
		raise_record(data, NightCatalog.SHORT_RECORD, NightCatalog.SHORT if whole else rooms)
	else:
		var all: int = NightCatalog.ROOMS if whole else rooms
		raise_record(data, NightCatalog.RECORD, (night - 1) * NightCatalog.ROOMS + all)
		earned += NightCatalog.STARS_NIGHT if all == NightCatalog.ROOMS else 0
	_set_profile(data, "stars", stars(data) + earned)
	return earned


## The best endless runs of a room, the best one first: {score, wave, kills, date}.
static func endless_list(data: Dictionary, room: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var rooms: Dictionary = SimJson.dict_of(data.get("endless"))
	for raw: Variant in SimJson.array_of(rooms.get(RoomCatalog.IDS[room])):
		var row: Dictionary = SimJson.dict_of(raw)
		if not row.is_empty():
			result.append(row)
	return result


static func endless_best_wave(data: Dictionary) -> int:
	var best: int = 0
	for room: int in RoomCatalog.COUNT:
		best = maxi(best, endless_room_wave(data, room))
	return best


## The farthest wave of the endless run of one room.
static func endless_room_wave(data: Dictionary, room: int) -> int:
	var best: int = 0
	for row: Dictionary in endless_list(data, room):
		best = maxi(best, SimJson.int_of(row.get("wave")))
	return best


## Adds a run to the local best list. Returns its place from 1, or 0 when it is not on it.
static func record_endless(data: Dictionary, room: int, wave: int, score: int, date: String) -> int:
	var rows: Array[Dictionary] = endless_list(data, room)
	var place: int = 0
	while place < rows.size() and SimJson.int_of(rows[place].get("score")) >= score:
		place += 1
	if place >= ENDLESS_ROWS:
		return 0
	rows.insert(place, {"score": score, "wave": wave, "date": date})
	rows.resize(mini(rows.size(), ENDLESS_ROWS))
	var rooms: Dictionary = SimJson.dict_of(data.get("endless")).duplicate()
	rooms[RoomCatalog.IDS[room]] = rows
	data["endless"] = rooms
	return place + 1


static func weekly_best(data: Dictionary, week: String) -> int:
	return SimJson.int_of(SimJson.dict_of(data.get("weekly")).get(week))


static func record_weekly(data: Dictionary, week: String, score: int) -> bool:
	if score <= weekly_best(data, week):
		return false
	var weekly: Dictionary = SimJson.dict_of(data.get("weekly")).duplicate()
	weekly[week] = score
	data["weekly"] = weekly
	return true


## Ids of the solved puzzle boxes.
static func puzzles_solved(data: Dictionary) -> Array:
	return SimJson.dict_of(data.get("puzzles")).keys()


## How many boxes were solved without a hint.
static func puzzles_clean(data: Dictionary) -> int:
	var total: int = 0
	var puzzles: Dictionary = SimJson.dict_of(data.get("puzzles"))
	for id: Variant in puzzles:
		total += 1 if SimJson.int_of(puzzles[id]) >= PUZZLE_CLEAN else 0
	return total


static func puzzle_mark(data: Dictionary, id: String) -> int:
	return SimJson.int_of(SimJson.dict_of(data.get("puzzles")).get(id))


## Books a solved box. The first time pays stars; a later try without a hint improves the
## mark. Returns the stars.
static func record_puzzle(data: Dictionary, id: String, with_hint: bool) -> int:
	var before: int = puzzle_mark(data, id)
	var mark: int = PUZZLE_HINTED if with_hint else PUZZLE_CLEAN
	if mark <= before:
		return 0
	var puzzles: Dictionary = SimJson.dict_of(data.get("puzzles")).duplicate()
	puzzles[id] = mark
	data["puzzles"] = puzzles
	var earned: int = mark - before
	_set_profile(data, "stars", stars(data) + earned)
	return earned


static func hint_seen(data: Dictionary, id: String) -> bool:
	return SimJson.array_of(data.get("hints")).has(id)


static func mark_hint(data: Dictionary, id: String) -> void:
	if hint_seen(data, id):
		return
	var list: Array = SimJson.array_of(data.get("hints")).duplicate()
	list.append(id)
	data["hints"] = list


static func _add_mark(data: Dictionary, room: int, list: String, id: String) -> void:
	var rooms: Dictionary = SimJson.dict_of(data.get("rooms")).duplicate()
	var fresh: Dictionary = _room(data, room).duplicate()
	var marks: Array = SimJson.array_of(fresh.get(list)).duplicate()
	marks.append(id)
	fresh[list] = marks
	rooms[RoomCatalog.IDS[room]] = fresh
	data["rooms"] = rooms


static func _set_record(data: Dictionary, id: String, value: int) -> void:
	var records: Dictionary = SimJson.dict_of(data.get("records")).duplicate()
	records[id] = value
	data["records"] = records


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


## Gifts of Teddy's parcel (HelpParcel) in the next normal run in the room on step 0 of the ladder.
static func parcel(data: Dictionary, room: int) -> int:
	return 0 if help_off(data) else parcel_waiting(data, room)


## Gifts that lie ready for the room, also while the player wants none.
static func parcel_waiting(data: Dictionary, room: int) -> int:
	if room_wins(data, room) > 0:
		return 0
	var packed: int = HelpParcel.PACKED.get(room, 0)
	return clampi(room_losses(data, room) + packed, 0, HelpParcel.MAX)
