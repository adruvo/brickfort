class_name HudTop
extends Control
## The top of the HUD: lives, coins, wave, the length of the walk, speed and pause. One bar in
## portrait. In landscape the numbers and the two buttons are cards of their own in the corners,
## so that the wall and the window of the room show between them.

const MARGIN: float = 16.0

var speed_button: Button = Button.new()
var pause_button: Button = Button.new()

var _bar: PanelContainer = PanelContainer.new()
var _row: HBoxContainer = HBoxContainer.new()
var _keys: PanelContainer = PanelContainer.new()
var _keys_row: HBoxContainer = HBoxContainer.new()
var _lives: Label = Label.new()
var _coins: Label = Label.new()
var _wave: Label = Label.new()
var _walk: Label = Label.new()
var _step: Label = Label.new()
var _step_icon: HudIcon = HudIcon.create(HudIcon.Kind.LADDER, 46.0)
var _run_stats: Array[Control] = []
var _portrait: bool = true
var _walk_now: int = -1
var _shown_lives: int = -1
var _shown_coins: int = -1


func _init() -> void:
	name = "Top"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bar.theme_type_variation = &"HudPanel"
	add_child(_bar)
	_keys.theme_type_variation = &"HudPanel"
	add_child(_keys)
	_row.add_theme_constant_override("separation", 10)
	_bar.add_child(_row)
	_stat(HudIcon.Kind.HEART, _lives)
	_gap(14.0)
	_stat(HudIcon.Kind.COIN, _coins)
	_gap(14.0)
	_run_stats.assign(_row.get_children())
	_stat(HudIcon.Kind.FLAG, _wave)
	_gap(8.0)
	_stat(HudIcon.Kind.PATH, _walk)
	_row.add_child(_step_icon)
	_step.name = "Step"
	_step.theme_type_variation = &"StatLabel"
	_step.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_row.add_child(_step)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_row.add_child(spacer)
	_keys_row.add_theme_constant_override("separation", 10)
	_row.add_child(_keys_row)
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
func layout(portrait: bool, right: float) -> void:
	_portrait = portrait
	var home: Control = _row if portrait else _keys
	if _keys_row.get_parent() != home:
		_keys_row.get_parent().remove_child(_keys_row)
		home.add_child(_keys_row)
	_keys.visible = not portrait
	# Both cards are equally high in landscape.
	_bar.custom_minimum_size.y = 0.0 if portrait else _keys.get_combined_minimum_size().y
	if portrait:
		_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE)
		_bar.offset_right = -MARGIN
	else:
		_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE)
		_keys.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
		_keys.offset_right = -right
		_keys.offset_left = -right - _keys.get_combined_minimum_size().x
		_keys.offset_top = MARGIN
	_bar.offset_left = MARGIN
	_bar.offset_top = MARGIN


func bar_height() -> float:
	return _bar.size.y


## walk_after: the walk with the brick in hand, -1 without one. title: the name of a puzzle box.
func refresh(sim: TdSim, placing: bool, walk_after: int, title: String) -> void:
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
	_wave.text = title
	if title.is_empty():
		_wave.text = (str(sim.wave) if sim.plan.endless else "%d/%d" % [sim.wave, WaveTable.COUNT])
	_refresh_walk(sim, placing, walk_after)
	_step.visible = sim.rung > 0 and not (_portrait and placing)
	_step_icon.visible = _step.visible
	_step.text = str(sim.rung)
	for part: Control in _run_stats:
		part.visible = not sim.plan.is_puzzle()
	var wide: float = _bar.get_combined_minimum_size().x
	if not _portrait and not is_equal_approx(_bar.size.x, wide):
		# A shorter number gives its room back to the wall.
		_bar.size.x = wide


## How far the bugs walk, and how far with the brick in hand: what a maze is about.
func _refresh_walk(sim: TdSim, placing: bool, walk_after: int) -> void:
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


func _stat(kind: HudIcon.Kind, label: Label) -> void:
	_row.add_child(HudIcon.create(kind, 50.0))
	label.theme_type_variation = &"StatLabel"
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_row.add_child(label)


func _gap(width: float) -> void:
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(width, 0.0)
	_row.add_child(gap)


func _punch(label: Label) -> void:
	label.pivot_offset = label.size * 0.5
	Juice.punch(label, 0.2)
