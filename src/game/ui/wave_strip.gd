class_name WaveStrip
extends BoxContainer
## What comes next: the bugs of the wave with their counts, and the stickers of the run.
## One slim row under the toys while the tray is full, large cards with names when it has
## room, and while a wave runs with room to spare big cards of the bugs still left in it.
## In portrait the HUD says how much room is free and the note fills it with what is worth knowing:
## a card per bug with its trick and the toys that answer it (BugFacts). While bricks are on offer
## it is a small note beside the start button there (low): the bugs over the stickers.
## Everything lies on a paper note, dark bugs would vanish on the wood of the tray.

## A bug or a sticker was tapped, or a pad or the keys walked onto it: what it does, for the lane
## of the tray.
signal asked(text: String)

const SMALL: float = 58.0
const LARGE: float = 92.0
## A bug on the low note beside the start button: a single kind has room for more.
const LOW: Array[float] = [64.0, 150.0, 104.0, 76.0, 62.0, 52.0]
## Picture sizes of the big cards during a wave, by the number of bug kinds (1 to 5).
const BIG: Array[float] = [140.0, 140.0, 140.0, 140.0, 112.0, 92.0]
const COUNT_EVERY: int = 6
## Up to this many stickers keep their full size.
const STICKERS_FULL: int = 10
## Free height beside the rug from which the bugs have their names also next to brick offers.
const STACKED_LARGE: float = 270.0
const STICKER_GAP: float = 4.0
## Free height under which the portrait strip stays one slim row.
const ROOM_LARGE: float = 130.0
const FACT_GAP: float = 6.0

## Free height for the strip beside the rug, set by the HUD: with enough of it the most
## interesting bug gets a big portrait.
var spare: float = 0.0
## The note beside the start button of portrait. Set by the HUD before refresh().
var low: bool = false

var _icons: ToyIcons
var _portrait_of: int = -1
var _bugs: HBoxContainer = HBoxContainer.new()
## Stickers wrap into more rows: a long endless run collects more than the tray is wide, and
## one row of them used to push the tray over the rug.
var _stickers: HFlowContainer = HFlowContainer.new()
var _portraits: VBoxContainer = VBoxContainer.new()
## The rows of BugFacts in portrait.
var _facts: VBoxContainer = VBoxContainer.new()
## True while the focus is put back: nothing is told then.
var _quiet: bool = false
var _title: Label = Label.new()
var _labels: Dictionary[int, Label] = {}
var _cards: Dictionary[int, Control] = {}
var _pictures: Array[Control] = []
var _shown_key: String = ""
var _skipped: int = 0
var _few: bool = false
var _paper: StyleBoxFlat = TrayLook.paper()


func setup(icons: ToyIcons) -> void:
	_icons = icons
	name = "WaveStrip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 4)
	draw.connect(_draw_paper)
	sort_children.connect(queue_redraw)
	_bugs.add_theme_constant_override("separation", 14)
	_bugs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stickers.add_theme_constant_override("h_separation", int(STICKER_GAP))
	_stickers.add_theme_constant_override("v_separation", int(STICKER_GAP))
	_stickers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.theme_type_variation = &"DimLabel"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_title)
	add_child(_portraits)
	_facts.add_theme_constant_override("separation", int(FACT_GAP))
	_facts.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_facts)
	add_child(_bugs)
	add_child(_stickers)


## roomy: the tray has space for the large cards. stacked: the stickers get their own row.
## room: the free width and height in portrait (the cards fill it), negative when not known.
func refresh(
	sim: TdSim, roomy: bool, stacked: bool = false, room: Vector2 = Vector2(-1.0, -1.0)
) -> void:
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	var large: bool = roomy or (stacked and spare >= STACKED_LARGE)
	var big: bool = fighting and large
	var known: bool = room.y >= 0.0 and room.x > 0.0 and not stacked
	if known:
		large = room.y >= ROOM_LARGE
		big = large
	if low:
		large = false
		big = false
	var shape: int = int(large) + 2 * int(stacked) + 4 * int(big) + 8 * int(low)
	# Steps of 16 pixels, so a frame of layout does not rebuild the cards.
	var fit: Vector2i = Vector2i(room / 16.0) if big and known else Vector2i(-1, -1)
	var room_key: int = int(spare / 24.0) if stacked and spare >= BugPortrait.LYING_LEAST else 0
	var key: String = (
		"%d %d %s %d %s %d" % [sim.wave, shape, fighting, sim.stickers.size(), str(fit), room_key]
	)
	if key != _shown_key:
		_shown_key = key
		var space: Vector2 = Vector2(fit) * 16.0
		_rebuild(sim, large, stacked, big, space if fit.y >= 0 else Vector2.ZERO)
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


## The height the strip needs at this width, true also before the first layout: a fresh row of
## stickers does not know yet in how many lines it wraps.
func height_at(width: float) -> float:
	var known: float = get_combined_minimum_size().y - _stickers.get_combined_minimum_size().y
	if not vertical:
		return get_combined_minimum_size().y
	return known + _stickers_height(width)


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


