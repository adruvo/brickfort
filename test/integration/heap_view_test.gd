extends GdUnitTestSuite
## A thick heap of bugs is a few bodies with a clear number on a lighter floor (BugGangs,
## GangBadges, HeapLight). How dark the pictures are measures tools/playtest_heaps.gd.

const HOME: Vector2i = Vector2i(5, 6)


func test_twenty_bugs_of_a_kind_on_one_spot_are_a_few_bodies() -> void:
	var layer: EnemyLayer = _layer()
	var enemies: TdEnemies = _heap(20)
	_frames(layer, enemies, 200)
	var bodies: int = 0
	var told: int = 0
	for slot: int in enemies.count:
		if layer.is_shown(slot):
			bodies += 1
			told += 1 + layer.gangs.many[slot]
	assert_int(bodies).is_less_equal(4)
	assert_int(told).is_equal(20)


func test_the_floor_is_lighter_under_a_heap_only() -> void:
	var layer: EnemyLayer = _layer()
	var enemies: TdEnemies = _heap(9)
	enemies.spawn(EnemyCatalog.Kind.ANT, 2.5, 9.5, TdGrid.index_of(Vector2i(2, 10)))
	_frames(layer, enemies, 120)
	assert_float(layer.light.strength(TdGrid.index_of(HOME))).is_equal(1.0)
	assert_float(layer.light.strength(TdGrid.index_of(Vector2i(2, 9)))).is_equal(0.0)
	assert_int(layer.light.multimesh.visible_instance_count).is_equal(1)
	enemies.count = 0
	_frames(layer, enemies, 120)
	assert_int(layer.light.multimesh.visible_instance_count).is_equal(0)


## The light comes slowly: nothing under the bugs may blink.
func test_the_light_never_jumps() -> void:
	var light: HeapLight = auto_free(HeapLight.new())
	add_child(light)
	var many: PackedInt32Array = PackedInt32Array()
	many.resize(TdGrid.SIZE)
	var last: float = 0.0
	for frame: int in 120:
		many[7] = 9 if (frame / 10) % 2 == 0 else 0
		light.show_heaps(many, 1.0 / 30.0)
		assert_float(absf(light.strength(7) - last)).is_less(0.06)
		last = light.strength(7)


## A bug keeps its place among the ones of its model while nobody dies: the place says how light
## it is, so a change would be a flicker.
func test_nobody_changes_tone_while_walking() -> void:
	var layer: EnemyLayer = _layer()
	var enemies: TdEnemies = TdSim.new(3, RunSetup.everything()).enemies
	for index: int in 12:
		var cell: int = TdGrid.index_of(Vector2i(index % 6, 3 + index / 6))
		enemies.spawn(EnemyCatalog.Kind.ANT, float(index % 6) + 0.5, 3.5 + float(index / 6), cell)
	_frames(layer, enemies, 10)
	var ants: MultiMesh = _model(layer)
	var before: Array[Vector3] = _places(ants)
	for frame: int in 6:
		_frames(layer, enemies, 1)
		var now: Array[Vector3] = _places(ants)
		for index: int in before.size():
			assert_float(before[index].distance_to(now[index])).is_less(0.3)


func _model(layer: EnemyLayer) -> MultiMesh:
	for part: Node in layer.get_children():
		var bugs: MultiMeshInstance3D = part as MultiMeshInstance3D
		if bugs != null and bugs.multimesh.visible_instance_count == 12:
			return bugs.multimesh
	return null


func _places(multi: MultiMesh) -> Array[Vector3]:
	var places: Array[Vector3] = []
	for index: int in multi.visible_instance_count:
		places.append(multi.get_instance_transform(index).origin)
	return places


func _layer() -> EnemyLayer:
	var layer: EnemyLayer = auto_free(EnemyLayer.new())
	add_child(layer)
	return layer


func _heap(count: int) -> TdEnemies:
	var enemies: TdEnemies = TdSim.new(3, RunSetup.everything()).enemies
	for index: int in count:
		var x: float = 5.2 + float(index % 5) * 0.12
		var y: float = 6.3 + float(index % 3) * 0.15
		enemies.spawn(EnemyCatalog.Kind.ANT, x, y, TdGrid.index_of(HOME))
	return enemies


func _frames(layer: EnemyLayer, enemies: TdEnemies, count: int) -> void:
	for frame: int in count:
		layer.update(enemies, 1.0, 0.016)
