class_name WaveStrip
extends BoxContainer
## What comes next: the bugs of the wave with their counts, and the stickers of the run.
## One slim row under the toys while the tray is full, large cards with names when it has
## room.

const SMALL: float = 58.0
const LARGE: float = 92.0
const COUNT_EVERY: int = 6

var _icons: ToyIcons
var _bugs: HBoxContainer = HBoxContainer.new()
var _stickers: HBoxContainer = HBoxContainer.new()
var _title: Label = Label.new()
var _labels: Dictionary[int, Label] = {}
var _cards: Dictionary[int, Control] = {}
var _shown_key: String = ""
var _skipped: int = 0


func setup(icons: ToyIcons) -> void:
	_icons = icons
	name = "WaveStrip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 8)
	_bugs.add_theme_constant_override("separation", 14)
	_bugs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stickers.add_theme_constant_override("separation", 4)
	_title.theme_type_variation = &"DimLabel"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	add_child(_bugs)
	add_child(_stickers)


## roomy: the tray has space for the large cards. stacked: the stickers get their own row.
func refresh(sim: TdSim, roomy: bool, stacked: bool = false) -> void:
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	var large: bool = roomy
	var shape: int = int(large) + 2 * int(stacked)
	var key: String = "%d %d %s %d" % [sim.wave, shape, fighting, sim.stickers.size()]
	if key != _shown_key:
		_shown_key = key
		_rebuild(sim, large, stacked)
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


func _rebuild(sim: TdSim, large: bool, stacked: bool) -> void:
	vertical = large or stacked
	_title.visible = large or not stacked
	alignment = BoxContainer.ALIGNMENT_CENTER
	for holder: Control in [_bugs, _stickers]:
		for child: Node in holder.get_children():
			holder.remove_child(child)
			child.queue_free()
	_labels.clear()
	_cards.clear()
	_bugs.alignment = BoxContainer.ALIGNMENT_CENTER if vertical else BoxContainer.ALIGNMENT_BEGIN
	_stickers.alignment = BoxContainer.ALIGNMENT_CENTER if vertical else BoxContainer.ALIGNMENT_END
	_title.text = "HUD_NOW" if sim.phase == TdSim.Phase.WAVE else "HUD_NEXT"
	for entry: Vector2i in sim.plan.summary(sim.wave):
		_bugs.add_child(_bug_card(entry.x, entry.y, large))
	for sticker: int in sim.stickers:
		var badge: StickerBadge = StickerBadge.new()
		badge.sticker = sticker
		badge.custom_minimum_size = Vector2(50.0, 50.0)
		_stickers.add_child(badge)


func _bug_card(kind: int, count: int, large: bool) -> Control:
	var card: BoxContainer = BoxContainer.new()
	card.vertical = large
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_constant_override("separation", -2 if large else 2)
	if large:
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var picture: TextureRect = TextureRect.new()
	picture.texture = _icons.bug_texture(kind)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var side: float = LARGE if large else SMALL
	picture.custom_minimum_size = Vector2(side, side)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(picture)
	if large:
		var title: Label = Label.new()
		title.theme_type_variation = &"KeycapLabel"
		title.text = "BUG_%s" % EnemyCatalog.IDS[kind].to_upper()
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(title)
	var label: Label = Label.new()
	label.theme_type_variation = &"SmallBoldLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = "x%d" % count
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(label)
	_labels[kind] = label
	_cards[kind] = card
	return card
