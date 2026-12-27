extends GdUnitTestSuite
## LadderCatalog: every step of the difficulty ladder adds its one rule to the sim.


func _sim(rung: int) -> TdSim:
	return TdSim.new(11, RunSetup.everything(), RoomCatalog.Room.BEDROOM, rung)


func test_lookups_and_what_is_open() -> void:
	assert_bool(LadderCatalog.is_valid(0)).is_true()
	assert_bool(LadderCatalog.is_valid(LadderCatalog.MAX + 1)).is_false()
	assert_str(LadderCatalog.text_key(3)).is_equal("LADDER_3")
	assert_str(LadderCatalog.text_key(-1)).is_empty()
	assert_int(LadderCatalog.highest_open(-1, true)).is_equal(0)
	assert_int(LadderCatalog.highest_open(10, true)).is_equal(10)
	assert_int(LadderCatalog.highest_open(6, false)).is_equal(LadderCatalog.FREE_MAX)
	assert_int(_sim(99).rung).is_equal(LadderCatalog.MAX)


func test_steps_stack() -> void:
	var rules: RunRules = _sim(LadderCatalog.Step.THRIFT).rules
	assert_bool(rules.on(Rule.Kind.ONLY_SPECIAL_CARDS)).is_true()
	assert_float(rules.of(Rule.Kind.WAVE_COINS)).is_equal_approx(LadderCatalog.THRIFT_BONUS, 0.001)
	assert_bool(rules.on(Rule.Kind.CHAMPION_EVERY)).is_false()
	for step: int in range(1, LadderCatalog.MAX + 1):
		var more: int = (
			LadderCatalog.rules(step, 0).size() - LadderCatalog.rules(step - 1, 0).size()
		)
		assert_int(more).is_greater(0)


func test_steps_have_more_health_and_few_lives() -> void:
	var normal: TdSim = _sim(0)
	normal.start_wave()
	assert_float(normal.enemies.hp_mult).is_equal_approx(
		WaveTable.WARM_UP_HP * WaveTable.ROOM_HP[0], 0.0001
	)
	assert_int(normal.lives).is_equal(TdSim.START_LIVES)
	var first: TdSim = _sim(1)
	first.start_wave()
	assert_float(first.enemies.hp_mult / normal.enemies.hp_mult).is_equal_approx(
		LadderCatalog.hp_mult(1, 0), 0.0001
	)
	assert_int(_sim(LadderCatalog.Step.FRAGILE).lives).is_equal(LadderCatalog.FRAGILE_LIVES)


## Steps 1, 6 and 9 are about the cards of the evening.
func test_steps_that_change_the_cards() -> void:
	var setup: RunSetup = RunSetup.everything()
	setup.cards = true
	setup.knows_room = true
	for run_seed: int in range(20, 32):
		for step: int in [0, 1, 6, 9]:
			var sim: TdSim = TdSim.new(run_seed, setup, RoomCatalog.Room.KITCHEN, step)
			var evening: Evening = sim.plan.evening
			var crowds: int = 0
			for wave: int in Evening.CHOICES:
				var cards: Array[WaveCard] = evening.table(wave)
				assert_int(cards[0].card).is_not_equal(cards[1].card)
				assert_int(cards[0].gift).is_not_equal(cards[1].gift)
				for card: WaveCard in cards:
					crowds += int(card.card == CardCatalog.Card.CROWD)
					if step >= LadderCatalog.Step.BOLD_GIFTS:
						assert_bool(card.many > 0).is_equal(card.hard)
			if step == 0:
				assert_int(crowds).is_greater(0)
			else:
				assert_int(crowds).is_equal(0)
			var guests: Array[int] = []
			for wave: int in range(1, WaveTable.COUNT):
				var played: WaveCard = evening.card(wave)
				if played != null and CardCatalog.is_guest(played.card):
					guests.append(played.card)
			assert_int(guests.size()).is_equal(2 if step == 9 else 1)
			assert_bool(guests.size() == 2 and guests[0] == guests[1]).is_false()


func test_the_first_waves_are_gentle_most_of_all_on_the_low_steps() -> void:
	assert_float(WaveTable.warm_up(1)).is_equal(WaveTable.WARM_UP_HP)
	assert_float(WaveTable.warm_up(5)).is_between(WaveTable.WARM_UP_HP, 1.0)
	assert_float(WaveTable.warm_up(int(WaveTable.WARM_UP_WAVES))).is_equal(1.0)
	assert_float(WaveTable.warm_up(1)).is_less(1.0)
	assert_float(WaveTable.warm_up(1, true)).is_equal(WaveTable.WARM_UP_HP_LADDER)


func test_open_doors_uses_both_entries_from_wave_three() -> void:
	var sim: TdSim = _sim(LadderCatalog.Step.OPEN_DOORS)
	assert_bool(sim.entry_active(1)).is_false()
	sim.wave = 3
	assert_bool(sim.entry_active(1)).is_true()
	# The same bugs as in the table (the fuller first waves are for the steps below), only from
	# two sides.
	for wave: int in range(1, 8):
		var bugs: int = 0
		for one: Vector2i in WaveTable.summary_of(WaveTable.plain(wave)):
			bugs += one.y
		assert_int(WavePlan.create(0, 3).enemy_count(wave)).is_equal(bugs)


