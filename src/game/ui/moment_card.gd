class_name MomentCard
extends Control
## A dark band across the room for the big moments: a boss with its name as it steps in, a boss that
## fell, the end of a run. It slides in, stays a moment and leaves by itself. It takes no input.

const HIGH: float = 156.0
const PICTURE: float = 210.0
const SLIDE: float = 0.26

var _band: Panel = Panel.new()
var _picture: TextureRect = TextureRect.new()
var _title: Label = Label.new()
var _line: Label = Label.new()


func _init() -> void:
	name = "MomentCard"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_band)
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_picture)
	for label: Label in [_title, _line]:
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", Palette.LIGHT)
		add_child(label)
	_title.theme_type_variation = &"HeaderLabel"
	_line.theme_type_variation = &"LightLabel"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## A ribbon over the room for a big moment. In landscape it runs over the wall behind the rug, in
## portrait over the half of the rug the moment is not in (low).
static func over(
	hud: GameHud,
	words: PackedStringArray,
	tone: Color,
	picture: Texture2D,
	seconds: float,
	low: bool
) -> void:
	# The lane told the same words when the wave began.
	hud.end_banner()
	var full: Vector2 = hud.get_viewport_rect().size
	var free: Rect2 = hud.free_rect()
	var place: Rect2 = Rect2(free.position * full, free.size * full)
	place = place.grow_individual(-30.0, 0.0, -30.0, 0.0)
	if hud.is_portrait() and low:
		place.position.y += place.size.y - HIGH - 40.0
	else:
		place.position.y += 130.0
	if not hud.is_portrait():
		place = place.grow_individual(-120.0, 0.0, -120.0, 0.0)
	create(place, words[0], words[1], tone, picture).play_on(hud, seconds)


## place: the part of the screen it runs across, in pixels. picture may be null.
static func create(
	place: Rect2, title: String, line: String, tone: Color, picture: Texture2D
) -> MomentCard:
	var card: MomentCard = MomentCard.new()
	card.position = place.position
	card.size = Vector2(place.size.x, HIGH)
	card._title.text = title
	card._line.text = line
	card._picture.texture = picture
	card._build(tone, picture != null)
	return card


## A second picture beside the first one: the words step aside for it.
func add_second(picture: Texture2D) -> void:
	var step: float = PICTURE * 0.72
	var other: TextureRect = _picture.duplicate()
	other.texture = picture
	other.position = _picture.position + Vector2(step, 0.0)
	other.scale = Vector2.ONE
	add_child(other)
	for label: Label in [_title, _line]:
		label.position.x += step
		label.size.x -= step
	_fit_words()


## Smaller letters before a line falls off the band. Only in the tree a label knows its font.
func _fit_words() -> void:
	if not _line.visible or not is_inside_tree():
		return
	# Not the size of the label: that has grown over the edge of the band by itself.
	var room: float = _band.size.y - 82.0
	var letters: int = 28
	while letters > 20 and _line_high(letters) > room:
		letters -= 1
	Letters.put(_line, letters)
	# On a phone they stay as large as they are: the band grows instead.
	var over: float = _line_high(letters) - room
	if over > 0.0:
		_line.size.y = room + over
		size.y += over
		_band.size = size
		if position.y > get_viewport_rect().size.y * 0.3:
			position.y -= over


## How far its words run out of the band, in pixels: the title to the side or the line below it.
func spills() -> float:
	var font: Font = _title.get_theme_font(&"font")
	var letters: int = _title.get_theme_font_size(&"font_size")
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	var wide: float = font.get_string_size(_title.text, left, -1, letters).x - _title.size.x
	if not _line.visible:
		return wide
	var size_now: int = _line.get_meta(Letters.META)
	return maxf(wide, _line.position.y + _line_high(size_now) - _band.size.y)


