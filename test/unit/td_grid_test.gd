extends GdUnitTestSuite
## TdGrid, BrickCatalog and BrickPiece: placement rules and the path.


func test_empty_rug_has_straight_paths() -> void:
	var grid: TdGrid = TdGrid.new()
	assert_int(grid.path_length(0)).is_equal(14)
	assert_int(grid.path_length(1)).is_equal(15)
	assert_int(grid.shortest_path()).is_equal(14)
	assert_int(grid.brick_count()).is_equal(0)
	var path: PackedInt32Array = grid.path_cells(0)
	assert_int(path.size()).is_equal(15)
	assert_int(path[0]).is_equal(TdGrid.index_of(grid.entries[0]))
	assert_int(path[path.size() - 1]).is_equal(TdGrid.index_of(grid.goal))
	assert_int(grid.next_cell(TdGrid.index_of(grid.goal))).is_equal(-1)


func test_index_and_cell_round_trip() -> void:
	var grid: TdGrid = TdGrid.new()
	for index: int in TdGrid.SIZE:
		assert_int(TdGrid.index_of(TdGrid.cell_of(index))).is_equal(index)
	assert_bool(TdGrid.in_bounds(Vector2i(-1, 0))).is_false()
	assert_bool(TdGrid.in_bounds(Vector2i(10, 14))).is_true()
	assert_bool(TdGrid.in_bounds(Vector2i(11, 0))).is_false()
	assert_bool(grid.is_reserved(grid.goal)).is_true()
	assert_bool(grid.is_reserved(Vector2i(3, 3))).is_false()


func test_check_rejects_out_of_bounds_overlap_and_reserved() -> void:
	var grid: TdGrid = TdGrid.new()
	assert_int(grid.check([Vector2i(-1, 2)])).is_equal(TdGrid.Check.OUT_OF_BOUNDS)
	assert_int(grid.check([grid.goal])).is_equal(TdGrid.Check.RESERVED)
	assert_int(grid.check([grid.entries[1]])).is_equal(TdGrid.Check.RESERVED)
	grid.place([Vector2i(2, 2)], 0, -1, 0)
	assert_int(grid.check([Vector2i(2, 2)])).is_equal(TdGrid.Check.OCCUPIED)
	assert_int(grid.check([Vector2i(3, 2)])).is_equal(TdGrid.Check.OK)
	assert_bool(grid.is_brick(Vector2i(2, 2))).is_true()
	assert_bool(grid.is_brick(Vector2i(99, 2))).is_false()


func test_a_wall_makes_the_path_longer_and_a_full_wall_is_refused() -> void:
	var grid: TdGrid = TdGrid.new()
	var wall: Array[Vector2i] = []
	for x: int in range(0, TdGrid.WIDTH - 1):
		wall.append(Vector2i(x, 7))
	assert_int(grid.check(wall)).is_equal(TdGrid.Check.OK)
	assert_int(grid.shortest_path(grid.field_with(wall))).is_greater(14)
	var full: Array[Vector2i] = wall.duplicate()
	full.append(Vector2i(TdGrid.WIDTH - 1, 7))
	assert_int(grid.check(full)).is_equal(TdGrid.Check.BLOCKS_PATH)
	grid.place(wall, 2, -1, 0)
	assert_int(grid.path_length(0)).is_equal(24)
	assert_int(grid.dist[TdGrid.index_of(Vector2i(3, 7))]).is_equal(-1)


func test_blocking_only_the_door_entry_is_refused() -> void:
	var grid: TdGrid = TdGrid.new()
	var cells: Array[Vector2i] = [Vector2i(0, 3), Vector2i(1, 4), Vector2i(0, 5)]
	assert_int(grid.check(cells)).is_equal(TdGrid.Check.BLOCKS_PATH)


func test_slow_stud_marks_the_floor_around_it() -> void:
	var grid: TdGrid = TdGrid.new()
	grid.place([Vector2i(4, 4), Vector2i(5, 4)], 1, 0, BrickCatalog.Stud.SLOW)
	assert_int(grid.slow_zone[TdGrid.index_of(Vector2i(3, 3))]).is_equal(1)
	assert_int(grid.slow_zone[TdGrid.index_of(Vector2i(4, 5))]).is_equal(1)
	assert_int(grid.slow_zone[TdGrid.index_of(Vector2i(5, 4))]).is_equal(0)
	assert_int(grid.slow_zone[TdGrid.index_of(Vector2i(7, 4))]).is_equal(0)
	assert_int(grid.stud[TdGrid.index_of(Vector2i(5, 4))]).is_equal(BrickCatalog.Stud.NONE)


