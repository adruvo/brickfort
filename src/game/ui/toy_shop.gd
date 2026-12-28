class_name ToyShop
extends GridContainer
## The niches of the toys on sale: how many stand in a row, how high they are and what they give up
## when bricks, bugs and stickers need the room.

signal toy_pressed(toy: int)
## A niche under the pointer or in focus, -1 when it is left again.
signal peeked(toy: int, by_keys: bool)

const GAP: float = 10.0
## Tile heights by the number of rows, never under the 44 pixels of a finger on a phone. Up to FEW
## toys have wide niches with their names, more of them glass cases (ToyButton.plain).
const TILE_PORTRAIT: Array[float] = [0.0, 150.0, 122.0, 122.0]
## More than FEW toys in portrait: two rows of glass cases, narrow and high, so the toys are large.
const CASE_PORTRAIT: float = 192.0
const TILE_LANDSCAPE: Array[float] = [0.0, 140.0, 126.0, 132.0]
## The kit of six in portrait: one row of cases, as high as the row it saves allows.
const CASE_KIT: float = 236.0
const FEW: int = 8
const FEW_LANDSCAPE: int = 6
## How much a tile beside the rug may grow into free room, by the number of rows.
const TILE_GROWTH: Array[float] = [0.0, 110.0, 80.0, 18.0]
const TILE_LEAST: float = 106.0
## The tray beside the rug of a phone is wider (GameHud.tray_wide), its tiles as high as a finger.
const TILE_LEAST_WIDE: float = 122.0
## 16:10 screens have this much more to share than 16:9.
const TALLEST: float = 1200.0

var buttons: Array[ToyButton] = []
var rows: int = 1
## The toys of a puzzle box stand in one row beside the rug.
var boxed: bool = false

var _shown: int = -1
var _high: float = 0.0
## The height of a tile when the tray has room enough.
var _wanted: float = 0.0
var _portrait: bool = true


func setup(icons: ToyIcons) -> void:
	name = "Shop"
	columns = 4
	add_theme_constant_override("h_separation", 8)
	add_theme_constant_override("v_separation", int(GAP))
	for toy: int in ToyCatalog.COUNT:
		var button: ToyButton = ToyButton.new()
		button.setup(toy, icons.texture(toy))
		button.pressed.connect(toy_pressed.emit.bind(toy))
		button.mouse_entered.connect(_peek.bind(toy, true))
		button.focus_entered.connect(_on_focused.bind(toy))
		for sent: Signal in [button.mouse_exited, button.focus_exited]:
			sent.connect(_peek.bind(toy, false))
		add_child(button)
		buttons.append(button)


func furnish(look: TrayLook) -> void:
	for button: ToyButton in buttons:
		button.look = look
		button.queue_redraw()


func turn(portrait: bool) -> void:
	_portrait = portrait
	_shown = -1


## Prices and light of the niches. armed: the toy in the hand, -1 without one.
func refresh(sim: TdSim, armed: int) -> void:
	var count: int = 0
	var missing: int = TdCounsel.missing(sim)
	for button: ToyButton in buttons:
		button.wanted = button.toy == missing
		var locked: bool = not sim.setup.allows_toy(button.toy)
		var left: int = sim.toys_left(button.toy)
		var price: int = sim.toy_price(button.toy)
		button.gift = left > 0 and not sim.plan.is_puzzle()
		button.refresh(price, sim.can_afford(button.toy), locked, armed == button.toy, left)
		button.visible = not locked
		button.known = BuildTips.seen(known_hint(button.toy))
		button.disabled = locked or sim.is_over()
		count += int(not locked)
	fit(count)


## The mark in the save that a toy was built once.
static func known_hint(toy: int) -> String:
	return "built_%s" % ToyCatalog.IDS[toy]


## A toy was built: nobody has to be told again how that works or what this one is called.
static func remember(toy: int) -> void:
	BuildTips.mark("toy")
	BuildTips.mark(known_hint(toy))


## Columns and tile height, so that few toys are big and many still fit.
func fit(count: int) -> void:
	if count == _shown:
		return
	_shown = count
	columns = 3
	if _portrait:
		columns = clampi(count, 3, 5)
		if count > 5:
			columns = 4 if count <= FEW else ceili(float(count) / 2.0)
		if count == KitCatalog.SIZE:
			columns = count
	elif count > FEW_LANDSCAPE:
		columns = 4 if count <= FEW else 5
	elif boxed:
		# The task of the box, the hint and the bricks need the room of a second row.
		columns = clampi(count, 3, 5)
	for button: ToyButton in buttons:
		button.plain = count > FEW or (_portrait and count == KitCatalog.SIZE)
	rows = maxi(ceili(float(count) / float(columns)), 1)
	if _portrait:
		_high = TILE_PORTRAIT[mini(rows, TILE_PORTRAIT.size() - 1)]
		if count > FEW:
			_high = CASE_PORTRAIT
		elif count == KitCatalog.SIZE:
			_high = CASE_KIT
	else:
		_high = TILE_LANDSCAPE[mini(rows, TILE_LANDSCAPE.size() - 1)]
		_high += clampf(get_viewport_rect().size.y - 1080.0, 0.0, TALLEST - 1080.0) / 10.0
	_wanted = _high
	_set_high(_high)


## The tray is as wide as that of a phone on its side (GameHud.tray_wide).
func _is_wide() -> bool:
	return get_viewport_rect().size.x - GameHud.ROOM_LEAST > GameHud.TRAY_WIDTH


## The height all rows take without growing.
func least_height() -> float:
	return _high * float(rows) + GAP * float(rows - 1)


## The height all rows would like to have, and how much of it they can give up (squeeze()).
func wanted_height() -> float:
	return _wanted * float(rows) + GAP * float(rows - 1)


func slack() -> float:
	return maxf(_wanted - _least(), 0.0) * float(rows) if rows > 2 and not _portrait else 0.0


func _least() -> float:
	return TILE_LEAST_WIDE if _is_wide() else TILE_LEAST


## The tiles take of the free height what they can use: beside the rug the tray is as high as the
## screen, in portrait the bricks leave a gap once one is placed. free is with the tiles.
func grow(free: float) -> void:
	var most: float = TILE_GROWTH[mini(rows, TILE_GROWTH.size() - 1)]
	var extra: float = clampf(floorf((free - least_height()) / float(rows)), 0.0, most)
	_wanted = _high + extra
	if _portrait or rows < 3:
		_set_high(_wanted)


## Bricks, rows of toys, the bugs and stickers together can be higher than a 16:9 screen: the tiles
## give up a little, or the start button would hang over the edge. over: how much the tray is
## too high now (negative: free).
func squeeze(over: float) -> void:
	if _portrait or rows < 3:
		return
	var now: float = buttons[0].custom_minimum_size.y
	# What the tiles want without a squeeze.
	over += (_wanted - now) * float(rows)
	var less: float = maxf(ceilf(over / float(rows)), 0.0)
	var high: float = maxf(_wanted - less, _least())
	if not is_equal_approx(high, now):
		_set_high(high)


func _set_high(high: float) -> void:
	for button: ToyButton in buttons:
		button.custom_minimum_size.y = high


## The game also moves the focus by itself, then nobody asked for the words.
func _on_focused(toy: int) -> void:
	for action: StringName in [&"ui_left", &"ui_right", &"ui_up", &"ui_down"]:
		if Input.is_action_pressed(action):
			peeked.emit(toy, true)


func _peek(toy: int, on: bool) -> void:
	peeked.emit(toy if on else -1, false)