## space: the room for the facts in portrait, zero for every other form of the strip.
func _rebuild(sim: TdSim, large: bool, stacked: bool, big: bool, space: Vector2) -> void:
	var kept: String = focused()
	vertical = large or stacked or low
	alignment = BoxContainer.ALIGNMENT_CENTER
	for holder: Control in [_portraits, _facts, _bugs, _stickers]:
		for child: Node in holder.get_children():
			holder.remove_child(child)
			child.queue_free()
	_labels.clear()
	_cards.clear()
	_pictures.clear()
	_bugs.alignment = BoxContainer.ALIGNMENT_CENTER if vertical else BoxContainer.ALIGNMENT_BEGIN
	_stickers.alignment = (
		FlowContainer.ALIGNMENT_CENTER if vertical else FlowContainer.ALIGNMENT_END
	)
	# With many stickers each one gets smaller before a third row is needed.
	var badge_side: float = 50.0 if sim.stickers.size() <= STICKERS_FULL else 42.0
	_title.text = "HUD_NOW" if sim.phase == TdSim.Phase.WAVE else "HUD_NEXT"
	var summary: Array[Vector2i] = sim.plan.summary(sim.wave)
	var side: float = LARGE
	if big:
		side = BIG[mini(summary.size(), BIG.size() - 1)]
		if stacked and summary.size() > 3:
			side = minf(side, LARGE)
	if low:
		side = LOW[mini(summary.size(), LOW.size() - 1)]
		if not sim.stickers.is_empty():
			side = minf(side, SMALL)
	_few = summary.size() <= 3 and sim.stickers.is_empty()
	_portrait_of = _headline(sim, summary) if stacked else -1
	var facts: bool = space != Vector2.ZERO
	_title.visible = (large or not stacked) and not low and _portrait_of < 0 and not facts
	_facts.visible = facts
	_bugs.visible = not facts
	_stickers.visible = not sim.stickers.is_empty()
	_bugs.add_theme_constant_override("separation", 6 if low and summary.size() > 2 else 14)
	if _portrait_of >= 0:
		_add_portrait(summary, not sim.stickers.is_empty())
	for entry: Vector2i in summary:
		if entry.x != _portrait_of and not facts:
			var small: bool = _portrait_of >= 0
			_bugs.add_child(
				_bug_card(entry.x, entry.y, large and not small, side, big and not small, stacked)
			)
	for sticker: int in sim.stickers:
		var badge: StickerBadge = StickerBadge.new()
		badge.sticker = sticker
		badge.custom_minimum_size = Vector2(badge_side, badge_side)
		_tells(badge, _sticker_text.bind(sticker), "sticker %d" % sticker)
		_stickers.add_child(badge)
	if facts:
		_add_facts(sim, summary, space)
	_link()
	refocus(kept)


## A card per bug, as wide as it can be, over the stickers.
func _add_facts(sim: TdSim, summary: Array[Vector2i], space: Vector2) -> void:
	var high: float = space.y
	if _stickers.visible:
		high -= _stickers_height(space.x) + 8.0
	var wide: int = BugFacts.columns(summary.size(), high)
	var rows: int = ceili(float(summary.size()) / float(wide))
	var row: HBoxContainer = null
	for index: int in summary.size():
		if index % wide == 0:
			row = HBoxContainer.new()
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.size_flags_vertical = Control.SIZE_EXPAND_FILL
			row.add_theme_constant_override("separation", 10)
			_facts.add_child(row)
		var kind: int = summary[index].x
		var in_row: int = mini(wide, summary.size() - index + index % wide)
		var place: Vector2 = Vector2(
			space.x / float(in_row) - 10.0, floorf(high / float(rows)) - FACT_GAP
		)
		var card: BugFacts = BugFacts.create(
			kind, summary[index].y, _icons, BugCounsel.toys(kind, sim.setup), place
		)
		_labels[kind] = card.count
		_cards[kind] = card
		_pictures.append(card.picture)
		_tells(card, _bug_text.bind(kind), "bug %d" % kind)
		row.add_child(card)


## The way of a pad between the bugs and the stickers. The stickers are small and in the middle:
## by distance alone the d-pad would jump over them from a card to the start button and back.
func _link() -> void:
	var count: int = _stickers.get_child_count()
	if count == 0:
		return
	for id: int in _cards:
		var card: Control = _cards[id]
		if vertical:
			card.focus_neighbor_bottom = card.get_path_to(_stickers.get_child(count / 2))
	var last: Control = _bugs.get_child(-1) as Control if _bugs.get_child_count() > 0 else null
	if last != null and not vertical:
		last.focus_neighbor_right = last.get_path_to(_stickers.get_child(0))


## Where a pad enters the strip from the start button below it. null without stickers.
func lowest() -> Control:
	if low:
		return null
	var count: int = _stickers.get_child_count()
	return _stickers.get_child(count / 2) as Control if count > 0 and vertical else null


