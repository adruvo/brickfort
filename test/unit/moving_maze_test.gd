extends GdUnitTestSuite
## The maze that moves: lifted bricks, the woodworm, the ball, the plug and the trapdoor
## (TdRug, TdLift, LyingBrick, LooseBrick, TdUndo, TdWorm, TdMoves, MoveCatalog, TdBotMaze).

const SHAPE: int = BrickCatalog.Shape.L
const SOLDIER: int = ToyCatalog.Toy.SOLDIER


func test_a_lying_brick_is_read_back_with_its_stud() -> void:
	for shape: int in BrickCatalog.SHAPE_COUNT:
		for turn: int in 4:
			var grid: TdGrid = TdGrid.new()
			var piece: BrickPiece = BrickPiece.create(shape, 2, BrickCatalog.Stud.SLOW, 1)
			var cells: Array[Vector2i] = piece.cells_at(turn, Vector2i(4, 5))
			grid.place(cells, piece.color, piece.stud_cell, piece.stud)
			var brick: LyingBrick = LyingBrick.at(grid, cells[0])
			assert_bool(brick.covers(cells)).is_true()
			assert_int(brick.piece.color).is_equal(2)
			assert_int(brick.piece.stud).is_equal(BrickCatalog.Stud.SLOW)
			assert_that(brick.cells[brick.piece.stud_cell]).is_equal(cells[1])
			assert_that(brick.piece.cells_at(brick.rotation, brick.origin)).is_equal(brick.cells)


func test_a_lift_moves_the_brick_with_its_toys_and_is_free_once() -> void:
	var sim: TdSim = _late(4)
	var from: Array[Vector2i] = _lay(sim, SHAPE, 0, Vector2i(3, 5))
	_lay(sim, BrickCatalog.Shape.O, 0, Vector2i(7, 8))
	assert_bool(sim.buy_toy(SOLDIER, from[2])).is_true()
	var coins: int = sim.coins
	var brick: LyingBrick = sim.lift.brick_at(sim, from[0])
	assert_int(sim.lift.price(sim)).is_equal(0)
	assert_bool(sim.lift.move(sim, brick, 1, Vector2i(2, 9))).is_true()
	var to: Array[Vector2i] = brick.piece.cells_at(1, Vector2i(2, 9))
	assert_bool(sim.grid.is_brick(from[0])).is_false()
	assert_int(sim.combat.tower_at(to[2]).toy).is_equal(SOLDIER)
	assert_object(sim.combat.tower_at(from[2])).is_null()
	assert_int(sim.coins).is_equal(coins)
	assert_int(sim.lift.price(sim)).is_equal(MoveCatalog.LIFT_STEP)
	var next: LyingBrick = sim.lift.brick_at(sim, Vector2i(7, 8))
	assert_bool(sim.lift.move(sim, next, 0, Vector2i(8, 8))).is_true()
	assert_int(sim.coins).is_equal(coins - MoveCatalog.LIFT_STEP)
	assert_int(sim.lift.price(sim)).is_equal(MoveCatalog.LIFT_STEP * 2)


func test_undo_takes_a_lift_back_with_its_coins() -> void:
	var sim: TdSim = _late(4)
	var from: Array[Vector2i] = _lay(sim, BrickCatalog.Shape.I4, 0, Vector2i(3, 5))
	sim.buy_toy(SOLDIER, from[0])
	sim.lift.used = 2
	var coins: int = sim.coins
	var brick: LyingBrick = sim.lift.brick_at(sim, from[0])
	sim.lift.move(sim, brick, 2, Vector2i(3, 9))
	assert_int(sim.coins).is_equal(coins - 2 * MoveCatalog.LIFT_STEP)
	assert_bool(sim.undo_brick()).is_true()
	assert_int(sim.coins).is_equal(coins)
	assert_int(sim.lift.used).is_equal(2)
	assert_object(sim.combat.tower_at(from[0])).is_not_null()
	assert_bool(sim.grid.is_brick(Vector2i(3, 9))).is_false()
	assert_bool(sim.can_undo_brick()).is_false()


