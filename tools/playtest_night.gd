class_name PlaytestNight
extends PlaytestStory
## A long night from the card on the challenges page to the last room and its end: how a room
## begins, the suitcase, the packed toys in the tray of the next room, the saved run in the menu and
## the results (tools\autoplay.cmd 1920x1080 night).

const NIGHT_SEED: int = 2026
const NIGHT_BOT: int = 41


func _night() -> void:
	_veteran_save()
	MetaProgress.record_night(Save.data, 1, NightCatalog.ROOMS, 0)
	SceneRouter.go_to_menu()
	await _wait(2.0)
	await _press("Challenges")
	await _wait(0.8)
	await _shot("night_challenges")
	RunRequest.forced_seed = NIGHT_SEED
	await _press("Night")
	await _wait(2.4)
	var game: Game = _game()
	if game == null or NightRun.plan_of(game.sim) == null:
		_fail("the card did not start a long night")
		return
	await _shot("night_start")
	await _key(KEY_ENTER)
	await _wait(0.8)
	_expect(not game.sim.needs_sticker(), "Enter takes a sticker")
	await _shot("night_first_build")
	for leg: int in NightCatalog.ROOMS - 1:
		await _night_room(leg)
		if _failed:
			return
	await _night_end()


## One room by the bot, then the suitcase and the way to the next room by keys.
func _night_room(leg: int) -> void:
	var game: Game = _game()
	game.sim.lives = 999
	game.bot = TdBot.new(NIGHT_BOT + leg, TdBot.Style.MAZER)
	game.time_boost = 6
	var page: NightStairsScreen = null
	var left: float = 400.0
	var seen: bool = false
	while page == null and left > 0.0 and not _failed:
		await _wait(0.2)
		left -= 0.2
		if leg == 1 and not seen and game.sim.wave > 2 and game.sim.enemies.alive_count > 14:
			seen = true
			await _shot("night_wave")
		page = get_tree().root.find_child("NightStairsScreen", true, false) as NightStairsScreen
	_expect(page != null, "a held room leads to the stairs")
	if page == null:
		return
	await _wait(0.8)
	await _shot("night_stairs_%d" % (leg + 1))
	if page.doors.size() > 1:
		await _press("Door1")
	await _press("Thing%d" % (leg % 2))
	await _press("Back")
	await _wait(0.8)
	if leg == 0:
		await _shot("night_pack")
		await _key(KEY_ENTER)
		await _wait(0.3)
		await _key(KEY_RIGHT)
		await _shot("night_pack_changed")
		await _key(KEY_LEFT)
		await _key(KEY_ENTER)
	if leg == 1:
		# Enough for tonight: the menu offers the next room.
		await _press("ToMenu")
		await _wait(2.4)
		await _shot("night_menu")
		await _press("Next")
	else:
		await _press("Back")
	await _wait(2.6)
	game = _game()
	var plan: NightPlan = NightRun.plan_of(game.sim)
	_expect(plan != null and plan.leg == leg + 1, "the next room of the night begins")
	if _failed:
		return
	await _shot("night_room_%d" % (leg + 2))
	await _key(KEY_ENTER)
	await _wait(0.8)
	if leg == 0:
		while game.sim.can_place_bricks():
			var bricks: TdBot = TdBot.new(NIGHT_BOT, TdBot.Style.MAZER)
			if not bricks._place_brick(game.sim):
				break
		game.build.reset()
		game.build.changed.emit()
		await _wait(0.6)
		_expect(not game.sim.suitcase.toys.is_empty(), "the packed toys wait in the tray")
		await _shot("night_suitcase")


func _night_end() -> void:
	var game: Game = _game()
	game.sim.lives = 3
	game.bot = TdBot.new(NIGHT_BOT, TdBot.Style.CARELESS)
	game.time_boost = 6
	while game.results() == null and not _failed:
		await _wait(0.2)
	await _wait(3.0)
	await _shot("night_results")