## The bug the portrait shows: the one that is new in this wave, else the one that comes in the
## greatest number. With little room the portrait lies on its side, but only for a single kind.
## -1 when the tray has no room for one.
func _headline(sim: TdSim, summary: Array[Vector2i]) -> int:
	var with_stickers: bool = not sim.stickers.is_empty()
	var least: float = BugPortrait.LYING_LEAST if summary.size() == 1 else BugPortrait.LEAST
	if summary.is_empty() or _portrait_room(summary.size(), with_stickers) < least:
		return -1
	var fresh: int = sim.plan.new_kind(sim.wave)
	if fresh >= 0:
		return fresh
	var most: Vector2i = summary[0]
	for entry: Vector2i in summary:
		if entry.y > most.y:
			most = entry
	return most.x


## The free height without the title, the row of the other bugs and the stickers.
func _portrait_room(kinds: int, with_stickers: bool) -> float:
	var high: float = spare - 16.0
	if kinds > 1:
		high -= LARGE + 8.0
	return high - 58.0 if with_stickers else high


func _add_portrait(summary: Array[Vector2i], with_stickers: bool) -> void:
	var high: float = _portrait_room(summary.size(), with_stickers)
	for entry: Vector2i in summary:
		if entry.x != _portrait_of:
			continue
		var card: BugPortrait = BugPortrait.create(
			entry.x, entry.y, _icons.bug_texture(entry.x), high
		)
		_labels[entry.x] = card.count
		_cards[entry.x] = card
		_pictures.append(card.picture)
		_tells(card, _bug_text.bind(entry.x), "bug %d" % entry.x)
		_portraits.add_child(card)


## The note is as big as what stands on it, the rest stays wood.
func _draw_paper() -> void:
	var used: Rect2 = Rect2(size * 0.5, Vector2.ZERO)
	for child: Node in get_children():
		var part: Control = child as Control
		if part != null and part.visible:
			used = used.merge(part.get_rect())
	if vertical and not low:
		used = Rect2(0.0, used.position.y - 8.0, size.x, used.size.y + 16.0)
	else:
		used = Rect2(Vector2.ZERO, size)
	draw_style_box(_paper, used.intersection(Rect2(Vector2.ZERO, size)))


## Which card has the focus, as "bug 3" or "sticker 5", "" when none.
func focused() -> String:
	var owner: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if owner == null or not is_ancestor_of(owner) or not owner.has_meta(&"tells"):
		return ""
	return str(owner.get_meta(&"tells"))


## Gives the focus back to the same bug or sticker after the cards were built anew.
func refocus(kept: String) -> void:
	if kept.is_empty() or not is_inside_tree():
		return
	for child: Node in find_children("*", "Control", true, false):
		var card: Control = child as Control
		if str(card.get_meta(&"tells", "")) == kept and not card.is_queued_for_deletion():
			_quiet = true
			card.grab_focus()
			_quiet = false
			return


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
	card.vertical = large
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_constant_override("separation", -2 if large else 2)
	if large:
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var picture: TextureRect = TextureRect.new()
	picture.texture = _icons.bug_texture(kind)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Beside the rug a wave of few kinds, without stickers yet, has the room for more.
	var few: bool = stacked and not large and _few
	if not large and not low:
		side = LARGE if few else SMALL
	picture.custom_minimum_size = Vector2(side, side)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(picture)
	_pictures.append(picture)
	if large:
		var title: Label = Label.new()
		title.theme_type_variation = &"KeycapLabel"
		title.text = "BUG_%s" % EnemyCatalog.IDS[kind].to_upper()
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(title)
	var label: Label = Label.new()
	label.theme_type_variation = &"StatLabel" if big or few and not low else &"SmallBoldLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.text = "x%d" % count
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(label)
	_labels[kind] = label
	_cards[kind] = card
	_tells(card, _bug_text.bind(kind), "bug %d" % kind)
	return card


## A tap or click on the control asks for its text in the lane of the tray. A pad and the keys
## walk onto it like onto a button and read it right away.
func _tells(control: Control, text: Callable, id: String) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.focus_mode = Control.FOCUS_ALL
	control.set_meta(&"tells", id)
	control.draw.connect(
		func() -> void:
			if control.has_focus(true):
				var ring: StyleBox = get_theme_stylebox(&"focus", &"SmallButton")
				control.draw_style_box(ring, Rect2(Vector2.ZERO, control.size))
	)
	control.focus_exited.connect(control.queue_redraw)
	control.focus_entered.connect(
		func() -> void:
			control.queue_redraw()
			if not _quiet and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				var line: String = text.call()
				asked.emit(line)
	)
	control.gui_input.connect(
		func(event: InputEvent) -> void:
			if event.is_action_pressed(&"ui_accept"):
				control.accept_event()
				Audio.play_ui(&"ui_click")
				var told: String = text.call()
				asked.emit(told)
				return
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
