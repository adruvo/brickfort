class_name PlaytestStory
extends PlaytestPadWin
## The whole game in one sitting on one save: from the first launch through every room to the
## ending, as often as a room needs, with the stars spent between the runs, and then an endless
## run in the garden past wave 25. A bot builds, everything else goes through the menus. The
## endless run cannot be lost before DEEPEST, because no bot gets that far by itself. Speed 3x.
##
##   tools\autoplay.cmd 1920x1080 story

const STORY_SEED: int = 1101
const TRIES: int = 9
const DEEPEST: int = 28
## Waves of which a picture is taken a few seconds in, in every run of the story.
const STORY_WAVES: Array[int] = [1, 2, 3, 5, 8, 12, 16, 20, 23, 25, 26, 27, 28]


func _story() -> void:
	Game.chosen_speed = 3
	await _wait(1.5)
	await _shot("menu")
	var runs: int = 0
	for room: int in RoomCatalog.COUNT:
		var id: String = RoomCatalog.IDS[room]
		for attempt: int in TRIES:
			if MetaProgress.room_wins(Save.data, room) > 0:
				break
			runs += 1
			RunRequest.forced_seed = STORY_SEED + runs
			if runs == 1:
				await _press("Next")
			else:
				await _story_room(room, false)
			await _wait(1.6)
			var game: Game = _game()
			if game == null:
				return
			_expect(game.sim.room == room, "the run is in the %s" % id)
			await _story_run(game, runs, "%s_try%d" % [id, attempt + 1])
			if _failed:
				return
			print(
				(
					"STORY run %d %s wave %d lives %d %s stars %d"
					% [
						runs,
						id,
						game.sim.wave,
						game.sim.lives,
						"won" if game.sim.phase == TdSim.Phase.WON else "lost",
						MetaProgress.stars(Save.data),
					]
				)
			)
			await _story_leave(game)
		_expect(MetaProgress.room_wins(Save.data, room) > 0, "the %s was won" % id)
		if _failed:
			return
		await _shot("menu_after_%s" % id)
	await _story_endless()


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
	await _shot("%s_results" % label)


## Back to the menu, and the stars go to the shelf.
func _story_leave(game: Game) -> void:
	await _click(_center(game.results().menu_button()))
	await _wait(1.5)
	await _expect_scene("MainMenu")
	var next: String = MetaProgress.next_unlock(Save.data, true)
	while next != "" and MetaProgress.buy(Save.data, next, true):
		print("STORY bought %s" % next)
		next = MetaProgress.next_unlock(Save.data, true)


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
