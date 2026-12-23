class_name PuzzleScreen
extends MenuPage
## The shelves of puzzle boxes. The box to open next lies big on the side (PuzzleCard), with what
## it is about; pointing at another box shows that one. The boxes stand on shelves of eight, each
## with its stars. A box that is not open yet is a wrapped present in the color of its room and
## says which boxes open it. A solved box wears a star, one solved without a hint two.

signal chosen(index: int)

const IN_SHELF: int = 8
const CARD_WIDE: float = 520.0

var card: PuzzleCard

var _tiles: Array[PuzzleTile] = []
var _next: int = 0
var _split: BoxContainer = BoxContainer.new()
var _grids: Array[GridContainer] = []
var _scroll: ScrollContainer = ScrollContainer.new()
var _icons: ToyIcons = ToyIcons.new()


func _ready() -> void:
	build("PuzzleScreen", "PUZZLES_TITLE", BrickHeader.BLUE)
	var solved: Array = MetaProgress.puzzles_solved(Save.data)
	var full_game: bool = Platform.entitlements.is_full_game()
	add_count("%d/%d" % [solved.size(), PuzzleCatalog.count()])
	fill_height()
	add_child(_icons)
	_next = maxi(PuzzleCatalog.next_open(solved, full_game), 0)
	_split.add_theme_constant_override("separation", 20)
	_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_split)
	card = PuzzleCard.create(_icons)
	card.pressed.connect(func() -> void: _on_tile(card.index))
	_split.add_child(card)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.follow_focus = true
	_split.add_child(_scroll)
	# Room for the bar and for the focus ring of the lids at the edge.
	var edge: MarginContainer = MarginContainer.new()
	for side: String in ["margin_left", "margin_top", "margin_bottom"]:
		edge.add_theme_constant_override(side, 8)
	edge.add_theme_constant_override("margin_right", 22)
	edge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(edge)
	var shelves: VBoxContainer = VBoxContainer.new()
	shelves.add_theme_constant_override("separation", 10)
	edge.add_child(shelves)
	for index: int in PuzzleCatalog.count():
		if index % IN_SHELF == 0:
			_add_shelf(shelves, index)
		var lid: PuzzleTile = PuzzleTile.create(index)
		lid.mark = MetaProgress.puzzle_mark(Save.data, PuzzleCatalog.ids()[index])
		lid.open = PuzzleCatalog.is_open(index, solved, full_game)
		lid.paid = index >= PuzzleCatalog.FREE and not full_game
		lid.next = index == _next and lid.mark == 0
		lid.pressed.connect(_on_tile.bind(index))
		lid.focus_entered.connect(_show_box.bind(index))
		lid.mouse_entered.connect(_show_box.bind(index))
		_grids[-1].add_child(lid)
		_tiles.append(lid)
	relayout()
	_show_box(_next)
	UiOverlay.focus(_tiles[_next])
	_show_next.call_deferred(_tiles[_next])


func layout(portrait: bool, full: Vector2) -> void:
	_split.vertical = portrait
	card.turn(portrait)
	card.custom_minimum_size.x = 0.0 if portrait else CARD_WIDE
	for grid: GridContainer in _grids:
		grid.columns = 4 if portrait else IN_SHELF if full.x > 1900.0 else 6
	for lid: PuzzleTile in _tiles:
		lid.set_narrow(true)
		lid.custom_minimum_size = Vector2(
			220.0 if portrait else 148.0, 218.0 if portrait else 226.0
		)


## A shelf begins with its number and the stars on it.
func _add_shelf(shelves: VBoxContainer, first: int) -> void:
	var stars: int = 0
	var most: int = 0
	for index: int in range(first, mini(first + IN_SHELF, PuzzleCatalog.count())):
		stars += MetaProgress.puzzle_mark(Save.data, PuzzleCatalog.ids()[index])
		most += MetaProgress.PUZZLE_CLEAN
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	@warning_ignore("integer_division")
	var words: String = tr("PUZZLE_SHELF").format({"number": first / IN_SHELF + 1})
	var title: Label = label(words, &"SmallBoldLabel", false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	head.add_child(HudIcon.create(HudIcon.Kind.STAR, 34.0))
	var count: Label = label("%d/%d" % [stars, most], &"SmallBoldLabel", false)
	count.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(count)
	shelves.add_child(head)
	var grid: GridContainer = GridContainer.new()
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	shelves.add_child(grid)
	_grids.append(grid)


func _show_box(index: int) -> void:
	if card.index != index:
		card.show_box(index, _tiles[index], _tiles[index].next)


## Once the lids have their places.
func _show_next(next: PuzzleTile) -> void:
	for frame: int in 2:
		await get_tree().process_frame
	if is_instance_valid(next):
		_scroll.ensure_control_visible(next)


func tile(index: int) -> PuzzleTile:
	return _tiles[index]


func _on_tile(index: int) -> void:
	if _tiles[index].open:
		chosen.emit(index)
	elif _tiles[index].paid:
		UiOverlay.open(content, UpsellScreen.new(), self)
	else:
		# The card says which boxes open it.
		_show_box(index)
		Audio.play_ui(&"ui_click")
