extends PlaytestHand
## Scripted visual playtest. Plays the game with simulated mouse, keyboard and gamepad
## events and saves a PNG after each step to out/autoplay/. Needs a real window (not
## --headless): the screenshots come from the rendered viewport.
##
##   tools\autoplay.cmd [WxH] [smoke|play|demo|looks]
##   godot --path . --resolution 540x960 -- --autoplay=play
##
## Every scenario with "-sk" at the end walks in Slovak.
## smoke: menu, settings, the first bricks and toys, one wave, pause, back to the menu.
## play:  smoke, then resume from the save, lose a run, spend stars on the toy shelf and
##        win a whole run with the bot building at 8x speed, then the kitchen, the daily,
##        the endless and the weekly run, the puzzle boxes and the achievements.
## demo:  the free version from the first start to the point where only the full game is left.
## looks: every toy variant side by side and the kitchen, for a quick look at the art.
## Exit code 0 means every step saw what it expected.

const SETTINGS_PATH: String = "user://autoplay_settings.cfg"
const SAVE_PATH: String = "user://autoplay_save.json"
const WIN_SEED: int = 1002
const WIN_BOT_SEED: int = 79
const DEMO_SEED: int = 1008
const DEMO_BOT_SEED: int = 85
const KITCHEN_SEED: int = 1002
const KITCHEN_BOT_SEED: int = 79

## Scenario name from --autoplay=NAME, with "-sk" at the end the same in Slovak.
var argument: String = "smoke"
var _language: String = "en"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	# Keeps Godot from importing the screenshots as project assets.
	FileAccess.open("res://out/.gdignore", FileAccess.WRITE).close()
	# Never touch the developer's real settings and save.
	for path: String in [SETTINGS_PATH, SAVE_PATH, SAVE_PATH + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Settings.use_path(SETTINGS_PATH)
	_language = "sk" if argument.ends_with("-sk") else "en"
	argument = argument.trim_suffix("-sk")
	Settings.set_language(_language)
	Save.use_path(SAVE_PATH)
	await _wait(0.3)
	get_tree().reload_current_scene()
	if argument == "looks":
		await _looks()
	elif argument == "demo":
		await _demo()
	else:
		await _smoke()
	if argument == "play" and not _failed:
		await _play()
	if argument == "play" and not _failed:
		await _modes()
	if not _failed:
		print("AUTOPLAY OK: %d screenshots in %s" % [_shot_index, OUT_DIR])
	get_tree().quit(1 if _failed else 0)


func _smoke() -> void:
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu")
	await _key(KEY_DOWN)
	await _pad(JOY_BUTTON_DPAD_DOWN)
	await _shot("menu_gamepad_focus")
	await _press("Shelf")
	await _wait(0.5)
	_expect_node("ShelfScreen")
	await _shot("shelf_empty")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Settings")
	await _wait(0.5)
	_expect_node("SettingsScreen")
	await _shot("settings")
	for step: int in 9:
		await _key(KEY_DOWN)
	await _key(KEY_RIGHT)
	await _wait(0.3)
	await _shot("settings_slovak")
	await _key(KEY_LEFT)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node_gone("SettingsScreen")
	await _press("Next")
	await _wait(1.2)
	_expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	await _shot("game_first_tip")
	# Drag the first brick offer onto the rug with the mouse.
	var card: Vector2 = _center(game.hud.cards[0])
	var target: Vector2 = _cell_point(game, Vector2i(5, 5))
	await _mouse_button(card, true)
	for step: int in 8:
		await _mouse_move(card.lerp(target, float(step + 1) / 8.0))
	await _shot("brick_dragging")
	await _mouse_button(target, false)
	_expect(game.build.mode == BuildInput.Mode.PIECE, "piece is held after the drag")
	# A tap on the ghost turns it.
	await _click(_cell_point(game, game.build.origin))
	await _shot("brick_turned")
	await _click(_center(game.hud.confirm_button))
	_expect(game.sim.grid.brick_count() > 0, "first brick placed with the mouse")
	await _wait(0.5)
	await _shot("brick_placed")
	# Undo gives the same offer back; place it again.
	await _click(_center(game.hud.undo_button))
	_expect(game.sim.grid.brick_count() == 0, "undo took the brick back")
	await _mouse_button(card, true)
	await _mouse_move(target)
	await _mouse_button(target, false)
	await _click(_center(game.hud.confirm_button))
	_expect(game.sim.grid.brick_count() > 0, "brick placed again after the undo")
	# The second brick with the keyboard.
	await _key(KEY_ENTER)
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_LEFT)
	await _key(KEY_SHIFT)
	await _shot("brick_keyboard")
	var before: int = game.sim.grid.brick_count()
	await _key(KEY_ENTER)
	for way: Key in [KEY_RIGHT, KEY_DOWN, KEY_LEFT]:
		if game.sim.grid.brick_count() == before:
			# The spot was not free: move away and place again.
			for step: int in 3:
				await _key(way)
			await _key(KEY_ENTER)
	_expect(game.sim.grid.brick_count() > before, "second brick placed with the keyboard")
	await _wait(0.4)
	# A toy with the mouse: tap the toy, then a brick.
	await _click(_center(game.hud.toy_buttons[ToyCatalog.Toy.SOLDIER]))
	await _mouse_move(_cell_point(game, _brick_cell(game, 0), true))
	await _wait(0.2)
	await _shot("toy_ghost")
	await _click(_cell_point(game, _brick_cell(game, 0), true))
	await _click(_cell_point(game, _brick_cell(game, 1), true))
	_expect(game.sim.combat.towers.size() == 2, "two toys bought with the mouse")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _shot("toys_placed")
	await _click(_center(game.hud.start_button))
	_expect(game.sim.phase == TdSim.Phase.WAVE, "wave started")
	await _wait(5.0)
	await _shot("wave_one")
	await _click(_center(game.hud.speed_button))
	game.time_boost = 3
	await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 60.0)
	game.time_boost = 1
	await _wait(0.6)
	await _shot("wave_cleared")
	# Pick a toy on the rug and upgrade it.
	await _click(_cell_point(game, game.sim.combat.towers[0].cell, true))
	_expect(game.build.selected != null, "toy selected")
	await _shot("toy_selected")
	await _click(_center(game.hud.branch_a))
	await _click(_center(game.hud.close_button))
	# Gamepad: cursor on the rug.
	await _pad(JOY_BUTTON_X)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _shot("gamepad_cursor")
	await _pad(JOY_BUTTON_B)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("PauseMenu")
	await _shot("pause")
	await _key(KEY_DOWN)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(0.5)
	await _shot("pause_confirm")
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu_with_saved_run")


