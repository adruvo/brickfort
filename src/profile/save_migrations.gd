class_name SaveMigrations
extends RefCounted
## Save format versions and the chain that upgrades old files step by step.
##
## To change the format: bump CURRENT_VERSION, add _vN_to_vN+1, add it to migrate(),
## add test/fixtures/saves/vN+1.json and a test. Never edit an old step.
##
## v1: {version, score}
## v2: {version, best_score, runs}
## v3: {version, profile: {best_score, runs, pickups}, unlocked: [], daily: {}}
## v4: profile gains stars, wins and best_wave; run: {} (a saved run), hints: []
## v5: rooms: {id: {best_wave, wins, rung}}, last: {room, rung}
## v6: records: {name: number}, endless: {room: [best runs]}, weekly: {week: score},
##     puzzles: {id: 1 solved with a hint, 2 without}, achievements: [ids]; a run has "weekly"
## v7: a room has "losses" (normal runs lost since its last win), help_off: no gifts for them
## v8: opened: what was open before the doors had keys (Road), halves: half keys, trail: the places
##     of the last runs, tried: the last deeds,
##     falls: goals lost by kind, fall_row: {kind, times} the last ones in a row (Falls),
##     dry: runs in a row that brought nothing new,
##     gifts: {waiting, line} (ToyGifts); a room can have "deeds": [ids]

const CURRENT_VERSION: int = 8


static func defaults() -> Dictionary:
	return {
		"version": CURRENT_VERSION,
		"profile":
		{"best_score": 0, "runs": 0, "pickups": 0, "stars": 0, "wins": 0, "best_wave": 0},
		"unlocked": [],
		"daily": {},
		"run": {},
		"hints": [],
		"rooms": {},
		"last": {},
		"records": {},
		"endless": {},
		"weekly": {},
		"puzzles": {},
		"achievements": [],
		"help_off": false,
		"opened": [],
		"halves": 0,
		"trail": [],
		"tried": [],
		"falls": {},
		"fall_row": {},
		"dry": 0,
		"gifts": {},
	}


## Version stored in the data, 0 when missing or not a whole number.
static func version_of(data: Dictionary) -> int:
	var raw: Variant = data.get("version", 0)
	if raw is int:
		var whole: int = raw
		return whole
	if raw is float:
		var number: float = raw
		if number == floor(number):
			return int(number)
	return 0


static func can_migrate(data: Dictionary) -> bool:
	var version: int = version_of(data)
	return version >= 1 and version <= CURRENT_VERSION


## Returns upgraded data at CURRENT_VERSION, or an empty dictionary when the version is
## unknown (missing, zero, or newer than this build).
static func migrate(data: Dictionary) -> Dictionary:
	if not can_migrate(data):
		return {}
	var result: Dictionary = data.duplicate(true)
	var version: int = version_of(result)
	while version < CURRENT_VERSION:
		match version:
			1:
				result = _v1_to_v2(result)
			2:
				result = _v2_to_v3(result)
			3:
				result = _v3_to_v4(result)
			4:
				result = _v4_to_v5(result)
			5:
				result = _v5_to_v6(result)
			6:
				result = _v6_to_v7(result)
			7:
				result = _v7_to_v8(result)
		version += 1
		result["version"] = version
	return _fill_missing(result, defaults())


static func _v1_to_v2(data: Dictionary) -> Dictionary:
	var score: int = _int_of(data.get("score", 0))
	return {"version": 2, "best_score": score, "runs": 1 if score > 0 else 0}


static func _v2_to_v3(data: Dictionary) -> Dictionary:
	return {
		"version": 3,
		"profile":
		{
			"best_score": _int_of(data.get("best_score", 0)),
			"runs": _int_of(data.get("runs", 0)),
			"pickups": 0,
		},
		"unlocked": [],
		"daily": {},
	}


static func _v3_to_v4(data: Dictionary) -> Dictionary:
	var profile: Dictionary = {}
	var raw: Variant = data.get("profile")
	if raw is Dictionary:
		profile = raw
	profile["stars"] = 0
	profile["wins"] = 0
	profile["best_wave"] = 0
	data["profile"] = profile
	data["run"] = {}
	data["hints"] = []
	data["version"] = 4
	return data


