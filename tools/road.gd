extends SceneTree
## Walks the road of docs/road.md: a new profile does what the big card of the menu says, run
## after run, takes a toy after each and spends its stars. Prints the way of every player, the runs
## to the ending, how often a room came in a row and the longest stretch without a new thing.
##   godot --headless --path . -s res://tools/road.gd -- [players] [options]
## Options: focus or novice (default mazer), hours-N (goes on until hour N, else to the
## ending), seed-N, each (the timeline of every player), one (only the timeline of the first).
## Exit code 1 when a player saw a room three times in a row or waited too long for a new thing.

const THREADS: int = 4
const DAY: int = 86400
const MOST_RUNS: int = 60
## Building, reading and looking around for every wave, in minutes, and a puzzle box as a whole.
const BUILDING: float = 0.5
const BOX: float = 5.0
const LONGEST: float = 20.0

var _players: int = 8
var _hours: float = 0.0
var _seed: int = 9000
var _options: PackedStringArray = PackedStringArray()
var _style: TdBot.Style = TdBot.Style.MAZER
var _rows: Array[Player] = []
## RunRequest is static: one thread at a time asks for its run.
var _door: Mutex = Mutex.new()


class Player:
	var data: Dictionary = SaveMigrations.defaults()
	var minutes: float = 0.0
	var runs: int = 0
	## Run and minute of the ending, 0 before it.
	var ending: int = 0
	var ending_minute: float = 0.0
	var toys_at_ending: int = 0
	var all_toys: float = 0.0
	var row: int = 0
	var gap: float = 0.0
	var gap_from: float = 0.0
	var last_new: float = 0.0
	## Every wait longer than LONGEST, from which minute on.
	var waits: PackedStringArray = PackedStringArray()
	## Kits of the runs after the ending: played and won.
	var kits: Dictionary[String, Vector2i] = {}
	## Bugs, special waves and guests met so far.
	var met: Dictionary[String, bool] = {}
	## Goals by kind: tried and reached, before the ending and after it, and the most lost in a row.
	var goals: Dictionary[String, PackedInt32Array] = {}
	var losing: Dictionary[String, int] = {}
	var lines: PackedStringArray = PackedStringArray()


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_players = argument.to_int()
		elif argument.begins_with("hours-"):
			_hours = argument.trim_prefix("hours-").to_float()
		elif argument.begins_with("seed-"):
			_seed = argument.trim_prefix("seed-").to_int()
		else:
			_options.append(argument)
	if _options.has("focus"):
		_style = TdBot.Style.FOCUS
	elif _options.has("novice"):
		_style = TdBot.Style.NOVICE
	for index: int in _players:
		_rows.append(Player.new())
	var group: int = WorkerThreadPool.add_group_task(_walk, _players, THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	quit(_report())


func _walk(index: int) -> void:
	var player: Player = _rows[index]
	while player.runs < MOST_RUNS and not _is_done(player):
		var step: NextStep = NextStep.of(player.data, true)
		if step.kind == NextStep.Kind.GIFT:
			_spend(player)
			continue
		if step.puzzle >= 0:
			var id: String = PuzzleCatalog.id_of(step.puzzle)
			player.minutes += BOX
			MetaProgress.record_puzzle(player.data, id, true)
			Road.rest(player.data)
			_note(player, "box %s" % id, PackedStringArray(["a box"]))
			_spend(player)
			continue
		_run(player, step, _seed + index * 1009 + player.runs * 13)


func _is_done(player: Player) -> bool:
	if player.ending == 0:
		return false
	return player.minutes >= _hours * 60.0


func _run(player: Player, step: NextStep, run_seed: int) -> void:
	player.runs += 1
	_door.lock()
	step.request()
	RunRequest.forced_seed = run_seed
	var start: RunStart = RunStart.create(player.data, true, DAY * player.runs, run_seed)
	_door.unlock()
	var bot: TdBot = TdBot.new(run_seed * 3 + 1, _style)
	while true:
		bot.run(start.sim, start.sim.ticks + 200000)
		if NightRun.plan_of(start.sim) == null or not NightRun.goes_on(start.sim):
			break
		start.sim = _next_room(player, start.sim)
	_first_time(player, start.sim)
	_count_goal(player, start.sim)
	_count_kit(player, start.sim)
	_meet(player, start.sim)
	var book: RunBook = RunBook.finish(player.data, start, true, DAY * player.runs)
	player.minutes += float(start.sim.ticks) / 1800.0 + BUILDING * float(book.waves + 1)
	var fresh: PackedStringArray = PackedStringArray()
	for news: Dictionary in book.news:
		var key: String = str(news["key"])
		if key != "RESULT_KEYS" and key != "RESULT_HALF_KEY":
			var values: Dictionary = news["values"]
			fresh.append(" ".join([key.trim_prefix("RESULT_").to_lower()] + values.values()))
	if book.golden >= 0:
		fresh.append("golden window")
	if book.night > 0 and book.rooms == NightCatalog.rooms_of(book.night):
		fresh.append("night %d held" % book.night)
	if book.ending:
		fresh.append("THE ENDING")
		player.ending = player.runs
		player.ending_minute = player.minutes
	var place: String = Road.NIGHT_PLACE if book.night >= 0 else RoomCatalog.IDS[start.sim.room]
	if player.ending == 0 or book.ending:
		player.row = maxi(player.row, Road.in_a_row(player.data, place))
	var words: String = place
	if DeedCatalog.is_valid(start.sim.plan.deed):
		words += (
			" deed %s%s"
			% [DeedCatalog.IDS[start.sim.plan.deed], "" if TdDeed.is_kept(start.sim) else " broken"]
		)
	elif start.sim.rung > 0:
		words += " step %d" % start.sim.rung
	elif start.sim.plan.endless:
		words += " endless"
	for whim: int in start.sim.plan.whims:
		words += " %s" % WhimCatalog.IDS[whim]
	words += " wave %d %s" % [book.waves, "won" if book.won else "lost"]
	fresh.append_array(_spend_words(player))
	_note(player, words, fresh)
	if book.ending:
		player.toys_at_ending = _toys(player)


## Books how the goal of this run ended, and how often this kind was lost since it was last reached.
func _count_goal(player: Player, sim: TdSim) -> void:
	var kind: String = Falls.kind_of(sim)
	if kind.is_empty():
		return
	var reached: bool = sim.phase == TdSim.Phase.WON
	if kind == Falls.PROMISE:
		reached = TdDeed.is_done(sim)
	var row: PackedInt32Array = player.goals.get(kind, PackedInt32Array([0, 0, 0, 0, 0]))
	var late: int = 2 * int(player.ending > 0)
	row[late] += 1
	row[late + 1] += int(reached)
	player.losing[kind] = 0 if reached else player.losing.get(kind, 0) + 1
	row[4] = maxi(row[4], player.losing[kind])
	player.goals[kind] = row


## Which kits carry the runs after the ending. Nights and boxes choose toys in another way.
func _count_kit(player: Player, sim: TdSim) -> void:
	if player.ending == 0 or NightRun.plan_of(sim) != null:
		return
	var names: PackedStringArray = PackedStringArray()
	for toy: int in ToyCatalog.COUNT:
		if sim.setup.toys[toy]:
			names.append(ToyCatalog.IDS[toy])
	if names.size() == ToyCatalog.COUNT:
		return
	var kit: String = " ".join(names)
	var won: int = int(sim.phase == TdSim.Phase.WON)
	player.kits[kit] = player.kits.get(kit, Vector2i.ZERO) + Vector2i(1, won)


## A rule nobody told this player before is new when the run begins: a step of the ladder, a deed,
## a night or an endless run.
func _first_time(player: Player, sim: TdSim) -> void:
	var rule: String = "step %d" % sim.rung if sim.rung > 0 else ""
	if DeedCatalog.is_valid(sim.plan.deed):
		rule = "deed %s" % DeedCatalog.IDS[sim.plan.deed]
	elif sim.plan.endless:
		rule = "endless"
	elif not sim.plan.whims.is_empty() and NightRun.plan_of(sim) == null:
		rule = "whims %d" % WhimCatalog.mask(sim.plan.whims) if sim.plan.wakes == 1 else ""
	elif NightRun.plan_of(sim) != null:
		rule = "short night" if NightRun.plan_of(sim).is_short() else "long night"
	if not rule.is_empty() and not player.met.has(rule):
		player.met[rule] = true
		_new_at(player, player.minutes)


## New things inside of a run: the first time a bug walks in or a special wave is dealt.
func _meet(player: Player, sim: TdSim) -> void:
	var night: NightPlan = NightRun.plan_of(sim)
	if night != null:
		if night.met_stranger(sim.waves_cleared + 1):
			_meet_in_night(player, sim, night)
		return
	var long: float = float(sim.ticks) / 1800.0 + BUILDING * float(sim.waves_cleared + 1)
	for wave: int in range(1, sim.waves_cleared + 2):
		var names: PackedStringArray = PackedStringArray()
		for bugs: Vector2i in sim.plan.summary(wave):
			names.append(EnemyCatalog.IDS[bugs.x])
		var card: WaveCard = sim.plan.evening.card(wave)
		if card != null and card.card != CardCatalog.Card.CROWD:
			names.append("card %d" % card.card)
		if TdWhims.woke(sim.plan, wave):
			names.append("whims %d" % WhimCatalog.mask(sim.plan.whims))
		for thing: String in names:
			if player.met.has(thing):
				continue
			player.met[thing] = true
			_new_at(player, player.minutes + long * float(wave - 1) / float(sim.waves_cleared + 1))


## Somebody who came half way through a long night.
func _meet_in_night(player: Player, sim: TdSim, night: NightPlan) -> void:
	var thing: String = EnemyCatalog.IDS[night.stranger]
	if player.met.has(thing):
		return
	player.met[thing] = true
	var waves: int = night.waves_before + sim.waves_cleared + 1
	var long: float = float(sim.ticks) / 1800.0 + BUILDING * float(waves)
	var before: int = night.stranger_leg() * NightCatalog.WAVES + NightCatalog.STRANGER_WAVE - 1
	_new_at(player, player.minutes + long * float(before) / float(waves))


## Something new at this minute: how long was it quiet before?
func _new_at(player: Player, minute: float) -> void:
	if minute - player.last_new > player.gap:
		player.gap = minute - player.last_new
		player.gap_from = player.last_new
	if minute - player.last_new > LONGEST:
		player.waits.append("%.0f from %.0f" % [minute - player.last_new, player.last_new])
	player.last_new = maxf(player.last_new, minute)


func _spend(player: Player) -> void:
	var fresh: PackedStringArray = _spend_words(player)
	if not fresh.is_empty():
		_note(player, "shelf", fresh)


## Takes the toys that wait and buys the cheapest thing first.
func _spend_words(player: Player) -> PackedStringArray:
	var fresh: PackedStringArray = PackedStringArray()
	while ToyGifts.waiting(player.data, true) > 0:
		var toy: int = ToyGifts.offer(player.data, true)[0]
		ToyGifts.take(player.data, toy, true)
		fresh.append("toy %s" % ToyCatalog.IDS[toy])
		if _toys(player) == ToyCatalog.COUNT:
			player.all_toys = player.minutes
	var next: String = MetaProgress.next_unlock(player.data, true)
	while next != "" and MetaProgress.buy(player.data, next, true):
		fresh.append("bought %s" % next)
		next = MetaProgress.next_unlock(player.data, true)
	return fresh


func _toys(player: Player) -> int:
	return MetaCatalog.setup_for(MetaProgress.unlocked(player.data), true).toys.count(true)


func _note(player: Player, words: String, fresh: PackedStringArray) -> void:
	if not fresh.is_empty():
		_new_at(player, player.minutes)
	player.lines.append(
		"%5.0f min  run %2d  %-34s %s" % [player.minutes, player.runs, words, ", ".join(fresh)]
	)


func _report() -> int:
	var endings: Array[int] = []
	var bad: bool = false
	print("player  ending: run  minute  toys   all toys  in a row  longest stretch")
	for index: int in _players:
		var player: Player = _rows[index]
		endings.append(player.ending)
		bad = bad or player.row > Road.ENOUGH or player.gap > LONGEST
		print(
			(
				"%6d  %11d  %6.0f  %4d  %5.0f min  %8d  %3.0f min from %.0f"
				% [
					index,
					player.ending,
					player.ending_minute,
					player.toys_at_ending,
					player.all_toys,
					player.row,
					player.gap,
					player.gap_from,
				]
			)
		)
		print("        waits over %.0f: %s" % [LONGEST, ", ".join(player.waits)])
		if _options.has("each") or (_options.has("one") and index == 0):
			print("\n".join(player.lines))
	_report_goals()
	_report_kits()
	endings.sort()
	@warning_ignore("integer_division")
	var middle: int = endings[_players / 2]
	print("runs to the ending: %s, middle %d" % [str(endings), middle])
	return 1 if bad else 0


## Every kind of goal over all players, and the share of goals reached after the ending.
func _report_goals() -> void:
	var tried: int = 0
	var reached: int = 0
	for kind: String in [
		Falls.ROOM, Falls.STEP, Falls.PROMISE, Falls.WHIM, Falls.NIGHT, Falls.SHORT_NIGHT
	]:
		var sum: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0])
		for player: Player in _rows:
			var row: PackedInt32Array = player.goals.get(kind, sum)
			for index: int in 4 if player.goals.has(kind) else 0:
				sum[index] += row[index]
			sum[4] = maxi(sum[4], row[4])
		tried += sum[2]
		reached += sum[3]
		print(
			(
				"%-11s  before %d/%d  after %d/%d  lost in a row %d"
				% [kind, sum[1], sum[0], sum[3], sum[2], sum[4]]
			)
		)
	print(
		(
			"after the ending: %d of %d goals reached (%d%%)"
			% [reached, tried, roundi(100.0 * float(reached) / float(maxi(tried, 1)))]
		)
	)


