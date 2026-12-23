extends GdUnitTestSuite
## The first waves of the normal game (FirstWaves) are fuller than those of the table, and
## everything a player already reached is measured by the table alone.


func test_the_first_waves_have_more_bugs_of_the_same_kinds() -> void:
	for room: int in RoomCatalog.COUNT:
		for wave: int in range(1, 6):
			var now: Array = WaveTable.groups(wave, room)
			var before: Array = WaveTable.plain(wave, room)
			assert_int(_bugs(now)).is_greater(_bugs(before))
			# Nobody new comes earlier than the wave note of old runs said.
			for group: Array in before:
				var kind: int = group[0]
				assert_bool(_has(now, kind)).is_true()


func test_later_waves_the_upper_ladder_and_the_endless_run_keep_the_table() -> void:
	for room: int in RoomCatalog.COUNT:
		for wave: int in range(8, WaveTable.COUNT + 1):
			assert_array(FirstWaves.groups(wave, room)).is_empty()
			assert_array(WaveTable.groups(wave, room)).is_equal(WaveTable.plain(wave, room))
		assert_array(WaveTable.groups(1, room, LadderCatalog.Step.OPEN_DOORS)).is_equal(
			WaveTable.plain(1, room)
		)
		assert_array(EndlessTable.groups(1, room)).is_equal(WaveTable.plain(3, room))
	assert_array(FirstWaves.groups(0, 0)).is_empty()
	assert_array(WaveTable.plain(0)).is_empty()


func _bugs(groups: Array) -> int:
	var sum: int = 0
	for one: Vector2i in WaveTable.summary_of(groups):
		sum += one.y
	return sum


func _has(groups: Array, kind: int) -> bool:
	for group: Array in groups:
		var other: int = group[0]
		if other == kind:
			return true
	return false
