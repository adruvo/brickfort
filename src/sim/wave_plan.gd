class_name WavePlan
extends RefCounted
## Which bugs come in which wave of a run and how strong they are: the normal run of a room
## with its ladder step, the endless run, the weekly twists or the one wave of a puzzle.
## TdSim and the HUD ask the plan and never the tables.

const GUEST_BOUNTY: int = 20

var room: int = RoomCatalog.Room.BEDROOM
var rung: int = 0:
	set(value):
		rung = value
		_rules = null
var endless: bool = false:
	set(value):
		endless = value
		_rules = null
## TwistCatalog.Twist of a weekly run.
var twists: Array[int] = []:
	set(value):
		twists = value
		_rules = null
## Gifts of Teddy's parcel in this run (HelpParcel).
var gifts: int = 0:
	set(value):
		gifts = value
		_rules = null
## KeepsakeCatalog.Keepsake that was taken along. The sim says it (RunSetup).
var keepsake: int = KeepsakeCatalog.NONE:
	set(value):
		keepsake = value
		_rules = null
## How soft a goal comes that was lost twice (SoftCatalog), 0 for the usual one.
var soft: int = 0:
	set(value):
		soft = value
		_rules = null
## WhimCatalog.Whim of this run, one or two after the ending.
var whims: Array[int] = []:
	set(value):
		whims = value
		_rules = null
## The wave the last of them wakes before, 1 when all are awake from the start.
var wakes: int = 1:
	set(value):
		wakes = value
		_rules = null
## The wave it is, for the whims (TdWhims.lay).
var now: int = 1:
	set(value):
		now = value
		_rules = null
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
var deed: int = DeedCatalog.NONE:
	set(value):
		deed = value
		_rules = null
var deed_lost: int = 0
## After the ending: how many of the late bugs have arrived (LateCatalog), and whether the second
## boss closes the room.
var late: int = 0
var second: bool = false
## Toys the bugs know: they bounce off a bottle cap (NightPlan).
var known: Array[int] = []

var _rules: RunRules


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
			SimJson.int_of(night.get("seed")),
			number,
			SimJson.int_of(night.get("leg")),
			clampi(SimJson.int_of(data.get("soft")), 0, SoftCatalog.MOST)
		)
	plan.load_dict(data)
	return plan


## Everything that bends this run before the first sticker, as lists of the same rules.
func rule_lists() -> Array[Array]:
	var lists: Array[Array] = [HelpParcel.rules(gifts), KeepsakeCatalog.rules(keepsake)]
	lists.append(DeedCatalog.rules(deed))
	lists.append(SoftCatalog.rules(soft))
	lists.append(WhimCatalog.rules(TdWhims.awake(self)))
	if not endless:
		lists.append(LadderCatalog.rules(rung, room))
		for twist: int in twists:
			lists.append(TwistCatalog.rules(twist))
	return lists


func rules() -> RunRules:
	if _rules == null:
		_rules = RunRules.new()
		for list: Array in rule_lists():
			_rules.add(list)
	return _rules


func is_puzzle() -> bool:
	return not puzzle_groups.is_empty()


## The wave that wins the run, 0 when it never ends.
func last_wave() -> int:
	if is_puzzle():
		return 1
	return 0 if endless else WaveTable.COUNT


## What the bugs of a wave carry: Vector2i(LuggageCatalog.Item, how many). A puzzle box, the endless
## run and the ladder from its third step on have no luggage: extra coins and bricks would make the
## steps easier that others already climbed.
func luggage(wave: int) -> Array[Vector2i]:
	if is_puzzle() or endless or rules().on(Rule.Kind.NO_WARM_UP):
		return []
	return LuggageCatalog.of(room, wave)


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
	var full: bool = rules().on(Rule.Kind.NO_WARM_UP)
	return WaveTable.hp_scale(wave, room, full) * rules().of(Rule.Kind.BUG_HP)


func speed_scale(wave: int) -> float:
	if endless:
		return EndlessTable.speed_scale(wave)
	return rules().of(Rule.Kind.BUG_SPEED)


## How well slows, stuns, pushes and the big fist work, 1 = fully.
func grip(wave: int) -> float:
	return EndlessTable.grip(wave) if endless else 1.0


## Every how many bugs a champion comes, 0 for never.
func champion_every() -> int:
	return rules().number(Rule.Kind.CHAMPION_EVERY)


func clear_bonus(wave: int) -> float:
	var usual: int = EndlessTable.clear_bonus(wave) if endless else WaveTable.clear_bonus(wave)
	return float(usual) * rules().of(Rule.Kind.WAVE_COINS)


## A bug pays this many times its coins.
func bounty_mult() -> int:
	return rules().number(Rule.Kind.BUG_COINS)


