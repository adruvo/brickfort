class_name GameHud
extends Control
## The HUD of a run: one piece of furniture (TrayBody) with everything in it - the numbers of the
## run, the lane for messages, brick offers, toys and the start button. It stands at the bottom of
## the screen (portrait) or on the right (landscape), so the rest of the screen is the room, but
## for two small buttons. Only shows state and emits what the player pressed; Game and BuildInput
## act on it.

signal piece_pressed(index: int)
signal skip_pressed
signal undo_pressed
signal toy_pressed(toy: int)
signal start_pressed
signal rotate_pressed
signal confirm_pressed
signal cancel_pressed
signal upgrade_pressed(branch: int)
signal sell_pressed
signal close_tower_pressed
signal speed_pressed
signal pause_pressed
signal hint_pressed
signal clear_pressed
## The tray got higher or lower: the room has to be framed again.
signal tray_changed

const TRAY_WIDTH: float = 612.0
## A phone on its side is much wider than its rug: the tray takes what is left, up to this, so that
## its tiles are as wide as a finger.
const TRAY_WIDEST: float = 780.0
const ROOM_LEAST: float = 1560.0
const MARGIN: float = 16.0
## Beside the rug with all toys the start button and the bricks leave some height to the names.
const START_HIGH_WIDE: float = 96.0
const OFFER_HIGH_WIDE: float = 122.0
## In portrait the bugs of the next wave stand beside the start button, big enough to know them. The
## row is as high in every phase, so the niches over it never move under a thumb.
const START_HIGH_TALL: float = 150.0
## The portrait tray never gets higher: the rug and the room need the rest.
const TRAY_HEIGHT: float = 860.0
## With the names of all toys on a tall phone.
const TRAY_HEIGHT_TALL: float = 960.0
const OFFER_HIGH: float = 150.0
const PUZZLE_HIGH: float = 104.0
const GAP: float = ToyShop.GAP
## How long the lane tells about a tapped bug or sticker.
const INFO_SECONDS: float = 5.0
## What the bugs of a wave keep of the tray while the tiles grow.
const STRIP_ROOM: float = 290.0
## Rows of stickers the note beside the start button holds, and what one more needs.
const STICKERS_IN_ROW: int = 8
const STICKER_ROW: float = 46.0
## Seconds a mouse has to rest on a toy before its card comes.
const PEEK_WAIT: float = 0.12

## What the tray shows; set by BuildInput before refresh().
var placing: bool = false
## A lifted brick hangs on the finger or the mouse: no buttons, letting go is all there is to do.
var dragging: bool = false
var armed_toy: int = -1
var selected: TdTower
var status_text: String = ""
var status_bad: bool = false
var speed: int = 1
## Steps the bugs would walk with the brick in hand, -1 without one.
var walk_after: int = -1
## A toy of the kind in the hand was bought: its card is read and gives the offers free again.
var toy_known: bool = false
## Number of the puzzle box, 0 in a normal run.
var puzzle_number: int = 0

var shop: ToyShop = ToyShop.new()
var toy_buttons: Array[ToyButton] = shop.buttons
var start_button: Button = Button.new()
## The start button turns into this one while a wave runs, so the niches never move and the speed is
## where the thumb already is.
var pace_button: PaceButton = PaceButton.new()
var offers: OfferRow = OfferRow.new()
var cards: Array[PieceCard] = offers.cards
var skip_button: Button = offers.skip_button
var undo_button: Button = Button.new()
var confirm_button: Button = Button.new()
var rotate_button: Button = Button.new()
var cancel_button: Button = Button.new()
var tower: TowerPanel = TowerPanel.new()
var top: HudTop = HudTop.new()
var speed_button: Button = top.speed_button
var pause_button: Button = top.pause_button
## Only in a puzzle box: the next hint, and everything back into the box.
var hint_button: Button = Button.new()
var clear_button: Button = Button.new()
var hints: HintBar = HintBar.new()
var strip: WaveStrip = WaveStrip.new()
var board: TrayBoard = TrayBoard.new()
var toy_card: ToyCard = ToyCard.new()
var puzzle_note: PuzzleNote = PuzzleNote.new()

