extends GdUnitTestSuite
## The words that help a player choose: what a toy does (ToyCard), what helps against a bug
## (BugCounsel, BugFacts) and where a run stands (RunWords).


func test_every_bug_has_an_answer_and_a_short_line() -> void:
	var setup: RunSetup = RunSetup.everything()
	for kind: int in EnemyCatalog.COUNT:
		var key: String = BugCounsel.trait_key(kind)
		assert_str(tr(key)).override_failure_message(key).is_not_equal(key)
		if kind == EnemyCatalog.Kind.CENTI_PART:
			continue
		var toys: Array[int] = BugCounsel.toys(kind, setup)
		assert_int(toys.size()).is_equal(BugCounsel.SHOWN)
		if EnemyCatalog.FLYING[kind]:
			for toy: int in toys:
				(
					assert_bool(ToyCatalog.hits_flying(toy))
					. override_failure_message("%s cannot hit %s" % [ToyCatalog.IDS[toy], key])
					. is_true()
				)


func test_counsel_names_only_toys_the_player_has() -> void:
	var setup: RunSetup = RunSetup.new()
	for kind: int in EnemyCatalog.COUNT:
		for toy: int in BugCounsel.toys(kind, setup):
			assert_bool(setup.allows_toy(toy)).is_true()


func test_the_facts_use_fewer_cards_beside_each_other_on_a_high_note() -> void:
	assert_int(BugFacts.columns(2, 260.0)).is_equal(1)
	assert_int(BugFacts.columns(3, 260.0)).is_equal(2)
	assert_int(BugFacts.columns(5, 260.0)).is_equal(2)
	assert_int(BugFacts.columns(3, 100.0)).is_equal(3)


func test_the_card_of_a_toy_has_its_name_once() -> void:
	for toy: int in ToyCatalog.COUNT:
		var text: String = ToyCard.effect_of(toy, tr)
		assert_str(text).is_not_empty()
		assert_str(text.left(1)).is_equal(text.left(1).to_upper())
		assert_bool(text.begins_with(tr(ToyCatalog.name_key(toy)))).is_false()


func test_a_run_in_words() -> void:
	var sim: TdSim = TdSim.new(1)
	assert_str(RunWords.puzzle_title(sim, 3, tr)).is_empty()
	assert_str(RunWords.twists(sim, tr)).is_empty()


func test_steps_on_the_grid_follow_the_screen() -> void:
	var press: InputEventAction = InputEventAction.new()
	press.action = &"ui_right"
	press.pressed = true
	assert_vector(RoomSpace.grid_step(press, true)).is_equal(Vector2i.RIGHT)
	# From the side the long axis of the rug runs across the screen.
	assert_vector(RoomSpace.grid_step(press, false)).is_equal(Vector2i(0, -1))
