class_name GameHud
extends Control
## The HUD of a run: lives, coins and wave on top; the tray with brick offers, toys and
## the start button at the bottom (portrait) or on the right (landscape). Only shows
## state and emits what the player pressed; Game and BuildInput act on it.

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

const TRAY_WIDTH: float = 580.0
const TRAY_HEIGHT: float = 796.0
const MARGIN: float = 16.0
const START_HIGH: float = 112.0
## How long the lane tells about a tapped bug or sticker.
const INFO_SECONDS: float = 5.0
## Tile heights of the shop by the number of rows.
const TILE_PORTRAIT: Array[float] = [0.0, 124.0, 108.0, 92.0, 75.0]
const TILE_LANDSCAPE: Array[float] = [0.0, 132.0, 116.0, 108.0, 102.0, 86.0]
## How much a tile beside the rug may grow into free room, by the number of
## rows, and what the bugs keep of it.
const TILE_GROWTH: Array[float] = [0.0, 130.0, 90.0, 70.0, 50.0, 50.0]
const STRIP_ROOM: float = 216.0
## A puzzle box gives up to four bricks, a run offers three.
const CARDS: int = 4

## What the tray shows; set by BuildInput before refresh().
var placing: bool = false
var armed_toy: int = -1
var selected: TdTower
var status_text: String = ""
var status_bad: bool = false
var speed: int = 1
## Steps the bugs would walk with the brick in hand, -1 without one.
var walk_after: int = -1
## Number of the puzzle box, 0 in a normal run.
var puzzle_number: int = 0

var cards: Array[PieceCard] = []
var toy_buttons: Array[ToyButton] = []
var start_button: Button = Button.new()
var skip_button: Button = Button.new()
var undo_button: Button = Button.new()
var confirm_button: Button = Button.new()
var rotate_button: Button = Button.new()
var cancel_button: Button = Button.new()
var tower: TowerPanel = TowerPanel.new()
var speed_button: Button = Button.new()
var pause_button: Button = Button.new()
## Only in a puzzle box: the next hint, and everything back into the box.
var hint_button: Button = Button.new()
var clear_button: Button = Button.new()
var hints: HintBar = HintBar.new()
var strip: WaveStrip = WaveStrip.new()
var board: TrayBoard = TrayBoard.new()

var _portrait: bool = true
## What was held when a bug or sticker was asked about; empty while nothing is told.
var _told_during: Array = []
var _top: PanelContainer = PanelContainer.new()
var _tray: PanelContainer = PanelContainer.new()
var _lives: Label = Label.new()
var _coins: Label = Label.new()
var _wave: Label = Label.new()
var _walk: Label = Label.new()
var _walk_now: int = -1
var _pieces_row: HBoxContainer = HBoxContainer.new()
var _puzzle_row: HBoxContainer = HBoxContainer.new()
var _run_stats: Array[Control] = []
var _place_row: HBoxContainer = HBoxContainer.new()
var _step: Label = Label.new()
var _step_icon: HudIcon = HudIcon.create(HudIcon.Kind.LADDER, 46.0)
var _toy_grid: GridContainer = GridContainer.new()
var _hint_panel: PanelContainer = PanelContainer.new()
var _icons: ToyIcons = ToyIcons.new()
var _shown_lives: int = -1
var _shown_coins: int = -1
var _shown_toys: int = -1
var _toy_rows: int = 1
var _tile_high: float = 0.0
## The most bugs seen in the wave under way, for its bar in the lane.
var _wave_total: int = 0
var _tray_closed: bool = false


func _ready() -> void:
	name = "Hud"
	SafeArea.keep(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icons)
	_build_top()
	_build_tray()
	_hint_panel.theme_type_variation = &"HintPanel"
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(hints)
	add_child(_hint_panel)
	layout(true)