var band: HudBand = HudBand.new()
var _portrait: bool = true
## What was held when a bug or sticker was asked about; empty while nothing is told.
var _told_during: Array = []
var _tray: PanelContainer = PanelContainer.new()
var _body: TrayBody = TrayBody.new()
var _start_row: HBoxContainer = HBoxContainer.new()
## The height of the tray in portrait: only what the run needs, the rest belongs to the room.
var _tray_high: float = 700.0
var _puzzle_row: HBoxContainer = HBoxContainer.new()
var _place_row: HBoxContainer = HBoxContainer.new()
var _hint_panel: PanelContainer = PanelContainer.new()
var _icons: ToyIcons = ToyIcons.new()
var _tray_closed: bool = false
var _sim: TdSim
## The toy the pointer or the focus rests on, -1 for none, and the seconds until its card comes.
var _peeked: int = -1
var _peek_wait: float = 0.0


func _ready() -> void:
	name = "Hud"
	SafeArea.keep(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icons)
	add_child(_body)
	add_child(band)
	add_child(top)
	speed_button.pressed.connect(speed_pressed.emit)
	pause_button.pressed.connect(pause_pressed.emit)
	_build_tray()
	_hint_panel.theme_type_variation = &"HintPanel"
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(hints)
	add_child(_hint_panel)
	add_child(toy_card)
	toy_card.pressed.connect(cancel_pressed.emit)
	layout(true)


## The furniture of the room the run is in.
func furnish(room: int) -> void:
	var look: TrayLook = TrayLook.of(room)
	_body.dress(look)
	shop.furnish(look)


## Places the bars for the orientation.
func layout(portrait: bool) -> void:
	_portrait = portrait
	shop.turn(portrait)
	band.take(not portrait and Letters.least > 0, [top.stats, board], _column())
	board.set_tall(not portrait)
	tower.set_portrait(portrait)
	top.layout(portrait, 0.0 if portrait else tray_wide(), band.used)
	top.limit = (size.x if portrait else tray_wide()) - TrayBody.FRAME * 2.0
	if band.used:
		var keys: float = tray_wide() + HudTop.KEYS_WIDE
		band.place(size.x - keys, SafeArea.insets(self), _body.look)
		top.limit = band.numbers_wide()
	start_button.custom_minimum_size.y = START_HIGH_TALL if portrait else START_HIGH_WIDE
	var offer: float = OFFER_HIGH if portrait else OFFER_HIGH_WIDE
	offers.set_high(offer)
	for button: Button in [cancel_button, rotate_button, confirm_button]:
		button.custom_minimum_size.y = offer
	toy_card.hide()
	# Beside the rug hint and clear stand over the niches, which keep their place.
	var column: BoxContainer = _column()
	column.move_child(_puzzle_row, -1)
	column.move_child(shop, -1)
	if portrait:
		column.move_child(_puzzle_row, -1)
	column.move_child(_start_row, -1)
	tower.size_flags_vertical = Control.SIZE_FILL if portrait else Control.SIZE_EXPAND_FILL
	_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN if portrait else Control.GROW_DIRECTION_END
	_place_tray()
	_hint_panel.visible = not portrait and not _tray_closed and not band.used
	_hint_panel.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE
	)
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_panel.offset_left = MARGIN
	_hint_panel.offset_bottom = -MARGIN


func _place_tray() -> void:
	if _portrait:
		_tray.set_anchors_and_offsets_preset(
			Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE
		)
		_tray.offset_top = -_tray_high
	else:
		_tray.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE, Control.PRESET_MODE_MINSIZE)
		_tray.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_tray.offset_left = -tray_wide()
	_place_body()


func _place_body() -> void:
	_body.place(Rect2(_tray.position, _tray.size), SafeArea.insets(self), _portrait)


## The run is over: the tray (next wave, "Bugs left: 0", the shop) has nothing left to say
## and would show through the results, so it fades away. The top bar stays as the score.
func close_tray() -> void:
	_hint_panel.visible = false
	toy_card.hide()
	if _tray_closed:
		return
	_tray_closed = true
	Juice.fade_out(top, 0.2)
	Juice.fade_out(band, 0.2)
	Juice.fade_out(_tray, 0.2).finished.connect(_tray.hide)
	Juice.fade_out(_body, 0.2).finished.connect(_body.hide)


