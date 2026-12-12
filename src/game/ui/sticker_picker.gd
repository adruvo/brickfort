class_name StickerPicker
extends Control
## Pick one of three stickers (relics) after a wave. Modal: the game waits.

signal picked(index: int)

var _stickers: Array[int] = []
var _buttons: Array[Button] = []


static func create(offer: Array[int]) -> StickerPicker:
	var picker: StickerPicker = StickerPicker.new()
	picker._stickers = offer.duplicate()
	return picker


func _ready() -> void:
	name = "StickerPicker"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(900.0, 0.0)
	center.add_child(panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	var title: Label = Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = "STICKER_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var hint: Label = Label.new()
	hint.theme_type_variation = &"DimLabel"
	hint.text = "STICKER_HINT"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)
	for index: int in _stickers.size():
		var button: Button = _card(_stickers[index])
		button.name = "Sticker%d" % index
		button.pressed.connect(_on_pressed.bind(index))
		column.add_child(button)
		_buttons.append(button)
	UiOverlay.focus(_buttons[0])
	Juice.fade_in(self, 0.15)
	await get_tree().process_frame
	panel.pivot_offset = panel.size * 0.5
	Juice.pop(panel, 0.22, 0.9)


func button(index: int) -> Button:
	return _buttons[index]


func _card(sticker: int) -> Button:
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(0.0, 150.0)
	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var badge: StickerBadge = StickerBadge.new()
	badge.sticker = sticker
	row.add_child(badge)
	var texts: VBoxContainer = VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(texts)
	var title: Label = Label.new()
	title.theme_type_variation = &"SmallBoldLabel"
	title.text = StickerCatalog.name_key(sticker)
	texts.add_child(title)
	var text: Label = Label.new()
	text.theme_type_variation = &"DimLabel"
	text.text = StickerCatalog.text_key(sticker)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(text)
	return card


func _on_pressed(index: int) -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	picked.emit(index)
