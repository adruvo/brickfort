extends GdUnitTestSuite
## The way through the house: Road, ToyGifts, RoadGoals and the short night (docs/road.md).

const BEDROOM: int = RoomCatalog.Room.BEDROOM
const KITCHEN: int = RoomCatalog.Room.KITCHEN
const BATHROOM: int = RoomCatalog.Room.BATHROOM
const GARDEN: int = RoomCatalog.Room.GARDEN


func after_test() -> void:
	RunRequest.reset()


func _win(data: Dictionary, room: int) -> void:
	MetaProgress.record_run(data, WaveTable.COUNT, true, 5, 10, room, 0)


func test_a_new_thing_gives_a_key_and_only_once() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(Road.keys(data)).is_equal(0)
	_win(data, BEDROOM)
	_win(data, BEDROOM)
	assert_int(Road.keys(data)).is_equal(1)
	assert_bool(MetaProgress.mark_deed(data, DeedCatalog.Deed.SHORT_WAY)).is_true()
	assert_bool(MetaProgress.mark_deed(data, DeedCatalog.Deed.SHORT_WAY)).is_false()
	assert_int(Road.keys(data)).is_equal(2)
	MetaProgress.record_night(data, NightCatalog.SHORT_NIGHT, 2, 0)
	assert_int(Road.keys(data)).is_equal(2)
	MetaProgress.record_night(data, NightCatalog.SHORT_NIGHT, NightCatalog.SHORT, 0)
	assert_int(Road.keys(data)).is_equal(3)
	# The short night is no long one.
	assert_int(MetaProgress.record(data, NightCatalog.RECORD)).is_equal(0)


func test_two_good_runs_without_a_key_open_a_door_too() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	Road.walk(data, "bedroom", Road.HALF_FROM - 1, 0)
	assert_int(Road.halves(data)).is_equal(0)
	Road.walk(data, "bedroom", Road.HALF_FROM, 0)
	assert_bool(Road.has_half(data)).is_true()
	assert_bool(MetaCatalog.room_open(data, KITCHEN, true)).is_false()
	Road.walk(data, "bedroom", 12, 0)
	assert_bool(Road.has_half(data)).is_false()
	assert_bool(MetaCatalog.room_open(data, KITCHEN, true)).is_true()
	assert_bool(MetaCatalog.room_open(data, KITCHEN, false)).is_false()
	assert_int(Road.next_door(data, true)).is_equal(BATHROOM)
	assert_int(Road.missing(data, BATHROOM)).is_equal(2)
	assert_int(Road.next_door(data, false)).is_equal(-1)
	assert_int(Road.in_a_row(data, "bedroom")).is_equal(3)
	assert_bool(Road.is_tired_of(data, BEDROOM)).is_true()
	Road.walk(data, Road.NIGHT_PLACE, 3, 1)
	assert_bool(Road.is_tired_of(data, BEDROOM)).is_false()
	for run: int in Road.TRAIL:
		Road.walk(data, Road.NIGHT_PLACE, 3, 1)
	assert_int(SimJson.array_of(data["trail"]).size()).is_equal(Road.TRAIL)


func test_every_win_is_a_key_whatever_it_was_about() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	_win(data, BEDROOM)
	Road.walk(data, "bedroom", WaveTable.COUNT, 0, true)
	assert_int(Road.keys(data)).is_equal(1)
	Road.walk(data, "bedroom", WaveTable.COUNT, 1, true)
	assert_int(Road.keys(data)).is_equal(2)


func test_the_first_wins_open_one_thing_after_the_other() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	_win(data, BEDROOM)
	assert_bool(Road.door_open(data, KITCHEN)).is_true()
	assert_bool(Road.has_keepsake(data, BEDROOM)).is_false()
	assert_int(MetaCatalog.open_rung(data, BEDROOM, true)).is_equal(0)
	_win(data, KITCHEN)
	assert_bool(Road.has_keepsake(data, BEDROOM)).is_true()
	assert_bool(MetaCatalog.endless_open(data, BEDROOM, true)).is_false()
	assert_int(MetaCatalog.open_rung(data, BEDROOM, true)).is_equal(1)
	_win(data, BEDROOM)
	assert_bool(MetaCatalog.endless_open(data, BEDROOM, true)).is_true()
	assert_int(MetaCatalog.open_rung(data, BEDROOM, true)).is_equal(1)


