extends PlaytestRoad
## Scripted visual playtest. Plays the game with simulated mouse, keyboard and gamepad
## events and saves a PNG after each step to out/autoplay/. Needs a real window (not
## --headless): the screenshots come from the rendered viewport.
##
##   tools\autoplay.cmd [WxH] [smoke|play|demo|looks|first|late]
##   godot --path . --resolution 540x960 -- --autoplay=play
##
## Every scenario with "-sk" at the end walks in Slovak, with "-still" in reduced motion.
## smoke: menu, settings, the first bricks and toys, one wave, pause, back to the menu.
## play:  smoke, then resume from the save, lose a run, spend stars on the toy shelf and
##        win a whole run with the bot building at 8x speed, then the other rooms, the daily,
##        the endless and the weekly run, the puzzle boxes and the achievements.
## demo:  the free version from the first start to the point where only the full game is left.
## first: the first quarter of an hour on a fresh save, played like a beginner.
## late:  the last wave of every room, to judge how readable a full rug is.
## modes: the second half of play: the daily, an endless and a weekly run, the puzzle boxes.
## endgame: a veteran's menu pages, the garden boss and ending, a weekly run, endless wave 31,
##        the end of the demo (PlaytestEndgame).
## story: the whole game in one sitting on one save, from the first launch to the ending, then
##        endless past wave 25 (PlaytestStory), about half an hour.
## touch: fingers only in portrait; pad: a gamepad only from the menu to the results
##        (PlaytestHands). padwin: a whole run won with a gamepad only (PlaytestPadWin).
## road:  a toy after a run, the goals of the menu, deeds, the short night (PlaytestRoad).
## maze:  the maze that moves: lifts, the woodworm and the rooms (PlaytestMaze).
## looks: every toy variant side by side and the kitchen, for a quick look at the art.
## moments: frame sequences of an upgrade, a boss arriving and falling and the paper scraps
##        (tools\autoplay.cmd 1920x1080 moments runs it with a fixed frame time).
## kit, together, together_POT, filmtogether, reeltogether: see PlaytestTogether.
## Exit code 0 means every step saw what it expected.

const SETTINGS_PATH: String = "user://autoplay_settings.cfg"
const SAVE_PATH: String = "user://autoplay_save.json"
const WIN_SEED: int = 1007
const WIN_BOT_SEED: int = 84
const ROOM_BOT_SEED: int = 79

## Scenario name from --autoplay=NAME, with "-sk" at the end the same in Slovak.
var argument: String = "smoke"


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
	Settings.set_reduced_motion(argument.contains("-still"))
	argument = argument.replace("-still", "")
	_language = "sk" if argument.ends_with("-sk") else "en"
	_scan_text = _language == "sk"
	argument = argument.trim_suffix("-sk")
	Settings.set_language(_language)
	Save.use_path(SAVE_PATH)
	# The mouse of whoever works on this PC must not reach the window: a motion between press and
	# release takes the pointer off the button, and the click is lost.
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	await _wait(0.3)
	get_tree().reload_current_scene()
	# Only these choose six toys; every other walk shows the whole box.
	RunRequest.all_toys = not (argument in ["kit", "story"])
	if argument == "kit":
		await _kit()
	elif argument.begins_with("together"):
		await _together(argument.trim_prefix("together_"))
	elif argument.begins_with("reeltogether"):
		await _film_together(true, argument.trim_prefix("reeltogether").trim_prefix("_"))
	elif argument == "filmtogether":
		await _film_together()
	elif argument == "looks":
		await _looks()
	elif argument == "moments":
		await _moments()
	elif argument == "demo":
		await _demo()
	elif argument == "first":
		await _first()
	elif argument == "late":
		await _late()
	elif argument == "release":
		await _release()
	elif argument == "modes":
		await _modes_only()
	elif argument == "endgame":
		await _endgame()
	elif argument == "gallery":
		await _gallery()
	elif argument == "gallerylife":
		await _gallery_life()
	elif argument == "film":
		await _film()
	elif argument == "filmlong":
		await _film_long()
	elif argument == "cards":
		await _gallery_cards()
	elif argument == "evening":
		await _gallery_evening()
	elif argument == "cardpages":
		await _gallery_card_pages()
	elif argument == "filmcards":
		await _film_evening()
	elif argument == "acts":
		await _gallery_acts()
	elif argument == "gallerycrowd":
		await _gallery_crowd()
	elif argument == "galleryrooms":
		await _gallery(true)
	elif argument == "touch":
		await _touch_walk()
	elif argument == "padwin":
		await _pad_win()
	elif argument == "night":
		await _night()
	elif argument.begins_with("mazeruns"):
		await _maze_runs(argument.trim_prefix("mazeruns").trim_prefix("-"))
	elif argument.begins_with("maze"):
		await _maze(argument.trim_prefix("maze"))
	elif argument == "road":
		await _road()
	elif argument == "story":
		await _story()
	elif argument == "pad":
		await _pad_walk()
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
	await _expect_scene("MainMenu")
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
	for step: int in 10:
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
	await _expect_scene("Game")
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
	# A bug under the mouse gets the finger, then the speed bar of the tray.
	await _flick_first(game)
	await _shot("flick")
	await _click(_center(game.hud.pace_button))
	_expect(Game.chosen_speed == 2, "the speed bar makes the game faster")
	game.time_boost = 3
	await _until(func() -> bool: return game.sim.phase != TdSim.Phase.WAVE, 60.0)
	game.time_boost = 1
	await _wait(0.6)
	await _shot("wave_cleared")
	# Pick a toy on the rug and upgrade it.
	await _click(_cell_point(game, game.sim.combat.towers[0].cell, true))
	_expect(game.build.selected != null, "toy selected")
	await _shot("toy_selected")
	await _click(_center(game.hud.tower.branch_a))
	await _click(_center(game.hud.tower.close_button))
	# Gamepad: cursor on the rug.
	await _pad(JOY_BUTTON_X)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _shot("gamepad_cursor")
	await _pad(JOY_BUTTON_B)
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("PauseMenu")
	await _shot("pause")
	# Resume, restart, settings, main menu.
	for step: int in 3:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(0.5)
	await _shot("pause_confirm")
	await _key(KEY_RIGHT)
	await _key(KEY_ENTER)
	await _wait(1.5)
	await _expect_scene("MainMenu")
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
	await _expect_scene("Game")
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
	await _take_gift()
	await _shot("results_lost")
	_expect(MetaProgress.stars(Save.data) > 0, "a lost run still earns stars")
	# Spend the stars on the toy shelf.
	var stars: int = MetaProgress.stars(Save.data)
	Save.data["profile"]["stars"] = maxi(stars, 6)
	await _press("Shelf")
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
	await _play_again(game.results())
	await _wait(1.5)
	await _expect_scene("Game")
	game = _game()
	if game == null:
		return
	await _shot("parcel_at_the_start")
	await _bot_run(game, _winning_seed(0, WIN_SEED, WIN_BOT_SEED), "bedroom")
	_expect(game.sim.phase == TdSim.Phase.WON, "the bot wins the unlocked run")
	await _wait(3.0)
	await _take_gift()
	await _shot("results_won")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _expect_scene("MainMenu")
	await _shot("menu_after_win")
	await _room_select()
	if not _failed:
		await _daily()


