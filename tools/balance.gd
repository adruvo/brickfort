extends SceneTree
## Plays seeded runs with the bots on several threads and prints what happened: the tuning
## view of the balance test.
##   godot --headless --path . -s res://tools/balance.gd -- [runs] [options]
## Options: free | demo (toy set), a room or rooms (all), seed-N (first seed),
## step-N | ladder (every step),
## bot names (mazer, focus, novice, careless; default mazer and focus), threads-N, toys
## (damage by toy), each (one line per run), without-TOY (takes a toy out of the box),
## endless (with the spread of the cleared waves), twist-ID (a rule of the weekly run),
## twists (a line for every rule).

const THREADS: int = 12
const BOTS: Dictionary[String, int] = {
	"mazer": TdBot.Style.MAZER,
	"focus": TdBot.Style.FOCUS,
	"novice": TdBot.Style.NOVICE,
	"careless": TdBot.Style.CARELESS,
}

var _runs: int = 6
var _options: PackedStringArray = PackedStringArray()
var _room: int = 0
var _rung: int = 0
var _style: int = 0
var _twists: Array[int] = []
## One slot per run, filled by the worker threads.
var _results: Array[Dictionary] = []


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
		else:
			_options.append(argument)
	var rooms: Array[int] = [RoomCatalog.Room.BEDROOM]
	if _options.has("rooms"):
		rooms.assign(range(RoomCatalog.COUNT))
	else:
		for room: int in RoomCatalog.COUNT:
			if _options.has(RoomCatalog.IDS[room]):
				rooms = [room]
	var styles: Array[String] = []
	for bot: String in BOTS:
		if _options.has(bot):
			styles.append(bot)
	if styles.is_empty():
		styles = ["mazer", "focus"]
	var steps: Array[int] = [_number("step-", 0)]
	if _options.has("ladder"):
		steps.assign(range(LadderCatalog.MAX + 1))
	print("room      step  bot        won          waves  lives  minutes")
	for twist: int in TwistCatalog.COUNT:
		if _options.has("twist-%s" % TwistCatalog.IDS[twist]):
			_twists.append(twist)
	if _options.has("twists"):
		for twist: int in TwistCatalog.COUNT:
			_twists = [twist]
			print("-- %s" % TwistCatalog.IDS[twist])
			for bot: String in styles:
				_play(rooms[0], 0, bot)
		quit(0)
		return
	for room: int in rooms:
		for step: int in steps:
			for bot: String in styles:
				_play(room, step, bot)
	quit(0)


func _play(room: int, rung: int, bot: String) -> void:
	_room = room
	_rung = rung
	_style = BOTS[bot]
	_results.clear()
	for index: int in _runs:
		_results.append({})
	var group: int = WorkerThreadPool.add_group_task(_run, _runs, _number("threads-", THREADS))
	WorkerThreadPool.wait_for_group_task_completion(group)
	var wins: int = 0
	var waves: int = 0
	var lives: int = 0
	var minutes: float = 0.0
	var variants: Dictionary[String, Vector2] = {}
	for result: Dictionary in _results:
		var won: bool = result["won"]
		var cleared: int = result["waves"]
		var left: int = result["lives"]
		var took: float = result["minutes"]
		wins += 1 if won else 0
		waves += cleared
		lives += left
		minutes += took
		var dealt: Dictionary[String, Vector2] = result["variants"]
		for key: String in dealt:
			variants[key] = variants.get(key, Vector2.ZERO) + dealt[key]
		if _options.has("each"):
			print("  %s" % str(result["line"]))
	if _options.has("endless"):
		var cleared: Array[int] = []
		for result: Dictionary in _results:
			var waves_of: int = result["waves"]
			cleared.append(waves_of)
		cleared.sort()
		print("  cleared waves: %s" % str(cleared))
	var runs: float = float(_runs)
	print(
		(
			"%-8s  %4d  %-8s  %3d/%d %3d%%  %5.1f  %5.1f  %5.1f"
			% [
				RoomCatalog.IDS[room],
				rung,
				bot,
				wins,
				_runs,
				roundi(100.0 * float(wins) / runs),
				float(waves) / runs,
				float(lives) / runs,
				minutes / runs,
			]
		)
	)
	if _options.has("toys"):
		var keys: Array[String] = variants.keys()
		keys.sort()
		for key: String in keys:
			var sum: Vector2 = variants[key]
			print("    %-10s n=%3d  damage each=%7.0f" % [key, int(sum.x), sum.y / sum.x])


## One whole run, called on a worker thread. Writes only its own slot.
func _run(index: int) -> void:
	var plan: WavePlan = WavePlan.create(_room, _rung)
	plan.endless = _options.has("endless")
	plan.twists = _twists
	var sim: TdSim = TdSim.new(_number("seed-", 1000) + index, _setup(), _room, _rung, plan)
	var bot: TdBot = TdBot.new(77 + index, _style)
	bot.run(sim)
	var variants: Dictionary[String, Vector2] = {}
	for tower: TdTower in sim.combat.towers:
		var key: String = "%s %d" % [ToyCatalog.IDS[tower.toy], tower.variant()]
		var sum: Vector2 = variants.get(key, Vector2.ZERO)
		variants[key] = sum + Vector2(1.0, sim.combat.stats.damage[tower.row])
	_results[index] = {
		"won": sim.phase == TdSim.Phase.WON,
		"waves": sim.waves_cleared,
		"lives": sim.lives,
		"minutes": float(sim.ticks) / 1800.0,
		"variants": variants,
		"line":
		(
			"seed=%d waves=%d lives=%d earned=%d coins=%d toys=%d path=%d %s"
			% [
				sim.run_seed,
				sim.waves_cleared,
				sim.lives,
				sim.coins_earned,
				sim.coins,
				sim.combat.towers.size(),
				sim.path_now(),
				str(Array(bot.lives_after_wave)),
			]
		),
	}


func _number(prefix: String, fallback: int) -> int:
	for option: String in _options:
		if option.begins_with(prefix):
			return option.trim_prefix(prefix).to_int()
	return fallback


func _setup() -> RunSetup:
	var setup: RunSetup = RunSetup.everything()
	if _options.has("free"):
		setup = RunSetup.new()
	elif _options.has("demo"):
		setup = MetaCatalog.setup_for(Array(MetaCatalog.ids()), false)
	for toy: int in ToyCatalog.COUNT:
		if _options.has("without-%s" % ToyCatalog.IDS[toy]):
			setup.toys[toy] = false
	return setup
