class_name PairCatalog
extends RefCounted
## Five pairs of toys that do something together (docs/together.md). The order is save format:
## append only.

enum Pair { SPARK, TRACK, POT, WHIP, CATCH }

const COUNT: int = 5
const IDS: PackedStringArray = ["spark", "track", "pot", "whip", "catch"]
const TOYS: Array[Vector2i] = [
	Vector2i(ToyCatalog.Toy.WATER, ToyCatalog.Toy.ROBOT),
	Vector2i(ToyCatalog.Toy.PAINT, ToyCatalog.Toy.TRAIN),
	Vector2i(ToyCatalog.Toy.CLAY, ToyCatalog.Toy.LENS),
	Vector2i(ToyCatalog.Toy.TOP, ToyCatalog.Toy.MARBLE),
	Vector2i(ToyCatalog.Toy.JACK, ToyCatalog.Toy.FROG),
]

## Spark: how long water stays on a bug, how far a beam jumps, how often and what is left of it.
const WET_SECONDS: float = 3.0
const SPARK_FAR: float = 1.6
const SPARK_JUMPS: int = 6
const SPARK_KEEP: float = 0.75
## Track: how long the rails behind a painted train stay wet.
const TRACK_SECONDS: float = 4.0
## Pot: seconds of light until it is fired, seconds it closes the way, the rest before the next one
## may close it, and its shards.
const FIRE_SECONDS: float = 1.5
const POT_SECONDS: float = 5.0
const POT_REST: float = 8.0
const SHARDS_FAR: float = 1.2
const SHARDS_MULT: float = 2.5
const POT_STEP: float = 0.5
## Whip: cells a marble rolls on, how fast, how wide, its share of the damage and the rest of the top.
const WHIP_CELLS: int = 7
const WHIP_SPEED: float = 8.0
const WHIP_WIDTH: float = 0.5
const WHIP_KEEP: float = 0.8
const WHIP_REST: float = 1.0
## Catch: cells a bug has to fly before a tongue may take it.
const CATCH_AFTER: float = 2.0


static func is_valid(pair: int) -> bool:
	return pair >= 0 and pair < COUNT


static func pair_of(id: String) -> int:
	return IDS.find(id)


static func name_key(pair: int) -> String:
	return "PAIR_%s" % IDS[pair].to_upper()


static func text_key(pair: int) -> String:
	return name_key(pair) + "_TEXT"


## The toy that makes a pair of this one, -1 for none.
static func partner(toy: int) -> int:
	for pair: Vector2i in TOYS:
		if pair.x == toy:
			return pair.y
		if pair.y == toy:
			return pair.x
	return -1


## The pairs both toys of which are among these.
static func within(toys: Array[int]) -> Array[int]:
	var whole: Array[int] = []
	for pair: int in COUNT:
		if toys.has(TOYS[pair].x) and toys.has(TOYS[pair].y):
			whole.append(pair)
	return whole