func _play() -> void:
	# Resume the saved run.
	var saved_bricks: int = (
		TdSim
		. from_dict(SimJson.dict_of(MetaProgress.saved_run(Save.data).get("sim")))
		. grid
		. brick_count()
	)
	await _key(KEY_ENTER)
	await _wait(1.2)
	_expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.wave == 2, "resumed in wave 2")
	_expect(game.sim.grid.brick_count() == saved_bricks, "bricks restored from the save")
	_expect(game.sim.combat.towers.size() == 2, "toys restored from the save")
	await _shot("resumed_run")
	# Lose: start the waves without building anything more.
	game.time_boost = 6
	var seen_sticker: bool = false
	while game.results() == null and not _failed:
		if game.sticker_picker() != null:
			if not seen_sticker:
				seen_sticker = true
				await _wait(0.4)
				await _shot("sticker_choice")
			await _key(KEY_ENTER)
			await _wait(0.3)
		elif game.sim.phase == TdSim.Phase.BUILD:
			game.start_wave()
		await _wait(0.25)
	_expect(game.sim.phase == TdSim.Phase.LOST, "the unattended run is lost")
	await _wait(2.0)
	await _shot("results_lost")
	_expect(MetaProgress.stars(Save.data) > 0, "a lost run still earns stars")
	# Spend the stars on the toy shelf.
	var stars: int = MetaProgress.stars(Save.data)
	Save.data["profile"]["stars"] = maxi(stars, 6)
	# With enough stars the shelf is the big button, otherwise one of the small ones.
	var small: Control = _find("Shelf")
	await _press("Shelf" if small.visible else "Next")
	await _wait(0.5)
	_expect_node("ShelfScreen")
	await _key(KEY_ENTER)
	await _wait(0.4)
	_expect(MetaProgress.is_unlocked(Save.data, "stud_coin"), "coin studs bought with stars")
	await _shot("shelf_bought")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	# The friendly upsell screen (shown by itself after a win in the free version).
	game.results().open_upsell()
	await _wait(0.6)
	await _shot("upsell")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	# Play again and win: everything unlocked, the bot builds, 8x speed.
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	RunRequest.forced_seed = WIN_SEED
	await _click(_center(game.results().again_button()))
	await _wait(1.5)
	_expect_scene("Game")
	game = _game()
	if game == null:
		return
	await _shot("parcel_at_the_start")
	await _bot_run(game, WIN_BOT_SEED, "bedroom")
	_expect(game.sim.phase == TdSim.Phase.WON, "the bot wins the unlocked run")
	await _wait(3.0)
	await _shot("results_won")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu_after_win")
	await _room_select()
	if _failed:
		return
	# The daily run.
	await _press("Challenges")
	await _wait(0.5)
	_expect_node("ChallengesScreen")
	await _shot("challenges")
	await _press("Daily")
	await _wait(1.5)
	_expect_scene("Game")
	game = _game()
	if game == null:
		return
	_expect(not game.start.daily_key.is_empty(), "daily run has a date")
	game.time_boost = 8
	while game.results() == null and not _failed:
		if game.sticker_picker() != null:
			await _key(KEY_ENTER)
		elif game.sim.phase == TdSim.Phase.BUILD:
			game.start_wave()
		await _wait(0.2)
	await _wait(2.0)
	await _shot("results_daily")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)