## Places the bars for the orientation.
func layout(portrait: bool) -> void:
	_portrait = portrait
	_shown_toys = -1
	board.set_tall(not portrait)
	tower.set_portrait(portrait)
	_top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE)
	_top.offset_left = MARGIN
	_top.offset_top = MARGIN
	_top.offset_right = -MARGIN if portrait else -(TRAY_WIDTH + MARGIN * 2.0)
	if portrait:
		_tray.set_anchors_and_offsets_preset(
			Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE
		)
		_tray.offset_left = MARGIN
		_tray.offset_right = -MARGIN
		_tray.offset_bottom = -MARGIN
		_tray.offset_top = -MARGIN - TRAY_HEIGHT
	else:
		_tray.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE, Control.PRESET_MODE_MINSIZE)
		_tray.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_tray.offset_left = -(TRAY_WIDTH + MARGIN)
		_tray.offset_right = -MARGIN
		_tray.offset_top = MARGIN
		_tray.offset_bottom = -MARGIN
	_hint_panel.visible = not portrait and not _tray_closed
	_hint_panel.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE
	)
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_panel.offset_left = MARGIN
	_hint_panel.offset_bottom = -MARGIN


## The run is over: the tray (next wave, "Bugs left: 0", the shop) has nothing left to say
## and would show through the results, so it fades away. The top bar stays as the score.
func close_tray() -> void:
	_hint_panel.visible = false
	if _tray_closed:
		return
	_tray_closed = true
	Juice.fade_out(_tray, 0.2).finished.connect(_tray.hide)


func is_tray_open() -> bool:
	return not _tray_closed


func is_portrait() -> bool:
	return _portrait


## The width the tray takes on screen; in landscape never more than TRAY_WIDTH, or it covers
## the rug that free_rect() gave the room.
func tray_width() -> float:
	return _tray.size.x


## The part of the screen the room may use, as fractions.
func free_rect() -> Rect2:
	var full: Vector2 = get_viewport_rect().size
	var edge: Vector4 = SafeArea.insets(self)
	var top: float = (edge.y + MARGIN + maxf(_top.size.y, 116.0) + 8.0) / full.y
	if _portrait:
		var tray: float = TRAY_HEIGHT + MARGIN * 2.0 + edge.w
		return Rect2(0.02, top, 0.96, 1.0 - top - tray / full.y)
	var side: float = (TRAY_WIDTH + MARGIN * 2.0 + edge.z) / full.x
	var left: float = 0.012 + edge.x / full.x
	return Rect2(left, top, 1.0 - side - left - 0.012, 1.0 - top - 0.09)


func refresh(sim: TdSim) -> void:
	if _shown_lives != sim.lives:
		if _shown_lives >= 0:
			_punch(_lives)
		_shown_lives = sim.lives
		_lives.text = str(sim.lives)
	if _shown_coins != sim.coins:
		if _shown_coins >= 0 and sim.coins > _shown_coins:
			_punch(_coins)
		_shown_coins = sim.coins
		_coins.text = str(sim.coins)
	_wave.text = _wave_text(sim)
	_refresh_walk(sim)
	_step.visible = sim.rung > 0 and not (_portrait and placing)
	_step_icon.visible = _step.visible
	_step.text = str(sim.rung)
	speed_button.text = "%dx" % speed
	var building: bool = sim.phase == TdSim.Phase.BUILD
	var offers: bool = sim.can_place_bricks() and not placing and selected == null
	_pieces_row.visible = offers
	_place_row.visible = placing
	tower.visible = selected != null and not placing
	for index: int in cards.size():
		var card: PieceCard = cards[index]
		card.visible = index < sim.brick_offer.size()
		if card.visible:
			card.show_piece(sim.brick_offer[index])
	var boxed: bool = sim.plan.is_puzzle()
	skip_button.text = "%s\n+%d" % [tr("HUD_SKIP"), sim.mods.skip_coins()]
	skip_button.visible = not boxed
	_puzzle_row.visible = boxed and building and not placing and selected == null
	for part: Control in _run_stats:
		part.visible = not boxed
	var shown: int = 0
	for button: ToyButton in toy_buttons:
		var price: int = sim.toy_price(button.toy)
		var locked: bool = not sim.setup.allows_toy(button.toy)
		var left: int = sim.toys_left(button.toy)
		button.refresh(price, sim.can_afford(button.toy), locked, armed_toy == button.toy, left)
		button.visible = not locked
		button.disabled = locked or sim.is_over()
		shown += int(not locked)
	fit_shop(shown)
	start_button.visible = not placing
	undo_button.visible = not placing and sim.can_undo_brick()
	var full: bool = _pieces_row.visible or _place_row.visible or tower.visible
	_grow_shop(full)
	# Beside the rug the large cards fit, unless bricks and four rows of toys are there too.
	var roomy: bool = not full or (not _portrait and _toy_rows < 4)
	# While a wave runs the lane above shows its progress; the start row would only repeat it
	# and the bugs left get its room. A puzzle box keeps it: there it is the retry button.
	start_button.get_parent_control().visible = sim.phase != TdSim.Phase.WAVE or boxed
	var room: Vector2 = _strip_room() if _portrait and not tower.visible else Vector2(-1.0, -1.0)
	strip.refresh(sim, roomy and not tower.visible, not _portrait, room)
	strip.visible = _portrait or not tower.visible or _toy_rows < 3
	# The start button stays at the bottom, also without the strip that fills the tray.
	var last: int = (
		Control.SIZE_FILL if strip.visible else Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	)
	start_button.get_parent_control().size_flags_vertical = last
	start_button.disabled = not building or sim.needs_sticker()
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
	_refresh_boss(sim)
	_refresh_wave(sim)
	board.visible = not tower.visible or board.has_text()


