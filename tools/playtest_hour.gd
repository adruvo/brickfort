class_name PlaytestHour
extends PlaytestSecond
## One hour of play in one sitting, room after room with the bot, every wave drawn: does the game
## keep more and more, and how long is the way to the menu? (tools\autoplay.cmd 1280x800 hour)
## The waves run eight times as fast, so the hour takes about seven minutes.

const HOUR_TICKS: int = 3600 * TdSim.TICKS_PER_SECOND
const HOUR_SEED: int = 1000
## Waves of one visit in a room.
const HOUR_WAVES: int = 11
## What may be left over after the hour, against the menu after the first five rooms.
const MOST_MORE_MB: float = 8.0
const MOST_MORE_NODES: int = 20


func _hour() -> void:
	print("hour: the menu stands after %.2f s" % (float(Time.get_ticks_msec()) / 1000.0))
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	var ticks: int = 0
	var visit: int = 0
	var first: Vector3 = Vector3.ZERO
	while ticks < HOUR_TICKS and not _failed:
		ticks += await _hour_room(visit)
		visit += 1
		if visit % RoomCatalog.COUNT > 0 and ticks < HOUR_TICKS:
			continue
		var now: Vector3 = _hour_left(ticks)
		if first == Vector3.ZERO:
			first = now
		_expect(now.x - first.x < MOST_MORE_MB, "an hour keeps no memory")
		_expect(roundi(now.y - first.y) < MOST_MORE_NODES, "an hour keeps no nodes")


## Plays one visit and goes back to the menu. Returns the ticks of play.
func _hour_room(visit: int) -> int:
	RunRequest.reset()
	RunRequest.room = visit % RoomCatalog.COUNT
	RunRequest.forced_seed = HOUR_SEED + visit
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return 0
	var bot: TdBot = TdBot.new(GREY_BOT + visit, TdBot.Style.MAZER)
	game.sim.lives = 999
	game.time_boost = 8
	while game.sim.wave < HOUR_WAVES:
		bot.play_build(game.sim)
		game.build.reset()
		game.build.changed.emit()
		game.start_wave()
		while game.sim.phase == TdSim.Phase.WAVE:
			await get_tree().process_frame
	var ticks: int = game.sim.ticks
	RunRequest.reset()
	SceneRouter.go_to_menu()
	await _wait(1.6)
	return ticks


## Megabytes of the scripts and the engine, nodes, megabytes of the pictures.
func _hour_left(ticks: int) -> Vector3:
	var mega: float = 1048576.0
	var left: Vector3 = Vector3(
		Performance.get_monitor(Performance.MEMORY_STATIC) / mega,
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / mega
	)
	@warning_ignore("integer_division")
	var minutes: int = ticks / TdSim.TICKS_PER_SECOND / 60
	var objects: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	print(
		(
			"hour: after %2d min %.1f MB, %d nodes, %d objects, %d orphans, %.1f MB of pictures"
			% [
				minutes,
				left.x,
				left.y,
				objects,
				Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
				left.z
			]
		)
	)
	return left
