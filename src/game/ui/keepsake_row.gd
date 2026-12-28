class_name KeepsakeRow
extends PanelContainer
## What the player takes along into the next run: an empty place and the keepsakes that were found
## so far (KeepsakeCatalog), with the words for the chosen one beside them. A star stands on those
## the chosen room was already won with.

signal changed

const SIDE: float = 84.0
const WORDS: float = 420.0

var keepsake: int = KeepsakeCatalog.NONE

var _room: int = RoomCatalog.Room.BEDROOM
var _places: Array[Button] = []
var _title: Label = Label.new()
var _text: Label = Label.new()


func _init() -> void:
	name = "Keepsakes"
	theme_type_variation = &"RowPanel"
	var flow: HFlowContainer = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 24)
	flow.add_theme_constant_override("v_separation", 8)
	add_child(flow)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	flow.add_child(row)
	for id: int in range(KeepsakeCatalog.NONE, KeepsakeCatalog.COUNT):
		var place: Button = Button.new()
		place.name = "Keepsake%d" % (id + 1)
		place.theme_type_variation = &"NicheButton"
		place.custom_minimum_size = Vector2(SIDE, SIDE)
		place.pressed.connect(_on_place.bind(id))
		place.draw.connect(_draw_place.bind(place, id))
		row.add_child(place)
		_places.append(place)
	var words: VBoxContainer = VBoxContainer.new()
	words.custom_minimum_size = Vector2(WORDS, SIDE)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	flow.add_child(words)
	_title.theme_type_variation = &"SmallBoldLabel"
	words.add_child(_title)
	_text.theme_type_variation = &"DimLabel"
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.y = 64.0
	words.add_child(_text)


## Shows what this profile found. free: the kind of run allows a keepsake.
func refresh(data: Dictionary, room: int, free: bool) -> void:
	_room = room
	var found: int = 0
	for id: int in KeepsakeCatalog.COUNT:
		var open: bool = Road.has_keepsake(data, id)
		_places[id + 1].visible = open
		found += 1 if open else 0
	visible = free and found > 0
	if not Road.has_keepsake(data, keepsake):
		keepsake = KeepsakeCatalog.NONE
	_title.text = KeepsakeCatalog.name_key(keepsake)
	_text.text = KeepsakeCatalog.text_key(keepsake)
	for place: Button in _places:
		place.queue_redraw()


## The button of a keepsake, NONE for the empty place.
func place_of(id: int) -> Button:
	return _places[id + 1]


func _on_place(id: int) -> void:
	keepsake = id
	changed.emit()


func _draw_place(place: Button, id: int) -> void:
	var middle: Vector2 = place.size * 0.5
	var chosen: bool = id == keepsake
	if chosen:
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.bg_color = Color(Palette.ACCENT, 0.14)
		frame.border_color = Palette.ACCENT
		frame.set_border_width_all(3)
		frame.set_corner_radius_all(4)
		place.draw_style_box(frame, Rect2(Vector2.ZERO, place.size).grow(-2.0))
	paint(place, id, middle, SIDE * 0.3, Palette.LIGHT if chosen else Palette.TEXT_DIM)
	if MetaProgress.keepsake_mark(Save.data, _room, id):
		var corner: Vector2 = Vector2(place.size.x - 15.0, 15.0)
		place.draw_colored_polygon(HudIcon.star_points(corner, 10.0, 4.5), Palette.STAR)


## The thing itself in one ink. u: half of its height.
static func paint(on: CanvasItem, id: int, c: Vector2, u: float, ink: Color) -> void:
	match id:
		KeepsakeCatalog.Keepsake.KEY:
			on.draw_arc(c + Vector2(0.0, -0.6) * u, u * 0.36, 0.0, TAU, 24, ink, 5.0, true)
			on.draw_line(c + Vector2(0.0, -0.24) * u, c + Vector2(0.0, 1.0) * u, ink, 5.0, true)
			for y: float in [0.6, 0.95]:
				on.draw_line(c + Vector2(0.0, y) * u, c + Vector2(0.45, y) * u, ink, 5.0)
		KeepsakeCatalog.Keepsake.LIST:
			on.draw_rect(
				Rect2(c + Vector2(-0.65, -0.95) * u, Vector2(1.3, 1.9) * u), ink, false, 3.0
			)
			for y: float in [-0.5, -0.05, 0.4]:
				var long: float = 0.4 if y < 0.3 else 0.1
				on.draw_line(c + Vector2(-0.4, y) * u, c + Vector2(long, y) * u, ink, 4.0)
		KeepsakeCatalog.Keepsake.BUCKET:
			var pail: PackedVector2Array = [
				c + Vector2(-0.8, -0.3) * u,
				c + Vector2(0.8, -0.3) * u,
				c + Vector2(0.55, 0.95) * u,
				c + Vector2(-0.55, 0.95) * u
			]
			on.draw_colored_polygon(pail, ink)
			on.draw_arc(c + Vector2(0.0, -0.3) * u, u * 0.72, PI, TAU, 20, ink, 3.0, true)
		KeepsakeCatalog.Keepsake.PHOTO:
			on.draw_rect(
				Rect2(c + Vector2(-0.9, -0.75) * u, Vector2(1.8, 1.5) * u), ink, false, 4.0
			)
			on.draw_circle(c + Vector2(0.0, -0.15) * u, u * 0.24, ink, true, -1.0, true)
			on.draw_arc(c + Vector2(0.0, 0.62) * u, u * 0.42, PI, TAU, 16, ink, 5.0, true)
		KeepsakeCatalog.Keepsake.MARBLE:
			on.draw_arc(c, u * 0.88, 0.0, TAU, 36, ink, 4.0, true)
			on.draw_arc(c + Vector2(-0.5, 0.1) * u, u * 0.75, -0.9, 0.9, 16, ink, 5.0, true)
			on.draw_arc(
				c + Vector2(0.62, -0.1) * u, u * 0.75, PI - 0.7, PI + 0.7, 16, ink, 3.0, true
			)
		KeepsakeCatalog.Keepsake.CANDLE:
			on.draw_rect(Rect2(c + Vector2(-0.35, 0.0) * u, Vector2(0.7, 0.85) * u), ink)
			on.draw_line(c + Vector2(-0.8, 0.92) * u, c + Vector2(0.8, 0.92) * u, ink, 5.0, true)
			var flame: PackedVector2Array = [
				c + Vector2(0.0, -1.0) * u,
				c + Vector2(0.26, -0.45) * u,
				c + Vector2(0.0, -0.12) * u,
				c + Vector2(-0.26, -0.45) * u
			]
			on.draw_colored_polygon(flame, ink)
		_:
			for turn: int in 10:
				var way: float = TAU * float(turn) / 10.0
				on.draw_arc(c, u * 0.75, way, way + 0.36, 5, ink, 3.0, true)