## The width and height the tray leaves to the strip: the column less everything else on show.
func _strip_room() -> Vector2:
	var column: Control = strip.get_parent_control()
	if column == null or not is_inside_tree():
		return Vector2(-1.0, -1.0)
	# From the fixed height of the tray, never from the column: cards that once overflowed
	# would grow the column and so keep themselves big, pushing the start button off screen.
	var frame: Vector2 = _tray.get_theme_stylebox(&"panel").get_minimum_size()
	var room: float = TRAY_HEIGHT - frame.y
	var wide: float = size.x - MARGIN * 2.0 - frame.x
	var gap: float = float(column.get_theme_constant(&"separation"))
	for child: Node in column.get_children():
		if child == strip or not child is Control:
			continue
		var part: Control = child
		if part.visible:
			room -= part.get_combined_minimum_size().y + gap
	return Vector2(maxf(wide, 0.0), maxf(room, 0.0))


## How far the bugs walk, and how far with the brick in hand: what a maze is about.
func _refresh_walk(sim: TdSim) -> void:
	if sim.phase == TdSim.Phase.BUILD or _walk_now < 0:
		_walk_now = sim.path_now()
	_walk.text = str(_walk_now)
	if not placing and sim.grid.walk_ahead() >= 0:
		# The way once the wagon rolled on.
		_walk.text += " (%d)" % sim.grid.walk_ahead()
	var tone: Color = Palette.TEXT
	if placing and walk_after >= 0 and walk_after != _walk_now:
		_walk.text += " > %d" % walk_after
		tone = Palette.positive() if walk_after > _walk_now else Palette.negative()
	_walk.add_theme_color_override("font_color", tone)


func _refresh_boss(sim: TdSim) -> void:
	var index: int = -1
	if sim.phase == TdSim.Phase.WAVE:
		index = TdAreas.boss_of(sim.enemies)
	if index < 0:
		board.show_boss("", 0.0)
		return
	var share: float = sim.enemies.hp[index] / sim.enemies.max_hp[index]
	var id: String = EnemyCatalog.IDS[sim.enemies.kind[index]].to_upper()
	board.show_boss(tr("BUG_%s" % id), share)


## The bar of the wave under way: how many of its bugs are still about.
func _refresh_wave(sim: TdSim) -> void:
	if sim.phase != TdSim.Phase.WAVE or sim.plan.is_puzzle():
		_wave_total = 0
		board.show_wave("", 0.0)
		return
	var left: int = sim.enemies.alive_count + sim.enemies_waiting()
	_wave_total = maxi(_wave_total, left)
	var text: String = tr("HUD_WAVE_LEFT").format({"wave": sim.wave, "count": left})
	board.show_wave(text, float(left) / float(maxi(_wave_total, 1)))


