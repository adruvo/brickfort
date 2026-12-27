extends GdUnitTestSuite
## The cards of a run: Evening, WaveCard, CardCatalog and TdCards (docs/cards.md).

const BEDROOM: int = RoomCatalog.Room.BEDROOM


func _setup(knows_room: bool = true) -> RunSetup:
	var setup: RunSetup = RunSetup.everything()
	setup.cards = true
	setup.knows_room = knows_room
	return setup


func _evening(run_seed: int, room: int = BEDROOM, rung: int = 0, knows: bool = true) -> Evening:
	return Evening.deal(WavePlan.create(room, rung), run_seed, knows)


## A sim before a wave with this card on the rug.
func _with(dealt: WaveCard, wave: int = 9) -> TdSim:
	var sim: TdSim = TdSim.new(5, RunSetup.everything())
	sim.plan.evening = Evening.new()
	sim.plan.evening._dealt[wave] = dealt
	sim.wave = wave
	sim.cards.lay(sim)
	return sim


func _clear(sim: TdSim, clean: bool) -> void:
	sim.brick_picks = 0
	assert_bool(sim.start_wave()).is_true()
	sim.queue.fill([], TdSim.TICKS_PER_SECOND)
	if not clean:
		sim.enemies.pending_lives = 1
	sim.step()
	assert_int(sim.phase).is_equal(TdSim.Phase.BUILD)


func test_the_same_seed_deals_the_same_evening_and_another_one_does_not() -> void:
	for room: int in RoomCatalog.COUNT:
		assert_array(CardCount.hand_of(room, 77)).is_equal(CardCount.hand_of(room, 77))
		assert_array(CardCount.hand_of(room, 77)).is_not_equal(CardCount.hand_of(room, 78))


func test_two_runs_of_a_won_room_share_at_most_half_of_the_late_waves() -> void:
	for room: int in RoomCatalog.COUNT:
		var hands: Array[Array] = []
		for run_seed: int in 20:
			hands.append(CardCount.hand_of(room, 300 + run_seed))
		var together: int = 0
		var pairs: int = 0
		for a: int in hands.size():
			for b: int in a:
				for wave: int in hands[a].size():
					together += 1 if hands[a][wave] == hands[b][wave] else 0
				pairs += 1
		var share: float = float(together) / float(pairs * hands[0].size())
		assert_float(share).is_less(0.5)


func test_every_choice_has_two_cards_with_different_gifts_and_one_is_hard() -> void:
	for run_seed: int in 40:
		var evening: Evening = _evening(run_seed)
		var seen: Array[int] = []
		for wave: int in range(1, WaveTable.COUNT + 1):
			var table: Array[WaveCard] = evening.table(wave)
			assert_int(table.size()).is_equal(2 if Evening.CHOICES.has(wave) else 0)
			if table.is_empty():
				continue
			assert_int(table[0].gift).is_not_equal(table[1].gift)
			assert_bool(table[0].hard).is_not_equal(table[1].hard)
			for one: WaveCard in table:
				assert_int(one.many).is_greater(0)
				if one.card != CardCatalog.Card.CROWD:
					assert_array(seen).not_contains([one.card])
					seen.append(one.card)
		assert_int(seen.size()).is_equal(6)


func test_a_run_has_one_guest_and_never_darkness_twice() -> void:
	var guests: Dictionary[int, bool] = {}
	for run_seed: int in 60:
		var evening: Evening = _evening(run_seed)
		var guest: Vector2i = evening.guest()
		guests[guest.x] = true
		assert_array(Array(Evening.GUEST_WAVES)).contains([guest.y])
		if guest.x == CardCatalog.Card.LAMP_MOTH:
			for wave: int in Evening.CHOICES:
				for one: WaveCard in evening.table(wave):
					assert_int(one.card).is_not_equal(CardCatalog.Card.LIGHTS_OUT)
		# The boss of the tenth wave does not come together with a guest.
		var steep: Vector2i = _evening(run_seed, BEDROOM, LadderCatalog.Step.EARLY_BOSS).guest()
		assert_int(steep.y).is_equal(Evening.GUEST_WAVES[-1])
	assert_int(guests.size()).is_equal(CardCatalog.GUESTS.size())


