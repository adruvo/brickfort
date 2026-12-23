class_name UpsellScreen
extends Control
## Friendly end of the free part: what the full game adds, and one button to get it.
## Mobile buys the unlock through Platform.entitlements; the desktop demo asks for a
## wishlist. Nothing here talks to a store directly.

signal closed

const ROOM_PICTURE: Vector2 = Vector2(196.0, 122.0)

var _buy: Button = Button.new()
var _later: Button = Button.new()
var _restore: Button = Button.new()
var _note: Label = Label.new()


func _ready() -> void:
	name = "UpsellScreen"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(Palette.BACKGROUND_DEEP, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	SafeArea.keep(center)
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
	PageHead.dress(panel, title, PageHead.RED)
	var text: Label = Label.new()
	text.text = "UPSELL_TEXT"
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(text)
	column.add_child(_rooms())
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
	_note.theme_type_variation = &"DimLabel"
	_note.text = "UPSELL_NOTE"
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_note)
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
	_restore.name = "Restore"
	_restore.custom_minimum_size = Vector2(0.0, 96.0)
	_restore.text = "UPSELL_RESTORE"
	_restore.visible = _sells_unlock()
	_restore.pressed.connect(_on_restore)
	column.add_child(_restore)
	Events.entitlements_changed.connect(_on_entitlements_changed)
	if _sells_unlock():
		Platform.iap.products_received.connect(_on_products)
		Platform.iap.purchase_finished.connect(_on_purchase_finished)
		Platform.iap.purchase_pending.connect(_on_purchase_pending)
		Platform.iap.restore_finished.connect(_on_restore_finished)
		Platform.iap.request_products()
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


## The rooms of the full game as pictures with their names: what waits behind the door is
## shown, not only listed.
func _rooms() -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "Rooms"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	for room: int in range(RoomCatalog.Room.KITCHEN, RoomCatalog.COUNT):
		var card: VBoxContainer = VBoxContainer.new()
		card.add_theme_constant_override("separation", 2)
		row.add_child(card)
		var viewport: RoomPicture = RoomPicture.create(room)
		card.add_child(viewport)
		var picture: TextureRect = TextureRect.new()
		picture.texture = viewport.get_texture()
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.custom_minimum_size = ROOM_PICTURE
		card.add_child(picture)
		var title: Label = Label.new()
		title.theme_type_variation = &"SmallBoldLabel"
		title.text = RoomCatalog.name_key(room)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(title)
	return row


func room_count() -> int:
	var row: Node = find_child("Rooms", true, false)
	return row.get_child_count() if row != null else 0


func buy_button() -> Button:
	return _buy


## The line over the buttons: the terms, or what the store answered.
func note_text() -> String:
	return _note.text


func restore_button() -> Button:
	return _restore


func _sells_unlock() -> bool:
	var entitlements: Entitlements = Platform.entitlements
	return (
		entitlements.model() == Entitlements.Model.FREE_WITH_UNLOCK and not entitlements.is_demo()
	)


func _on_buy() -> void:
	if _sells_unlock():
		_set_busy(true)
		Platform.entitlements.purchase_full_game()
	elif not StoreLink.open(Platform.backend):
		_say("UPSELL_WISHLIST_TOAST")


func _on_restore() -> void:
	_set_busy(true)
	Platform.entitlements.restore_purchases()


## The price comes from the store, in the player's currency.
func _on_products(products: Array[StoreProduct]) -> void:
	for product: StoreProduct in products:
		if product.id == GameConfig.FULL_UNLOCK_PRODUCT and not product.price_text.is_empty():
			_buy.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			_buy.text = "%s - %s" % [tr("UPSELL_BUY"), product.price_text]


func _on_purchase_finished(_product_id: String, success: bool) -> void:
	_set_busy(false)
	if not success:
		_say("UPSELL_FAILED")


func _on_purchase_pending(_product_id: String) -> void:
	_set_busy(false)
	_say("UPSELL_PENDING")


func _on_restore_finished(reached: bool) -> void:
	_set_busy(false)
	if not Platform.entitlements.is_full_game():
		_say("UPSELL_NOTHING" if reached else "UPSELL_NO_STORE")


## The answer of the store stands over the button that asked, not over the title of the page.
func _say(key: String) -> void:
	_note.text = key
	_note.add_theme_color_override("font_color", Palette.ACCENT)


## While the store works the buttons cannot start a second order.
func _set_busy(busy: bool) -> void:
	_buy.disabled = busy
	_restore.disabled = busy


func _on_entitlements_changed() -> void:
	if Platform.entitlements.is_full_game():
		Events.toast_requested.emit("UPSELL_THANKS")
		close()
