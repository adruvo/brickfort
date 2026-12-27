extends GdUnitTestSuite
## What a kit lacks (KitCatalog.Need) and which toy answers which bug.


func _all() -> Array[int]:
	var toys: Array[int] = []
	toys.assign(range(ToyCatalog.COUNT))
	return toys


func test_the_suggestions_lack_nothing_that_hurts() -> void:
	for build: int in KitCatalog.COUNT:
		var lacks: Array[KitCatalog.Need] = KitCatalog.lacks(KitCatalog.suggest(build, _all()))
		for need: KitCatalog.Need in [
			KitCatalog.Need.EARLY, KitCatalog.Need.SLOW, KitCatalog.Need.FLYERS
		]:
			assert_bool(lacks.has(need)).is_false()


func test_a_kit_without_soldier_and_water_is_warned() -> void:
	var kit: Array[int] = [
		ToyCatalog.Toy.PLANE,
		ToyCatalog.Toy.FROG,
		ToyCatalog.Toy.JACK,
		ToyCatalog.Toy.DOLL,
		ToyCatalog.Toy.MARBLE,
		ToyCatalog.Toy.DRUM,
	]
	assert_int(KitCatalog.flaw(kit, _all())).is_equal(KitCatalog.Flaw.NONE)
	var lacks: Array[KitCatalog.Need] = KitCatalog.lacks(kit)
	assert_int(lacks[0]).is_equal(KitCatalog.Need.EARLY)
	assert_bool(lacks.has(KitCatalog.Need.SLOW)).is_true()
	assert_int(KitCatalog.helper(KitCatalog.Need.SLOW, _all())).is_equal(ToyCatalog.Toy.WATER)
	assert_int(KitCatalog.helper(KitCatalog.Need.SLOW, kit)).is_equal(-1)
	for need: int in KitCatalog.Need.size():
		assert_str(tr(KitCatalog.need_key(need))).is_not_equal(KitCatalog.need_key(need))


func test_the_answer_is_the_best_toy_that_was_packed() -> void:
	var wasp: int = EnemyCatalog.Kind.WASP
	assert_int(KitCatalog.answer(_all(), wasp)).is_equal(ToyCatalog.Toy.PLANE)
	assert_int(KitCatalog.answer([ToyCatalog.Toy.TOP] as Array[int], wasp)).is_equal(-1)