func test_the_first_waves_change_only_in_a_room_that_was_won() -> void:
	var changed: int = 0
	for run_seed: int in 20:
		var fresh: Evening = _evening(run_seed, BEDROOM, 0, false)
		var known: Evening = _evening(run_seed)
		assert_object(known.card(1)).is_null()
		assert_object(known.card(WaveTable.COUNT)).is_null()
		for wave: int in range(2, Evening.FIRST_WAVE):
			assert_object(fresh.card(wave)).is_null()
			changed += int(known.card(wave) != null)
	assert_int(changed).is_between(30, 70)


func test_no_crowd_comes_in_its_own_wave_and_none_twice() -> void:
	for room: int in RoomCatalog.COUNT:
		for run_seed: int in 20:
			var evening: Evening = _evening(run_seed, room)
			var rows: Dictionary[Vector2i, bool] = {}
			for wave: int in range(Evening.FIRST_WAVE, Evening.LAST_WAVE + 1):
				if Evening.CHOICES.has(wave):
					continue
				var dealt: WaveCard = evening.card(wave)
				var place: Vector2i = Vector2i(dealt.room, dealt.row)
				assert_bool(rows.has(place)).is_false()
				rows[place] = true


func test_every_card_stays_in_the_budget_of_its_wave() -> void:
	for room: int in RoomCatalog.COUNT:
		for wave: int in range(Evening.FIRST_WAVE, WaveTable.COUNT):
			var base: Array = WaveTable.row(wave, room)
			var budget: float = WaveTable.weight(base)
			for card: int in CardCatalog.COUNT:
				var groups: Array = WaveCard.special(card, WaveCard.new(), 0).groups(base, 0)
				var bugs: int = 0
				for one: Vector2i in WaveTable.summary_of(groups):
					bugs += one.y
				assert_int(bugs).is_between(1, 160)
				(
					assert_float(WaveTable.weight(groups) / budget)
					. override_failure_message("%s in wave %d" % [CardCatalog.IDS[card], wave])
					. is_between(0.55, 1.75)
				)


func test_a_choice_holds_the_run_until_it_is_made() -> void:
	var sim: TdSim = TdSim.new(5, _setup())
	sim.wave = Evening.CHOICES[0]
	assert_bool(sim.cards.is_open(sim)).is_true()
	assert_bool(sim.cards.is_choosing(sim)).is_true()
	assert_bool(sim.can_place_bricks()).is_false()
	assert_bool(sim.start_wave()).is_false()
	assert_bool(sim.cards.pick(sim, 2)).is_false()
	assert_bool(sim.cards.pick(sim, 1)).is_true()
	assert_bool(sim.cards.pick(sim, 0)).is_false()
	assert_object(sim.plan.evening.card(sim.wave)).is_same(sim.cards.table(sim)[1])
	assert_bool(sim.can_place_bricks()).is_true()
	assert_bool(sim.start_wave()).is_true()


func test_a_kept_card_pays_and_a_leak_loses_only_the_gift() -> void:
	for gift: int in [CardCatalog.Gift.COINS, CardCatalog.Gift.BRICKS, CardCatalog.Gift.LIVES]:
		var ends: Array[Vector3i] = []
		for turn: int in 3:
			var dealt: WaveCard = WaveCard.new()
			dealt.gift = gift if turn > 0 else CardCatalog.Gift.NONE
			dealt.many = CardCatalog.amount(gift, 9, false) if turn > 0 else 0
			var sim: TdSim = _with(dealt)
			_clear(sim, turn < 2)
			ends.append(Vector3i(sim.coins, sim.brick_picks, sim.lives))
			assert_int(sim.cards.kept).is_equal(1 if turn == 1 else 0)
			if turn == 2:
				assert_that(sim.cards.paid).is_equal(Vector3i(CardCatalog.Card.CROWD, gift, 0))
		var many: int = CardCatalog.amount(gift, 9, false)
		assert_int(ends[1][gift - 1] - ends[0][gift - 1]).is_equal(many)
		assert_int(ends[2].x).is_equal(ends[0].x)
		assert_int(ends[2].z).is_equal(ends[0].z - 1)


