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
const TRAY_HEIGHT: float = 736.0
const MARGIN: float = 16.0
## A puzzle box gives up to four bricks, a run offers three.
const CARDS: int = 4

## What the tray shows; set by BuildInput before refresh().
var placing: bool = false
var armed_toy: int = -1
var selected: TdTower
var status_text: String = ""
var status_bad: bool = false
var speed: int = 1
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
## The two ways to upgrade; after the first upgrade only branch_a is left, with the chosen
## branch on it.
var branch_a: BranchCard = BranchCard.new()
var branch_b: BranchCard = BranchCard.new()
var sell_button: Button = Button.new()
var close_button: Button = Button.new()
var speed_button: Button = Button.new()
var pause_button: Button = Button.new()
## Only in a puzzle box: the next hint, and everything back into the box.
var hint_button: Button = Button.new()
var clear_button: Button = Button.new()
var hints: HintBar = HintBar.new()
var strip: WaveStrip = WaveStrip.new()

var _portrait: bool = true
var _top: PanelContainer = PanelContainer.new()
var _tray: PanelContainer = PanelContainer.new()
var _lives: Label = Label.new()
var _coins: Label = Label.new()
var _wave: Label = Label.new()
var _status: Label = Label.new()
var _pieces_row: HBoxContainer = HBoxContainer.new()
var _puzzle_row: HBoxContainer = HBoxContainer.new()
var _run_stats: Array[Control] = []
var _place_row: HBoxContainer = HBoxContainer.new()
var _tower_row: VBoxContainer = VBoxContainer.new()
var _tower_name: Label = Label.new()
var _branches: BoxContainer = BoxContainer.new()
var _top_level: Label = Label.new()
var _step: Label = Label.new()
var _step_icon: HudIcon = HudIcon.create(HudIcon.Kind.LADDER, 46.0)
var _toy_grid: GridContainer = GridContainer.new()
var _tip: PanelContainer = PanelContainer.new()
var _tip_label: Label = Label.new()
var _hint_panel: PanelContainer = PanelContainer.new()
var _icons: ToyIcons = ToyIcons.new()
var _shown_lives: int = -1
var _shown_coins: int = -1
var _banner_left: float = 0.0
var _wanted_tip: String = ""


func _ready() -> void:
	name = "Hud"
	SafeArea.keep(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icons)
	_build_top()
	_build_tray()
	_tip.theme_type_variation = &"BubblePanel"
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_label.theme_type_variation = &"LightLabel"
	_tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.custom_minimum_size = Vector2(620.0, 0.0)
	_tip.add_child(_tip_label)
	_tip.visible = false
	add_child(_tip)
	_hint_panel.theme_type_variation = &"HintPanel"
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(hints)
	add_child(_hint_panel)
	layout(true)


## Places the bars for the orientation.
func layout(portrait: bool) -> void:
	_portrait = portrait
	_toy_grid.columns = 4 if portrait else 2
	_toy_grid.add_theme_constant_override("v_separation", 8 if portrait else 6)
	# 16:10 screens have 120 pixels more to share than 16:9.
	var spare: float = get_viewport_rect().size.y - 1080.0
	var high: float = ToyButton.HEIGHT if portrait else ToyButton.SLIM_HEIGHT + spare / 8.0
	for button: ToyButton in toy_buttons:
		button.set_height(high)
	_branches.vertical = not portrait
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
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var shift: float = 0.0 if portrait else -(TRAY_WIDTH + MARGIN) * 0.5
	_tip.offset_left += shift
	_tip.offset_right += shift
	_tip.offset_top = 148.0
	_hint_panel.visible = not portrait
	_hint_panel.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE
	)
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_panel.offset_left = MARGIN
	_hint_panel.offset_bottom = -MARGIN


func is_portrait() -> bool:
	return _portrait