## The room select screen, then a whole run in the kitchen with the bot.
func _room_select() -> void:
	await _press("Rooms")
	await _wait(1.2)
	_expect_node("RoomSelectScreen")
	await _shot("rooms")
	var rooms: RoomSelectScreen = get_tree().root.find_child("RoomSelectScreen", true, false)
	if rooms == null:
		return
	await _click(_center(rooms.harder_button()))
	await _shot("rooms_step_one")
	await _click(_center(rooms.easier_button()))
	await _click(_center(rooms.card(RoomCatalog.Room.KITCHEN)))
	await _wait(0.3)
	await _shot("rooms_kitchen")
	RunRequest.forced_seed = KITCHEN_SEED
	await _click(_center(rooms.start_button()))
	await _wait(1.6)
	_expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.room == RoomCatalog.Room.KITCHEN, "the kitchen run started")
	await _shot("kitchen_start")
	await _bot_run(game, KITCHEN_BOT_SEED, "kitchen")
	await _wait(3.0)
	await _shot("results_kitchen")
	game.results().open_stats()
	await _wait(0.6)
	_expect_node("StatsScreen")
	await _shot("stats")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	_expect_scene("MainMenu")
	await _shot("menu_kitchen")


## The endless and the weekly run, the puzzle boxes, the achievements.
func _modes() -> void:
	await _press("Rooms")
	await _wait(1.0)
	await _press("Endless")
	await _shot("rooms_endless")
	RunRequest.forced_seed = WIN_SEED
	await _press("Start")
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.plan.endless, "the endless run started")
	await _shot("endless_start")
	await _key(KEY_ENTER)
	await _wait(0.4)
	await _bot_run(game, WIN_BOT_SEED, "endless")
	await _wait(3.0)
	await _shot("results_endless")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _press("Challenges")
	await _wait(0.4)
	await _press("Weekly")
	await _wait(1.6)
	game = _game()
	if game == null:
		return
	_expect(not game.sim.plan.twists.is_empty(), "the weekly run has twists")
	await _shot("weekly_start")
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	await _shot("weekly_pause")
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	await _bot_run(game, WIN_BOT_SEED, "weekly")
	await _wait(3.0)
	await _shot("results_weekly")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _puzzles()
	if _failed:
		return
	for id: String in PuzzleCatalog.ids():
		MetaProgress.record_puzzle(Save.data, id, id.length() > 9)
	get_tree().reload_current_scene()
	await _wait(1.2)
	await _press("Puzzles")
	await _wait(0.5)
	await _shot("puzzles_all_solved")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Trophies")
	await _wait(0.5)
	_expect_node("AchievementsScreen")
	await _shot("achievements")
	for step: int in 8:
		await _key(KEY_DOWN)
	await _shot("achievements_scrolled")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _shot("menu_end")
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("ConfirmDialog")
	await _shot("quit_confirm")


