class_name PlaytestMaze
extends PlaytestNight
## The maze that moves, as pictures and short films: a brick lifted with the mouse, a finger and a
## pad, the woodworm from its marks to the hole in the wall, and the move of every quiet room.
##
##   tools\autoplay.cmd 1920x1080 maze     or only a part of it: mazelift, mazeworm, mazerooms
##   tools\autoplay.cmd 1920x1080 mazeruns  a whole run in each of them, or mazeruns-attic
##
## Run it with --fixed-fps 30: every film picture is then a thirtieth of a second.

## A room and the wave after which it moves.
const MOVES: Array[Vector2i] = [
	Vector2i(RoomCatalog.Room.BEDROOM, 6),
	Vector2i(RoomCatalog.Room.BATHROOM, 5),
	Vector2i(RoomCatalog.Room.ATTIC, 9),
]
const LIFT_WAVE: int = 9
const WORM_WAVE: int = 12
const RUNS_FROM: int = 5
const MOVE_FRAMES: int = 66
const GNAW_FRAMES: int = 60
const LIFT_STEPS: int = 12


func _maze(part: String) -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	var hints: Array = Save.data["hints"]
	for id: String in ["lift", "worm", "loose", "move_0", "move_2", "move_3"]:
		hints.erase(id)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("%s/film" % OUT_DIR))
	if part in ["", "lift"]:
		await _maze_lift()
	if part in ["", "worm"]:
		await _maze_worm()
	if part in ["", "rooms"]:
		for move: Vector2i in MOVES:
			await _maze_move(move.x, move.y)


## A run up to the build phase before a wave, its new bricks laid and its toys bought.
func _maze_run(room: int, wave: int, with_new_bricks: bool) -> Game:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.0)
	var game: Game = _game()
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	bot.maze.hand = TdBotMaze.Hand.NEVER
	game.sim.lives = 999
	_quiet_waves(game, bot, wave)
	if with_new_bricks:
		bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(1.2)
	return game


func _maze_lift() -> void:
	var game: Game = await _maze_run(RoomCatalog.Room.BEDROOM, MoveCatalog.LIFT_FROM, true)
	await _shot("lift_tip")
	game = await _maze_run(RoomCatalog.Room.BEDROOM, LIFT_WAVE, true)
	var brick: LyingBrick = _best_brick(game.sim)
	var goal: Vector2i = _better_place(game.sim, brick)
	var from: Vector2 = _cell_point(game, brick.cells[0], true)
	var aim: Vector2 = _cell_point(game, goal + brick.cells[0] - brick.origin)
	var toys: int = game.sim.combat.towers.size()
	await _mouse_button(from, true)
	for step: int in LIFT_STEPS:
		await _mouse_move(from.lerp(aim, float(step + 1) / float(LIFT_STEPS)))
		await _shot("lift_drag")
	_expect(game.build.lifts.brick != null, "the brick hangs in the hand")
	await _mouse_button(aim, false)
	for frame: int in 8:
		await _shot("lift_laid")
	_expect(game.sim.lift.used == 1, "the brick was laid somewhere else")
	_expect(game.sim.combat.towers.size() == toys, "its toys came along")
	_expect(game.build.mode == BuildInput.Mode.IDLE, "the hand is empty again")
	await _wait(0.6)
	await _shot("lift_after")
	await _click(_center(game.hud.undo_button))
	_expect(game.sim.lift.used == 0, "undo took the lift back")
	# A click picks it up as well, the wheel of the pad is the rug cursor.
	await _click(_cell_point(game, _bare_cell(game.sim, brick), true))
	await _shot("lift_clicked")
	await _key(KEY_ESCAPE)
	_expect(game.build.lifts.brick == null, "Escape puts it back")
	await _maze_finger(game, brick, goal)
	await _maze_pad(game, brick)


## The same with a finger: the brick rises over it as it is dragged.
func _maze_finger(game: Game, brick: LyingBrick, goal: Vector2i) -> void:
	var from: Vector2 = _cell_point(game, brick.cells[0], true)
	await _touch(from, true)
	var target: Vector2 = _cell_point(game, goal)
	var at: Vector2 = from
	for step: int in 8:
		at = from.lerp(target, float(step + 1) / 8.0)
		await _touch_drag(at)
	for attempt: int in 14:
		if game.build.origin == goal:
			break
		at += (target - _cell_point(game, game.build.origin)).limit_length(40.0)
		await _touch_drag(at)
	_expect(game.build.origin == goal, "the finger brings it there (%s)" % game.build.origin)
	await _shot("lift_finger")
	await _touch(at, false)
	_expect(game.sim.lift.used == 1, "letting go lays it")
	await _wait(0.5)
	await _tap(_center(game.hud.undo_button))
	_expect(game.sim.lift.used == 0, "undo by touch")


## And with a pad: X brings the rug cursor, A lifts, A lays.
func _maze_pad(game: Game, brick: LyingBrick) -> void:
	await _pad(JOY_BUTTON_X)
	_expect(game.build.mode == BuildInput.Mode.CURSOR, "X brings the rug cursor")
	game.build.cursor = _bare_cell(game.sim, brick)
	await _pad(JOY_BUTTON_A)
	_expect(game.build.lifts.brick != null, "A lifts the brick")
	await _shot("lift_pad")
	await _pad(JOY_BUTTON_B)
	_expect(game.build.lifts.brick == null, "B puts it back")
	await _pad(JOY_BUTTON_B)
	await _wait(0.3)


