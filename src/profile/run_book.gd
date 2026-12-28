class_name RunBook
extends RefCounted
## Books a finished run in the save data and says what came out of it: stars, records, the
## leaderboard to show and what the run opened. The results screen only draws this.

var won: bool = false
var waves: int = 0
var score: int = 0
var stars: int = 0
var endless: bool = false
## Which night it was (0 the short one), -1 for every other run, and how many rooms were held.
var night: int = -1
var rooms: int = 0
var rooms_all: int = 0
## Name of the leaderboard this run counts for, "" for none.
var board: String = ""
var daily_key: String = ""
var week: String = ""
## Place on the local best list of the endless run, 0 when it is not on it.
var place: int = 0
var new_best: bool = false
## Why a normal run was lost, null when it was won or never had an end.
var review: RunReview
## Gifts of Teddy's parcel that wait for the next try in this room.
var gifts: int = 0
## The garden was won for the first time: the story of the house ends.
var ending: bool = false
## The deed that was done with this run for the first time, NONE for none.
var deed: int = DeedCatalog.NONE
## A set of whims was won with for the first time (WhimBook).
var whims: Array[int] = []
## The run brought a toy (ToyGifts).
var toy: bool = false
## The room whose window just turned golden, -1 for none.
var golden: int = -1
## What the run opened: translation key and its values.
var news: Array[Dictionary] = []
## Ids of achievements earned with this run.
var achievements: PackedStringArray = PackedStringArray()


static func finish(data: Dictionary, start: RunStart, full_game: bool, unix_time: int) -> RunBook:
	var book: RunBook = RunBook.new()
	var sim: TdSim = start.sim
	book.won = sim.phase == TdSim.Phase.WON
	book.waves = sim.waves_cleared
	book.score = sim.score()
	book.daily_key = start.daily_key
	book.week = start.week
	book.endless = sim.plan.endless
	var open_before: PackedStringArray = _open_things(data, full_game)
	var home_before: bool = LateBook.is_home(data)
	var golden_before: Array[int] = _golden(data)
	var keys_before: int = Road.keys(data)
	var event: bool = not start.daily_key.is_empty() or not start.week.is_empty()
	if book.endless:
		book.stars = MetaProgress.record_endless_stars(data, book.waves, book.score)
		book.place = MetaProgress.record_endless(
			data, sim.room, book.waves, book.score, RunStart.date_key(unix_time)
		)
		book.board = GameConfig.endless_board(sim.room)
		book.new_best = book.place == 1
	elif NightRun.plan_of(sim) != null:
		var plan: NightPlan = NightRun.plan_of(sim)
		book.night = plan.night
		book.rooms = NightRun.rooms_held(sim)
		book.rooms_all = plan.rooms()
		for leg: int in plan.leg + 1:
			var held: int = NightCatalog.WAVES if leg < plan.leg else sim.waves_cleared
			MetaProgress.add_waves(data, plan.route[leg], held)
		book.waves += plan.waves_before
		var whole: bool = book.rooms == book.rooms_all
		book.stars = MetaProgress.record_night(data, book.night, book.rooms, book.score, whole)
	else:
		# A daily or weekly run has no step (-1): it opens nothing on the ladder.
		book.stars = MetaProgress.record_run(
			data, book.waves, book.won, sim.lives, book.score, sim.room, -1 if event else sim.rung
		)
	if not start.daily_key.is_empty():
		book.board = GameConfig.daily_board(start.daily_key)
		book._count_event(data, "dailies", MetaProgress.daily_best(data, start.daily_key))
		if book.won:
			MetaProgress.add_record(data, "daily_wins", 1)
		book.new_best = MetaProgress.record_daily(data, start.daily_key, book.score)
	elif not start.week.is_empty():
		book.board = GameConfig.weekly_board(start.week)
		book._count_event(data, "weeklies", MetaProgress.weekly_best(data, start.week))
		book.new_best = MetaProgress.record_weekly(data, start.week, book.score)
	if LateBook.is_home(data):
		book.ending = not home_before
	if TdDeed.is_done(sim) and MetaProgress.mark_deed(data, sim.plan.deed):
		book.deed = sim.plan.deed
	if WhimBook.book(data, sim):
		book.whims = sim.plan.whims
	for room: int in _golden(data):
		book.golden = room if not golden_before.has(room) else book.golden
	if book.won and not event and book.night < 0:
		MetaProgress.mark_keepsake(data, sim.room, sim.setup.keepsake)
	var place: String = RoomCatalog.IDS[sim.room] if book.night < 0 else Road.NIGHT_PLACE
	Road.walk(data, place, book.waves, keys_before, book.won)
	Road.book(data, sim)
	var late: int = LateBook.book(data, sim, home_before)
	book._tell_keys(data, keys_before, full_game)
	book.toy = ToyGifts.earn(data, book.waves, full_game, 2 if book.ending else 1)
	MetaProgress.clear_run(data)
	book._count(data, sim)
	if late >= 0:
		var bug: String = "BUG_%s" % EnemyCatalog.IDS[late].to_upper()
		book.news.append({"key": "RESULT_LATE", "values": {"thing": bug}})
	if DeedCatalog.is_valid(book.deed):
		var name_key: String = DeedCatalog.name_key(book.deed)
		book.news.append({"key": "RESULT_DEED", "values": {"thing": name_key}})
	for whim: int in book.whims:
		book.news.append({"key": "RESULT_WHIM", "values": {"thing": WhimCatalog.name_key(whim)}})
	for opened: String in _open_things(data, full_game):
		if not open_before.has(opened):
			open_before.append(opened)
			book.news.append(_news(opened))
	if not book.won and not book.endless:
		book.review = RunReview.of(sim)
		if not event and sim.rung == 0 and book.night < 0:
			book.gifts = MetaProgress.parcel(data, sim.room)
	data["dry"] = Road.dry(data) + 1 if book.news.is_empty() else 0
	book.achievements = AchievementBook.collect(data)
	return book