func is_tray_open() -> bool:
	return not _tray_closed


func is_portrait() -> bool:
	return _portrait


## The width of the tray beside the rug.
func tray_wide() -> float:
	return clampf(get_viewport_rect().size.x - ROOM_LEAST, TRAY_WIDTH, TRAY_WIDEST)


## The width the tray takes on screen; in landscape never more than tray_wide(), or it covers
## the rug that free_rect() gave the room.
func tray_width() -> float:
	return _tray.size.x


## The part of the screen the room may use, as fractions.
func free_rect() -> Rect2:
	var full: Vector2 = get_viewport_rect().size
	var edge: Vector4 = SafeArea.insets(self)
	if _tray_closed:
		# The run is over: the rug stands low, the ribbon hangs over the room behind it.
		return Rect2(0.02, 0.0, 0.96, 0.9 if _portrait else 0.94)
	if _portrait:
		return Rect2(0.02, 0.0, 0.96, 1.0 - (_tray_high + edge.w + MARGIN) / full.y)
	var side: float = (tray_wide() + MARGIN * 2.5 + edge.z) / full.x
	var left: float = 0.012 + edge.x / full.x
	var over: float = (HudBand.HIGH + edge.y) / full.y if band.used else 0.0
	return Rect2(left, over, 1.0 - side - left, 0.98 - over if band.used else 0.93)


func refresh(sim: TdSim) -> void:
	_sim = sim
	top.refresh(sim, placing, walk_after, RunWords.puzzle_title(sim, puzzle_number, tr))
	speed_button.text = "%dx" % speed
	pace_button.show_pace(speed)
	var building: bool = sim.phase == TdSim.Phase.BUILD
	var asking: bool = placing and not dragging
	offers.visible = sim.can_place_bricks() and not asking and selected == null
	_place_row.visible = asking
	tower.visible = selected != null and not placing
	offers.refresh(sim)
	var boxed: bool = sim.plan.is_puzzle()
	_puzzle_row.visible = boxed and building and not placing and selected == null
	puzzle_note.show_box(-1 if _portrait or tower.visible else puzzle_number - 1)
	shop.boxed = boxed
	shop.refresh(sim, armed_toy)
	undo_button.visible = not asking and sim.can_undo_brick()
	var full: bool = offers.visible or _place_row.visible or tower.visible
	# Without bricks on offer the note about the wave has their place.
	var noted: bool = not full and not boxed
	if _portrait:
		shop.grow(0.0)
	else:
		var frame: float = _tray.get_theme_stylebox(&"panel").get_minimum_size().y
		var taken: float = START_HIGH_WIDE + STRIP_ROOM + GAP * 2.0
		if not band.used:
			taken += HudTop.STATS_HIGH + TrayBoard.TALL + GAP * 2.0
		taken += (OFFER_HIGH_WIDE + GAP) * float(full) + PuzzleNote.TAKEN * float(boxed)
		shop.grow(_tray_height() - frame - taken)
	# Beside the rug the large cards fit, unless bricks and four rows of toys are there too, or the
	# three rows of a phone, that never shrink under a finger.
	var most: int = 4 if tray_wide() <= TRAY_WIDTH else 3
	var roomy: bool = not full or (not _portrait and shop.rows < most)
	# While a wave runs the lane above shows its progress; the start row would only repeat it, so it is
	# the speed then. A puzzle box keeps it as well: there it is the retry button.
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	pace_button.visible = fighting
	pace_button.custom_minimum_size.y = start_button.custom_minimum_size.y
	top.show_speed(_portrait and building)
	start_button.visible = not asking and (boxed or not pace_button.visible)
	_start_row.visible = pace_button.visible or not (_portrait and tower.visible)
	_size_tray(sim, boxed)
	_house_strip(_portrait and _start_row.visible and full, not full or not _portrait)
	var room: Vector2 = Vector2(-1.0, -1.0)
	if not strip.low and not tower.visible:
		room = _strip_room()
	strip.refresh(sim, roomy and not tower.visible, not _portrait, room)
	strip.visible = not tower.visible or (not _portrait and shop.rows < 3)
	# The start button stays at the bottom, also without the strip that fills the tray.
	var filled: bool = (strip.visible and not strip.low) or noted
	_start_row.size_flags_vertical = (
		Control.SIZE_FILL if filled else Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	)
	start_button.disabled = not building or sim.cards.is_choosing(sim)
	if boxed:
		start_button.disabled = sim.phase == TdSim.Phase.WON
		start_button.text = tr("PUZZLE_START" if building else "PUZZLE_RETRY")
	elif building:
		start_button.text = tr("HUD_START").format({"wave": sim.wave})
	else:
		var left: int = sim.enemies.alive_count + sim.enemies_waiting()
		start_button.text = tr("HUD_BUGS_LEFT").format({"count": left})
	if selected != null:
		tower.show_tower(sim, selected)
	if not _told_during.is_empty() and _told_during != _held():
		_told_during = []
		board.end_banner()
	board.show_status(status_text, status_bad)
	board.follow(sim)
	board.visible = not tower.visible or board.has_text()
	var above: Control = strip.lowest() if strip.is_visible_in_tree() and not noted else null
	for button: Button in [start_button, undo_button]:
		button.focus_neighbor_top = button.get_path_to(above) if above != null else NodePath("")
	_squeeze_shop()
	_show_card()


