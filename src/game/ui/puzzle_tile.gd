class_name PuzzleTile
extends Button
## The lid of one puzzle box: number, floor plan, name and the stars it earned. One that is not
## open yet is a closed box: no plan, only wood in the color of its room.

const SMALLEST_NAME: int = 16
## Floor of each room.
const GROUND: Array[Color] = [
	Color("3a4657"),
	Color("5b5f62"),
	Color("4a5f66"),
	Color("5c4a3e"),
	Color("4b5540"),
	Color("4d4643")
]
## The lid of the boxes of each room.
const LID: Array[Color] = [
	Color("26344a"),
	Color("5a3f22"),
	Color("24464c"),
	Color("4a2f26"),
	Color("33432a"),
	Color("3b2c29")
]
const BELT: Color = Color("23262b")
const PIPE: Color = Color("7d8a94")
const NEXT: Color = Color("d08a3c")
const BOX: Color = Color("a8783c")
const WOOD: Color = Color("2e2620")
const BRASS: Color = Color("8c7a58")

var mark: int = 0
var open: bool = true
## Locked because it belongs to the full game.
var paid: bool = false
## The box to open now: it has a bright frame.
var next: bool = false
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
	_name.modulate.a = 1.0 if open else 0.6
	var area: Rect2 = Rect2(16.0, 14.0, size.x - 32.0, size.y - _foot)
	if bare:
		# As wide as the floor is for its height, in the middle.
		var high: float = size.y - 8.0
		var wide: float = minf(size.x - 8.0, high * float(TdGrid.WIDTH) / float(TdGrid.HEIGHT))
		area = Rect2((size.x - wide) * 0.5, 4.0, wide, high)
	if not open:
		_draw_closed(area)
		return
	var cell: float = minf(area.size.x / float(TdGrid.WIDTH), area.size.y / float(TdGrid.HEIGHT))
	var one: Vector2 = Vector2(cell, cell)
	var rug: Vector2 = Vector2(TdGrid.WIDTH, TdGrid.HEIGHT) * cell
	var at: Vector2 = area.position + (area.size - rug) * 0.5
	var ground: Color = GROUND[_def.room]
	# The lid has the color of its room, so the boxes come in groups.
	var lid: StyleBoxFlat = StyleBoxFlat.new()
	lid.bg_color = LID[_def.room]
	lid.set_corner_radius_all(1)
	if not bare:
		draw_style_box(lid, Rect2(7.0, 7.0, size.x - 14.0, area.end.y + 1.0))
	draw_rect(Rect2(at - Vector2(4, 4), rug + Vector2(8, 8)), Color(Palette.BACKGROUND_DEEP, 0.7))
	draw_rect(Rect2(at, rug), ground)
	for belt: Vector2i in _belts:
		draw_rect(Rect2(at + Vector2(belt) * cell, one), BELT)
	var ends: Array[Vector2i] = RoomCatalog.pipe(_def.room, _def.floor_seed)
	if ends.size() == 2:
		var half: Vector2 = one * 0.5
		var from: Vector2 = at + Vector2(ends[0]) * cell + half
		draw_line(from, at + Vector2(ends[1]) * cell + half, PIPE, cell * 0.5)
		for end: Vector2i in ends:
			draw_circle(at + Vector2(end) * cell + half, cell * 0.6, BELT)
	var stops: Array[Vector2i] = RoomCatalog.stops(_def.room, _def.floor_seed)
	if not stops.is_empty():
		draw_rect(Rect2(at + Vector2(stops[0]) * cell, one), BOX)
		draw_circle(at + (Vector2(stops[1]) + Vector2(0.5, 0.5)) * cell, cell * 0.5, NEXT)
	if _def.room == RoomCatalog.Room.ATTIC:
		draw_rect(Rect2(at + Vector2(RoomCatalog.goal(_def.room)) * cell, one), BOX)
	for y: int in _def.map.size():
		for x: int in TdGrid.WIDTH:
			var color: int = PuzzleDef.color_of(_def.map[y][x])
			if color >= 0:
				var brick: Rect2 = Rect2(at + Vector2(x, y) * cell, one - Vector2.ONE)
				draw_rect(brick, GameColors.brick(color))
	if not bare:
		_draw_marks(area)


func _draw_marks(area: Rect2) -> void:
	_draw_number(TrayLook.CREAM)
	for star: int in mark:
		var spot: Rect2 = Rect2(size.x - 48.0, 12.0 + float(star) * 38.0, 36.0, 36.0)
		HudIcon.paint(self, HudIcon.Kind.STAR, spot, Color.WHITE)
	if next:
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.draw_center = false
		frame.border_color = Palette.STAR
		frame.set_border_width_all(3)
		frame.set_corner_radius_all(2)
		draw_style_box(frame, Rect2(5.0, 5.0, size.x - 10.0, area.end.y + 5.0))


func _draw_number(ink: Color) -> void:
	var font: Font = get_theme_font(&"font", &"SmallBoldLabel")
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font, Vector2(16.0, 42.0), str(_index + 1), left, -1.0, 30, ink)


## A closed wooden box: a plank lid stained in the color of the room, brass corners and a lock.
func _draw_closed(area: Rect2) -> void:
	var wide: float = minf(area.size.x, area.size.y * 1.2)
	var high: float = minf(area.size.y, wide * 0.8)
	var box: Rect2 = Rect2(area.get_center().x - wide * 0.5, area.end.y - high, wide, high)
	var stain: Color = WOOD.lerp(LID[_def.room], 0.45)
	draw_rect(box, stain)
	var plank: float = high / 4.0
	for row: int in 4:
		var from: Vector2 = box.position + Vector2(0.0, plank * float(row))
		draw_rect(Rect2(from, Vector2(wide, 1.5)), stain.lightened(0.16))
		draw_rect(Rect2(from + Vector2(0.0, plank - 1.5), Vector2(wide, 1.5)), stain.darkened(0.5))
		var knot: float = fposmod(float(_index * 7 + row * 5) * 0.137, 0.8) + 0.1
		draw_line(
			from + Vector2(wide * knot * 0.6, plank * 0.55),
			from + Vector2(wide * (knot * 0.6 + 0.3), plank * 0.5),
			stain.darkened(0.25),
			1.5
		)
	draw_rect(box, stain.darkened(0.6), false, 2.0)
	var metal: float = wide * 0.12
	for corner: Vector2 in [Vector2.ZERO, Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2.ONE]:
		var at: Vector2 = box.position + box.size * corner
		var way: Vector2 = Vector2.ONE - corner * 2.0
		draw_colored_polygon(
			[at, at + Vector2(way.x * metal, 0.0), at + Vector2(0.0, way.y * metal)], BRASS
		)
	var middle: Vector2 = box.get_center()
	var plate: Vector2 = Vector2(0.17, 0.24) * high
	draw_rect(Rect2(middle - plate, plate * 2.0), BRASS)
	draw_rect(Rect2(middle - plate, plate * 2.0), BRASS.darkened(0.5), false, 1.5)
	draw_circle(middle - Vector2(0.0, plate.y * 0.25), plate.x * 0.34, WOOD.darkened(0.6))
	draw_rect(
		Rect2(middle.x - plate.x * 0.15, middle.y - plate.y * 0.2, plate.x * 0.3, plate.y * 0.75),
		WOOD.darkened(0.6)
	)
	if not bare:
		_draw_number(TrayLook.CREAM)
