extends GdUnitTestSuite
## The two cards before a wave in the game scene, and the keepsakes on the room select screen.

const GAME: String = "res://src/game/game.tscn"
const RUN_SEED: int = 20

var _dir: String


func before() -> void:
	_dir = create_temp_dir("evening_view")
	DevTools.force_automated = true
	RunRequest.all_toys = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	RunRequest.reset()


func after_test() -> void:
	get_tree().paused = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	RunRequest.all_toys = false
	Save.data = SaveMigrations.defaults()


## A game before the first wave with a choice, with the cards on the table.
func _at_the_table(runner: GdUnitSceneRunner) -> Game:
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.sim.wave = Evening.CHOICES[0]
	game.sim.cards.lay(game.sim)
	game._check_sticker()
	await runner.simulate_frames(3)
	return game


func test_two_cards_wait_before_the_wave_and_one_is_taken() -> void:
	RunRequest.forced_seed = RUN_SEED
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	var game: Game = await _at_the_table(runner)
	var page: CardsPage = game.evening.page
	assert_object(page).is_not_null()
	assert_bool(game.is_choosing()).is_true()
	assert_bool(game.build.blocked).is_true()
	assert_bool(game.sim.start_wave()).is_false()
	var second: WaveCard = game.sim.cards.table(game.sim)[1]
	page.card(1).pressed.emit()
	await runner.simulate_frames(3)
	assert_object(game.evening.page).is_null()
	assert_bool(game.build.blocked).is_false()
	assert_object(game.sim.plan.evening.card(game.sim.wave)).is_same(second)
	# It is in the saved run: nobody can look at both waves and go back.
	var saved: Dictionary = MetaProgress.saved_run(Save.data)
	var again: TdSim = TdSim.from_dict(SimJson.dict_of(saved["sim"]))
	assert_int(again.plan.evening.picks[Evening.CHOICES[0]]).is_equal(1)
	assert_bool(game.sim.start_wave()).is_true()


func test_the_cards_can_be_pushed_aside_to_see_the_room() -> void:
	RunRequest.forced_seed = RUN_SEED
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	var game: Game = await _at_the_table(runner)
	var page: CardsPage = game.evening.page
	page.turn()
	assert_bool(page.card(0).is_visible_in_tree()).is_false()
	assert_bool(game.build.blocked).is_true()
	# The way back lies on the start button, which waits for the pick.
	var back: Button = page.find_child("Look", false, false)
	var start: Rect2 = game.hud.start_button.get_global_rect()
	assert_bool(back.get_global_rect().grow(1.0).encloses(start)).is_true()
	page.turn()
	assert_bool(page.card(0).is_visible_in_tree()).is_true()
	assert_bool(page.card(0).has_focus()).is_true()


## Two doors: a button beside the start button shuts a hole, by mouse, keys and pad alike.
func test_a_button_shuts_a_hole_and_opens_it_again() -> void:
	RunRequest.forced_seed = RUN_SEED
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	var holes: HoleButton = game.hud.find_child("Holes", true, false)
	assert_bool(holes.is_visible_in_tree()).is_false()
	game.sim.wave = 9
	game.sim.plan.evening._dealt[9] = WaveCard.special(
		CardCatalog.Card.TWO_DOORS, WaveCard.new(), 0
	)
	game.sim.cards.lay(game.sim)
	game.build.update_view()
	await runner.simulate_frames(3)
	assert_bool(holes.is_visible_in_tree()).is_true()
	var doors: EntryLayer = game.room.doors
	for portrait: bool in [false, true]:
		game.hud.layout(portrait)
		for hole: int in [0, 1, -1]:
			UiOverlay.focus(holes)
			await runner.simulate_frames(1)
			runner.simulate_key_pressed(KEY_ENTER)
			await runner.await_input_processed()
			await runner.simulate_frames(3)
			assert_int(game.sim.cards.shut_hole()).is_equal(hole)
			assert_array(doors.shown()).is_equal([0, 1] if hole < 0 else [1 - hole])
			assert_bool(holes.has_focus()).is_true()
			assert_bool(game.hud.start_button.size.x >= 250.0).is_true()
	assert_bool(game.sim.start_wave()).is_true()
	await runner.simulate_frames(3)
	assert_bool(holes.is_visible_in_tree()).is_false()


## Every card in both languages: nothing is cut off, on a wide and on a tall screen.
func test_every_card_has_room_for_its_words() -> void:
	var icons: ToyIcons = auto_free(ToyIcons.new())
	add_child(icons)
	for language: String in ["en", "sk"]:
		Settings.set_language(language)
		for wide: bool in [true, false]:
			for card: int in CardCatalog.COUNT:
				var dealt: WaveCard = WaveCard.special(card, WaveCard.crowd(0, 12), 0)
				dealt.hard = true
				dealt.gift = CardCatalog.Gift.COINS
				var bugs: Array[Vector2i] = [Vector2i(0, 24), Vector2i(1, 12), Vector2i(2, 8)]
				var view: EveningCard = EveningCard.create(dealt, bugs, 180, icons, wide)
				get_tree().root.add_child(view)
				await await_idle_frame()
				var most: Vector2 = EveningCard.LYING if wide else EveningCard.UPRIGHT
				var inside: Control = view.get_child(0)
				var need: Vector2 = inside.get_combined_minimum_size()
				var what: String = "%s %s %s" % [CardCatalog.IDS[card], language, need]
				(
					assert_bool(need.y <= most.y and need.x <= most.x)
					. override_failure_message(what)
					. is_true()
				)
				view.free()


func test_the_first_run_ever_has_a_choice_too() -> void:
	var start: RunStart = RunStart.create(Save.data, true, 0, RUN_SEED)
	assert_int(start.sim.plan.evening.table(Evening.CHOICES[0]).size()).is_equal(2)


func test_a_keepsake_is_taken_along_from_the_room_select() -> void:
	var rooms: RoomSelectScreen = RoomSelectScreen.new()
	get_tree().root.add_child(rooms)
	await await_idle_frame()
	assert_bool(rooms.keepsakes().visible).is_false()
	rooms.free()
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	Save.data["profile"]["wins"] = Road.KEEPSAKE_WINS
	rooms = RoomSelectScreen.new()
	get_tree().root.add_child(rooms)
	await await_idle_frame()
	var row: KeepsakeRow = rooms.keepsakes()
	assert_bool(row.visible).is_true()
	assert_bool(row.place_of(KeepsakeCatalog.Keepsake.KEY).visible).is_true()
	assert_bool(row.place_of(KeepsakeCatalog.Keepsake.LIST).visible).is_false()
	row.place_of(KeepsakeCatalog.Keepsake.KEY).pressed.emit()
	assert_int(row.keepsake).is_equal(KeepsakeCatalog.Keepsake.KEY)
	rooms.free()
	RunRequest.keepsake = KeepsakeCatalog.Keepsake.KEY
	var start: RunStart = RunStart.create(Save.data, true, 0, 5)
	assert_int(start.sim.setup.keepsake).is_equal(KeepsakeCatalog.Keepsake.KEY)
	# One that was not found yet stays where it is.
	RunRequest.keepsake = KeepsakeCatalog.Keepsake.MARBLE
	start = RunStart.create(Save.data, true, 0, 5)
	assert_int(start.sim.setup.keepsake).is_equal(KeepsakeCatalog.NONE)
