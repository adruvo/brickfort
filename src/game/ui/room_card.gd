class_name RoomCard
extends Button
## One room on the room select screen, with its name on the wood or paint of that room: its
## picture, the best run there and the rule of the room, or what opens the door when it is still
## closed.

## The shortest the text under the picture may be; RoomSelectScreen raises it to the lines
## of the longest text, so every picture gets the same height and every name the same line.
const TEXT_HEIGHT: float = 136.0

var id: int = 0
var open: bool = false
## Draws the frame of the chosen room.
var chosen: bool = false:
	set(value):
		chosen = value
		queue_redraw()

var _text: Label = Label.new()


static func create(room: int, is_open: bool) -> RoomCard:
	var card: RoomCard = RoomCard.new()
	card.id = room
	card.open = is_open
	return card


func _ready() -> void:
	name = "Room%d" % id
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 12)
	add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 4)
	margin.add_child(column)
	var viewport: RoomPicture = RoomPicture.create(id)
	add_child(viewport)
	var picture: TextureRect = TextureRect.new()
	picture.texture = viewport.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(picture)
	picture.self_modulate = Color.WHITE if open else Color(0.5, 0.52, 0.6)
	if not open:
		# A closed door reads as closed at a glance, not only by its darker picture.
		var lock: CenterContainer = CenterContainer.new()
		lock.name = "Lock"
		lock.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.add_child(HudIcon.create(HudIcon.Kind.LOCK, 84.0))
		picture.add_child(lock)
	var head: VBoxContainer = VBoxContainer.new()
	head.add_theme_constant_override("separation", 0)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate: PanelContainer = PanelContainer.new()
	plate.name = "Plate"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", plate_of(id, open))
	column.add_child(plate)
	plate.add_child(head)
	var title: Label = Label.new()
	title.theme_type_variation = &"StatLabel"
	title.text = RoomCatalog.name_key(id)
	title.add_theme_color_override("font_color", TrayLook.CREAM)
	head.add_child(title)
	var progress: Label = Label.new()
	progress.theme_type_variation = &"SmallBoldLabel"
	progress.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	progress.text = _progress()
	# Six cards in a row leave no room for both numbers in one line.
	progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	progress.add_theme_color_override("font_color", TrayLook.CREAM)
	head.add_child(progress)
	if MetaProgress.is_golden(Save.data, id):
		progress.text += "  -  " + tr("ROOMS_GOLD")
		progress.add_theme_color_override("font_color", Palette.STAR)
	elif MetaProgress.room_wins(Save.data, id) > 0:
		# On the way to the golden window.
		var waves: Dictionary[String, int] = {
			"have": MetaProgress.room_waves(Save.data, id), "need": MetaProgress.STEADY
		}
		progress.text += "  -  " + tr("ROOMS_STEADY").format(waves)
	var text: Label = _text
	text.theme_type_variation = &"DimLabel"
	text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	text.text = tr(RoomCatalog.text_key(id)) if open else _lock_text()
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(0.0, TEXT_HEIGHT)
	column.add_child(text)


## The plate under the name of a room, in the color of its furniture.
static func plate_of(room: int, lit: bool) -> StyleBoxFlat:
	var look: TrayLook = TrayLook.of(room)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = look.back if lit else look.back.lerp(Palette.SURFACE, 0.6)
	box.border_color = look.metal
	box.border_width_top = 2
	box.content_margin_left = 12.0
	box.content_margin_right = 8.0
	box.content_margin_top = 6.0
	box.content_margin_bottom = 6.0
	return box


## Lines the text under the picture takes at the width the card has now.
func text_lines() -> int:
	return _text.get_line_count()


## Keeps room for this many lines of text, so the picture above stays as high as its
## neighbours'.
func hold_lines(lines: int) -> void:
	var line: float = float(_text.get_line_height())
	var spacing: float = float(_text.get_theme_constant(&"line_spacing"))
	var high: float = maxf(TEXT_HEIGHT, line * lines + spacing * maxi(lines - 1, 0))
	_text.custom_minimum_size = Vector2(0.0, ceilf(high))


func _draw() -> void:
	if not chosen:
		return
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(Palette.ACCENT_BRIGHT, 0.0)
	box.border_color = Palette.ACCENT_BRIGHT
	box.set_border_width_all(3)
	box.set_corner_radius_all(2)
	draw_style_box(box, Rect2(Vector2.ZERO, size))


func _progress() -> String:
	if not open:
		return ""
	var wins: int = MetaProgress.room_wins(Save.data, id)
	var best: int = MetaProgress.room_best_wave(Save.data, id)
	if wins > 0:
		return tr("ROOMS_WINS").format({"wins": wins})
	return tr("ROOMS_BEST").format({"wave": best, "count": WaveTable.COUNT})


func _lock_text() -> String:
	if RoomCatalog.needs_full_game(id) and not Platform.entitlements.is_full_game():
		return tr("ROOMS_LOCK_FULL")
	var values: Dictionary = {"have": Road.keys(Save.data), "need": Road.DOORS[id]}
	return tr("ROOMS_LOCK_KEYS").format(values)