func test_a_brick_laid_back_where_it_was_costs_nothing() -> void:
	var sim: TdSim = _late(4)
	var from: Array[Vector2i] = _lay(sim, BrickCatalog.Shape.O, 0, Vector2i(3, 5))
	var brick: LyingBrick = sim.lift.brick_at(sim, from[0])
	assert_bool(sim.lift.move(sim, brick, 1, Vector2i(3, 5))).is_false()
	assert_int(sim.lift.used).is_equal(0)


func test_three_lifts_are_free_after_the_room_moved() -> void:
	var sim: TdSim = _late(7)
	assert_int(TdLift.gifts(sim)).is_equal(MoveCatalog.FREE_AFTER_MOVE)
	sim.lift.used = 2
	assert_int(sim.lift.price(sim)).is_equal(0)
	sim.lift.used = 3
	assert_int(sim.lift.price(sim)).is_equal(MoveCatalog.LIFT_STEP)
	assert_int(TdLift.gifts(_late(8))).is_equal(1)


func test_nothing_is_lifted_before_wave_4_in_a_wave_or_in_a_puzzle() -> void:
	var early: TdSim = _late(3)
	_lay(early, SHAPE, 0, Vector2i(3, 5))
	assert_object(early.lift.brick_at(early, Vector2i(3, 5))).is_null()
	var sim: TdSim = _late(4)
	_lay(sim, SHAPE, 0, Vector2i(3, 5))
	sim.start_wave()
	assert_object(sim.lift.brick_at(sim, Vector2i(3, 5))).is_null()
	var box: TdPuzzleSim = TdPuzzleSim.new(PuzzleCatalog.puzzle(0))
	assert_bool(box.lift.is_open(box)).is_false()


func test_a_lift_never_closes_the_way() -> void:
	var sim: TdSim = _late(5)
	for x: int in range(0, 11, 1):
		if x != 6:
			sim.grid.place([Vector2i(x, 7)], 0, -1, 0)
	_lay(sim, BrickCatalog.Shape.I3, 0, Vector2i(4, 10))
	var brick: LyingBrick = sim.lift.brick_at(sim, Vector2i(4, 10))
	assert_int(sim.lift.check(sim, brick, 1, Vector2i(6, 7))).is_equal(TdGrid.Check.BLOCKS_PATH)
	assert_bool(sim.lift.move(sim, brick, 1, Vector2i(6, 7))).is_false()


func test_the_worm_marks_the_brick_that_costs_it_the_most_steps() -> void:
	var sim: TdSim = _worm_run()
	var mark: Vector3i = TdWorm.marks_of(sim)[0]
	assert_int(mark.x).is_greater(0)
	var without: int = sim.grid.field_with([], mark.x)[TdGrid.index_of(sim.grid.entries[0])]
	assert_int(sim.grid.path_length(0) - without).is_equal(mark.z)
	for id: int in TdBotMaze._bricks(sim):
		var other: int = sim.grid.field_with([], id)[TdGrid.index_of(sim.grid.entries[0])]
		assert_int(sim.grid.path_length(0) - other).is_less_equal(mark.z)


func test_a_wall_two_bricks_thick_is_not_worth_its_while() -> void:
	var sim: TdSim = _worm_run()
	_lay_wall(sim, 0, 6)
	_lay_wall(sim, 1, 12)
	assert_that(TdWorm.marks_of(sim)[0]).is_equal(Vector3i.ZERO)


