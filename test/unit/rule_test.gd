extends GdUnitTestSuite
## Rule and RunRules: one language for the ladder, the twists, the cards, the keepsakes, the parcel
## and the stickers.


func _lists() -> Array[Array]:
	var lists: Array[Array] = [LadderCatalog.rules(LadderCatalog.MAX, 0), CardCatalog.HARD]
	for twist: int in TwistCatalog.COUNT:
		lists.append(TwistCatalog.rules(twist))
	for card: int in CardCatalog.COUNT:
		lists.append(CardCatalog.rules(card))
	for keepsake: int in KeepsakeCatalog.COUNT:
		lists.append(KeepsakeCatalog.rules(keepsake))
	for sticker: int in StickerCatalog.all():
		lists.append(StickerCatalog.rules(sticker))
	lists.append(HelpParcel.rules(HelpParcel.MAX))
	for whim: int in WhimCatalog.COUNT:
		lists.append(WhimCatalog.rules([whim]))
	return lists


func test_every_source_speaks_the_same_language() -> void:
	assert_int(Rule.Kind.size()).is_equal(Rule.COUNT)
	var used: Dictionary[int, bool] = {}
	for list: Array in _lists():
		assert_array(list).is_not_empty()
		for rule: Array in list:
			var kind: int = rule[0]
			used[kind] = true
			assert_int(rule.size()).is_between(2, 3)
			# Only a rule about a toy or a hit may ask for something.
			if rule.size() == 3:
				assert_int(kind).is_between(Rule.Kind.DAMAGE, Rule.Kind.HIT)
	# No kind without somebody who uses it.
	for kind: int in Rule.COUNT:
		(
			assert_bool(used.has(kind))
			. override_failure_message(str(Rule.Kind.find_key(kind)))
			. is_true()
		)


func test_values_of_one_kind_come_together() -> void:
	var rules: RunRules = RunRules.new()
	assert_float(rules.of(Rule.Kind.BUG_HP)).is_equal(1.0)
	assert_bool(rules.on(Rule.Kind.MOST_LIVES)).is_false()
	assert_int(rules.at_most(Rule.Kind.MOST_LIVES, 20)).is_equal(20)
	rules.add([[Rule.Kind.BUG_HP, 2.0], [Rule.Kind.BUG_HP, 1.5]])
	rules.add([[Rule.Kind.MOST_LIVES, 12], [Rule.Kind.MOST_LIVES, 6]])
	rules.add([[Rule.Kind.COINS, 60], [Rule.Kind.COINS, 5]])
	assert_float(rules.of(Rule.Kind.BUG_HP)).is_equal(3.0)
	assert_int(rules.at_most(Rule.Kind.MOST_LIVES, 20)).is_equal(6)
	assert_int(rules.number(Rule.Kind.COINS)).is_equal(65)
	rules.add([[Rule.Kind.JAM_EVERY, 3]])
	assert_bool(rules.every(Rule.Kind.JAM_EVERY, 6)).is_true()
	assert_bool(rules.every(Rule.Kind.JAM_EVERY, 7)).is_false()
	assert_bool(rules.every(Rule.Kind.BANG_EVERY, 8)).is_false()


func test_a_condition_counts_up_to_its_most() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything())
	sim.coins = 999
	sim.grid.place([Vector2i(4, 5)], 0, -1, 0)
	assert_bool(sim.buy_toy(ToyCatalog.Toy.SOLDIER, Vector2i(4, 5))).is_true()
	sim.rules.add([[Rule.Kind.DAMAGE, 1.03, Rule.When.PER_LOST_LIFE]])
	sim.rules.lost_lives = 99
	sim.combat.refresh()
	assert_float(sim.combat.towers[0].damage_mult).is_equal_approx(1.45, 0.001)
