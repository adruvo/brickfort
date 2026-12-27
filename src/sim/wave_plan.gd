class_name WavePlan
extends RefCounted
## Which bugs come in which wave of a run and how strong they are: the normal run of a room
## with its ladder step, the endless run, the weekly twists or the one wave of a puzzle.
## TdSim and the HUD ask the plan and never the tables.

const GUEST_BOUNTY: int = 20

var room: int = RoomCatalog.Room.BEDROOM
var rung: int = 0
var endless: bool = false
## TwistCatalog.Twist of a weekly run.
var twists: Array[int] = []
## Gifts of Teddy's parcel in this run (HelpParcel).
var gifts: int = 0
## The wave of a puzzle box, empty for every other run.
var puzzle_groups: Array = []
var puzzle_hp: float = 1.0
## The cards of this run. An empty one leaves the table as it stands.
var evening: Evening = Evening.new()
## Bricks can be lifted, worms come and the room moves. Off in runs saved before all that.
var moving: bool = true
## Drains of the bathroom that take turns.
var drains: int = MoveCatalog.DRAINS
## DeedCatalog.Deed of this run, NONE for none, and the wave whose start broke it, 0 while it holds.
var deed: int = DeedCatalog.NONE
var deed_lost: int = 0
## Toys the bugs know: they bounce off a bottle cap (NightPlan).
var known: Array[int] = []


static func create(plan_room: int, plan_rung: int) -> WavePlan:
	var plan: WavePlan = WavePlan.new()
	plan.room = plan_room
	plan.rung = plan_rung
	return plan


## The plan of a saved run.
static func restore(plan_room: int, plan_rung: int, data: Dictionary) -> WavePlan:
	var plan: WavePlan = WavePlan.create(plan_room, plan_rung)
	var night: Dictionary = SimJson.dict_of(data.get("night"))
	if not night.is_empty():
		var number: int = SimJson.int_of(night.get("number"))
		plan = NightPlan.of(
			SimJson.int_of(night.get("seed")), number, SimJson.int_of(night.get("leg"))
		)
	plan.load_dict(data)
	return plan


func has(twist: TwistCatalog.Twist) -> bool:
	return twists.has(twist)


func has_gift(gift: HelpParcel.Gift) -> bool:
	return HelpParcel.has(gifts, gift)


func is_puzzle() -> bool:
	return not puzzle_groups.is_empty()


## The wave that wins the run, 0 when it never ends.
func last_wave() -> int:
	if is_puzzle():
		return 1
	return 0 if endless else WaveTable.COUNT


## What the bugs of a wave carry: Vector2i(LuggageCatalog.Item, how many).
func luggage(wave: int) -> Array[Vector2i]:
	return LuggageCatalog.of_plan(self, wave)


func groups(wave: int) -> Array:
	if is_puzzle():
		return puzzle_groups if wave == 1 else []
	return _groups(wave) + TdMoves.worm_groups(self, wave)


## The wave of a normal run that this one stands for.
func table_wave(wave: int) -> int:
	return wave


func summary(wave: int) -> Array[Vector2i]:
	return WaveTable.summary_of(groups(wave))


func enemy_count(wave: int) -> int:
	var total: int = 0
	for entry: Vector2i in summary(wave):
		total += entry.y
	return total


func uses_entry(wave: int, entry: int) -> bool:
	for group: Array in groups(wave):
		var group_entry: int = group[4]
		if group_entry == entry:
			return true
	return false


## The kind of bug that is met for the first time in this wave, -1 when there is none.
func new_kind(wave: int) -> int:
	for entry: Vector2i in summary(wave):
		var known: bool = false
		for earlier: int in range(1, wave):
			for old: Vector2i in summary(earlier):
				known = known or old.x == entry.x
		if not known:
			return entry.x
	return -1


func hp_scale(wave: int) -> float:
	if is_puzzle():
		return puzzle_hp
	if endless:
		return EndlessTable.hp_scale(wave, room)
	var scale: float = WaveTable.hp_scale(wave, room, rung) * LadderCatalog.hp_mult(rung, room)
	if has(TwistCatalog.Twist.SWARM):
		scale *= TwistCatalog.SWARM_HP
	if has(TwistCatalog.Twist.GIANTS):
		scale *= TwistCatalog.GIANTS_HP
	return scale


func speed_scale(wave: int) -> float:
	if endless:
		return EndlessTable.speed_scale(wave)
	var scale: float = 1.0
	if rung >= LadderCatalog.Step.HURRY:
		scale *= LadderCatalog.HURRY_SPEED
	if has(TwistCatalog.Twist.RUSH):
		scale *= TwistCatalog.RUSH_SPEED
	return scale


## How well slows, stuns, pushes and the big fist work, 1 = fully.
func grip(wave: int) -> float:
	return EndlessTable.grip(wave) if endless else 1.0


## Every how many bugs a champion comes, 0 for never.
func champion_every() -> int:
	if has(TwistCatalog.Twist.CHAMPIONS):
		return TwistCatalog.CHAMPION_EVERY
	return LadderCatalog.CHAMPION_EVERY if rung >= LadderCatalog.Step.CHAMPIONS else 0


