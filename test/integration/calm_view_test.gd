extends GdUnitTestSuite
## Nothing large pumps, blinks or runs without a reason, and no bug comes unseen: what stands still
## in a wave, what changes slowly, the numbers over the doors.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("calm_view")
	DevTools.force_automated = true
	RunRequest.all_toys = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Settings.set_reduced_motion(false)
	Save.use_path(_dir.path_join("save.json"))
	Save.data = SaveMigrations.defaults()
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	RunRequest.reset()
	RunRequest.forced_seed = 1003
	Game.chosen_speed = 1


func after_test() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	RunRequest.all_toys = false
	Save.data = SaveMigrations.defaults()


func test_the_chevrons_drift_while_building_and_stand_in_a_wave() -> void:
	var grid: TdGrid = TdSim.new(3, RunSetup.everything()).grid
	var lane: PathLayer = auto_free(PathLayer.new(Color.WHITE, 0.6))
	add_child(lane)
	var entries: Array[int] = [0]
	lane.show_paths(grid, grid.dist, entries)
	var look: ShaderMaterial = lane.material_override
	lane.drift(0.5, 0.0)
	var there: float = look.get_shader_parameter("drift")
	assert_float(there).is_between(0.05, 0.3)
	lane.drift(0.5, 1.0)
	assert_float(look.get_shader_parameter("drift")).is_equal(there)


func test_belts_run_only_while_bugs_are_about() -> void:
	var belts: BeltLayer = auto_free(BeltLayer.new())
	add_child(belts)
	belts.sync(TdSim.new(3, RunSetup.everything(), RoomCatalog.Room.KITCHEN).grid)
	assert_int(belts.tile_count()).is_greater(0)
	var look: ShaderMaterial = belts.material_override
	belts.run(0.5, 0.0)
	assert_object(look.get_shader_parameter("run")).is_null()
	belts.run(0.5, 1.0)
	assert_float(look.get_shader_parameter("run")).is_greater(0.1)


func test_the_ring_at_the_toy_box_glows_but_does_not_beat() -> void:
	var ring: BoxAlarm = auto_free(BoxAlarm.new())
	add_child(ring)
	ring.wanted = 1.0
	var before: float = 0.0
	for frame: int in 120:
		ring.update(Vector3.ZERO, 0.05)
		assert_float(ring.level).is_greater_equal(before)
		assert_float(ring.level - before).is_less(0.05)
		assert_float(ring.scale.x).is_equal_approx(BoxAlarm.SIZE, 0.001)
		before = ring.level
	assert_float(before).is_equal(1.0)


func test_a_niche_lights_up_slowly() -> void:
	var button: ToyButton = auto_free(ToyButton.new())
	add_child(button)
	button.refresh(50, false, false, false)
	button.refresh(50, true, false, false)
	assert_float(button._shine()).is_equal(0.0)
	button._process(ToyButton.LIGHT_SECONDS * 0.5)
	assert_float(button._shine()).is_between(0.2, 0.8)
	button._process(ToyButton.LIGHT_SECONDS)
	assert_float(button._shine()).is_equal(1.0)


func test_many_small_hits_in_one_cell_are_one_hit() -> void:
	var fx: FxLayer = auto_free(FxLayer.new())
	add_child(fx)
	for shot: int in 10:
		fx.hit(Vector3(0.0, 0.3, 0.0), 0.4, Color.WHITE, FxLayer.Hit.STAR)
	fx.hit(Vector3(3.0, 0.3, 0.0), 0.4, Color.WHITE, FxLayer.Hit.STAR)
	assert_int(fx._next_hit).is_equal(2)


func test_time_never_slows_for_the_last_bug_of_a_wave() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	TdBot.new(7, TdBot.Style.MAZER).play_build(game.sim)
	game.start_wave()
	while game.sim.phase == TdSim.Phase.WAVE:
		game.fast_forward(1)
		assert_bool(HitStop.is_active()).is_false()
	assert_float(Engine.time_scale).is_equal(1.0)


func test_every_door_says_how_many_bugs_still_come() -> void:
	Save.data["opened"] = ["room:garden"]
	RunRequest.room = RoomCatalog.Room.GARDEN
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.sim.wave = 14
	# Nothing is counted while two cards wait.
	game.sim.cards.pick(game.sim, 0)
	game.room.show_current_path()
	await runner.simulate_frames(2)
	var doors: EntryLayer = game.room.doors
	var coming: int = game.sim.plan.enemy_count(14)
	assert_int(int(doors.count_text(0)) + int(doors.count_text(1))).is_equal(coming)
	game.start_wave()
	while game.sim.enemies_waiting() > 0:
		game.fast_forward(10)
		if game.sim.phase != TdSim.Phase.WAVE:
			break
	await runner.simulate_frames(2)
	if game.sim.phase == TdSim.Phase.WAVE:
		assert_str(doors.count_text(0) + doors.count_text(1)).is_empty()


