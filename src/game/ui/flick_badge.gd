class_name FlickBadge
extends PanelContainer
## The flicks of the player during a wave: a hand for each one, the next one filling up from below
## while it comes back. The word under them says what they are.

const HAND_SIZE: Vector2 = Vector2(40.0, 44.0)
const GAP: float = 6.0
const GONE: Color = Color(0.4, 0.42, 0.48, 0.45)

var charges: int = TdFlick.MOST
var share: float = 0.0

var _hands: Control = Control.new()


func _init() -> void:
	name = "Flicks"
	theme_type_variation = &"HintPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hands.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hands.custom_minimum_size = Vector2(
		(HAND_SIZE.x + GAP) * float(TdFlick.MOST) - GAP, HAND_SIZE.y
	)
	_hands.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hands.draw.connect(_draw_hands)
	_hands.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var column: VBoxContainer = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	column.add_child(_hands)
	var word: Label = Label.new()
	word.theme_type_variation = &"DimLabel"
	word.text = "HUD_FLICKS"
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.add_theme_font_override("font", ThemeBuilder.slim())
	Letters.put(word, 24)
	column.add_child(word)
	# The panel of the keys leaves no room at its right edge: here the words would touch it.
	var edge: MarginContainer = MarginContainer.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_theme_constant_override("margin_right", 12)
	edge.add_child(column)
	add_child(edge)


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
	_hands.queue_redraw()


func _draw_hands() -> void:
	for index: int in TdFlick.MOST:
		var place: Rect2 = Rect2(Vector2((HAND_SIZE.x + GAP) * float(index), 0.0), HAND_SIZE)
		var full: float = 1.0 if index < charges else (share if index == charges else 0.0)
		HudIcon.paint(_hands, HudIcon.Kind.HAND, place, Color.WHITE if full >= 1.0 else GONE)
		if full > 0.0 and full < 1.0:
			var bar: Rect2 = Rect2(
				place.position.x + 4.0, place.end.y - 5.0, (HAND_SIZE.x - 8.0) * full, 6.0
			)
			_hands.draw_rect(bar, Palette.ACCENT)
