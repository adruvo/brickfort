class_name WaveStrip
extends BoxContainer
## What comes next: the bugs of the wave with their counts, and the stickers of the run.
## One slim row under the toys while the tray is full, large cards with names when it has
## room, and while a wave runs with room to spare big cards of the bugs still left in it.
## The HUD says how much room is free and the note fills it with what is worth knowing about every
## bug: its trick and the toys that answer it (BugFacts), as cards in portrait and as the lines of a
## list beside the rug, where a wave of a single kind shows its portrait. While bricks are on offer
## it is a small note beside the start button in portrait (low): the bugs over the stickers.
## Everything lies on a paper note, dark bugs would vanish on the wood of the tray.

## A bug or a sticker was tapped, or a pad or the keys walked onto it: what it does, for the lane
## of the tray.
signal asked(text: String)

const SMALL: float = 58.0
const LARGE: float = 92.0
## The slim row of portrait while a wave runs, for up to three kinds of bugs and for more.
const ROW_FIGHT: float = 100.0
const ROW_FIGHT_MANY: float = 76.0
## A bug on the low note beside the start button: a single kind has room for more.
const LOW: Array[float] = [64.0, 150.0, 104.0, 76.0, 62.0, 52.0]
## Picture sizes of the big cards during a wave, by the number of bug kinds: more than five made the
## panel beside the rug wider and pushed it over the pause button.
const BIG: Array[float] = [140.0, 140.0, 140.0, 140.0, 112.0, 92.0, 74.0, 62.0]
const COUNT_EVERY: int = 6
## Up to this many stickers keep their full size.
const STICKERS_FULL: int = 10
const STICKER_GAP: float = 4.0
## Free height under which the portrait strip stays one slim row.
const ROOM_LARGE: float = 130.0
const FACT_GAP: float = 6.0
## The list beside the rug: its heads, the least and the largest height of a line, and the share of
## the width that belongs to the toys.
const NOTE_EDGE: int = 12
const HEAD_HIGH: float = 30.0
const LINE_LEAST: float = 30.0
const LINE_EASY: float = 44.0
const LINE_MOST: float = 190.0
## The room is measured in steps of so many pixels, so a frame of layout does not rebuild the cards.
const STEP: float = 16.0
const LINE_GAP: float = 4.0
const TOYS_WIDE: float = 0.33
## What the bugs carry: a picture with its name, on the small notes only the picture.
const LOAD: float = 46.0
## The title over the large pictures of a wave and the number under them.
const WORDS_HIGH: float = 84.0
const LOAD_GAP: float = 6.0

## The note beside the start button of portrait. Set by the HUD before refresh().
var low: bool = false

var _icons: ToyIcons
var _portrait_of: int = -1
var _bugs: HBoxContainer = HBoxContainer.new()
## Stickers wrap into more rows: a long endless run collects more than the tray is wide, and
## one row of them used to push the tray over the rug.
var _stickers: HFlowContainer = HFlowContainer.new()
## What some bugs of the wave carry (LuggageCatalog).
var _loads: HBoxContainer = HBoxContainer.new()
## Keeps the list off the edges of the note.
var _facts_home: MarginContainer = MarginContainer.new()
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
## The side of a picture in the slim row.
var _row_side: float = SMALL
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
	_facts_home.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_facts_home.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_facts_home.add_child(_facts)
	add_child(_facts_home)
	add_child(_bugs)
	_loads.add_theme_constant_override("separation", 22)
	_loads.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_loads)
	add_child(_stickers)


## roomy: the tray has space for the large cards. stacked: the stickers get their own row.
## room: the free width and height (the cards or lines fill it), negative when not known.
func refresh(
	sim: TdSim, roomy: bool, stacked: bool = false, room: Vector2 = Vector2(-1.0, -1.0)
) -> void:
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	var large: bool = roomy
	var big: bool = fighting and large
	var known: bool = room.y >= 0.0 and room.x > 0.0
	if known:
		large = room.y >= ROOM_LARGE
		if stacked and not large:
			big = false
		elif stacked:
			# The list or the large pictures, over the luggage and the stickers.
			var free: float = room.y - STEP - _below(sim, room.x)
			if fighting:
				large = free >= SMALL + WORDS_HIGH
			else:
				large = (
					free >= ROOM_LARGE - STEP
					and _line_high(sim.plan.summary(sim.wave).size(), free) >= LINE_LEAST
				)
			big = large
		else:
			# On a phone the niches and the rug need the room more than large pictures: while a
			# wave runs one row says how many of whom are left.
			big = large and not fighting
			large = big
	if low:
		large = false
		big = false
	var shape: int = int(large) + 2 * int(stacked) + 4 * int(big) + 8 * int(low)
	var fit: Vector2i = Vector2i(room / STEP) if big and known else Vector2i(-1, -1)
	var key: String = "%d %d %s %d %s" % [sim.wave, shape, fighting, sim.stickers.size(), str(fit)]
	key += " %d" % sim.plan.evening.mark(sim.wave)
	if key != _shown_key:
		_shown_key = key
		var space: Vector2 = Vector2(fit) * STEP
		_rebuild(sim, large, stacked, big, space if fit.y >= 0 else Vector2.ZERO)
		_skipped = COUNT_EVERY
	if not fighting:
		return
	# Counting every bug each tick would be wasted work.
	_skipped += 1
	if _skipped < COUNT_EVERY:
		return
	_skipped = 0
	var left: PackedInt32Array = sim.queue.left_by_kind(sim.enemies)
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


