extends GdUnitTestSuite
## A crowd that can be read and a hand in the fight: gangs with their number (BugGangs,
## GangBadges), what bugs carry (LuggageLayer), the flick of the player (FlickAim, FlickHand,
## FlickBadge), the pops over the toys after a wave (ToyTags) and the one control for the speed.

const GAME: String = "res://src/game/game.tscn"
const ANT: int = EnemyCatalog.Kind.ANT

var _dir: String


func before() -> void:
	_dir = create_temp_dir("crowd_view")
	DevTools.force_automated = true
	RunRequest.all_toys = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Settings.set_reduced_motion(true)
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
	Settings.set_reduced_motion(false)
	Save.data = SaveMigrations.defaults()


func test_a_heap_of_one_kind_becomes_one_bug_with_its_number() -> void:
	var enemies: TdEnemies = TdSim.new(3, RunSetup.everything()).enemies
	var layer: EnemyLayer = _layer()
	var lone: int = enemies.spawn(ANT, 2.5, 9.5, TdGrid.index_of(Vector2i(2, 10)))
	var heap: Array[int] = _heap(enemies, ANT, 7)
	_frames(layer, enemies, 90)
	assert_int(layer.badges.used).is_equal(1)
	var leaders: int = 0
	for slot: int in heap:
		leaders += int(layer.is_shown(slot))
	assert_int(leaders).is_equal(1)
	assert_bool(layer.is_shown(lone)).is_true()
	assert_int(layer.badges.multimesh.visible_instance_count).is_equal(1)


func test_every_bug_is_in_the_number_of_a_gang_or_drawn_itself() -> void:
	var enemies: TdEnemies = TdSim.new(3, RunSetup.everything()).enemies
	var layer: EnemyLayer = _layer()
	_heap(enemies, ANT, 24)
	_heap(enemies, EnemyCatalog.Kind.LONGLEGS, 6)
	_frames(layer, enemies, 120)
	var told: int = 0
	for slot: int in enemies.count:
		if layer.is_shown(slot):
			told += 1 + layer.gangs.many[slot]
	assert_int(told).is_equal(30)


func test_the_next_bug_leads_when_the_leader_pops_and_a_small_heap_is_no_gang() -> void:
	var enemies: TdEnemies = TdSim.new(3, RunSetup.everything()).enemies
	var layer: EnemyLayer = _layer()
	var heap: Array[int] = _heap(enemies, ANT, 7)
	_frames(layer, enemies, 90)
	for slot: int in heap:
		if layer.is_shown(slot):
			enemies.swallow(slot)
			break
	_frames(layer, enemies, 4)
	var shown: int = 0
	for slot: int in heap:
		shown += int(enemies.is_alive(slot) and layer.is_shown(slot))
	assert_int(shown).is_greater_equal(1)
	var few: TdEnemies = TdSim.new(3, RunSetup.everything()).enemies
	var other: EnemyLayer = _layer()
	_heap(few, ANT, BugGangs.CROWD - 1)
	_frames(other, few, 90)
	assert_int(other.badges.used).is_equal(0)


func test_a_click_on_a_bug_flicks_it_and_the_gloves_count_down() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.start_wave()
	await runner.simulate_frames(12)
	assert_bool(game.hud.top.flicks.visible).is_true()
	assert_int(game.hud.top.flicks.charges).is_equal(TdFlick.MOST)
	var bug: Vector3 = game.room.enemies.spot(0) + Vector3(0.0, FlickAim.BODY, 0.0)
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = game.room.screen_fraction(bug) * game.get_viewport().get_visible_rect().size
	game.build.handle_room_input(click)
	assert_int(game.sim.flicks.charges).is_equal(TdFlick.MOST - 1)
	await runner.simulate_frames(12)
	assert_int(game.hud.top.flicks.charges).is_equal(TdFlick.MOST - 1)
	assert_bool(MetaProgress.hint_seen(Save.data, "flick")).is_true()


func test_a_pad_flicks_the_bug_beside_the_cursor() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	game.start_wave()
	await runner.simulate_frames(12)
	var at: Vector2i = Vector2i(int(game.sim.enemies.x[0]), int(game.sim.enemies.y[0]))
	assert_int(FlickAim.beside(game.sim, game.room, at)).is_equal(0)
	assert_int(FlickAim.beside(game.sim, game.room, at + Vector2i(0, 5))).is_equal(-1)
	assert_bool(game.build.flick(-1)).is_false()
	assert_bool(game.build.flick(0)).is_true()


