class_name PlaytestTours
extends PlaytestHand
## The shorter walks of the visual playtest: the free version, and the looks of all toys,
## bugs and rooms. Autoplay picks one of them.

const DEMO_SEED: int = 1018
const DEMO_BOT_SEED: int = 95
const ROOM_SEED: int = 1002

var _language: String = "en"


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


## Every variant of every toy on one rug, the branch cards, then all bugs, in every room.
func _looks() -> void:
	await _wait(0.5)
	for room: int in RoomCatalog.COUNT:
		Save.data["profile"]["best_wave"] = 20
		for id: String in RoomCatalog.IDS:
			Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 0, "losses": 0}
		RunRequest.forced_seed = ROOM_SEED
		RunRequest.room = room
		SceneRouter.go_to_game()
		await _wait(2.4)
		var game: Game = _game()
		if game == null:
			return
		await _shot("looks_room_%d" % room)
		for kind: int in EnemyCatalog.COUNT:
			_show_bug(game, kind)
		await _wait(0.2)
		await _shot("looks_bugs_%d" % room)
		for slot: int in game.sim.enemies.count:
			game.sim.enemies.alive[slot] = 0
		_place_all_toys(game)
		await _wait(1.0)
		await _shot("looks_toys_%d" % room)
		if room == RoomCatalog.Room.BEDROOM:
			await _slovak_cards(game)


func _place_all_toys(game: Game) -> void:
	for toy: int in ToyCatalog.COUNT:
		for column: int in ToyCatalog.VARIANTS:
			var cell: Vector2i = Vector2i(column * 2, 2 + toy)
			game.sim.grid.place([cell], (toy + column) % 6, -1, 0)
			var tower: TdTower = TdTower.new()
			tower.toy = toy
			tower.level = ToyCatalog.level_of(column)
			tower.branch = ToyCatalog.branch_of(column)
			tower.cell = cell
			tower.aim = tower.center() + Vector2(0.4, 1.0)
			game.sim.combat.add(tower)
	game.room.refresh()


## A healthy bug, a champion and a hurt one (a snail without shell, a rolled woodlouse).
func _show_bug(game: Game, kind: int) -> void:
	var enemies: TdEnemies = game.sim.enemies
	var left: float = 0.8 if kind < 9 else 6.4
	for copy: int in 3:
		var slot: int = enemies.spawn(
			kind, left + float(copy) * 1.7, 0.8 + float(kind % 9) * 1.6, 0
		)
		if copy == 1:
			enemies.make_champion(slot)
		elif copy == 2:
			enemies.shell[slot] = 0
			enemies.hp[slot] *= 0.5
			if kind == EnemyCatalog.Kind.WOODLOUSE:
				enemies.guard[slot] = EnemyCatalog.CURL_DAMAGE


## The longest texts: the branch cards of every toy in Slovak.
func _slovak_cards(game: Game) -> void:
	Settings.set_language("sk")
	for toy: int in ToyCatalog.COUNT:
		game.build.tap_cell(game.sim.combat.towers[toy * ToyCatalog.VARIANTS].cell)
		await _wait(0.2)
		await _shot("looks_cards_%s" % ToyCatalog.IDS[toy])
		game.build.cancel()
	Settings.set_language(_language)
