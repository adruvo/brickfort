extends GdUnitTestSuite
## The screens a player meets late: the full shelf, the end of the demo, the achievements,
## a long run's stars and the pause.

var _dir: String
var _host: Control


func before() -> void:
	_dir = create_temp_dir("late_screens")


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


## Every place takes the focus, also what is owned: a pad reads the whole shelf.
func test_a_pad_walks_over_the_whole_shelf() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	var window: Window = get_tree().root
	var shelf: ShelfScreen = ShelfScreen.new()
	window.add_child(shelf)
	for frame: int in 3:
		await await_idle_frame()
	assert_str(shelf.chosen_id()).is_equal(MetaCatalog.ids()[0])
	var seen: Array[String] = [shelf.chosen_id()]
	for way: StringName in [&"ui_right", &"ui_down", &"ui_down"]:
		var press: InputEventAction = InputEventAction.new()
		press.action = way
		press.pressed = true
		shelf.get_viewport().push_input(press)
		await await_idle_frame()
		assert_array(seen).not_contains([shelf.chosen_id()])
		seen.append(shelf.chosen_id())
	shelf.free()


func test_the_end_of_the_demo_shows_the_rooms_it_opens() -> void:
	var upsell: UpsellScreen = UpsellScreen.new()
	_open(upsell)
	await await_idle_frame()
	assert_int(upsell.room_count()).is_equal(RoomCatalog.COUNT - 1)
	assert_str(_texts(upsell)).contains(RoomCatalog.name_key(RoomCatalog.Room.GARDEN))
	upsell.close()


func test_earned_achievements_carry_a_tick() -> void:
	MetaProgress.add_record(Save.data, "waves", 1)
	AchievementBook.collect(Save.data)
	var page: AchievementsScreen = AchievementsScreen.new()
	_open(page)
	await await_idle_frame()
	var earned: Node = page.find_child("Ach_first_wave", true, false)
	assert_object(earned.find_child("Tick", true, false)).is_not_null()
	var open: Node = page.find_child("Ach_garden_win", true, false)
	assert_object(open.find_child("Tick", true, false)).is_null()
	page.close()


## A long run earns more stars than the row shows: the rest stands beside it as a number.
func test_stars_beyond_the_row_are_counted() -> void:
	var book: RunBook = _book(20)
	book.stars = ResultsScreen.STARS_SHOWN + 4
	var results: ResultsScreen = ResultsScreen.create(book, TdSim.new(1))
	_open(results)
	await await_idle_frame()
	var more: Label = results.find_child("MoreStars", true, false)
	assert_str(more.text).is_equal("+4")


func test_pause_says_where_the_run_stands_and_restarts_after_asking() -> void:
	var menu: PauseMenu = PauseMenu.new()
	menu.where = "Garden  -  Step 2  -  Wave 12/20"
	_open(menu)
	await await_idle_frame()
	assert_str(_texts(menu)).contains("Wave 12/20")
	var asked: Array[bool] = []
	menu.restart_requested.connect(func() -> void: asked.append(true))
	var restart: Button = menu.find_child("Restart", true, false)
	restart.pressed.emit()
	await await_idle_frame()
	var dialog: ConfirmDialog = menu.find_child("ConfirmDialog", true, false)
	assert_array(asked).is_empty()
	dialog.confirm_button().pressed.emit()
	assert_array(asked).is_equal([true])
	# A puzzle box has its own retry: no restart in its pause.
	var box: PauseMenu = PauseMenu.new()
	box.keeps_run = false
	_open(box)
	await await_idle_frame()
	assert_object(box.find_child("Restart", true, false)).is_null()
