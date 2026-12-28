extends SceneTree
## Plays seeded runs with the bots on several threads and prints what happened: the tuning
## view of the balance test.
##   godot --headless --path . -s res://tools/balance.gd -- [runs] [options]
## Options: free | demo (toy set), a room or rooms (all), seed-N (first seed),
## step-N | ladder (every step),
## bot names (mazer, focus, novice, careless; default mazer and focus), threads-N, toys
## (damage by toy), each (one line per run), without-TOY (takes a toy out of the box),
## flicks (the bot also flicks bugs back),
## table (no cards: the waves as they stand in the table), learning (the room was never won),
## judge | greedy | timid (how the bot picks a card, a coin by default),
## cards (what became of every card, over all cells of the call),
## guest-CARD (every run has this guest, all else the same: guest-weaver),
## with-KEEPSAKE, still (nothing in the maze moves, as before 0.21.0), never-lifts, random-lifts,
## ignores-worms, maze (how much of the way changed from wave 10 to 20, lifts and worms),
## night-N (the whole long night N, five rooms with a suitcase between them),
## endless (with the spread of the cleared waves), twist-ID (a rule of the weekly run),
## twists (a line for every rule), favor-TOY (the bot buys that toy every second time),
## kit (the bot chooses six toys), build-ID (always this build: build-wall), builds (a line for
## every build), alone (it never puts a pair together), pairs (how often each pair happened),
## leaks (who got in), kits-soldier.top...+soldier.clay... (these six toys, line by line),
## late (all bugs and guests from after the ending are here), second (the second boss of the room),
## favors (a line for every toy as the favourite), stickers (random sticker picks and the
## share of won runs for every sticker that was taken).

const THREADS: int = 4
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
var _favorite: int = -1
var _build: int = -1
var _wanted_kit: Array[int] = []
## Sticker id to (runs that took it, of them won).
var _sticker_wins: Dictionary[int, Vector2i] = {}
## Over every cell of the call: sticker id to (taken, won when taken, passed, won when passed)
## and to (waves when taken, waves when passed).
var _sticker_total: Dictionary[int, Vector4i] = {}
var _sticker_waves: Dictionary[int, Vector2i] = {}
var _cards: CardCount = CardCount.new()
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
	for toy: int in ToyCatalog.COUNT:
		if _options.has("favor-%s" % ToyCatalog.IDS[toy]):
			_favorite = toy
	if _number("night-", 0) > 0:
		for bot: String in styles:
			_play_nights(bot)
		quit(0)
		return
	for build: int in KitCatalog.COUNT:
		if _options.has("build-%s" % KitCatalog.IDS[build]):
			_build = build
	for option: String in _options:
		if option.begins_with("kits-"):
			_play_kits(option.trim_prefix("kits-"), rooms, steps[0], styles)
			quit(0)
			return
	if _options.has("builds"):
		for build: int in KitCatalog.COUNT:
			_build = build
			print("-- %s" % KitCatalog.IDS[build])
			for room: int in rooms:
				for bot: String in styles:
					_play(room, steps[0], bot)
		quit(0)
		return
	if _options.has("favors"):
		for toy: int in ToyCatalog.COUNT:
			_favorite = toy
			print("-- favourite %s" % ToyCatalog.IDS[toy])
			for room: int in rooms:
				for bot: String in styles:
					_play(room, steps[0], bot)
		quit(0)
		return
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
	if _options.has("stickers"):
		_print_sticker_total()
	if _options.has("cards"):
		_cards.print_all()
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
		var took_stickers: Array[int] = result["stickers"]
		var win: int = 1 if won else 0
		for sticker: int in took_stickers:
			var seen: Vector2i = _sticker_wins.get(sticker, Vector2i.ZERO)
			_sticker_wins[sticker] = seen + Vector2i(1, win)
			_sticker_total[sticker] = (
				_sticker_total.get(sticker, Vector4i.ZERO) + Vector4i(1, win, 0, 0)
			)
			_sticker_waves[sticker] = (
				_sticker_waves.get(sticker, Vector2i.ZERO) + Vector2i(cleared, 0)
			)
		var passed_stickers: Array[int] = result["passed"]
		for sticker: int in passed_stickers:
			_sticker_total[sticker] = (
				_sticker_total.get(sticker, Vector4i.ZERO) + Vector4i(0, 0, 1, win)
			)
			_sticker_waves[sticker] = (
				_sticker_waves.get(sticker, Vector2i.ZERO) + Vector2i(0, cleared)
			)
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
	if _options.has("pairs"):
		_print_pairs()
	if _options.has("leaks"):
		_print_leaks()
	if _options.has("cards"):
		_cards.count(_results)
	if _options.has("maze"):
		_print_maze()
	if _options.has("stickers"):
		_print_stickers(wins)
	if _options.has("toys"):
		var keys: Array[String] = variants.keys()
		keys.sort()
		for key: String in keys:
			var sum: Vector2 = variants[key]
			print("    %-10s n=%3d  damage each=%7.0f" % [key, int(sum.x), sum.y / sum.x])