## The height the list beside the rug needs for this wave, with its luggage and the stickers.
func comfort(sim: TdSim, width: float) -> float:
	var lines: int = sim.plan.summary(sim.wave).size()
	var high: float = STEP + 16.0 + HEAD_HIGH + float(lines) * (LINE_EASY + LINE_GAP)
	# A single kind of bug needs less than the least a list is shown with.
	return maxf(high, ROOM_LARGE) + _below(sim, width)


## The luggage and the stickers of this wave, under the bugs.
static func _below(sim: TdSim, width: float) -> float:
	var high: float = 0.0
	if not sim.plan.luggage(sim.wave).is_empty():
		high += LOAD + LOAD_GAP
	var stickers: int = sim.stickers.size()
	if stickers > 0:
		high += _rows_high(stickers, _badge_side(stickers), width) + 8.0
	return high


## Number of bug kinds on show.
func kind_count() -> int:
	return _labels.size()


func sticker_count() -> int:
	return _stickers.get_child_count()


## How many kinds of luggage are on show.
func load_count() -> int:
	return _loads.get_child_count()


## The side of the largest bug picture on show, for the tests.
func picture_side() -> float:
	var side: float = 0.0
	for picture: Control in _pictures:
		side = maxf(side, picture.custom_minimum_size.y)
	return side


## space: the room for the facts, zero for every other form of the strip.
func _rebuild(sim: TdSim, large: bool, stacked: bool, big: bool, space: Vector2) -> void:
	var kept: String = focused()
	vertical = large or stacked or low
	alignment = BoxContainer.ALIGNMENT_CENTER
	for holder: Control in [_portraits, _facts, _bugs, _loads, _stickers]:
		for child: Node in holder.get_children():
			holder.remove_child(child)
			child.queue_free()
	_labels.clear()
	_cards.clear()
	_pictures.clear()
	var alone: bool = vertical or (sim.phase == TdSim.Phase.WAVE and not stacked)
	_bugs.alignment = BoxContainer.ALIGNMENT_CENTER if alone else BoxContainer.ALIGNMENT_BEGIN
	_stickers.alignment = (
		FlowContainer.ALIGNMENT_CENTER if vertical else FlowContainer.ALIGNMENT_END
	)
	var badge_side: float = _badge_side(sim.stickers.size())
	_title.text = "HUD_NOW" if sim.phase == TdSim.Phase.WAVE else "HUD_NEXT"
	var summary: Array[Vector2i] = sim.plan.summary(sim.wave)
	var side: float = LARGE
	if big:
		side = BIG[mini(summary.size(), BIG.size() - 1)]
		if stacked and summary.size() > 3:
			side = minf(side, LARGE)
		if stacked and space != Vector2.ZERO:
			# As large as the title, the number, the luggage and the stickers leave it.
			side = clampf(space.y - STEP - _below(sim, space.x) - WORDS_HIGH, SMALL, side)
	if low:
		side = LOW[mini(summary.size(), LOW.size() - 1)]
		if not sim.stickers.is_empty():
			side = minf(side, SMALL)
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	_row_side = SMALL
	if stacked and summary.size() <= 3 and sim.stickers.is_empty():
		# Beside the rug a wave of few kinds, without stickers yet, has the room for more.
		_row_side = LARGE
	elif fighting and not stacked:
		_row_side = ROW_FIGHT if summary.size() <= 3 else ROW_FIGHT_MANY
	for sticker: int in sim.stickers:
		var badge: StickerBadge = StickerBadge.new()
		badge.sticker = sticker
		badge.custom_minimum_size = Vector2(badge_side, badge_side)
		_tells(badge, _sticker_text.bind(sticker), "sticker %d" % sticker)
		_stickers.add_child(badge)
	_stickers.visible = not sim.stickers.is_empty()
	_add_loads(sim.plan.luggage(sim.wave), large or stacked)
	# While a wave runs one look has to do: how many of whom are left.
	var facts: bool = space != Vector2.ZERO and not fighting
	_portrait_of = -1
	if facts and stacked and summary.size() == 1 and _free_high(space) >= BugPortrait.LEAST:
		_portrait_of = summary[0].x
	# The bar over the slim row of a wave already says what is counted.
	_title.visible = (large or not (stacked or fighting)) and not low and not facts
	_facts_home.visible = facts and _portrait_of < 0
	for edge: String in ["margin_left", "margin_right"]:
		_facts_home.add_theme_constant_override(edge, NOTE_EDGE if stacked else 0)
	_portraits.visible = _portrait_of >= 0
	_bugs.visible = not facts
	_bugs.add_theme_constant_override("separation", 6 if low and summary.size() > 2 else 14)
	for entry: Vector2i in summary:
		if not facts:
			_bugs.add_child(_bug_card(entry.x, entry.y, large, side, big, stacked))
	if _portrait_of >= 0:
		_add_portrait(sim, summary[0], _free_high(space))
	elif facts and stacked:
		_add_lines(sim, summary, Vector2(space.x - NOTE_EDGE * 2.0, _free_high(space)))
	elif facts:
		_add_facts(sim, summary, space)
	_link()
	refocus(kept)


