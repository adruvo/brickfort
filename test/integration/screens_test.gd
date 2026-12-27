extends GdUnitTestSuite
## The screens around a run: toy shelf, sticker picker, results, the full game screen.

var _dir: String
var _host: Control


func before() -> void:
	_dir = create_temp_dir("screens")


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	_host = auto_free(Control.new())
	add_child(_host)


func after() -> void:
	Settings.set_reduced_motion(false)
	Save.data = SaveMigrations.defaults()


func _open(screen: Control) -> void:
	var content: Control = Control.new()
	_host.add_child(content)
	UiOverlay.open(content, screen, _host)


func test_shelf_sells_what_the_stars_reach_and_saves() -> void:
	Save.data["profile"]["stars"] = 5
	var shelf: ShelfScreen = ShelfScreen.new()
	_open(shelf)
	await await_idle_frame()
	assert_bool(shelf.buy_button("stud_coin").disabled).is_false()
	assert_bool(shelf.buy_button("toy_robot").disabled).is_true()
	shelf.buy_button("stud_coin").pressed.emit()
	await await_idle_frame()
	assert_bool(MetaProgress.is_unlocked(Save.data, "stud_coin")).is_true()
	assert_int(MetaProgress.stars(Save.data)).is_equal(2)
	assert_bool(shelf.buy_button("stud_coin").disabled).is_true()
	assert_str(shelf.buy_button("stud_coin").text).is_equal("Unlocked")
	shelf.close()


func test_shelf_marks_full_game_items_by_ownership() -> void:
	Save.data["profile"]["stars"] = 50
	var shelf: ShelfScreen = ShelfScreen.new()
	_open(shelf)
	await await_idle_frame()
	var sheet: Button = shelf.buy_button("stickers_b")
	if Platform.entitlements.is_full_game():
		assert_bool(sheet.disabled).is_false()
	else:
		assert_str(sheet.text).is_equal("Full game")
	# Toys come after the runs and are never for sale.
	assert_bool(shelf.buy_button("toy_plane").disabled).is_true()
	shelf.close()


func test_sticker_picker_reports_the_choice_and_closes() -> void:
	var offer: Array[int] = [
		StickerCatalog.Sticker.GOLD_STAR,
		StickerCatalog.Sticker.BAND_AID,
		StickerCatalog.Sticker.SPARE_BRICKS,
	]
	var picker: StickerPicker = StickerPicker.create(offer)
	_open(picker)
	await await_idle_frame()
	var chosen: Array[int] = []
	picker.picked.connect(func(index: int) -> void: chosen.append(index))
	picker.button(2).pressed.emit()
	assert_array(chosen).is_equal([2])
	assert_bool(picker.is_queued_for_deletion()).is_true()


func _book(waves: int) -> RunBook:
	var book: RunBook = RunBook.new()
	book.waves = waves
	book.score = waves * 100 + 21
	book.stars = 3
	return book


func _texts(screen: Node) -> String:
	var texts: PackedStringArray = PackedStringArray()
	for label: Node in screen.find_children("*", "Label", true, false):
		var line: Label = label
		texts.append(line.text)
	return "\n".join(texts)


func test_results_show_the_run_and_offer_another() -> void:
	var book: RunBook = _book(4)
	Save.data["profile"]["best_wave"] = 4
	Save.data["rooms"] = {"bedroom": {"best_wave": 4, "wins": 0, "rung": -1}}
	var results: ResultsScreen = ResultsScreen.create(book, TdSim.new(1))
	_open(results)
	await await_idle_frame()
	var pressed: Array[String] = []
	results.again_pressed.connect(func() -> void: pressed.append("again"))
	results.menu_pressed.connect(func() -> void: pressed.append("menu"))
	results.again_button().pressed.emit()
	results.menu_button().pressed.emit()
	assert_array(pressed).is_equal(["again", "menu"])
	# The next goal is the same room again, so one big button is enough.
	assert_bool(results.next_button().visible).is_false()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(results.again_button())


