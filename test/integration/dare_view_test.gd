extends GdUnitTestSuite
## The dare in the tray of a run and the keepsakes on the room select screen.

const GAME: String = "res://src/game/game.tscn"
const RUN_SEED: int = 20

var _dir: String


func before() -> void:
	_dir = create_temp_dir("dare_view")
	DevTools.force_automated = true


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
	Save.data = SaveMigrations.defaults()


func test_a_dare_lies_in_the_tray_and_can_be_ticked() -> void:
	Save.data["profile"]["best_wave"] = RunStart.DARES_FROM
	RunRequest.forced_seed = RUN_SEED
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	assert_bool(game.hud.dare.visible).is_false()
	for portrait: bool in [true, false]:
		game.sim.wave = 5
		game.sim.dares.deal(game.sim)
		game.hud.layout(portrait)
		game.hud.refresh(game.sim)
		await runner.simulate_frames(3)
		assert_bool(game.hud.dare.is_visible_in_tree()).is_true()
		game.hud.dare.pressed.emit()
		assert_bool(game.sim.dares.taken).is_true()
		game.hud.dare.pressed.emit()
		assert_bool(game.sim.dares.taken).is_false()
		# With a brick in the hand there is only the brick.
		game.hud.placing = true
		game.hud.refresh(game.sim)
		assert_bool(game.hud.dare.visible).is_false()
		game.hud.placing = false
	# The first dare gets a word, once.
	for id: String in ["brick", "toy", "start"]:
		BuildTips.mark(id)
	assert_str(BuildTips.tip(game.sim, false, false)).is_equal("TIP_DARE")
	game.start_wave()
	assert_bool(BuildTips.seen("dare")).is_true()


## The bigger wave stood in the rules only: the tray and the doors went on showing the old numbers.
func test_a_bigger_wave_is_announced_with_its_numbers() -> void:
	Save.data["profile"]["best_wave"] = RunStart.DARES_FROM
	RunRequest.forced_seed = RUN_SEED
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.sim.wave = 5
	game.sim.dares.deal(game.sim)
	game.sim.dares.offer = DareCatalog.Dare.CROWD
	game.build.update_view()
	await runner.simulate_frames(3)
	var before: int = game.sim.plan.enemy_count(5)
	assert_int(_announced(game)).is_equal(before)
	DareCard.flip(game)
	await runner.simulate_frames(3)
	assert_int(game.sim.plan.enemy_count(5)).is_greater(before)
	assert_int(_announced(game)).is_equal(game.sim.plan.enemy_count(5))
	var first: int = SpawnQueue.doors_of(game.sim.plan.groups(5))[0]
	assert_str(game.room.doors.count_text(0)).is_equal(str(first))


## The bugs the tray speaks of: the sum of its "x12".
func _announced(game: Game) -> int:
	var sum: int = 0
	for node: Node in game.hud.strip.find_children("*", "Label", true, false):
		var label: Label = node
		if label.text.begins_with("x") and label.is_visible_in_tree():
			sum += label.text.trim_prefix("x").to_int()
	return sum


func test_a_young_profile_sees_no_dare() -> void:
	RunRequest.forced_seed = RUN_SEED
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.sim.wave = 5
	game.sim.dares.deal(game.sim)
	game.hud.refresh(game.sim)
	assert_bool(game.hud.dare.visible).is_false()


func test_a_keepsake_is_taken_along_from_the_room_select() -> void:
	var rooms: RoomSelectScreen = RoomSelectScreen.new()
	get_tree().root.add_child(rooms)
	await await_idle_frame()
	assert_bool(rooms.keepsakes().visible).is_false()
	rooms.free()
	Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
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