func test_a_hard_card_has_more_health_and_twice_the_gift() -> void:
	for gift: int in [CardCatalog.Gift.COINS, CardCatalog.Gift.BRICKS, CardCatalog.Gift.LIVES]:
		assert_int(CardCatalog.amount(gift, 9, true)).is_equal(
			CardCatalog.amount(gift, 9, false) * CardCatalog.HARD_GIFT
		)
	assert_int(CardCatalog.amount(CardCatalog.Gift.NONE, 9, true)).is_equal(0)
	var dealt: WaveCard = WaveCard.new()
	dealt.hard = true
	var hard: TdSim = _with(dealt)
	var plain: TdSim = _with(WaveCard.new())
	hard.start_wave()
	plain.start_wave()
	assert_float(hard.enemies.hp_mult / plain.enemies.hp_mult).is_equal_approx(
		CardCatalog.HARD_HEALTH, 0.001
	)


func test_the_key_doubles_the_gifts_and_asks_for_coins_without_one() -> void:
	var dealt: WaveCard = WaveCard.new()
	dealt.gift = CardCatalog.Gift.COINS
	dealt.many = 50
	var sim: TdSim = _with(dealt)
	assert_int(TdCards.amount(sim, dealt)).is_equal(50)
	assert_int(TdCards.fee(sim)).is_equal(0)
	sim.setup.keepsake = KeepsakeCatalog.Keepsake.KEY
	assert_int(TdCards.amount(sim, dealt)).is_equal(50 * KeepsakeCatalog.KEY_GIFTS)
	assert_int(TdCards.fee(sim)).is_equal(0)
	sim.wave = 3
	assert_int(TdCards.fee(sim)).is_equal(KeepsakeCatalog.KEY_FEE)


func test_a_run_in_the_middle_of_its_cards_survives_saving() -> void:
	var sim: TdSim = TdSim.new(5, _setup())
	sim.wave = 8
	sim.cards.pick(sim, 1)
	sim.cards.kept = 3
	sim.wave = 11
	var text: String = JSON.stringify(sim.to_dict())
	var data: Dictionary = JSON.parse_string(text)
	var back: TdSim = TdSim.from_dict(data)
	assert_bool(back.cards.is_open(back)).is_true()
	assert_int(back.cards.kept).is_equal(3)
	for wave: int in range(1, WaveTable.COUNT + 1):
		assert_array(back.plan.groups(wave)).is_equal(sim.plan.groups(wave))
		assert_int(back.plan.evening.mark(wave)).is_equal(sim.plan.evening.mark(wave))
	# A run saved before there were cards goes on with the table as it stood.
	var setup: Dictionary = data["setup"]
	setup.erase("cards")
	setup.erase("knows_room")
	data.erase("cards")
	back = TdSim.from_dict(data)
	assert_int(back.plan.evening.mark(9)).is_equal(0)
	assert_bool(back.cards.is_open(back)).is_false()
	assert_array(back.plan.groups(11)).is_equal(WaveTable.groups(11))


func test_a_long_night_has_one_choice_in_every_room() -> void:
	var seen: Array[int] = []
	var tables: Array[Array] = []
	for leg: int in NightCatalog.ROOMS:
		var evening: Evening = Evening.deal(NightPlan.of(4711, 1, leg), 99, true)
		var open: Array[int] = []
		for wave: int in range(1, NightCatalog.WAVES + 1):
			if evening.is_open(wave):
				open.append(wave)
		assert_array(open).is_equal([Evening.NIGHT_CHOICE])
		var table: Array[WaveCard] = evening.table(Evening.NIGHT_CHOICE)
		assert_int(table[0].gift).is_not_equal(table[1].gift)
		tables.append([table[0].card, table[1].card])
		seen.append_array([table[0].card, table[1].card])
	# Every room has a card that no other room has.
	for cards: Array in tables:
		assert_int(mini(seen.count(cards[0]), seen.count(cards[1]))).is_equal(1)