## Who lost a room gets that room again on the big button, not a goal somewhere else.
func test_a_lost_room_offers_the_rematch_first() -> void:
	Save.data["profile"]["best_wave"] = 20
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	Save.data["puzzles"] = {"long_way": 2}
	var results: ResultsScreen = ResultsScreen.create(_book(4), TdSim.new(1))
	_open(results)
	await await_idle_frame()
	assert_bool(results.next_button().visible).is_false()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(results.again_button())


func test_results_lead_to_the_next_goal() -> void:
	Save.data["profile"]["best_wave"] = 20
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	Save.data["puzzles"] = {"long_way": 2}
	var book: RunBook = _book(20)
	book.won = true
	book.news.append({"key": "RESULT_NEXT_STEP", "values": {"step": 1}})
	book.achievements.append("first_win")
	var results: ResultsScreen = ResultsScreen.create(book, TdSim.new(1))
	_open(results)
	await await_idle_frame()
	var steps: Array[NextStep] = []
	results.next_pressed.connect(func(step: NextStep) -> void: steps.append(step))
	results.next_button().pressed.emit()
	assert_int(steps.size()).is_equal(1)
	assert_int(steps[0].kind).is_not_equal(NextStep.Kind.FIRST_RUN)
	assert_str(_texts(results)).contains("Step 1 of the difficulty ladder is open.")
	assert_object(results.find_child("Earned_first_win", true, false)).is_not_null()


func test_daily_results_list_the_local_leaderboard() -> void:
	var book: RunBook = _book(3)
	book.daily_key = "2026-12-12"
	book.board = GameConfig.daily_board(book.daily_key)
	Platform.backend.submit_score(book.board, 321)
	var results: ResultsScreen = ResultsScreen.create(book, TdSim.new(1))
	_open(results)
	await await_idle_frame()
	Platform.backend.tick()
	await await_idle_frame()
	assert_str(_texts(results)).contains("2026-12-12")
	assert_str(_texts(results)).contains("321")


func test_endless_results_show_the_own_best_list() -> void:
	MetaProgress.record_endless(Save.data, 0, 9, 950, "2026-12-01")
	MetaProgress.record_endless(Save.data, 0, 11, 1180, "2026-12-02")
	var book: RunBook = _book(9)
	book.endless = true
	book.place = 2
	book.board = GameConfig.endless_board(0)
	var results: ResultsScreen = ResultsScreen.create(book, TdSim.new(1))
	_open(results)
	await await_idle_frame()
	assert_str(_texts(results)).contains("1. wave 11 - 1180")
	assert_str(_texts(results)).contains("2. wave 9 - 950  <")
	var goal: Node = results.find_child("Goal", true, false)
	assert_object(goal).is_not_null()
	assert_str(_texts(results)).contains(tr("RESULT_ENDLESS_BEAT").format({"wave": 11}))
	assert_object(results.find_child("Try", true, false)).is_not_null()


func test_the_puzzle_page_shows_the_next_box_and_why_others_are_wrapped() -> void:
	MetaProgress.record_puzzle(Save.data, PuzzleCatalog.ids()[0], false)
	var page: PuzzleScreen = PuzzleScreen.new()
	_open(page)
	await await_idle_frame()
	assert_int(page.card.index).is_equal(1)
	assert_str(_texts(page.card)).contains(tr("PUZZLE_NOW"))
	assert_str(_texts(page.card)).contains(tr(PuzzleCatalog.puzzle(1).text_key()))
	var chosen: Array[int] = []
	page.chosen.connect(func(index: int) -> void: chosen.append(index))
	page.card.play_button.pressed.emit()
	assert_array(chosen).is_equal([1])
	# A wrapped box names the two that open it and cannot be played.
	page.tile(8).focus_entered.emit()
	assert_int(page.card.index).is_equal(8)
	for before: int in [6, 7]:
		assert_str(_texts(page.card)).contains(tr(PuzzleCatalog.puzzle(before).name_key()))
	assert_bool(page.card.play_button.visible).is_false()
	page.close()


