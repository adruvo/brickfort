class_name PuzzleTile
extends Button
## The lid of one puzzle box: number, floor plan, name and the stars it earned.

const SMALLEST_NAME: int = 16
## Floor of each room.
const GROUND: Array[Color] = [
	Color("7fc4d4"), Color("e9eef2"), Color("f0c9bd"), Color("b98ac4"), Color("dcc48c")
]
## The lid of the boxes of each room.
const LID: Array[Color] = [
	Color("3c84b8"), Color("d9922e"), Color("cf6a62"), Color("7a4a9c"), Color("5f9440")
]
const BELT: Color = Color("5d6470")
const PIPE: Color = Color("8fa6b8")
const NEXT: Color = Color("e0631a")
const BOX: Color = Color("b5742f")

var mark: int = 0
var open: bool = true
## Locked because it belongs to the full game.
var paid: bool = false
## Only the floor plan, without lid, number and name.
var bare: bool = false:
	set(value):
		bare = value
		_name.visible = not value
		flat = value

var _index: int = 0
var _def: PuzzleDef
var _belts: Dictionary[Vector2i, int] = {}
var _name: Label = Label.new()
## Height of the name below the floor plan.
var _foot: float = 66.0


static func create(puzzle_index: int) -> PuzzleTile:
	var tile: PuzzleTile = PuzzleTile.new()
	tile._index = puzzle_index
	tile._def = PuzzleCatalog.puzzle(puzzle_index)
	tile._belts = RoomCatalog.belts(tile._def.room, tile._def.floor_seed, false)
	tile.name = "Puzzle%d" % puzzle_index
	tile._name.theme_type_variation = &"SmallBoldLabel"
	tile._name.text = tile._def.name_key()
	tile._name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tile._name.clip_text = true
	tile._name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tile.add_child(tile._name)
	tile._name.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	tile._name.offset_left = 10.0
	tile._name.offset_right = -10.0
	tile._name.offset_bottom = -10.0
	tile.set_narrow(false)
	tile.resized.connect(tile._fit_name)
	return tile


## A narrow tile writes the name on two lines.
func set_narrow(narrow: bool) -> void:
	_foot = 98.0 if narrow else 66.0
	_name.autowrap_mode = (TextServer.AUTOWRAP_WORD_SMART if narrow else TextServer.AUTOWRAP_OFF)
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.add_theme_constant_override("line_spacing", -5)
	_name.offset_top = 20.0 - _foot
	_fit_name()
	queue_redraw()


## A long name on one line gets a smaller font before it would lose letters.
func _fit_name() -> void:
	_name.remove_theme_font_size_override("font_size")
	var wide: float = size.x - 20.0
	if _name.autowrap_mode != TextServer.AUTOWRAP_OFF or wide <= 0.0:
		return
	var font: Font = _name.get_theme_font(&"font")
	var font_size: int = _name.get_theme_font_size(&"font_size")
	var needed: float = (
		font.get_string_size(tr(_name.text), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	)
	if needed > wide - 2.0:
		font_size = maxi(int(float(font_size) * (wide - 2.0) / needed), SMALLEST_NAME)
		_name.add_theme_font_size_override("font_size", font_size)


func _draw() -> void:
	var fade: float = 1.0 if open else 0.3
	_name.modulate.a = 1.0 if open else 0.5
	var area: Rect2 = Rect2(16.0, 14.0, size.x - 32.0, size.y - _foot)
	if bare:
		area = Rect2(Vector2(4.0, 4.0), size - Vector2(8.0, 8.0))
	var cell: float = minf(area.size.x / float(TdGrid.WIDTH), area.size.y / float(TdGrid.HEIGHT))
	var one: Vector2 = Vector2(cell, cell)
	var rug: Vector2 = Vector2(TdGrid.WIDTH, TdGrid.HEIGHT) * cell
	var at: Vector2 = area.position + (area.size - rug) * 0.5
	var ground: Color = GROUND[_def.room]
	# The lid has the color of its room, so the boxes come in groups.
	var lid: StyleBoxFlat = StyleBoxFlat.new()
	lid.bg_color = Color(LID[_def.room], 0.9 if open else 0.3)
	lid.set_corner_radius_all(10)
	if not bare:
		draw_style_box(lid, Rect2(7.0, 7.0, size.x - 14.0, area.end.y + 1.0))
	draw_rect(Rect2(at - Vector2(4, 4), rug + Vector2(8, 8)), Color(Palette.TEXT, 0.5 * fade))
	draw_rect(Rect2(at, rug), Color(ground, fade))
	for belt: Vector2i in _belts:
		draw_rect(Rect2(at + Vector2(belt) * cell, one), Color(BELT, fade))
	var ends: Array[Vector2i] = RoomCatalog.pipe(_def.room, _def.floor_seed)
	if ends.size() == 2:
		var half: Vector2 = one * 0.5
		var from: Vector2 = at + Vector2(ends[0]) * cell + half
		draw_line(from, at + Vector2(ends[1]) * cell + half, Color(PIPE, fade), cell * 0.5)
		for end: Vector2i in ends:
			draw_circle(at + Vector2(end) * cell + half, cell * 0.6, Color(BELT, fade))
	var stops: Array[Vector2i] = RoomCatalog.stops(_def.room, _def.floor_seed)
	if not stops.is_empty():
		draw_rect(Rect2(at + Vector2(stops[0]) * cell, one), Color(BOX, fade))
		draw_circle(
			at + (Vector2(stops[1]) + Vector2(0.5, 0.5)) * cell, cell * 0.5, Color(NEXT, fade)
		)
	if _def.room == RoomCatalog.Room.ATTIC:
		draw_rect(Rect2(at + Vector2(RoomCatalog.goal(_def.room)) * cell, one), Color(BOX, fade))
	for y: int in _def.map.size():
		for x: int in TdGrid.WIDTH:
			var color: int = PuzzleDef.color_of(_def.map[y][x])
			if color >= 0:
				var brick: Rect2 = Rect2(at + Vector2(x, y) * cell, one - Vector2.ONE)
				draw_rect(brick, Color(GameColors.brick(color), fade))
	if not bare:
		_draw_marks(area)


func _draw_marks(area: Rect2) -> void:
	var ink: Color = TrayLook.CREAM if open else Color(Palette.TEXT, 0.5)
	var font: Font = get_theme_font(&"font", &"SmallBoldLabel")
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font, Vector2(16.0, 42.0), str(_index + 1), left, -1.0, 30, ink)
	if not open:
		var side: Vector2 = Vector2(54.0, 54.0)
		var middle: Rect2 = Rect2(area.get_center() - side * 0.5, side)
		HudIcon.paint(self, HudIcon.Kind.LOCK, middle, Color.WHITE)
	for star: int in mark:
		var spot: Rect2 = Rect2(size.x - 48.0, 12.0 + float(star) * 38.0, 36.0, 36.0)
		HudIcon.paint(self, HudIcon.Kind.STAR, spot, Color.WHITE)
