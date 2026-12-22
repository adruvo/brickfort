class_name PaceButton
extends Button
## The speed of the run where the start button was: three arrows, as many of them lit as the game
## runs times faster. The hand of a player on a computer is already there when a wave begins. A
## second click right after the start of a wave does not count, it was meant for the start.

const ARROW: Vector2 = Vector2(30.0, 38.0)
const STEP: float = 34.0
const DEAF_SECONDS: float = 0.5
const DIM: Color = Color("d9c39a")

var pace: int = 1

var _shown_at: int = 0


func _init() -> void:
	name = "Pace"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	alignment = HORIZONTAL_ALIGNMENT_CENTER
	visibility_changed.connect(_on_shown)


func show_pace(now: int) -> void:
	pace = now
	# The gaps keep the arrows clear of the words.
	text = "%s %dx" % [tr("HINT_SPEED"), now]
	queue_redraw()


func _on_shown() -> void:
	if visible:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shown_at = Time.get_ticks_msec()


func _process(_delta: float) -> void:
	if (
		mouse_filter == Control.MOUSE_FILTER_IGNORE
		and Time.get_ticks_msec() - _shown_at > int(DEAF_SECONDS * 1000.0)
	):
		mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
	var middle: float = size.y * 0.5 - 3.0
	for side: float in [44.0, size.x - 44.0 - STEP * 2.0 - ARROW.x]:
		for index: int in Game.SPEEDS.size():
			var left: float = side + STEP * float(index)
			var color: Color = Palette.ACCENT if index < pace else DIM
			draw_colored_polygon(
				PackedVector2Array(
					[
						Vector2(left, middle - ARROW.y * 0.5),
						Vector2(left + ARROW.x, middle),
						Vector2(left, middle + ARROW.y * 0.5)
					]
				),
				color
			)
