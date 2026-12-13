extends SceneTree
## Plays seeded runs with the bots and prints what happened: the tuning view of the
## balance test.
##   godot --headless --path . -s res://tools/balance.gd -- [runs] [options]
## Options: free | demo (toy set), kitchen (room), step-N (ladder), ladder (a table of every
## step), careless (the second bot too), quiet (only the sums), toys (damage by toy).

const LADDER_HEAD: String = "room      step  won  waves  lives"

var _runs: int = 6
var _options: PackedStringArray = PackedStringArray()


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
		else:
			_options.append(argument)
	var room: int = RoomCatalog.Room.BEDROOM
	if _options.has("kitchen"):
		room = RoomCatalog.Room.KITCHEN
	var rung: int = 0
	for option: String in _options:
		if option.begins_with("step-"):
			rung = option.trim_prefix("step-").to_int()
	if _options.has("ladder"):
		print(LADDER_HEAD)
		for step: int in LadderCatalog.MAX + 1:
			_play(room, step, true, true)
	else:
		_play(room, rung, true, _options.has("quiet"))
		if _options.has("careless"):
			_play(room, rung, false, _options.has("quiet"))
	quit(0)


func _play(room: int, rung: int, careful: bool, quiet: bool) -> void:
	var wins: int = 0
	var waves: int = 0
	var lives: int = 0
	var variants: Dictionary[String, Vector2] = {}
	for index: int in _runs:
		var started: int = Time.get_ticks_msec()
		var sim: TdSim = TdSim.new(1000 + index, _setup(), room, rung)
		var bot: TdBot = TdBot.new(77 + index, careful)
		bot.run(sim)
		var won: bool = sim.phase == TdSim.Phase.WON
		wins += 1 if won else 0
		waves += sim.waves_cleared
		lives += sim.lives
		for tower: TdTower in sim.combat.towers:
			var key: String = "%s %d" % [ToyCatalog.IDS[tower.toy], tower.variant()]
			var sum: Vector2 = variants.get(key, Vector2.ZERO)
			variants[key] = sum + Vector2(1.0, sim.combat.stats.damage[tower.row])
		if quiet:
			continue
		print(
			(
				"%s seed=%d %s waves=%d lives=%d min=%.1f earned=%d coins=%d toys=%d path=%d ms=%d"
				% [
					"careful " if careful else "careless",
					sim.run_seed,
					"WON " if won else "lost",
					sim.waves_cleared,
					sim.lives,
					float(sim.ticks) / 1800.0,
					sim.coins_earned,
					sim.coins,
					sim.combat.towers.size(),
					sim.path_now(),
					Time.get_ticks_msec() - started,
				]
			)
		)
		print("    lives per wave: %s" % str(Array(bot.lives_after_wave)))
	print(
		(
			"%-8s  %4d  %2d/%d  %5.1f  %5.1f%s"
			% [
				RoomCatalog.IDS[room],
				rung,
				wins,
				_runs,
				float(waves) / float(_runs),
				float(lives) / float(_runs),
				"" if careful else "  careless",
			]
		)
	)
	if _options.has("toys"):
		var keys: Array[String] = variants.keys()
		keys.sort()
		for key: String in keys:
			var sum: Vector2 = variants[key]
			print("    %-10s n=%3d  damage each=%7.0f" % [key, int(sum.x), sum.y / sum.x])


func _setup() -> RunSetup:
	if _options.has("free"):
		return RunSetup.new()
	if _options.has("demo"):
		return MetaCatalog.setup_for(Array(MetaCatalog.ids()), false)
	return RunSetup.everything()
