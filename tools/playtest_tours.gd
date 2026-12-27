class_name PlaytestTours
extends PlaytestHand
## The shorter walks of the visual playtest: the free version, and the looks of all toys,
## bugs and rooms. Autoplay picks one of them.

const DEMO_SEED: int = 1018
const DEMO_BOT_SEED: int = 95
const ROOM_SEED: int = 1002
const LATE_BOT_SEED: int = 79
const LATE_TICKS: PackedInt32Array = [90, 180, 240, 240]
const FIRST_SEED: int = 1010
const FIRST_BOT_SEED: int = 5

var _language: String = "en"


## The first quarter of an hour of a new player on a fresh save: the first run until it is
## over, the shelf, the second run, the rooms and the first puzzle box. The bot builds like a
## beginner, and there is a picture of every moment before and after it.
func _first() -> void:
	await _wait(1.5)
	await _shot("menu")
	RunRequest.forced_seed = FIRST_SEED
	await _press("Next")
	await _wait(1.4)
	await _shot("first_screen")
	await _wait(5.0)
	await _shot("first_screen_later")
	await _beginner_run("run1", 99)
	await _wait(3.0)
	await _take_gift()
	await _shot("run1_results")
	var results: ResultsScreen = _game().results()
	var small: Control = _find("Shelf")
	await _press("Shelf" if small.visible else "Next")
	await _wait(0.7)
	await _shot("shelf")
	await _key(KEY_ENTER)
	await _wait(0.5)
	await _shot("shelf_after_buying")
	await _key(KEY_ESCAPE)
	await _wait(1.0)
	await _shot("results_after_the_shelf")
	await _play_again(results)
	await _wait(1.6)
	await _shot("run2_start")
	await _beginner_run("run2", 3)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	await _shot("pause")
	# Resume, restart, settings, main menu.
	for step: int in 3:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(0.5)
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	await _wait(1.6)
	await _shot("menu_again")
	await _press("Rooms")
	await _wait(1.2)
	await _shot("rooms")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Puzzles")
	await _wait(0.6)
	await _shot("puzzles")
	await _press("Puzzle0")
	await _wait(1.6)
	await _shot("puzzle_start")
	var game: Game = _game()
	await _click(_center(game.hud.start_button))
	await _wait(2.0)
	await _shot("puzzle_running")
	game.time_boost = 4
	await _until(func() -> bool: return game.sim.phase == TdSim.Phase.LOST, 30.0)
	await _wait(0.3)
	await _shot("puzzle_lost")


## "Play again" hides when the big button says the same.
func _play_again(results: ResultsScreen) -> void:
	var again: Button = results.again_button()
	await _click(_center(again if again.visible else results.next_button()))


## Plays waves like a beginner until the run is over or the last wave is cleared.
func _beginner_run(label: String, last_wave: int) -> void:
	var game: Game = _game()
	var bot: TdBot = TdBot.new(FIRST_BOT_SEED, TdBot.Style.NOVICE)
	while game.results() == null and game.sim.wave <= last_wave and not _failed:
		if game.sim.is_over():
			# The results take a moment.
			await _wait(0.5)
			continue
		var wave: int = game.sim.wave
		await _wait(Game.STICKER_WAIT + 0.4)
		if game.sticker_picker() != null:
			await _shot("%s_w%02d_sticker" % [label, wave])
			await _key(KEY_ENTER)
			await _wait(0.4)
		if wave > 1:
			await _shot("%s_w%02d_before" % [label, wave])
		if game.evening.page != null:
			await _shot("%s_w%02d_cards" % [label, wave])
			await _click(_center(game.evening.page.card(0)))
			await _wait(0.8)
		bot.play_build(game.sim)
		game.room.refresh()
		game.build.changed.emit()
		game.build.update_view()
		await _wait(0.4)
		if wave <= 4:
			await _shot("%s_w%02d_built" % [label, wave])
		_expect(not game.is_choosing(), "no page stays open before wave %d" % wave)
		game.start_wave()
		_expect(game.sim.phase == TdSim.Phase.WAVE, "wave %d starts" % wave)
		await _wait(1.2)
		await _shot("%s_w%02d_starts" % [label, wave])
		await _wait(3.5)
		await _shot("%s_w%02d_running" % [label, wave])
		game.time_boost = 6
		await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 90.0)
		game.time_boost = 1
		await _wait(0.4)