func test_thrift_costs_coins() -> void:
	var earned: Array[int] = []
	for rung: int in [LadderCatalog.Step.OPEN_DOORS, LadderCatalog.Step.THRIFT]:
		var sim: TdSim = _sim(rung)
		sim.lives = 999
		sim.start_wave()
		while sim.phase == TdSim.Phase.WAVE:
			sim.step()
		earned.append(sim.coins)
	assert_int(earned[0] - earned[1]).is_equal(34 - int(34.0 * LadderCatalog.THRIFT_BONUS))


func test_every_tenth_bug_is_a_champion() -> void:
	var sim: TdSim = _sim(LadderCatalog.Step.CHAMPIONS)
	sim.wave = 4
	sim.start_wave()
	var champions: int = 0
	var seen: Dictionary[int, bool] = {}
	while sim.enemies_waiting() > 0:
		sim.lives = 999
		sim.step()
		for slot: int in sim.enemies.count:
			var born: int = sim.enemies.born_tick[slot] * 1000 + slot
			if sim.enemies.is_alive(slot) and not seen.has(born):
				seen[born] = true
				champions += sim.enemies.elite[slot]
	@warning_ignore("integer_division")
	assert_int(champions).is_equal(sim.plan.enemy_count(4) / LadderCatalog.CHAMPION_EVERY)


func test_champions_have_more_health_and_pay_as_usual() -> void:
	var sim: TdSim = _sim(LadderCatalog.Step.CHAMPIONS)
	var slot: int = sim.enemies.spawn(EnemyCatalog.Kind.ANT, 5.5, 5.5, 60)
	TdHabits.make_champion(sim.enemies, slot)
	var health: float = EnemyCatalog.HP[0] * LadderCatalog.CHAMPION_HP
	assert_float(sim.enemies.hp[slot]).is_equal(health)
	sim.enemies.damage(slot, 999.0)
	assert_int(sim.enemies.pending_bounty).is_equal(EnemyCatalog.BOUNTY[0])


func test_short_offer_gives_two_to_choose_from() -> void:
	assert_int(_sim(LadderCatalog.Step.BOLD_GIFTS).brick_offer.size()).is_equal(3)
	var sim: TdSim = _sim(LadderCatalog.Step.SHORT_OFFER)
	assert_int(sim.brick_offer.size()).is_equal(2)
	sim.lives = 9999
	for wave: int in 2:
		sim.start_wave()
		while sim.phase == TdSim.Phase.WAVE:
			sim.step()
	assert_int(sim.sticker_offer.size()).is_equal(2)


func test_bosses_come_early_and_as_a_pair() -> void:
	for room: int in RoomCatalog.COUNT:
		var boss: int = WaveTable.boss_of(room)
		for entry: Vector2i in WavePlan.create(room, 7).summary(LadderCatalog.EARLY_BOSS_WAVE):
			assert_int(entry.x).is_not_equal(boss)
		var early: int = 0
		for entry: Vector2i in WavePlan.create(room, 8).summary(LadderCatalog.EARLY_BOSS_WAVE):
			early += entry.y if entry.x == boss else 0
		assert_int(early).is_equal(1)
		assert_int(WavePlan.create(room, 9).summary(WaveTable.COUNT)[0].y).is_equal(1)
		assert_int(WavePlan.create(room, 10).summary(WaveTable.COUNT)[0].y).is_equal(2)
	var sim: TdSim = _sim(LadderCatalog.Step.EARLY_BOSS)
	sim.wave = LadderCatalog.EARLY_BOSS_WAVE
	sim.start_wave()
	var health: float = 0.0
	var arrivals: int = 0
	for tick: int in 200:
		sim.step()
		for index: int in sim.events.count():
			if sim.events.kind_at(index) == TdEvents.Kind.BOSS_IN:
				arrivals += 1
				# Said when the boss steps in, not when the wave starts.
				assert_float(sim.events.value(index, 0)).is_equal(float(EnemyCatalog.Kind.QUEEN))
				assert_int(tick).is_greater(0)
		sim.events.clear()
		for slot: int in sim.enemies.count:
			if sim.enemies.kind[slot] == EnemyCatalog.Kind.QUEEN:
				health = sim.enemies.max_hp[slot]
	assert_int(arrivals).is_equal(1)
	var full: float = EnemyCatalog.HP[EnemyCatalog.Kind.QUEEN] * sim.enemies.hp_mult
	assert_float(health).is_equal_approx(full * LadderCatalog.GUEST_BOSS_HP[0], 1.0)


func test_higher_steps_score_more() -> void:
	var low: TdSim = _sim(0)
	var high: TdSim = _sim(10)
	low.waves_cleared = 5
	high.waves_cleared = 5
	assert_int(high.score()).is_greater(low.score())
	assert_int(TdSim.from_dict(high.to_dict()).rung).is_equal(10)