## Beside the start button in portrait while bricks are on offer (low), over the shop when the place
## of the bricks is free and always beside the rug (high), else a row of its own over the start
## button.
func _house_strip(low: bool, high: bool) -> void:
	strip.low = low
	var home: BoxContainer = _start_row if low else _column()
	var under: Control = start_button
	if not low:
		under = shop
		if not high:
			under = _start_row
	if strip.get_parent() == home:
		if not low and high != (strip.get_index() < shop.get_index()):
			home.move_child(strip, _index_before(under))
		return
	var kept: String = strip.focused()
	strip.get_parent().remove_child(strip)
	home.add_child(strip)
	home.move_child(strip, _index_before(under))
	strip.size_flags_vertical = Control.SIZE_SHRINK_CENTER if low else Control.SIZE_EXPAND_FILL
	strip.size_flags_horizontal = Control.SIZE_FILL
	strip.refocus(kept)


## Where the strip has to go to stand right before this sister.
func _index_before(sister: Control) -> int:
	var at: int = sister.get_index()
	return at - 1 if strip.get_index() < at else at


## The card of the toy in the hand or under the pointer, right above the niches.
func _show_card() -> void:
	var toy: int = armed_toy
	var held: bool = toy >= 0 and not toy_known
	if not held:
		toy = _peeked if _peek_wait <= 0.0 else -1
	var busy: bool = placing or (selected != null and not held) or _tray_closed
	if toy < 0 or busy or _sim == null or not shop.is_visible_in_tree():
		toy_card.hide()
		return
	var column: Control = _column()
	var origin: Vector2 = column.global_position - global_position
	var under: float = shop.position.y - GAP
	# Over the lane, too: it would say the same words once more.
	var over: float = maxf(board.position.y, under - ToyCard.MOST)
	if over > board.position.y + 1.0:
		# Nor half over it.
		over = maxf(over, board.position.y + board.size.y + GAP)
	if under - over < ToyCard.LEAST:
		# A puzzle box without bricks left: the lane tells it, as it has no room for the card.
		toy_card.hide()
		return
	toy_card.position = origin + Vector2(0.0, over)
	toy_card.size = Vector2(column.size.x, under - over)
	var note: String = status_text if status_bad and held else ""
	toy_card.show_toy(_sim, toy, _icons.texture(toy), toy_stats(_sim, toy), held, note)


