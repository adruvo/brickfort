extends GdUnitTestSuite
## The kit of six: KitCatalog, TdKit and TdBotKit.


func _all() -> Array[int]:
	var toys: Array[int] = []
	toys.assign(range(ToyCatalog.COUNT))
	return toys


func _sim(all: bool = true) -> TdSim:
	var setup: RunSetup = RunSetup.everything() if all else RunSetup.new()
	setup.picks_kit = true
	return TdSim.new(5, setup)


func test_every_suggestion_is_whole_and_holds_a_pair() -> void:
	var seen: Dictionary[int, bool] = {}
	for build: int in KitCatalog.COUNT:
		var kit: Array[int] = KitCatalog.suggest(build, _all())
		assert_int(kit.size()).is_equal(KitCatalog.SIZE)
		assert_int(KitCatalog.flaw(kit, _all())).is_equal(KitCatalog.Flaw.NONE)
		assert_array(PairCatalog.within(kit)).is_not_empty()
		for toy: int in kit:
			seen[toy] = true
		assert_str(tr(KitCatalog.name_key(build))).is_not_equal(KitCatalog.name_key(build))
		assert_str(tr(KitCatalog.text_key(build))).is_not_equal(KitCatalog.text_key(build))
	assert_int(seen.size()).is_equal(ToyCatalog.COUNT)


func test_a_suggestion_out_of_few_toys_is_never_dead() -> void:
	# The four toys of a new profile and any three more.
	var free: Array[int] = TdKit.owned(TdSim.new(5, RunSetup.new()))
	var rng: SimRng = SimRng.new(3)
	for round_number: int in 200:
		var owned: Array[int] = free.duplicate()
		while owned.size() < 7:
			var toy: int = rng.range_int(0, ToyCatalog.COUNT - 1)
			if not owned.has(toy):
				owned.append(toy)
		for build: int in KitCatalog.COUNT:
			var kit: Array[int] = KitCatalog.suggest(build, owned)
			assert_int(KitCatalog.flaw(kit, owned)).is_equal(KitCatalog.Flaw.NONE)


func test_a_kit_with_a_hole_says_what_is_missing() -> void:
	var ground: Array[int] = [
		ToyCatalog.Toy.TOP,
		ToyCatalog.Toy.MARBLE,
		ToyCatalog.Toy.TRAIN,
		ToyCatalog.Toy.CLAY,
		ToyCatalog.Toy.FROG,
		ToyCatalog.Toy.WATER,
	]
	assert_int(KitCatalog.flaw(ground, _all())).is_equal(KitCatalog.Flaw.FLYERS)
	assert_int(KitCatalog.flaw(ground.slice(0, 5), _all())).is_equal(KitCatalog.Flaw.SIZE)
	var soft: Array[int] = [
		ToyCatalog.Toy.SOLDIER,
		ToyCatalog.Toy.PLANE,
		ToyCatalog.Toy.DRUM,
		ToyCatalog.Toy.PAINT,
		ToyCatalog.Toy.FROG,
		ToyCatalog.Toy.WATER,
	]
	assert_int(KitCatalog.flaw(soft, _all())).is_equal(KitCatalog.Flaw.HURT)
	for flaw: int in range(1, KitCatalog.Flaw.size()):
		var key: String = KitCatalog.flaw_key(flaw as KitCatalog.Flaw)
		assert_str(tr(key)).is_not_equal(key)


func test_the_last_kit_comes_first_while_its_toys_are_owned() -> void:
	var last: Array[int] = KitCatalog.suggest(KitCatalog.Build.WALL, _all())
	assert_array(KitCatalog.first(last, _all())).is_equal(last)
	var fewer: Array[int] = _all()
	fewer.erase(ToyCatalog.Toy.CLAY)
	var kit: Array[int] = KitCatalog.first(last, fewer)
	assert_bool(kit.has(ToyCatalog.Toy.CLAY)).is_false()
	assert_int(KitCatalog.flaw(kit, fewer)).is_equal(KitCatalog.Flaw.NONE)


func test_a_run_waits_for_the_kit_and_sells_only_what_is_in_it() -> void:
	var sim: TdSim = _sim()
	assert_bool(TdKit.is_open(sim)).is_true()
	assert_bool(sim.start_wave()).is_false()
	assert_bool(TdKit.choose(sim, [ToyCatalog.Toy.SOLDIER] as Array[int])).is_false()
	var kit: Array[int] = KitCatalog.suggest(KitCatalog.Build.CORNER, _all())
	assert_bool(TdKit.choose(sim, kit)).is_true()
	assert_bool(TdKit.is_open(sim)).is_false()
	assert_int(TdKit.owned(sim).size()).is_equal(KitCatalog.SIZE)
	assert_bool(sim.setup.allows_toy(ToyCatalog.Toy.ROBOT)).is_false()
	assert_bool(sim.start_wave()).is_true()


func test_few_toys_ask_for_nothing() -> void:
	var sim: TdSim = _sim(false)
	assert_bool(TdKit.is_open(sim)).is_false()
	assert_bool(sim.start_wave()).is_true()


func test_an_open_choice_is_kept_in_a_saved_run() -> void:
	var sim: TdSim = TdSim.from_dict(SimJson.dict_of(_sim().to_dict()))
	assert_bool(TdKit.is_open(sim)).is_true()
	TdKit.choose(sim, KitCatalog.suggest(KitCatalog.Build.HUNTERS, _all()))
	var again: TdSim = TdSim.from_dict(SimJson.dict_of(sim.to_dict()))
	assert_bool(TdKit.is_open(again)).is_false()
	assert_array(TdKit.owned(again)).is_equal(TdKit.owned(sim))


func test_a_bot_packs_its_build_with_its_favourite() -> void:
	var sim: TdSim = _sim()
	var bot: TdBot = TdBot.new(3, TdBot.Style.MAZER)
	bot.kit.build = KitCatalog.Build.WALL
	bot.favorite = ToyCatalog.Toy.FROG
	bot.play_build(sim)
	assert_bool(bot.kit.packed.has(ToyCatalog.Toy.FROG)).is_true()
	assert_int(bot.kit.packed.size()).is_equal(KitCatalog.SIZE)
	assert_int(sim.combat.towers.size()).is_greater(0)


func test_the_book_of_pairs_keeps_each_once_and_reads_damage() -> void:
	var data: Dictionary = {"pairs": ["spark", 7, "nonsense"], "kit": "broken"}
	assert_array(PairBook.found(data)).is_equal([PairCatalog.Pair.SPARK] as Array[int])
	assert_bool(PairBook.find(data, PairCatalog.Pair.SPARK)).is_false()
	assert_bool(PairBook.find(data, PairCatalog.Pair.POT)).is_true()
	assert_bool(PairBook.find(data, 99)).is_false()
	assert_array(PairBook.last_kit(data)).is_empty()
	PairBook.keep_kit(data, [ToyCatalog.Toy.FROG, ToyCatalog.Toy.TOP] as Array[int])
	assert_array(PairBook.last_kit(data)).is_equal(
		[ToyCatalog.Toy.FROG, ToyCatalog.Toy.TOP] as Array[int]
	)