## A boss that visits early pays little: it comes to hurt, not to help.
func boss_bounty(wave: int) -> int:
	var full: int = EnemyCatalog.BOUNTY[WaveTable.boss_of(room, second)]
	return full if endless or wave >= WaveTable.COUNT else GUEST_BOUNTY


## A boss that visits before the last wave is weaker.
func boss_is_guest(wave: int) -> bool:
	return not endless and wave < WaveTable.COUNT


func gives_sticker(wave: int) -> bool:
	if endless:
		return wave % EndlessTable.STICKER_EVERY == 0
	var often: int = rules().number(Rule.Kind.STICKER_EVERY)
	if often > 0:
		return wave % often == 0 and wave < WaveTable.COUNT
	return (
		WaveTable.gives_sticker(wave)
		and wave <= rules().at_most(Rule.Kind.LAST_STICKER, WaveTable.COUNT)
	)


## Bricks to place in the build phase after a cleared wave.
func bricks_after(wave: int) -> int:
	var usual: int = EndlessTable.bricks_after(wave) if endless else 1
	return usual + rules().number(Rule.Kind.WAVE_BRICKS)


func start_coins() -> int:
	var usual: int = EndlessTable.START_COINS if endless else TdSim.START_COINS
	return usual + rules().number(Rule.Kind.COINS)


func start_lives() -> int:
	var lives: int = TdSim.START_LIVES + rules().number(Rule.Kind.LIVES)
	return rules().at_most(Rule.Kind.MOST_LIVES, lives) + SoftCatalog.hearts(soft)


func start_bricks() -> int:
	var usual: int = EndlessTable.START_BRICK_PICKS if endless else TdSim.START_BRICK_PICKS
	return usual + rules().number(Rule.Kind.BRICKS)


## Does the run begin with a sticker?
func starts_with_sticker() -> bool:
	return endless or rules().on(Rule.Kind.STICKER_FIRST)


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
		"soft": soft,
		"moving": moving,
		"drains": drains,
		"deed": DeedCatalog.IDS[deed] if DeedCatalog.is_valid(deed) else "",
		"deed_lost": deed_lost,
		"late": late,
		"whims": whims.duplicate(),
		"wakes": wakes,
		"second": second,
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
	late = clampi(SimJson.int_of(data.get("late")), 0, LateCatalog.COUNT)
	whims = _whims_of(SimJson.int_list(data.get("whims"), 0, WhimCatalog.COUNT - 1))
	wakes = clampi(SimJson.int_of(data.get("wakes")), 1, WaveTable.COUNT)
	second = is_same(data.get("second"), true)
	soft = clampi(SimJson.int_of(data.get("soft")), 0, SoftCatalog.MOST)
	gifts = clampi(SimJson.int_of(data.get("gifts")), 0, HelpParcel.MAX)
	twists = SimJson.int_list(data.get("twists"), 0, TwistCatalog.COUNT - 1)


## Whims out of a save that this room can have.
func _whims_of(saved: Array[int]) -> Array[int]:
	var fitting: Array[int] = []
	for whim: int in saved.slice(0, WhimCatalog.TOGETHER):
		if WhimCatalog.fits(room, whim) and not fitting.has(whim):
			fitting.append(whim)
	return fitting


## The row of the table for a wave.
func _row(wave: int) -> Array:
	if endless:
		return EndlessTable.groups(wave, room)
	var row: Array = WaveTable.row(wave, room, rules().on(Rule.Kind.NO_WARM_UP))
	return WaveTable.with_second_boss(row, room) if second and wave == WaveTable.COUNT else row


func _groups(wave: int) -> Array:
	var base: Array = _row(wave)
	var played: WaveCard = evening.card(wave)
	if played != null:
		base = played.groups(base, rules().on(Rule.Kind.NO_WARM_UP))
	if endless:
		return base
	if played == null or played.may_split():
		base = _with_rules(base, wave)
	var many: float = rules().of(Rule.Kind.BUG_COUNT)
	return base if many == 1.0 else WaveTable.scaled(base, many)


## The rules that change from where they come and who comes as well.
func _with_rules(base: Array, wave: int) -> Array:
	if base.is_empty():
		return base
	var both: int = rules().number(Rule.Kind.OPEN_DOORS_FROM)
	var result: Array = WaveTable.through_both_doors(base) if both > 0 and wave >= both else base
	if wave == rules().number(Rule.Kind.BOSS_IN_WAVE):
		result = result + [[WaveTable.boss_of(room, second), 1, 1.0, 5.0, 0]]
	if wave == WaveTable.COUNT and rules().on(Rule.Kind.TWO_BOSSES):
		result = result + [[WaveTable.boss_of(room, second), 1, 1.0, 8.0, 1]]
	return result
