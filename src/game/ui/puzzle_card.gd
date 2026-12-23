class_name PuzzleCard
extends PanelContainer
## The box the player looks at on the shelf of puzzles, big: its floor plan, what it is about, the
## bugs that come, what lies in it and the stars it gives. A box that is still wrapped says which
## two boxes open it, instead of a lock.

signal pressed

## The least room for the plan. It grows into what the words leave of the card.
const PLAN: Vector2 = Vector2(300.0, 150.0)
const PLAN_TALL: Vector2 = Vector2(230.0, 300.0)
const THING: float = 54.0
const STAR: float = 40.0
## Things in one row at most: a box never has more kinds of toys or bugs.
const MOST: int = 6

var play_button: Button = Button.new()
var index: int = -1

var _icons: ToyIcons
var _rows: BoxContainer = BoxContainer.new()
var _plan: Control = Control.new()
var _over: Label = MenuPage.label("", &"SmallBoldLabel", false)
var _title: Label = MenuPage.label("", &"HeaderLabel")
var _text: Label = MenuPage.label("", &"DimLabel", false)
var _bugs: HBoxContainer = HBoxContainer.new()
var _toys: HBoxContainer = HBoxContainer.new()
var _stars: Control = Control.new()
var _rule: Label = MenuPage.label("PUZZLE_RULE", &"DimLabel")
var _mark: int = 0


static func create(icons: ToyIcons) -> PuzzleCard:
	var card: PuzzleCard = PuzzleCard.new()
	card._icons = icons
	card._build()
	return card


func _build() -> void:
	name = "PuzzleCard"
	add_theme_stylebox_override("panel", TrayLook.paper())
	_rows.add_theme_constant_override("separation", 14)
	add_child(_rows)
	_plan.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.add_child(_plan)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 6)
	_rows.add_child(words)
	_over.add_theme_color_override("font_color", Palette.ACCENT)
	_title.add_theme_font_size_override("font_size", 40)
	_title.add_theme_constant_override("line_spacing", -8)
	_text.add_theme_font_size_override("font_size", 28)
	for line: Label in [_over, _title, _text]:
		words.add_child(line)
	for row: HBoxContainer in [_bugs, _toys]:
		row.add_theme_constant_override("separation", 10)
		words.add_child(row)
	_stars.custom_minimum_size = Vector2((STAR + 8.0) * float(MetaProgress.PUZZLE_CLEAN), STAR)
	_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stars.draw.connect(_draw_stars)
	_rule.add_theme_font_size_override("font_size", 24)
	_rule.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pay: HBoxContainer = HBoxContainer.new()
	pay.add_theme_constant_override("separation", 10)
	pay.add_child(_stars)
	pay.add_child(_rule)
	words.add_child(pay)
	play_button.name = "PlayBox"
	play_button.theme_type_variation = &"PrimaryButton"
	play_button.custom_minimum_size.y = 92.0
	play_button.pressed.connect(pressed.emit)
	words.add_child(play_button)


## tall: the plan stands beside the words, for the narrow screen of a phone held upright.
func turn(tall: bool) -> void:
	_rows.vertical = not tall
	_plan.custom_minimum_size = PLAN_TALL if tall else PLAN
	_plan.size_flags_vertical = Control.SIZE_SHRINK_CENTER if tall else Control.SIZE_EXPAND_FILL


## next: this is the box the shelf wants to be opened now.
func show_box(puzzle: int, tile: PuzzleTile, next: bool) -> void:
	index = puzzle
	_mark = tile.mark
	var def: PuzzleDef = PuzzleCatalog.puzzle(puzzle)
	for child: Node in _plan.get_children():
		child.queue_free()
	var plan: PuzzleTile = PuzzleTile.create(puzzle)
	plan.name = "Plan"
	plan.open = tile.open
	plan.bare = true
	plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plan.focus_mode = Control.FOCUS_NONE
	plan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_plan.add_child(plan)
	var over: String = "PUZZLE_NOW" if next else ("PUZZLE_SOLVED" if _mark > 0 else "PUZZLE_OPEN")
	if not tile.open:
		over = "PUZZLE_WRAPPED"
	_over.text = "%d. %s" % [puzzle + 1, tr(over)]
	_title.text = def.name_key()
	_text.text = tr(def.text_key()) if tile.open else wrapped_line(puzzle, tile.paid)
	_bugs.visible = tile.open
	_toys.visible = tile.open
	_stars.visible = tile.open
	_rule.visible = tile.open and _mark < MetaProgress.PUZZLE_CLEAN
	_stars.queue_redraw()
	play_button.visible = tile.open or tile.paid
	play_button.text = "PUZZLE_AGAIN" if _mark > 0 else "PUZZLE_PLAY"
	if tile.paid:
		play_button.text = "PUZZLE_FULL_GAME"
	if tile.open:
		_show_things(def)


## Which boxes open this one.
func wrapped_line(puzzle: int, paid: bool) -> String:
	if paid:
		return tr("PUZZLE_MORE_FULL")
	var names: Array[String] = []
	for before: int in [puzzle - 2, puzzle - 1]:
		names.append("%d. %s" % [before + 1, tr(PuzzleCatalog.puzzle(before).name_key())])
	return tr("PUZZLE_OPENS").format({"one": names[0], "two": names[1]})


func _show_things(def: PuzzleDef) -> void:
	for row: HBoxContainer in [_bugs, _toys]:
		for child: Node in row.get_children():
			row.remove_child(child)
			child.queue_free()
	for bug: Vector2i in WaveTable.summary_of(def.groups):
		_thing(_bugs, _icons.bug_texture(bug.x), bug.y)
	var counts: Dictionary[int, int] = {}
	for toy: Vector2i in def.toys:
		counts[toy.x] = counts.get(toy.x, 0) + 1
	for toy: int in counts:
		_thing(_toys, _icons.texture(toy), counts[toy])


func _thing(row: HBoxContainer, texture: Texture2D, number: int) -> void:
	if row.get_child_count() >= MOST * 2:
		return
	var picture: TextureRect = TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(THING, THING)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(picture)
	var count: Label = MenuPage.label("x%d" % number, &"SmallBoldLabel", false)
	count.autowrap_mode = TextServer.AUTOWRAP_OFF
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(count)


func _draw_stars() -> void:
	for star: int in MetaProgress.PUZZLE_CLEAN:
		var spot: Rect2 = Rect2(float(star) * (STAR + 8.0), 0.0, STAR, STAR)
		var tint: Color = Color.WHITE if star < _mark else Color(0.45, 0.38, 0.36, 0.4)
		HudIcon.paint(_stars, HudIcon.Kind.STAR, spot, tint)