func test_the_worm_gnaws_the_brick_out_and_it_comes_back_with_its_toy() -> void:
	var sim: TdSim = _worm_run()
	var mark: Vector3i = TdWorm.marks_of(sim)[0]
	var cells: Array[Vector2i] = TdRug.cells_of(sim.grid, mark.x)
	var toy: TdTower = TdTower.new()
	toy.toy = ToyCatalog.Toy.DRUM
	toy.cell = cells[1]
	toy.spent = 90
	toy.level = 1
	sim.combat.add(toy)
	var picks: int = sim.brick_picks
	assert_int(picks).is_greater(0)
	var before: int = sim.grid.path_length(0)
	_send_only_a_worm(sim)
	for tick: int in 3000:
		sim.step()
		if not sim.loose.is_empty():
			break
	assert_int(sim.loose.size()).is_equal(1)
	assert_int(sim.grid.path_length(0)).is_equal(before - mark.z)
	assert_bool(sim.events.has_kind(TdEvents.Kind.BRICK_GONE)).is_true()
	assert_bool(sim.combat.towers.has(toy)).is_false()
	sim.enemies.damage(0, 99999.0, true)
	sim.step()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)
	var loaded: TdSim = TdSim.from_dict(sim.to_dict())
	for run: TdSim in [sim, loaded]:
		assert_int(run.brick_picks).is_equal(2)
		assert_int(run.brick_offer.size()).is_equal(1)
		assert_bool(run.place_brick(0, 0, Vector2i(1, 8))).is_true()
		assert_int(run.combat.towers.size()).is_equal(1)
		assert_int(run.combat.towers[0].level).is_equal(1)
		assert_int(run.brick_offer.size()).is_equal(3)
		assert_bool(run.undo_brick()).is_true()
		assert_int(run.combat.towers.size()).is_equal(0)
		assert_int(run.loose.size()).is_equal(1)
		var coins: int = run.coins
		assert_bool(run.skip_brick()).is_true()
		assert_int(run.coins).is_equal(coins + run.rules.skip_coins() + 90)
		assert_int(run.brick_offer.size()).is_equal(3)


func test_a_push_makes_the_worm_start_anew() -> void:
	var sim: TdSim = _worm_run()
	_send_only_a_worm(sim)
	var slot: int = 0
	for tick: int in 3000:
		sim.step()
		if sim.worms.progress(slot) > 0.5:
			break
	assert_float(sim.worms.progress(slot)).is_greater(0.5)
	assert_bool(sim.enemies.push_back(slot, 2.0)).is_true()
	sim.step()
	assert_float(sim.worms.progress(slot)).is_equal(-1.0)
	for tick: int in 300:
		sim.step()
		if sim.worms.progress(slot) >= 0.0:
			break
	assert_float(sim.worms.progress(slot)).is_between(0.0, 0.1)


func test_worms_come_on_their_waves() -> void:
	var plan: WavePlan = WavePlan.create(RoomCatalog.Room.BEDROOM, 0)
	var waves: Array[int] = []
	for wave: int in range(1, 21):
		if not TdMoves.worms(plan, wave).is_empty():
			waves.append(wave)
	assert_array(waves).is_equal([12, 15, 18])
	plan.moving = false
	assert_array(TdMoves.worms(plan, 12)).is_empty()


func test_a_room_that_was_never_won_moves_once_and_has_two_worms() -> void:
	var setup: RunSetup = RunSetup.everything()
	setup.cards = true
	for knows: bool in [false, true]:
		setup.knows_room = knows
		var plan: WavePlan = TdSim.new(5, setup, RoomCatalog.Room.BEDROOM).plan
		var worms: int = 0
		for wave: int in range(1, 21):
			worms += TdMoves.worms(plan, wave).size()
		assert_int(worms).is_equal(4 if knows else 2)
		assert_int(TdMoves.stage(plan, 20)).is_equal(3 if knows else 1)
		assert_int(TdMoves.stage(plan, 11)).is_equal(1 if knows else 0)
		assert_int(TdMoves.stage(plan, 12)).is_equal(2 if knows else 1)


func test_no_worm_and_no_move_beside_a_choice_of_cards() -> void:
	for room: int in RoomCatalog.COUNT:
		var plan: WavePlan = WavePlan.create(room, 0)
		for wave: int in Evening.CHOICES:
			assert_array(TdMoves.worms(plan, wave)).is_empty()
			assert_bool(TdMoves.soon(plan, wave - 1)).is_false()
		for wave: int in Evening.GUEST_WAVES:
			assert_array(TdMoves.worms(plan, wave)).is_empty()