## The note beside the rug and the niches of a full shop, in the size of a 16:9 and a 16:10 window.
func test_names_and_helpers_stand_beside_the_rug() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	for sticker: int in 5:
		game.sim.stickers.append(sticker)
	for wave: int in [1, 9, 14, 19]:
		game.sim.wave = wave
		game.sim.cards.pick(game.sim, 0)
		game.hud.layout(false)
		game.hud.refresh(game.sim)
		await runner.simulate_frames(4)
		game.hud.refresh(game.sim)
		await runner.simulate_frames(2)
		assert_float(game.hud.tray_width()).is_less_equal(game.hud.tray_wide())
		for button: ToyButton in game.hud.toy_buttons:
			# Fourteen toys: each one says its name until it was built once.
			assert_bool(button.shows_name()).is_true()
		var kinds: int = game.sim.plan.summary(wave).size()
		var facts: int = _count(game.hud.strip, "BugFacts") + _count(game.hud.strip, "BugPortrait")
		assert_int(facts).is_equal(kinds)
		for text: Node in game.hud.strip.find_children("*", "Label", true, false):
			var label: Label = text
			assert_int(label.get_theme_font_size(&"font_size")).is_greater_equal(24)
		# A picture and at least two toys for every bug.
		var pictures: int = game.hud.strip.find_children("*", "TextureRect", true, false).size()
		assert_int(pictures).is_greater_equal(kinds * 3)


## A toy that was built once keeps its name to itself until somebody asks for it.
func test_a_known_toy_says_its_name_when_it_is_asked() -> void:
	var button: ToyButton = auto_free(ToyButton.new())
	add_child(button)
	button.setup(ToyCatalog.Toy.ROBOT, null)
	button.plain = true
	button.size = Vector2(100.0, 180.0)
	button.refresh(120, true, false, false)
	assert_bool(button.shows_name()).is_true()
	button.known = true
	assert_bool(button.shows_name()).is_false()
	button.grab_focus()
	assert_bool(button.shows_name()).is_true()
	button.release_focus()
	assert_bool(button.shows_name()).is_false()
	button.refresh(120, true, false, true)
	assert_bool(button.shows_name()).is_true()
	button.refresh(120, true, false, false)
	ToyShop.remember(ToyCatalog.Toy.ROBOT)
	assert_bool(BuildTips.seen(ToyShop.known_hint(ToyCatalog.Toy.ROBOT))).is_true()


## The tray of a puzzle box beside the rug: its task once, the bug with its trait and its helpers.
func test_a_puzzle_box_tells_its_task_once_and_the_trait_of_its_bug() -> void:
	RunRequest.mode = RunRequest.Mode.PUZZLE
	RunRequest.puzzle = 0
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.hud.layout(false)
	game.hud.refresh(game.sim)
	game.build.changed.emit()
	await runner.simulate_frames(3)
	assert_bool(game.hud.puzzle_note.visible).is_true()
	assert_str(game.hud.tip_key()).is_not_equal(game.hud.puzzle_note._task.text)
	assert_int(_count(game.hud.strip, "BugFacts")).is_equal(1)


## The start button once hung over the edge of the screen in the boxes with four toys.
func test_every_puzzle_box_fits_beside_the_rug() -> void:
	for id: String in PuzzleCatalog.ids():
		MetaProgress.record_puzzle(Save.data, id, true)
	for language: String in ["en", "sk"]:
		Settings.set_language(language)
		for index: int in PuzzleCatalog.ids().size():
			RunRequest.mode = RunRequest.Mode.PUZZLE
			RunRequest.puzzle = index
			var hud: GameHud = await _box_hud(index)
			var tray: PanelContainer = hud.find_child("Tray", false, false)
			# The window of the tests is 120 units higher than one of 16:9, and the note and the
			# niches grow into that: without it all but the note may take 950 of 1080.
			var most: float = tray.get_combined_minimum_size().y
			most -= hud.strip.get_combined_minimum_size().y
			most += hud.shop.least_height() - hud.shop.get_combined_minimum_size().y
			assert_float(most).is_less_equal(950.0)
			assert_int(_count(hud.strip, "BugFacts")).is_greater(0)


func _box_hud(index: int) -> GameHud:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(2)
	var game: Game = runner.scene()
	assert_int(game.hud.puzzle_number).is_equal(index + 1)
	game.hud.layout(false)
	game.hud.refresh(game.sim)
	await runner.simulate_frames(3)
	return game.hud


func _count(parent: Node, prefix: String) -> int:
	var count: int = 0
	for child: Node in parent.find_children("*", "", true, false):
		var script: Script = child.get_script()
		count += int(script != null and script.get_global_name() == prefix)
	return count
