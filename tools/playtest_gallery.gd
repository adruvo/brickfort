class_name PlaytestGallery
extends PlaytestHands
## The same moments every time, for before and after pictures of a visual change: the menu
## and its pages, the first build phase, and every room built and at its busiest. Runs with
## a fixed frame time, so two runs of the same rules show the same bugs at the same places.
##
##   tools\autoplay.cmd 1920x1080 gallery
##   tools\autoplay.cmd 1920x1080 galleryrooms    only the rooms, for a quick look

const GALLERY_WAVE: int = 18
## The picture is taken once this many bugs walk, or after this many ticks.
const GALLERY_BUGS: int = 48
const GALLERY_TICKS: int = 1500
## Health of the bugs times this, so that a full rug is seen however good the bot is.
const GALLERY_TOUGH: float = 5.0


func _gallery(only_rooms: bool = false) -> void:
	if only_rooms:
		Save.data["unlocked"] = Array(MetaCatalog.ids())
		await _gallery_rooms()
		return
	await _wait(4.0)
	await _shot("menu")
	for page: String in ["Settings", "Shelf"]:
		await _press(page)
		await _wait(0.8)
		await _shot(page.to_lower())
		if page == "Settings":
			await _gallery_credits()
		await _key(KEY_ESCAPE)
		await _wait(0.6)
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	RunRequest.reset()
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.4)
	await _shot("first_build")
	await _key(KEY_ESCAPE)
	await _wait(0.8)
	await _shot("pause")
	await _key(KEY_ESCAPE)
	await _wait(0.6)
	await _gallery_rooms()
	if _failed:
		return
	SceneRouter.go_to_menu()
	await _wait(4.0)
	await _shot("menu_veteran")
	await _press("Rooms")
	await _wait(1.0)
	await _shot("rooms")
	# The other rooms behind the menu.
	for room: int in [RoomCatalog.Room.KITCHEN, RoomCatalog.Room.BATHROOM, RoomCatalog.Room.ATTIC]:
		Save.data["last"] = {"room": RoomCatalog.IDS[room], "rung": 0}
		SceneRouter.go_to_menu()
		await _wait(3.0)
		await _shot("menu_%s" % RoomCatalog.IDS[room])


func _gallery_rooms() -> void:
	for hint: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "wagon", "upgrade", "door"
	]:
		MetaProgress.mark_hint(Save.data, hint)
	for id: String in RoomCatalog.IDS:
		Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0, "losses": 0}
	for room: int in RoomCatalog.COUNT:
		await _gallery_room(room)
		if _failed:
			return


func _gallery_credits() -> void:
	# The button is far down the list, out of reach of a click.
	var button: Button = _find("Credits") as Button
	if button == null:
		return
	button.pressed.emit()
	await _wait(0.8)
	await _shot("credits")
	await _key(KEY_ESCAPE)
	await _wait(0.6)


func _gallery_room(room: int) -> void:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	var id: String = RoomCatalog.IDS[room]
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, GALLERY_WAVE)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(1.2)
	await _shot("%s_built" % id)
	game.start_wave()
	game.sim.enemies.hp_mult *= GALLERY_TOUGH
	var ticks: int = 0
	while game.sim.enemies.alive_count < GALLERY_BUGS and ticks < GALLERY_TICKS:
		game.fast_forward(1)
		ticks += 1
	await _wait(1.0)
	game.hud.end_banner()
	await _wait(0.6)
	await _shot("%s_busy" % id)