## The height the words need with these letters.
func _line_high(letters: int) -> float:
	var font: Font = _line.get_theme_font(&"font")
	var left: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	var high: int = Letters.of(letters)
	var whole: float = font.get_multiline_string_size(_line.text, left, _line.size.x, high).y
	var gaps: int = maxi(roundi(whole / font.get_height(high)) - 1, 0)
	return whole + float(gaps * _line.get_theme_constant(&"line_spacing"))


func _build(tone: Color, pictured: bool) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(Palette.BACKGROUND_DEEP, 0.92)
	box.border_color = tone
	box.border_width_top = 2
	box.border_width_bottom = 2
	box.set_corner_radius_all(2)
	box.shadow_color = Color(Palette.BACKGROUND_DEEP, 0.4)
	box.shadow_size = 18
	_band.add_theme_stylebox_override("panel", box)
	_band.position = Vector2.ZERO
	_band.size = size
	_picture.visible = pictured
	_picture.position = Vector2(14.0, HIGH - PICTURE - 2.0)
	_picture.size = Vector2.ONE * PICTURE
	var left: float = PICTURE + 34.0 if pictured else 36.0
	var wide: float = size.x - left - 30.0
	var single: bool = _line.text.is_empty()
	for label: Label in [_title, _line]:
		label.position.x = left
		label.size.x = wide
		label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_LEFT if pictured else HORIZONTAL_ALIGNMENT_CENTER
		)
	var letters: int = 58
	var font: Font = _title.get_theme_font(&"font")
	while (
		letters > 32
		and font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x > wide
	):
		letters -= 2
	Letters.put(_title, letters)
	_title.position.y = 6.0
	_title.size.y = HIGH - 12.0 if single else 72.0
	_line.visible = not single
	Letters.put(_line, 28)
	_line.position.y = 72.0
	_line.size.y = HIGH - 82.0


## Shows it on this HUD in place of the one before.
func play_on(hud: Control, seconds: float) -> void:
	var old: Node = hud.get_node_or_null(^"MomentCard")
	if old != null:
		hud.remove_child(old)
		old.queue_free()
	hud.add_child(self)
	_fit_words()
	play(seconds)


## Shows it for this long and takes it away. Without motion it only fades.
func play(seconds: float) -> void:
	var rest: Vector2 = position
	modulate.a = 0.0
	var tween: Tween = create_tween()
	if Juice.reduced_motion:
		tween.tween_property(self, "modulate:a", 1.0, 0.15)
		tween.tween_interval(seconds)
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
		tween.tween_callback(queue_free)
		return
	position.x = rest.x - 160.0
	pivot_offset = size * 0.5
	scale = Vector2(1.0, 0.3)
	_picture.pivot_offset = _picture.size * Vector2(0.5, 1.0)
	_picture.scale = Vector2.ONE * 0.4
	tween.tween_property(self, "modulate:a", 1.0, SLIDE * 0.5)
	(
		tween
		. parallel()
		. tween_property(self, "position:x", rest.x, SLIDE)
		. set_trans(Tween.TRANS_CUBIC)
		. set_ease(Tween.EASE_OUT)
	)
	(
		tween
		. parallel()
		. tween_property(self, "scale", Vector2.ONE, SLIDE)
		. set_trans(Tween.TRANS_CUBIC)
		. set_ease(Tween.EASE_OUT)
	)
	(
		tween
		. parallel()
		. tween_property(_picture, "scale", Vector2.ONE, SLIDE * 2.0)
		. set_trans(Tween.TRANS_CUBIC)
		. set_ease(Tween.EASE_OUT)
	)
	tween.tween_interval(seconds)
	tween.tween_property(self, "modulate:a", 0.0, SLIDE)
	(
		tween
		. parallel()
		. tween_property(self, "position:x", rest.x + 160.0, SLIDE)
		. set_trans(Tween.TRANS_CUBIC)
		. set_ease(Tween.EASE_IN)
	)
	tween.tween_callback(queue_free)
