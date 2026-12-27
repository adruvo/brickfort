extends GdUnitTestSuite
## What a player sees of the road: the toy after a run, the deeds on the page of the rooms, the
## badge, the chalk and the warning in the run, and the quiet goals of the menu.

const GAME: String = "res://src/game/game.tscn"
const BEDROOM: int = RoomCatalog.Room.BEDROOM
const ISLANDS: int = DeedCatalog.Deed.ISLANDS

var _dir: String
var _host: Control


func before() -> void:
	_dir = create_temp_dir("road_view")
	DevTools.force_automated = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	RunRequest.reset()
	RunRequest.forced_seed = 1003
	_host = auto_free(Control.new())
	add_child(_host)


func after_test() -> void:
	get_tree().paused = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	Settings.set_reduced_motion(false)
	Save.data = SaveMigrations.defaults()


func _open(screen: Control) -> void:
	var content: Control = Control.new()
	_host.add_child(content)
	UiOverlay.open(content, screen, _host)
	await await_idle_frame()


func test_one_of_two_toys_is_taken_and_the_page_closes() -> void:
	ToyGifts.earn(Save.data, 9, true)
	var offer: Array[int] = ToyGifts.offer(Save.data, true)
	var page: ToyGiftPage = ToyGiftPage.create(null)
	await _open(page)
	assert_int(page.cards.size()).is_equal(2)
	assert_bool(page.cards[0].has_focus()).is_true()
	var closed: Array[bool] = []
	page.closed.connect(func() -> void: closed.append(true))
	page.cards[1].pressed.emit()
	assert_bool(MetaProgress.is_unlocked(Save.data, MetaCatalog.unlock_of_toy(offer[1]))).is_true()
	assert_int(ToyGifts.waiting(Save.data, true)).is_equal(0)
	assert_array(closed).is_equal([true])


func test_a_gift_left_on_the_table_waits() -> void:
	ToyGifts.earn(Save.data, 9, true)
	MetaProgress.record_run(Save.data, 9, false, 0, 10)
	Save.data["profile"]["stars"] = 0
	var page: ToyGiftPage = ToyGiftPage.create(null)
	await _open(page)
	page.close()
	assert_int(ToyGifts.waiting(Save.data, true)).is_equal(1)
	assert_int(NextStep.of(Save.data, true).kind).is_equal(NextStep.Kind.GIFT)


func test_a_deed_is_picked_and_put_back() -> void:
	var row: DeedRow = DeedRow.new()
	_host.add_child(row)
	row.refresh(Save.data, BEDROOM, true, true)
	assert_bool(row.visible).is_false()
	MetaProgress.record_run(Save.data, 20, true, 5, 10, BEDROOM, 0)
	row.refresh(Save.data, BEDROOM, true, true)
	assert_bool(row.visible).is_true()
	row.place_of(2).pressed.emit()
	assert_int(row.deed).is_equal(ISLANDS)
	row.place_of(2).pressed.emit()
	assert_int(row.deed).is_equal(DeedCatalog.NONE)
	row.place_of(1).pressed.emit()
	row.refresh(Save.data, RoomCatalog.Room.KITCHEN, true, true)
	assert_int(row.deed).is_equal(DeedCatalog.NONE)


func test_a_run_with_a_promise_shows_it_and_warns_once() -> void:
	MetaProgress.record_run(Save.data, 20, true, 5, 10, BEDROOM, 0)
	MetaProgress.record_run(Save.data, 20, true, 5, 10, RoomCatalog.Room.KITCHEN, 0)
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.deed = DeedCatalog.Deed.PANTRY
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	assert_bool(game.deed.badge.visible).is_true()
	assert_object(game.room.find_child("DeedPlaces", true, false)).is_not_null()
	assert_str(DeedPlay.words(game.sim, tr)).contains(tr("DEED_PANTRY"))
	assert_bool(game.deed.warns()).is_false()
	game.sim.grid.place([Vector2i(8, 3)], 0, -1, 0)
	assert_bool(game.deed.warns()).is_true()
	assert_bool(game.deed.warns()).is_false()


func test_a_run_without_a_promise_has_no_badge() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	assert_bool(game.deed.badge.visible).is_false()
	assert_str(DeedPlay.words(game.sim, tr)).is_empty()
	assert_bool(game.deed.warns()).is_false()


func test_the_quiet_goals_wait_for_the_first_run() -> void:
	var lines: GoalLines = GoalLines.new()
	_host.add_child(lines)
	lines.refresh(Save.data, true, false)
	assert_bool(lines.visible).is_false()
	lines.refresh(Save.data, true, true)
	assert_bool(lines.visible).is_true()
	assert_str(lines.evening_text()).contains(tr("ROOM_KITCHEN_NAME"))
	assert_str(lines.month_text()).is_not_empty()
	lines.refresh(Save.data, false, true)
	assert_bool(lines.visible).is_false()
