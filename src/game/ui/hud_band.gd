class_name HudBand
extends Panel
## A phone on its side is a low window: what stands in the tray of a desk would be written in dust.
## So the numbers of the run and the lane for messages leave the tray and lie side by side on a
## board along the upper edge, over the wall of the room and never over the rug. The tray keeps
## the bugs, the bricks, the toys and the start button, all of them larger.

const HIGH: float = 104.0
const GAP: float = 18.0
## The numbers take this share of the board, the words the rest.
const NUMBERS: float = 0.42

## The numbers and the lane are here, not in the tray.
var used: bool = false

var _row: HBoxContainer = HBoxContainer.new()


func _init() -> void:
	name = "Band"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", int(GAP))
	add_child(_row)


## Takes both parts out of the tray, or gives them back to the head of its column.
func take(used_now: bool, parts: Array[Control], column: BoxContainer) -> void:
	used = used_now
	visible = used
	for index: int in parts.size():
		var home: Node = _row if used else column
		var part: Control = parts[index]
		if part.get_parent() != home:
			if part.get_parent() != null:
				part.get_parent().remove_child(part)
			home.add_child(part)
		home.move_child(part, index)
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.size_flags_vertical = Control.SIZE_FILL
	parts[0].size_flags_stretch_ratio = NUMBERS / (1.0 - NUMBERS)


## wide: from the left edge of the HUD to the button beside the tray. edge: the safe area.
func place(wide: float, edge: Vector4, look: TrayLook) -> void:
	var board: StyleBoxFlat = StyleBoxFlat.new()
	board.bg_color = look.back
	board.border_color = look.body.lightened(0.12)
	board.border_width_bottom = 3
	board.border_width_right = 3
	board.shadow_color = Color(Palette.BACKGROUND_DEEP, 0.4)
	board.shadow_size = 18
	add_theme_stylebox_override("panel", board)
	# The HUD stays inside the safe area, the board reaches to the edge of the glass.
	position = -Vector2(edge.x, edge.y)
	size = Vector2(wide + edge.x, HIGH + edge.y)
	# By its anchors, so that it shrinks again after words that were not wrapped yet.
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_row.offset_left = edge.x + GAP
	_row.offset_top = edge.y + 6.0
	_row.offset_right = -GAP
	_row.offset_bottom = -6.0


## How wide the numbers may get.
func numbers_wide() -> float:
	return (_row.size.x - GAP) * NUMBERS