## The last wave of every room: the boss on the rug and the crowd half a minute later. The
## bot plays the nineteen waves before it without drawing them.
func _late() -> void:
	await _wait(1.0)
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	for hint: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "wagon", "upgrade", "door"
	]:
		MetaProgress.mark_hint(Save.data, hint)
	for id: String in RoomCatalog.IDS:
		Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0, "losses": 0}
	for room: int in RoomCatalog.COUNT:
		RunRequest.room = room
		RunRequest.forced_seed = ROOM_SEED
		SceneRouter.go_to_game()
		await _wait(1.6)
		var game: Game = _game()
		if game == null:
			return
		var bot_seed: int = _winning_seed(room, ROOM_SEED, LATE_BOT_SEED)
		var bot: TdBot = TdBot.new(bot_seed, TdBot.Style.MAZER)
		while game.sim.wave < WaveTable.COUNT and not game.sim.is_over():
			if game.sim.phase == TdSim.Phase.BUILD:
				bot.play_build(game.sim)
				game.sim.start_wave()
			game.sim.step()
			game.sim.events.clear()
		if game.sim.is_over():
			_fail("the bot lost %s before the last wave" % RoomCatalog.IDS[room])
			return
		bot.play_build(game.sim)
		game.build.reset()
		game.build.changed.emit()
		await _wait(0.5)
		var id: String = RoomCatalog.IDS[room]
		await _shot("late_%s_built" % id)
		game.start_wave()
		for picture: int in LATE_TICKS.size():
			game.fast_forward(LATE_TICKS[picture])
			await _wait(0.8)
			if picture > 1:
				game.hud.end_banner()
				await _wait(0.2)
			await _shot("late_%s_%d" % [id, picture + 1])


## The free version as a new player meets it: what is open, what asks for the full game,
## and what the big card says on the way.
func _demo() -> void:
	await _wait(0.5)
	Platform.entitlements = Entitlements.new(
		Platform.backend, Platform.iap, Entitlements.Model.PREMIUM, true, {}, ""
	)
	get_tree().reload_current_scene()
	await _wait(1.5)
	await _shot("demo_menu_first")
	await _press("Challenges")
	await _wait(0.5)
	await _shot("demo_challenges")
	await _press("Weekly")
	await _wait(0.5)
	_expect_node("UpsellScreen")
	await _shot("demo_weekly_upsell")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Puzzles")
	await _wait(0.5)
	await _shot("demo_puzzles")
	await _press("Puzzle5")
	await _wait(0.4)
	_expect_node("UpsellScreen")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	# The whole shelf of the free version, then a win with the bot.
	var shelf: Array[String] = []
	for id: String in MetaCatalog.ids():
		if not MetaCatalog.needs_full_game(id):
			shelf.append(id)
	Save.data["unlocked"] = shelf
	Save.data["profile"]["best_wave"] = 12
	Save.data["rooms"] = {"bedroom": {"best_wave": 12, "wins": 0, "rung": -1, "losses": 2}}
	get_tree().reload_current_scene()
	await _wait(1.5)
	await _shot("demo_menu_second")
	await _press("Rooms")
	await _wait(1.0)
	await _shot("demo_rooms")
	await _press("Room1")
	await _wait(0.4)
	_expect_node("UpsellScreen")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	RunRequest.forced_seed = DEMO_SEED
	await _press("Start")
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	_expect(not game.sim.setup.allows_toy(ToyCatalog.Toy.PLANE), "the demo has no planes")
	await _bot_run(game, DEMO_BOT_SEED, "demo")
	_expect(game.sim.phase == TdSim.Phase.WON, "the bot wins the demo")
	await _wait(3.0)
	await _take_gift()
	_expect_node("UpsellScreen")
	await _shot("demo_win_upsell")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _shot("demo_results")
	# Everything free is done: the big card points at the full game.
	Save.data["rooms"]["bedroom"]["rung"] = LadderCatalog.FREE_MAX
	for index: int in PuzzleCatalog.FREE:
		MetaProgress.record_puzzle(Save.data, PuzzleCatalog.ids()[index], false)
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _shot("demo_menu_done")
	await _press("Next")
	await _wait(0.5)
	_expect_node("UpsellScreen")


