class_name DareCard
extends Button
## The dare before a wave, one calm row over the start button: a token with its sign, what gets
## harder and what is given for it, and a box to tick. Nothing happens to somebody who leaves it.
## While the wave runs it stays there as long as the gift can still be had.

const HIGH: float = 78.0
const TOKEN: float = 54.0
const BOX: float = 36.0
const EDGE: float = 14.0
const RULE_SIZES: Array[int] = [28, 26, 24]
const PAY_SIZE: int = 24

var _dare: int = DareCatalog.NONE
var _taken: bool = false
var _lost: bool = false
var _live: bool = false
var _rule: String = ""
var _pay: String = ""


func _init() -> void:
	name = "Dare"
	theme_type_variation = &"NicheButton"
	custom_minimum_size.y = HIGH
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED


## Shows the dare of the sim. free: nothing else has the attention of the player.
func refresh(sim: TdSim, free: bool) -> void:
	var dares: TdDares = sim.dares
	_live = dares.is_open(sim)
	_taken = dares.taken
	_lost = dares.failed
	visible = free and dares.offer != DareCatalog.NONE and (_live or _taken)
	disabled = not _live
	focus_mode = Control.FOCUS_ALL if _live else Control.FOCUS_NONE
	if not visible:
		return
	_dare = dares.offer
	_rule = tr(DareCatalog.text_key(_dare)).format({"more": DareCatalog.percent(_dare)})
	if _lost:
		_pay = tr("DARE_LOST")
	else:
		_pay = tr("DARE_FOR").format({"gift": gift_words(dares.gift, dares.amount(sim), tr)})
		if dares.fee(sim) > 0:
			_pay += "  " + tr("DARE_FEE").format({"coins": dares.fee(sim)})
	queue_redraw()


static func gift_words(gift: int, many: int, translate: Callable) -> String:
	var words: String = translate.call(DareCatalog.gift_key(gift))
	return words.format({"count": many})


## Ticks or clears the box.
static func flip(game: Game) -> void:
	var sim: TdSim = game.sim
	if not sim.dares.take(sim, not sim.dares.taken):
		return
	Audio.play_ui(&"ui_confirm" if sim.dares.taken else &"ui_back")
	game.build.changed.emit()
	game.build.update_view()


func _draw() -> void:
	var middle: float = size.y * 0.5
	var tone: Color = Palette.TEXT_DIM if _lost else Palette.ACCENT
	if _taken and not _lost:
		var frame: StyleBoxFlat = StyleBoxFlat.new()
		frame.bg_color = Color(Palette.ACCENT, 0.12)
		frame.border_color = Palette.ACCENT
		frame.set_border_width_all(2)
		frame.set_corner_radius_all(4)
		draw_style_box(frame, Rect2(Vector2.ZERO, size).grow(-2.0))
	var token: Vector2 = Vector2(EDGE + TOKEN * 0.5, middle)
	draw_circle(token, TOKEN * 0.5, Palette.OUTLINE_BRIGHT, true, -1.0, true)
	draw_circle(token, TOKEN * 0.46, StickerBadge.BACK, true, -1.0, true)
	_sign(token, TOKEN * 0.27, tone)
	var left: float = EDGE * 2.0 + TOKEN
	var box: Rect2 = Rect2(size.x - EDGE - BOX, middle - BOX * 0.5, BOX, BOX)
	var wide: float = box.position.x - EDGE - left
	var bold: Font = get_theme_font(&"font", &"SmallBoldLabel")
	var plain: Font = get_theme_font(&"font", &"DimLabel")
	var letters: int = RULE_SIZES[-1]
	for size_now: int in RULE_SIZES:
		if bold.get_string_size(_rule, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size_now).x <= wide:
			letters = size_now
			break
	var left_way: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
	draw_string(bold, Vector2(left, middle - 7.0), _rule, left_way, wide, letters, Palette.LIGHT)
	draw_string(plain, Vector2(left, middle + 23.0), _pay, left_way, wide, PAY_SIZE, tone)
	draw_rect(box, Palette.OUTLINE_BRIGHT if _live else Palette.OUTLINE, false, 2.0)
	if _taken:
		var from: Vector2 = box.position + Vector2(8.0, 18.0)
		var tick: PackedVector2Array = [from, from + Vector2(7.0, 8.0), from + Vector2(20.0, -10.0)]
		draw_polyline(tick, tone, 5.0, true)


## The sign of the dare inside its token. u: half the room it has.
func _sign(c: Vector2, u: float, ink: Color) -> void:
	match _dare:
		DareCatalog.Dare.HURRY:
			for x: float in [-0.55, 0.35]:
				var tip: Vector2 = c + Vector2(x + 0.55, 0.0) * u
				var arrow: PackedVector2Array = [
					tip + Vector2(-0.7, -0.85) * u, tip, tip + Vector2(-0.7, 0.85) * u
				]
				draw_polyline(arrow, ink, 4.0, true)
		DareCatalog.Dare.CROWD:
			for at: Vector2 in [Vector2(-0.6, 0.5), Vector2(0.6, 0.5), Vector2(0.0, -0.5)]:
				draw_circle(c + at * u, u * 0.4, ink, true, -1.0, true)
		DareCatalog.Dare.SHELLS:
			var shield: PackedVector2Array = [
				c + Vector2(-0.85, -0.9) * u,
				c + Vector2(0.85, -0.9) * u,
				c + Vector2(0.8, 0.2) * u,
				c + Vector2(0.0, 1.05) * u,
				c + Vector2(-0.8, 0.2) * u
			]
			draw_colored_polygon(shield, ink)
		DareCatalog.Dare.SHORT_ARMS:
			draw_circle(c, u * 0.3, ink, true, -1.0, true)
			draw_arc(c, u * 0.62, 0.0, TAU, 28, ink, 3.0, true)
			for turn: int in 8:
				var way: float = TAU * float(turn) / 8.0
				draw_arc(c, u * 1.1, way, way + 0.35, 5, Color(ink, 0.55), 3.0, true)
		DareCatalog.Dare.CHAMPIONS:
			draw_colored_polygon(HudIcon.star_points(c, u * 1.1, u * 0.46), ink)
		_:
			draw_arc(c, u * 0.95, 0.0, TAU, 28, ink, 4.0, true)
			var way: Vector2 = Vector2(0.67, 0.67) * u
			draw_line(c - way, c + way, ink, 4.0, true)