## The part of the screen the room may use, as fractions.
func free_rect() -> Rect2:
	var full: Vector2 = get_viewport_rect().size
	var edge: Vector4 = SafeArea.insets(self)
	var top: float = (edge.y + MARGIN + maxf(_top.size.y, 116.0) + 8.0) / full.y
	if _portrait:
		var tray: float = TRAY_HEIGHT + MARGIN * 2.0 + edge.w
		top += 0.04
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
	_step.visible = sim.rung > 0
	_step_icon.visible = sim.rung > 0
	_step.text = str(sim.rung)
	speed_button.text = "%dx" % speed
	var building: bool = sim.phase == TdSim.Phase.BUILD
	var offers: bool = sim.can_place_bricks() and not placing and selected == null
	_pieces_row.visible = offers
	_place_row.visible = placing
	_tower_row.visible = selected != null and not placing
	for index: int in cards.size():
		var card: PieceCard = cards[index]
		card.visible = index < sim.brick_offer.size()
		if card.visible:
			card.show_piece(sim.brick_offer[index])
	var boxed: bool = sim.plan.is_puzzle()
	skip_button.text = "%s\n+%d" % [tr("HUD_SKIP"), TdSim.SKIP_COINS]
	skip_button.visible = not boxed
	_puzzle_row.visible = boxed and building and not placing and selected == null
	for part: Control in _run_stats:
		part.visible = not boxed
	for button: ToyButton in toy_buttons:
		var price: int = sim.toy_price(button.toy)
		var locked: bool = not sim.setup.allows_toy(button.toy)
		var left: int = sim.toys_left(button.toy)
		button.refresh(price, sim.can_afford(button.toy), locked, armed_toy == button.toy, left)
		button.visible = not (boxed and locked)
		button.disabled = locked or sim.is_over()
	start_button.visible = not placing
	undo_button.visible = not placing and sim.can_undo_brick()
	var full: bool = _pieces_row.visible or _place_row.visible or _tower_row.visible
	var roomy: bool = not full if _portrait else not _tower_row.visible
	strip.refresh(sim, roomy, not _portrait)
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
		_refresh_tower(sim)
	_status.text = status_text
	_status.visible = not (_tower_row.visible and status_text.is_empty())
	_status.modulate = Palette.negative() if status_bad else Color.WHITE


## Shows a short message in the bubble; the tip comes back after it.
func banner(text: String, seconds: float = 2.4) -> void:
	_banner_left = seconds
	_show_bubble(text)


## Takes a banner away early, so that the tip under it can be read.
func end_banner() -> void:
	_banner_left = 0.0
	_show_bubble(_wanted_tip)


func _process(delta: float) -> void:
	if _banner_left > 0.0:
		_banner_left -= delta
		if _banner_left <= 0.0:
			_show_bubble(_wanted_tip)


## Shows an onboarding tip in a bubble over the room. "" hides it.
func show_tip(key: String) -> void:
	_wanted_tip = key
	if _banner_left <= 0.0:
		_show_bubble(key)


func _show_bubble(key: String) -> void:
	if key.is_empty():
		_tip.visible = false
		return
	if _tip.visible and _tip_label.text == key:
		return
	_tip_label.text = key
	_tip.visible = true
	_tip.reset_size()
	_tip.pivot_offset = _tip.size * 0.5
	Juice.pop(_tip, 0.25, 0.85)


func tip_key() -> String:
	return _tip_label.text if _tip.visible else ""


func first_focus() -> Control:
	if _pieces_row.visible and cards[0].visible:
		return cards[0]
	if _tower_row.visible:
		for card: BranchCard in [branch_a, branch_b]:
			if card.visible and not card.disabled:
				return card
		return sell_button
	return start_button if not start_button.disabled else toy_buttons[0]


