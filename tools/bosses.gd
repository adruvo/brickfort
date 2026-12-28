extends SceneTree
## How the fight with every boss goes (docs/bosses.md): how long it takes, and the longest stretch
## in which nobody falls and nothing can be decided. Once for a player who ignores the moments of
## the boss (TdMoments) and once for one who flicks in them. By the clock of the sim at 1x.
##   godot --headless --path . -s res://tools/bosses.gd -- [runs per boss]

const TICKS: float = 30.0
const LONG: float = 12.0
## More hearts than any run loses: every run has to get to its boss.
const HEARTS: int = 900

var _runs: int = 4


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
	print(
		"boss            hand  fights  seconds  longest  quiet  over 12 s  moments  used  through"
	)
	for room: int in RoomCatalog.COUNT:
		for second: bool in [false, true]:
			if second and room >= RoomCatalog.HOUSE:
				continue
			for answers: bool in [false, true]:
				_fights(room, second, answers)
	quit(0)


func _fights(room: int, second: bool, answers: bool) -> void:
	var kind: int = WaveTable.boss_of(room, second)
	var sum: PackedFloat32Array = [0.0, 0.0, 0.0]
	var over: int = 0
	var moments: int = 0
	var used: int = 0
	var through: int = 0
	for run: int in _runs:
		var setup: RunSetup = MetaCatalog.setup_for(Array(MetaCatalog.ids()), true)
		setup.picks_kit = true
		var plan: WavePlan = WavePlan.create(room, 0)
		plan.second = second
		var sim: TdSim = TdSim.new(5200 + room + run * 13, setup, 0, 0, plan)
		TdKit.choose(sim, KitCatalog.suggest(run % KitCatalog.COUNT, TdKit.owned(sim)))
		sim.lives = HEARTS
		var bot: TdBot = TdBot.new(77 + run * 7, TdBot.Style.MAZER)
		while sim.wave < WaveTable.COUNT and not sim.is_over():
			bot.play_build(sim)
			sim.start_wave()
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
				sim.events.clear()
		bot.play_build(sim)
		sim.start_wave()
		var seen: Vector2 = _last_wave(sim, bot if answers else null)
		sum[0] += seen.x
		sum[1] = maxf(sum[1], seen.x)
		sum[2] = maxf(sum[2], seen.y)
		over += int(seen.y > LONG)
		used += sim.enemies.moments.used[kind]
		moments += sim.enemies.moments.used[kind] + sim.enemies.moments.missed[kind]
		through += int(sim.enemies.leaked[kind] > 0)
	print(
		(
			"%-15s %-4s  %6d  %7.0f  %7.0f  %5.1f  %9d  %7.1f  %4.1f  %d"
			% [
				EnemyCatalog.IDS[kind],
				"yes" if answers else "no",
				_runs,
				sum[0] / _runs,
				sum[1],
				sum[2],
				over,
				float(moments) / _runs,
				float(used) / _runs,
				through,
			]
		)
	)


## x: seconds from the first step of the boss to its end, y: the longest quiet stretch in them.
func _last_wave(sim: TdSim, hand: TdBot) -> Vector2:
	var length: int = 0
	var quiet: int = 0
	var most: int = 0
	var kills: int = 0
	var bugs: TdEnemies = sim.enemies
	while sim.phase == TdSim.Phase.WAVE:
		if hand != null:
			hand.play_wave(sim)
		sim.step()
		sim.events.clear()
		if TdAreas.boss_of(bugs) < 0:
			continue
		length += 1
		quiet += 1
		var who: int = bugs.moments.who_asks(bugs)
		var asked: bool = who >= 0 and (sim.flicks.charges > 0 or sim.flicks.is_free(sim, who))
		if asked or bugs.kills != kills:
			quiet = 0
		kills = bugs.kills
		most = maxi(most, quiet)
	return Vector2(float(length), float(most)) / TICKS
