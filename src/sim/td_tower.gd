class_name TdTower
extends RefCounted
## One toy standing on a brick.

var toy: int = 0
var level: int = 0
var cell: Vector2i = Vector2i.ZERO
## Ticks until the next shot.
var cooldown: int = 0
## Coins paid for it so far (purchase and upgrades).
var spent: int = 0
## Bought in the current build phase: selling gives everything back (an undo).
var fresh: bool = true
## Stands on a boost stud.
var boosted: bool = false
## Where it last shot at, for the view to turn the toy.
var aim: Vector2 = Vector2.ZERO
var shots: int = 0


func center() -> Vector2:
	return Vector2(cell) + Vector2(0.5, 0.5)


func to_dict() -> Dictionary:
	return {"toy": toy, "level": level, "x": cell.x, "y": cell.y, "spent": spent, "fresh": fresh}


static func from_dict(data: Dictionary) -> TdTower:
	var tower: TdTower = TdTower.new()
	tower.toy = SimJson.int_of(data.get("toy"), -1)
	tower.level = clampi(SimJson.int_of(data.get("level")), 0, ToyCatalog.MAX_LEVEL)
	tower.cell = Vector2i(SimJson.int_of(data.get("x"), -1), SimJson.int_of(data.get("y"), -1))
	tower.spent = maxi(SimJson.int_of(data.get("spent")), 0)
	tower.fresh = data.get("fresh") == true
	tower.aim = tower.center() + Vector2(0.0, -1.0)
	return tower
