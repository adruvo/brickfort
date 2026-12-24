class_name PairsPage
extends MenuPage
## Five places on the shelf for toys that do something together. What was not found yet says only
## that it is there.

var _rows: VBoxContainer = VBoxContainer.new()


func _ready() -> void:
	build("PairsPage", "SHELF_PAIRS", PageHead.GREEN)
	add_count("%d/%d" % [PairBook.found(Save.data).size(), PairCatalog.COUNT])
	_rows.add_theme_constant_override("separation", 12)
	body.add_child(_rows)
	var icons: ToyIcons = ToyIcons.new()
	add_child(icons)
	for pair: int in PairCatalog.COUNT:
		_rows.add_child(_row(pair, icons))
	relayout()
	UiOverlay.focus(back_button)


func layout(portrait: bool, full: Vector2) -> void:
	set_page_width(minf(full.x - 60.0, 960.0 if portrait else 1160.0))


func _row(pair: int, icons: ToyIcons) -> Control:
	var known: bool = PairBook.is_found(Save.data, pair)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 26)
	row.add_child(PairPlate.create(pair, known, icons, false))
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	if known:
		words.add_child(label(PairCatalog.name_key(pair), &"AccentLabel"))
		words.add_child(label(PairCatalog.text_key(pair), &""))
	else:
		words.add_child(label("SHELF_PAIR_UNKNOWN", &"DimLabel"))
	return row
