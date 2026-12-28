class_name PlaytestEndgame
extends PlaytestMoments
## What a player meets after many hours, for an audit of the late game: the menu pages of a
## long-played save, the boss and the ending of the garden, a weekly run with its rules, the
## pause and its settings, an endless run past wave 30 and the end of the demo. Big moments
## are recorded in motion as well (tools\autoplay.cmd 1920x1080 endgame).

const ENDGAME_SEED: int = 1002
## The endless run is drawn from this wave on.
const DEEP_WAVE: int = 31


func _endgame() -> void:
	await _wait(1.0)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MOMENT_DIR))
	_veteran_save()
	get_tree().reload_current_scene()
	await _wait(1.5)
	await _shot("end_menu")
	await _end_pages()
	if _failed:
		return
	await _end_garden()
	if _failed:
		return
	await _end_weekly()
	if _failed:
		return
	await _end_endless()
	if _failed:
		return
	await _end_demo()


## Every room won, most achievements, records of weeks of play.
func _veteran_save() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	Save.data["profile"]["stars"] = 140
	Save.data["profile"]["best_wave"] = 20
	for hint: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "wagon", "upgrade", "door", "maze"
	]:
		MetaProgress.mark_hint(Save.data, hint)
	var rungs: Array[int] = [7, 5, 4, 3, 1, 0]
	for room: int in RoomCatalog.COUNT:
		var id: String = RoomCatalog.IDS[room]
		Save.data["rooms"][id] = {
			"best_wave": 20, "wins": 3 + room, "rung": rungs[room], "losses": 4
		}
		MetaProgress.record_endless(
			Save.data, room, 14 + room * 3, 2400 + room * 500, "2026-12-0%d" % (room + 1)
		)
	for deed: int in [
		DeedCatalog.Deed.SHORT_WAY, DeedCatalog.Deed.ISLANDS, DeedCatalog.Deed.PANTRY
	]:
		MetaProgress.mark_deed(Save.data, deed)
	for index: int in 24:
		MetaProgress.record_puzzle(Save.data, PuzzleCatalog.ids()[index], index % 3 == 0)
	MetaProgress.add_record(Save.data, "pops", 6400)
	MetaProgress.add_record(Save.data, "bosses", 7)
	MetaProgress.add_record(Save.data, "waves", 300)
	AchievementBook.collect(Save.data)


## The rooms with the ladder and the endless tab, the challenges, the shelf, the achievements.
func _end_pages() -> void:
	await _press("Rooms")
	await _wait(1.2)
	var rooms: RoomSelectScreen = get_tree().root.find_child("RoomSelectScreen", true, false)
	if rooms == null:
		_fail("the room select screen did not open")
		return
	await _click(_center(rooms.card(RoomCatalog.Room.GARDEN)))
	await _wait(0.3)
	await _shot("end_rooms_garden")
	await _click(_center(rooms.endless_button()))
	await _wait(0.3)
	await _shot("end_rooms_endless")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Challenges")
	await _wait(0.5)
	await _shot("end_challenges")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Shelf")
	await _wait(0.5)
	await _shot("end_shelf")
	for step: int in 12:
		await _key(KEY_DOWN)
	await _shot("end_shelf_down")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Trophies")
	await _wait(0.5)
	await _shot("end_achievements")
	for step: int in 30:
		await _key(KEY_DOWN)
	await _shot("end_achievements_bottom")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Puzzles")
	await _wait(0.5)
	await _shot("end_puzzles")
	await _key(KEY_ESCAPE)
	await _wait(0.4)


## The last wave of the garden: the boss in motion, a kick of the wagon, the ending.
func _end_garden() -> void:
	var room: int = RoomCatalog.Room.GARDEN
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = ENDGAME_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	var bot: TdBot = TdBot.new(_winning_seed(room, ENDGAME_SEED, LATE_BOT_SEED), TdBot.Style.MAZER)
	_quiet_waves(game, bot, WaveTable.COUNT)
	if game.sim.is_over():
		_fail("the bot lost the garden before the boss wave")
		return
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(0.5)
	await _shot("end_garden_built")
	game.start_wave()
	var boss: int = -1
	var left: float = 40.0
	while boss < 0 and left > 0.0:
		await get_tree().process_frame
		left -= 1.0 / 60.0
		boss = _boss_slot(game)
	if boss < 0:
		_fail("no boss walked into the garden")
		return
	await _record("end_garden_boss_arrive", 2.0, game, _bug_at(game, boss))
	await _shot("end_garden_boss")
	game.fast_forward(240)
	await _wait(0.5)
	await _shot("end_garden_boss_later")
	game.bot = bot
	game.time_boost = 4
	while game.results() == null and not _failed:
		await _watch_the_house("end_garden")
		await _wait(0.1)
	await _wait(3.0)
	await _take_gift()
	await _shot("end_garden_results")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)


