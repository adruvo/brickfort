class_name PuzzleDoneScreen
extends Control
## A solved puzzle box: the stars for it and the way to the next one.

signal next_pressed(index: int)
signal menu_pressed

var _index: int = 0
var _stars: int = 0
var _hinted: bool = false
var _fresh: PackedStringArray = PackedStringArray()
var _content: CenterContainer = CenterContainer.new()
var _next: NextCard = NextCard.new()


static func create(
	puzzle_index: int, stars: int, hinted: bool, achievements: PackedStringArray
) -> PuzzleDoneScreen:
	var screen: PuzzleDoneScreen = PuzzleDoneScreen.new()
	screen._index = puzzle_index
	screen._stars = stars
	screen._hinted = hinted
	screen._fresh = achievements
	return screen


func _ready() -> void:
	name = "PuzzleDoneScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	SafeArea.keep(_content)
	add_child(_content)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(820.0, 0.0)
	_content.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	_line(column, "PUZZLE_SOLVED", &"HeaderLabel")
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	var mark: int = MetaProgress.PUZZLE_HINTED if _hinted else MetaProgress.PUZZLE_CLEAN
	for star: int in MetaProgress.PUZZLE_CLEAN:
		var icon: HudIcon = HudIcon.create(HudIcon.Kind.STAR, 84.0)
		icon.modulate = Color.WHITE if star < mark else Color(0.32, 0.33, 0.37, 0.6)
		row.add_child(icon)
	_line(column, "PUZZLE_WITH_HINT" if _hinted else "PUZZLE_NO_HINT", &"DimLabel")
	if _stars > 0:
		var total: int = MetaProgress.stars(Save.data)
		var text: String = tr(ResultsScreen.stars_key()).format({"stars": _stars, "total": total})
		_line(column, text, &"SmallBoldLabel", false)
	for id: String in _fresh:
		column.add_child(AchievementsScreen.earned_row(id))
	_build_buttons(column)
	Juice.fade_in(self, 0.2)


func next_button() -> Button:
	return _next


## Index of the box the big button leads to, -1 when there is none left to solve.
func next_index() -> int:
	var solved: Array = MetaProgress.puzzles_solved(Save.data)
	var full_game: bool = Platform.entitlements.is_full_game()
	var after: int = _index + 1
	if PuzzleCatalog.is_open(after, solved, full_game):
		if not solved.has(PuzzleCatalog.ids()[after]):
			return after
	return PuzzleCatalog.next_open(solved, full_game)


func _build_buttons(column: VBoxContainer) -> void:
	var next: int = next_index()
	_next.name = "Next"
	column.add_child(_next)
	if next >= 0:
		var title: String = tr(PuzzleCatalog.puzzle(next).name_key())
		_next.show_step("PUZZLE_NEXT", "%d. %s" % [next + 1, title])
		_next.pressed.connect(next_pressed.emit.bind(next))
	elif not Platform.entitlements.is_full_game():
		_next.show_step("UPSELL_SHORT", tr("PUZZLE_MORE_FULL"))
		_next.pressed.connect(_on_upsell)
	else:
		_next.show_step("RESULT_MENU", tr("PUZZLE_ALL_DONE"))
		_next.pressed.connect(menu_pressed.emit)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	column.add_child(row)
	_button(row, "Again", "RESULT_AGAIN").pressed.connect(next_pressed.emit.bind(_index))
	_button(row, "ToMenu", "RESULT_MENU").pressed.connect(menu_pressed.emit)
	UiOverlay.focus(_next)


func _line(column: Control, text: String, style: StringName, translated: bool = true) -> void:
	var line: Label = MenuPage.label(text, style, translated)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(line)


func _button(row: Control, node_name: String, text: String) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(0.0, 96.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(button)
	return button


func _on_upsell() -> void:
	UiOverlay.open(_content, UpsellScreen.new(), self)
