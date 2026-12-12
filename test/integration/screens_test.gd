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
	assert_str(SceneRouter.toast_text()).is_equal("TOAST_UNLOCKED")
	shelf.close()


func test_shelf_marks_full_game_items_by_ownership() -> void:
	Save.data["profile"]["stars"] = 50
	var shelf: ShelfScreen = ShelfScreen.new()
	_open(shelf)
	await await_idle_frame()
	var plane: Button = shelf.buy_button("toy_plane")
	if Platform.entitlements.is_full_game():
		assert_bool(plane.disabled).is_false()
	else:
		assert_str(plane.text).is_equal("Full game")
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


func test_results_show_the_run_and_offer_another() -> void:
	Save.data["profile"]["stars"] = 7
	var results: ResultsScreen = ResultsScreen.create(true, 20, 2540, 9, "")
	_open(results)
	await await_idle_frame()
	var pressed: Array[String] = []
	results.again_pressed.connect(func() -> void: pressed.append("again"))
	results.menu_pressed.connect(func() -> void: pressed.append("menu"))
	results.again_button().pressed.emit()
	results.menu_button().pressed.emit()
	assert_array(pressed).is_equal(["again", "menu"])
	assert_object(get_viewport().gui_get_focus_owner()).is_same(results.again_button())


func test_daily_results_list_the_local_leaderboard() -> void:
	Platform.backend.submit_score(GameConfig.LEADERBOARD_DAILY, 321)
	var results: ResultsScreen = ResultsScreen.create(false, 4, 321, 2, "2026-12-12")
	_open(results)
	await await_idle_frame()
	Platform.backend.tick()
	await await_idle_frame()
	var texts: Array[String] = []
	for label: Node in results.find_children("*", "Label", true, false):
		var line: Label = label
		texts.append(line.text)
	assert_bool(texts.any(func(text: String) -> bool: return text.contains("2026-12-12"))).is_true()
	assert_bool(texts.any(func(text: String) -> bool: return text.contains("321"))).is_true()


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
