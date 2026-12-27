extends SceneTree
## Plays whole careers of new players: a fresh profile, run after run in one room, stars
## spent on the toy shelf in between, until the first win. The tuning view of the first hour.
##   godot --headless --path . -s res://tools/career.gd -- [careers] [options]
## Options: mazer | focus (default novice), kitchen or another room id, alone (no gifts from
## Teddy's parcel), flicks (the bot flicks bugs back),
## free (the free version), max-N (runs per career, default 12), each.

const THREADS: int = 4
const DAY: int = 86400

var _careers: int = 64
var _options: PackedStringArray = PackedStringArray()
var _room: int = RoomCatalog.Room.BEDROOM
var _style: TdBot.Style = TdBot.Style.NOVICE
var _max_runs: int = 12
## One slot per career: cleared waves per run, the last one is the win when there is one.
var _waves: Array[PackedInt32Array] = []
var _won: PackedByteArray = PackedByteArray()
var _minutes: PackedFloat32Array = PackedFloat32Array()
## One line per lost run: wave, reason, toys and what got through.
var _notes: Array[PackedStringArray] = []


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_careers = argument.to_int()
		elif argument.begins_with("max-"):
			_max_runs = argument.trim_prefix("max-").to_int()
		elif RoomCatalog.room_of(argument) >= 0:
			_room = RoomCatalog.room_of(argument)
		else:
			_options.append(argument)
	if _options.has("mazer"):
		_style = TdBot.Style.MAZER
	elif _options.has("focus"):
		_style = TdBot.Style.FOCUS
	_won.resize(_careers)
	_minutes.resize(_careers)
	for index: int in _careers:
		_waves.append(PackedInt32Array())
		_notes.append(PackedStringArray())
	var group: int = WorkerThreadPool.add_group_task(_play, _careers, THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	_report()
	quit(0)


func _play(index: int) -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.set_help_off(data, _options.has("alone"))
	var full: bool = not _options.has("free")
	var waves: PackedInt32Array = PackedInt32Array()
	if _room != RoomCatalog.Room.BEDROOM:
		_open_room(data, index)
	for run: int in _max_runs:
		var run_seed: int = 5000 + index * 101 + run * 7
		var start: RunStart = _start(data, full, run_seed)
		var bot: TdBot = TdBot.new(run_seed * 3 + 1, _style)
		bot.flicks = _options.has("flicks")
		bot.run(start.sim)
		_minutes[index] += float(start.sim.ticks) / 1800.0
		waves.append(start.sim.waves_cleared)
		RunBook.finish(data, start, full, DAY * run)
		if start.sim.phase == TdSim.Phase.WON:
			_won[index] = 1
			break
		_notes[index].append(_note(start.sim))
		_shop(data, full)
	_waves[index] = waves


func _note(sim: TdSim) -> String:
	var review: RunReview = RunReview.of(sim)
	var toys: PackedStringArray = PackedStringArray()
	for tower: TdTower in sim.combat.towers:
		toys.append("%s%d" % [ToyCatalog.IDS[tower.toy].left(2), tower.variant()])
	var leaks: PackedStringArray = PackedStringArray()
	for leak: Vector2i in review.leaks:
		leaks.append("%d %s" % [leak.y, EnemyCatalog.IDS[leak.x]])
	return (
		"wave %2d  %-12s walk %2d  coins %3d  [%s]  %s"
		% [
			sim.wave,
			str(RunReview.Reason.keys()[review.reason]),
			review.walk,
			review.coins,
			" ".join(toys),
			", ".join(leaks),
		]
	)


## RunRequest is static, so a career on a worker thread starts its runs by itself.
func _start(data: Dictionary, full: bool, run_seed: int) -> RunStart:
	var start: RunStart = RunStart.new()
	var plan: WavePlan = WavePlan.create(_room, 0)
	plan.gifts = MetaProgress.parcel(data, _room)
	var setup: RunSetup = MetaCatalog.setup_for(MetaProgress.unlocked(data), full)
	start.sim = TdSim.new(run_seed, setup, 0, 0, plan)
	return start


## A later room is met with the stars of the rooms before it: a win and some lost runs each.
func _open_room(data: Dictionary, index: int) -> void:
	for room: int in _room:
		MetaProgress.record_run(data, 12, false, 0, 0, room)
		MetaProgress.record_run(data, 14 + index % 4, false, 0, 0, room)
		MetaProgress.record_run(data, 20, true, 10, 0, room)
		for run: int in 3:
			ToyGifts.earn(data, 12, true)
	_shop(data, true)


## Takes the toys that wait and buys the cheapest thing first, like somebody who wants something
## new every time.
func _shop(data: Dictionary, full: bool) -> void:
	while ToyGifts.waiting(data, full) > 0:
		ToyGifts.take(data, ToyGifts.offer(data, full)[0], full)
	while true:
		var best: String = ""
		for id: String in NextStep.affordable(data, full):
			if best.is_empty() or MetaCatalog.cost(id) < MetaCatalog.cost(best):
				best = id
		if best.is_empty() or not MetaProgress.buy(data, best, full):
			return


func _report() -> void:
	var firsts: Array[int] = []
	var minutes: float = 0.0
	for index: int in _careers:
		minutes += _minutes[index]
		firsts.append(_waves[index].size() if _won[index] != 0 else 99)
		if _options.has("each"):
			print("  %s %s" % ["won " if _won[index] != 0 else "----", str(Array(_waves[index]))])
		if _options.has("why"):
			print("\n".join(_notes[index]))
	firsts.sort()
	print("%s, %d careers" % [RoomCatalog.IDS[_room], _careers])
	print("run  played  won   won so far  waves cleared: mean  low 10%  high 10%")
	for run: int in _max_runs:
		var waves: Array[int] = []
		var wins: int = 0
		for index: int in _careers:
			if _waves[index].size() > run:
				waves.append(_waves[index][run])
				if _won[index] != 0 and _waves[index].size() == run + 1:
					wins += 1
		if waves.is_empty():
			break
		waves.sort()
		var sum: int = 0
		for value: int in waves:
			sum += value
		var so_far: int = firsts.bsearch(run + 1, false)
		print(
			(
				"%3d  %6d  %3d%%  %9d%%  %20.1f  %7d  %8d"
				% [
					run + 1,
					waves.size(),
					roundi(100.0 * float(wins) / float(waves.size())),
					roundi(100.0 * float(so_far) / float(_careers)),
					float(sum) / float(waves.size()),
					waves[waves.size() / 10],
					waves[waves.size() - 1 - waves.size() / 10],
				]
			)
		)
	print(
		(
			"first win: median run %d, 80%% of the careers by run %d, %.0f minutes of waves"
			% [
				firsts[(_careers - 1) / 2],
				firsts[mini(_careers * 4 / 5, _careers - 1)],
				minutes / float(_careers),
			]
		)
	)