## The kits of all players after the ending, the most played one first.
func _report_kits() -> void:
	var all: Dictionary[String, Vector2i] = {}
	for player: Player in _rows:
		for kit: String in player.kits:
			all[kit] = all.get(kit, Vector2i.ZERO) + player.kits[kit]
	var names: Array[String] = all.keys()
	names.sort_custom(func(one: String, two: String) -> bool: return all[one].x > all[two].x)
	for kit: String in names.slice(0, 8):
		print("kit %d/%d  %s" % [all[kit].y, all[kit].x, kit])


## The stairs of a long night: another door and another thing in every run. What was never seen
## there before is new.
func _next_room(player: Player, sim: TdSim) -> TdSim:
	var dice: int = player.runs + NightRun.plan_of(sim).leg
	var things: Array[int] = NightRun.things(sim)
	var held: int = NightRun.rooms_held(sim)
	var minute: float = float(sim.ticks) / 1800.0 + BUILDING * float(held * NightCatalog.WAVES)
	for thing: int in things + [StairsCatalog.Thing.NONE]:
		if not player.met.has("stairs %d" % thing):
			player.met["stairs %d" % thing] = true
			_new_at(player, player.minutes + minute)
	return NightRun.next(sim, NightRun.by_worth(sim), dice % 2, things[dice % things.size()])
