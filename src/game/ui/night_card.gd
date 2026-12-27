class_name NightCard
extends Button
## One toy that may go into the suitcase of a long night: its picture, its name and how far it was
## built. A press packs it or puts it back.

const SIDE: Vector2 = Vector2(150.0, 186.0)

var tower: TdTower
## The bottle cap the bugs of the next room bring against this toy, null for a toy they do not know.
var cap: Texture2D
var packed: bool = false:
	set(value):
		packed = value
		queue_redraw()

var _picture: TextureRect = TextureRect.new()
var _name: Label = Label.new()


static func create(toy: TdTower, picture: Texture2D) -> NightCard:
	var card: NightCard = NightCard.new()
	card.tower = toy
	card._picture.texture = picture
	return card


func _ready() -> void:
	theme_type_variation = &"NicheButton"
	custom_minimum_size = SIDE
	tooltip_text = ToyCatalog.name_key(tower.toy)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	_name.theme_type_variation = &"KeycapLabel"
	_name.text = ToyCatalog.short_key(tower.toy)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.clip_text = true
	add_child(_name)
	resized.connect(_place)
	for sent: Signal in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
		sent.connect(queue_redraw)


func _place() -> void:
	_picture.position = Vector2(8.0, 6.0)
	_picture.size = Vector2(size.x - 16.0, size.y - 66.0)
	_name.position = Vector2(4.0, size.y - 60.0)
	_name.size = Vector2(size.x - 8.0, 32.0)


func _draw() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(2)
	box.bg_color = Color("4a3a22") if packed else ThemeBuilder.SLATE
	if is_hovered() or has_focus():
		box.bg_color = box.bg_color.lightened(0.12)
	box.border_color = Palette.STAR if packed else ThemeBuilder.SLATE.lightened(0.14)
	box.set_border_width_all(4 if packed else 2)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	# One lamp for every upgrade.
	for step: int in ToyCatalog.MAX_LEVEL:
		var at: Vector2 = Vector2(size.x * 0.5 + (float(step) - 0.5) * 26.0, size.y - 17.0)
		var lit: bool = step < tower.level
		draw_circle(at, 8.0, Palette.STAR if lit else Palette.BACKGROUND_DEEP, true, -1.0, true)
	if cap != null:
		draw_texture_rect(cap, Rect2(6.0, 6.0, 52.0, 52.0), false)
	if packed:
		# A tick, so that the choice does not hang on the color alone.
		tick(self, Vector2(size.x - 26.0, 26.0))
	if has_focus():
		draw_style_box(get_theme_stylebox(&"focus", &"Button"), Rect2(Vector2.ZERO, size))


## A golden button with a tick in it.
static func tick(on: CanvasItem, middle: Vector2) -> void:
	on.draw_circle(middle, 18.0, Palette.STAR, true, -1.0, true)
	var line: PackedVector2Array = [
		middle + Vector2(-8.0, 0.0), middle + Vector2(-2.0, 7.0), middle + Vector2(9.0, -7.0)
	]
	on.draw_polyline(line, Palette.BACKGROUND_DEEP, 4.0, true)
