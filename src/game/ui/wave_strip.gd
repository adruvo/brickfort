class_name WaveStrip
extends BoxContainer
## What comes next: the bugs of the wave with their counts, and the stickers of the run.
## One slim row under the toys while the tray is full, large cards with names when it has
## room, and while a wave runs with room to spare big cards of the bugs still left in it.
## In portrait the HUD says how much room is free and the cards grow to fill it. In the build
## phase the band is low (the start row is below it), so the cards lie on their side there:
## "Next:" on the left, a big picture, the name and a big count beside it.

## A bug or a sticker was tapped: what it does, for the lane of the tray.
signal asked(text: String)

const SMALL: float = 58.0
const LARGE: float = 92.0
## Picture sizes of the big cards during a wave, by the number of bug kinds (1 to 5).
const BIG: Array[float] = [140.0, 140.0, 140.0, 140.0, 112.0, 92.0]
## The same in portrait, where the tray is wide and has the height of the shop to spare.
const BIG_TALL: Array[float] = [220.0, 220.0, 210.0, 180.0, 150.0, 124.0]
const COUNT_EVERY: int = 6
## Up to this many stickers keep their full size.
const STICKERS_FULL: int = 10
const STICKER_GAP: float = 4.0
## Free height under which the portrait strip stays one slim row.
const ROOM_LARGE: float = 170.0
## Smallest picture of a card on its side; below it the cards stand up again.
const WIDE_LEAST: float = 110.0

var _icons: ToyIcons
var _bugs: HBoxContainer = HBoxContainer.new()
## Stickers wrap into more rows: a long endless run collects more than the tray is wide, and
## one row of them used to push the tray over the rug.
var _stickers: HFlowContainer = HFlowContainer.new()
var _title: Label = Label.new()
var _labels: Dictionary[int, Label] = {}
var _cards: Dictionary[int, Control] = {}
var _pictures: Array[Control] = []
var _shown_key: String = ""
var _skipped: int = 0
var _wide: bool = false
var _few: bool = false


func setup(icons: ToyIcons) -> void:
	_icons = icons
	name = "WaveStrip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 8)
	_bugs.add_theme_constant_override("separation", 14)
	_bugs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stickers.add_theme_constant_override("h_separation", int(STICKER_GAP))
	_stickers.add_theme_constant_override("v_separation", int(STICKER_GAP))
	_stickers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.theme_type_variation = &"DimLabel"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	add_child(_bugs)
	add_child(_stickers)


## roomy: the tray has space for the large cards. stacked: the stickers get their own row.
## room: the free width and height in portrait (the cards fill it), negative when not known.
func refresh(
	sim: TdSim, roomy: bool, stacked: bool = false, room: Vector2 = Vector2(-1.0, -1.0)
) -> void:
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	var large: bool = roomy
	var big: bool = fighting and large
	var known: bool = room.y >= 0.0 and room.x > 0.0 and not stacked
	if known:
		large = room.y >= ROOM_LARGE
		big = large
	var shape: int = int(large) + 2 * int(stacked) + 4 * int(big)
	# Steps of 16 pixels, so a frame of layout does not rebuild the cards.
	var fit: Vector2i = Vector2i(room / 16.0) if big and known else Vector2i(-1, -1)
	var key: String = "%d %d %s %d %s" % [sim.wave, shape, fighting, sim.stickers.size(), str(fit)]
	if key != _shown_key:
		_shown_key = key
		var space: Vector2 = Vector2(fit) * 16.0
		_rebuild(sim, large, stacked, big, big and known and not fighting)
		if _wide and not _fit_wide(space):
			_rebuild(sim, large, stacked, big, false)
		if fit.y >= 0:
			_shrink_to(space)
		_skipped = COUNT_EVERY
	if not fighting:
		return
	# Counting every bug each tick would be wasted work.
	_skipped += 1
	if _skipped < COUNT_EVERY:
		return
	_skipped = 0
	var left: PackedInt32Array = sim.remaining_by_kind()
	for kind: int in _labels:
		_labels[kind].text = "x%d" % left[kind]
		_cards[kind].modulate.a = 1.0 if left[kind] > 0 else 0.3


## Number of bug kinds on show.
func kind_count() -> int:
	return _labels.size()


func sticker_count() -> int:
	return _stickers.get_child_count()


## The side of the largest bug picture on show, for the tests.
func picture_side() -> float:
	var side: float = 0.0
	for picture: Control in _pictures:
		side = maxf(side, picture.custom_minimum_size.y)
	return side


