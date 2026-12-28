class_name PlaytestSecond
extends PlaytestGrey
## What comes only after the ending (docs/second-half.md): the rooms page with the cellar, its water
## from every side, the late bugs side by side, the second bosses and the page that names who came.
## (tools\autoplay.cmd 1280x800 second, or secondcellar, secondbugs for a part)

const SECOND_SEED: int = 30
## Frames that are measured with and without water, and what it may cost in milliseconds.
const WATER_FRAMES: int = 240
const WATER_BUDGET: float = 0.5
const FACES_WIDE: int = 4
const SECOND_BOSSES: Array[int] = [
	EnemyCatalog.Kind.BEDBUG,
	EnemyCatalog.Kind.BLOWFLY,
	EnemyCatalog.Kind.ISOPOD,
	EnemyCatalog.Kind.LONGHORN,
	EnemyCatalog.Kind.MOLE_CRICKET,
]
## Waves of the cellar that are shown: dry with the first chalk line, low, high and the boss.
const CELLAR_WAVES: Array[int] = [2, 5, 12, 20]


func _second(part: String) -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	var rooms: Dictionary = Save.data["rooms"]
	rooms.erase(RoomCatalog.IDS[RoomCatalog.Room.CELLAR])
	for deed: int in RoomCatalog.HOUSE * DeedCatalog.PER_ROOM:
		MetaProgress.mark_deed(Save.data, deed)
	MetaProgress.add_record(Save.data, LateBook.RUNS, LateCatalog.EVERY * LateCatalog.COUNT)
	if part == "faces":
		await _second_faces()
		return
	if part == "look":
		await _second_looks()
		return
	if part == "moments":
		await _second_moments()
		return
	if part != "bugs":
		await _second_rooms()
		await _second_cellar()
	if part != "cellar":
		await _second_parade()
		await _second_bosses()
	RunRequest.reset()


func _second_rooms() -> void:
	SceneRouter.go_to_menu()
	await _wait(1.5)
	await _shot("menu_after_the_ending")
	var screen: RoomSelectScreen = RoomSelectScreen.new()
	get_tree().current_scene.add_child(screen)
	await _wait(1.0)
	_expect(screen.card(RoomCatalog.Room.CELLAR) != null, "the cellar has a card after the ending")
	screen.card(RoomCatalog.Room.CELLAR).pressed.emit()
	await _wait(0.6)
	await _shot("rooms_with_the_cellar")
	screen.queue_free()
	await _wait(0.4)


func _second_cellar() -> void:
	for side: int in TideCatalog.SIDES:
		var game: Game = await _late_game(RoomCatalog.Room.CELLAR, SECOND_SEED + side)
		if game == null:
			return
		var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
		game.sim.lives = 999
		for wave: int in CELLAR_WAVES if side == 0 else [7]:
			_quiet_waves(game, bot, wave)
			_take_sticker(game)
			await _wait(3.0)
			await _shot("cellar_%d_build_%d" % [side, wave])
			await _fight(game, bot, 260)
			await _shot("cellar_%d_wave_%d" % [side, wave])


## Every late bug on the bare rug, in a frame that stands still.
func _second_parade() -> void:
	var game: Game = await _late_game(RoomCatalog.Room.BEDROOM, SECOND_SEED)
	if game == null:
		return
	game.start_wave()
	game.sim.enemies.clear()
	var enemies: TdEnemies = game.sim.enemies
	var kinds: Array = range(EnemyCatalog.Kind.SLUG, EnemyCatalog.COUNT)
	for index: int in kinds.size():
		var kind: int = kinds[index]
		@warning_ignore("integer_division")
		var cell: Vector2i = Vector2i(2 + 3 * (index % 3), 1 + 3 * (index / 3))
		var at: Vector2 = Vector2(cell) + Vector2.ONE * 0.5
		var slot: int = enemies.spawn(kind, at.x, at.y, TdGrid.index_of(cell + Vector2i.DOWN))
		enemies.pace[slot] = 0.0
	game.fast_forward(4)
	await _wait(1.0)
	game.hud.end_banner()
	await _wait(0.6)
	await _shot("late_bugs")


## Everybody who comes only after the ending on one sheet, close and low, face to the front.
func _second_faces() -> void:
	SceneRouter.go_to_menu()
	await _wait(1.5)
	var icons: ToyIcons = ToyIcons.new()
	get_tree().current_scene.add_child(icons)
	var page: ColorRect = ColorRect.new()
	page.color = Color("1b2024")
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.z_index = 100
	get_tree().current_scene.add_child(page)
	var grid: GridContainer = GridContainer.new()
	grid.columns = FACES_WIDE
	page.add_child(grid)
	var side: float = get_viewport().get_visible_rect().size.x / float(FACES_WIDE) - 4.0
	for kind: int in LateCatalog.ORDER + SECOND_BOSSES:
		var picture: TextureRect = TextureRect.new()
		picture.texture = icons.close_up(kind)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(
			side, get_viewport().get_visible_rect().size.y / 3.0 - 6.0
		)
		var word: Label = Label.new()
		word.text = "BUG_%s" % EnemyCatalog.IDS[kind].to_upper()
		picture.add_child(word)
		grid.add_child(picture)
	await _wait(1.0)
	await _shot("faces")
	page.queue_free()


