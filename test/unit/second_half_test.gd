extends GdUnitTestSuite
## What comes only after the ending: the late bugs and guests (LateCatalog, TdLate, SextonAct), the
## second bosses, the water of the cellar (TideCatalog, TdBotTide) and who has arrived (LateBook).

const KIND = EnemyCatalog.Kind
const CELLAR: int = RoomCatalog.Room.CELLAR

var _events: TdEvents
var _grid: TdGrid
var _enemies: TdEnemies


func before_test() -> void:
	_events = TdEvents.new()
	_grid = TdGrid.new(RoomCatalog.Room.BEDROOM)
	_enemies = TdEnemies.new(_grid, _events)


func test_every_late_bug_has_a_name_an_answer_and_a_look() -> void:
	for kind: int in range(KIND.SLUG, EnemyCatalog.COUNT):
		assert_int(EnemyModels.mesh(kind).get_surface_count()).is_greater(0)
		assert_int(ToyFacts.ANSWERS[kind].size()).is_equal(4)
		assert_float(EnemyModels.BAR_HEIGHT[kind]).is_greater(0.0)
	assert_int(LateModels.grave().get_surface_count()).is_greater(0)
	assert_int(SecondBossModels.rolled_isopod().get_surface_count()).is_greater(0)


func test_they_arrive_one_after_the_other_after_the_ending() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	assert_int(LateBook.arrived(data)).is_equal(0)
	_win_room(data, RoomCatalog.Room.GARDEN)
	assert_bool(LateBook.is_home(data)).is_true()
	assert_int(LateBook.arrived(data)).is_equal(1)
	for turn: int in LateCatalog.EVERY:
		var sim: TdSim = _run(data, RoomCatalog.Room.KITCHEN)
		assert_bool(sim.plan.second).is_equal(turn % 2 == 0)
		var came: int = LateBook.book(data, sim, true)
		assert_int(came).is_equal(-1 if turn == 0 else LateCatalog.ORDER[1])
	assert_bool(LateBook.has_second_boss(data, CELLAR)).is_false()
	assert_int(LateCatalog.newest(0)).is_equal(-1)
	assert_bool(LateCatalog.has_come(KIND.SLUG, 1)).is_true()
	assert_bool(LateCatalog.has_come(KIND.MANTIS, 1)).is_false()


func test_a_run_after_the_ending_has_the_newest_bug_and_the_second_boss() -> void:
	var data: Dictionary = SaveMigrations.defaults()
	_win_room(data, RoomCatalog.Room.GARDEN)
	var sim: TdSim = _run(data, RoomCatalog.Room.BEDROOM)
	var seen: Dictionary[int, bool] = {}
	for wave: int in range(1, 21):
		for bugs: Vector2i in sim.plan.summary(wave):
			seen[bugs.x] = true
	assert_bool(seen.has(KIND.SLUG)).is_true()
	assert_bool(seen.has(KIND.BEDBUG)).is_true()
	assert_bool(seen.has(WaveTable.boss_of(0))).is_false()
	MetaProgress.add_record(data, LateBook.RUNS, LateCatalog.EVERY)
	sim = _run(data, RoomCatalog.Room.ATTIC)
	var guests: Array[int] = []
	for wave: int in range(1, 21):
		var card: WaveCard = sim.plan.evening.card(wave)
		if card != null and CardCatalog.is_guest(card.card):
			guests.append(card.card)
	assert_array(guests).contains([CardCatalog.Card.MANTIS])
	var again: WavePlan = WavePlan.restore(sim.room, 0, sim.plan.to_dict())
	assert_int(again.late).is_equal(2)
	assert_bool(again.second).is_true()
	assert_array(again.groups(20)).is_equal(sim.plan.groups(20))


func test_the_slug_makes_the_floor_fast_for_the_others() -> void:
	var slug: int = _enemies.spawn_at_entry(KIND.SLUG, 0)
	for tick: int in 60:
		_enemies.step()
	assert_bool(_enemies.late.has_trail).is_true()
	var ant: int = _enemies.spawn_at_entry(KIND.ANT, 0)
	var cell: int = _enemies.late.trail.find(_most())
	assert_float(_enemies.late.floor_pace(_enemies, _grid, ant, cell)).is_equal_approx(
		LateCatalog.TRAIL_SPEED, 0.001
	)
	assert_float(_enemies.late.floor_pace(_enemies, _grid, slug, cell)).is_equal(1.0)
	_enemies.late.clear()
	assert_bool(_enemies.late.has_trail).is_false()


