class_name PuzzleTile
extends Button
## The lid of one puzzle box: number, floor plan, name and the stars it earned. One that is not
## open yet is wrapped as a present: no lock, no plan, only the color of its room.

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
		_draw_present(area)
		return
	var cell: float = minf(area.size.x / float(TdGrid.WIDTH), area.size.y / float(TdGrid.HEIGHT))
	var one: Vector2 = Vector2(cell, cell)
	var rug: Vector2 = Vector2(TdGrid.WIDTH, TdGrid.HEIGHT) * cell
	var at: Vector2 = area.position + (area.size - rug) * 0.5
	var ground: Color = GROUND[_def.room]
	# The lid has the color of its room, so the boxes come in groups.
	var lid: StyleBoxFlat = StyleBoxFlat.new()
	lid.bg_color = Color(LID[_def.room], 0.9)
	lid.set_corner_radius_all(10)
	if not bare:
		draw_style_box(lid, Rect2(7.0, 7.0, size.x - 14.0, area.end.y + 1.0))
	draw_rect(Rect2(at - Vector2(4, 4), rug + Vector2(8, 8)), Color(Palette.TEXT, 0.5))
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
		frame.set_border_width_all(6)
		frame.set_corner_radius_all(12)
		draw_style_box(frame, Rect2(5.0, 5.0, size.x - 10.0, area.end.y + 5.0))


func _draw_number(ink: Color) -> void:
	var font: Font = get_theme_font(&"font", &"SmallBoldLabel")
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	draw_string(font, Vector2(16.0, 42.0), str(_index + 1), left, -1.0, 30, ink)


## Paper in the color of the room, a ribbon around it and a bow on top.
func _draw_present(area: Rect2) -> void:
	var paper: Color = LID[_def.room].lerp(TrayLook.CREAM, 0.35)
	var ribbon: Color = TrayLook.CREAM.lerp(LID[_def.room], 0.12)
	var box: Rect2 = area.grow_individual(-6.0, -area.size.y * 0.2, -6.0, 0.0)
	var wide: float = minf(box.size.x, box.size.y * 1.15)
	box = Rect2(box.get_center().x - wide * 0.5, box.position.y, wide, box.size.y)
	var wrap: StyleBoxFlat = StyleBoxFlat.new()
	wrap.bg_color = paper
	wrap.set_corner_radius_all(8)
	draw_style_box(wrap, box)
	# Dots on the paper.
	for y: int in 3:
		for x: int in 4:
			var share: Vector2 = Vector2(0.12 + 0.25 * float(x), 0.4 + 0.24 * float(y))
			draw_circle(box.position + box.size * share, wide * 0.025, paper.lightened(0.25))
	var strip: float = wide * 0.13
	var middle: Vector2 = box.get_center()
	draw_rect(Rect2(middle.x - strip * 0.5, box.position.y, strip, box.size.y), ribbon)
	wrap.bg_color = paper.darkened(0.14)
	var lid: Rect2 = Rect2(
		box.position - Vector2(6.0, 0.0), Vector2(wide + 12.0, box.size.y * 0.24)
	)
	draw_style_box(wrap, lid)
	draw_rect(Rect2(middle.x - strip * 0.5, lid.position.y, strip, lid.size.y), ribbon)
	var knot: Vector2 = Vector2(middle.x, lid.position.y)
	for side: float in [-1.0, 1.0]:
		var loop: PackedVector2Array = PackedVector2Array()
		for step: int in 13:
			var angle: float = TAU * float(step) / 12.0
			var at: Vector2 = Vector2(cos(angle) * 0.17, sin(angle) * 0.1) * wide
			loop.append(knot + at.rotated(side * 0.5) + Vector2(side * 0.15, -0.08) * wide)
		draw_colored_polygon(loop.slice(0, 12), ribbon)
	draw_circle(knot, wide * 0.07, ribbon.darkened(0.08), true, -1.0, true)
	if not bare:
		_draw_number(Color(Palette.TEXT, 0.75))
