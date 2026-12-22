extends GdUnitTestSuite
## SpawnQueue: who comes when and through which door, and what is left of them.

const ANT: int = EnemyCatalog.Kind.ANT
const WASP: int = EnemyCatalog.Kind.WASP


func test_bugs_come_in_the_order_of_their_ticks() -> void:
	var queue: SpawnQueue = _queue()
	assert_int(queue.waiting()).is_equal(5)
	assert_bool(queue.is_due(0)).is_false()
	assert_bool(queue.is_due(1)).is_true()
	assert_vector(queue.take()).is_equal(Vector2i(ANT, 0))
	assert_bool(queue.is_due(15)).is_false()
	assert_vector(queue.take()).is_equal(Vector2i(WASP, 1))
	assert_vector(queue.take()).is_equal(Vector2i(ANT, 0))
	assert_int(queue.waiting()).is_equal(2)


func test_it_counts_who_waits_by_kind_and_by_door() -> void:
	var queue: SpawnQueue = _queue()
	assert_int(queue.by_kind()[ANT]).is_equal(3)
	assert_int(queue.by_kind()[WASP]).is_equal(2)
	assert_int(queue.by_entry()[0]).is_equal(3)
	assert_int(queue.by_entry()[1]).is_equal(2)
	queue.take()
	assert_int(queue.by_kind()[ANT]).is_equal(2)
	assert_int(queue.by_entry()[0]).is_equal(2)


func test_the_doors_of_a_wave_are_known_before_it() -> void:
	for wave: int in [1, 12, 20]:
		var plan: WavePlan = WavePlan.create(RoomCatalog.Room.GARDEN, 0)
		var doors: PackedInt32Array = SpawnQueue.doors_of(plan.groups(wave))
		assert_int(doors[0] + doors[1]).is_equal(plan.enemy_count(wave))


func _queue() -> SpawnQueue:
	var queue: SpawnQueue = SpawnQueue.new()
	queue.fill([[ANT, 3, 1.0, 0.0, 0], [WASP, 2, 1.0, 0.5, 1]], TdSim.TICKS_PER_SECOND)
	return queue
