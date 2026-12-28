class_name PlaytestTogether
extends PlaytestMaze
## The kit of six toys and the five pairs that act together, with real clicks and keys.
##
##   tools\autoplay.cmd 390x844 kit             the page of the kit, the tray after it, the shelf
##   tools\autoplay.cmd 1920x1080 together      every pair as it happens the first time and later
##   ... --write-movie x.avi -- --autoplay=filmtogether     a film of every pair

const PAIR_WAVE: int = 9
const PAIR_ROOMS: Array[int] = [
	RoomCatalog.Room.BEDROOM,
	RoomCatalog.Room.KITCHEN,
	RoomCatalog.Room.BATHROOM,
	RoomCatalog.Room.ATTIC,
	RoomCatalog.Room.GARDEN,
]
## Ticks a pair may take until it happens.
const PAIR_TICKS: int = 2400
const STAGES: int = 8
const FILM_HEALTH: float = 3.0
## The film begins so many ticks before the pair happens.
const FILM_LEAD: int = 60
const FILM_SECONDS: float = 11.0
const REEL_FRAMES: int = 270


func _kit() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	PairBook.find(Save.data, PairCatalog.Pair.SPARK)
	PairBook.find(Save.data, PairCatalog.Pair.CATCH)
	RunRequest.reset()
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(2.6)
	var game: Game = _game()
	var page: KitPage = game.evening.together.page
	_expect(page != null, "the kit is chosen before the first wave")
	if page == null:
		return
	var screen: Rect2 = page.get_viewport_rect()
	_expect(screen.encloses(page.back_button.get_global_rect()), "the button is on the screen")
	await _shot("kit_first")
	_expect(not game.sim.start_wave(), "no wave starts before that")
	for build: int in KitCatalog.COUNT:
		await _click(_center(page.builds[build]))
		await _wait(0.4)
		var wanted: Array[int] = KitCatalog.suggest(build, TdKit.owned(game.sim))
		_expect(page.kit() == wanted, "one click takes the suggestion %d" % build)
		await _shot("kit_%s" % KitCatalog.IDS[build])
	await _click(_center(page.tiles[ToyCatalog.Toy.DRUM]))
	await _wait(0.3)
	_expect(page.kit().size() == KitCatalog.SIZE - 1, "a click puts a toy back")
	await _shot("kit_five")
	_expect(page.back_button.disabled, "five toys are not a kit")
	await _click(_center(page.tiles[ToyCatalog.Toy.ROBOT]))
	await _wait(0.3)
	await _shot("kit_own")
	await _press("Go")
	await _wait(1.2)
	_expect(not TdKit.is_open(game.sim), "the kit is packed")
	_expect(TdKit.owned(game.sim).size() == KitCatalog.SIZE, "six toys are on sale")
	await _shot("kit_tray")
	_quiet_waves(game, TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER), 7)
	_take_sticker(game)
	game.build.update_view()
	await _wait(1.0)
	await _shot("kit_tray_built")
	SceneRouter.go_to_menu()
	await _wait(2.5)
	await _press("Shelf")
	await _wait(0.9)
	await _shot("kit_shelf")
	await _press("Together")
	await _wait(0.6)
	await _shot("kit_pairs")
	await _key(KEY_ESCAPE)
	await _wait(0.5)
	await _key(KEY_ESCAPE)


## A room with only the two toys of a pair and a tin soldier, built by a bot that puts them
## together.
## The stage of a pair: the first of some runs in which the wave that comes makes it happen.
func _pair_game(pair: int) -> Game:
	var game: Game = null
	for attempt: int in STAGES:
		game = await _stage(pair, ROOM_SEED + attempt)
		if _ticks_to_pair(game.sim, pair) > 0:
			break
	return game


func _stage(pair: int, run_seed: int) -> Game:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	RunRequest.reset()
	RunRequest.room = PAIR_ROOMS[pair]
	RunRequest.forced_seed = run_seed
	SceneRouter.go_to_game()
	await _wait(2.0)
	var game: Game = _game()
	var toys: Vector2i = PairCatalog.TOYS[pair]
	var kit: Array[int] = [ToyCatalog.Toy.SOLDIER, toys.x, toys.y]
	for toy: int in ToyCatalog.COUNT:
		game.sim.setup.toys[toy] = kit.has(toy)
	game.sim.setup.cards = false
	game.sim.lives = 999
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	bot.kit.packed = kit
	_quiet_waves(game, bot, PAIR_WAVE)
	_take_sticker(game)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.sim.combat.pairs.counts.fill(0)
	# Nothing was found yet: what a player sees the first time.
	Save.data["pairs"] = []
	return game


## Runs the wave until the pair happened. The bugs hold out longer, so the rug is full.
func _until_pair(game: Game, pair: int) -> bool:
	if game.sim.phase == TdSim.Phase.BUILD:
		game.start_wave()
		game.sim.enemies.hp_mult *= 3.0
	var before: int = game.sim.combat.pairs.counts[pair]
	for tick: int in PAIR_TICKS:
		game.fast_forward(1)
		if game.sim.combat.pairs.counts[pair] > before:
			return true
	return false


func _together(id_wanted: String) -> void:
	var only: int = PairCatalog.pair_of(id_wanted)
	for pair: int in PairCatalog.COUNT:
		if only >= 0 and pair != only:
			continue
		var id: String = PairCatalog.IDS[pair]
		var game: Game = await _pair_game(pair)
		var there: bool = _until_pair(game, pair)
		_expect(there, "the pair %s happens" % id)
		if not there:
			continue
		_expect(PairBook.is_found(Save.data, pair), "%s is noted in the profile" % id)
		for frame: int in 4:
			await _wait(0.05)
			await _shot("pair_%s_first_%d" % [id, frame])
		await _wait(0.8)
		await _shot("pair_%s_told" % id)
		await _wait(5.0)
		if _until_pair(game, pair):
			for frame: int in 5:
				await _wait(0.05)
				await _shot("pair_%s_%d" % [id, frame])


## reel: every frame as a picture instead, for sizes the movie writer does not know.
func _film_together(reel: bool = false, only: String = "") -> void:
	for pair: int in PairCatalog.COUNT:
		if only != "" and PairCatalog.IDS[pair] != only:
			continue
		var game: Game = await _pair_game(pair)
		await _wait(1.5)
		var before: int = _ticks_to_pair(game.sim, pair)
		game.start_wave()
		game.sim.enemies.hp_mult *= FILM_HEALTH
		# The wave comes in off camera, the film begins right before the first time.
		for tick: int in before - FILM_LEAD:
			game.fast_forward(1)
		if reel:
			var file: String = "%s/reel_%s" % [OUT_DIR, PairCatalog.IDS[pair]]
			await _reel(file, REEL_FRAMES, Callable())
		else:
			await _wait(FILM_SECONDS)


## A copy of the run plays the wave first and tells when the pair happens.
func _ticks_to_pair(sim: TdSim, pair: int) -> int:
	var copy: TdSim = TdSim.from_dict(sim.to_dict())
	copy.start_wave()
	copy.enemies.hp_mult *= FILM_HEALTH
	var known: int = copy.combat.pairs.counts[pair]
	for tick: int in PAIR_TICKS:
		copy.step()
		copy.events.clear()
		if copy.combat.pairs.counts[pair] > known:
			return tick
	return 0