## The card of the box pushed the page and its back button over the edge of a 16:9 screen.
func test_the_puzzle_page_fits_every_box() -> void:
	var before: Vector2i = get_tree().root.size
	get_tree().root.size = Vector2i(1280, 720)
	for language: String in ["en", "sk"]:
		Settings.set_language(language)
		var page: PuzzleScreen = PuzzleScreen.new()
		_open(page)
		for index: int in PuzzleCatalog.count():
			page.tile(index).open = true
			page.tile(index).focus_entered.emit()
			await await_idle_frame()
			await await_idle_frame()
			var end: float = page.back_button.get_global_rect().end.y
			assert_float(end).is_less_equal(page.get_viewport_rect().size.y)
		page.close()
		await await_idle_frame()
	get_tree().root.size = before


func test_puzzle_screen_opens_boxes_in_order() -> void:
	var page: PuzzleScreen = PuzzleScreen.new()
	_open(page)
	await await_idle_frame()
	var chosen: Array[int] = []
	page.chosen.connect(func(index: int) -> void: chosen.append(index))
	assert_object(get_viewport().gui_get_focus_owner()).is_same(page.tile(0))
	page.tile(0).pressed.emit()
	page.tile(9).pressed.emit()
	assert_array(chosen).is_equal([0])
	assert_bool(page.tile(9).open).is_false()
	page.close()


func test_solved_box_leads_to_the_next_one() -> void:
	MetaProgress.record_puzzle(Save.data, "long_way", false)
	var done: PuzzleDoneScreen = PuzzleDoneScreen.create(0, 2, false, ["puzzle_1"])
	_open(done)
	await await_idle_frame()
	var chosen: Array[int] = []
	done.next_pressed.connect(func(index: int) -> void: chosen.append(index))
	done.next_button().pressed.emit()
	assert_array(chosen).is_equal([1])


func test_challenges_show_the_rules_of_the_week() -> void:
	var page: ChallengesScreen = ChallengesScreen.new()
	_open(page)
	await await_idle_frame()
	var week: String = MetaProgress.week_key(int(Time.get_unix_time_from_system()))
	for twist: int in TwistCatalog.for_week(week):
		assert_object(page.find_child("Twist%d" % twist, true, false)).is_not_null()
	var modes: Array[int] = []
	page.chosen.connect(func(mode: RunRequest.Mode) -> void: modes.append(mode))
	page.daily_button.pressed.emit()
	assert_array(modes).is_equal([RunRequest.Mode.DAILY])
	page.close()


func test_achievements_page_lists_all_with_progress() -> void:
	MetaProgress.add_record(Save.data, "pops", 400)
	var page: AchievementsScreen = AchievementsScreen.new()
	_open(page)
	await await_idle_frame()
	for id: String in AchievementCatalog.ids():
		assert_object(page.find_child("Ach_%s" % id, true, false)).is_not_null()
	assert_str(_texts(page)).contains("400/1000")
	page.close()


func test_room_select_offers_the_endless_run_after_the_third_win() -> void:
	Save.data["rooms"] = {"bedroom": {"best_wave": 12, "wins": 0, "rung": -1}}
	var rooms: RoomSelectScreen = RoomSelectScreen.new()
	_open(rooms)
	await await_idle_frame()
	rooms.endless_button().pressed.emit()
	assert_bool(rooms.endless).is_false()
	if not Platform.entitlements.is_full_game():
		return
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 3, "rung": 0}}
	Save.data["profile"]["wins"] = Road.LADDER_WINS - 1
	rooms.endless_button().pressed.emit()
	assert_bool(rooms.endless).is_false()
	Save.data["profile"]["wins"] = Road.LADDER_WINS
	rooms.endless_button().pressed.emit()
	assert_bool(rooms.endless).is_true()
	rooms.close()


