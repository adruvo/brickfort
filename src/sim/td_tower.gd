class_name TdTower
extends RefCounted
## One toy standing on a brick.

var toy: int = 0
var level: int = 0
## ToyCatalog.Branch, chosen with the first upgrade and kept for good.
var branch: int = ToyCatalog.Branch.NONE
var cell: Vector2i = Vector2i.ZERO
## Ticks until the next shot.
var cooldown: int = 0
## Coins paid for it so far (purchase and upgrades).
var spent: int = 0
## Bought in the current build phase: selling gives everything back (an undo).
var fresh: bool = true
## The level it had in the suitcase of a long night (TdSuitcase), -1 for a toy that was bought.
var packed: int = -1
## Stands on a boost stud.
var boosted: bool = false
## Where it last shot at, for the view to turn the toy.
var aim: Vector2 = Vector2.ZERO
var shots: int = 0
## Ticks until a toy a boss knocked over stands up again.
var stunned: int = 0
## It sleeps: a night moth sits on it (MothsAct).
var resting: bool = false
## It stands under water in the cellar and does not like that (TideCatalog.SWIMMERS).
var wet: bool = false
## It drowses in the moonlight or quarrels (TdWhims): it works on at WhimCatalog.SLOW_PACE.
var off: bool = false
## Frenzy of the spinning top, 0 to ToyCatalog.FRENZY_MAX. Ends with the wave.
var frenzy: float = 0.0
## Magnifying glass: the bugs in its light, the strongest ray first, and how hot it is, from 0
## to 1.
var lit: PackedInt32Array = PackedInt32Array()
var lit_born: int = -1
var heat: float = 0.0
## Waves a nesting doll stood on the rug.
var age: int = 0
## How many times it was wound tighter in an endless run (EndlessTable.TURN_POWER).
var turns: int = 0
## How many toys of its kind were joined to it in an endless run (TdJoin).
var joined: int = 0
## Row in RunStats.
var row: int = -1
## From stickers, studs, drums and neighbours; set by TdCombat.refresh().
var damage_mult: float = 1.0
var rate_mult: float = 1.0
var reach_bonus: float = 0.0
## Extra fire rate from the best drum nearby, and the RunStats row of that drum.
var hurry: float = 0.0
var drum_row: int = -1


## Does it do nothing, whoever comes?
func is_out() -> bool:
	return resting or wet


func center() -> Vector2:
	return Vector2(cell) + Vector2(0.5, 0.5)


## Column of the ToyCatalog tables.
func variant() -> int:
	return ToyCatalog.variant(level, branch)


func to_dict() -> Dictionary:
	return {
		"toy": toy,
		"level": level,
		"branch": branch,
		"x": cell.x,
		"y": cell.y,
		"spent": spent,
		"fresh": fresh,
		"packed": packed,
		"row": row,
		"age": age,
		"turns": turns,
		"joined": joined,
	}


static func from_dict(data: Dictionary) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = SimJson.int_of(data.get("toy"), -1)
	tower.level = clampi(SimJson.int_of(data.get("level")), 0, ToyCatalog.MAX_LEVEL)
	# Runs saved before the branches existed continue with the first one.
	var wanted: int = SimJson.int_of(data.get("branch"), ToyCatalog.Branch.A)
	if tower.level > 0:
		tower.branch = clampi(wanted, ToyCatalog.Branch.A, ToyCatalog.Branch.B)
	tower.row = SimJson.int_of(data.get("row"), -1)
	tower.cell = Vector2i(SimJson.int_of(data.get("x"), -1), SimJson.int_of(data.get("y"), -1))
	tower.turns = clampi(SimJson.int_of(data.get("turns")), 0, EndlessTable.MAX_TURNS)
	tower.joined = clampi(SimJson.int_of(data.get("joined")), 0, EndlessTable.MAX_JOINED)
	tower.age = maxi(SimJson.int_of(data.get("age")), 0)
	tower.spent = maxi(SimJson.int_of(data.get("spent")), 0)
	tower.fresh = is_same(data.get("fresh"), true)
	tower.packed = clampi(SimJson.int_of(data.get("packed", -1)), -1, ToyCatalog.MAX_LEVEL)
	tower.aim = tower.center() + Vector2(0.0, -1.0)
	return tower
