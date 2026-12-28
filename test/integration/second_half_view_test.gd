extends GdUnitTestSuite
## What the second half looks like (docs/second-half.md): the water of the cellar with its chalk
## line, silent toys, trails and graves, the card of the cellar and its window in the house.

const GAME: String = "res://src/game/game.tscn"

var _dir: String


func before() -> void:
	_dir = create_temp_dir("second_half_view")
	DevTools.force_automated = true


func before_test() -> void:
	Settings.use_path(_dir.path_join("settings.cfg"))
	Settings.set_language("en")
	Settings.set_reduced_motion(true)
	var save_path: String = _dir.path_join("save.json")
	for path: String in [save_path, save_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	Save.use_path(save_path)
	Save.data = SaveMigrations.defaults()
	for id: String in [
		"brick", "toy", "start", "belt", "pipe", "middle", "maze", "upgrade", "door"
	]:
		BuildTips.mark(id)
	RunRequest.reset()
	RunRequest.forced_seed = 1003


func after_test() -> void:
	get_tree().paused = false
	RunRequest.reset()


func after() -> void:
	DevTools.force_automated = false
	Settings.set_reduced_motion(false)
	Save.data = SaveMigrations.defaults()


## A run in the build phase before a wave, with one long brick and a toy on its first cell.
func test_the_water_comes_where_the_chalk_said_and_the_toy_in_it_is_silent() -> void:
	Save.data["rooms"] = {
		"garden": {"best_wave": 20, "wins": 1}, "cellar": {"best_wave": 20, "wins": 1}
	}
	RunRequest.room = RoomCatalog.Room.CELLAR
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	var water: WaterLayer = game.room.moving.water
	assert_bool(water.visible).is_true()
	game.sim.wave = TideCatalog.AFTER[1]
	var ahead: TdMoves = TdMoves.ahead(game.sim)
	assert_object(ahead).is_not_null()
	if ahead == null:
		return
	game.room.refresh()
	assert_bool(ahead.grid.has_water).is_true()
	assert_int(water.get_child_count()).is_equal(3)
	assert_int(water.get_child(1).get_child_count()).is_greater(2)
	var number: Label3D = water.find_child("TideWave", true, false)
	assert_str(number.text).contains(str(TideCatalog.AFTER[1]))
	var tower: TdTower = TdTower.new()
	tower.toy = ToyCatalog.Toy.SOLDIER
	tower.wet = true
	assert_bool(tower.is_out()).is_true()
	var panel: TowerPanel = auto_free(TowerPanel.new())
	assert_str(panel.stats_text(game.sim, tower)).is_equal(tr("HUD_UNDER_WATER"))
	var marks: WaterMarks = water.get_child(2)
	marks.show_silent(game.sim)
	assert_int(marks.signs.visible_instance_count).is_equal(0)
	tower.cell = Vector2i(5, 7)
	game.sim.combat.towers.append(tower)
	marks.show_silent(game.sim)
	assert_int(marks.signs.visible_instance_count).is_equal(1)
	game.sim.combat.towers.erase(tower)
	assert_float(WaterLayer.lift(ahead.grid, 5.5, 7.5)).is_less_equal(WaterLayer.FLOAT)


func test_the_marks_of_the_late_bugs_are_drawn() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	await runner.simulate_frames(3)
	var game: Game = runner.scene()
	var enemies: TdEnemies = game.sim.enemies
	enemies.late.trail[40] = enemies.tick + 100
	enemies.late.has_trail = true
	enemies.late.graves.append_array([2.5, 3.5, 0.0, 30.0, 10.0])
	game.room.late.update(enemies, 1.0)
	for part: int in 2:
		var many: MultiMeshInstance3D = game.room.late.get_child(part)
		assert_int(many.multimesh.visible_instance_count).is_equal(1)
	for kind: int in range(TdEvents.Kind.SNAP, TdEvents.Kind.DUG + 1):
		LateLayer.show_event(game.room.fx, kind, Vector2(3.0, 3.0), 1.5, 1.0)


func test_nobody_speaks_of_the_cellar_before_the_ending() -> void:
	var screen: RoomSelectScreen = auto_free(RoomSelectScreen.new())
	add_child(screen)
	assert_object(screen.find_child("Cellar", true, false)).is_null()
	assert_int(screen._cards.size()).is_equal(RoomCatalog.HOUSE)
	MetaProgress.record_run(Save.data, WaveTable.COUNT, true, 5, 10, RoomCatalog.Room.GARDEN, 0)
	var after: RoomSelectScreen = auto_free(RoomSelectScreen.new())
	add_child(after)
	assert_int(after._cards.size()).is_equal(RoomCatalog.COUNT)


func test_the_window_of_the_cellar_stays_dark_until_it_is_won() -> void:
	var house: HouseView = auto_free(HouseView.new())
	add_child(house)
	house.update(60.0)
	assert_int(house.lit_count()).is_equal(RoomCatalog.HOUSE)
	house.cellar_lit = true
	assert_int(house.lit_count()).is_equal(RoomCatalog.COUNT)
	assert_int(house._panes.size()).is_equal(RoomCatalog.COUNT)
