class_name PuzzleNote
extends PanelContainer
## The lid of the puzzle box in the tray beside the rug: the stars it can give, and the task, which
## the lane above only shows until the first brick lies.

const LID: Vector2 = Vector2(118.0, 150.0)
const STAR: float = 40.0

var index: int = -1

var _task: Label = Label.new()
var _holder: Control = Control.new()
var _stars: Control = Control.new()


func _init() -> void:
	name = "PuzzleNote"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", TrayLook.paper())
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	add_child(row)
	_holder.custom_minimum_size = LID
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_holder)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	_task.theme_type_variation = &"SmallBoldLabel"
	_task.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_task.add_theme_font_size_override("font_size", 26)
	words.add_child(_task)
	_stars.custom_minimum_size.y = STAR
	_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stars.draw.connect(_draw_stars)
	words.add_child(_stars)


## puzzle: its place in the catalog, -1 hides the note.
func show_box(puzzle: int) -> void:
	visible = puzzle >= 0
	if puzzle == index or puzzle < 0:
		return
	index = puzzle
	for child: Node in _holder.get_children():
		child.queue_free()
	var plan: PuzzleTile = PuzzleTile.create(puzzle)
	plan.bare = true
	plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plan.focus_mode = Control.FOCUS_NONE
	plan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_holder.add_child(plan)
	_task.text = PuzzleCatalog.puzzle(puzzle).text_key()


## Two stars, golden once earned.
func _draw_stars() -> void:
	var mark: int = MetaProgress.puzzle_mark(Save.data, PuzzleCatalog.ids()[index])
	for star: int in MetaProgress.PUZZLE_CLEAN:
		var spot: Rect2 = Rect2(float(star) * (STAR + 8.0), 0.0, STAR, STAR)
		var tint: Color = Color.WHITE if star < mark else Color(0.45, 0.38, 0.36, 0.4)
		HudIcon.paint(_stars, HudIcon.Kind.STAR, spot, tint)