func test_grid_save_round_trip_and_bad_data() -> void:
	var grid: TdGrid = TdGrid.new()
	grid.place([Vector2i(1, 1), Vector2i(2, 1)], 3, 1, BrickCatalog.Stud.COIN)
	var json: Variant = JSON.parse_string(JSON.stringify(TdRug.to_dict(grid)))
	var loaded: TdGrid = TdGrid.new()
	assert_bool(TdRug.load_dict(loaded, SimJson.dict_of(json))).is_true()
	assert_array(Array(loaded.brick)).is_equal(Array(grid.brick))
	assert_array(Array(loaded.stud)).is_equal(Array(grid.stud))
	assert_array(Array(loaded.dist)).is_equal(Array(grid.dist))
	assert_bool(TdRug.load_dict(TdGrid.new(), {})).is_false()
	var blocked: Dictionary = TdRug.to_dict(grid)
	var bricks: Array = blocked["brick"]
	bricks[TdGrid.index_of(grid.goal)] = 1
	assert_bool(TdRug.load_dict(TdGrid.new(), blocked)).is_false()


func test_shapes_have_four_distinct_rotations_at_origin() -> void:
	for shape: int in BrickCatalog.SHAPE_COUNT:
		for rotation: int in 4:
			var cells: Array[Vector2i] = BrickCatalog.cells(shape, rotation)
			assert_int(cells.size()).is_equal(BrickCatalog.cell_count(shape))
			var seen: Dictionary[Vector2i, bool] = {}
			var min_x: int = 9
			var min_y: int = 9
			for cell: Vector2i in cells:
				seen[cell] = true
				min_x = mini(min_x, cell.x)
				min_y = mini(min_y, cell.y)
			assert_int(seen.size()).is_equal(cells.size())
			assert_int(min_x).is_equal(0)
			assert_int(min_y).is_equal(0)
	assert_object(BrickCatalog.extent(BrickCatalog.Shape.I4, 0)).is_equal(Vector2i(4, 1))
	assert_object(BrickCatalog.extent(BrickCatalog.Shape.I4, 1)).is_equal(Vector2i(1, 4))
	assert_array(BrickCatalog.cells(BrickCatalog.Shape.I4, 4)).is_equal(
		BrickCatalog.cells(BrickCatalog.Shape.I4, 0)
	)
	assert_array(BrickCatalog.cells(99, 0)).is_empty()
	assert_int(BrickCatalog.cell_count(-1)).is_equal(0)


func test_brick_piece_cells_and_save() -> void:
	var piece: BrickPiece = BrickPiece.create(BrickCatalog.Shape.O, 2, BrickCatalog.Stud.BOOST, 3)
	assert_array(piece.cells_at(0, Vector2i(4, 5))).contains_exactly_in_any_order(
		[Vector2i(4, 5), Vector2i(5, 5), Vector2i(4, 6), Vector2i(5, 6)]
	)
	var loaded: BrickPiece = BrickPiece.from_dict(piece.to_dict())
	assert_int(loaded.shape).is_equal(BrickCatalog.Shape.O)
	assert_int(loaded.color).is_equal(2)
	assert_int(loaded.stud).is_equal(BrickCatalog.Stud.BOOST)
	assert_int(loaded.stud_cell).is_equal(3)
	var broken: BrickPiece = BrickPiece.from_dict({"shape": 99, "stud_cell": 50, "color": -4})
	assert_int(broken.shape).is_equal(BrickCatalog.SHAPE_COUNT - 1)
	assert_int(broken.color).is_equal(0)
	assert_int(broken.stud_cell).is_less(BrickCatalog.cell_count(broken.shape))


func test_the_tables_number_the_cells_like_the_rug_does() -> void:
	assert_int(RugSize.SIZE).is_equal(TdGrid.SIZE)
	for index: int in RugSize.SIZE:
		assert_that(RugSize.cell_of(index)).is_equal(TdGrid.cell_of(index))
		assert_int(RugSize.index_of(TdGrid.cell_of(index))).is_equal(index)