func test_the_click_beetle_snaps_over_a_wall_once() -> void:
	for x: int in range(0, TdGrid.WIDTH - 1):
		_grid.brick[TdGrid.index_of(Vector2i(x, 5))] = 1
	_grid.rebuild()
	var slot: int = _enemies.spawn_at_entry(KIND.CLICK_BEETLE, 0)
	for tick: int in 1200:
		_enemies.step()
		if _enemies.y[slot] > 4.4:
			break
	_enemies.damage(slot, _enemies.hp[slot] * 0.6)
	assert_int(_count(TdEvents.Kind.SNAP)).is_equal(1)
	assert_float(_enemies.late.trip_of(slot)).is_greater(0.0)
	for tick: int in 20:
		_enemies.step()
	assert_float(_enemies.y[slot]).is_greater(5.9)
	assert_float(_enemies.late.trip_of(slot)).is_equal(0.0)


func test_a_shield_bug_halves_the_hits_on_its_neighbours() -> void:
	var shield: int = _enemies.spawn_at_entry(KIND.SHIELDBUG, 0)
	var beside: int = _enemies.spawn(
		KIND.BEETLE, _enemies.x[shield] + 0.4, _enemies.y[shield], _enemies.target_cell[shield]
	)
	for tick: int in 12:
		_enemies.step()
	var before: float = _enemies.hp[beside]
	_enemies.damage(beside, 4.0)
	var covered: float = before - _enemies.hp[beside]
	_enemies.late.cover[beside] = 0
	before = _enemies.hp[beside]
	_enemies.damage(beside, 4.0)
	assert_float(covered).is_equal_approx(
		(before - _enemies.hp[beside]) * LateCatalog.COVER_SHARE, 0.01
	)


func test_the_bombardier_blinds_toys_close_by() -> void:
	var slot: int = _enemies.spawn_at_entry(KIND.BOMBARDIER, 0)
	_enemies.damage(slot, _enemies.hp[slot] * 0.6)
	assert_int(_count(TdEvents.Kind.BLAST)).is_equal(1)
	assert_int(_enemies.stomps.size()).is_equal(4)
	_enemies.damage(slot, 0.1)
	assert_int(_count(TdEvents.Kind.BLAST)).is_equal(1)


func test_the_mantis_eats_and_the_sexton_raises() -> void:
	var mantis: int = _enemies.spawn_at_entry(KIND.MANTIS, 0)
	_enemies.spawn(
		KIND.ANT, _enemies.x[mantis] + 0.3, _enemies.y[mantis], _enemies.target_cell[mantis]
	)
	var own: float = _enemies.max_hp[mantis]
	for tick: int in 60:
		_enemies.step()
	assert_int(_count(TdEvents.Kind.EATEN)).is_equal(1)
	assert_float(_enemies.max_hp[mantis]).is_greater(own)
	_enemies.late.digs = true
	var ant: int = _enemies.spawn_at_entry(KIND.ANT, 0)
	_enemies.step()
	_enemies.damage(ant, 10000.0)
	assert_int(_enemies.late.graves.size()).is_equal(TdLate.GRAVE)
	var at: Vector2 = Vector2(_enemies.late.graves[0], _enemies.late.graves[1])
	assert_int(_enemies.late.raise_near(_enemies, _events, at.x, at.y)).is_equal(1)
	assert_int(_count(TdEvents.Kind.RISEN)).is_equal(1)
	assert_int(_enemies.late.raise_near(_enemies, _events, at.x, at.y)).is_equal(0)


func test_the_sexton_card_works_from_his_first_step_to_his_last() -> void:
	var sim: TdSim = TdSim.new(5, RunSetup.everything(), 0)
	var act: SextonAct = SextonAct.new()
	act.start(sim)
	assert_bool(sim.enemies.late.digs).is_true()
	var slot: int = sim.enemies.spawn_at_entry(KIND.SEXTON, 0)
	act.spawned(sim, slot)
	act.step(sim)
	assert_int(act.sexton).is_equal(slot)
	sim.enemies.damage(slot, 100000.0)
	act.step(sim)
	assert_int(act.sexton).is_equal(-1)
	assert_bool(sim.enemies.late.digs).is_false()


