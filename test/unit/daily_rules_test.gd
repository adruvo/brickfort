extends GdUnitTestSuite
## DailyRules: a toy box and a twist of the day, the same for everybody.


func _dates(count: int) -> PackedStringArray:
	var keys: PackedStringArray = PackedStringArray()
	for day: int in count:
		keys.append(RunStart.date_key(1_798_761_600 + day * 86400))
	return keys


func test_every_box_is_fair() -> void:
	for key: String in _dates(120):
		var rules: DailyRules = DailyRules.for_date(key, true)
		assert_int(rules.toys.size()).is_equal(DailyRules.BOX_SIZE)
		assert_bool(rules.toys.has(ToyCatalog.Toy.SOLDIER)).is_true()
		var support: int = 0
		var flyers: int = 0
		for toy: int in rules.toys:
			support += 1 if ToyCatalog.is_support(toy) else 0
			flyers += 1 if ToyCatalog.hits_flying(toy) else 0
		assert_int(support).is_less_equal(DailyRules.SUPPORT_LIMIT)
		assert_int(flyers).is_greater_equal(DailyRules.FLYER_TOYS)
		assert_bool(TwistCatalog.is_valid(rules.twist)).is_true()
		if rules.twist == TwistCatalog.Twist.DRY:
			assert_bool(rules.toys.has(ToyCatalog.Toy.WATER)).is_true()


func test_the_same_date_gives_the_same_rules_and_days_differ() -> void:
	var keys: PackedStringArray = _dates(30)
	var first: DailyRules = DailyRules.for_date(keys[0], true)
	var again: DailyRules = DailyRules.for_date(keys[0], true)
	assert_array(again.toys).is_equal(first.toys)
	assert_int(again.twist).is_equal(first.twist)
	var boxes: Dictionary[String, bool] = {}
	var twists: Dictionary[int, bool] = {}
	var toys: Dictionary[int, bool] = {}
	for key: String in keys:
		var rules: DailyRules = DailyRules.for_date(key, true)
		boxes[str(rules.toys)] = true
		twists[rules.twist] = true
		for toy: int in rules.toys:
			toys[toy] = true
	assert_int(boxes.size()).is_greater(25)
	assert_int(twists.size()).is_greater(8)
	assert_int(toys.size()).is_equal(ToyCatalog.COUNT)


func test_setup_cuts_the_edition_down_to_the_box() -> void:
	var rules: DailyRules = DailyRules.for_date("2027-01-05", true)
	var setup: RunSetup = rules.setup(true)
	for toy: int in ToyCatalog.COUNT:
		assert_bool(setup.allows_toy(toy)).is_equal(rules.toys.has(toy))
	var free: DailyRules = DailyRules.for_date("2027-01-05", false)
	assert_array(free.toys).is_empty()
	var free_setup: RunSetup = free.setup(false)
	assert_bool(free_setup.allows_toy(ToyCatalog.Toy.SOLDIER)).is_true()
	assert_bool(free_setup.allows_toy(ToyCatalog.Toy.PLANE)).is_false()
	assert_array(free.twists()).has_size(1)


func test_the_daily_run_plays_with_the_rules_of_the_day() -> void:
	var now: int = 1_798_761_600 + 5 * 86400
	RunRequest.mode = RunRequest.Mode.DAILY
	var start: RunStart = RunStart.create({}, true, now, 1)
	var rules: DailyRules = DailyRules.for_date(RunStart.date_key(now), true)
	assert_array(start.sim.plan.twists).is_equal(rules.twists())
	for toy: int in ToyCatalog.COUNT:
		var allowed: bool = rules.toys.has(toy)
		if toy == ToyCatalog.Toy.WATER and rules.twist == TwistCatalog.Twist.DRY:
			allowed = false
		assert_bool(start.sim.setup.allows_toy(toy)).is_equal(allowed)
	# The run is saved with its setup, so a continued daily keeps the box.
	var back: TdSim = TdSim.from_dict(start.sim.to_dict())
	for toy: int in ToyCatalog.COUNT:
		assert_bool(back.setup.allows_toy(toy)).is_equal(start.sim.setup.allows_toy(toy))
	assert_array(back.plan.twists).is_equal(rules.twists())