func test_room_cards_stand_in_the_middle_with_the_same_margin_on_both_sides() -> void:
	var window: Window = get_tree().root
	var before: Vector2i = window.content_scale_size
	for base: Vector2i in [ScreenFit.LANDSCAPE, ScreenFit.PORTRAIT]:
		window.content_scale_size = base
		var rooms: RoomSelectScreen = RoomSelectScreen.new()
		window.add_child(rooms)
		for frame: int in 3:
			await await_idle_frame()
		var panel: Control = rooms.content().get_child(0)
		var right: float = rooms.get_viewport_rect().size.x - panel.get_global_rect().end.x
		assert_float(panel.global_position.x).is_greater_equal(27.0)
		assert_float(right).is_equal_approx(panel.global_position.x, 2.0)
		rooms.free()
	window.content_scale_size = before


func test_full_game_screen_closes_and_never_charges_by_itself() -> void:
	var upsell: UpsellScreen = UpsellScreen.new()
	_open(upsell)
	await await_idle_frame()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(upsell.buy_button())
	var closed: Array[bool] = []
	upsell.closed.connect(func() -> void: closed.append(true))
	upsell.buy_button().pressed.emit()
	assert_bool(upsell.is_queued_for_deletion()).is_false()
	upsell.close()
	assert_array(closed).is_equal([true])


func test_upsell_on_a_phone_shows_the_price_sells_and_restores() -> void:
	var old_iap: IapBackend = Platform.iap
	var old_rights: Entitlements = Platform.entitlements
	var play: FakePlayBilling = FakePlayBilling.new()
	play.catalog[GameConfig.FULL_UNLOCK_PRODUCT] = "4,99 EUR"
	var iap: PlayBillingIap = PlayBillingIap.new(
		play,
		PackedStringArray([GameConfig.FULL_UNLOCK_PRODUCT]),
		create_temp_dir("upsell").path_join("purchases.cfg")
	)
	Platform.iap = iap
	Platform.entitlements = Entitlements.new(
		Platform.backend,
		iap,
		Entitlements.Model.FREE_WITH_UNLOCK,
		false,
		GameConfig.DLC_APP_IDS,
		GameConfig.FULL_UNLOCK_PRODUCT
	)
	Platform.entitlements.changed.connect(Events.entitlements_changed.emit)
	iap.start()
	play.pump()
	var upsell: UpsellScreen = UpsellScreen.new()
	_open(upsell)
	await await_idle_frame()
	assert_str(upsell.buy_button().text).contains("4,99 EUR")
	upsell.restore_button().pressed.emit()
	assert_bool(upsell.buy_button().disabled).is_true()
	play.pump()
	assert_str(upsell.note_text()).is_equal("UPSELL_NOTHING")
	upsell.buy_button().pressed.emit()
	play.finish_sheet(GameConfig.FULL_UNLOCK_PRODUCT, PlayBillingIap.STATE_PENDING)
	assert_str(upsell.note_text()).is_equal("UPSELL_PENDING")
	assert_bool(upsell.buy_button().disabled).is_false()
	play.purchases.clear()
	iap.refresh()
	play.pump()
	upsell.buy_button().pressed.emit()
	play.close_sheet()
	assert_str(upsell.note_text()).is_equal("UPSELL_FAILED")
	assert_bool(upsell.is_queued_for_deletion()).is_false()
	upsell.buy_button().pressed.emit()
	play.finish_sheet(GameConfig.FULL_UNLOCK_PRODUCT, PlayBillingIap.STATE_PURCHASED)
	assert_bool(Platform.entitlements.is_full_game()).is_true()
	assert_bool(upsell.is_queued_for_deletion()).is_true()
	Platform.iap = old_iap
	Platform.entitlements = old_rights


func test_settings_on_a_phone_have_vibration_and_no_key_bindings() -> void:
	Mobile.pretend_phone(true)
	var scene: PackedScene = load("res://src/ui/settings/settings_screen.tscn")
	var screen: SettingsScreen = scene.instantiate()
	_open(screen)
	await await_idle_frame()
	Mobile.pretend_phone(false)
	var texts: PackedStringArray = PackedStringArray()
	for node: Node in screen.find_children("*", "Label", true, false):
		var label: Label = node
		texts.append(label.text)
	assert_array(texts).contains(
		["SETTINGS_HAPTICS", "SETTINGS_BATTERY", "SETTINGS_FLASHES", "CREDITS_TITLE"]
	)
	assert_array(texts).not_contains(["SETTINGS_CONTROLS", "SETTINGS_WINDOW_MODE"])
	var credits: Button = screen.find_child("Credits", true, false)
	credits.pressed.emit()
	await await_idle_frame()
	assert_object(screen.find_child("CreditsScreen", true, false)).is_not_null()
	screen.close()