func _second_bosses() -> void:
	for room: int in RoomCatalog.COUNT:
		var game: Game = await _late_game(room, SECOND_SEED + room)
		if game == null:
			return
		var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
		game.sim.lives = 999
		_quiet_waves(game, bot, WaveTable.COUNT)
		_take_sticker(game)
		var boss: int = WaveTable.boss_of(room, game.sim.plan.second)
		await _fight(game, bot, 90)
		var ticks: int = 0
		while _walking(game, boss) == 0 and ticks < GALLERY_TICKS * 2:
			game.fast_forward(5)
			ticks += 5
		game.fast_forward(150)
		await _wait(1.0)
		_expect(_walking(game, boss) > 0, "%s closes the room" % EnemyCatalog.IDS[boss])
		await _shot("boss_%s" % EnemyCatalog.IDS[boss])


func _late_game(room: int, run_seed: int, whims: Array[int] = []) -> Game:
	RunRequest.reset()
	RunRequest.whims = whims
	RunRequest.room = room
	RunRequest.forced_seed = run_seed
	SceneRouter.go_to_game()
	await _wait(2.0)
	return _game()


func _fight(game: Game, bot: TdBot, ticks: int) -> void:
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(0.4)
	game.start_wave()
	game.sim.enemies.hp_mult *= GALLERY_TOUGH
	game.fast_forward(ticks)
	await _wait(1.2)
	game.hud.end_banner()
	await _wait(0.5)


## The water close to its boiler and far from it, with toys that are silent in it.
func _second_looks() -> void:
	for side: int in [1, 0]:
		var game: Game = await _late_game(RoomCatalog.Room.CELLAR, SECOND_SEED + side)
		var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
		game.sim.lives = 999
		if side == 1:
			await _shot("empty")
		_quiet_waves(game, bot, 12)
		_take_sticker(game)
		_drown_some(game)
		await _wait(2.8)
		await _shot("look_%d_build" % side)
		await _fight(game, bot, 330)
		await _shot("look_%d_wave" % side)
		await _price_of_water(game)


## What the sheet with its rings and signs costs a frame, against the same frame without it.
func _price_of_water(game: Game) -> void:
	var water: WaterLayer = game.room.moving.water
	var view: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	var spent: Array[float] = [0.0, 0.0]
	for frame: int in WATER_FRAMES:
		var shown: int = int(frame % 40 < 20)
		water.visible = shown == 1
		await get_tree().process_frame
		if frame % 20 > 4:
			spent[shown] += RenderingServer.viewport_get_measured_render_time_gpu(view)
	water.visible = true
	RenderingServer.viewport_set_measure_render_time(view, false)
	var begin: int = Time.get_ticks_usec()
	for turn: int in 100:
		water.update(0.0, game.sim)
	var script: float = float(Time.get_ticks_usec() - begin) / 100000.0
	var many: float = float(WATER_FRAMES) * 15.0 / 40.0
	var extra: float = (spent[1] - spent[0]) / many
	print("water: %.3f ms gpu of %.3f, %.3f ms script" % [extra, spent[1] / many, script])
	_expect(extra + script < WATER_BUDGET, "the water costs under half a millisecond")


## Soldiers where the water stands: a bot would never put them there.
func _drown_some(game: Game) -> void:
	game.sim.coins += 200
	var left: int = 3
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		if left > 0 and TdMoves.is_wet(game.sim.grid, cell):
			left -= int(game.sim.buy_toy(ToyCatalog.Toy.SOLDIER, cell))
	_expect(left < 3, "a soldier stands in the water")
	game.build.reset()
	game.build.changed.emit()


## Every boss in its moment and after the right flick (docs/bosses.md): four pictures of it are
## enough to see whether anybody can read it. The boss is put on the rug of a run in its middle.
func _second_moments() -> void:
	var game: Game = await _late_game(RoomCatalog.Room.BEDROOM, SECOND_SEED)
	if game == null:
		return
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, 12)
	_take_sticker(game)
	await _fight(game, bot, 30)
	var bugs: TdEnemies = game.sim.enemies
	for kind: int in EnemyCatalog.COUNT:
		if not EnemyCatalog.is_boss(kind):
			continue
		var id: String = EnemyCatalog.IDS[kind]
		var slot: int = bugs.spawn_at_entry(kind, 0)
		for other: int in bugs.count:
			if bugs.alive[other] != 0 and other != slot and bugs.leader[other] != slot:
				TdAct.leave(bugs, other)
		bugs.kicks[slot] = int(kind == EnemyCatalog.Kind.BEDBUG)
		var ticks: int = 0
		while ticks < GALLERY_TICKS and (ticks < 120 or bugs.moments.who_asks(bugs) < 0):
			game.fast_forward(1)
			ticks += 1
			bugs.hp[slot] = bugs.max_hp[slot] * 0.65
		await _wait(0.35)
		var asks: int = bugs.moments.who_asks(bugs)
		_expect(asks >= 0, "%s asks for something" % id)
		await _shot("moment_%s" % id)
		if asks < 0:
			return
		for piece: int in EnemyCatalog.TAIL_PARTS if kind == EnemyCatalog.Kind.CENTIPEDE else 1:
			game.sim.flicks.charges = TdFlick.MOST
			game.build.flick(bugs.moments.who_asks(bugs))
		await _wait(0.7)
		_expect(bugs.moments.is_open(bugs, slot), "%s lies on its back" % id)
		await _shot("open_%s" % id)