## The first box by hand (a failed try, hints, solved), then a look at all the others.
func _puzzles() -> void:
	await _press("Puzzles")
	await _wait(0.5)
	_expect_node("PuzzleScreen")
	await _shot("puzzles")
	await _press("Puzzle0")
	await _wait(1.5)
	var game: Game = _game()
	if game == null or not game.sim is TdPuzzleSim:
		_fail("the puzzle box did not open")
		return
	var box: TdPuzzleSim = game.sim
	await _shot("puzzle_start")
	await _click(_center(game.hud.start_button))
	game.time_boost = 4
	await _until(func() -> bool: return box.phase == TdSim.Phase.LOST, 30.0)
	await _wait(0.3)
	await _shot("puzzle_lost")
	await _until(func() -> bool: return box.phase == TdSim.Phase.BUILD, 5.0)
	game.time_boost = 1
	await _click(_center(game.hud.hint_button))
	await _shot("puzzle_hint_text")
	await _click(_center(game.hud.hint_button))
	await _shot("puzzle_hint_brick")
	var row: Vector4i = game.build.hint_brick
	game.build.pick_piece(box.brick_offer.find(box.puzzle.pieces[row.x]))
	await _wait(0.2)
	await _click(_center(game.hud.confirm_button))
	_expect(box.brick_offer.size() == box.puzzle.pieces.size() - 1, "hinted brick placed")
	box.apply_layout(box.puzzle.solution_bricks, box.puzzle.solution_toys)
	game.build.changed.emit()
	game.build.update_view()
	await _wait(0.5)
	await _shot("puzzle_built")
	await _click(_center(game.hud.start_button))
	await _wait(4.0)
	await _shot("puzzle_wave")
	game.time_boost = 6
	await _until(func() -> bool: return box.phase == TdSim.Phase.WON, 30.0)
	await _wait(0.8)
	_expect_node("PuzzleDoneScreen")
	await _shot("puzzle_solved")
	for index: int in [4, 8, 13, 14]:
		Save.data["puzzles"][PuzzleCatalog.ids()[index - 1]] = 2
		RunRequest.mode = RunRequest.Mode.PUZZLE
		RunRequest.puzzle = index
		SceneRouter.go_to_game()
		await _wait(1.6)
		game = _game()
		if game == null:
			return
		box = game.sim
		await _shot("puzzle_%02d_start" % (index + 1))
		box.apply_layout(box.puzzle.solution_bricks, box.puzzle.solution_toys)
		game.build.changed.emit()
		game.build.update_view()
		await _wait(0.5)
		await _click(_center(game.hud.start_button))
		await _wait(5.0)
		await _shot("puzzle_%02d_wave" % (index + 1))
		game.time_boost = 6
		await _until(func() -> bool: return box.phase != TdSim.Phase.WAVE, 60.0)
		_expect(box.phase == TdSim.Phase.WON, "%s is solved" % box.puzzle.id)
		await _wait(0.8)
	await _press("ToMenu")
	await _wait(1.5)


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
	await _press("Endless")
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


## Every variant of every toy on one rug, the branch cards, then the bugs in a row.
func _looks() -> void:
	await _wait(0.5)
	RunRequest.forced_seed = KITCHEN_SEED
	for room: int in RoomCatalog.COUNT:
		Save.data["profile"]["best_wave"] = 20
		Save.data["rooms"] = {"bedroom": {"best_wave": 20, "wins": 1, "rung": 0}}
		RunRequest.room = room
		SceneRouter.go_to_game()
		await _wait(1.6)
		var game: Game = _game()
		if game == null:
			return
		await _shot("looks_room_%d" % room)
		for toy: int in ToyCatalog.COUNT:
			for column: int in ToyCatalog.VARIANTS:
				var cell: Vector2i = Vector2i(1 + column * 2, 1 + toy + (toy + 1) / 2)
				game.sim.grid.place([cell], (toy + column) % 6, -1, 0)
				var tower: TdTower = TdTower.new()
				tower.toy = toy
				tower.level = ToyCatalog.level_of(column)
				tower.branch = ToyCatalog.branch_of(column)
				tower.cell = cell
				tower.aim = tower.center() + Vector2(0.4, 1.0)
				game.sim.combat.add(tower)
		game.room.refresh()
		await _wait(1.0)
		await _shot("looks_toys_%d" % room)
		if room == RoomCatalog.Room.BEDROOM:
			await _slovak_cards(game)
		for kind: int in EnemyCatalog.COUNT:
			for copy: int in 3:
				var slot: int = game.sim.enemies.spawn(
					kind, 1.0 + float(copy) * 3.4, 0.8 + float(kind) * 1.3, 0
				)
				game.sim.enemies.target_cell[slot] = 0
				if copy == 1:
					game.sim.enemies.make_champion(slot)
				if copy == 2:
					game.sim.enemies.shell[slot] = 0
					game.sim.enemies.hp[slot] *= 0.5
		await _wait(0.2)
		await _shot("looks_bugs_%d" % room)


## The longest texts: the branch cards of every toy in Slovak.
func _slovak_cards(game: Game) -> void:
	Settings.set_language("sk")
	for toy: int in ToyCatalog.COUNT:
		game.build.tap_cell(game.sim.combat.towers[toy * ToyCatalog.VARIANTS].cell)
		await _wait(0.2)
		await _shot("looks_cards_%s" % ToyCatalog.IDS[toy])
		game.build.cancel()
	Settings.set_language(_language)
