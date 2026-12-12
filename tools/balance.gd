extends SceneTree
## Plays seeded runs with the bots and prints what happened: the tuning view of the
## balance test.   godot --headless --path . -s res://tools/balance.gd -- [runs]


func _init() -> void:
	var runs: int = 6
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if not arguments.is_empty() and arguments[0].is_valid_int():
		runs = arguments[0].to_int()
	for careful: bool in [true, false]:
		var wins: int = 0
		for index: int in runs:
			var started: int = Time.get_ticks_msec()
			var sim: TdSim = TdSim.new(1000 + index, _setup(arguments))
			var bot: TdBot = TdBot.new(77 + index, careful)
			bot.run(sim)
			if sim.phase == TdSim.Phase.WON:
				wins += 1
			print(
				(
					"%s seed=%d %s waves=%d lives=%d min=%.1f earned=%d coins=%d toys=%d path=%d ms=%d"
					% [
						"careful " if careful else "careless",
						sim.run_seed,
						"WON " if sim.phase == TdSim.Phase.WON else "lost",
						sim.waves_cleared,
						sim.lives,
						float(sim.ticks) / 1800.0,
						sim.coins_earned,
						sim.coins,
						sim.combat.towers.size(),
						sim.grid.shortest_path(),
						Time.get_ticks_msec() - started,
					]
				)
			)
			print("    lives per wave: %s" % str(Array(bot.lives_after_wave)))
		print("%s: %d/%d won" % ["careful" if careful else "careless", wins, runs])
	quit(0)


func _setup(arguments: PackedStringArray) -> RunSetup:
	if arguments.has("free"):
		return RunSetup.new()
	if arguments.has("demo"):
		return MetaCatalog.setup_for(Array(MetaCatalog.ids()), false)
	return RunSetup.everything()
