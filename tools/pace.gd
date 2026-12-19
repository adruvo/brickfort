extends SceneTree
## The pace of the first run of a new player, by the clock of the sim at 1x: how long each
## wave lasts, how long until the first pop and the longest stretch without one. Played by
## the novice bot on a fresh profile, so the waves are the ones a person meets first.
##   godot --headless --path . -s res://tools/pace.gd -- [runs] [room id]

const TICKS: float = 30.0

var _runs: int = 16
var _room: int = RoomCatalog.Room.BEDROOM


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
		elif RoomCatalog.room_of(argument) >= 0:
			_room = RoomCatalog.room_of(argument)
	# Per wave: summed seconds of the wave, to the first pop, longest gap without a pop.
	var length: PackedFloat32Array = PackedFloat32Array()
	var first: PackedFloat32Array = PackedFloat32Array()
	var gap: PackedFloat32Array = PackedFloat32Array()
	var played: PackedInt32Array = PackedInt32Array()
	length.resize(WaveTable.COUNT + 1)
	first.resize(WaveTable.COUNT + 1)
	gap.resize(WaveTable.COUNT + 1)
	played.resize(WaveTable.COUNT + 1)
	for run: int in _runs:
		var run_seed: int = 5000 + run * 101
		var data: Dictionary = SaveMigrations.defaults()
		var setup: RunSetup = MetaCatalog.setup_for(MetaProgress.unlocked(data), true)
		var sim: TdSim = TdSim.new(run_seed, setup, 0, 0, WavePlan.create(_room, 0))
		var bot: TdBot = TdBot.new(run_seed * 3 + 1, TdBot.Style.NOVICE)
		while not sim.is_over() and sim.wave <= 10:
			bot.play_build(sim)
			var wave: int = sim.wave
			sim.start_wave()
			var start: int = sim.ticks
			var last_pop: int = start
			var first_pop: int = -1
			var longest: int = 0
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
				for index: int in sim.events.count():
					if sim.events.kind_at(index) == TdEvents.Kind.DIED:
						if first_pop < 0:
							first_pop = sim.ticks
						longest = maxi(longest, sim.ticks - last_pop)
						last_pop = sim.ticks
				sim.events.clear()
			length[wave] += float(sim.ticks - start) / TICKS
			first[wave] += float(maxi(first_pop, start) - start) / TICKS
			gap[wave] += float(longest) / TICKS
			played[wave] += 1
	print("%s, %d novice runs, seconds at 1x" % [RoomCatalog.IDS[_room], _runs])
	print("wave  runs  length  first pop  longest gap without a pop")
	for wave: int in range(1, WaveTable.COUNT + 1):
		if played[wave] == 0:
			continue
		var count: float = float(played[wave])
		print(
			(
				"%4d  %4d  %6.1f  %9.1f  %6.1f"
				% [wave, played[wave], length[wave] / count, first[wave] / count, gap[wave] / count]
			)
		)
	quit(0)
