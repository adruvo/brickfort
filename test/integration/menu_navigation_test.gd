extends GdUnitTestSuite
## Walks the real main menu scene with simulated keyboard and gamepad input.

const MENU: String = "res://src/ui/main_menu/main_menu.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("menu_navigation")


func before_test() -> void:
	var settings_path: String = _dir.path_join("settings.cfg")
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(settings_path)
	Settings.use_path(settings_path)
	Settings.set_language("en")
	Settings.set_reduced_motion(true)
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)


func after() -> void:
	Settings.set_reduced_motion(false)
	InputHints.set_device(InputGlyphs.Device.KEYBOARD)


func _focused() -> String:
	var owner_control: Control = get_viewport().gui_get_focus_owner()
	return String(owner_control.name) if owner_control != null else ""


func _key(runner: GdUnitSceneRunner, key: Key) -> void:
	runner.simulate_key_pressed(key)
	await runner.await_input_processed()
	await runner.simulate_frames(2)


func _pad(runner: GdUnitSceneRunner, button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventJoypadButton = InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await runner.await_input_processed()
	await runner.simulate_frames(2)


## The gear sits in the row above the big card.
func _to_settings(runner: GdUnitSceneRunner) -> void:
	var gear: Button = runner.find_child("Settings")
	gear.grab_focus()
	await runner.simulate_frames(1)


func test_the_next_goal_is_focused_first() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	assert_str(_focused()).is_equal("Next")
	var card: NextCard = runner.find_child("Next")
	assert_str(card.goal_text()).is_equal(tr("NEXT_FIRST_RUN"))


func test_keyboard_reaches_every_tile_and_the_icon_row() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var seen: Dictionary[String, bool] = {}
	for key: Key in [KEY_DOWN, KEY_RIGHT, KEY_RIGHT, KEY_RIGHT, KEY_DOWN, KEY_LEFT, KEY_LEFT]:
		await _key(runner, key)
		seen[_focused()] = true
	for step: int in 4:
		await _key(runner, KEY_UP)
	for key: Key in [KEY_RIGHT, KEY_RIGHT, KEY_LEFT, KEY_LEFT, KEY_LEFT]:
		await _key(runner, key)
		seen[_focused()] = true
	for wanted: String in ["Rooms", "Puzzles", "Challenges", "Shelf", "Settings", "Trophies"]:
		assert_bool(seen.has(wanted)).override_failure_message("no focus on %s" % wanted).is_true()


func test_gamepad_moves_focus_and_switches_hints() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var hints: HintBar = runner.find_child("Hints")
	assert_array(Array(hints.shown_glyphs())).is_equal(["Enter", "Escape"])
	await _pad(runner, JOY_BUTTON_DPAD_DOWN)
	assert_str(_focused()).is_not_equal("Next")
	assert_array(Array(hints.shown_glyphs())).is_equal(["A", "B"])
	await _key(runner, KEY_UP)
	assert_array(Array(hints.shown_glyphs())).is_equal(["Enter", "Escape"])


func test_enter_opens_settings_and_escape_returns_focus() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _to_settings(runner)
	await _key(runner, KEY_ENTER)
	var screen: SettingsScreen = runner.find_child("SettingsScreen")
	assert_object(screen).is_not_null()
	assert_object(get_viewport().gui_get_focus_owner()).is_instanceof(HSlider)
	await _key(runner, KEY_ESCAPE)
	await runner.simulate_frames(3)
	assert_object(runner.find_child("SettingsScreen", true, false)).is_null()
	assert_str(_focused()).is_equal("Settings")


func test_gamepad_a_opens_settings_and_b_closes_it() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _to_settings(runner)
	await _pad(runner, JOY_BUTTON_A)
	assert_object(runner.find_child("SettingsScreen")).is_not_null()
	await _pad(runner, JOY_BUTTON_B)
	await runner.simulate_frames(3)
	assert_object(runner.find_child("SettingsScreen", true, false)).is_null()


func test_settings_slider_changes_volume_with_keyboard() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _to_settings(runner)
	await _key(runner, KEY_ENTER)
	await _key(runner, KEY_LEFT)
	await _key(runner, KEY_LEFT)
	assert_float(Settings.data.master_volume).is_equal_approx(0.9, 0.001)
	await _key(runner, KEY_ESCAPE)
	var saved: SettingsData = SettingsData.new()
	saved.load_from(_dir.path_join("settings.cfg"))
	assert_float(saved.master_volume).is_equal_approx(0.9, 0.001)


func test_settings_focus_cannot_escape_to_the_menu_below() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _to_settings(runner)
	await _key(runner, KEY_ENTER)
	var screen: SettingsScreen = runner.find_child("SettingsScreen")
	for step: int in 30:
		await _key(runner, KEY_DOWN)
		var focused: Control = get_viewport().gui_get_focus_owner()
		assert_bool(focused != null and screen.is_ancestor_of(focused)).is_true()


func test_language_cycle_switches_texts_live() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _to_settings(runner)
	await _key(runner, KEY_ENTER)
	for step: int in 6:
		await _key(runner, KEY_DOWN)
	assert_object(get_viewport().gui_get_focus_owner()).is_instanceof(OptionCycle)
	var cycle: OptionCycle = get_viewport().gui_get_focus_owner()
	assert_str(cycle.current_text()).is_equal("English")
	await _key(runner, KEY_RIGHT)
	assert_str(cycle.current_text()).is_equal("Slovenčina")
	assert_str(TranslationServer.get_locale()).is_equal("sk")
	assert_str(tr("MENU_PLAY")).is_equal("Hrať")
	await _key(runner, KEY_LEFT)
	assert_str(TranslationServer.get_locale()).is_equal("en")


func test_rebinding_a_key_from_the_settings_screen() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _to_settings(runner)
	await _key(runner, KEY_ENTER)
	var screen: SettingsScreen = runner.find_child("SettingsScreen")
	for step: int in 10:
		await _key(runner, KEY_DOWN)
	var button: Button = get_viewport().gui_get_focus_owner()
	assert_str(button.text).is_equal("W")
	await _key(runner, KEY_ENTER)
	assert_bool(screen.is_listening()).is_true()
	await _key(runner, KEY_I)
	assert_bool(screen.is_listening()).is_false()
	assert_str(button.text).is_equal("I")
	assert_str(InputGlyphs.action_text(&"move_up", InputGlyphs.Device.KEYBOARD)).is_equal("I")
	await _key(runner, KEY_ENTER)
	await _key(runner, KEY_ESCAPE)
	assert_bool(screen.is_listening()).is_false()
	assert_str(button.text).is_equal("I")
	Settings.reset_bindings()


func test_escape_asks_before_quitting_and_cancel_is_default() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	await _key(runner, KEY_ESCAPE)
	var dialog: ConfirmDialog = runner.find_child("ConfirmDialog")
	assert_object(dialog).is_not_null()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(dialog.cancel_button())
	await _key(runner, KEY_RIGHT)
	assert_object(get_viewport().gui_get_focus_owner()).is_same(dialog.confirm_button())
	await _key(runner, KEY_LEFT)
	await _key(runner, KEY_ENTER)
	await runner.simulate_frames(3)
	assert_object(runner.find_child("ConfirmDialog", true, false)).is_null()
	assert_str(_focused()).is_equal("Next")


func test_tiles_show_the_progress_from_the_save() -> void:
	Save.data["profile"]["stars"] = 12
	Save.data["profile"]["best_wave"] = 9
	Save.data["puzzles"] = {"long_way": 2, "hairpin": 1}
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var stars: Label = runner.find_child("Stars")
	assert_str(stars.text).is_equal("12")
	var rooms: MenuTile = runner.find_child("Rooms")
	assert_str(rooms.detail()).is_equal("Best wave: 9")
	var puzzles: MenuTile = runner.find_child("Puzzles")
	assert_str(puzzles.detail()).is_equal("2/40")
	var shelf: MenuTile = runner.find_child("Shelf")
	assert_bool(shelf.alert).is_true()


func test_saved_run_is_the_first_choice_and_a_new_one_asks() -> void:
	MetaProgress.save_run(Save.data, TdSim.new(5).to_dict(), "")
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var card: NextCard = runner.find_child("Next")
	assert_str(card.goal_text()).is_equal("Bedroom, Wave 1/20")
	# A new run goes through the room choice, then asks before it drops the saved one.
	var tile: MenuTile = runner.find_child("Rooms")
	tile.grab_focus()
	await _key(runner, KEY_ENTER)
	assert_object(runner.find_child("RoomSelectScreen", true, false)).is_not_null()
	assert_str(_focused()).is_equal("Start")
	await _key(runner, KEY_ENTER)
	var dialog: ConfirmDialog = runner.find_child("ConfirmDialog", true, false)
	assert_object(dialog).is_not_null()
	await _key(runner, KEY_ENTER)
	await runner.simulate_frames(3)
	assert_str(_focused()).is_equal("Start")
	await _key(runner, KEY_ESCAPE)
	await runner.simulate_frames(3)
	assert_object(runner.find_child("RoomSelectScreen", true, false)).is_null()
	assert_str(_focused()).is_equal("Rooms")


func test_daily_run_asks_before_it_replaces_the_saved_one() -> void:
	MetaProgress.save_run(Save.data, TdSim.new(5).to_dict(), "")
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var tile: MenuTile = runner.find_child("Challenges")
	tile.pressed.emit()
	await runner.simulate_frames(2)
	assert_str(_focused()).is_equal("Daily")
	await _key(runner, KEY_ENTER)
	assert_object(runner.find_child("ConfirmDialog", true, false)).is_not_null()


func test_every_page_opens_from_its_tile_and_escape_closes_it(
	tile_name: String,
	page: String,
	_test_parameters: Array = [
		["Shelf", "ShelfScreen"],
		["Puzzles", "PuzzleScreen"],
		["Challenges", "ChallengesScreen"],
		["Trophies", "AchievementsScreen"],
	]
) -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU)
	await runner.simulate_frames(3)
	var tile: Button = runner.find_child(tile_name)
	tile.grab_focus()
	await _key(runner, KEY_ENTER)
	assert_object(runner.find_child(page, true, false)).is_not_null()
	await _key(runner, KEY_ESCAPE)
	await runner.simulate_frames(3)
	assert_object(runner.find_child(page, true, false)).is_null()
	assert_str(_focused()).is_equal(tile_name)