func test_the_second_bosses_do_what_their_card_says() -> void:
	var bed: int = _enemies.spawn_at_entry(KIND.BEDBUG, 0)
	_enemies.step()
	_enemies.damage(bed, _enemies.hp[bed] * 0.6)
	assert_int(_count(TdEvents.Kind.SPLIT)).is_equal(1)
	assert_int(_enemies.alive_count).is_equal(2)
	assert_float(TdLate.bounty_share(_enemies, bed)).is_equal(0.5)
	var fly: int = _enemies.spawn_at_entry(KIND.BLOWFLY, 0)
	var sat: bool = false
	for tick: int in 240:
		_enemies.step()
		sat = sat or (_enemies.alive[fly] == 1 and _enemies.air[fly] == 0)
	assert_bool(sat).is_true()
	var pill: int = _enemies.spawn_at_entry(KIND.ISOPOD, 0)
	var rolled: bool = false
	for tick: int in 300:
		_enemies.step()
		rolled = rolled or _enemies.guard[pill] < 1.0
	assert_bool(rolled).is_true()
	_enemies.spawn_at_entry(KIND.LONGHORN, 0)
	for tick: int in 240:
		_enemies.step()
	assert_int(_count(TdEvents.Kind.CREAK)).is_greater(0)
	assert_float(_enemies.late.hurry(_enemies.late.hurry_until - 1)).is_equal(
		LateCatalog.CREAK_SPEED
	)
	var mole: int = _enemies.spawn_at_entry(KIND.MOLE_CRICKET, 0)
	for tick: int in 60:
		_enemies.step()
	_enemies.damage(mole, _enemies.hp[mole] * 0.3)
	assert_int(_count(TdEvents.Kind.DUG)).is_equal(1)
	assert_float(_enemies.late.trip_of(mole)).is_less(0.0)


func test_the_water_moves_and_silences_toys() -> void:
	for run_seed: int in 6:
		for stage: int in range(1, 24):
			var now: int = TideCatalog.depth(run_seed, stage)
			assert_int(now).is_not_equal(TideCatalog.depth(run_seed, stage + 1))
			var low: int = TideCatalog.depth(run_seed, stage, true)
			assert_int(low).is_between(1, now - 1)
			assert_int(low).is_not_equal(TideCatalog.depth(run_seed, stage + 1, true))
			assert_int(TideCatalog.cells(run_seed, now).size()).is_less(TdGrid.SIZE * 2 / 3)
	var sim: TdSim = TdSim.new(3, RunSetup.everything(), CELLAR)
	assert_bool(sim.grid.has_water).is_false()
	var tide: TdMoves = null
	while tide == null and sim.wave < 5:
		sim.wave += 1
		tide = TdMoves.ahead(sim)
	assert_object(tide).is_not_null()
	assert_bool(tide.grid.has_water).is_true()
	var wet: Vector2i = TdGrid.cell_of(tide.grid.water.find(1))
	assert_bool(TdMoves.is_wet(tide.grid, wet)).is_true()
	sim.grid = tide.grid
	assert_bool(TdBotTide.works(sim, wet, ToyCatalog.Toy.SOLDIER)).is_false()
	assert_bool(TdBotTide.works(sim, wet, ToyCatalog.Toy.FROG)).is_true()
	assert_float(TdBotTide.share(sim, wet, ToyCatalog.Toy.SOLDIER)).is_equal(0.0)


func test_bugs_wade_and_the_strider_skates() -> void:
	var cellar: TdGrid = TdGrid.new(CELLAR)
	cellar.water.fill(1)
	cellar.has_water = true
	var swarm: TdEnemies = TdEnemies.new(cellar, _events)
	var ant: int = swarm.spawn_at_entry(KIND.ANT, 0)
	var strider: int = swarm.spawn_at_entry(KIND.STRIDER, 0)
	assert_float(swarm.late.floor_pace(swarm, cellar, ant, 20)).is_equal(TideCatalog.WADE)
	assert_float(swarm.late.floor_pace(swarm, cellar, strider, 20)).is_equal(TideCatalog.SKATE)


func test_a_bot_finishes_the_cellar() -> void:
	var sim: TdSim = TdSim.new(11, RunSetup.everything(), CELLAR)
	TdBot.new(4, TdBot.Style.MAZER).run(sim, 200000)
	assert_bool(sim.phase == TdSim.Phase.WON or sim.phase == TdSim.Phase.LOST).is_true()
	assert_int(sim.waves_cleared).is_greater(8)


func _run(data: Dictionary, room: int) -> TdSim:
	RunRequest.reset()
	RunRequest.room = room
	var start: RunStart = RunStart.create(data, true, 86400, 77)
	RunRequest.reset()
	return start.sim


func _win_room(data: Dictionary, room: int) -> void:
	MetaProgress.record_run(data, WaveTable.COUNT, true, 5, 10, room, 0)


func _most() -> int:
	var most: int = 0
	for value: int in _enemies.late.trail:
		most = maxi(most, value)
	return most


func _count(kind: TdEvents.Kind) -> int:
	var found: int = 0
	for index: int in _events.count():
		found += 1 if _events.kind_at(index) == kind else 0
	return found