func clear_bonus(wave: int) -> float:
	if endless:
		return float(EndlessTable.clear_bonus(wave))
	var bonus: float = float(WaveTable.clear_bonus(wave))
	if rung >= LadderCatalog.Step.THRIFT:
		bonus *= LadderCatalog.THRIFT_BONUS
	if has(TwistCatalog.Twist.THRIFT):
		bonus *= TwistCatalog.THRIFT_BONUS
	return bonus


## A bug pays this many times its coins: half as many giants pay the same together.
func bounty_mult() -> int:
	return 2 if has(TwistCatalog.Twist.GIANTS) else 1


## A boss that visits early pays little: it comes to hurt, not to help.
func boss_bounty(wave: int) -> int:
	var full: int = EnemyCatalog.BOUNTY[WaveTable.boss_of(room)]
	return full if endless or wave >= WaveTable.COUNT else GUEST_BOUNTY


## A boss that visits before the last wave is weaker.
func boss_is_guest(wave: int) -> bool:
	return not endless and wave < WaveTable.COUNT


func gives_sticker(wave: int) -> bool:
	if endless:
		return wave % EndlessTable.STICKER_EVERY == 0
	if has(TwistCatalog.Twist.STICKERS):
		return wave % 2 == 0 and wave < WaveTable.COUNT
	if rung >= LadderCatalog.Step.SHORT_OFFER and wave > LadderCatalog.SHORT_OFFER_LAST_STICKER:
		return false
	return WaveTable.gives_sticker(wave)


## Bricks to place in the build phase after a cleared wave.
func bricks_after(wave: int) -> int:
	if endless:
		return EndlessTable.bricks_after(wave)
	return TwistCatalog.BRICK_RAIN_PICKS if has(TwistCatalog.Twist.BRICK_RAIN) else 1


func start_coins() -> int:
	if endless:
		return EndlessTable.START_COINS
	if has(TwistCatalog.Twist.RICH):
		return TwistCatalog.RICH_COINS
	return TdSim.START_COINS + (HelpParcel.COINS if has_gift(HelpParcel.Gift.COINS) else 0)


func start_lives() -> int:
	if has(TwistCatalog.Twist.GLASS):
		return TwistCatalog.GLASS_LIVES
	if not endless and rung >= LadderCatalog.Step.FRAGILE:
		return LadderCatalog.FRAGILE_LIVES
	return TdSim.START_LIVES + (HelpParcel.LIVES if has_gift(HelpParcel.Gift.LIVES) else 0)


func start_bricks() -> int:
	if endless:
		return EndlessTable.START_BRICK_PICKS
	return TdSim.START_BRICK_PICKS + (HelpParcel.BRICKS if has_gift(HelpParcel.Gift.BRICK) else 0)


## Does the run begin with a sticker?
func starts_with_sticker() -> bool:
	return endless or has_gift(HelpParcel.Gift.STICKER)


func belts_turned(wave: int) -> bool:
	return EndlessTable.belts_turned(wave) if endless else RoomCatalog.belts_turned(wave)


## How many times the wagon with the toy box rolled on before this wave.
func box_moves(wave: int) -> int:
	return 0 if is_puzzle() else RoomCatalog.box_moves(wave)


## Does a bug of this wave walk to the next stop of the toy box?
func somebody_walks_ahead(wave: int) -> bool:
	for group: Array in groups(wave):
		if EnemyCatalog.AHEAD.has(group[0]):
			return true
	return false


func to_dict() -> Dictionary:
	return {
		"endless": endless,
		"twists": twists.duplicate(),
		"gifts": gifts,
		"moving": moving,
		"drains": drains,
		"deed": DeedCatalog.IDS[deed] if DeedCatalog.is_valid(deed) else "",
		"deed_lost": deed_lost,
	}


func load_dict(data: Dictionary) -> void:
	endless = is_same(data.get("endless"), true)
	moving = is_same(data.get("moving"), true)
	drains = MoveCatalog.DRAINS_BEFORE
	if SimJson.int_of(data.get("drains")) == MoveCatalog.DRAINS:
		drains = MoveCatalog.DRAINS
	deed = DeedCatalog.deed_of(str(data.get("deed", "")))
	if DeedCatalog.is_valid(deed) and DeedCatalog.room_of(deed) != room:
		deed = DeedCatalog.NONE
	deed_lost = maxi(SimJson.int_of(data.get("deed_lost")), 0)
	gifts = clampi(SimJson.int_of(data.get("gifts")), 0, HelpParcel.MAX)
	twists = SimJson.int_list(data.get("twists"), 0, TwistCatalog.COUNT - 1)


## The row of the table for a wave.
func _row(wave: int) -> Array:
	if endless:
		return EndlessTable.groups(wave, room)
	return WaveTable.row(wave, room, rung)


func _groups(wave: int) -> Array:
	var base: Array = _row(wave)
	var played: WaveCard = evening.card(wave)
	if played != null:
		base = played.groups(base, rung)
	if endless:
		return base
	if played == null or played.may_split():
		base = WaveTable.with_steps(base, wave, room, rung)
	if has(TwistCatalog.Twist.SWARM):
		return WaveTable.scaled(base, TwistCatalog.SWARM_COUNT)
	if has(TwistCatalog.Twist.GIANTS):
		return WaveTable.scaled(base, TwistCatalog.GIANTS_COUNT)
	return base
