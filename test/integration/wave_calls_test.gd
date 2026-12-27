extends GdUnitTestSuite
## The button "next wave now" and the waves that start by themselves (WaveCalls) in the real game.


func before_test() -> void:
	DevTools.force_automated = true
	RunRequest.reset()
	RunRequest.all_toys = true
	RunRequest.forced_seed = 1003
	Save.data = SaveMigrations.defaults()
	Game.chosen_speed = 1


func after_test() -> void:
	Settings.data.auto_start = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	RunRequest.all_toys = false
	Save.data = SaveMigrations.defaults()


func test_the_button_lights_up_in_a_wave_and_pays() -> void:
	var game: Game = await _game()
	assert_bool(game.calls.button.is_visible_in_tree()).is_false()
	game.sim.wave = 6
	game.start_wave()
	await _frames(2)
	assert_bool(game.calls.button.is_visible_in_tree()).is_true()
	assert_bool(game.calls.button.disabled).is_true()
	game.fast_forward(int(TdCall.FROM_SECONDS * 30.0) + 2)
	await _frames(2)
	assert_bool(game.calls.button.disabled).is_false()
	var coins: int = game.sim.coins
	game.calls.button.pressed.emit()
	assert_int(game.sim.coins).is_greater(coins)


func test_a_wave_starts_by_itself_only_when_asked_and_nothing_is_left_to_choose() -> void:
	var game: Game = await _game()
	game.sim.wave = 2
	assert_float(game.calls.seconds_left()).is_equal(0.0)
	Settings.data.auto_start = true
	assert_float(game.calls.seconds_left()).is_equal(0.0)
	while game.sim.brick_picks > 0:
		game.sim.skip_brick()
	assert_float(game.calls.seconds_left()).is_greater(0.0)
	game.calls._process(WaveCalls.AUTO_SECONDS - 1.0)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.BUILD)
	assert_str(game.hud.start_button.text).ends_with("(1)")
	# A touch gives the time back.
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.pressed = true
	game.calls._input(click)
	game.calls._process(1.5)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.BUILD)
	game.calls._process(WaveCalls.AUTO_SECONDS)
	assert_int(game.sim.phase).is_equal(TdSim.Phase.WAVE)


func _game() -> Game:
	var game: Game = auto_free(Game.new())
	add_child(game)
	await _frames(2)
	return game


func _frames(count: int) -> void:
	for frame: int in count:
		await get_tree().process_frame