## Kits written out: kits-soldier.plane.clay.lens.train.robot+soldier.top...
func _play_kits(list: String, rooms: Array[int], step: int, styles: Array[String]) -> void:
	_build = 0
	for words: String in list.split("+"):
		_wanted_kit.clear()
		for id: String in words.split("."):
			_wanted_kit.append(ToyCatalog.IDS.find(id))
		print("-- %s" % words)
		for room: int in rooms:
			for bot: String in styles:
				_play(room, step, bot)


## For every pair: in how many runs it happened and how often in one of those.
func _print_pairs() -> void:
	for pair: int in PairCatalog.COUNT:
		var runs: int = 0
		var times: int = 0
		for result: Dictionary in _results:
			var counts: PackedInt32Array = result["pairs"]
			runs += int(counts[pair] > 0)
			times += counts[pair]
		if runs > 0:
			print(
				(
					"    pair %-6s in %d of %d runs, %.0f times in each"
					% [PairCatalog.IDS[pair], runs, _runs, float(times) / float(runs)]
				)
			)


## The bugs that cost the most lives, as lives in a run.
func _print_leaks() -> void:
	var lost: Array[Vector2] = []
	for kind: int in EnemyCatalog.COUNT:
		var many: int = 0
		for result: Dictionary in _results:
			var leaked: PackedInt32Array = result["leaked"]
			many += leaked[kind] * EnemyCatalog.LIVES[kind]
		lost.append(Vector2(float(many) / float(_runs), kind))
	lost.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x > b.x)
	var words: PackedStringArray = PackedStringArray()
	for one: Vector2 in lost.slice(0, 6):
		words.append("%s %.1f" % [EnemyCatalog.IDS[int(one.y)], one.x])
	print("    leaks: %s" % ", ".join(words))


func _play_nights(bot: String) -> void:
	_style = BOTS[bot]
	_results.clear()
	for index: int in _runs:
		_results.append({})
	var group: int = WorkerThreadPool.add_group_task(
		_run_night, _runs, _number("threads-", THREADS)
	)
	WorkerThreadPool.wait_for_group_task_completion(group)
	var fell: PackedInt32Array = PackedInt32Array()
	fell.resize(NightCatalog.ROOMS + 1)
	var minutes: float = 0.0
	for result: Dictionary in _results:
		var held: int = result["rooms"]
		var took: float = result["minutes"]
		fell[held] += 1
		minutes += took
		if _options.has("each"):
			print("  %s" % str(result["line"]))
	print(
		(
			"night %d  %-8s  held %3d%%  nights by rooms held: %s  minutes %.1f"
			% [
				_number("night-", 1),
				bot,
				roundi(100.0 * float(fell[NightCatalog.ROOMS]) / float(_runs)),
				str(Array(fell)),
				minutes / float(_runs),
			]
		)
	)


