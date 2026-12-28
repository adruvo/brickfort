class_name NightStairsScreen
extends MenuPage
## The stairs between two rooms of a long night, before the suitcase is packed: what the bugs know
## now, two doors and two things to take along (docs/night.md).

signal chosen(door: int, thing: int)

var doors: Array[StairsChoice] = []
var things: Array[StairsChoice] = []
var door: int = 0
var thing: int = 0

var _sim: TdSim
var _icons: ToyIcons
var _offer: Array[int] = []
var _rows: Array[GridContainer] = []


static func create(sim: TdSim, icons: ToyIcons) -> NightStairsScreen:
	var page: NightStairsScreen = NightStairsScreen.new()
	page._sim = sim
	page._icons = icons
	page._offer = NightRun.things(sim)
	return page


func _ready() -> void:
	build("NightStairsScreen", "NIGHT_STAIRS_TITLE", PageHead.PURPLE)
	var plan: NightPlan = NightRun.plan_of(_sim)
	add_count("%d/%d" % [plan.leg + 1, plan.rooms()])
	_show_known()
	var behind: Array[int] = NightRun.doors(_sim)
	body.add_child(label("NIGHT_STAIRS_DOOR" if behind.size() > 1 else "NIGHT_STAIRS_ONE", &""))
	var door_row: GridContainer = _row()
	for index: int in behind.size():
		doors.append(_door(index))
		doors[index].name = "Door%d" % index
		doors[index].pressed.connect(_pick.bind(index, -1))
		door_row.add_child(doors[index])
	body.add_child(label("NIGHT_STAIRS_THING", &""))
	var thing_row: GridContainer = _row()
	for index: int in _offer.size():
		things.append(_thing(_offer[index]))
		things[index].name = "Thing%d" % index
		things[index].pressed.connect(_pick.bind(-1, index))
		thing_row.add_child(things[index])
	back_button.text = "NIGHT_STAIRS_GO"
	back_button.theme_type_variation = &"PrimaryButton"
	closed.connect(func() -> void: chosen.emit(door, _offer[thing]))
	_refresh()
	relayout()
	UiOverlay.focus(things[0])


func layout(portrait: bool, full: Vector2) -> void:
	for row: GridContainer in _rows:
		row.columns = 1 if portrait else 2
	set_page_width(minf(full.x - 80.0, 940.0 if portrait else 1720.0))


func _row() -> GridContainer:
	var row: GridContainer = GridContainer.new()
	row.add_theme_constant_override("h_separation", 16)
	row.add_theme_constant_override("v_separation", 12)
	body.add_child(row)
	_rows.append(row)
	return row


## The toys they know, a cap, and what helps against it.
func _show_known() -> void:
	var known: Array[int] = NightRun.known_next(_sim)
	if known.is_empty():
		return
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override("separation", 14)
	body.add_child(line)
	var names: PackedStringArray = PackedStringArray()
	var pictures: Array[Texture2D] = []
	for toy: int in known:
		names.append(tr(ToyCatalog.name_key(toy)))
		pictures.append(_icons.texture(toy))
	pictures.append(_icons.luggage_texture(LuggageCatalog.Item.CAP))
	for picture: Texture2D in pictures:
		var shown: TextureRect = TextureRect.new()
		shown.texture = picture
		shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		shown.custom_minimum_size = Vector2(92.0, 92.0)
		line.add_child(shown)
	var text: String = tr("NIGHT_STAIRS_KNOWN").format({"toys": " + ".join(names)})
	var words: Label = label(text, &"AccentLabel", false)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(words)


func _door(index: int) -> StairsChoice:
	var next: NightPlan = NightRun.behind(_sim, index)
	var picture: RoomPicture = RoomPicture.create(next.room)
	add_child(picture)
	var lines: PackedStringArray = PackedStringArray()
	var rule: String = tr(RoomCatalog.text_key(next.room))
	# Only the last room of the night has its boss.
	lines.append(rule if next.is_last_room() else rule.get_slice(" Boss:", 0))
	lines.append_array(RunWords.rules(next.twists, tr))
	lines.append_array(RunWords.whims(next, 1, tr))
	return StairsChoice.create(picture.get_texture(), tr(RoomCatalog.name_key(next.room)), lines)


func _thing(found: int) -> StairsChoice:
	var toy: int = NightRun.shelf_toy(_sim)
	var values: Dictionary = {
		"toy": tr(ToyCatalog.name_key(toy)) if toy >= 0 else "",
		"count": StairsCatalog.luggage(found).y,
	}
	var picture: Texture2D
	match found:
		StairsCatalog.Thing.SHELF:
			picture = _icons.texture(toy)
		StairsCatalog.Thing.TOWER:
			var lying: LyingBrick = NightRun.best_brick(_sim)
			picture = _icons.texture(NightRun.riders(_sim, lying)[0].toy)
			var names: PackedStringArray = PackedStringArray()
			for rider: TdTower in NightRun.riders(_sim, lying):
				names.append(tr(ToyCatalog.name_key(rider.toy)))
			values["toy"] = " + ".join(names)
		StairsCatalog.Thing.DOOR:
			picture = _icons.luggage_texture(LuggageCatalog.Item.CAP)
		_:
			picture = _icons.luggage_texture(StairsCatalog.luggage(found).x)
	var title: String = tr(StairsCatalog.name_key(found)).format(values)
	var text: String = tr(StairsCatalog.text_key(found)).format(values)
	return StairsChoice.create(picture, title, PackedStringArray([text]), true)


func _pick(at_door: int, at_thing: int) -> void:
	door = at_door if at_door >= 0 else door
	thing = at_thing if at_thing >= 0 else thing
	GameSfx.play(&"brick_pick")
	_refresh()


func _refresh() -> void:
	for index: int in doors.size():
		doors[index].chosen = index == door
	for index: int in things.size():
		things[index].chosen = index == thing
