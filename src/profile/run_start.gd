class_name RunStart
extends RefCounted
## Turns a RunRequest and a profile into the sim of a run. The rules of the profile decide:
## a request from an old menu cannot open a room, a step or a mode that is still closed.

var sim: TdSim
## Date of a daily run and ISO week of a weekly run, "" for every other run.
var daily_key: String = ""
var week: String = ""
## Index of the puzzle box, -1 for a normal run.
var puzzle: int = -1


## Reads and resets RunRequest. unix_time is the UTC time of the start in seconds.
static func create(data: Dictionary, full_game: bool, unix_time: int, entropy: int) -> RunStart:
	var start: RunStart = RunStart.new()
	var mode: RunRequest.Mode = RunRequest.mode
	var room: int = RunRequest.room
	var rung: int = RunRequest.rung
	var keepsake: int = RunRequest.keepsake
	var deed: int = RunRequest.deed
	var whims: Array[int] = RunRequest.whims
	var box: int = RunRequest.puzzle
	var soft: int = RunRequest.soft
	var run_seed: int = RunRequest.forced_seed if RunRequest.forced_seed != 0 else entropy
	RunRequest.reset()
	match mode:
		RunRequest.Mode.CONTINUE:
			start._resume(data, full_game)
		RunRequest.Mode.DAILY:
			start._daily(full_game, unix_time)
		RunRequest.Mode.WEEKLY:
			if full_game:
				start._weekly(unix_time)
		RunRequest.Mode.PUZZLE:
			if Road.box_open(data, box, full_game):
				start.puzzle = box
				start.sim = TdPuzzleSim.new(PuzzleCatalog.puzzle(box))
	if start.sim != null:
		return start
	if not MetaCatalog.room_open(data, room, full_game):
		room = RoomCatalog.Room.BEDROOM
	var setup: RunSetup = MetaCatalog.setup_for(MetaProgress.unlocked(data), full_game)
	setup.cards = true
	setup.picks_kit = not RunRequest.all_toys
	setup.knows_room = MetaProgress.room_wins(data, room) > 0
	setup.saw_room = MetaProgress.room_best_wave(data, room) > 0
	if mode == RunRequest.Mode.ENDLESS and MetaCatalog.endless_open(data, room, full_game):
		var plan: WavePlan = WavePlan.create(room, 0)
		plan.endless = true
		start.sim = TdSim.new(run_seed, setup, 0, 0, plan)
		MetaProgress.set_last_choice(data, room, MetaProgress.last_choice(data).y)
		return start
	if mode == RunRequest.Mode.NIGHT and NightBook.is_open(data, full_game):
		start.sim = NightRun.start(run_seed, NightBook.next(data), setup, soft)
		LateBook.invite(data, NightRun.plan_of(start.sim))
		return start
	if mode == RunRequest.Mode.SHORT_NIGHT and Road.short_night_open(data, full_game):
		start.sim = NightRun.start(run_seed, NightCatalog.SHORT_NIGHT, setup, soft)
		return start
	if Road.has_keepsake(data, keepsake):
		setup.keepsake = keepsake
	rung = clampi(rung, 0, MetaCatalog.open_rung(data, room, full_game))
	MetaProgress.set_last_choice(data, room, rung)
	var normal: WavePlan = WavePlan.create(room, rung)
	normal.soft = soft
	normal.gifts = MetaProgress.parcel(data, room) if rung == 0 else 0
	if DeedCatalog.is_valid(deed) and DeedCatalog.room_of(deed) == room:
		if Road.deeds_open(data, room, full_game):
			normal.deed = deed
	if rung == 0 and not DeedCatalog.is_valid(normal.deed):
		normal.whims = WhimBook.allowed(data, whims, room, full_game)
		normal.wakes = WhimBook.wakes(data, normal.whims)
	LateBook.let_in(data, normal)
	start.sim = TdSim.new(run_seed, setup, 0, 0, normal)
	return start


## The room of the daily run: the free version always plays the bedroom.
static func daily_room(unix_time: int, full_game: bool) -> int:
	@warning_ignore("integer_division")
	var days: int = unix_time / 86400
	return days % RoomCatalog.HOUSE if full_game else RoomCatalog.Room.BEDROOM


static func weekly_room(week_name: String) -> int:
	return posmod(SimRng.seed_from_string("room-%s" % week_name), RoomCatalog.HOUSE)


static func date_key(unix_time: int) -> String:
	var date: Dictionary = Time.get_date_dict_from_unix_time(unix_time)
	var year: int = date["year"]
	var month: int = date["month"]
	var day: int = date["day"]
	return MetaProgress.date_key(year, month, day)


func is_puzzle() -> bool:
	return puzzle >= 0


func _resume(data: Dictionary, full_game: bool) -> void:
	if not MetaCatalog.can_continue(data, full_game):
		return
	var saved: Dictionary = MetaProgress.saved_run(data)
	sim = TdSim.from_dict(SimJson.dict_of(saved.get("sim")))
	if sim != null:
		daily_key = str(saved.get("daily", ""))
		week = str(saved.get("weekly", ""))


## The same toys, bricks and twist for everyone, so the scores can be compared.
func _daily(full_game: bool, unix_time: int) -> void:
	daily_key = date_key(unix_time)
	var rules: DailyRules = DailyRules.for_date(daily_key, full_game)
	var plan: WavePlan = WavePlan.create(daily_room(unix_time, full_game), 0)
	plan.twists = rules.twists()
	var run_seed: int = SimRng.seed_from_string("daily-%s" % daily_key)
	var fair: RunSetup = rules.setup(full_game)
	fair.cards = true
	fair.knows_room = true
	sim = TdSim.new(run_seed, fair, 0, 0, plan)


func _weekly(unix_time: int) -> void:
	week = MetaProgress.week_key(unix_time)
	var plan: WavePlan = WavePlan.create(weekly_room(week), 0)
	plan.twists = TwistCatalog.for_week(week)
	var run_seed: int = SimRng.seed_from_string("weekly-%s" % week)
	var fair: RunSetup = RunSetup.everything()
	fair.cards = true
	fair.picks_kit = not RunRequest.all_toys
	fair.knows_room = true
	sim = TdSim.new(run_seed, fair, 0, 0, plan)