func _run_night(index: int) -> void:
	var night: int = _number("night-", 1)
	var sim: TdSim = NightRun.start(_number("seed-", 1000) + index, night, _setup())
	var bot: TdBot = TdBot.new(77 + index, _style)
	bot.cards.taste = _taste()
	_teach(bot)
	var line: PackedStringArray = PackedStringArray()
	while true:
		bot.run(sim, sim.ticks + 200000)
		line.append("%s %d" % [RoomCatalog.IDS[sim.room], sim.lives])
		if not NightRun.goes_on(sim):
			break
		sim = NightRun.next(
			sim, NightRun.by_worth(sim), index % 2, NightRun.things(sim)[index / 2 % 2]
		)
	_results[index] = {
		"rooms": NightRun.rooms_held(sim),
		"minutes": float(sim.ticks) / 1800.0,
		"line": ", ".join(line),
	}


## One whole run, called on a worker thread. Writes only its own slot.
func _run(index: int) -> void:
	var plan: WavePlan = WavePlan.create(_room, _rung)
	plan.endless = _options.has("endless")
	plan.gifts = _number("gifts-", 0)
	plan.twists = _twists
	plan.moving = not _options.has("still")
	plan.late = LateCatalog.COUNT if _options.has("late") else 0
	plan.second = _options.has("second") and _room < RoomCatalog.HOUSE
	var sim: TdSim = TdSim.new(_number("seed-", 1000) + index, _setup(), _room, _rung, plan)
	var bot: TdBot = TdBot.new(77 + index, _style)
	bot.favorite = _favorite
	bot.random_stickers = _options.has("stickers")
	bot.flicks = _options.has("flicks")
	bot.cards.taste = _taste()
	bot.kit.build = _build
	bot.kit.wanted = _wanted_kit
	bot.kit.alone = _options.has("alone")
	_invite(sim)
	_teach(bot)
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
		"cards": bot.cards,
		"after": bot.lives_after_wave,
		"maze": _maze_of(bot, sim),
		"minutes": float(sim.ticks) / 1800.0,
		"variants": variants,
		"pairs": sim.combat.pairs.counts,
		"leaked": sim.enemies.leaked,
		"stickers": bot.taken,
		"passed": bot.passed,
		"line":
		(
			(
				"%4.1f min seed=%d waves=%d lives=%d earned=%d coins=%d toys=%d path=%d %s"
				% [
					float(sim.ticks) / 1800.0,
					sim.run_seed,
					sim.waves_cleared,
					sim.lives,
					sim.coins_earned,
					sim.coins,
					sim.combat.towers.size(),
					sim.path_now(),
					str(Array(bot.lives_after_wave)),
				]
			)
			+ CardCount.words(sim, bot.cards)
		),
	}


func _teach(bot: TdBot) -> void:
	if _options.has("never-lifts"):
		bot.maze.hand = TdBotMaze.Hand.NEVER
	elif _options.has("random-lifts"):
		bot.maze.hand = TdBotMaze.Hand.RANDOM
	if _options.has("ignores-worms"):
		bot.maze.answers = false


## Share of the way that changed from wave 10 to 20 (-1 when the run did not get there), lifts,
## coins paid for them, worms that came, bricks they got and the way at the end.
func _maze_of(bot: TdBot, sim: TdSim) -> PackedFloat32Array:
	var there: bool = bot.maze.ways.has(20)
	return PackedFloat32Array(
		[
			bot.maze.moved(10, 20) if there else -1.0,
			bot.maze.lifts,
			bot.maze.paid,
			sim.worms.came,
			sim.worms.eaten,
			sim.grid.shortest_path(),
		]
	)


