class_name TrayBoard
extends PanelContainer
## The message lane on top of the tray: every announcement, tip and status is written here,
## so that nothing ever covers the rug. It is a slate: news stand in a bright rim, the status is
## plain, while a boss is on the rug the lane shows how much of it is left, and otherwise during a
## wave how many of its bugs are still about. A tile under the pointer or in focus is explained
## here as long as it is looked at (peek).

const TALL: float = 86.0
const LOW: float = 92.0
const FONT_SIZES: Array[int] = [28, 26, 24, 22, 20, 18]

var _label: Label = Label.new()
var _banner: String = ""
var _banner_left: float = 0.0
var _tip: String = ""
var _peek: String = ""
var _status: String = ""
var _bad: bool = false
var _boss: String = ""
var _boss_share: float = 0.0
var _wave: String = ""
var _wave_share: float = 0.0
## The most bugs seen in the wave under way, for its bar.
var _wave_total: int = 0
## The bar under the text: 0 none, 1 the boss, 2 the wave.
var _bar: int = 0


func _init() -> void:
	name = "Board"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.size_flags_vertical = Control.SIZE_FILL
	add_child(_label)
	resized.connect(_fit)


func _ready() -> void:
	_paint(false)


func set_tall(tall: bool) -> void:
	custom_minimum_size.y = TALL if tall else LOW


## News for a few seconds, longer when there is more to read; what was here before comes back.
func announce(text: String, seconds: float) -> void:
	_banner = text
	_banner_left = maxf(seconds, Letters.reading(tr(text)))
	_paint()


func end_banner() -> void:
	_banner_left = 0.0
	_paint()


## An onboarding tip. "" hides it.
func show_tip(key: String) -> void:
	if key != _tip:
		_tip = key
		_paint()


## What the pointer or the focus rests on. "" when it is nothing.
func peek(text: String) -> void:
	if text != _peek:
		_peek = text
		_paint(false)


func show_status(text: String, bad: bool) -> void:
	if text != _status or bad != _bad:
		_status = text
		_bad = bad
		_paint()


## The boss on the rug, or how many bugs of the wave under way are still about.
func follow(sim: TdSim) -> void:
	var fighting: bool = sim.phase == TdSim.Phase.WAVE
	var index: int = TdAreas.boss_of(sim.enemies) if fighting else -1
	if index < 0:
		show_boss("", 0.0)
	else:
		var share: float = sim.enemies.hp[index] / sim.enemies.max_hp[index]
		var id: String = EnemyCatalog.IDS[sim.enemies.kind[index]].to_upper()
		var words: String = tr("BUG_%s" % id)
		if not sim.plan.is_puzzle():
			words = "%s: %s" % [words, tr("BOSS_ASKS_%s" % id)]
		show_boss(words, share)
	if not fighting or sim.plan.is_puzzle():
		_wave_total = 0
		show_wave("", 0.0)
		return
	var left: int = sim.enemies.alive_count + sim.enemies_waiting()
	_wave_total = maxi(_wave_total, left)
	var text: String = tr("HUD_WAVE_LEFT").format({"wave": sim.wave, "count": left})
	show_wave(text, float(left) / float(maxi(_wave_total, 1)))


## The boss on the rug and the share of it that is left. "" when there is none.
func show_boss(boss: String, share: float) -> void:
	if boss != _boss:
		_boss = boss
		_paint()
	if not is_equal_approx(share, _boss_share):
		_boss_share = share
		queue_redraw()


## The wave under way and the share of its bugs that is left. "" outside a wave.
func show_wave(wave: String, share: float) -> void:
	if wave != _wave:
		_wave = wave
		_paint(false)
	if not is_equal_approx(share, _wave_share):
		_wave_share = share
		queue_redraw()


## The news or tip on show, "" when there is only the status.
func news() -> String:
	if _banner_left > 0.0:
		return _banner
	return "" if _bad else _tip


func has_text() -> bool:
	return not (news().is_empty() and _status.is_empty() and _boss.is_empty() and _wave.is_empty())


func _process(delta: float) -> void:
	if _banner_left > 0.0:
		_banner_left -= delta
		if _banner_left <= 0.0:
			_paint()


func _paint(pop: bool = true) -> void:
	# A short banner wins, then a bad status, the boss and the wave under way; an onboarding
	# tip or a plain status only when neither a boss nor a wave needs the lane.
	var banner: bool = _banner_left > 0.0
	var peeks: bool = not banner and not _bad and not _peek.is_empty()
	var free: bool = not banner and not _bad and not peeks
	var boss: bool = free and not _boss.is_empty()
	var wave: bool = free and not boss and not _wave.is_empty()
	var text: String = news()
	if peeks:
		text = _peek
	elif boss:
		text = _boss
	elif wave:
		text = _wave
	elif text.is_empty():
		text = _status
	var fresh: bool = not peeks and not boss and not wave and not news().is_empty()
	_bar = 1 if boss else (2 if wave else 0)
	theme_type_variation = &"BoardPlate" if fresh or _bad else &"BoardPlain"
	_label.theme_type_variation = &"LightLabel"
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP if _bar > 0 else VERTICAL_ALIGNMENT_CENTER
	_label.remove_theme_color_override("font_color")
	if _bad and not banner:
		_label.add_theme_color_override("font_color", Palette.negative().lightened(0.6))
	_label.text = text
	_fit()
	queue_redraw()
	if fresh and pop and is_inside_tree():
		pivot_offset = size * 0.5
		Juice.pop(self, 0.25, 0.94)


## The largest letters with which the text still fits the lane.
func _fit() -> void:
	if not is_inside_tree() or size.x < 100.0:
		return
	var text: String = tr(_label.text)
	var room: Vector2 = size - get_theme_stylebox(&"panel").get_minimum_size()
	var font: Font = _label.get_theme_font(&"font")
	var chosen: int = FONT_SIZES[-1]
	for size_of: int in FONT_SIZES:
		var letters: int = Letters.of(size_of)
		var box: Vector2 = font.get_multiline_string_size(
			text, HORIZONTAL_ALIGNMENT_CENTER, room.x, letters
		)
		if box.y <= room.y:
			chosen = letters
			break
	Letters.put(_label, chosen)


func _draw() -> void:
	if _bar == 0:
		return
	var share: float = _boss_share if _bar == 1 else _wave_share
	var tint: Color = Palette.ACCENT_BRIGHT if _bar == 1 else Palette.STAR
	var bar: Rect2 = Rect2(24.0, size.y - 32.0, size.x - 48.0, 20.0)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.set_corner_radius_all(1)
	box.bg_color = Color(Palette.LIGHT, 0.2)
	draw_style_box(box, bar)
	box.bg_color = tint
	bar.size.x = maxf(bar.size.x * clampf(share, 0.0, 1.0), 24.0)
	draw_style_box(box, bar)
