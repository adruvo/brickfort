class_name DeedRow
extends PanelContainer
## The three deeds of a room that was won, to take one along into the next run, with the words for
## the chosen one beside them. A star stands on those that are done. After the ending the whims of
## the house that were met (WhimBook) stand beside them: one deed, or up to two whims.

signal changed

const SIDE: float = 84.0
const WORDS: float = 420.0

var deed: int = DeedCatalog.NONE
## WhimCatalog.Whim of the next run.
var whims: Array[int] = []

var _room: int = RoomCatalog.Room.BEDROOM
var _places: Array[Button] = []
var _whims: Array[Button] = []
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
		var place: Button = _button(row, "Deed%d" % index)
		place.pressed.connect(_on_place.bind(index))
		place.draw.connect(_draw_place.bind(place, index))
		_places.append(place)
	for whim: int in WhimCatalog.COUNT:
		var place: Button = _button(row, "Whim%d" % whim)
		place.pressed.connect(_on_whim.bind(whim))
		place.draw.connect(_draw_whim.bind(place, whim))
		_whims.append(place)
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
	_show_whims(data, full_game)
	_title.text = DeedCatalog.name_key(deed)
	_text.text = tr(DeedCatalog.text_key(deed)).format(
		{"gifts": HelpParcel.line(DeedCatalog.GIFTS, tr)}
	)
	if not whims.is_empty():
		var names: PackedStringArray = PackedStringArray()
		for whim: int in whims:
			names.append(tr(WhimCatalog.name_key(whim)))
		_title.text = " + ".join(names)
		_text.text = tr(WhimCatalog.text_key(whims[-1]))
	for place: Button in _places:
		place.queue_redraw()


func _show_whims(data: Dictionary, full_game: bool) -> void:
	var open: bool = visible and WhimBook.is_open(data, _room, full_game)
	var known: Array[int] = WhimBook.known(data)
	for whim: int in WhimCatalog.COUNT:
		_whims[whim].visible = open and known.has(whim) and WhimCatalog.fits(_room, whim)
		_whims[whim].queue_redraw()
	whims = whims.filter(func(whim: int) -> bool: return _whims[whim].visible)


static func _button(row: HBoxContainer, id: String) -> Button:
	var place: Button = Button.new()
	place.name = id
	place.theme_type_variation = &"NicheButton"
	place.custom_minimum_size = Vector2(SIDE, SIDE)
	row.add_child(place)
	return place


## The button of the first, second or third deed of the room.
func place_of(index: int) -> Button:
	return _places[index]


func whim_place(whim: int) -> Button:
	return _whims[whim]


## A third one takes the place of the first.
func _on_whim(whim: int) -> void:
	deed = DeedCatalog.NONE
	if whims.has(whim):
		whims.erase(whim)
	else:
		whims.append(whim)
		whims = whims.slice(-WhimCatalog.TOGETHER)
	changed.emit()


## Pressed once more it is put back: a run without a promise is always possible.
func _on_place(index: int) -> void:
	var pressed: int = DeedCatalog.of_room(_room)[index]
	deed = DeedCatalog.NONE if deed == pressed else pressed
	whims.clear()
	changed.emit()


func _draw_place(place: Button, index: int) -> void:
	var here: int = DeedCatalog.of_room(_room)[index]
	var chosen: bool = here == deed
	var ink: Color = _frame(place, chosen)
	DeedGlyph.paint(place, here, place.size * 0.5, SIDE * 0.3, ink)
	if MetaProgress.deeds_done(Save.data, _room).has(here):
		_star(place)


func _draw_whim(place: Button, whim: int) -> void:
	var ink: Color = _frame(place, whims.has(whim))
	WhimGlyph.paint(place, whim, place.size * 0.5, SIDE * 0.3, ink)
	if WhimBook.won(Save.data).has(1 << whim):
		_star(place)


## The frame around what was chosen. Returns the ink for its drawing.
static func _frame(place: Button, chosen: bool) -> Color:
	if chosen:
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.bg_color = Color(Palette.ACCENT, 0.14)
		frame.border_color = Palette.ACCENT
		frame.set_border_width_all(3)
		frame.set_corner_radius_all(4)
		place.draw_style_box(frame, Rect2(Vector2.ZERO, place.size).grow(-2.0))
	return Palette.LIGHT if chosen else Palette.TEXT_DIM


static func _star(place: Button) -> void:
	var corner: Vector2 = Vector2(place.size.x - 15.0, 15.0)
	place.draw_colored_polygon(HudIcon.star_points(corner, 10.0, 4.5), Palette.STAR)