func _print_maze() -> void:
	var sums: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	var there: int = 0
	var little: int = 0
	for result: Dictionary in _results:
		var maze: PackedFloat32Array = result["maze"]
		for index: int in range(1, sums.size()):
			sums[index] += maze[index] / float(_runs)
		if maze[0] >= 0.0:
			there += 1
			sums[0] += maze[0]
			little += int(maze[0] < 0.3)
	var changed: int = roundi(100.0 * sums[0] / maxf(there, 1.0))
	print("    maze: way changed 10 to 20 %d%% (little: %d of %d)" % [changed, little, there])
	print("    maze: lifts %.1f for %.0f coins, worms %.1f" % [sums[1], sums[2], sums[3]])
	print("    maze: bricks gnawed %.1f, way at the end %.0f" % [sums[4], sums[5]])


## Puts the guest that is measured in the place of the one that was dealt.
func _invite(sim: TdSim) -> void:
	var guest: Vector2i = sim.plan.evening.guest()
	for card: int in CardCatalog.GUESTS:
		if guest.x >= 0 and _options.has("guest-%s" % CardCatalog.IDS[card]):
			sim.plan.evening.card(guest.y).card = card


func _taste() -> TdBotCards.Taste:
	if _options.has("judge"):
		return TdBotCards.Taste.JUDGE
	if _options.has("greedy"):
		return TdBotCards.Taste.GREEDY
	return TdBotCards.Taste.TIMID if _options.has("timid") else TdBotCards.Taste.BLIND


## Won share of the runs that took a sticker against the share of all runs.
func _print_stickers(wins: int) -> void:
	var base: float = float(wins) / float(_runs)
	var ids: Array[int] = _sticker_wins.keys()
	ids.sort_custom(func(a: int, b: int) -> bool: return _share(a) > _share(b))
	for sticker: int in ids:
		var seen: Vector2i = _sticker_wins[sticker]
		print(
			(
				"    %-16s taken %3d  won %3d%%  (%+d)"
				% [
					StickerCatalog.IDS[sticker],
					seen.x,
					roundi(100.0 * _share(sticker)),
					roundi(100.0 * (_share(sticker) - base)),
				]
			)
		)
	_sticker_wins.clear()


## Every cell together: won share when taken against won share when offered and passed.
## The picks are random, so the difference is what the sticker itself did.
func _print_sticker_total() -> void:
	print("-- stickers over all cells: taken / passed, won %, waves, effect on won % (+- 2 se)")
	var ids: Array[int] = _sticker_total.keys()
	ids.sort_custom(func(a: int, b: int) -> bool: return _effect(a) > _effect(b))
	for sticker: int in ids:
		var seen: Vector4i = _sticker_total[sticker]
		var waves: Vector2i = _sticker_waves[sticker]
		var took: float = float(maxi(seen.x, 1))
		var left: float = float(maxi(seen.z, 1))
		var p_took: float = float(seen.y) / took
		var p_left: float = float(seen.w) / left
		var error: float = sqrt(p_took * (1.0 - p_took) / took + p_left * (1.0 - p_left) / left)
		print(
			(
				"    %-16s %5d / %5d  won %3d%% / %3d%%  waves %4.1f / %4.1f  effect %+5.1f +- %4.1f"
				% [
					StickerCatalog.IDS[sticker],
					seen.x,
					seen.z,
					roundi(100.0 * p_took),
					roundi(100.0 * p_left),
					float(waves.x) / took,
					float(waves.y) / left,
					100.0 * _effect(sticker),
					200.0 * error,
				]
			)
		)


func _effect(sticker: int) -> float:
	var seen: Vector4i = _sticker_total[sticker]
	return float(seen.y) / float(maxi(seen.x, 1)) - float(seen.w) / float(maxi(seen.z, 1))


func _share(sticker: int) -> float:
	var seen: Vector2i = _sticker_wins.get(sticker, Vector2i.ZERO)
	return float(seen.y) / float(maxi(seen.x, 1))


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
	setup.cards = not _options.has("table")
	setup.picks_kit = _options.has("kit") or _options.has("builds") or _build >= 0
	setup.knows_room = not _options.has("learning")
	for keepsake: int in KeepsakeCatalog.COUNT:
		if _options.has("with-%s" % KeepsakeCatalog.IDS[keepsake]):
			setup.keepsake = keepsake
	return setup