## The second half of play from a save that has won every room.
func _modes_only() -> void:
	await _wait(1.0)
	_veteran_save()
	Save.data["puzzles"] = {}
	get_tree().reload_current_scene()
	await _wait(1.5)
	await _daily()
	if not _failed:
		await _modes()


func _daily() -> void:
	await _press("Challenges")
	await _wait(0.5)
	_expect_node("ChallengesScreen")
	await _shot("challenges")
	await _press("Daily")
	await _wait(1.5)
	await _expect_scene("Game")
	var game: Game = _game()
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
	await _take_gift()
	await _shot("results_daily")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)


## The room select screen, then a whole run with the bot in every room behind the bedroom.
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
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	for room: int in range(RoomCatalog.Room.KITCHEN, RoomCatalog.COUNT):
		await _room_run(room)
		if _failed:
			return


func _room_run(room: int) -> void:
	var id: String = RoomCatalog.IDS[room]
	await _press("Rooms")
	await _wait(1.0)
	var rooms: RoomSelectScreen = get_tree().root.find_child("RoomSelectScreen", true, false)
	if rooms == null:
		_fail("the room select screen did not open")
		return
	await _click(_center(rooms.card(room)))
	await _wait(0.3)
	await _shot("rooms_%s" % id)
	RunRequest.forced_seed = ROOM_SEED
	await _click(_center(rooms.start_button()))
	await _wait(1.6)
	await _expect_scene("Game")
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.room == room, "the %s run started" % id)
	await _shot("%s_start" % id)
	await _bot_run(game, _winning_seed(room, ROOM_SEED, ROOM_BOT_SEED), id)
	if room == RoomCatalog.Room.GARDEN:
		_expect(game.sim.phase == TdSim.Phase.WON, "the bot sees the ending")
	await _wait(3.0)
	await _take_gift()
	await _shot("results_%s" % id)
	if room == RoomCatalog.Room.KITCHEN:
		game.results().open_stats()
		await _wait(0.6)
		_expect_node("StatsScreen")
		await _shot("stats")
		await _key(KEY_ESCAPE)
		await _wait(0.3)
	# Won or lost, the walk goes on through the next door.
	var opened: Array = Save.data["opened"]
	opened.append("endless")
	if room + 1 < RoomCatalog.COUNT:
		opened.append("room:%s" % RoomCatalog.IDS[room + 1])
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _expect_scene("MainMenu")
	await _shot("menu_%s" % id)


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
	await _take_gift()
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
	await _take_gift()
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
	for step: int in 16:
		await _key(KEY_DOWN)
	await _shot("achievements_scrolled")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _shot("menu_end")
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("ConfirmDialog")
	await _shot("quit_confirm")


## Points at the first bug on the rug and clicks: it flies back.
func _flick_first(game: Game) -> void:
	for attempt: int in 40:
		for slot: int in game.sim.enemies.count:
			if not game.sim.enemies.is_alive(slot):
				continue
			var at: Vector2 = game.room.screen_fraction(
				game.room.enemies.spot(slot) + Vector3(0.0, FlickAim.BODY, 0.0)
			)
			await _mouse_move(at * get_viewport().get_visible_rect().size)
			await _click(at * get_viewport().get_visible_rect().size)
			if game.sim.flicks.charges < TdFlick.MOST:
				return
		await _wait(0.25)
	_fail("no bug could be flicked")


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
	for index: int in [8, 14, 19, 24, 26, 30, 33, 38, 39]:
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
