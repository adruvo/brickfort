class_name DeedRow
extends PanelContainer
## The three deeds of a room that was won, to take one along into the next run, with the words for
## the chosen one beside them. A star stands on those that are done.

signal changed

const SIDE: float = 84.0
const WORDS: float = 420.0

var deed: int = DeedCatalog.NONE

var _room: int = RoomCatalog.Room.BEDROOM
var _places: Array[Button] = []
var _title: Label = Label.new()
var _text: Label = Label.new()


func _init() -> void:
	name = "Deeds"
	theme_type_variation = &"RowPanel"
	var flow: HFlowContainer = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 24)
	flow.add_theme_constant_override("v_separation", 8)
	add_child(flow)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	flow.add_child(row)
	for index: int in DeedCatalog.PER_ROOM:
		var place: Button = Button.new()
		place.name = "Deed%d" % index
		place.theme_type_variation = &"NicheButton"
		place.custom_minimum_size = Vector2(SIDE, SIDE)
		place.pressed.connect(_on_place.bind(index))
		place.draw.connect(_draw_place.bind(place, index))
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
	_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.y = 64.0
	words.add_child(_text)


## free: the kind of run allows a deed.
func refresh(data: Dictionary, room: int, free: bool, full_game: bool) -> void:
	_room = room
	visible = free and Road.deeds_open(data, room, full_game)
	if not visible or DeedCatalog.room_of(deed) != room:
		deed = DeedCatalog.NONE
	_title.text = DeedCatalog.name_key(deed)
	_text.text = tr(DeedCatalog.text_key(deed)).format(
		{"gifts": HelpParcel.line(DeedCatalog.GIFTS, tr)}
	)
	for place: Button in _places:
		place.queue_redraw()


## The button of the first, second or third deed of the room.
func place_of(index: int) -> Button:
	return _places[index]


## Pressed once more it is put back: a run without a promise is always possible.
func _on_place(index: int) -> void:
	var pressed: int = DeedCatalog.of_room(_room)[index]
	deed = DeedCatalog.NONE if deed == pressed else pressed
	changed.emit()


func _draw_place(place: Button, index: int) -> void:
	var here: int = DeedCatalog.of_room(_room)[index]
	var chosen: bool = here == deed
	if chosen:
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.bg_color = Color(Palette.ACCENT, 0.14)
		frame.border_color = Palette.ACCENT
		frame.set_border_width_all(3)
		frame.set_corner_radius_all(4)
		place.draw_style_box(frame, Rect2(Vector2.ZERO, place.size).grow(-2.0))
	var ink: Color = Palette.LIGHT if chosen else Palette.TEXT_DIM
	DeedGlyph.paint(place, here, place.size * 0.5, SIDE * 0.3, ink)
	if MetaProgress.deeds_done(Save.data, _room).has(here):
		var corner: Vector2 = Vector2(place.size.x - 15.0, 15.0)
		place.draw_colored_polygon(HudIcon.star_points(corner, 10.0, 4.5), Palette.STAR)