func test_the_boxes_of_the_road_open_with_their_door() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	var belts: int = PuzzleCatalog.index_of("treadmill")
	assert_bool(Road.box_open(data, belts, true)).is_false()
	assert_int(Road.box_ahead(data, true)).is_equal(-1)
	assert_int(Road.fitting_box(data, true)).is_equal(0)
	_win(data, BEDROOM)
	assert_bool(Road.box_open(data, belts, true)).is_true()
	assert_bool(Road.box_open(data, belts, false)).is_false()
	assert_int(Road.box_ahead(data, true)).is_equal(belts)
	assert_int(Road.fitting_box(data, true)).is_equal(belts)
	MetaProgress.record_puzzle(data, "treadmill", true)
	assert_int(Road.box_ahead(data, true)).is_equal(-1)
	assert_bool(Road.box_open(data, 99, true)).is_false()
	for room: int in Road.BOXES:
		assert_int(PuzzleCatalog.index_of(Road.BOXES[room])).is_greater(-1)
		assert_int(PuzzleCatalog.puzzle(PuzzleCatalog.index_of(Road.BOXES[room])).room).is_equal(
			room
		)


func test_a_refused_toy_comes_back_two_gifts_later() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_bool(ToyGifts.earn(data, ToyGifts.FROM_WAVES - 1, true)).is_false()
	assert_array(ToyGifts.offer(data, true)).is_empty()
	assert_bool(ToyGifts.earn(data, ToyGifts.FROM_WAVES, true)).is_true()
	var table: Array[int] = ToyGifts.offer(data, true)
	assert_int(table.size()).is_equal(2)
	assert_bool(ToyGifts.take(data, ToyCatalog.Toy.PAINT, true)).is_false()
	assert_bool(ToyGifts.take(data, table[0], true)).is_true()
	assert_int(ToyGifts.waiting(data, true)).is_equal(0)
	assert_bool(MetaProgress.is_unlocked(data, MetaCatalog.unlock_of_toy(table[0]))).is_true()
	assert_int(ToyGifts.line(data, true).find(table[1])).is_equal(ToyGifts.BACK)


func test_whatever_is_picked_two_toys_act_together_from_the_second_run_on() -> void:
	for full_game: bool in [true, false]:
		for pick: int in 2 if full_game else 1:
			var data: Dictionary = SaveMigrations.defaults()
			assert_bool(ToyGifts.earn(data, ToyGifts.FROM_WAVES, full_game)).is_true()
			(
				assert_bool(ToyGifts.take(data, ToyGifts.offer(data, full_game)[pick], full_game))
				. is_true()
			)
			var setup: RunSetup = MetaCatalog.setup_for(MetaProgress.unlocked(data), full_game)
			var owned: Array[int] = []
			for toy: int in ToyCatalog.COUNT:
				if setup.allows_toy(toy):
					owned.append(toy)
			assert_array(PairCatalog.within(owned)).is_not_empty()


func test_every_toy_comes_and_then_no_gift_is_left() -> void:
	for full_game: bool in [true, false]:
		var data: Dictionary = SaveMigrations.defaults()
		var gifts: int = 0
		while ToyGifts.earn(data, 9, full_game):
			gifts += 1
			var table: Array[int] = ToyGifts.offer(data, full_game)
			assert_bool(ToyGifts.take(data, table[-1], full_game)).is_true()
			if gifts > ToyCatalog.COUNT:
				break
		# The last two come together.
		assert_int(gifts).is_equal(ToyFacts.GIFT_ORDER.size() - 1 if full_game else 1)
		assert_array(ToyGifts.line(data, full_game)).is_empty()
		assert_int(ToyGifts.waiting(data, full_game)).is_equal(0)


