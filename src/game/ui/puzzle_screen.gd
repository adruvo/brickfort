class_name PuzzleScreen
extends MenuPage
## The shelf of puzzle boxes: twenty-five lids with the floor plan on them. A solved box wears
## a star, one solved without a hint two.

signal chosen(index: int)

var _tiles: Array[PuzzleTile] = []
var _grid: GridContainer = GridContainer.new()


func _ready() -> void:
	build("PuzzleScreen", "PUZZLES_TITLE")
	var solved: Array = MetaProgress.puzzles_solved(Save.data)
	var full_game: bool = Platform.entitlements.is_full_game()
	add_count("%d/%d" % [solved.size(), PuzzleCatalog.count()])
	body.add_child(label("PUZZLES_HINT", &"DimLabel"))
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	body.add_child(_grid)
	for index: int in PuzzleCatalog.count():
		var lid: PuzzleTile = PuzzleTile.create(index)
		lid.mark = MetaProgress.puzzle_mark(Save.data, PuzzleCatalog.ids()[index])
		lid.open = PuzzleCatalog.is_open(index, solved, full_game)
		lid.paid = index >= PuzzleCatalog.FREE and not full_game
		lid.pressed.connect(_on_tile.bind(index))
		_grid.add_child(lid)
		_tiles.append(lid)
	relayout()
	var next: int = PuzzleCatalog.next_open(solved, full_game)
	UiOverlay.focus(_tiles[maxi(next, 0)])


func layout(portrait: bool, full: Vector2) -> void:
	_grid.columns = 4 if portrait else 9
	var rows: float = 7.0 if portrait else 3.0
	var high: float = (full.y - 400.0) / rows - 12.0
	for lid: PuzzleTile in _tiles:
		lid.set_narrow(not portrait)
		lid.custom_minimum_size = Vector2(228.0 if portrait else 188.0, clampf(high, 190.0, 260.0))


func tile(index: int) -> PuzzleTile:
	return _tiles[index]


func _on_tile(index: int) -> void:
	if _tiles[index].open:
		chosen.emit(index)
	elif _tiles[index].paid:
		UiOverlay.open(content, UpsellScreen.new(), self)
	else:
		Audio.play_ui(&"ui_error")
		Events.toast_requested.emit("PUZZLES_LOCKED")