func test_room_select_shows_progress_and_starts_the_chosen_step() -> void:
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 3, "rung": 1}}
	Save.data["profile"]["wins"] = 3
	var screen: RoomSelectScreen = RoomSelectScreen.new()
	_open(screen)
	await await_idle_frame()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(screen.start_button())
	var picked: Array[Vector2i] = []
	screen.chosen.connect(func(room: int, rung: int) -> void: picked.append(Vector2i(room, rung)))
	for press: int in 5:
		screen.harder_button().pressed.emit()
	# Step 1 was won, so step 2 is the highest one, however often the button is pressed.
	assert_int(screen.rung).is_equal(2)
	screen.easier_button().pressed.emit()
	assert_int(screen.rung).is_equal(1)
	if Platform.entitlements.is_full_game():
		screen.card(RoomCatalog.Room.KITCHEN).pressed.emit()
		assert_int(screen.room).is_equal(RoomCatalog.Room.KITCHEN)
		assert_int(screen.rung).is_equal(0)
		screen.start_button().pressed.emit()
		assert_array(picked).is_equal([Vector2i(1, 0)])
	else:
		screen.start_button().pressed.emit()
		assert_array(picked).is_equal([Vector2i(0, 1)])


func test_room_select_keeps_the_kitchen_shut_until_it_is_earned() -> void:
	var screen: RoomSelectScreen = RoomSelectScreen.new()
	_open(screen)
	await await_idle_frame()
	screen.card(RoomCatalog.Room.KITCHEN).pressed.emit()
	assert_int(screen.room).is_equal(RoomCatalog.Room.BEDROOM)
	assert_bool(screen.harder_button().disabled).is_true()
	var closed: Array[bool] = []
	screen.closed.connect(func() -> void: closed.append(true))
	screen.close()
	assert_array(closed).is_equal([true])


func test_statistics_list_the_strongest_toy_first_and_survive_an_empty_run() -> void:
	var stats: RunStats = RunStats.new()
	for toy: int in [ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.JACK, ToyCatalog.Toy.SOLDIER]:
		stats.source = stats.add_row(toy)
		stats.count_damage(1200.0 if toy == ToyCatalog.Toy.JACK else 400.0)
	var screen: StatsScreen = StatsScreen.create(stats)
	_open(screen)
	await await_idle_frame()
	assert_int(screen.row_count()).is_equal(2)
	var texts: PackedStringArray = PackedStringArray()
	for node: Node in screen.find_children("*", "Label", true, false):
		var label: Label = node
		texts.append(label.text)
	assert_array(texts).contains(["1 200  (60%)", "800  (40%)"])
	screen.close()
	var empty: StatsScreen = StatsScreen.create(RunStats.new())
	_open(empty)
	await await_idle_frame()
	assert_int(empty.row_count()).is_equal(1)
	empty.close()


func test_statistics_of_every_toy_fit_on_a_wide_and_on_a_tall_screen() -> void:
	var window: Window = get_tree().root
	var before: Vector2i = window.content_scale_size
	for base: Vector2i in [ScreenFit.LANDSCAPE, ScreenFit.PORTRAIT]:
		window.content_scale_size = base
		var stats: RunStats = RunStats.new()
		for toy: int in ToyCatalog.COUNT:
			stats.add_row(toy)
		var screen: StatsScreen = StatsScreen.create(stats)
		window.add_child(screen)
		await await_idle_frame()
		await await_idle_frame()
		var back: Button = screen.find_child("Back", true, false)
		assert_float(back.get_global_rect().end.y).is_less(screen.get_viewport_rect().size.y)
		screen.free()
	window.content_scale_size = before


