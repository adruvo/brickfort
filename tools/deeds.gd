extends SceneTree
## Does a deed force another maze? Every run is played three times with one seed: with the deed,
## as usual, and as usual by a bot with other luck. Prints how often the deed was kept and won, how
## often a usual run keeps it by chance, and how much of the way of the deed run lies on the usual
## way (waves 10, 14 and 18 together), beside what two usual runs share. The same for the toys that
## stand at the end, by kind and level: a promise about the toys changes those and not the way.
##   godot --headless --path . -s res://tools/deeds.gd -- [runs] [room or deed ids]
## Exit code 1 when a deed shares half of its way or more, or of its toys if it is about them.

const THREADS: int = 4
const WAVES: Array[int] = [10, 14, 18]
const MOST_SHARED: float = 0.5

var _runs: int = 16
var _deeds: Array[int] = []
## One line of numbers for every run, 1 for yes.
var _rows: Array[Dictionary] = []


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
		elif RoomCatalog.room_of(argument) >= 0:
			_deeds.append_array(DeedCatalog.of_room(RoomCatalog.room_of(argument)))
		elif DeedCatalog.deed_of(argument) >= 0:
			_deeds.append(DeedCatalog.deed_of(argument))
	if _deeds.is_empty():
		_deeds.assign(range(DeedCatalog.COUNT))
	_rows.resize(_deeds.size() * _runs)
	var group: int = WorkerThreadPool.add_group_task(_play, _rows.size(), THREADS)
	WorkerThreadPool.wait_for_group_task_completion(group)
	print("deed          kept  won   by chance  usual won  way  two usual  toys  two usual  waves")
	var bad: bool = false
	for index: int in _deeds.size():
		bad = _report(index) or bad
	quit(1 if bad else 0)


func _play(index: int) -> void:
	@warning_ignore("integer_division")
	var deed: int = _deeds[index / _runs]
	var run_seed: int = 7300 + index % _runs * 17
	var row: Dictionary[String, float] = {}
	var usual: TdBot = _run(deed, run_seed, run_seed, false, row, "usual")
	var other: TdBot = _run(deed, run_seed, run_seed + 5, false, row, "other")
	var bound: TdBot = _run(deed, run_seed, run_seed, true, row, "deed")
	row["shared"] = _shared(bound, usual)
	row["base"] = _shared(other, usual)
	row["toys"] = _alike(bound, usual)
	row["toys_base"] = _alike(other, usual)
	_rows[index] = row


func _run(
	deed: int,
	run_seed: int,
	bot_seed: int,
	bound: bool,
	row: Dictionary[String, float],
	label: String
) -> TdBot:
	var setup: RunSetup = RunSetup.everything()
	setup.cards = true
	setup.picks_kit = true
	setup.knows_room = true
	var plan: WavePlan = WavePlan.create(DeedCatalog.room_of(deed), 0)
	plan.deed = deed if bound else DeedCatalog.NONE
	var sim: TdSim = TdSim.new(run_seed, setup, 0, 0, plan)
	var bot: TdBot = TdBot.new(bot_seed, TdBot.Style.MAZER)
	var broken: int = 0
	while not sim.is_over():
		bot.play_build(sim)
		if not bound:
			# Would it have kept the deed without knowing?
			plan.deed = deed
			broken += int(TdDeed.would_break(sim))
			plan.deed = DeedCatalog.NONE
		sim.start_wave()
		while sim.phase == TdSim.Phase.WAVE:
			sim.step()
			sim.events.clear()
	var toys: Dictionary[int, int] = {}
	for tower: TdTower in sim.combat.towers:
		var key: int = tower.toy * 10 + tower.level
		toys[key] = toys.get(key, 0) + 1
	bot.set_meta("toys", toys)
	row[label + "_won"] = float(sim.phase == TdSim.Phase.WON)
	row[label + "_waves"] = float(sim.waves_cleared)
	row[label + "_kept"] = float(TdDeed.is_kept(sim) if bound else broken == 0)
	row[label + "_lost"] = float(plan.deed_lost)
	return bot


## The share of the cells of one way that the other one has too, -1 without a wave to compare.
func _shared(one: TdBot, other: TdBot) -> float:
	var cells: int = 0
	var same: int = 0
	for wave: int in WAVES:
		if not one.maze.ways.has(wave) or not other.maze.ways.has(wave):
			continue
		for cell: int in one.maze.ways[wave]:
			cells += 1
			same += int(other.maze.ways[wave].has(cell))
	return -1.0 if cells == 0 else float(same) / float(cells)


## The share of the toys at the end that both runs have, by kind and level.
func _alike(one: TdBot, other: TdBot) -> float:
	var some: Dictionary[int, int] = one.get_meta("toys")
	var others: Dictionary[int, int] = other.get_meta("toys")
	var both: int = 0
	var all: int = 0
	for key: int in 1000:
		var here: int = some.get(key, 0)
		var there: int = others.get(key, 0)
		both += mini(here, there)
		all += maxi(here, there)
	return float(both) / float(maxi(all, 1))


func _report(index: int) -> bool:
	var kept: float = 0.0
	var done: float = 0.0
	var chance: float = 0.0
	var won: float = 0.0
	var waves: float = 0.0
	var toys: float = 0.0
	var toys_base: float = 0.0
	var shared: Array[float] = []
	var base: Array[float] = []
	var broken: PackedStringArray = PackedStringArray()
	for run: int in _runs:
		var row: Dictionary[String, float] = {}
		row.assign(_rows[index * _runs + run])
		kept += row["deed_kept"]
		done += row["deed_kept"] * row["deed_won"]
		chance += row["usual_kept"]
		won += row["usual_won"]
		waves += row["deed_waves"]
		toys += row["toys"]
		toys_base += row["toys_base"]
		if row["deed_lost"] > 0.0:
			broken.append(str(int(row["deed_lost"])))
		if row["shared"] >= 0.0:
			shared.append(row["shared"])
		if row["base"] >= 0.0:
			base.append(row["base"])
	var share: float = _mean(shared)
	print(
		(
			"%-12s  %3d%%  %3d%%  %8d%%  %8d%%  %3d%%  %7d%%  %3d%%  %7d%%  %5.1f  %s"
			% [
				DeedCatalog.IDS[_deeds[index]],
				_percent(kept),
				_percent(done),
				_percent(chance),
				_percent(won),
				roundi(share * 100.0),
				roundi(_mean(base) * 100.0),
				_percent(toys),
				_percent(toys_base),
				waves / float(_runs),
				"" if broken.is_empty() else "broken in wave " + " ".join(broken),
			]
		)
	)
	if DeedCatalog.ABOUT_TOYS.has(_deeds[index]):
		return toys / float(_runs) >= MOST_SHARED
	return share >= MOST_SHARED


func _percent(count: float) -> int:
	return roundi(100.0 * count / float(_runs))


static func _mean(values: Array[float]) -> float:
	var sum: float = 0.0
	for value: float in values:
		sum += value
	return sum / float(maxi(values.size(), 1))