func _on_peeked(toy: int, by_keys: bool) -> void:
	_peeked = toy
	# A mouse that only crosses the niches on its way does not make cards flicker.
	_peek_wait = 0.0 if by_keys or toy_card.visible else PEEK_WAIT
	if toy < 0:
		board.peek("")
		if armed_toy < 0:
			toy_card.hide()
	else:
		board.peek(tr("TOY_%s_TEXT" % ToyCatalog.IDS[toy].to_upper()))
	_show_card()


## In portrait the tray is as high as its fullest moment (bricks on offer, the shop, the start row)
## and keeps that height through the run.
func _size_tray(sim: TdSim, boxed: bool) -> void:
	var lines: int = ceili(float(sim.stickers.size()) / float(STICKERS_IN_ROW))
	var high: float = TrayBody.FRAME * 2.0 + HudTop.STATS_HIGH + TrayBoard.LOW + OFFER_HIGH
	high += START_HIGH_TALL + GAP * 4.0 + STICKER_ROW * float(maxi(lines - 1, 0))
	high += shop.least_height()
	if boxed:
		high += PUZZLE_HIGH + GAP
	high = minf(high, TRAY_HEIGHT_TALL if _shop_is_full() else TRAY_HEIGHT)
	if is_equal_approx(high, _tray_high):
		return
	_tray_high = high
	if _portrait:
		_place_tray()
		tray_changed.emit()


## So many toys that their glass cases take a third of the tray.
func _shop_is_full() -> bool:
	return shop.rows > 2 or shop.least_height() > 2.0 * ToyShop.CASE_PORTRAIT


func _column() -> BoxContainer:
	return shop.get_parent() as BoxContainer


## The height the tray beside the rug may fill: the screen without the margins and the safe
## area, on squarer windows no more than on a 16:10 one.
func _tray_height() -> float:
	var edge: Vector4 = SafeArea.insets(self)
	return minf(get_viewport_rect().size.y, ToyShop.TALLEST) - edge.y - edge.w


## The width and height the tray leaves to the strip: the column less everything else on show.
func _strip_room() -> Vector2:
	var column: Control = strip.get_parent_control()
	if column == null or not is_inside_tree():
		return Vector2(-1.0, -1.0)
	# From the fixed height of the tray: cards that overflowed would grow the column and stay big.
	var frame: Vector2 = _tray.get_theme_stylebox(&"panel").get_minimum_size()
	var room: float = (_tray_high if _portrait else _tray_height()) - frame.y
	var wide: float = (size.x if _portrait else tray_wide()) - frame.x
	var gap: float = float(column.get_theme_constant(&"separation"))
	for child: Node in column.get_children():
		var part: Control = child as Control
		if part == shop and not _portrait:
			room -= shop.wanted_height() + gap
		elif part != null and part != strip and part.visible:
			room -= part.get_combined_minimum_size().y + gap
	if not _portrait:
		# The niches give up height only for what the list of the bugs cannot do without.
		room = maxf(room, minf(strip.comfort(_sim, wide), room + shop.slack()))
	return Vector2(maxf(wide, 0.0), maxf(room, 0.0))


## The words in the tray know their height only after a frame of layout, so the tiles are fitted
## again every frame. Nothing happens while the height stays the same.
func _process(delta: float) -> void:
	_squeeze_shop()
	if _peeked >= 0 or armed_toy >= 0:
		_peek_wait -= delta
		_show_card()
	if _portrait and not is_equal_approx(_body.position.y, _tray.position.y):
		_place_body()


func _squeeze_shop() -> void:
	if _portrait or not is_inside_tree():
		return
	var edge: Vector2 = _tray.get_theme_stylebox(&"panel").get_minimum_size()
	var over: float = _column().get_combined_minimum_size().y - (_tray_height() - edge.y)
	if strip.visible:
		over += strip.height_at(tray_wide() - edge.x) - strip.get_combined_minimum_size().y
	shop.squeeze(over)


## Shows a short message in the lane of the tray; the tip comes back after it.
func banner(text: String, seconds: float = 2.4) -> void:
	_told_during = []
	board.announce(text, seconds)
	board.show()


## Tells about a tapped bug or sticker until the player does something else.
func tell(text: String) -> void:
	banner(text, INFO_SECONDS)
	_told_during = _held()