## A card per bug, as wide as it can be, over the stickers.
func _add_facts(sim: TdSim, summary: Array[Vector2i], space: Vector2) -> void:
	var high: float = space.y
	high -= _under(space.x)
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


## The height the stickers leave of the room for the note.
func _free_high(space: Vector2) -> float:
	return space.y - 16.0 - _under(space.x)


## The height of what lies under the bugs: their luggage and the stickers.
func _under(wide: float) -> float:
	var high: float = LOAD + LOAD_GAP if _loads.visible else 0.0
	return high + (_stickers_height(wide) + 8.0 if _stickers.visible else 0.0)


## A picture for every thing the bugs carry, with its number and, where there is room, its name.
func _add_loads(things: Array[Vector2i], named: bool) -> void:
	_loads.visible = not things.is_empty()
	_loads.add_theme_constant_override("separation", 22 if named else 8)
	for thing: Vector2i in things:
		var card: HBoxContainer = HBoxContainer.new()
		card.add_theme_constant_override("separation", 4)
		var picture: TextureRect = TextureRect.new()
		picture.texture = _icons.luggage_texture(thing.x)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(LOAD, LOAD)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(picture)
		var label: Label = Label.new()
		label.theme_type_variation = &"SmallBoldLabel"
		label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 24)
		label.text = "%dx" % thing.y
		if named:
			label.text += " " + tr(LuggageCatalog.name_key(thing.x))
		card.add_child(label)
		_tells(card, _load_text.bind(thing.x), "load %d" % thing.x)
		_loads.add_child(card)


## The list beside the rug: a line per bug under two heads.
func _add_lines(sim: TdSim, summary: Array[Vector2i], space: Vector2) -> void:
	var high: float = _line_high(summary.size(), space.y)
	var place: Vector2 = Vector2(space.x, minf(high, LINE_MOST))
	var toys: float = floorf(space.x * TOYS_WIDE)
	_facts.add_child(_heads(toys))
	for entry: Vector2i in summary:
		var answers: Array[int] = BugCounsel.toys(entry.x, sim.setup)
		var line: BugFacts = BugFacts.line(
			entry.x, entry.y, _icons, answers.slice(0, BugCounsel.SHOWN), place, toys
		)
		_labels[entry.x] = line.count
		_cards[entry.x] = line
		_pictures.append(line.picture)
		_tells(line, _bug_text.bind(entry.x), "bug %d" % entry.x)
		_facts.add_child(line)


## The height of one line when so many share this height.
func _line_high(lines: int, high: float) -> float:
	return floorf((high - HEAD_HIGH) / float(maxi(lines, 1))) - LINE_GAP


## What stands in the columns of the list: the bugs, and the toys that help.
func _heads(toys: float) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Heads"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part: int in 2:
		var label: Label = Label.new()
		label.theme_type_variation = &"SmallBoldLabel"
		label.add_theme_font_size_override("font_size", 24)
		label.add_theme_color_override(
			"font_color", Palette.TEXT_DIM if part == 0 else Palette.positive()
		)
		label.text = _title.text if part == 0 else "HUD_HELPS"
		if part == 0:
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else:
			label.custom_minimum_size.x = toys
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(label)
	return row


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
	var row: Control = _stickers if _stickers.get_child_count() > 0 else _loads
	var count: int = row.get_child_count()
	return row.get_child(count / 2) as Control if count > 0 and vertical else null


func _add_portrait(sim: TdSim, entry: Vector2i, high: float) -> void:
	var card: BugPortrait = BugPortrait.create(
		entry.x, entry.y, _icons, BugCounsel.toys(entry.x, sim.setup), high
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
	return _rows_high(count, _badge_side(count), width)


## With many stickers each one gets smaller before a third row is needed.
static func _badge_side(stickers: int) -> float:
	return 50.0 if stickers <= STICKERS_FULL else 42.0


static func _rows_high(count: int, side: float, width: float) -> float:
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
	var few: bool = not large and not low and _row_side > SMALL
	if not large and not low:
		side = _row_side
	picture.custom_minimum_size = Vector2(side, side)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(picture)
	_pictures.append(picture)
	if large and not (stacked and big):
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


func _load_text(item: int) -> String:
	return tr(LuggageCatalog.text_key(item))


func _bug_text(kind: int) -> String:
	return tr("BUG_%s_TEXT" % EnemyCatalog.IDS[kind].to_upper())
