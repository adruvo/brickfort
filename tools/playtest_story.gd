class_name PlaytestStory
extends PlaytestPadWin
## The whole game in one sitting on one save: whatever the big card of the menu says, from the first
## launch to the ending, with the toys taken and the stars spent between the runs, and then an
## endless run in the garden past wave 25. A bot builds, the rest goes through the menus. The
## endless run cannot be lost before DEEPEST, because no bot gets that far by itself. Speed 3x.
##
##   tools\autoplay.cmd 1920x1080 story

const STORY_SEED: int = 1101
const MOST_RUNS: int = 20
const DEEPEST: int = 28
## Waves of which a picture is taken a few seconds in, in every run of the story.
const STORY_WAVES: Array[int] = [1, 2, 3, 5, 8, 12, 16, 20, 23, 25, 26, 27, 28]


func _story() -> void:
	Game.chosen_speed = 3
	await _wait(1.5)
	await _shot("menu")
	var runs: int = 0
	while MetaProgress.room_wins(Save.data, RoomCatalog.Room.GARDEN) == 0 and not _failed:
		var step: NextStep = NextStep.of(Save.data, true)
		if step.puzzle >= 0:
			# The boxes have their own walk.
			MetaProgress.record_puzzle(Save.data, PuzzleCatalog.id_of(step.puzzle), true)
			await _story_menu_again()
			continue
		runs += 1
		if runs > MOST_RUNS:
			_fail("no ending after %d runs" % MOST_RUNS)
			return
		await _story_step(step, runs)
	print("STORY ending after %d runs, %d toys" % [runs, _toys_owned()])
	if not _failed:
		await _shot("menu_after_the_ending")
		await _story_endless()


## One run from the big card of the menu and back to it.
func _story_step(step: NextStep, run: int) -> void:
	var label: String = "run%02d_%s" % [run, str(NextStep.Kind.keys()[step.kind]).to_lower()]
	RunRequest.forced_seed = STORY_SEED + run
	await _press("Next")
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.plan.deed == step.deed, "the run has the deed of the card")
	await _story_run(game, run, label)
	if _failed:
		return
	game = _game()
	var night: NightPlan = NightRun.plan_of(game.sim)
	print(
		(
			"STORY run %d %s %s wave %d lives %d %s"
			% [
				run,
				str(NextStep.Kind.keys()[step.kind]),
				RoomCatalog.IDS[game.sim.room],
				game.sim.wave + (night.waves_before if night != null else 0),
				game.sim.lives,
				"won" if game.sim.phase == TdSim.Phase.WON else "lost",
			]
		)
	)
	await _story_leave(game)
	await _shot("%s_menu" % label)


func _story_menu_again() -> void:
	get_tree().reload_current_scene()
	await _wait(1.5)


func _toys_owned() -> int:
	return MetaCatalog.setup_for(MetaProgress.unlocked(Save.data), true).toys.count(true)


## Picks a room on the page of the rooms and starts it.
func _story_room(room: int, endless: bool) -> void:
	await _press("Rooms")
	await _wait(1.0)
	var rooms: RoomSelectScreen = get_tree().root.find_child("RoomSelectScreen", true, false)
	if rooms == null:
		_fail("the room select screen did not open")
		return
	await _click(_center(rooms.card(room)))
	await _wait(0.3)
	if endless:
		await _click(_center(rooms.endless_button()))
		await _wait(0.4)
		await _shot("endless_page")
	await _click(_center(rooms.start_button()))


func _story_run(game: Game, bot_seed: int, label: String) -> void:
	game.bot = TdBot.new(bot_seed, TdBot.Style.MAZER)
	game.time_boost = 3
	var seen: Dictionary[int, bool] = {}
	while game.results() == null and not _failed:
		if get_tree().root.find_child("NightStairsScreen", true, false) != null:
			await _wait(0.6)
			await _shot("%s_stairs" % label)
			await _press("Back")
			await _wait(0.6)
			game = await _story_suitcase(label)
			if game == null:
				return
		var kit: KitPage = game.evening.together.page
		if kit != null:
			# Six toys are chosen already, one press takes them along.
			await _wait(0.8)
			await _shot("%s_kit" % label)
			await _click(_center(kit.back_button))
			await _wait(0.8)
			_expect(not TdKit.is_open(game.sim), "one press packs the kit")
		if game.sticker_picker() != null:
			# The sticker of Teddy's parcel or the one an endless run starts with.
			await _wait(0.4)
			await _key(KEY_ENTER)
		var wave: int = game.sim.wave
		if game.sim.plan.endless and game.sim.lives > 1000 and wave > DEEPEST:
			game.sim.lives = 10
		var fights: bool = game.sim.phase == TdSim.Phase.WAVE and game.sim.enemies.alive_count > 5
		if fights and wave in STORY_WAVES and not seen.has(wave):
			seen[wave] = true
			game.time_boost = 1
			await _wait(1.2)
			await _shot("%s_wave_%02d" % [label, wave])
			game.time_boost = 3
		await _watch_the_house(label)
		await _wait(0.1)
	await _wait(3.0)
	await _take_gift()
	await _shot("%s_results" % label)


## Between two rooms of the short night.
func _story_suitcase(label: String) -> Game:
	await _wait(0.8)
	await _shot("%s_suitcase" % label)
	await _press("Back")
	await _wait(2.6)
	var game: Game = _game()
	if game != null:
		game.bot = TdBot.new(game.sim.run_seed % 1000, TdBot.Style.MAZER)
		game.time_boost = 3
	return game


## Back to the menu, and the stars go to the shelf.
func _story_leave(game: Game) -> void:
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _expect_scene("MainMenu")
	var next: String = MetaProgress.next_unlock(Save.data, true)
	if next == "":
		return
	while next != "" and MetaProgress.buy(Save.data, next, true):
		print("STORY bought %s" % next)
		next = MetaProgress.next_unlock(Save.data, true)
	await _story_menu_again()


func _story_endless() -> void:
	RunRequest.forced_seed = STORY_SEED
	await _story_room(RoomCatalog.Room.GARDEN, true)
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.plan.endless, "the endless run started")
	game.sim.lives = 9999
	await _story_run(game, LATE_BOT_SEED, "endless")
	print("STORY endless wave %d" % game.sim.wave)