## Every variant of every toy on one rug, the branch cards, then all bugs, in every room.
func _looks() -> void:
	await _wait(0.5)
	for room: int in RoomCatalog.COUNT:
		Save.data["profile"]["best_wave"] = 20
		for id: String in RoomCatalog.IDS:
			Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0, "losses": 0}
		RunRequest.forced_seed = ROOM_SEED
		RunRequest.room = room
		SceneRouter.go_to_game()
		await _wait(2.4)
		var game: Game = _game()
		if game == null:
			return
		await _shot("looks_room_%d" % room)
		for kind: int in EnemyCatalog.COUNT:
			_show_bug(game, kind)
		await _wait(0.2)
		await _shot("looks_bugs_%d" % room)
		for slot: int in game.sim.enemies.count:
			game.sim.enemies.alive[slot] = 0
		_place_all_toys(game)
		await _wait(1.0)
		await _shot("looks_toys_%d" % room)
		if room == RoomCatalog.Room.BEDROOM:
			await _slovak_cards(game)


func _place_all_toys(game: Game) -> void:
	for toy: int in ToyCatalog.COUNT:
		for column: int in ToyCatalog.VARIANTS:
			var cell: Vector2i = Vector2i(column * 2, 1 + toy)
			game.sim.grid.place([cell], (toy + column) % 6, -1, 0)
			var tower: TdTower = TdTower.new()
			tower.toy = toy
			tower.level = ToyCatalog.level_of(column)
			tower.branch = ToyCatalog.branch_of(column)
			tower.cell = cell
			tower.aim = tower.center() + Vector2(0.4, 1.0)
			game.sim.combat.add(tower)
	game.room.refresh()


## A healthy bug, a champion and a hurt one (a snail without shell, a rolled woodlouse).
func _show_bug(game: Game, kind: int) -> void:
	var enemies: TdEnemies = game.sim.enemies
	var left: float = 0.8 if kind < 11 else 6.4
	for copy: int in 3:
		var slot: int = enemies.spawn(
			kind, left + float(copy) * 1.7, 0.8 + float(kind % 11) * 1.32, 0
		)
		if copy == 1:
			TdHabits.make_champion(enemies, slot)
		elif copy == 2:
			enemies.shell[slot] = 0
			enemies.hp[slot] *= 0.5
			if kind == EnemyCatalog.Kind.WOODLOUSE:
				enemies.guard[slot] = EnemyCatalog.CURL_DAMAGE


## The longest texts: the branch cards of every toy in Slovak.
func _slovak_cards(game: Game) -> void:
	Settings.set_language("sk")
	for toy: int in ToyCatalog.COUNT:
		game.build.tap_cell(game.sim.combat.towers[toy * ToyCatalog.VARIANTS].cell)
		await _wait(0.2)
		await _shot("looks_cards_%s" % ToyCatalog.IDS[toy])
		game.build.cancel()
	Settings.set_language(_language)