func test_broken_gifts_in_a_save_do_no_harm() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	data["gifts"] = {"waiting": 99, "line": ["robot", 7, "robot", "marble"]}
	assert_int(ToyGifts.line(data, true)[0]).is_equal(ToyCatalog.Toy.ROBOT)
	assert_int(ToyGifts.line(data, true).size()).is_equal(ToyFacts.GIFT_ORDER.size())
	assert_int(ToyGifts.waiting(data, true)).is_equal(ToyFacts.GIFT_ORDER.size())
	data["gifts"] = "nope"
	assert_int(ToyGifts.waiting(data, true)).is_equal(0)
	data["trail"] = 5
	data["halves"] = -4
	assert_int(Road.in_a_row(data, "bedroom")).is_equal(0)
	assert_int(Road.keys(data)).is_equal(0)


func test_a_broken_deed_waits_until_the_others_had_their_turn() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	_win(data, BEDROOM)
	var first: int = Road.next_deed(data, true)
	var sim: TdSim = TdSim.new(5)
	sim.plan.deed = first
	Road.book(data, sim)
	assert_int(Road.next_deed(data, true)).is_not_equal(first)
	for deed: int in DeedCatalog.of_room(BEDROOM):
		if deed != first:
			MetaProgress.mark_deed(data, deed)
	assert_int(Road.next_deed(data, true)).is_equal(first)


func test_the_climb_goes_through_the_house_and_eases_after_a_loss() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	for room: int in RoomCatalog.COUNT:
		_win(data, room)
	MetaProgress.record_run(data, 20, true, 5, 10, BEDROOM, 3)
	assert_int(MetaCatalog.open_rung(data, KITCHEN, true)).is_equal(4)
	var step: NextStep = NextStep._climb(data, true)
	assert_int(step.room).is_equal(KITCHEN)
	assert_int(step.rung).is_equal(4)
	var sim: TdSim = TdSim.new(5, null, KITCHEN, 4)
	sim.phase = TdSim.Phase.LOST
	Road.book(data, sim)
	assert_int(NextStep._climb(data, true).rung).is_equal(3)
	for loss: int in 9:
		Road.book(data, sim)
	assert_int(NextStep._climb(data, true).rung).is_equal(1)
	# A win halves the losses: the way back up is no jump into the next wall.
	sim.phase = TdSim.Phase.WON
	for win: int in 4:
		Road.book(data, sim)
	assert_int(NextStep._climb(data, true).rung).is_equal(4)


func test_a_run_that_brought_nothing_is_followed_by_a_box() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	for room: int in RoomCatalog.COUNT:
		_win(data, room)
	MetaProgress.record_puzzle(data, "long_way", true)
	MetaProgress.record_night(data, 1, 1, 0)
	MetaProgress.add_record(data, "runs", 1)
	assert_int(NextStep.of(data, true).kind).is_not_equal(NextStep.Kind.PUZZLE)
	data["dry"] = 1
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.PUZZLE)
	Road.rest(data)
	assert_int(NextStep.of(data, true).kind).is_not_equal(NextStep.Kind.PUZZLE)
	# Steps are the way, every third time there is a promise beside it.
	MetaProgress.record_endless(data, BEDROOM, 11, 1200, "x")
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.CLIMB)
	data["dry"] = 0
	MetaProgress.add_record(data, "runs", 4)
	assert_int(NextStep.of(data, true).kind).is_equal(NextStep.Kind.DEED)


func test_a_box_is_a_rest_and_no_run() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	Road.walk(data, "bedroom", 3, 0)
	Road.rest(data)
	assert_bool(Road.is_rested(data)).is_true()
	Road.walk(data, "bedroom", 3, 0)
	assert_bool(Road.is_rested(data)).is_false()
	assert_int(Road.in_a_row(data, "bedroom")).is_equal(2)