## Many full rugs in the three rooms: whatever stands where the room moves, the way stays open and
## every brick is in the hand or on the rug.
func test_the_room_moves_and_the_way_never_closes() -> void:
	for room: int in [RoomCatalog.Room.BEDROOM, RoomCatalog.Room.BATHROOM, RoomCatalog.Room.ATTIC]:
		for run_seed: int in range(100, 109):
			var sim: TdSim = TdSim.new(run_seed, RunSetup.everything(), room)
			var bot: TdBot = TdBot.new(run_seed)
			for wave: int in 17:
				bot.play_build(sim)
				var ahead: TdMoves = TdMoves.ahead(sim)
				var bricks: int = sim.grid.brick_count()
				sim.wave += 1
				var moved: bool = TdMoves.move(sim)
				assert_bool(moved).is_equal(ahead != null)
				assert_bool(sim.grid.is_open()).is_true()
				if moved:
					assert_int(sim.loose.size()).is_equal(ahead.falls.size())
					assert_array(Array(sim.grid.dist)).is_equal(Array(ahead.grid.dist))
				for back: LooseBrick in sim.loose:
					bricks -= BrickCatalog.cell_count(back.piece.shape)
				assert_int(sim.grid.brick_count()).is_equal(bricks)
				sim._lay_floor()
				sim.brick_picks = 1 + sim.loose.size()
				sim._roll_bricks()
				sim.coins += 100


func test_the_ball_blocks_and_frees_its_cells() -> void:
	var sim: TdSim = TdSim.new(0, null, RoomCatalog.Room.BEDROOM)
	sim.wave = 7
	sim._lay_floor()
	assert_int(sim.grid.ball.size()).is_equal(4)
	assert_bool(sim.grid.is_floor(sim.grid.ball[0])).is_false()
	assert_int(sim.grid.dist[TdGrid.index_of(sim.grid.ball[0])]).is_equal(-1)
	assert_int(sim.grid.check([sim.grid.ball[3]])).is_equal(TdGrid.Check.OCCUPIED)
	var first: Vector2i = sim.grid.ball[0]
	sim.wave = 12
	sim._lay_floor()
	assert_bool(sim.grid.is_floor(first)).is_true()


func test_the_places_of_the_moves_are_free_of_each_other() -> void:
	for run_seed: int in 3:
		for at: int in range(0, 12):
			for room: int in RoomCatalog.COUNT:
				var used: Array[Vector2i] = [RoomCatalog.goal(room)]
				used.append_array(MoveCatalog.entries(room, run_seed, at))
				used.append_array(MoveCatalog.pipe(room, run_seed, at))
				used.append_array(MoveCatalog.ball(room, run_seed, at))
				for index: int in used.size():
					assert_bool(TdGrid.in_bounds(used[index])).is_true()
					assert_int(used.rfind(used[index])).is_equal(index)
		assert_that(MoveCatalog.pipe(2, run_seed, 0)).is_equal(RoomCatalog.pipe(2, run_seed))
		assert_that(MoveCatalog.entries(3, run_seed, 0)).is_equal(RoomCatalog.entries(3))


func test_an_old_run_stands_still_to_its_end() -> void:
	var sim: TdSim = _late(6)
	_lay(sim, SHAPE, 0, Vector2i(5, 5))
	var data: Dictionary = sim.to_dict()
	var plan: Dictionary = data["plan"]
	plan.erase("moving")
	var grid: Dictionary = data["grid"]
	grid.erase("piece")
	var old: TdSim = TdSim.from_dict(data)
	assert_bool(old.plan.moving).is_false()
	assert_object(TdMoves.ahead(old)).is_null()
	assert_object(old.lift.brick_at(old, Vector2i(5, 5))).is_null()


func test_the_pipe_drains_in_a_fourth_place_late_in_the_bathroom() -> void:
	var room: int = RoomCatalog.Room.BATHROOM
	var plan: WavePlan = WavePlan.create(room, 0)
	assert_int(TdMoves.stage(plan, 18)).is_equal(3)
	assert_int(TdMoves.stage(plan, 19)).is_equal(4)
	for run_seed: int in 6:
		var ends: Dictionary[Vector2i, bool] = {}
		for stage: int in MoveCatalog.DRAINS:
			ends[MoveCatalog.pipe(room, run_seed, stage)[1]] = true
		assert_int(ends.size()).is_equal(MoveCatalog.DRAINS)
	# A run saved before that keeps its three.
	var saved: Dictionary = plan.to_dict()
	saved.erase("drains")
	var old: WavePlan = WavePlan.create(room, 0)
	old.load_dict(saved)
	assert_int(old.drains).is_equal(MoveCatalog.DRAINS_BEFORE)
	assert_int(TdMoves.stage(old, 19)).is_equal(3)
	plan.load_dict(plan.to_dict())
	assert_int(plan.drains).is_equal(MoveCatalog.DRAINS)