## Everything played so far happened in the bedroom on the normal step.
static func _v4_to_v5(data: Dictionary) -> Dictionary:
	var best: int = 0
	var won: int = 0
	var raw: Variant = data.get("profile")
	if raw is Dictionary:
		var profile: Dictionary = raw
		best = _int_of(profile.get("best_wave", 0))
		won = _int_of(profile.get("wins", 0))
	data["rooms"] = {}
	if best > 0:
		var rung: int = 0 if won > 0 else -1
		data["rooms"] = {"bedroom": {"best_wave": best, "wins": won, "rung": rung}}
	data["last"] = {}
	data["version"] = 5
	return data


## The counters start with what the old profile proves: its runs, waves and daily scores.
static func _v5_to_v6(data: Dictionary) -> Dictionary:
	var records: Dictionary = {}
	var raw: Variant = data.get("profile")
	if raw is Dictionary:
		var profile: Dictionary = raw
		records["runs"] = _int_of(profile.get("runs", 0))
		records["waves"] = _int_of(profile.get("best_wave", 0))
	var raw_daily: Variant = data.get("daily")
	if raw_daily is Dictionary:
		var daily: Dictionary = raw_daily
		records["dailies"] = daily.size()
	data["records"] = records
	data["endless"] = {}
	data["weekly"] = {}
	data["puzzles"] = {}
	data["achievements"] = []
	data["version"] = 6
	return data


## Who plays the bedroom without a win so far finds the parcel for the runs already lost.
static func _v6_to_v7(data: Dictionary) -> Dictionary:
	var runs: int = 0
	var raw_records: Variant = data.get("records")
	if raw_records is Dictionary:
		var records: Dictionary = raw_records
		runs = _int_of(records.get("runs", 0))
	var raw_rooms: Variant = data.get("rooms")
	if raw_rooms is Dictionary:
		var rooms: Dictionary = raw_rooms
		for id: Variant in rooms:
			var raw_room: Variant = rooms[id]
			if raw_room is Dictionary:
				var room: Dictionary = raw_room
				var won: bool = _int_of(room.get("wins", 0)) > 0
				room["losses"] = runs if not won and rooms.size() == 1 else 0
	data["help_off"] = false
	data["version"] = 7
	return data


## The doors got keys: whatever was open stays open. A room opened after 10 waves in the one before
## it, the first win brought everything else. Who has fewer keys than the last open door costs now
## gets the missing ones as half keys, so the next door is no farther away than for others.
static func _v7_to_v8(data: Dictionary) -> Dictionary:
	var ids: Array[String] = ["bedroom", "kitchen", "bathroom", "attic", "garden"]
	var costs: Array[int] = [0, 1, 3, 5, 8]
	var rooms: Dictionary = {}
	var raw_rooms: Variant = data.get("rooms")
	if raw_rooms is Dictionary:
		rooms = raw_rooms
	var opened: Array = []
	var won: int = 0
	var last: int = 0
	for index: int in ids.size():
		var room: Dictionary = {}
		var raw_room: Variant = rooms.get(ids[index])
		if raw_room is Dictionary:
			room = raw_room
		won += int(_int_of(room.get("wins", 0)) > 0)
		if last == index and index + 1 < ids.size() and _int_of(room.get("best_wave", 0)) >= 10:
			last = index + 1
			opened.append("room:%s" % ids[last])
	if won > 0:
		opened.append_array(["keepsakes", "ladder", "endless"])
	data["opened"] = opened
	data["halves"] = 2 * maxi(costs[last] - won, 0)
	data["trail"] = []
	data["gifts"] = {}
	data["version"] = 8
	return data


## Adds keys that exist in the template but not in the data. Keeps everything else.
static func _fill_missing(data: Dictionary, template: Dictionary) -> Dictionary:
	for key: Variant in template:
		if not data.has(key):
			data[key] = template[key]
		elif data[key] is Dictionary and template[key] is Dictionary:
			var child: Dictionary = data[key]
			var child_template: Dictionary = template[key]
			data[key] = _fill_missing(child, child_template)
	return data


static func _int_of(value: Variant) -> int:
	if value is int or value is float:
		var number: float = value
		return int(number)
	return 0
