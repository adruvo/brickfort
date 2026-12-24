class_name NightPlay
extends RefCounted
## The way from one room of a long night to the next inside the game scene: the choice of the toys
## and the saved run. The rules are in NightRun.


## Keeps the next room for "Continue", so nothing is lost when the game is left while packing.
static func save_next(sim: TdSim, toys: Array[TdTower]) -> void:
	MetaProgress.save_run(Save.data, NightRun.next(sim, toys).to_dict(), "", "")
	Save.save_game()


## What goes into the suitcase? Then the next room, or the menu for another evening.
static func pack(game: Game) -> void:
	var page: NightPackScreen = NightPackScreen.create(game.sim, game.hud.icons())
	page.packed.connect(
		func(toys: Array[TdTower]) -> void:
			save_next(game.sim, toys)
			game.go_on()
	)
	page.menu_pressed.connect(
		func(toys: Array[TdTower]) -> void:
			save_next(game.sim, toys)
			game.leave()
	)
	UiOverlay.open(game.hud, page, game)