func _maze_worm() -> void:
	var game: Game = await _maze_run(RoomCatalog.Room.BEDROOM, WORM_WAVE, true)
	await _shot("worm_marks")
	_expect(not game.room.moving.worms.cells.is_empty(), "the worm marked a brick")
	game.start_wave()
	# Nobody stops it here, the picture is about the worm.
	var worm: int = -1
	for tick: int in 2400:
		for slot: int in game.sim.enemies.count:
			if game.sim.enemies.kind[slot] == EnemyCatalog.Kind.WOODWORM:
				worm = slot
				game.sim.enemies.hp[slot] = game.sim.enemies.max_hp[slot]
		if worm >= 0 and game.sim.worms.progress(worm) >= 0.0:
			break
		game.fast_forward(1)
	_expect(worm >= 0 and game.sim.worms.progress(worm) >= 0.0, "the worm gnaws")
	await _wait(1.0)
	await _shot("worm_gnaws")
	while game.sim.loose.is_empty() and game.sim.phase == TdSim.Phase.WAVE:
		game.sim.enemies.hp[worm] = game.sim.enemies.max_hp[worm]
		if game.sim.worms.progress(worm) > 0.88:
			break
		game.fast_forward(1)
	await _reel("%s/film/worm" % OUT_DIR, GNAW_FRAMES, func() -> void: pass)
	await _shot("worm_hole")
	while game.sim.phase == TdSim.Phase.WAVE:
		for slot: int in game.sim.enemies.count:
			game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 1.0)
		game.fast_forward(1)
	await _wait(1.6)
	await _shot("worm_brick_back")


## The build phase that announces the move, the move, and the build phase after it.
func _maze_move(room: int, wave: int) -> void:
	var id: String = RoomCatalog.IDS[room]
	var game: Game = await _maze_run(room, wave, true)
	await _shot("%s_soon" % id)
	_expect(game.room.moving.ahead != null, "the %s says that it moves" % id)
	game.start_wave()
	while game.sim.enemies.alive_count + game.sim.enemies_waiting() > 1:
		for slot: int in game.sim.enemies.count:
			game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 1.0)
		game.sim.step()
		game.sim.events.clear()
	var finish: Callable = func() -> void:
		while game.sim.phase == TdSim.Phase.WAVE:
			for slot: int in game.sim.enemies.count:
				game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 1.0)
			game.fast_forward(1)
	await _reel("%s/film/%s" % [OUT_DIR, id], MOVE_FRAMES, finish)
	await _wait(1.5)
	await _shot("%s_moved" % id)
	_expect(TdMoves.stage(game.sim.plan, game.sim.wave) == 1, "the %s has moved" % id)


## A free place for a brick, turned as it is, that makes the way longer.
func _better_place(sim: TdSim, brick: LyingBrick) -> Vector2i:
	var best: Vector2i = brick.origin
	var longest: int = -1
	for index: int in TdGrid.SIZE:
		var corner: Vector2i = TdGrid.cell_of(index)
		var cells: Array[Vector2i] = brick.piece.cells_at(brick.rotation, corner)
		if brick.covers(cells) or sim.grid.check(cells, brick.id) != TdGrid.Check.OK:
			continue
		var walk: int = sim.grid.shortest_walk(sim.grid.field_with(cells, brick.id))
		if walk > longest:
			longest = walk
			best = corner
	return best


## The brick that gains the most by another place.
func _best_brick(sim: TdSim) -> LyingBrick:
	var best: LyingBrick = null
	var longest: int = -1
	for id: int in TdBotMaze._bricks(sim):
		var brick: LyingBrick = LyingBrick.of(sim.grid, id)
		var cells: Array[Vector2i] = brick.piece.cells_at(brick.rotation, _better_place(sim, brick))
		var walk: int = sim.grid.shortest_walk(sim.grid.field_with(cells, id))
		if walk > longest:
			longest = walk
			best = brick
	return best


## A cell of the brick without a toy, its first one when all are taken.
func _bare_cell(sim: TdSim, brick: LyingBrick) -> Vector2i:
	for cell: Vector2i in brick.cells:
		if sim.combat.tower_at(cell) == null:
			return cell
	return brick.cells[0]


## A whole run in every quiet room, played by the careful bot: the rug as the player gets it before
## every wave, and as they leave it. Is the second half another problem than the first one?
func _maze_runs(only: String) -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	for move: Vector2i in MOVES:
		if not only in ["", RoomCatalog.IDS[move.x]]:
			continue
		RunRequest.reset()
		RunRequest.room = move.x
		RunRequest.forced_seed = ROOM_SEED
		SceneRouter.go_to_game()
		await _wait(2.0)
		var game: Game = _game()
		game.sim.lives = 99
		var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
		_quiet_waves(game, bot, RUNS_FROM)
		while not game.sim.is_over():
			var wave: int = game.sim.wave
			await _wait(0.4)
			await _shot("%s_%02d_given" % [RoomCatalog.IDS[move.x], wave])
			bot.play_build(game.sim)
			game.sim.events.clear()
			game.room.refresh()
			game.build.reset()
			game.build.changed.emit()
			await _wait(0.9)
			await _shot("%s_%02d_left" % [RoomCatalog.IDS[move.x], wave])
			game.sim.start_wave()
			while game.sim.phase == TdSim.Phase.WAVE:
				game.sim.step()
				game.sim.events.clear()
			game.room.refresh()
			game.build.reset()
			game.build.changed.emit()
		print("%s: %d lifts" % [RoomCatalog.IDS[move.x], bot.maze.lifts])
