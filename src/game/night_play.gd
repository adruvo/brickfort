class_name NightPlay
extends RefCounted
## The way from one room of a long night to the next inside the game scene: the stairs, the
## choice of the toys and the saved run. The rules are in NightRun.


## Keeps the next room for "Continue", so nothing is lost when the game is left while packing.
static func save_next(
	sim: TdSim, toys: Array[TdTower], door: int = 0, thing: int = StairsCatalog.Thing.NONE
) -> void:
	var next: TdSim = NightRun.next(sim, toys, door, thing)
	MetaProgress.save_run(Save.data, next.to_dict(), "", "")
	Save.save_game()


## Which door, and what lies on the stairs? Then the suitcase.
static func stairs(game: Game) -> void:
	var page: NightStairsScreen = NightStairsScreen.create(game.sim, game.hud.icons())
	page.chosen.connect(
		func(door: int, thing: int) -> void:
			save_next(game.sim, NightRun.by_worth(game.sim), door, thing)
			pack(game, door, thing)
	)
	UiOverlay.open(game.hud, page, game)


## What goes into the suitcase? Then the next room, or the menu for another evening.
static func pack(game: Game, door: int, thing: int) -> void:
	var page: NightPackScreen = NightPackScreen.create(game.sim, game.hud.icons(), door, thing)
	page.packed.connect(
		func(toys: Array[TdTower]) -> void:
			save_next(game.sim, toys, door, thing)
			game.go_on()
	)
	page.menu_pressed.connect(
		func(toys: Array[TdTower]) -> void:
			save_next(game.sim, toys, door, thing)
			game.leave()
	)
	UiOverlay.open(game.hud, page, game)