## The weekly run: its rules at the start, in the pause and in a wave; the settings of the pause.
func _end_weekly() -> void:
	RunRequest.reset()
	RunRequest.mode = RunRequest.Mode.WEEKLY
	RunRequest.forced_seed = ENDGAME_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	_expect(not game.sim.plan.twists.is_empty(), "the weekly run has twists")
	await _shot("end_weekly_start")
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, 12)
	game.sim.lives = 10
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.start_wave()
	game.fast_forward(200)
	await _wait(0.6)
	await _shot("end_weekly_wave")
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	_expect_node("PauseMenu")
	await _shot("end_pause")
	var pause: Node = get_tree().current_scene.find_child("PauseMenu", true, false)
	var settings: Button = _button_with_text(pause, "MENU_SETTINGS")
	if settings != null:
		settings.grab_focus()
		await _key(KEY_ENTER)
	await _wait(0.5)
	_expect_node("SettingsScreen")
	await _shot("end_pause_settings")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	# Restart asks first; no keeps the run.
	var restart: Button = _button_with_text(pause, "PAUSE_RESTART")
	if restart != null:
		restart.grab_focus()
		await _key(KEY_ENTER)
		await _wait(0.4)
		_expect_node("ConfirmDialog")
		await _shot("end_pause_restart")
		await _key(KEY_ESCAPE)
		await _wait(0.4)
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	_expect_node_gone("PauseMenu")


func _button_with_text(root: Node, key: String) -> Button:
	if root == null:
		return null
	for found: Node in root.find_children("*", "Button", true, false):
		var button: Button = found as Button
		if button != null and button.text == key:
			return button
	return null


## Endless in the garden past wave 30: the crowd in pictures and in motion, then the results.
func _end_endless() -> void:
	var room: int = RoomCatalog.Room.GARDEN
	RunRequest.reset()
	RunRequest.mode = RunRequest.Mode.ENDLESS
	RunRequest.room = room
	RunRequest.forced_seed = ENDGAME_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	if game.sticker_picker() != null:
		await _key(KEY_ENTER)
		await _wait(0.4)
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	# The way to wave 31 is not what is judged here.
	game.sim.lives = 999
	_quiet_waves(game, bot, DEEP_WAVE)
	game.sim.lives = 10
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(0.5)
	await _shot("end_endless_%d_built" % DEEP_WAVE)
	game.start_wave()
	for picture: int in LATE_TICKS.size():
		game.fast_forward(LATE_TICKS[picture])
		await _wait(0.8)
		await _shot("end_endless_%d_%d" % [DEEP_WAVE, picture + 1])
	await _record("end_endless_crowd", 2.0, game, _crowd(game))
	await _bot_run(game, LATE_BOT_SEED, "end_endless")
	await _wait(3.0)
	await _take_gift()
	await _shot("end_endless_results")
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)


## The end of the demo: the win, its upsell, the menu once everything free is done and the
## store button before the store page exists.
func _end_demo() -> void:
	await _release_demo_end()
	if _failed:
		return
	Platform.entitlements = Entitlements.new(
		Platform.backend, Platform.iap, Entitlements.Model.PREMIUM, true, {}, ""
	)
	var shelf: Array[String] = []
	for id: String in MetaCatalog.ids():
		if not MetaCatalog.needs_full_game(id):
			shelf.append(id)
	Save.data["unlocked"] = shelf
	Save.data["rooms"]["bedroom"]["rung"] = LadderCatalog.FREE_MAX
	for index: int in PuzzleCatalog.FREE:
		MetaProgress.record_puzzle(Save.data, PuzzleCatalog.ids()[index], false)
	MetaProgress.clear_run(Save.data)
	SceneRouter.go_to_menu()
	await _wait(1.6)
	await _shot("end_demo_menu_done")
	await _press("Next")
	await _wait(0.5)
	_expect_node("UpsellScreen")
	await _shot("end_demo_upsell")
	await _press("Buy")
	await _wait(0.4)
	await _shot("end_demo_store_button")
	await _wait(2.5)
	await _shot("end_demo_store_button_later")