## The release checklist pictures: every settings row, the credits, the end of the demo, a
## boss wave late in the game and the results of an endless run. Runs are played without
## drawing until near their end.
func _release() -> void:
	await _wait(1.0)
	await _press("Settings")
	await _wait(0.5)
	_expect_node("SettingsScreen")
	await _shot("settings_top")
	for page: int in 3:
		for step: int in 6:
			await _key(KEY_DOWN)
		await _wait(0.2)
		await _shot("settings_down_%d" % (page + 1))
	# The last row is below the fold: focus scrolls to it, as a pad would.
	_find("Credits").grab_focus()
	await _wait(0.3)
	await _shot("settings_bottom")
	await _key(KEY_ENTER)
	await _wait(0.5)
	_expect_node("CreditsScreen")
	await _shot("credits")
	for step: int in 12:
		await _key(KEY_DOWN)
	await _wait(0.2)
	await _shot("credits_scrolled")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _release_demo_end()
	if _failed:
		return
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	for hint: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "wagon", "upgrade", "door"
	]:
		MetaProgress.mark_hint(Save.data, hint)
	for id: String in RoomCatalog.IDS:
		Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0, "losses": 0}
	await _release_boss(RoomCatalog.Room.ATTIC)
	if _failed:
		return
	MetaProgress.record_endless(Save.data, RoomCatalog.Room.KITCHEN, 12, 1500, "2026-12-01")
	RunRequest.mode = RunRequest.Mode.ENDLESS
	RunRequest.room = RoomCatalog.Room.KITCHEN
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.plan.endless, "the endless run started")
	# The head start opens the sticker picker on screen: pick there, as a player does.
	if game.sticker_picker() != null:
		await _key(KEY_ENTER)
		await _wait(0.4)
	_quiet_waves(game, TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER), 8)
	await _bot_run(game, LATE_BOT_SEED, "endless")
	await _wait(3.0)
	_expect_node("Goal")
	await _shot("results_endless")


## Plays the build phases and waves without drawing them, up to the build phase of a wave.
func _quiet_waves(game: Game, bot: TdBot, until_wave: int) -> void:
	while game.sim.wave < until_wave and not game.sim.is_over():
		if game.sim.phase == TdSim.Phase.BUILD:
			bot.play_build(game.sim)
			game.sim.start_wave()
		game.sim.step()
		game.sim.events.clear()
	game.room.refresh()
	game.build.reset()
	game.build.changed.emit()


func _release_demo_end() -> void:
	var full: Entitlements = Platform.entitlements
	Platform.entitlements = Entitlements.new(
		Platform.backend, Platform.iap, Entitlements.Model.PREMIUM, true, {}, ""
	)
	RunRequest.reset()
	RunRequest.forced_seed = DEMO_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	# A bot seed that wins this very run, tried on copies first.
	var bot_seed: int = DEMO_BOT_SEED
	for candidate: int in range(DEMO_BOT_SEED, DEMO_BOT_SEED + 16):
		var copy: TdSim = TdSim.from_dict(game.sim.to_dict())
		TdBot.new(candidate, TdBot.Style.MAZER).run(copy)
		if copy.phase == TdSim.Phase.WON:
			bot_seed = candidate
			break
	var bot: TdBot = TdBot.new(bot_seed, TdBot.Style.MAZER)
	_quiet_waves(game, bot, WaveTable.COUNT)
	game.bot = bot
	game.time_boost = 4
	await _until(func() -> bool: return game.results() != null, 120.0)
	await _wait(3.0)
	await _take_gift()
	if game.sim.phase == TdSim.Phase.WON:
		_expect_node("UpsellScreen")
	await _shot("demo_end")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _shot("demo_end_results")
	Platform.entitlements = full


func _release_boss(room: int) -> void:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	var bot: TdBot = TdBot.new(_winning_seed(room, ROOM_SEED, LATE_BOT_SEED), TdBot.Style.MAZER)
	_quiet_waves(game, bot, WaveTable.COUNT)
	if game.sim.is_over():
		_fail("the bot lost before the boss wave")
		return
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.start_wave()
	var id: String = RoomCatalog.IDS[room]
	for picture: int in LATE_TICKS.size():
		game.fast_forward(LATE_TICKS[picture])
		await _wait(0.8)
		await _shot("boss_%s_%d" % [id, picture + 1])
