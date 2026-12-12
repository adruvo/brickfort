class_name UpsellScreen
extends Control
## Friendly end of the free part: what the full game adds, and one button to get it.
## Mobile buys the unlock through Platform.entitlements; the desktop demo asks for a
## wishlist. Nothing here talks to a store directly.

signal closed

var _buy: Button = Button.new()
var _later: Button = Button.new()


func _ready() -> void:
	name = "UpsellScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.82)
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
	title.text = "UPSELL_TITLE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	var text: Label = Label.new()
	text.text = "UPSELL_TEXT"
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(text)
	for key: String in ["UPSELL_POINT_TOYS", "UPSELL_POINT_BRICKS", "UPSELL_POINT_STICKERS"]:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		column.add_child(row)
		row.add_child(HudIcon.create(HudIcon.Kind.STAR, 40.0))
		var point: Label = Label.new()
		point.theme_type_variation = &"SmallBoldLabel"
		point.text = key
		point.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		point.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(point)
	var note: Label = Label.new()
	note.theme_type_variation = &"DimLabel"
	note.text = "UPSELL_NOTE"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(note)
	_buy.name = "Buy"
	_buy.theme_type_variation = &"PrimaryButton"
	_buy.custom_minimum_size = Vector2(0.0, 110.0)
	_buy.text = "UPSELL_BUY" if _sells_unlock() else "UPSELL_WISHLIST"
	_buy.pressed.connect(_on_buy)
	column.add_child(_buy)
	_later.name = "Later"
	_later.custom_minimum_size = Vector2(0.0, 96.0)
	_later.text = "UPSELL_LATER"
	_later.pressed.connect(close)
	column.add_child(_later)
	Events.entitlements_changed.connect(_on_entitlements_changed)
	UiOverlay.focus(_buy)
	Juice.fade_in(self, 0.2)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	UiOverlay.close(self)
	closed.emit()


func buy_button() -> Button:
	return _buy


func _sells_unlock() -> bool:
	var entitlements: Entitlements = Platform.entitlements
	return (
		entitlements.model() == Entitlements.Model.FREE_WITH_UNLOCK and not entitlements.is_demo()
	)


func _on_buy() -> void:
	if _sells_unlock():
		Platform.entitlements.purchase_full_game()
	else:
		Events.toast_requested.emit("UPSELL_WISHLIST_TOAST")


func _on_entitlements_changed() -> void:
	if Platform.entitlements.is_full_game():
		Events.toast_requested.emit("UPSELL_THANKS")
		close()