## Columns and tile height for the toys on sale, so that few are big and many still fit.
func fit_shop(count: int) -> void:
	if count == _shown_toys:
		return
	_shown_toys = count
	var columns: int = 3
	if _portrait and count > 3:
		columns = 4
	var rows: int = ceili(float(count) / float(columns))
	_toy_rows = rows
	_toy_grid.columns = columns
	var high: float = TILE_PORTRAIT[mini(rows, 4)]
	if not _portrait:
		# 16:10 screens have 120 pixels more to share than 16:9.
		var spare: float = clampf(get_viewport_rect().size.y - 1080.0, 0.0, 120.0)
		high = TILE_LANDSCAPE[mini(rows, 5)] + spare / 10.0
	_tile_high = high
	for button: ToyButton in toy_buttons:
		button.custom_minimum_size.y = high


## Beside the rug the tray is as high as the screen: while no bricks are on offer the tiles take
## what the bugs of the wave do not need. The start row counts also while it is hidden, so
## the tiles do not jump when a wave begins.
func _grow_shop(full: bool) -> void:
	var extra: float = 0.0
	if not _portrait and not full:
		var frame: Vector2 = _tray.get_theme_stylebox(&"panel").get_minimum_size()
		var taken: float = (
			TrayBoard.TALL + START_HIGH + STRIP_ROOM + 36.0 + float(_toy_rows - 1) * 8.0
		)
		var room: float = _tray.size.y - frame.y - taken - _tile_high * float(_toy_rows)
		extra = clampf(
			floorf(room / float(maxi(_toy_rows, 1))), 0.0, TILE_GROWTH[mini(_toy_rows, 5)]
		)
	for button: ToyButton in toy_buttons:
		button.custom_minimum_size.y = _tile_high + extra


## Shows a short message in the lane of the tray; the tip comes back after it.
func banner(text: String, seconds: float = 2.4) -> void:
	_told_during = []
	board.announce(text, seconds)
	board.visible = true


## Tells about a tapped bug or sticker until the player does something else.
func tell(text: String) -> void:
	banner(text, INFO_SECONDS)
	_told_during = _held()


## What the player holds or has open, to notice when it changes.
func _held() -> Array:
	return [placing, armed_toy, selected]


## Takes a banner away early, so that the tip under it can be read.
func end_banner() -> void:
	board.end_banner()


## Shows an onboarding tip in the lane of the tray. "" hides it.
func show_tip(key: String) -> void:
	board.show_tip(key)


func tip_key() -> String:
	return board.news()


func first_focus() -> Control:
	if _pieces_row.visible and cards[0].visible:
		return cards[0]
	if tower.visible:
		return tower.first_focus()
	if start_button.get_parent_control().visible and not start_button.disabled:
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


func _wave_text(sim: TdSim) -> String:
	if sim.plan.is_puzzle():
		return "%d. %s" % [puzzle_number, tr(_puzzle_name(sim))]
	if sim.plan.endless:
		return str(sim.wave)
	return "%d/%d" % [sim.wave, WaveTable.COUNT]


static func _puzzle_name(sim: TdSim) -> String:
	if not sim is TdPuzzleSim:
		return ""
	var box: TdPuzzleSim = sim
	return box.puzzle.name_key()


func _build_top() -> void:
	_top.theme_type_variation = &"HudPanel"
	add_child(_top)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_top.add_child(row)
	_stat(row, HudIcon.Kind.HEART, _lives)
	_gap(row, 14.0)
	_stat(row, HudIcon.Kind.COIN, _coins)
	_gap(row, 14.0)
	_run_stats.assign(row.get_children())
	_stat(row, HudIcon.Kind.FLAG, _wave)
	_gap(row, 8.0)
	_stat(row, HudIcon.Kind.PATH, _walk)
	row.add_child(_step_icon)
	_step.name = "Step"
	_step.theme_type_variation = &"StatLabel"
	_step.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(_step)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	speed_button.name = "Speed"
	speed_button.custom_minimum_size = Vector2(108.0, 88.0)
	speed_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	speed_button.pressed.connect(speed_pressed.emit)
	row.add_child(speed_button)
	pause_button.name = "Pause"
	pause_button.custom_minimum_size = Vector2(96.0, 88.0)
	pause_button.pressed.connect(pause_pressed.emit)
	var holder: CenterContainer = CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(HudIcon.create(HudIcon.Kind.PAUSE, 44.0))
	pause_button.add_child(holder)
	row.add_child(pause_button)