func test_results_of_the_best_run_fit_a_landscape_screen() -> void:
	Save.data["profile"]["best_wave"] = 20
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	var book: RunBook = _book(20)
	book.won = true
	for key: String in ["RESULT_ROOM", "RESULT_ENDLESS", "RESULT_ROOM"]:
		book.news.append({"key": key, "values": {}})
	book.achievements = AchievementCatalog.ids().slice(0, 9)
	var results: ResultsScreen = ResultsScreen.create(book, TdSim.new(1))
	_open(results)
	for frame: int in 3:
		await await_idle_frame()
	var bottom: float = results.menu_button().get_global_rect().end.y
	var top: float = results.next_button().get_global_rect().position.y
	assert_float(bottom - top).is_greater(0.0)
	var panel: Control = results.find_child("Panel", true, false)
	assert_float(panel.size.y).is_less(1060.0)
	var more: Label = results.find_child("MoreEarned", true, false)
	assert_str(more.text).is_equal("+4")
	assert_int(more.get_line_count()).is_equal(1)


## Five small buttons once cut their own texts in the free version.
func test_the_small_result_buttons_show_their_whole_text() -> void:
	var old_rights: Entitlements = Platform.entitlements
	var old_locale: String = TranslationServer.get_locale()
	# After a win another goal is the big button, so "Play again" is one of the small ones.
	Save.data["profile"]["best_wave"] = 20
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
	var most: int = 0
	for model: Entitlements.Model in [
		Entitlements.Model.PREMIUM, Entitlements.Model.FREE_WITH_UNLOCK
	]:
		Platform.entitlements = Entitlements.new(
			Platform.backend,
			Platform.iap,
			model,
			false,
			GameConfig.DLC_APP_IDS,
			GameConfig.FULL_UNLOCK_PRODUCT
		)
		for locale: String in ["en", "sk"]:
			TranslationServer.set_locale(locale)
			var results: ResultsScreen = ResultsScreen.create(_book(20), TdSim.new(1))
			_open(results)
			for frame: int in 3:
				await await_idle_frame()
			var seen: int = 0
			for id: String in ["Again", "Stats", "Shelf", "FullGame", "ToMenu"]:
				var button: Button = results.find_child(id, true, false)
				if button == null or not button.is_visible_in_tree():
					continue
				seen += 1
				button.clip_text = false
				(
					assert_float(button.get_minimum_size().x)
					. override_failure_message("%s is cut in %s" % [id, locale])
					. is_less_equal(button.size.x)
				)
			most = maxi(most, seen)
			results.free()
	assert_int(most).is_equal(5)
	TranslationServer.set_locale(old_locale)
	Platform.entitlements = old_rights


func test_forty_lids_scroll_and_the_back_button_stays_on_the_screen() -> void:
	var window: Window = get_tree().root
	var before: Vector2i = window.content_scale_size
	for id: String in PuzzleCatalog.ids().slice(0, 37):
		MetaProgress.record_puzzle(Save.data, id, false)
	for base: Vector2i in [ScreenFit.LANDSCAPE, ScreenFit.PORTRAIT]:
		window.content_scale_size = base
		var page: PuzzleScreen = PuzzleScreen.new()
		window.add_child(page)
		for frame: int in 4:
			await await_idle_frame()
		var screen: Rect2 = page.get_viewport_rect()
		assert_bool(screen.encloses(page.back_button.get_global_rect())).is_true()
		# The next box is far down: the list is already there.
		assert_bool(screen.encloses(page.tile(37).get_global_rect())).is_true()
		assert_bool(page.tile(37).has_focus()).is_true()
		page.free()
	window.content_scale_size = before


func test_credits_keep_license_paragraphs_but_not_their_line_breaks() -> void:
	assert_str(CreditsScreen.paragraphs("one\ntwo\n\nthree\nfour")).is_equal(
		"one two\n\nthree four"
	)
