extends GdUnitTestSuite
## What the music does during a run: MusicPlan, and RoomMusic that plays it.


func after_test() -> void:
	Audio.music.stop(0.0)


func test_every_room_has_its_theme_with_all_layers() -> void:
	var themes: Array[MusicTheme] = RoomScore.themes()
	assert_int(themes.size()).is_equal(RoomCatalog.COUNT)
	for room: int in RoomCatalog.COUNT:
		assert_str(String(themes[room].id)).is_equal(String(RoomMusic.theme_of(room)))
		for layer: StringName in MusicPlan.levels(0, 1, true, 20, true):
			assert_int(themes[room].layer_index(layer)).is_greater_equal(0)


## The lowest place of the house has the lowest music.
func test_the_cellar_is_the_lowest_room() -> void:
	var cellar: MusicTheme = CellarScore.cellar()
	assert_str(String(cellar.id)).is_equal(String(RoomMusic.theme_of(RoomCatalog.Room.CELLAR)))
	for theme: MusicTheme in RoomScore.themes():
		assert_int(cellar.root).is_less_equal(theme.root)


## Made to be heard for hours: the tune is a guest, and sometimes there is nothing at all.
func test_the_tune_is_there_less_than_half_of_the_time() -> void:
	assert_float(MusicPlan.share_of(1)).is_between(0.2, 0.45)
	assert_float(MusicPlan.share_of(2)).is_between(0.2, 0.5)
	assert_int(MusicPlan.PLAN.count(Vector3.ZERO)).is_greater_equal(2)
	for theme: MusicTheme in RoomScore.themes():
		var minutes: float = float(theme.round_bars()) * theme.bar_seconds / 60.0
		assert_float(minutes).override_failure_message(String(theme.id)).is_greater(20.0)


func test_a_wave_grows_out_of_the_building() -> void:
	var calm: Dictionary[StringName, float] = MusicPlan.levels(0, 5, false, 20, false)
	assert_float(calm[&"clock"] + calm[&"march"] + calm[&"strain"] + calm[&"boss"]).is_equal(0.0)
	var first: Dictionary[StringName, float] = MusicPlan.levels(0, 1, true, 20, false)
	var middle: Dictionary[StringName, float] = MusicPlan.levels(0, 9, true, 20, false)
	var late: Dictionary[StringName, float] = MusicPlan.levels(0, 19, true, 20, false)
	assert_float(first[&"march"]).is_between(0.1, 0.5)
	assert_float(middle[&"march"]).is_equal(1.0)
	assert_float(middle[&"strain"]).is_equal(0.0)
	assert_float(late[&"strain"]).is_equal(1.0)
	assert_float(late[&"tune"]).is_equal(0.0)
	assert_float(MusicPlan.levels(0, 5, true, 3, false)[&"strain"]).is_greater(0.5)
	assert_float(MusicPlan.levels(0, 20, true, 20, true)[&"boss"]).is_equal(1.0)


func test_it_listens_to_a_run_without_a_sound_device() -> void:
	var music: RoomMusic = RoomMusic.new()
	var sim: TdSim = TdSim.new(4)
	for step: int in 8:
		music.listen(0.1, sim)
	sim.enemies.spawn_at_entry(EnemyCatalog.Kind.QUEEN, 0)
	assert_bool(RoomMusic._boss_walks(sim.enemies)).is_true()
	music.end(false)
	for step: int in 100:
		music.listen(0.1, sim)
	music.idle(0.1)
	RoomMusic.ending()
	assert_object(Audio.music).is_not_null()
