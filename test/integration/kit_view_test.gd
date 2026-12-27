extends GdUnitTestSuite
## The page of the kit before the first wave, and the first sight of a pair of toys.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("kit_view")
	DevTools.force_automated = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	RunRequest.reset()
	RunRequest.forced_seed = 20


func after_test() -> void:
	get_tree().paused = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	Save.data = SaveMigrations.defaults()


func _game_with(all: bool) -> GdUnitSceneRunner:
	if all:
		Save.data["unlocked"] = Array(MetaCatalog.ids())
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(4)
	return runner


func test_one_press_takes_the_kit_that_lies_there() -> void:
	var runner: GdUnitSceneRunner = await _game_with(true)
	var game: Game = runner.scene()
	var page: KitPage = game.evening.together.page
	assert_object(page).is_not_null()
	assert_bool(game.is_choosing()).is_true()
	assert_bool(game.build.blocked).is_true()
	page.back_button.pressed.emit()
	await runner.simulate_frames(3)
	assert_object(game.evening.together.page).is_null()
	assert_bool(game.is_choosing()).is_false()
	assert_bool(game.build.blocked).is_false()
	assert_int(TdKit.owned(game.sim).size()).is_equal(KitCatalog.SIZE)
	assert_int(PairBook.last_kit(Save.data).size()).is_equal(KitCatalog.SIZE)
	# It is in the saved run: Continue does not ask again.
	var saved: Dictionary = SimJson.dict_of(MetaProgress.saved_run(Save.data).get("sim"))
	assert_bool(TdKit.is_open(TdSim.from_dict(saved))).is_false()


func test_a_tile_swaps_one_toy_and_five_are_not_enough() -> void:
	var runner: GdUnitSceneRunner = await _game_with(true)
	var game: Game = runner.scene()
	var page: KitPage = game.evening.together.page
	page.builds[KitCatalog.Build.HUNTERS].pressed.emit()
	assert_bool(page.kit().has(ToyCatalog.Toy.FROG)).is_true()
	page.tiles[ToyCatalog.Toy.FROG].pressed.emit()
	assert_bool(page.back_button.disabled).is_true()
	page.close()
	assert_object(game.evening.together.page).is_same(page)
	page.tiles[ToyCatalog.Toy.ROBOT].pressed.emit()
	assert_bool(page.back_button.disabled).is_false()
	page.back_button.pressed.emit()
	await runner.simulate_frames(3)
	assert_bool(game.sim.setup.allows_toy(ToyCatalog.Toy.ROBOT)).is_true()
	assert_bool(game.sim.setup.allows_toy(ToyCatalog.Toy.FROG)).is_false()


func test_the_page_says_what_the_kit_lacks_and_who_answers_whom() -> void:
	var runner: GdUnitSceneRunner = await _game_with(true)
	var game: Game = runner.scene()
	var page: KitPage = game.evening.together.page
	var board: KitBoard = page.find_child("Board", true, false)
	assert_int(board.bugs.size()).is_greater(4)
	assert_str(board.advice()).is_empty()
	page.tiles[ToyCatalog.Toy.SOLDIER].pressed.emit()
	assert_str(board.advice()).contains(tr("TOY_SOLDIER"))
	await runner.simulate_frames(2)


func test_a_young_profile_is_not_asked() -> void:
	var runner: GdUnitSceneRunner = await _game_with(false)
	var game: Game = runner.scene()
	assert_object(game.evening.together.page).is_null()
	assert_bool(game.is_choosing()).is_false()


func test_a_pair_says_its_name_once() -> void:
	var runner: GdUnitSceneRunner = await _game_with(false)
	var game: Game = runner.scene()
	game.start_wave()
	for time: int in 2:
		var at: Vector2 = Vector2(5.5, 6.5)
		game.sim.events.push(TdEvents.Kind.PAIR, float(PairCatalog.Pair.WHIP), at.x, at.y)
		game.sim.events.push(TdEvents.Kind.SPARK, 5.5, 5.5, 5.5, 6.5)
		game.sim.events.push(TdEvents.Kind.POT, 0.0, at.x, at.y, 1.0)
		game._play_events()
		var card: Node = game.hud.get_node_or_null(^"MomentCard")
		assert_bool(card != null).is_equal(time == 0)
		if card != null:
			game.hud.remove_child(card)
			card.queue_free()
	assert_array(PairBook.found(Save.data)).is_equal([PairCatalog.Pair.WHIP] as Array[int])
	await runner.simulate_frames(3)


func test_the_shelf_shows_what_was_found() -> void:
	PairBook.find(Save.data, PairCatalog.Pair.POT)
	var page: PairsPage = auto_free(PairsPage.new())
	add_child(page)
	await await_idle_frame()
	var known: int = 0
	for plate: Node in page.find_children("Pair_*", "", true, false):
		known += int((plate as PairPlate).known)
	assert_int(known).is_equal(1)
