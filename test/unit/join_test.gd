extends GdUnitTestSuite
## Few strong toys in an endless run: the limit of the rug and TdJoin, and the bots that use it
## (TdBotLate).

const SOLDIER: int = ToyCatalog.Toy.SOLDIER
const TOP_LEVEL: int = ToyCatalog.MAX_LEVEL


func _endless(seed_value: int = 7) -> TdSim:
	var plan: WavePlan = WavePlan.create(RoomCatalog.Room.BEDROOM, 0)
	plan.endless = true
	var sim: TdSim = TdSim.new(seed_value, RunSetup.everything(), 0, 0, plan)
	sim.choose_sticker(0)
	return sim


func _put(sim: TdSim, toy: int, x: int, level: int = TOP_LEVEL) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = toy
	tower.level = level
	tower.branch = ToyCatalog.Branch.A if level > 0 else ToyCatalog.Branch.NONE
	tower.cell = Vector2i(x % TdGrid.WIDTH, 4 + x / TdGrid.WIDTH)
	tower.fresh = false
	tower.spent = 100
	var bricks: Array[Vector2i] = [tower.cell]
	sim.grid.place(bricks, 0, -1, BrickCatalog.Stud.NONE)
	sim.combat.add(tower)
	return tower


## A place for the nth toy that leaves lanes open: every second column, row under row.
func _spot(index: int) -> int:
	@warning_ignore("integer_division")
	return (index % 5) * 2 + 1 + (index / 5) * TdGrid.WIDTH


func test_two_finished_toys_of_a_kind_become_one() -> void:
	var sim: TdSim = _endless()
	var stays: TdTower = _put(sim, SOLDIER, 1)
	var goes: TdTower = _put(sim, SOLDIER, 5)
	goes.turns = 2
	goes.age = 4
	sim.combat.refresh()
	var damage: float = sim.combat.damage_of(stays)
	var reach: float = sim.combat.reach_of(stays)
	assert_object(TdJoin.partner(sim, stays)).is_same(goes)
	assert_bool(sim.upgrade_toy(stays.cell, TdJoin.WAY)).is_true()
	assert_object(sim.combat.tower_at(goes.cell)).is_null()
	assert_bool(sim.grid.is_brick(goes.cell)).is_true()
	assert_int(stays.joined).is_equal(1)
	assert_int(stays.turns).is_equal(2)
	assert_int(stays.age).is_equal(4)
	assert_int(stays.spent).is_equal(200)
	assert_float(sim.combat.damage_of(stays)).is_equal_approx(
		damage * EndlessTable.power(2, 1), 0.01
	)
	assert_float(sim.combat.reach_of(stays)).is_greater(reach)
	assert_bool(sim.upgrade_toy(stays.cell, TdJoin.WAY)).is_false()
	assert_int(TdTower.from_dict(stays.to_dict()).joined).is_equal(1)


func test_the_toy_that_popped_the_fewest_bugs_goes_in() -> void:
	var sim: TdSim = _endless()
	var towers: Array[TdTower] = [_put(sim, SOLDIER, 1), _put(sim, SOLDIER, 3)]
	towers.append(_put(sim, SOLDIER, 5))
	sim.combat.stats.pops[towers[1].row] = 9
	sim.combat.stats.pops[towers[2].row] = 3
	assert_object(TdJoin.partner(sim, towers[0])).is_same(towers[2])


func test_only_finished_toys_of_an_endless_run_join_and_only_so_many() -> void:
	var sim: TdSim = _endless()
	var first: TdTower = _put(sim, SOLDIER, 1)
	_put(sim, SOLDIER, 3, 1)
	_put(sim, ToyCatalog.Toy.ROBOT, 5)
	assert_bool(TdJoin.is_open(sim, first)).is_true()
	assert_object(TdJoin.partner(sim, first)).is_null()
	_put(sim, ToyCatalog.Toy.DRUM, 7)
	var drum: TdTower = _put(sim, ToyCatalog.Toy.DRUM, 9)
	assert_bool(TdJoin.is_open(sim, drum)).is_false()
	for more: int in EndlessTable.MAX_JOINED + 1:
		_put(sim, SOLDIER, 12 + more * 2)
	for more: int in EndlessTable.MAX_JOINED:
		assert_bool(sim.upgrade_toy(first.cell, TdJoin.WAY)).is_true()
	assert_bool(sim.upgrade_toy(first.cell, TdJoin.WAY)).is_false()
	sim.plan.endless = false
	assert_bool(TdJoin.is_open(sim, _put(sim, SOLDIER, 30))).is_false()


func test_the_rug_of_an_endless_run_holds_twelve_toys() -> void:
	var sim: TdSim = _endless()
	sim.coins = 10000
	for index: int in EndlessTable.MOST_TOYS - 1:
		_put(sim, SOLDIER, _spot(index), 0)
	assert_bool(TdJoin.is_full(sim)).is_false()
	assert_bool(sim.can_afford(SOLDIER)).is_true()
	_put(sim, SOLDIER, _spot(20), 0)
	assert_bool(TdJoin.is_full(sim)).is_true()
	assert_bool(sim.can_afford(SOLDIER)).is_false()
	assert_str(BuildTips.refusal(sim, SOLDIER)).is_equal("HUD_RUG_FULL")
	# The sentence says the number.
	assert_int(EndlessTable.MOST_TOYS).is_equal(12)
	sim.plan.endless = false
	assert_int(TdJoin.most(sim)).is_equal(0)
	assert_bool(sim.can_afford(SOLDIER)).is_true()


## A run saved before the limit keeps all of its toys, it only gets no more.
func test_an_old_run_with_a_full_rug_goes_on() -> void:
	var sim: TdSim = _endless()
	sim.plan.moving = false
	for index: int in EndlessTable.MOST_TOYS + 6:
		_put(sim, SOLDIER, _spot(index), 0)
	sim.wave = 14
	var data: Dictionary = sim.to_dict()
	for tower: Dictionary in data["towers"]:
		tower.erase("joined")
	var loaded: TdSim = TdSim.from_dict(data)
	assert_object(loaded).is_not_null()
	assert_int(loaded.combat.towers.size()).is_equal(EndlessTable.MOST_TOYS + 6)
	assert_int(loaded.combat.towers[0].joined).is_equal(0)


func test_a_careful_bot_joins_its_toys_late() -> void:
	var joined: int = 0
	for seed_value: int in [1002, 1003]:
		var sim: TdSim = _endless(seed_value)
		var bot: TdBot = TdBot.new(78, TdBot.Style.MAZER)
		sim.lives = 9999
		var most: int = 0
		while sim.wave < 16 and not sim.is_over():
			bot.play_build(sim)
			most = maxi(most, sim.combat.towers.size())
			sim.start_wave()
			while sim.phase == TdSim.Phase.WAVE:
				sim.step()
				sim.events.clear()
		assert_int(most).is_less_equal(EndlessTable.MOST_TOYS)
		for tower: TdTower in sim.combat.towers:
			joined += tower.joined
	# More than one in a run, on average.
	assert_int(joined).is_greater(2)
	assert_int(TdBotLate.SAVE_FOR_TWIN).is_greater(0)