func _rebuild(sim: TdSim, large: bool, stacked: bool, big: bool, wide: bool) -> void:
	_wide = wide
	vertical = (large or stacked) and not wide
	_title.visible = large or not stacked
	alignment = BoxContainer.ALIGNMENT_CENTER
	for holder: Control in [_bugs, _stickers]:
		for child: Node in holder.get_children():
			holder.remove_child(child)
			child.queue_free()
	_labels.clear()
	_cards.clear()
	_pictures.clear()
	var middle: bool = vertical or wide
	_bugs.alignment = BoxContainer.ALIGNMENT_CENTER if middle else BoxContainer.ALIGNMENT_BEGIN
	_stickers.alignment = (
		FlowContainer.ALIGNMENT_CENTER if middle else FlowContainer.ALIGNMENT_END
	)
	# With many stickers each one gets smaller before a third row is needed.
	var badge_side: float = 50.0 if sim.stickers.size() <= STICKERS_FULL else 42.0
	_title.text = "HUD_NOW" if sim.phase == TdSim.Phase.WAVE else "HUD_NEXT"
	var summary: Array[Vector2i] = sim.plan.summary(sim.wave)
	var side: float = LARGE
	if big:
		var sizes: Array[float] = BIG if stacked else BIG_TALL
		side = sizes[mini(summary.size(), sizes.size() - 1)]
		if stacked and summary.size() > 3:
			side = minf(side, LARGE)
	_few = summary.size() <= 3 and sim.stickers.is_empty()
	for entry: Vector2i in summary:
		_bugs.add_child(_bug_card(entry.x, entry.y, large, side, big, stacked))
	for sticker: int in sim.stickers:
		var badge: StickerBadge = StickerBadge.new()
		badge.sticker = sticker
		badge.custom_minimum_size = Vector2(badge_side, badge_side)
		_tells(badge, _sticker_text.bind(sticker))
		_stickers.add_child(badge)


## Makes the pictures of the cards on their side smaller until the row fits the free width
## and height. False when they would get too small: the cards then stand up again.
func _fit_wide(room: Vector2) -> bool:
	if _pictures.is_empty():
		return true
	var needed: Vector2 = get_combined_minimum_size()
	var badges: Vector2 = _stickers.get_combined_minimum_size()
	needed.y = maxf(
		_bugs.get_combined_minimum_size().y, _stickers_height(room.x - needed.x + badges.x)
	)
	var over: float = maxf((needed.x - room.x) / float(_pictures.size()), needed.y - room.y)
	if over <= 0.0:
		return true
	var side: float = _pictures[0].custom_minimum_size.y - over
	if side < WIDE_LEAST:
		return false
	for picture: Control in _pictures:
		picture.custom_minimum_size = Vector2(side, side)
	return true


## Makes the pictures smaller until the cards and the stickers fit the free height.
func _shrink_to(room: Vector2) -> void:
	var needed: float = get_combined_minimum_size().y
	if vertical:
		needed += _stickers_height(room.x) - _stickers.get_combined_minimum_size().y
	var over: float = needed - room.y
	if over <= 0.0:
		return
	for picture: Control in _pictures:
		var side: float = maxf(picture.custom_minimum_size.y - over, SMALL)
		picture.custom_minimum_size = Vector2(side, side)


## The height of the sticker rows at a width. A fresh flow container does not know its width
## yet and asks for one row per sticker, which used to shrink the bugs to nothing.
func _stickers_height(width: float) -> float:
	var count: int = _stickers.get_child_count()
	if count == 0:
		return 0.0
	var badge: Control = _stickers.get_child(0)
	var side: float = badge.custom_minimum_size.y
	var in_row: int = maxi(int((width + STICKER_GAP) / (side + STICKER_GAP)), 1)
	var rows: int = ceili(float(count) / float(in_row))
	return float(rows) * (side + STICKER_GAP) - STICKER_GAP


func _bug_card(
	kind: int, count: int, large: bool, side: float, big: bool, stacked: bool
) -> Control:
	var card: BoxContainer = BoxContainer.new()
	card.vertical = large and not _wide
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_constant_override("separation", -2 if large and not _wide else 2)
	if large:
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var picture: TextureRect = TextureRect.new()
	picture.texture = _icons.bug_texture(kind)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Beside the rug a wave of few kinds, without stickers yet, has the room for more.
	var few: bool = stacked and not large and _few
	if not large:
		side = LARGE if few else SMALL
	picture.custom_minimum_size = Vector2(side, side)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(picture)
	_pictures.append(picture)
	# On its side the name and the count stand beside the picture.
	var words: BoxContainer = card
	if _wide:
		words = VBoxContainer.new()
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(words)
	if large:
		var title: Label = Label.new()
		title.theme_type_variation = &"KeycapLabel"
		title.text = "BUG_%s" % EnemyCatalog.IDS[kind].to_upper()
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.add_child(title)
	var label: Label = Label.new()
	label.theme_type_variation = &"StatLabel" if big or few else &"SmallBoldLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = "x%d" % count
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_child(label)
	_labels[kind] = label
	_cards[kind] = card
	_tells(card, _bug_text.bind(kind))
	return card


## A tap or click on the control asks for its text in the lane of the tray.
func _tells(control: Control, text: Callable) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.gui_input.connect(
		func(event: InputEvent) -> void:
			var button: InputEventMouseButton = event as InputEventMouseButton
			if button == null or not button.pressed or button.button_index != MOUSE_BUTTON_LEFT:
				return
			Audio.play_ui(&"ui_click")
			var line: String = text.call()
			asked.emit(line)
	)


func _sticker_text(sticker: int) -> String:
	var name_text: String = tr(StickerCatalog.name_key(sticker))
	return "%s: %s" % [name_text, tr(StickerCatalog.text_key(sticker))]


func _bug_text(kind: int) -> String:
	return tr("BUG_%s_TEXT" % EnemyCatalog.IDS[kind].to_upper())