func _refresh_tower(sim: TdSim) -> void:
	var toy: int = selected.toy
	var title: String = tr(ToyCatalog.name_key(toy))
	if selected.level > 0:
		title = tr(ToyCatalog.branch_name_key(toy, selected.branch))
	_tower_name.text = tr("HUD_TOWER").format({"name": title, "level": selected.level + 1})
	_tower_name.text += "\n" + _stats_text(sim, selected)
	var price: int = sim.upgrade_price(selected)
	var affordable: bool = sim.coins >= price
	branch_a.visible = price > 0
	branch_b.visible = price > 0 and selected.level == 0
	_top_level.visible = price <= 0
	if price > 0:
		var first: int = selected.branch if selected.level > 0 else ToyCatalog.Branch.A
		branch_a.show_branch(toy, first, selected.level, price, affordable)
		branch_b.show_branch(toy, ToyCatalog.Branch.B, selected.level, price, affordable)
	sell_button.text = "%s\n+%d" % [tr("HUD_SELL"), sim.sell_value(selected)]
	if sim.plan.is_puzzle():
		# No coins and no upgrades here: the toy is as it came out of the box.
		_top_level.visible = false
		sell_button.text = tr("PUZZLE_TAKE_BACK")


func toy_stats(sim: TdSim, toy: int) -> String:
	var probe: TdTower = TdTower.new()
	probe.toy = toy
	return _stats_text(sim, probe)


## "Damage 8, range 2.6", with what the toy dealt so far; a drum shows its tempo instead.
func _stats_text(sim: TdSim, tower: TdTower) -> String:
	var values: Dictionary[String, String] = {
		"damage": _number(sim.combat.damage_of(tower)),
		"range": _number(sim.combat.reach_of(tower)),
		"tempo": str(roundi(ToyCatalog.special(tower.toy, tower.variant()) * 100.0)),
	}
	var key: String = "HUD_STATS_DRUM" if ToyCatalog.is_support(tower.toy) else "HUD_STATS"
	var text: String = tr(key).format(values)
	var dealt: int = sim.combat.stats.row_damage(tower.row)
	if dealt > 0:
		text += "\n" + tr("HUD_DEALT").format({"damage": dealt})
	return text


func _on_branch(card: BranchCard) -> void:
	upgrade_pressed.emit(card.branch)


func _wave_text(sim: TdSim) -> String:
	if sim.plan.is_puzzle():
		return "%d. %s" % [puzzle_number, tr(_puzzle_name(sim))]
	if sim.plan.endless:
		return tr("HUD_WAVE_ENDLESS").format({"wave": sim.wave})
	return tr("HUD_WAVE").format({"wave": sim.wave, "count": WaveTable.COUNT})


static func _puzzle_name(sim: TdSim) -> String:
	if not sim is TdPuzzleSim:
		return ""
	var box: TdPuzzleSim = sim
	return box.puzzle.name_key()


static func _number(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0")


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
	_status.theme_type_variation = &"SmallBoldLabel"
	_status.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(0.0, 72.0)
	column.add_child(_status)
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
	_tower_row.add_theme_constant_override("separation", 8)
	column.add_child(_tower_row)
	_tower_name.theme_type_variation = &"SmallBoldLabel"
	_tower_name.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_tower_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tower_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tower_name.size_flags_stretch_ratio = 2.2
	_tower_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tower_name.add_theme_constant_override("line_spacing", -3)
	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	_tower_row.add_child(buttons)
	buttons.add_child(_tower_name)
	_branches.add_theme_constant_override("separation", 10)
	_tower_row.add_child(_branches)
	for card: BranchCard in [branch_a, branch_b]:
		card.pressed.connect(_on_branch.bind(card))
		_branches.add_child(card)
	branch_a.name = "BranchA"
	branch_b.name = "BranchB"
	_top_level.theme_type_variation = &"DimLabel"
	_top_level.text = "HUD_MAX_LEVEL"
	_top_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_top_level.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_top_level.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_level.custom_minimum_size = Vector2(0.0, 72.0)
	_branches.add_child(_top_level)
	_action(buttons, sell_button, "Sell", "", sell_pressed, false)
	_action(buttons, close_button, "CloseTower", "COMMON_CLOSE", close_tower_pressed, false)
	for button: Button in [sell_button, close_button]:
		button.custom_minimum_size.y = 92.0
		button.add_theme_font_size_override("font_size", 26)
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
	start_button.custom_minimum_size = Vector2(0.0, 112.0)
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
