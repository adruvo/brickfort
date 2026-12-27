extends SceneTree
## The quiet stretches of whole runs with a kit of six, by the clock of the sim at 1x: how long
## nothing falls in a wave, and when: before the first bug falls, while others still come in, or
## while the last ones walk. A player who calls the bugs as soon as they may (TdCall) is played too.
##   godot --headless --path . -s res://tools/quiet.gd -- [runs per room] [call]

const TICKS: float = 30.0
const LONG: float = 12.0
const PARTS: PackedStringArray = ["start", "middle", "end", "boss"]

var _runs: int = 4
var _calls: bool = false
var _offers: int = 0
var _asked: int = 0
## Who was on the rug at the end of the longest stretch of each part.
var _who: Array[String] = ["", "", "", ""]


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_int():
			_runs = argument.to_int()
		_calls = _calls or argument == "call"
	for room: int in RoomCatalog.COUNT:
		var waves: int = 0
		var long_ones: PackedInt32Array = [0, 0, 0, 0]
		var worst: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0]
		var won: int = 0
		for run: int in _runs:
			var sim: TdSim = _begin(room, run)
			var bot: TdBot = TdBot.new(77 + run * 7, TdBot.Style.MAZER)
			while not sim.is_over():
				bot.play_build(sim)
				if not sim.start_wave():
					break
				var gaps: PackedFloat32Array = _wave(sim)
				waves += 1
				for part: int in 4:
					if gaps[part] > LONG:
						print(
							(
								"      run %d wave %d %s %.1f: %s"
								% [run, sim.wave, PARTS[part], gaps[part], _who[part]]
							)
						)
					worst[part] = maxf(worst[part], gaps[part])
					long_ones[part] += int(gaps[part] > LONG)
			won += int(sim.phase == TdSim.Phase.WON)
		print("quiet %-8s %3d waves, won %d of %d" % [RoomCatalog.IDS[room], waves, won, _runs])
		for part: int in 4:
			print(
				(
					"   %-6s longer than 12 s: %2d, longest %.1f"
					% [PARTS[part], long_ones[part], worst[part]]
				)
			)
	print("quiet offers %d ticks" % _offers)
	quit(0)


func _begin(room: int, run: int) -> TdSim:
	var setup: RunSetup = MetaCatalog.setup_for(Array(MetaCatalog.ids()), true)
	setup.picks_kit = true
	var sim: TdSim = TdSim.new(4100 + room + run * 13, setup, 0, 0, WavePlan.create(room, 0))
	TdKit.choose(sim, KitCatalog.suggest(run % KitCatalog.COUNT, TdKit.owned(sim)))
	return sim


## The longest quiet stretch of each part of the wave, in seconds.
func _wave(sim: TdSim) -> PackedFloat32Array:
	var gaps: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0]
	var last: int = sim.ticks
	var kills: int = sim.enemies.kills
	var first: bool = true
	while sim.phase == TdSim.Phase.WAVE:
		sim.step()
		sim.events.clear()
		if sim.calls.offer(sim) != TdCall.Offer.NONE:
			_offers += 1
			_asked = sim.ticks
			if _calls and float(sim.ticks - last) / TICKS > 2.0:
				sim.call_now()
				last = sim.ticks
				continue
		var part: int = 0 if first else (1 if sim.enemies_waiting() > 0 else 2)
		if _has_boss(sim.enemies):
			part = 3
		# A stretch in which the player could decide something is not an idle one.
		if float(sim.ticks - maxi(last, _asked)) / TICKS > gaps[part]:
			gaps[part] = float(sim.ticks - maxi(last, _asked)) / TICKS
			_who[part] = _names(sim.enemies)
		if sim.enemies.kills != kills:
			kills = sim.enemies.kills
			first = false
			last = sim.ticks
	return gaps


func _has_boss(bugs: TdEnemies) -> bool:
	for slot: int in bugs.count:
		if bugs.alive[slot] != 0 and EnemyCatalog.is_boss(bugs.kind[slot]):
			return true
	return false


func _names(bugs: TdEnemies) -> String:
	var names: PackedStringArray = PackedStringArray()
	for slot: int in bugs.count:
		if bugs.alive[slot] != 0 and names.size() < 4:
			var kind: String = str(EnemyCatalog.Kind.keys()[bugs.kind[slot]])
			names.append(
				(
					"%s %.0f%% way %.0f"
					% [kind, 100.0 * bugs.hp[slot] / bugs.max_hp[slot], bugs.progress[slot]]
				)
			)
	return ", ".join(names)
