extends SceneTree
## Measures the whims of the house (WhimCatalog, docs/late-game.md) in runs as they are after the
## ending: late bugs, cards, a kit of six. For every whim: the bot that builds for it, the same bot
## with the floor it always builds, and a novice; then the share every kit wins.
##   godot --headless --path . -s res://tools/whims.gd -- [runs for each room] [options]
## Options: pairs (two whims together), a whim (only this one), a room (only this one), flicks,
## plain (the same runs without a whim).

const THREADS: int = 4
const WAYS: PackedStringArray = ["knows", "usual", "novice"]

var _runs: int = 4
var _options: PackedStringArray = PackedStringArray()
## One run each: whims as a mask, room, way, number.
var _jobs: Array[Vector4i] = []
var _won: PackedInt32Array = PackedInt32Array()
var _waves: PackedInt32Array = PackedInt32Array()
var _builds: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
		else:
			_options.append(argument)
	var sets: Array[Array] = _sets()
	for whims: Array in sets:
		var some: Array[int] = []
		some.assign(whims)
		for room: int in RoomCatalog.COUNT:
			if not _is_asked(RoomCatalog.IDS, RoomCatalog.IDS[room]) or not _fit(some, room):
				continue
			for way: int in WAYS.size():
				for index: int in _runs:
					_jobs.append(Vector4i(WhimCatalog.mask(some), room, way, index))
	for list: PackedInt32Array in [_won, _waves, _builds]:
		list.resize(_jobs.size())
	var group: int = WorkerThreadPool.add_group_task(_play, _jobs.size(), THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	_report(sets)
	quit(0)


func _sets() -> Array[Array]:
	var sets: Array[Array] = []
	if _options.has("plain"):
		return [[]]
	if _options.has("pairs"):
		for pair: Vector2i in WhimCatalog.pairs():
			sets.append([pair.x, pair.y])
		return sets
	for whim: int in WhimCatalog.COUNT:
		if _is_asked(WhimCatalog.IDS, WhimCatalog.IDS[whim]):
			sets.append([whim])
	return sets


## Is it named among the options, or nothing of its list?
func _is_asked(ids: PackedStringArray, id: String) -> bool:
	for option: String in _options:
		if ids.has(option):
			return _options.has(id)
	return true


static func _fit(whims: Array[int], room: int) -> bool:
	return whims.all(func(whim: int) -> bool: return WhimCatalog.fits(room, whim))


func _play(index: int) -> void:
	var job: Vector4i = _jobs[index]
	var plan: WavePlan = WavePlan.create(job.y, 0)
	var whims: Array[int] = []
	for whim: int in WhimCatalog.COUNT:
		if job.x & (1 << whim) != 0:
			whims.append(whim)
	plan.whims = whims
	plan.late = LateCatalog.COUNT
	var setup: RunSetup = RunSetup.everything()
	setup.cards = true
	setup.picks_kit = true
	setup.knows_room = true
	var sim: TdSim = TdSim.new(3000 + job.w * 17 + job.y, setup, 0, 0, plan)
	var novice: bool = WAYS[job.z] == "novice"
	var usual: int = TdBot.Style.MAZER if job.w % 2 == 0 else TdBot.Style.FOCUS
	var bot: TdBot = TdBot.new(91 + job.w, TdBot.Style.NOVICE if novice else usual)
	bot.knows_whims = WAYS[job.z] != "usual"
	bot.flicks = _options.has("flicks")
	@warning_ignore("integer_division")
	bot.kit.build = (job.w / 2 + job.y) % KitCatalog.COUNT
	bot.run(sim)
	_won[index] = int(sim.phase == TdSim.Phase.WON)
	_waves[index] = sim.waves_cleared
	_builds[index] = bot.kit.build


func _report(sets: Array[Array]) -> void:
	print("whim                 way     won        waves  by room (won of %d)" % _runs)
	var kits: Array[Vector2i] = []
	kits.resize(KitCatalog.COUNT)
	for whims: Array in sets:
		var some: Array[int] = []
		some.assign(whims)
		for way: int in WAYS.size():
			var rooms: PackedInt32Array = PackedInt32Array()
			rooms.resize(RoomCatalog.COUNT)
			var played: int = 0
			var won: int = 0
			var waves: int = 0
			for index: int in _jobs.size():
				var job: Vector4i = _jobs[index]
				if job.x != WhimCatalog.mask(some) or job.z != way:
					continue
				played += 1
				won += _won[index]
				waves += _waves[index]
				rooms[job.y] += _won[index]
				if WAYS[way] == "knows":
					kits[_builds[index]] += Vector2i(1, _won[index])
			var names: PackedStringArray = PackedStringArray()
			for whim: int in some:
				names.append(WhimCatalog.IDS[whim])
			var share: float = 100.0 * float(won) / float(maxi(played, 1))
			var mean: float = float(waves) / float(maxi(played, 1))
			print(
				(
					"%-20s %-7s %3d/%3d %3.0f%%  %4.1f   %s"
					% ["+".join(names), WAYS[way], won, played, share, mean, str(Array(rooms))]
				)
			)
	for build: int in KitCatalog.COUNT:
		var share: float = 100.0 * float(kits[build].y) / float(maxi(kits[build].x, 1))
		print(
			"kit %-9s %d/%d %.0f%%" % [KitCatalog.IDS[build], kits[build].y, kits[build].x, share]
		)