static func _golden(data: Dictionary) -> Array[int]:
	var shining: Array[int] = []
	for room: int in RoomCatalog.COUNT:
		if MetaProgress.is_golden(data, room):
			shining.append(room)
	return shining


## A key or a half one, while there is a door to open with it.
func _tell_keys(data: Dictionary, before: int, full_game: bool) -> void:
	var door: int = Road.next_door(data, full_game)
	if door < 0:
		return
	if Road.keys(data) > before:
		var values: Dictionary = {
			"room": RoomCatalog.name_key(door), "have": Road.keys(data), "need": Road.DOORS[door]
		}
		news.append({"key": "RESULT_KEYS", "values": values})
	elif waves >= Road.HALF_FROM:
		news.append({"key": "RESULT_HALF_KEY", "values": {}})


## The first finished daily or weekly run of its date counts, repeats do not.
func _count_event(data: Dictionary, record: String, best_before: int) -> void:
	if best_before == 0 and score > 0:
		MetaProgress.add_record(data, record, 1)


func _count(data: Dictionary, sim: TdSim) -> void:
	MetaProgress.add_record(data, "runs", 1)
	MetaProgress.add_record(data, "waves", waves)
	MetaProgress.add_record(data, "pops", sim.enemies.kills)
	MetaProgress.add_record(data, "bosses", sim.enemies.boss_kills)
	var stats: RunStats = sim.combat.stats
	MetaProgress.add_record(data, "jack_pops", stats.pops_of(ToyCatalog.Toy.JACK))
	MetaProgress.add_record(data, "train_pops", stats.pops_of(ToyCatalog.Toy.TRAIN))
	MetaProgress.add_record(data, "dares", sim.cards.kept)
	MetaProgress.raise_record(data, "longest_walk", sim.grid.shortest_path())
	if not won or night >= 0:
		return
	if sim.lives >= TdSim.START_LIVES:
		MetaProgress.add_record(data, "clean_wins", 1)
	if sim.combat.stats.toy.size() <= AchievementCatalog.FEW_TOYS:
		MetaProgress.add_record(data, "few_toys_wins", 1)


## Everything this profile may start, as short names to compare before and after a run.
static func _open_things(data: Dictionary, full_game: bool) -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for room: int in RoomCatalog.COUNT:
		var id: String = RoomCatalog.IDS[room]
		if MetaCatalog.room_open(data, room, full_game):
			if room != RoomCatalog.Room.BEDROOM:
				result.append("room:%s" % id)
			for step: int in range(1, MetaCatalog.open_rung(data, room, full_game) + 1):
				result.append("step:%d" % step)
		if MetaCatalog.endless_open(data, room, full_game):
			result.append("endless")
		if Road.has_keepsake(data, room):
			result.append("keepsake:%s" % KeepsakeCatalog.IDS[room])
	if NightBook.is_open(data, full_game):
		result.append("night")
	if Road.short_night_open(data, full_game):
		result.append("short_night")
	return result


static func _news(opened: String) -> Dictionary:
	if opened.begins_with("room:"):
		var room: int = RoomCatalog.room_of(opened.trim_prefix("room:"))
		return {"key": "RESULT_ROOM", "values": {"room": RoomCatalog.name_key(room)}}
	if opened == "night":
		return {"key": "RESULT_NIGHT_OPEN", "values": {}}
	if opened == "short_night":
		return {"key": "RESULT_SHORT_NIGHT_OPEN", "values": {}}
	if opened == "endless":
		return {"key": "RESULT_ENDLESS", "values": {}}
	if opened.begins_with("keepsake:"):
		var thing: int = KeepsakeCatalog.index_of(opened.trim_prefix("keepsake:"))
		return {"key": "RESULT_KEEPSAKE", "values": {"thing": KeepsakeCatalog.name_key(thing)}}
	return {"key": "RESULT_NEXT_STEP", "values": {"step": opened.trim_prefix("step:")}}