func test_an_endless_run_may_always_leave_the_wave_as_it_is() -> void:
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	plan.endless = true
	plan.evening = Evening.deal(plan, 12, true)
	var usual: Array = plan.groups(4)
	var choices: int = 0
	for wave: int in range(1, 60):
		var table: Array[WaveCard] = plan.evening.table(wave)
		if table.is_empty():
			continue
		choices += 1
		assert_int(table[0].many).is_equal(0)
		assert_int(table[1].many).is_greater(0)
		assert_bool(EndlessTable.groups(wave, BEDROOM).is_empty()).is_false()
	assert_int(choices).is_greater(8)
	assert_bool(plan.evening.pick(4, 0)).is_true()
	assert_array(plan.groups(4)).is_equal(usual)


func test_a_puzzle_box_has_no_cards() -> void:
	var plan: WavePlan = WavePlan.create(BEDROOM, 0)
	plan.puzzle_groups = [[EnemyCatalog.Kind.ANT, 1, 1.0, 0.0, 0]]
	assert_int(Evening.deal(plan, 3, true).mark(1)).is_equal(0)


func test_every_card_and_gift_has_words() -> void:
	for card: int in CardCatalog.COUNT:
		for key: String in [CardCatalog.name_key(card), CardCatalog.text_key(card)]:
			assert_str(tr(key)).is_not_equal(key)
	for gift: int in range(1, CardCatalog.GIFT_IDS.size()):
		var key: String = CardCatalog.gift_key(gift)
		assert_str(tr(key)).is_not_equal(key)


func test_every_taste_picks_and_a_greedy_bot_takes_the_hard_card() -> void:
	for taste: int in TdBotCards.Taste.values():
		var sim: TdSim = TdSim.new(5, _setup())
		sim.wave = 8
		var bot: TdBot = TdBot.new(3, TdBot.Style.FOCUS)
		bot.cards.taste = taste as TdBotCards.Taste
		bot.cards.pick(bot, sim)
		var played: WaveCard = sim.plan.evening.card(8)
		assert_object(played).is_not_null()
		if taste == TdBotCards.Taste.GREEDY:
			assert_bool(played.hard).is_true()
		elif taste == TdBotCards.Taste.TIMID:
			assert_bool(played.hard).is_false()


func test_the_cards_are_gentler_in_a_room_that_was_never_won() -> void:
	var known: Evening = TdSim.new(9, _setup(true)).plan.evening
	var fresh: Evening = TdSim.new(9, _setup(false)).plan.evening
	for wave: int in [7, 9, 10, 13]:
		assert_int(fresh.card(wave).card).is_equal(known.card(wave).card)
		assert_float(fresh.health(wave)).is_equal_approx(
			known.health(wave) * Evening.NEW_ROOM[RoomCatalog.Room.BEDROOM], 0.001
		)
	assert_float(fresh.health(3)).is_equal(1.0)


func test_a_room_that_was_never_won_has_one_hard_card_and_late() -> void:
	for run_seed: int in 40:
		var evening: Evening = _evening(run_seed, BEDROOM, 0, false)
		var hard: int = 0
		for wave: int in Evening.CHOICES:
			var table: Array[WaveCard] = evening.table(wave)
			assert_int(table[0].gift).is_not_equal(table[1].gift)
			for one: WaveCard in table:
				if one.hard:
					hard += 1
					assert_array(Array(Evening.FIRST_HARD)).contains([wave])
		assert_int(hard).is_equal(1)


func test_the_plainer_card_lies_first() -> void:
	for run_seed: int in 40:
		for knows: bool in [true, false]:
			var evening: Evening = _evening(run_seed, BEDROOM, 0, knows)
			for wave: int in Evening.CHOICES:
				var table: Array[WaveCard] = evening.table(wave)
				assert_bool(table[0].hard).is_false()
				if table[1].card == CardCatalog.Card.CROWD:
					assert_bool(table[1].hard).is_true()