func _build_tray() -> void:
	_tray.name = "Tray"
	_tray.theme_type_variation = &"HudPanel"
	add_child(_tray)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_tray.add_child(column)
	column.add_child(board)
	_pieces_row.add_theme_constant_override("separation", 12)
	column.add_child(_pieces_row)
	for index: int in CARDS:
		var card: PieceCard = PieceCard.new()
		card.name = "Piece%d" % index
		card.button_down.connect(piece_pressed.emit.bind(index))
		_pieces_row.add_child(card)
		cards.append(card)
	skip_button.name = "Skip"
	skip_button.custom_minimum_size = Vector2(124.0, 150.0)
	skip_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	skip_button.add_theme_font_size_override("font_size", 26)
	skip_button.pressed.connect(skip_pressed.emit)
	_pieces_row.add_child(skip_button)
	_place_row.add_theme_constant_override("separation", 12)
	column.add_child(_place_row)
	_action(_place_row, cancel_button, "Cancel", "COMMON_CANCEL", cancel_pressed, false)
	_action(_place_row, rotate_button, "Rotate", "HUD_ROTATE", rotate_pressed, false)
	_action(_place_row, confirm_button, "Confirm", "HUD_PLACE", confirm_pressed, true)
	_puzzle_row.add_theme_constant_override("separation", 12)
	_action(_puzzle_row, hint_button, "Hint", "PUZZLE_HINT", hint_pressed, false)
	_action(_puzzle_row, clear_button, "Clear", "PUZZLE_CLEAR", clear_pressed, false)
	for button: Button in [cancel_button, rotate_button, confirm_button]:
		button.custom_minimum_size.y = 150.0
	column.add_child(tower)
	for card: BranchCard in [tower.branch_a, tower.branch_b]:
		card.pressed.connect(func() -> void: upgrade_pressed.emit(card.branch))
	tower.sell_button.pressed.connect(sell_pressed.emit)
	tower.close_button.pressed.connect(close_tower_pressed.emit)
	_toy_grid.columns = 4
	_toy_grid.add_theme_constant_override("h_separation", 8)
	_toy_grid.add_theme_constant_override("v_separation", 8)
	column.add_child(_toy_grid)
	for toy: int in ToyCatalog.COUNT:
		var button: ToyButton = ToyButton.new()
		button.setup(toy, _icons.texture(toy))
		button.pressed.connect(toy_pressed.emit.bind(toy))
		_toy_grid.add_child(button)
		toy_buttons.append(button)
	column.add_child(_puzzle_row)
	strip.setup(_icons)
	strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	strip.asked.connect(tell)
	column.add_child(strip)
	var start_row: HBoxContainer = HBoxContainer.new()
	start_row.add_theme_constant_override("separation", 12)
	column.add_child(start_row)
	undo_button.name = "Undo"
	undo_button.text = "HUD_UNDO"
	undo_button.custom_minimum_size = Vector2(190.0, 0.0)
	undo_button.pressed.connect(undo_pressed.emit)
	start_row.add_child(undo_button)
	start_button.name = "Start"
	start_button.theme_type_variation = &"PrimaryButton"
	start_button.custom_minimum_size = Vector2(0.0, START_HIGH)
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	start_button.pressed.connect(start_pressed.emit)
	start_row.add_child(start_button)


func _action(
	parent: Control, button: Button, node_name: String, text: String, sent: Signal, primary: bool
) -> void:
	button.name = node_name
	button.custom_minimum_size = Vector2(0.0, 104.0)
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


func _stat(row: HBoxContainer, kind: HudIcon.Kind, label: Label) -> void:
	row.add_child(HudIcon.create(kind, 50.0))
	label.theme_type_variation = &"StatLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(label)


func _gap(row: HBoxContainer, width: float) -> void:
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(width, 0.0)
	row.add_child(gap)


func _punch(label: Label) -> void:
	label.pivot_offset = label.size * 0.5
	Juice.punch(label, 0.2)