func test_a_long_night_moves_once_in_a_room() -> void:
	var plan: NightPlan = NightPlan.of(7, 1, 0)
	plan.room = RoomCatalog.Room.BATHROOM
	var moves: int = 0
	for wave: int in range(1, NightCatalog.WAVES + 1):
		moves += int(TdMoves.soon(plan, wave))
	assert_int(moves).is_equal(1)
	assert_bool(TdMoves.lifts(plan, 1)).is_true()


func test_the_hands_of_the_bots() -> void:
	var lifted: Array[int] = []
	for hand: TdBotMaze.Hand in [TdBotMaze.Hand.NEVER, TdBotMaze.Hand.WELL, TdBotMaze.Hand.RANDOM]:
		var sim: TdSim = TdSim.new(5, RunSetup.everything())
		var bot: TdBot = TdBot.new(5)
		bot.maze.hand = hand
		while sim.wave < 9 and not sim.is_over():
			bot.play_build(sim)
			sim.start_wave()
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
				sim.events.clear()
		lifted.append(bot.maze.lifts)
	assert_int(lifted[0]).is_equal(0)
	assert_int(lifted[1]).is_greater(0)
	assert_int(lifted[2]).is_greater(0)


func test_toys_on_a_loose_brick_keep_their_place_on_a_full_rug() -> void:
	var sim: TdSim = _late(12)
	sim.plan.endless = true
	sim.coins = 9999
	for row: int in 4:
		var cells: Array[Vector2i] = []
		for x: int in 4:
			cells.append(Vector2i(2 + x, 3 + row * 2))
		sim.grid.place(cells, row, -1, 0)
		for cell: Vector2i in cells:
			if not TdJoin.is_full(sim):
				sim.buy_toy(SOLDIER, cell)
	assert_bool(TdJoin.is_full(sim)).is_true()
	LooseBrick.take(sim, sim.grid.piece[TdGrid.index_of(Vector2i(2, 3))], 0)
	assert_int(sim.combat.towers.size()).is_equal(EndlessTable.MOST_TOYS - 4)
	assert_bool(TdJoin.is_full(sim)).is_true()


## A run in the build phase before this wave, with a bare rug.
func _late(wave: int, room: int = RoomCatalog.Room.BEDROOM, run_seed: int = 1) -> TdSim:
	var sim: TdSim = TdSim.new(run_seed, RunSetup.everything(), room)
	sim.wave = wave
	sim.coins = 1000
	sim._lay_floor()
	return sim


func _lay(sim: TdSim, shape: int, turn: int, corner: Vector2i) -> Array[Vector2i]:
	var piece: BrickPiece = BrickPiece.create(shape, 1, BrickCatalog.Stud.NONE, 0)
	var cells: Array[Vector2i] = piece.cells_at(turn, corner)
	sim.grid.place(cells, piece.color, 0, BrickCatalog.Stud.NONE)
	return cells


## Bedroom before wave 15 with two thin walls across the rug: around the right end of the upper one,
## then around the left end of the lower one.
func _worm_run() -> TdSim:
	var sim: TdSim = _late(15, RoomCatalog.Room.BEDROOM, 3)
	sim.grid.set_room(sim.grid.entries, [])
	_lay_wall(sim, 0, 5)
	_lay_wall(sim, 1, 11)
	return sim


## Ten cells in a row.
func _lay_wall(sim: TdSim, x: int, y: int) -> void:
	_lay(sim, BrickCatalog.Shape.I3, 0, Vector2i(x, y))
	_lay(sim, BrickCatalog.Shape.I3, 0, Vector2i(x + 3, y))
	_lay(sim, BrickCatalog.Shape.I4, 0, Vector2i(x + 6, y))


func _send_only_a_worm(sim: TdSim) -> void:
	sim.brick_picks = 0
	sim.brick_offer.clear()
	sim.start_wave()
	sim.queue.fill([[EnemyCatalog.Kind.WOODWORM, 1, 1.0, 0.1, 0]], TdSim.TICKS_PER_SECOND)
	sim.enemies.hp_mult = 100.0
