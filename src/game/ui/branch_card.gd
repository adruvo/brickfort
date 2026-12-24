class_name BranchCard
extends Button
## One way to upgrade a toy: the name of the branch, what it changes and the price. The
## stripe has the color of the bands the toy will wear.

var branch: int = ToyCatalog.Branch.A

var _name: Label = Label.new()
var _text: Label = Label.new()
var _price: Label = Label.new()
var _coin: HudIcon = HudIcon.create(HudIcon.Kind.COIN, 28.0)
var _stripe: Color = ToyModels.BRANCH_A


func _init() -> void:
	custom_minimum_size = Vector2(0.0, 116.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", -2)
	margin.add_child(column)
	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 5)
	column.add_child(row)
	_name.theme_type_variation = &"SmallBoldLabel"
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.clip_text = true
	row.add_child(_name)
	row.add_child(_coin)
	_price.theme_type_variation = &"SmallBoldLabel"
	_price.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(_price)
	_text.theme_type_variation = &"DimLabel"
	_text.add_theme_font_size_override("font_size", 24)
	_text.add_theme_constant_override("line_spacing", -4)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.max_lines_visible = 2
	column.add_child(_text)


func show_branch(toy: int, branch_id: int, level: int, price: int, affordable: bool) -> void:
	_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_INHERIT
	_name.text = ToyCatalog.branch_name_key(toy, branch_id)
	_text.text = ToyCatalog.branch_text_key(toy, branch_id) if level == 0 else "HUD_BRANCH_MORE"
	_show_price(branch_id, price, affordable)


## The next turn of the spring of a finished toy in an endless run.
func show_turn(branch_id: int, turns: int, price: int, affordable: bool) -> void:
	_name.text = "HUD_TURN"
	_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var words: Dictionary[String, int] = {
		"percent": roundi(EndlessTable.TURN_POWER * 100.0),
		"turn": turns + 1,
		"max": EndlessTable.MAX_TURNS,
	}
	_text.text = tr("HUD_TURN_TEXT").format(words)
	_show_price(branch_id, price, affordable)


## Joining a finished toy in an endless run with another one of its kind (TdJoin), null when there
## is none. It costs nothing but the other toy.
func show_join(tower: TdTower, partner: TdTower) -> void:
	_name.text = "HUD_JOIN"
	_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var more: int = partner.joined + 1 if partner != null else 1
	var before: float = EndlessTable.power(tower.turns, tower.joined)
	var words: Dictionary[String, int] = {
		"percent": roundi(EndlessTable.JOIN_POWER * float(more) / before * 100.0),
	}
	_text.text = tr("HUD_JOIN_TEXT" if partner != null else "HUD_JOIN_NONE").format(words)
	_show_price(tower.branch, 0, partner != null)
	branch = TdJoin.WAY


func _show_price(branch_id: int, price: int, affordable: bool) -> void:
	_coin.visible = price > 0
	_price.visible = price > 0
	branch = branch_id
	_stripe = ToyModels.BRANCH_B if branch_id == ToyCatalog.Branch.B else ToyModels.BRANCH_A
	_price.text = str(price)
	_price.modulate = Palette.negative() if not affordable else Color.WHITE
	modulate.a = 1.0 if affordable else 0.75
	disabled = not affordable
	queue_redraw()


func _draw() -> void:
	var bar: StyleBoxFlat = StyleBoxFlat.new()
	bar.bg_color = _stripe
	bar.border_color = _stripe.darkened(0.35)
	bar.set_border_width_all(2)
	bar.set_corner_radius_all(1)
	draw_style_box(bar, Rect2(10.0, 14.0, 10.0, size.y - 28.0))
