extends GdUnitTestSuite
## The puzzle boxes: PuzzleCatalog, PuzzleDef and TdPuzzleSim. Every box must be solved by
## its stored solution, and lost by doing nothing and by its naive layout.

const NOTHING: Array[Vector4i] = []
const RANDOM_LAYOUTS: int = 40


func _outcome(def: PuzzleDef, bricks: Array[Vector4i], toys: Array[Vector4i]) -> TdSim.Phase:
	var sim: TdPuzzleSim = TdPuzzleSim.new(def)
	assert_bool(sim.apply_layout(bricks, toys)).is_true()
	return _fight(sim)


func _fight(sim: TdPuzzleSim) -> TdSim.Phase:
	sim.start_wave()
	while sim.phase == TdSim.Phase.WAVE and sim.ticks < 9000:
		sim.step()
		sim.events.clear()
	return sim.phase


func test_there_are_forty_boxes_with_texts() -> void:
	assert_int(PuzzleCatalog.count()).is_equal(40)
	for index: int in PuzzleCatalog.count():
		var def: PuzzleDef = PuzzleCatalog.puzzle(index)
		for key: String in [def.name_key(), def.text_key(), def.hint_key()]:
			assert_str(TranslationServer.translate(key)).is_not_equal(key)
		assert_int(def.pieces.size()).is_between(1, OfferRow.CARDS)
		assert_int(def.entries_used().size()).is_greater(0)
		# No brick of the box stands where the toy box stands or will stand.
		var sim: TdPuzzleSim = TdPuzzleSim.new(def)
		for cell: Vector2i in sim.grid.stops + [sim.grid.goal]:
			assert_bool(sim.grid.is_brick(cell)).is_false()
		assert_bool(def.solution_bricks.is_empty()).is_false()


func test_every_box_is_solved_by_its_solution_only() -> void:
	for index: int in PuzzleCatalog.count():
		var def: PuzzleDef = PuzzleCatalog.puzzle(index)
		var solved: TdSim.Phase = _outcome(def, def.solution_bricks, def.solution_toys)
		var nothing: TdSim.Phase = _outcome(def, NOTHING, NOTHING)
		var naive: TdSim.Phase = _outcome(def, def.naive_bricks, def.naive_toys)
		var what: String = (
			"%s: solution %d, nothing %d, naive %d" % [def.id, solved, nothing, naive]
		)
		var right: bool = solved == TdSim.Phase.WON
		right = right and nothing == TdSim.Phase.LOST and naive == TdSim.Phase.LOST
		assert_bool(right).override_failure_message(what).is_true()
		# The naive layout uses everything too: it is a real try, not a lazy one.
		assert_int(def.naive_bricks.size()).is_equal(def.pieces.size())
		assert_int(def.naive_toys.size()).is_equal(def.toys.size())


func test_a_solution_wins_every_time() -> void:
	var def: PuzzleDef = PuzzleCatalog.puzzle(8)
	var sim: TdPuzzleSim = TdPuzzleSim.new(def)
	sim.apply_layout(def.solution_bricks, def.solution_toys)
	assert_int(_fight(sim)).is_equal(TdSim.Phase.WON)
	var ticks: int = sim.ticks
	var other: TdPuzzleSim = TdPuzzleSim.new(def)
	other.apply_layout(def.solution_bricks, def.solution_toys)
	_fight(other)
	assert_int(other.ticks).is_equal(ticks)


func test_bricks_anywhere_do_not_solve_a_box() -> void:
	for index: int in [0, 4, 9, 14, 15, 19]:
		var def: PuzzleDef = PuzzleCatalog.puzzle(index)
		var rng: SimRng = SimRng.new(99 + index)
		var wins: int = 0
		for attempt: int in RANDOM_LAYOUTS:
			var sim: TdPuzzleSim = TdPuzzleSim.new(def)
			for guess: int in 60:
				var at: Vector2i = Vector2i(rng.range_int(0, 10), rng.range_int(0, 14))
				sim.place_brick(0, rng.range_int(0, 3), at)
				sim.buy_toy(def.toys[guess % def.toys.size()].x, at)
			wins += 1 if _fight(sim) == TdSim.Phase.WON else 0
		@warning_ignore("integer_division")
		assert_int(wins).is_less_equal(RANDOM_LAYOUTS / 8)


func test_a_failed_try_keeps_the_layout() -> void:
	var def: PuzzleDef = PuzzleCatalog.puzzle(0)
	var sim: TdPuzzleSim = TdPuzzleSim.new(def)
	assert_bool(sim.apply_layout(def.naive_bricks, def.naive_toys)).is_true()
	var bricks: int = sim.grid.brick_count()
	assert_int(_fight(sim)).is_equal(TdSim.Phase.LOST)
	sim.retry()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_int(sim.grid.brick_count()).is_equal(bricks)
	assert_int(sim.combat.towers.size()).is_equal(def.toys.size())
	assert_int(sim.lives).is_equal(def.lives)
	assert_int(sim.tries).is_equal(1)
	assert_int(sim.enemies.alive_count).is_equal(0)


func test_everything_can_be_taken_back() -> void:
	var def: PuzzleDef = PuzzleCatalog.puzzle(2)
	var sim: TdPuzzleSim = TdPuzzleSim.new(def)
	assert_bool(sim.can_undo_brick()).is_false()
	sim.apply_layout(def.solution_bricks, def.solution_toys)
	var toy: int = def.toys[0].x
	assert_int(sim.toys_left(toy)).is_equal(0)
	assert_bool(sim.can_afford(toy)).is_false()
	for piece: int in def.pieces.size():
		assert_bool(sim.undo_brick()).is_true()
	assert_int(sim.brick_offer.size()).is_equal(def.pieces.size())
	var fixed: int = TdPuzzleSim.new(def).grid.brick_count()
	assert_int(sim.grid.brick_count()).is_equal(fixed)
	sim.clear_all()
	assert_int(sim.toys_left(toy)).is_equal(def.toys.size())


func test_a_box_has_no_shop() -> void:
	var sim: TdPuzzleSim = TdPuzzleSim.new(PuzzleCatalog.puzzle(0))
	assert_bool(sim.plan.is_puzzle()).is_true()
	assert_bool(sim.skip_brick()).is_false()
	assert_int(sim.toy_price(ToyCatalog.Toy.SOLDIER)).is_equal(0)
	assert_bool(sim.can_buy_toy(ToyCatalog.Toy.ROBOT, Vector2i(0, 4))).is_false()
	assert_int(sim.plan.last_wave()).is_equal(1)
	assert_int(PuzzleDef.color_of("a")).is_equal(0)
	assert_int(PuzzleDef.color_of(".")).is_equal(-1)


func test_boxes_open_one_after_the_other() -> void:
	assert_bool(PuzzleCatalog.is_open(0, [], true)).is_true()
	assert_bool(PuzzleCatalog.is_open(1, [], true)).is_true()
	assert_bool(PuzzleCatalog.is_open(2, [], true)).is_false()
	# One hard box never blocks the way.
	assert_bool(PuzzleCatalog.is_open(2, ["long_way"], true)).is_true()
	assert_bool(PuzzleCatalog.is_open(3, ["three_doors", "hairpin"], false)).is_false()
	assert_int(PuzzleCatalog.next_open(["long_way"], true)).is_equal(1)
	assert_int(PuzzleCatalog.next_open(Array(PuzzleCatalog.ids()), true)).is_equal(-1)
	assert_bool(PuzzleCatalog.is_open(99, [], true)).is_false()