## What the player holds or has open, to notice when it changes.
func _held() -> Array:
	return [placing, armed_toy, selected]


func icons() -> ToyIcons:
	return _icons


func bug_picture(kind: int) -> Texture2D:
	return _icons.bug_texture(kind)


## Takes a banner away early, so that the tip under it can be read.
func end_banner() -> void:
	board.end_banner()


## Shows an onboarding tip in the lane of the tray. "" hides it.
func show_tip(key: String) -> void:
	board.show_tip(key)


func tip_key() -> String:
	return board.news()


func first_focus() -> Control:
	if offers.visible and cards[0].visible:
		return cards[0]
	if tower.visible:
		return tower.first_focus()
	if _start_row.visible and not start_button.disabled:
		return start_button
	# During a wave the start row is hidden: the shop is what a pad can still use.
	for button: ToyButton in toy_buttons:
		if button.visible and not button.disabled:
			return button
	return pause_button


func toy_stats(sim: TdSim, toy: int) -> String:
	var probe: TdTower = TdTower.new()
	probe.toy = toy
	return tower.stats_text(sim, probe)


func _build_tray() -> void:
	_tray.name = "Tray"
	_tray.theme_type_variation = &"TrayPanel"
	add_child(_tray)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", int(GAP))
	_tray.add_child(column)
	band.take(false, [top.stats, board], column)
	column.add_child(offers)
	column.add_child(puzzle_note)
	offers.piece_pressed.connect(piece_pressed.emit)
	offers.skip_pressed.connect(skip_pressed.emit)
	for row: HBoxContainer in [_place_row, _puzzle_row, _start_row]:
		row.add_theme_constant_override("separation", 12)
	column.add_child(_place_row)
	_action(_place_row, cancel_button, "Cancel", "COMMON_CANCEL", cancel_pressed, false)
	_action(_place_row, rotate_button, "Rotate", "HUD_ROTATE", rotate_pressed, false)
	_action(_place_row, confirm_button, "Confirm", "HUD_PLACE", confirm_pressed, true)
	_action(_puzzle_row, hint_button, "Hint", "PUZZLE_HINT", hint_pressed, false)
	_action(_puzzle_row, clear_button, "Clear", "PUZZLE_CLEAR", clear_pressed, false)
	column.add_child(tower)
	for card: BranchCard in [tower.branch_a, tower.branch_b]:
		card.pressed.connect(func() -> void: upgrade_pressed.emit(card.branch))
	tower.sell_button.pressed.connect(sell_pressed.emit)
	tower.close_button.pressed.connect(close_tower_pressed.emit)
	shop.setup(_icons)
	shop.toy_pressed.connect(toy_pressed.emit)
	shop.peeked.connect(_on_peeked)
	column.add_child(shop)
	column.add_child(_puzzle_row)
	strip.setup(_icons)
	strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	strip.asked.connect(tell)
	column.add_child(strip)
	column.add_child(_start_row)
	undo_button.name = "Undo"
	undo_button.text = "HUD_UNDO"
	undo_button.custom_minimum_size = Vector2(150.0, 0.0)
	undo_button.pressed.connect(undo_pressed.emit)
	_start_row.add_child(undo_button)
	start_button.name = "Start"
	start_button.theme_type_variation = &"PrimaryButton"
	start_button.custom_minimum_size = Vector2(0.0, START_HIGH_TALL)
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	start_button.pressed.connect(start_pressed.emit)
	_start_row.add_child(start_button)
	pace_button.custom_minimum_size.y = START_HIGH_WIDE
	pace_button.visible = false
	pace_button.pressed.connect(speed_pressed.emit)
	_start_row.add_child(pace_button)


func _action(
	parent: Control, button: Button, node_name: String, text: String, sent: Signal, primary: bool
) -> void:
	button.name = node_name
	button.custom_minimum_size = Vector2(0.0, PUZZLE_HIGH)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if text.is_empty():
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	else:
		button.text = text
	if primary:
		button.theme_type_variation = &"PrimaryButton"
		button.size_flags_stretch_ratio = 1.3
	button.pressed.connect(sent.emit)
	parent.add_child(button)
