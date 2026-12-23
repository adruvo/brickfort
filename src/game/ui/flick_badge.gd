class_name FlickBadge
extends PanelContainer
## The flicks of the player during a wave: a glove for each one, the next one filling up from below
## while it comes back.

const GLOVE: Vector2 = Vector2(46.0, 56.0)
const GAP: float = 6.0
const GONE: Color = Color(0.35, 0.28, 0.42, 0.45)

var charges: int = TdFlick.MOST
var share: float = 0.0

var _gloves: Control = Control.new()


func _init() -> void:
	name = "Flicks"
	theme_type_variation = &"HintPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gloves.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gloves.custom_minimum_size = Vector2((GLOVE.x + GAP) * float(TdFlick.MOST) - GAP, GLOVE.y)
	_gloves.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_gloves.draw.connect(_draw_gloves)
	add_child(_gloves)


func refresh(sim: TdSim) -> void:
	visible = sim.phase == TdSim.Phase.WAVE and TdFlick.allowed(sim.plan)
	if not visible:
		return
	# Steps of a tenth: it moves without being drawn anew in every tick.
	var now: float = snappedf(sim.flicks.share(), 0.1)
	if charges == sim.flicks.charges and is_equal_approx(now, share):
		return
	charges = sim.flicks.charges
	share = now
	_gloves.queue_redraw()


func _draw_gloves() -> void:
	for index: int in TdFlick.MOST:
		var place: Rect2 = Rect2(Vector2((GLOVE.x + GAP) * float(index), 0.0), GLOVE)
		var full: float = 1.0 if index < charges else (share if index == charges else 0.0)
		HudIcon.paint(_gloves, HudIcon.Kind.HAND, place, Color.WHITE if full >= 1.0 else GONE)
		if full > 0.0 and full < 1.0:
			var bar: Rect2 = Rect2(
				place.position.x + 4.0, place.end.y - 5.0, (GLOVE.x - 8.0) * full, 6.0
			)
			_gloves.draw_rect(bar, Palette.ACCENT)
