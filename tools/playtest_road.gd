class_name PlaytestRoad
extends PlaytestHour
## The road in pictures (docs/road.md): the toy after a run, the menu with its three goals, a deed
## picked on the page of the rooms, its badge, chalk and warning in the run, and the page of the
## short night (tools\autoplay.cmd 1920x1080 road).

const ROAD_SEED: int = 1207


func _road() -> void:
	await _wait(1.0)
	await _road_first_run()
	if not _failed:
		await _road_deed(DeedCatalog.Deed.SHORT_WAY)
	if not _failed:
		await _road_deed(DeedCatalog.Deed.TUB)
	if not _failed:
		await _road_deed(DeedCatalog.Deed.PARKING)
	if not _failed:
		await _road_pages()


## A first run that is won: the results, the two toys, and what the menu says then.
func _road_first_run() -> void:
	RunRequest.forced_seed = ROAD_SEED
	await _press("Next")
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	game.sim.waves_cleared = WaveTable.COUNT - 1
	game.sim.wave = WaveTable.COUNT
	game.sim.lives = 5000
	game.start_wave()
	game.fast_forward(40000)
	await _until(func() -> bool: return game.results() != null, 20.0)
	if game.results() == null:
		return
	await _wait(3.0)
	await _take_gift()
	await _shot("road_results")
	await _click(_center(game.results().menu_button()))
	await _wait(1.6)
	await _shot("road_menu")


## Every room won and a few deeds done.
func _road_save() -> void:
	_veteran_save()
	Save.data["profile"]["stars"] = 5
	Save.data["unlocked"] = ["stud_coin", "toy_robot", "toy_top", "toy_plane", "stickers_a"]


func _road_deed(deed: int) -> void:
	_road_save()
	SceneRouter.go_to_menu()
	await _wait(1.6)
	await _press("Rooms")
	await _wait(1.0)
	var rooms: RoomSelectScreen = get_tree().root.find_child("RoomSelectScreen", true, false)
	if rooms == null:
		_fail("the page of the rooms did not open")
		return
	var room: int = DeedCatalog.room_of(deed)
	await _click(_center(rooms.card(room)))
	await _wait(0.3)
	await _click(_center(rooms.deeds().place_of(deed % DeedCatalog.PER_ROOM)))
	await _wait(0.4)
	_expect(rooms.deeds().deed == deed, "the deed is chosen")
	var id: String = DeedCatalog.IDS[deed]
	await _shot("road_%s_page" % id)
	RunRequest.forced_seed = ROAD_SEED
	await _click(_center(rooms.start_button()))
	await _wait(1.8)
	var game: Game = _game()
	if game == null:
		return
	_expect(game.sim.plan.deed == deed, "the run has its deed")
	await _shot("road_%s_start" % id)
	_expect(game.sticker_picker() != null, "a promise is paid with a sticker")
	await _key(KEY_ENTER)
	await _wait(0.6)
	var bot: TdBot = TdBot.new(3, TdBot.Style.MAZER)
	while game.sim.wave < 7 and not game.sim.is_over():
		bot.play_build(game.sim)
		game.sim.start_wave()
		while game.sim.phase == TdSim.Phase.WAVE:
			game.sim.step()
			game.sim.events.clear()
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	await _wait(1.0)
	await _shot("road_%s_built" % id)
	# A brick where none may lie: the start button warns.
	game.sim.plan.deed = deed
	if deed == DeedCatalog.Deed.PARKING:
		game.sim.grid.place([game.sim.grid.stops[0] + Vector2i(1, 1)], 0, -1, 0)
		game.room.refresh()
		await _click(_center(game.hud.start_button))
		await _wait(0.5)
		_expect(game.sim.phase == TdSim.Phase.BUILD, "the first start only warns")
		await _shot("road_%s_warning" % id)
		await _click(_center(game.hud.start_button))
		await _wait(1.2)
		_expect(game.sim.phase == TdSim.Phase.WAVE, "the second start goes")
		await _shot("road_%s_broken" % id)
	await _key(KEY_ESCAPE)
	await _wait(0.6)
	await _shot("road_%s_pause" % id)
	await _key(KEY_ESCAPE)
	await _wait(0.3)
	MetaProgress.clear_run(Save.data)


func _road_pages() -> void:
	_road_save()
	MetaProgress.clear_run(Save.data)
	Save.data["rooms"]["garden"] = {}
	ToyGifts.earn(Save.data, 9, true)
	SceneRouter.go_to_menu()
	await _wait(1.6)
	await _shot("road_menu_gift")
	await _press("Next")
	await _wait(0.6)
	await _take_gift()
	await _wait(0.4)
	await _shot("road_menu_later")
	await _press("Challenges")
	await _wait(0.6)
	await _shot("road_short_night")
	await _key(KEY_ESCAPE)
	await _wait(0.4)
	await _press("Shelf")
	await _wait(0.8)
	await _shot("road_shelf")
	for step: int in 3:
		await _key(KEY_RIGHT)
	await _wait(0.4)
	await _shot("road_shelf_toy")
