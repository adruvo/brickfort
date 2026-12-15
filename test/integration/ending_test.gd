extends GdUnitTestSuite
## What follows a win in the garden and a golden step (HouseScreen), and the toys that duck
## in front of a bug (ToyLayer).

const GARDEN: int = RoomCatalog.Room.GARDEN


func before_test() -> void:
	Settings.use_path(create_temp_dir("ending").path_join("settings.cfg"))
	Settings.set_reduced_motion(true)


func _data(rung: int) -> Dictionary:
	var data: Dictionary = SaveMigrations.defaults()
	for room: String in RoomCatalog.IDS:
		data["rooms"][room] = {"best_wave": 20, "wins": 1, "rung": rung}
	return data


func test_the_house_is_shown_only_for_the_ending_and_for_gold() -> void:
	var book: RunBook = RunBook.new()
	assert_object(HouseScreen.for_book(book, _data(0), tr)).is_null()
	book.ending = true
	var screen: HouseScreen = HouseScreen.for_book(book, _data(0), tr)
	assert_int(screen.lines.size()).is_equal(3)
	add_child(screen)
	screen.free()
	book.ending = false
	book.golden = GARDEN
	screen = HouseScreen.for_book(book, _data(LadderCatalog.GOLD), tr)
	assert_int(screen.lines.size()).is_equal(2)
	assert_str(screen.lines[0]).contains("5")
	assert_str(screen.lines[1]).is_equal(tr("HOUSE_GOLD_ALL"))
	add_child(screen)
	screen.free()


func test_the_ending_fits_both_shapes_and_one_key_goes_on() -> void:
	var window: Window = get_tree().root
	var before: Vector2i = window.content_scale_size
	for base: Vector2i in [ScreenFit.LANDSCAPE, ScreenFit.PORTRAIT]:
		window.content_scale_size = base
		var book: RunBook = RunBook.new()
		book.ending = true
		var screen: HouseScreen = HouseScreen.for_book(book, _data(0), tr)
		var gone: Array[bool] = [false]
		screen.closed.connect(func() -> void: gone[0] = true)
		window.add_child(screen)
		await await_idle_frame()
		await await_idle_frame()
		assert_bool(screen.continue_button().has_focus()).is_true()
		assert_str(screen.text()).is_equal(tr("HOUSE_END_1"))
		var place: Rect2 = screen.continue_button().get_global_rect()
		assert_bool(screen.get_viewport_rect().encloses(place)).is_true()
		screen.continue_button().pressed.emit()
		assert_bool(gone[0]).is_true()
		await await_idle_frame()
	window.content_scale_size = before


func test_the_ending_offers_the_credits_and_back_closes_only_them() -> void:
	var book: RunBook = RunBook.new()
	book.ending = true
	var screen: HouseScreen = HouseScreen.for_book(book, _data(0), tr)
	var gone: Array[bool] = [false]
	screen.closed.connect(func() -> void: gone[0] = true)
	get_tree().root.add_child(screen)
	await await_idle_frame()
	var credits_button: Button = screen.find_child("Credits", true, false)
	assert_bool(credits_button.visible).is_true()
	credits_button.pressed.emit()
	await await_idle_frame()
	var credits: CreditsScreen = screen.find_child("CreditsScreen", true, false)
	assert_object(credits).is_not_null()
	var rows: VBoxContainer = credits.find_child("Rows", true, false)
	assert_int(rows.get_child_count()).is_greater(8)
	assert_bool(credits.back_button.has_focus()).is_true()
	credits.close()
	await await_idle_frame()
	assert_bool(gone[0]).is_false()
	assert_bool(is_instance_valid(credits)).is_false()
	screen.free()
	# A golden window is not the end of the story: no credits there.
	book.ending = false
	book.golden = GARDEN
	var gold: HouseScreen = HouseScreen.for_book(book, _data(LadderCatalog.GOLD), tr)
	get_tree().root.add_child(gold)
	await await_idle_frame()
	var none: Button = gold.find_child("Credits", true, false)
	assert_bool(none.visible).is_false()
	gold.free()


func test_a_toy_in_front_of_a_bug_ducks_and_stands_up_again() -> void:
	var sim: TdSim = TdSim.new(3, RunSetup.everything())
	var cells: Array[Vector2i] = [Vector2i(5, 7)]
	sim.grid.place(cells, 1, 0, 0)
	var tower: TdTower = TdTower.new()
	tower.cell = cells[0]
	sim.combat.add(tower)
	var layer: ToyLayer = auto_free(ToyLayer.new())
	add_child(layer)
	layer.sync(sim.combat, false)
	layer.update(sim.combat, sim.enemies, 0.0, 0.1)
	var tall: float = _height(layer)
	var bug: int = sim.enemies.spawn(
		EnemyCatalog.Kind.ANT, 5.5, 6.5, TdGrid.index_of(Vector2i(5, 6))
	)
	for frame: int in 20:
		layer.update(sim.combat, sim.enemies, 0.0, 0.05)
	assert_float(_height(layer)).is_less(tall * 0.7)
	sim.enemies.damage(bug, 1000.0, true)
	for frame: int in 60:
		layer.update(sim.combat, sim.enemies, 0.0, 0.05)
	assert_float(_height(layer)).is_equal_approx(tall, 0.05)


func _height(layer: ToyLayer) -> float:
	var toy: Node3D = layer.get_child(layer.get_child_count() - 1)
	return toy.scale.y
