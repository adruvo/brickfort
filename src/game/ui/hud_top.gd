class_name HudTop
extends Control
## The numbers of a run (lives, coins, wave, the length of the walk) and the two buttons for speed
## and pause. The numbers are painted on the top board of the tray (stats, GameHud puts them
## there), so nothing but two small buttons lies over the room.

const MARGIN: float = 16.0
const ICON: float = 44.0
const LETTERS: int = 38
const LETTERS_LEAST: int = 26
const STATS_HIGH: float = 56.0
## The pause button beside the tray with the room around it.
const KEYS_WIDE: float = 140.0
const SHADE: Color = Color("07080b")

var speed_button: Button = Button.new()
var pause_button: Button = Button.new()
var flicks: FlickBadge = FlickBadge.new()
## The row of numbers, a child of the tray.
var stats: HBoxContainer = HBoxContainer.new()
## How wide the row may get.
var limit: float = 1000.0

var _keys_row: BoxContainer = BoxContainer.new()
var _lives: Label = Label.new()
var _coins: Label = Label.new()
var _wave: Label = Label.new()
var _walk: Label = Label.new()
var _step: Label = Label.new()
var _step_icon: HudIcon = HudIcon.create(HudIcon.Kind.LADDER, ICON)
var _run_stats: Array[Control] = []
var _numbers: Array[Label] = []
var _portrait: bool = true
var _walk_now: int = -1
var _shown_lives: int = -1
var _shown_coins: int = -1
var _measured: String = ""


func _init() -> void:
	name = "Top"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stats.name = "Stats"
	stats.custom_minimum_size.y = STATS_HIGH
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_theme_constant_override("separation", 6)
	_stat(HudIcon.create(HudIcon.Kind.HEART, ICON), _lives)
	_stretch()
	_stat(HudIcon.create(HudIcon.Kind.COIN, ICON), _coins)
	_stretch()
	_run_stats.assign(stats.get_children())
	_stat(HudIcon.create(HudIcon.Kind.FLAG, ICON), _wave)
	_stretch()
	_stat(HudIcon.create(HudIcon.Kind.PATH, ICON), _walk)
	_step.name = "Step"
	_stat(_step_icon, _step)
	_keys_row.add_theme_constant_override("separation", 10)
	add_child(_keys_row)
	_keys_row.add_child(flicks)
	flicks.visible = false
	speed_button.name = "Speed"
	speed_button.custom_minimum_size = Vector2(108.0, 88.0)
	speed_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_keys_row.add_child(speed_button)
	pause_button.name = "Pause"
	pause_button.custom_minimum_size = Vector2(96.0, 88.0)
	var holder: CenterContainer = CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(HudIcon.create(HudIcon.Kind.PAUSE, 44.0))
	pause_button.add_child(holder)
	_keys_row.add_child(pause_button)


## right: how much of the right side belongs to the tray.
## under: the flicks hang under the pause button, because the numbers and words lie beside it.
func layout(portrait: bool, right: float, under: bool = false) -> void:
	_keys_row.vertical = under
	_keys_row.move_child(flicks, -1 if under else 0)
	pause_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_portrait = portrait
	# Beside the rug the bar of the tray sets the speed (PaceButton): one control, not two.
	speed_button.visible = portrait
	_keys_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	_keys_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_keys_row.offset_right = -right - MARGIN
	_keys_row.offset_left = _keys_row.offset_right - _keys_row.get_combined_minimum_size().x
	_keys_row.offset_top = MARGIN


## In portrait the speed stands here while there is no wave; then the start button is the bar for it
## (PaceButton): one control, not two.
func show_speed(shown: bool) -> void:
	speed_button.visible = shown


## walk_after: the walk with the brick in hand, -1 without one. title: the name of a puzzle box.
func refresh(sim: TdSim, placing: bool, walk_after: int, title: String) -> void:
	flicks.refresh(sim)
	if _shown_lives != sim.lives:
		if _shown_lives >= 0:
			_punch(_lives)
		_shown_lives = sim.lives
		_lives.text = str(sim.lives)
	if _shown_coins != sim.coins:
		# In a wave every pop pays: the number would never stand still.
		var quiet: bool = sim.phase == TdSim.Phase.WAVE
		if _shown_coins >= 0 and sim.coins > _shown_coins and not quiet:
			_punch(_coins)
		_shown_coins = sim.coins
		_coins.text = str(sim.coins)
	_wave.text = title
	if title.is_empty():
		_wave.text = (
			str(sim.wave) if sim.plan.endless else "%d/%d" % [sim.wave, sim.plan.last_wave()]
		)
	_refresh_walk(sim, placing, walk_after)
	_step.visible = sim.rung > 0 and not placing
	_step_icon.visible = _step.visible
	_step.text = str(sim.rung)
	for part: Control in _run_stats:
		part.visible = not sim.plan.is_puzzle()
	_fit()


## How far the bugs walk, and how far with the brick in hand: what a maze is about.
func _refresh_walk(sim: TdSim, placing: bool, walk_after: int) -> void:
	if sim.phase == TdSim.Phase.BUILD or _walk_now < 0:
		_walk_now = sim.path_now()
	_walk.text = str(_walk_now)
	if not placing and sim.grid.walk_ahead() >= 0:
		# The way once the wagon rolled on.
		_walk.text += " (%d)" % sim.grid.walk_ahead()
	var tone: Color = TrayLook.CREAM
	if placing and walk_after >= 0 and walk_after != _walk_now:
		_walk.text += " > %d" % walk_after
		tone = Palette.positive() if walk_after > _walk_now else Palette.negative()
	_walk.add_theme_color_override("font_color", tone)


## Long numbers and the names of puzzle boxes get smaller letters before the row grows too wide.
func _fit() -> void:
	var key: String = "%d" % int(limit)
	for label: Label in _numbers:
		if label.visible:
			key += "|" + label.text
	if key == _measured or not is_inside_tree():
		return
	_measured = key
	var letters: int = LETTERS
	while letters >= LETTERS_LEAST:
		for label: Label in _numbers:
			Letters.put(label, letters)
		if stats.get_combined_minimum_size().x <= limit:
			break
		letters -= 2


func _stat(icon: HudIcon, label: Label) -> void:
	icon.ink = TrayLook.CREAM
	stats.add_child(icon)
	label.theme_type_variation = &"StatLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", TrayLook.CREAM)
	label.add_theme_color_override("font_outline_color", SHADE)
	label.add_theme_constant_override("outline_size", 5)
	stats.add_child(label)
	_numbers.append(label)


func _stretch() -> void:
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_child(gap)


func _punch(label: Label) -> void:
	label.pivot_offset = label.size * 0.5
	Juice.punch(label, 0.2)