## With bricks, luggage and a sticker on the tray the start button hung over the edge, and the
## niches of a player with nine toys stayed slivers for the whole wave.
func test_the_tray_has_room_for_every_number_of_toys() -> void:
	var before: Vector2i = get_tree().root.size
	get_tree().root.size = Vector2i(1280, 720)
	for count: int in [0, 3, 5, 7, 9, 11]:
		var toys: Array[String] = []
		for toy: int in ToyCatalog.COUNT:
			var id: String = MetaCatalog.unlock_of_toy(toy)
			if not id.is_empty() and toys.size() < count:
				toys.append(id)
		Save.data["unlocked"] = toys
		var runner: GdUnitSceneRunner = scene_runner(GAME)
		await runner.simulate_frames(2)
		var game: Game = runner.scene()
		var hud: GameHud = game.hud
		game.sim.stickers.append(0)
		hud.layout(false)
		hud.refresh(game.sim)
		await runner.simulate_frames(3)
		hud.refresh(game.sim)
		await runner.simulate_frames(3)
		assert_bool(hud.offers.visible).is_true()
		var start: Rect2 = hud.start_button.get_global_rect()
		assert_float(start.end.y).is_less_equal(hud.get_viewport_rect().size.y)
		game.start_wave()
		await runner.simulate_frames(6)
		var tile: float = hud.shop.get_combined_minimum_size().y
		assert_float(tile).is_equal_approx(hud.shop.wanted_height(), 1.0)
		assert_float(hud.get_viewport_rect().size.y).is_equal_approx(1080.0, 1.0)
	get_tree().root.size = before


## A phone on its side has the least height: all toys, bricks, luggage and a row of stickers.
func test_the_tray_of_a_phone_on_its_side_keeps_the_start_button() -> void:
	var before: Vector2i = get_tree().root.size
	get_tree().root.size = Vector2i(844, 390)
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(2)
	var game: Game = runner.scene()
	var hud: GameHud = game.hud
	for wave: int in [1, 5, 8]:
		game.sim.wave = wave
		game.sim.cards.pick(game.sim, 0)
		game.sim.stickers.append(wave)
		hud.refresh(game.sim)
		await runner.simulate_frames(3)
		hud.refresh(game.sim)
		await runner.simulate_frames(3)
		assert_bool(hud.offers.visible).is_true()
		var end: float = hud.start_button.get_global_rect().end.y
		assert_float(end).is_less_equal(hud.get_viewport_rect().size.y)
	get_tree().root.size = before


func test_the_news_of_a_wave_is_told_once() -> void:
	var sim: TdSim = TdSim.new(3)
	assert_array(Array(WaveNews.of(sim))).contains([tr("LOAD_BISCUIT_TEXT"), tr("TIP_FLICK")])
	sim.wave = WaveNews.FLICK_WAVES + 1
	assert_array(Array(WaveNews.of(sim))).not_contains([tr("TIP_FLICK")])
	sim.wave = 1
	assert_array(Array(WaveNews.of(sim))).contains([tr("TIP_FLICK")])
	BuildTips.mark("flick")
	assert_array(Array(WaveNews.of(sim))).is_empty()


func test_toys_show_their_pops_after_a_wave() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything())
	var bot: TdBot = TdBot.new(5, TdBot.Style.MAZER)
	bot.play_build(sim)
	var tags: ToyTags = auto_free(ToyTags.new())
	add_child(tags)
	tags.start_wave(sim.combat.stats)
	sim.start_wave()
	while sim.phase == TdSim.Phase.WAVE:
		sim.step()
	var best: Vector2i = tags.show_wave(sim.combat)
	assert_int(best.x).is_greater_equal(0)
	assert_int(best.y).is_between(1, sim.enemies.kills)
	assert_int(tags.shown()).is_greater(0)
	tags.update(ToyTags.SECONDS + 0.1)
	assert_int(tags.shown()).is_equal(0)


func test_luggage_is_seen_on_the_note_and_on_the_bug() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	assert_int(game.hud.strip.load_count()).is_equal(1)
	for item: int in range(1, LuggageCatalog.COUNT):
		assert_int(LuggageModels.mesh(item).get_surface_count()).is_greater(0)


func test_there_is_one_control_for_the_speed_in_every_shape_of_the_screen() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	for portrait: bool in [true, false]:
		game.hud.layout(portrait)
		game.hud.refresh(game.sim)
		assert_bool(game.hud.speed_button.is_visible_in_tree()).is_equal(portrait)
		assert_bool(game.hud.pace_button.is_visible_in_tree()).is_false()
	game.start_wave()
	for portrait: bool in [true, false]:
		game.hud.layout(portrait)
		game.hud.refresh(game.sim)
		assert_bool(game.hud.speed_button.is_visible_in_tree()).is_false()
		assert_bool(game.hud.pace_button.is_visible_in_tree()).is_true()


func _layer() -> EnemyLayer:
	var layer: EnemyLayer = auto_free(EnemyLayer.new())
	add_child(layer)
	return layer


## So many bugs of a kind on one cell, a little apart.
func _heap(enemies: TdEnemies, kind: int, count: int) -> Array[int]:
	var slots: Array[int] = []
	var next: int = TdGrid.index_of(Vector2i(5, 6))
	for index: int in count:
		var aside: float = float(index % 5) * 0.12
		slots.append(enemies.spawn(kind, 5.2 + aside, 5.3 + float(index % 3) * 0.15, next))
	return slots


func _frames(layer: EnemyLayer, enemies: TdEnemies, count: int) -> void:
	for frame: int in count:
		layer.update(enemies, 1.0, 0.016)