func test_the_quiet_goals_of_the_menu() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_str(RoadGoals.evening(data, false, tr)).is_empty()
	assert_str(RoadGoals.month(data, false, tr)).is_empty()
	assert_str(RoadGoals.evening(data, true, tr)).contains(tr("ROOM_KITCHEN_NAME")).contains("1")
	assert_str(RoadGoals.month(data, true, tr)).contains("0").contains("5")
	data["halves"] = 2 * Road.DOORS[GARDEN]
	assert_str(RoadGoals.evening(data, true, tr)).is_equal(tr("GOAL_GARDEN"))
	_win(data, GARDEN)
	assert_str(RoadGoals.evening(data, true, tr)).contains("1")
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_run(data, 20, true, 5, 10, room, LadderCatalog.GOLD)
	assert_str(RoadGoals.month(data, true, tr)).contains("0")
	for room: int in RoomCatalog.COUNT:
		MetaProgress.record_run(data, 20, true, 5, 10, room, LadderCatalog.MAX)
	assert_str(RoadGoals.month(data, true, tr)).is_equal(tr("GOAL_ALL"))


func test_the_short_night_is_three_rooms_with_two_toys_along() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	data["halves"] = 2 * Road.NIGHT_KEYS
	assert_bool(Road.short_night_open(data, true)).is_false()
	MetaProgress.record_run(data, Road.HALF_FROM, false, 0, 10, BATHROOM, 0)
	assert_bool(Road.short_night_open(data, true)).is_true()
	assert_bool(Road.short_night_open(data, false)).is_false()
	RunRequest.mode = RunRequest.Mode.SHORT_NIGHT
	var start: RunStart = RunStart.create(data, true, 1000, 7)
	var plan: NightPlan = NightRun.plan_of(start.sim)
	assert_bool(plan.is_short()).is_true()
	assert_int(plan.rooms()).is_equal(NightCatalog.SHORT)
	assert_int(plan.pack()).is_equal(NightCatalog.SHORT_PACK)
	assert_array(plan.route).contains_same_exactly_in_any_order([BEDROOM, KITCHEN, BATHROOM])
	var sim: TdSim = start.sim
	for leg: int in NightCatalog.SHORT:
		assert_int(NightRun.plan_of(sim).leg).is_equal(leg)
		sim.phase = TdSim.Phase.WON
		sim.waves_cleared = NightCatalog.WAVES
		assert_bool(NightRun.goes_on(sim)).is_equal(leg < NightCatalog.SHORT - 1)
		if NightRun.goes_on(sim):
			sim = NightRun.next(sim, NightRun.by_worth(sim))
	start.sim = sim
	var book: RunBook = RunBook.finish(data, start, true, 1000)
	assert_int(book.night).is_equal(NightCatalog.SHORT_NIGHT)
	assert_int(book.rooms).is_equal(NightCatalog.SHORT)
	assert_int(MetaProgress.record(data, NightCatalog.SHORT_RECORD)).is_equal(NightCatalog.SHORT)
	assert_int(Road.in_a_row(data, Road.NIGHT_PLACE)).is_equal(1)


func test_a_short_night_survives_the_save_file() -> void:
	var sim: TdSim = NightRun.start(11, NightCatalog.SHORT_NIGHT, RunSetup.everything())
	var text: String = JSON.stringify(sim.to_dict())
	var parsed: Dictionary = JSON.parse_string(text)
	var back: NightPlan = NightRun.plan_of(TdSim.from_dict(parsed))
	assert_bool(back.is_short()).is_true()
	assert_array(back.route).is_equal(NightRun.plan_of(sim).route)


func test_after_a_run_that_brought_nothing_a_box_comes_before_the_next_one() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	MetaProgress.record_run(data, 20, true, 20, 100, RoomCatalog.Room.BEDROOM, 0)
	MetaProgress.record_run(data, 12, false, 0, 100, RoomCatalog.Room.KITCHEN, 0)
	while ToyGifts.waiting(data, true) > 0:
		ToyGifts.take(data, ToyGifts.offer(data, true)[0], true)
	assert_int(NextStep.of(data, true).puzzle).is_equal(-1)
	data["dry"] = 1
	assert_int(NextStep.of(data, true).puzzle).is_greater_equal(0)
	Road.rest(data)
	assert_int(NextStep.of(data, true).puzzle).is_equal(-1)
