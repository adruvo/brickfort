class_name PlaytestWhims
extends PlaytestHeaps
## The whims of the house (docs/late-game.md): the big card that brings one, the row on the page of
## a room, and every whim on the rug while building and in a wave (tools\autoplay.cmd 1280x800
## whims).

const WHIM_SEED: int = 61
const WHIM_WAVE: int = 12
## The whims of each run and its room.
const WHIM_RUNS: Dictionary[int, int] = {
	1: RoomCatalog.Room.KITCHEN,
	2: RoomCatalog.Room.BEDROOM,
	12: RoomCatalog.Room.ATTIC,
}


func _whims() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	Save.data[WhimBook.MET] = [1, 2, 4]
	Save.data[WhimBook.WON] = [2]
	SceneRouter.go_to_menu()
	await _wait(1.5)
	var screen: RoomSelectScreen = RoomSelectScreen.new()
	get_tree().current_scene.add_child(screen)
	await _wait(1.0)
	var place: Button = screen.deeds().whim_place(WhimCatalog.Whim.BISCUIT)
	_expect(place.visible, "a whim that was met stands in the row")
	place.pressed.emit()
	await _wait(0.4)
	_expect(screen.deeds().whims.size() == 1, "the whim is chosen")
	await _shot("whim_row")
	screen.queue_free()
	await _wait(0.4)
	for mask: int in WHIM_RUNS:
		await _whim_run(mask, WHIM_RUNS[mask])
	RunRequest.reset()


func _whim_run(mask: int, room: int) -> void:
	var game: Game = await _late_game(room, WHIM_SEED, WhimCatalog.of_mask(mask))
	if game == null:
		return
	_expect(WhimCatalog.mask(game.sim.plan.whims) == mask, "the run has its whims")
	var id: String = "whims_%d" % mask
	await _shot("%s_start" % id)
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	# Its usual floor: that is where the signs over the toys are.
	bot.knows_whims = false
	game.sim.lives = 999
	_quiet_waves(game, bot, WHIM_WAVE)
	_take_sticker(game)
	await _wait(1.0)
	game.build.selected = game.sim.combat.towers[0]
	game.build.changed.emit()
	await _wait(1.0)
	await _shot("%s_build" % id)
	game.build.reset()
	await _fight(game, bot, 300)
	await _shot("%s_wave" % id)
