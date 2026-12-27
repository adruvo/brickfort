extends GdUnitTestSuite
## The long night in the game scene: a room is held, toys are packed, the next room is saved.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("night_view")
	DevTools.force_automated = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	MetaProgress.record_run(Save.data, 20, true, 20, 100, RoomCatalog.Room.GARDEN, 0)
	RunRequest.reset()


func after_test() -> void:
	get_tree().paused = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	Save.data = SaveMigrations.defaults()


func test_a_held_room_leads_to_the_suitcase_and_the_next_room() -> void:
	RunRequest.mode = RunRequest.Mode.NIGHT
	RunRequest.forced_seed = 77
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	assert_str(game.where_line()).contains("Night 1, room 1/5")
	assert_str(game.where_line()).contains("/%d" % NightCatalog.WAVES)
	game.sim.choose_sticker(0)
	game.sim.coins = 2000
	TdBot.new(5, TdBot.Style.MAZER).play_build(game.sim)
	assert_int(game.sim.combat.towers.size()).is_greater(NightCatalog.PACK)
	NightPlay.save_next(game.sim, NightRun.by_worth(game.sim))
	NightPlay.stairs(game)
	await runner.simulate_frames(3)
	var stairs: NightStairsScreen = game.find_children("*", "NightStairsScreen", true, false)[0]
	var doors: Array[int] = NightRun.doors(game.sim)
	assert_int(stairs.doors.size()).is_equal(2)
	assert_int(stairs.things.size()).is_equal(StairsCatalog.OFFER)
	stairs.doors[1].pressed.emit()
	stairs.things[1].pressed.emit()
	stairs.close()
	await runner.simulate_frames(3)
	var page: NightPackScreen = game.find_children("*", "NightPackScreen", true, false)[0]
	assert_int(page.chosen().size()).is_equal(NightCatalog.PACK)
	# A full suitcase takes no fifth toy, one that is put back makes room.
	page.cards[NightCatalog.PACK].pressed.emit()
	assert_int(page.chosen().size()).is_equal(NightCatalog.PACK)
	page.cards[0].pressed.emit()
	page.cards[NightCatalog.PACK].pressed.emit()
	assert_bool(page.chosen().has(page.cards[NightCatalog.PACK].tower)).is_true()
	NightPlay.save_next(game.sim, page.chosen(), 1)
	var saved: Dictionary = MetaProgress.saved_run(Save.data)
	var next: TdSim = TdSim.from_dict(SimJson.dict_of(saved["sim"]))
	assert_int(NightRun.plan_of(next).leg).is_equal(1)
	assert_int(next.room).is_equal(doors[1])
	assert_int(next.suitcase.toys.size()).is_equal(NightCatalog.PACK)


func test_the_card_on_the_challenges_page_opens_with_the_garden() -> void:
	for open: bool in [false, true]:
		if not open:
			Save.data = SaveMigrations.defaults()
		else:
			MetaProgress.record_run(Save.data, 20, true, 20, 100, RoomCatalog.Room.GARDEN, 0)
		var page: ChallengesScreen = auto_free(ChallengesScreen.new())
		add_child(page)
		await get_tree().process_frame
		assert_bool(page.night_button.disabled).is_equal(not open)


func test_a_door_with_many_words_grows_with_them() -> void:
	var words: String = "Every 8th bug is a golden champion and takes twice as long. "
	var one: StairsChoice = StairsChoice.create(null, "Door", PackedStringArray(["A plain rug."]))
	var many: StairsChoice = StairsChoice.create(null, "Door", PackedStringArray([words.repeat(5)]))
	var row: HBoxContainer = auto_free(HBoxContainer.new())
	row.size = Vector2(1100.0, 100.0)
	add_child(row)
	for choice: StairsChoice in [one, many]:
		choice.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(choice)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_float(one.size.y).is_equal(StairsChoice.TALL)
	assert_float(many.size.y).is_greater(StairsChoice.TALL)
	var inner: Control = many.get_child(0)
	assert_float(inner.get_combined_minimum_size().y).is_less_equal(many.size.y)


func test_who_walks_over_the_bricks_has_a_pale_line() -> void:
	var above: ShaderMaterial = GameMaterials.bug(false, true)
	var line: ShaderMaterial = above.next_pass
	assert_object(line).is_not_same(GameMaterials.bug().next_pass)
	assert_object(line.get_shader_parameter("ink")).is_equal(GameMaterials.PALE_LINE)
