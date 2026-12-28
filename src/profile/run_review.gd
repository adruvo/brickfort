class_name RunReview
extends RefCounted
## Why a run was lost: which bugs got through, what the toy floor looked like, and the one
## thing that is worth trying next. The results screen shows it after a lost run.

enum Reason {
	BOSS,
	FLYERS,
	ARMOR,
	SHORT_PATH,
	SPARE_COINS,
	FEW_UPGRADES,
	FAST,
	SWARM,
	AHEAD,
}

## A walk this long is fine for the first waves, and every wave asks for a bit more.
const WALK_BASE: float = 20.0
const WALK_PER_WAVE: float = 1.2
## Coins left over that would have paid for a toy with its first upgrade.
const SPARE: int = 180
## Upgrades per toy under which the floor is full of beginners, from this wave on.
const UPGRADES_PER_TOY: float = 0.45
const UPGRADES_FROM: int = 8
## Share of the lost lives that makes a group of bugs the culprit.
const CULPRIT: float = 0.4
const KINDS_SHOWN: int = 3

var reason: Reason = Reason.SWARM
var walk: int = 0
var coins: int = 0
## The boss that got through, -1 for none, and how many of its moments nobody used (TdMoments).
var boss: int = -1
var missed: int = 0
## The bugs that got through, the costliest first: kind and how many.
var leaks: Array[Vector2i] = []


static func of(sim: TdSim) -> RunReview:
	var review: RunReview = RunReview.new()
	review.walk = sim.path_now()
	review.coins = sim.coins
	var lost: float = 0.0
	var flying: float = 0.0
	var hard: float = 0.0
	var fast: float = 0.0
	var ahead: float = 0.0
	for kind: int in EnemyCatalog.COUNT:
		var count: int = sim.enemies.leaked[kind]
		if count == 0:
			continue
		review.leaks.append(Vector2i(kind, count))
		var lives: float = float(count * EnemyCatalog.LIVES[kind])
		lost += lives
		flying += lives if EnemyCatalog.FLYING[kind] else 0.0
		hard += lives if EnemyCatalog.ARMOR[kind] > 0.0 or EnemyCatalog.SHELL[kind] > 0 else 0.0
		fast += lives if EnemyCatalog.SPEED[kind] >= 1.4 else 0.0
		ahead += lives if EnemyCatalog.AHEAD.has(kind) else 0.0
		if EnemyCatalog.is_boss(kind):
			review.boss = kind
			review.missed = sim.enemies.moments.missed[kind]
	review.leaks.sort_custom(_costlier)
	var upgrades: int = 0
	for tower: TdTower in sim.combat.towers:
		upgrades += tower.level
	var few: bool = float(upgrades) < float(sim.combat.towers.size()) * UPGRADES_PER_TOY
	var needed: float = (WALK_BASE + WALK_PER_WAVE * float(sim.wave)) * RoomCatalog.WALK[sim.room]
	var share: float = maxf(lost, 1.0) * CULPRIT
	if review.boss >= 0:
		review.reason = Reason.BOSS
	elif ahead >= share:
		review.reason = Reason.AHEAD
	elif flying >= share:
		review.reason = Reason.FLYERS
	elif sim.coins >= SPARE:
		review.reason = Reason.SPARE_COINS
	elif float(review.walk) < needed:
		review.reason = Reason.SHORT_PATH
	elif few and sim.wave >= UPGRADES_FROM:
		review.reason = Reason.FEW_UPGRADES
	elif hard >= share:
		review.reason = Reason.ARMOR
	elif fast >= share:
		review.reason = Reason.FAST
	return review


## The advice for the next run.
func text_key() -> String:
	var key: String = "REVIEW_%s" % str(Reason.keys()[reason])
	var asked: bool = missed > 0 or boss == EnemyCatalog.Kind.CENTIPEDE
	if reason == Reason.BOSS and asked:
		return "%s_%s" % [key, EnemyCatalog.IDS[boss].to_upper()]
	return key


func advice(translate: Callable) -> String:
	var line: String = translate.call(text_key())
	return line.format({"walk": walk, "coins": coins, "times": missed})


## "Got through: 5x Wasp, 2x Beetle", "" when nothing did.
func leak_line(translate: Callable) -> String:
	if leaks.is_empty():
		return ""
	var parts: PackedStringArray = PackedStringArray()
	for leak: Vector2i in leaks.slice(0, KINDS_SHOWN):
		var bug: String = translate.call("BUG_%s" % EnemyCatalog.IDS[leak.x].to_upper())
		parts.append("%dx %s" % [leak.y, bug])
	var line: String = translate.call("REVIEW_LEAKS")
	return line.format({"bugs": ", ".join(parts)})


static func _costlier(a: Vector2i, b: Vector2i) -> bool:
	return a.y * EnemyCatalog.LIVES[a.x] > b.y * EnemyCatalog.LIVES[b.x]