func test_one_of_two_doors_can_be_shut_for_half_the_gift() -> void:
	for rung: int in [0, 3, 6]:
		var dealt: WaveCard = WaveCard.special(CardCatalog.Card.TWO_DOORS, WaveCard.new(), 0)
		dealt.gift = CardCatalog.Gift.LIVES
		dealt.many = 4
		var setup: RunSetup = RunSetup.everything()
		var sim: TdSim = TdSim.new(5, setup, BEDROOM, rung)
		sim.plan.evening = Evening.new()
		sim.plan.evening._dealt[9] = dealt
		sim.wave = 9
		sim.cards.lay(sim)
		var many: int = sim.plan.enemy_count(9)
		var mark: int = sim.plan.evening.mark(9)
		assert_bool(sim.entry_active(0) and sim.entry_active(1)).is_true()
		for hole: int in TdGrid.ENTRY_COUNT:
			assert_bool(sim.cards.shut(sim, hole)).is_true()
			assert_bool(sim.entry_active(hole)).is_false()
			assert_bool(sim.entry_active(1 - hole)).is_true()
			assert_int(sim.plan.enemy_count(9)).is_equal(many)
			assert_int(TdCards.amount(sim, dealt)).is_equal(2)
			assert_int(sim.plan.evening.mark(9)).is_not_equal(mark)
		assert_bool(sim.cards.shut(sim, -1)).is_true()
		assert_int(TdCards.amount(sim, dealt)).is_equal(4)
		sim.cards.shut(sim, 1)
		var lives: int = sim.lives
		_clear(sim, true)
		assert_int(sim.lives).is_equal(lives + 2)


func test_no_hole_is_shut_without_the_card_or_in_a_wave() -> void:
	var crowd: TdSim = _with(WaveCard.special(CardCatalog.Card.QUEUE, WaveCard.new(), 0))
	assert_bool(crowd.cards.shut(crowd, 0)).is_false()
	var sim: TdSim = _with(WaveCard.special(CardCatalog.Card.TWO_DOORS, WaveCard.new(), 0))
	assert_bool(sim.cards.shut(sim, 2)).is_false()
	sim.start_wave()
	assert_bool(sim.cards.shut(sim, 0)).is_false()


func test_a_shut_hole_is_in_the_saved_run() -> void:
	for run_seed: int in 60:
		var sim: TdSim = TdSim.new(run_seed, _setup())
		for wave: int in Evening.CHOICES:
			for side: int in 2:
				if sim.plan.evening.table(wave)[side].card != CardCatalog.Card.TWO_DOORS:
					continue
				sim.wave = wave
				sim.sticker_offer.clear()
				assert_bool(sim.cards.pick(sim, side)).is_true()
				assert_bool(sim.cards.shut(sim, 1)).is_true()
				var again: TdSim = TdSim.from_dict(sim.to_dict())
				assert_int(again.cards.shut_hole()).is_equal(1)
				assert_bool(again.entry_active(1)).is_false()
				return
	fail("no run had two doors")


func test_the_judge_compares_the_ways_through_two_doors() -> void:
	var differ: int = 0
	var seen: int = 0
	for run_seed: int in 60:
		var sim: TdSim = TdSim.new(run_seed, _setup())
		var table: Array[WaveCard] = sim.plan.evening.table(Evening.CHOICES[0])
		var side: int = 0 if table[0].card == CardCatalog.Card.TWO_DOORS else 1
		if table[side].card != CardCatalog.Card.TWO_DOORS:
			continue
		seen += 1
		sim.wave = Evening.CHOICES[0]
		sim.coins = 600
		sim.sticker_offer.clear()
		assert_bool(sim.cards.pick(sim, side)).is_true()
		sim.cards.shut(sim, 0)
		var bot: TdBot = TdBot.new(run_seed)
		var open: float = bot.cards._worth(bot, sim, -1)
		var shut: float = bot.cards._worth(bot, sim, -1, 1)
		differ += int(not is_equal_approx(open, shut))
		# Whoever plays a copy for the judge leaves the holes as they are.
		bot.cards.leaves_holes = true
		bot.play_build(sim)
		assert_int(sim.cards.shut_hole()).is_equal(0)
	assert_int(seen).is_greater(2)
	assert_int(differ).is_greater(0)
