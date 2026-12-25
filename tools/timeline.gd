extends SceneTree
## What is new when: the first run through every room by the clock, at 1x. A new thing is a bug, a
## rule or an event the run has not shown yet, or a move of the room. Prints them with the minute
## they come in, and the longest stretch without one.
##   godot --headless --path . -s res://tools/timeline.gd -- [build seconds] [still]
## still: as it was before the maze moved (0.20.0).

const TICKS: float = 30.0
const LIMIT: float = 10.0
const RUN_SEED: int = 5101

var _build: float = 32.0
var _moving: bool = true
var _failed: bool = false


func _init() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.is_valid_float():
			_build = argument.to_float()
		elif argument == "still":
			_moving = false
	for room: int in RoomCatalog.COUNT:
		_room(room)
	quit(1 if _failed else 0)


func _room(room: int) -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var setup: RunSetup = MetaCatalog.setup_for(MetaProgress.unlocked(data), true)
	setup.cards = true
	var plan: WavePlan = WavePlan.create(room, 0)
	plan.moving = _moving
	var sim: TdSim = TdSim.new(RUN_SEED, setup, 0, 0, plan)
	sim.lives = 9999
	var bot: TdBot = TdBot.new(RUN_SEED, TdBot.Style.MAZER)
	var met: Dictionary[String, bool] = {}
	var minute: float = 0.0
	var last: float = 0.0
	var longest: float = 0.0
	var at: float = 0.0
	print("%s, %d s to build a wave" % [RoomCatalog.IDS[room], int(_build)])
	while not sim.is_over():
		var wave: int = sim.wave
		while sim.cards.is_open(sim):
			sim.cards.pick(sim, wave % 2)
		var fresh: PackedStringArray = _news(sim, met)
		if not fresh.is_empty():
			if minute - last > longest:
				longest = minute - last
				at = last
			last = minute
			print("  %5.1f min  wave %2d  %s" % [minute, wave, ", ".join(fresh)])
		bot.play_build(sim)
		sim.start_wave()
		var start: int = sim.ticks
		while sim.phase == TdSim.Phase.WAVE:
			sim.step()
			sim.events.clear()
		minute += (_build + float(sim.ticks - start) / TICKS) / 60.0
	if minute - last > longest:
		longest = minute - last
		at = last
	print("  %5.1f min  end" % minute)
	var words: String = (
		"  longest stretch without anything new: %.1f min from minute %.1f" % [longest, at]
	)
	print(words)
	_failed = _failed or longest > LIMIT


## Everything this build phase and its wave show for the first time.
func _news(sim: TdSim, met: Dictionary[String, bool]) -> PackedStringArray:
	var now: PackedStringArray = PackedStringArray()
	for kind: Vector2i in sim.plan.summary(sim.wave):
		now.append("bug " + EnemyCatalog.IDS[kind.x])
	for thing: Vector2i in LuggageCatalog.of_plan(sim.plan, sim.wave):
		now.append("load " + LuggageCatalog.IDS[thing.x])
	var played: WaveCard = sim.plan.evening.card(sim.wave)
	if played != null and played.card != CardCatalog.Card.CROWD:
		now.append("card " + CardCatalog.IDS[played.card])
	if sim.entry_active(1):
		now.append("rule second way in")
	if TdMoves.lifts(sim.plan, sim.wave):
		now.append("rule bricks can be lifted")
	if TdMoves.worms(sim.plan, sim.wave).size() == 2:
		now.append("rule two worms")
	if TdMoves.soon(sim.plan, sim.wave):
		now.append("announced move %d" % (TdMoves.stage(sim.plan, sim.wave) + 1))
	if TdMoves.stage(sim.plan, sim.wave) > 0:
		now.append("event move %d" % TdMoves.stage(sim.plan, sim.wave))
	if sim.belts_just_turned():
		now.append("event belts turned %d" % sim.wave)
	if TdMoves.wagon_rolled(sim.plan, sim.wave):
		now.append("event wagon %d" % sim.wave)
	var fresh: PackedStringArray = PackedStringArray()
	for thing: String in now:
		if not met.has(thing):
			met[thing] = true
			fresh.append(thing)
	return fresh
