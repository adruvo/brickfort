class_name PuzzleCatalog
extends RefCounted
## The puzzle boxes: fifteen here, easy ones first, then the ones of LatePuzzles. Every
## box has a stored solution that wins and a naive layout that loses; puzzle_test.gd plays
## both and tries hundreds of random ones.
##
## map: 15 rows of 11 cells. a to f are glued bricks, B carries a boost pad, S a carpet.
## pieces: [shape, color, stud, stud cell]. toys and glued: [toy, column] and
## [toy, column, x, y], see ToyCatalog for the columns. groups: see WaveTable.
## bricks of a layout: [index of the piece, rotation, x, y], its toys: [toy, column, x, y].

const A: int = EnemyCatalog.Kind.ANT
const S: int = EnemyCatalog.Kind.SPIDER
const B: int = EnemyCatalog.Kind.BUNNY
const T: int = EnemyCatalog.Kind.BEETLE
const W: int = EnemyCatalog.Kind.WASP
const Q: int = EnemyCatalog.Kind.QUEEN
const R: int = EnemyCatalog.Kind.ROACH
const F: int = EnemyCatalog.Kind.FRUIT_FLY
const N: int = EnemyCatalog.Kind.SNAIL
const K: int = EnemyCatalog.Kind.ROACH_KING

const SOLDIER: int = ToyCatalog.Toy.SOLDIER
const ROBOT: int = ToyCatalog.Toy.ROBOT
const WATER: int = ToyCatalog.Toy.WATER
const PLANE: int = ToyCatalog.Toy.PLANE
const MARBLE: int = ToyCatalog.Toy.MARBLE
const TOP: int = ToyCatalog.Toy.TOP
const DRUM: int = ToyCatalog.Toy.DRUM
const JACK: int = ToyCatalog.Toy.JACK

const I4: int = BrickCatalog.Shape.I4
const O: int = BrickCatalog.Shape.O
const L: int = BrickCatalog.Shape.L
const J: int = BrickCatalog.Shape.J
const TE: int = BrickCatalog.Shape.T
const ZE: int = BrickCatalog.Shape.Z
const I3: int = BrickCatalog.Shape.I3
const CO: int = BrickCatalog.Shape.CORNER
const U: int = BrickCatalog.Shape.U

const BEDROOM: int = RoomCatalog.Room.BEDROOM
const KITCHEN: int = RoomCatalog.Room.KITCHEN
const BOOST: int = BrickCatalog.Stud.BOOST
const CARPET: int = BrickCatalog.Stud.SLOW

## The free version has the first boxes.
const FREE: int = 3

const _ROWS: Array[Dictionary] = [
	{
		"id": "long_way",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			"aaaa...aaa.",
			"...........",
			"...........",
			"...........",
			"...........",
			".dddd...ddd",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I3, 1, 0, 0], [I3, 2, 0, 0]],
		"toys": [[SOLDIER, 0], [SOLDIER, 0]],
		"groups": [[A, 12, 0.8, 0.0, 0]],
		"hp": 1.7,
		"solution_bricks": [[0, 2, 4, 4], [1, 1, 7, 6]],
		"solution_toys": [[0, 0, 9, 4], [0, 0, 8, 4]],
		"naive_bricks": [[1, 0, 3, 1], [0, 2, 5, 9]],
		"naive_toys": [[0, 0, 7, 4], [0, 0, 3, 9]],
	},
	{
		"id": "three_doors",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"cc.ccc..ccc",
			"...........",
			"...........",
			"...........",
			"f.fff..fff.",
			"...........",
			"...........",
			"...........",
			".eee..eeee.",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[O, 0, 0, 0], [O, 1, 0, 0], [I3, 3, 0, 0]],
		"toys": [[SOLDIER, 0], [SOLDIER, 0], [WATER, 0]],
		"groups": [[A, 14, 0.7, 0.0, 0], [S, 4, 1.0, 4.0, 0]],
		"hp": 1.75,
		"solution_bricks": [[0, 0, 4, 10], [1, 0, 6, 13], [2, 0, 1, 2]],
		"solution_toys": [[0, 0, 8, 11], [0, 0, 7, 11], [2, 0, 6, 11]],
		"naive_bricks": [[0, 0, 3, 13], [2, 3, 5, 11], [1, 2, 6, 1]],
		"naive_toys": [[0, 0, 3, 13], [0, 0, 3, 3], [2, 0, 4, 13]],
	},
	{
		"id": "hairpin",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			".aaaaaaaaaa",
			"...........",
			"...........",
			"bbbbbbb....",
			"...........",
			"...........",
			"....cccccca",
			"...........",
			"...........",
			"aaaaaa.....",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 4, 0, 0], [I4, 5, 0, 0], [I3, 3, 0, 0]],
		"toys": [[TOP, 0], [TOP, 0]],
		"groups": [[A, 16, 0.6, 0.0, 0]],
		"hp": 10.5,
		"solution_bricks": [[2, 0, 1, 9], [0, 0, 5, 10], [1, 0, 6, 4]],
		"solution_toys": [[5, 0, 1, 9], [5, 0, 1, 2]],
		"naive_bricks": [[0, 0, 6, 4], [2, 0, 2, 7], [1, 0, 6, 11]],
		"naive_toys": [[5, 0, 0, 11], [5, 0, 0, 5]],
	},
	{
		"id": "boost_pad",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"ccccc..cccc",
			"...........",
			"...........",
			"...........",
			"...........",
			".aaaaaaaaa.",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[TE, 1, BOOST, 3], [L, 5, 0, 0]],
		"toys": [[SOLDIER, 1]],
		"groups": [[A, 14, 0.5, 0.0, 0]],
		"hp": 2.7,
		"solution_bricks": [[1, 3, 2, 6], [0, 2, 8, 11]],
		"solution_toys": [[0, 1, 4, 7]],
		"naive_bricks": [[1, 3, 4, 0], [0, 0, 7, 10]],
		"naive_toys": [[0, 1, 8, 8]],
	},
	{
		"id": "carpet",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"ddd...ddddd",
			"...........",
			"...........",
			"...........",
			"ddddddd....",
			"...........",
			"...........",
			"...........",
			"....ddddddd",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I3, 4, CARPET, 1], [ZE, 4, CARPET, 1], [CO, 0, 0, 0]],
		"toys": [[MARBLE, 0], [SOLDIER, 0]],
		"groups": [[S, 14, 0.7, 0.0, 0]],
		"hp": 2.22,
		"solution_bricks": [[0, 0, 7, 7], [1, 2, 1, 9], [2, 2, 4, 2]],
		"solution_toys": [[4, 0, 5, 6], [0, 0, 8, 7]],
		"naive_bricks": [[1, 0, 6, 7], [2, 3, 4, 2], [0, 0, 2, 9]],
		"naive_toys": [[4, 0, 5, 10], [0, 0, 6, 10]],
	},
	{
		"id": "light_beam",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"aaa....aaaa",
			"...........",
			"...........",
			"...........",
			".cccccc....",
			"...........",
			"...........",
			"...........",
			"bbbb...bbb.",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 3, 0, 0], [L, 5, 0, 0], [I3, 1, 0, 0]],
		"toys": [[ROBOT, 0]],
		"groups": [[A, 18, 0.4, 0.0, 0]],
		"hp": 2.7,
		"solution_bricks": [[2, 3, 6, 3], [1, 1, 4, 9], [0, 1, 8, 6]],
		"solution_toys": [[1, 0, 6, 5]],
		"naive_bricks": [[2, 0, 3, 1], [0, 0, 7, 6], [1, 1, 4, 9]],
		"naive_toys": [[1, 0, 8, 10]],
	},
	{
		"id": "air_mail",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"eeee....eee",
			"...........",
			"...........",
			"...........",
			".eeeeeeeee.",
			"...........",
			"...........",
			"...........",
			"eee....eeee",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [I4, 2, 0, 0], [CO, 0, 0, 0]],
		"toys": [[SOLDIER, 0], [SOLDIER, 0], [MARBLE, 0]],
		"groups": [[W, 5, 2.4, 0.0, 0], [A, 16, 0.6, 1.0, 0]],
		"hp": 2.2,
		"solution_bricks": [[1, 2, 2, 10], [0, 2, 4, 12], [2, 0, 9, 5]],
		"solution_toys": [[0, 0, 4, 10], [0, 0, 5, 10], [4, 0, 3, 7]],
		"naive_bricks": [[2, 3, 4, 2], [0, 2, 6, 1], [1, 2, 7, 8]],
		"naive_toys": [[0, 0, 6, 7], [0, 0, 6, 1], [4, 0, 7, 7]],
	},
	{
		"id": "snail_shell",
		"room": KITCHEN,
		"floor_seed": 0,
		"map":
		[
			"...........",
			"...........",
			"ccccc....cc",
			"...........",
			"...........",
			"...........",
			"...cccccccc",
			"...........",
			"cccccc.....",
			"...........",
			"...........",
			"...........",
			"....ccc.ccc",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [O, 3, 0, 0]],
		"toys": [[SOLDIER, 0], [WATER, 0], [JACK, 0]],
		"groups": [[N, 6, 1.5, 0.0, 0]],
		"hp": 8.14,
		"solution_bricks": [[0, 0, 3, 5], [1, 0, 5, 1]],
		"solution_toys": [[0, 0, 4, 5], [2, 0, 3, 6], [7, 0, 3, 5]],
		"naive_bricks": [[0, 0, 4, 1], [1, 3, 1, 5]],
		"naive_toys": [[0, 0, 6, 12], [2, 0, 2, 8], [7, 0, 6, 1]],
	},
	{
		"id": "treadmill",
		"room": KITCHEN,
		"floor_seed": 1,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			"bbb.bbbb...",
			"...........",
			"...........",
			"...........",
			".....bbb...",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I3, 0, 0, 0], [I4, 5, 0, 0], [L, 2, 0, 0]],
		"toys": [[SOLDIER, 0], [WATER, 0], [MARBLE, 0]],
		"groups": [[R, 10, 1.0, 0.0, 0]],
		"hp": 2.0,
		"solution_bricks": [[0, 0, 2, 9], [2, 3, 4, 6], [1, 2, 4, 5]],
		"solution_toys": [[0, 0, 6, 4], [2, 0, 7, 4], [4, 0, 6, 5]],
		"naive_bricks": [[2, 0, 9, 9], [0, 3, 7, 0], [1, 0, 1, 1]],
		"naive_toys": [[0, 0, 9, 11], [2, 0, 1, 1], [4, 0, 9, 9]],
	},
	{
		"id": "drum_circle",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"ffff...ffff",
			"...........",
			"...........",
			"...........",
			"...f.f.f...",
			"...........",
			"...........",
			"...........",
			"ffff...ffff",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[U, 1, 0, 0], [I3, 0, 0, 0], [I3, 2, 0, 0]],
		"toys": [[DRUM, 0], [SOLDIER, 0], [SOLDIER, 0], [TOP, 0]],
		"groups": [[A, 20, 0.45, 0.0, 0], [B, 2, 3.0, 4.0, 0]],
		"hp": 2.1,
		"solution_bricks": [[2, 2, 2, 8], [0, 1, 4, 5], [1, 3, 6, 8]],
		"solution_toys": [[6, 0, 3, 8], [0, 0, 2, 10], [0, 0, 3, 10], [5, 0, 2, 8]],
		"naive_bricks": [[1, 0, 4, 5], [0, 3, 5, 9], [2, 0, 2, 12]],
		"naive_toys": [[6, 0, 6, 5], [0, 0, 2, 10], [0, 0, 3, 10], [5, 0, 4, 12]],
	},
	{
		"id": "two_holes",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"aaaa...aaa.",
			"...........",
			"...........",
			"...........",
			".aaa...aaaa",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [I3, 3, 0, 0], [I3, 5, 0, 0], [J, 4, 0, 0]],
		"toys": [[MARBLE, 0], [SOLDIER, 0], [WATER, 0]],
		"groups": [[A, 12, 0.8, 0.0, 0], [S, 8, 1.0, 0.5, 1]],
		"hp": 3.52,
		"solution_bricks": [[0, 2, 4, 5], [1, 2, 4, 10], [3, 2, 4, 12], [2, 1, 2, 11]],
		"solution_toys": [[4, 0, 4, 12], [0, 0, 2, 11], [2, 0, 5, 12]],
		"naive_bricks": [[3, 1, 4, 10], [0, 3, 5, 7], [2, 2, 4, 5], [1, 2, 2, 14]],
		"naive_toys": [[4, 0, 3, 14], [0, 0, 2, 10], [2, 0, 3, 10]],
	},
	{
		"id": "dust_storm",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"ccccccc....",
			"...........",
			"...........",
			"...........",
			"....ccccccc",
			"...........",
			"...........",
			"...........",
			"ccccccc....",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 0, 0, 0], [I3, 1, 0, 0], [TE, 2, BOOST, 3]],
		"toys": [[MARBLE, 3], [SOLDIER, 3], [WATER, 3]],
		"groups": [[B, 8, 1.5, 0.0, 0]],
		"hp": 7.08,
		"solution_bricks": [[0, 0, 1, 5], [2, 1, 7, 2], [1, 0, 3, 4]],
		"solution_toys": [[4, 3, 7, 3], [0, 3, 8, 3], [2, 3, 5, 2]],
		"naive_bricks": [[0, 0, 6, 1], [2, 0, 6, 11], [1, 2, 1, 7]],
		"naive_toys": [[4, 3, 3, 7], [0, 3, 0, 10], [2, 3, 5, 10]],
	},
	{
		"id": "turn_back",
		"room": KITCHEN,
		"floor_seed": 2,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"....eeee...",
			"...........",
			"...........",
			"....eeee...",
			"...........",
			"...........",
			"eee........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I3, 0, 0, 0], [I3, 1, 0, 0], [CO, 3, 0, 0], [I4, 2, 0, 0]],
		"toys": [[SOLDIER, 3], [JACK, 0], [WATER, 0]],
		"groups": [[T, 7, 1.2, 0.0, 0], [R, 8, 1.2, 2.0, 1]],
		"hp": 10.76,
		"solution_bricks": [[3, 3, 2, 7], [2, 1, 1, 6], [1, 2, 3, 10], [0, 2, 6, 10]],
		"solution_toys": [[0, 3, 2, 7], [7, 0, 4, 8], [2, 0, 2, 6]],
		"naive_bricks": [[3, 0, 2, 10], [0, 0, 5, 11], [1, 3, 2, 7], [2, 3, 2, 0]],
		"naive_toys": [[0, 3, 2, 10], [7, 0, 4, 10], [2, 0, 2, 7]],
	},
	{
		"id": "fly_swarm",
		"room": KITCHEN,
		"floor_seed": 0,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"bb....bbbbb",
			"...........",
			"...........",
			"...........",
			"bbbbb...bbb",
			"...........",
			"...........",
			"...........",
			"...........",
			"bbb...b.bbb",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [I3, 2, BOOST, 1], [I3, 0, 0, 0]],
		"toys": [[SOLDIER, 3], [PLANE, 0], [TOP, 1]],
		"groups": [[F, 26, 0.35, 0.0, 0], [R, 8, 1.2, 1.0, 0]],
		"hp": 3.6,
		"solution_bricks": [[0, 0, 2, 1], [2, 2, 4, 11], [1, 2, 5, 9]],
		"solution_toys": [[0, 3, 6, 9], [3, 0, 4, 11], [5, 1, 5, 9]],
		"naive_bricks": [[1, 0, 5, 13], [2, 2, 5, 9], [0, 2, 3, 8]],
		"naive_toys": [[0, 3, 10, 7], [3, 0, 7, 13], [5, 1, 8, 7]],
	},
	{
		"id": "tea_party",
		"room": BEDROOM,
		"map":
		[
			"...........",
			"...........",
			"aaaa...aaaa",
			"...........",
			"...........",
			"...........",
			".dddd.dddd.",
			"...........",
			"...........",
			"...........",
			"aaa.aa.aaaa",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [TE, 2, BOOST, 3], [I3, 5, CARPET, 1], [O, 3, 0, 0]],
		"toys": [[SOLDIER, 1], [ROBOT, 3], [JACK, 1], [DRUM, 0]],
		"groups": [[Q, 1, 1.0, 0.0, 0], [A, 10, 1.2, 3.0, 0]],
		"hp": 9.36,
		"solution_bricks": [[3, 1, 5, 4], [0, 0, 3, 13], [1, 0, 3, 11], [2, 0, 7, 13]],
		"solution_toys": [[0, 1, 9, 10], [1, 3, 7, 13], [7, 1, 9, 13], [6, 0, 8, 13]],
		"naive_bricks": [[0, 0, 6, 12], [2, 1, 5, 5], [1, 0, 1, 11], [3, 0, 4, 12]],
		"naive_toys": [[0, 1, 6, 6], [1, 3, 5, 10], [7, 1, 5, 6], [6, 0, 5, 12]],
	},
]


static func count() -> int:
	return _ROWS.size() + LatePuzzles.ROWS.size() + GardenPuzzles.ROWS.size()


static func ids() -> PackedStringArray:
	var result: PackedStringArray = PackedStringArray()
	for index: int in count():
		result.append(id_of(index))
	return result


static func id_of(index: int) -> String:
	return str(_row(index)["id"])


static func index_of(id: String) -> int:
	return ids().find(id)


static func puzzle(index: int) -> PuzzleDef:
	var row: Dictionary = _row(clampi(index, 0, count() - 1))
	var def: PuzzleDef = PuzzleDef.new()
	def.id = str(row["id"])
	def.room = row["room"]
	def.floor_seed = row.get("floor_seed", 0)
	def.map.append_array(PackedStringArray(_list(row, "map")))
	for item: Array in _list(row, "pieces"):
		var piece: PackedInt32Array = SimJson.packed_ints(item)
		def.pieces.append(BrickPiece.create(piece[0], piece[1], piece[2], piece[3]))
	for item: Array in _list(row, "toys"):
		var toy: PackedInt32Array = SimJson.packed_ints(item)
		def.toys.append(Vector2i(toy[0], toy[1]))
	def.glued = _rows_of(row, "glued")
	def.groups = _list(row, "groups")
	def.hp = row.get("hp", 1.0)
	def.lives = row.get("lives", 1)
	def.solution_bricks = _rows_of(row, "solution_bricks")
	def.solution_toys = _rows_of(row, "solution_toys")
	def.naive_bricks = _rows_of(row, "naive_bricks")
	def.naive_toys = _rows_of(row, "naive_toys")
	return def


## Which box is open: the free version has the first few, and a box opens when one of the
## two before it is solved, so a hard one never blocks the way.
static func is_open(index: int, solved: Array, full_game: bool) -> bool:
	if index < 0 or index >= count() or (index >= FREE and not full_game):
		return false
	if index < 2:
		return true
	return solved.has(id_of(index - 1)) or solved.has(id_of(index - 2))


## The first open box that is not solved yet, -1 when there is none.
static func next_open(solved: Array, full_game: bool) -> int:
	for index: int in count():
		if is_open(index, solved, full_game) and not solved.has(id_of(index)):
			return index
	return -1


static func _row(index: int) -> Dictionary:
	var late: int = index - _ROWS.size()
	if late < 0:
		return _ROWS[index]
	var last: int = late - LatePuzzles.ROWS.size()
	return LatePuzzles.ROWS[late] if last < 0 else GardenPuzzles.ROWS[last]


static func _list(row: Dictionary, key: String) -> Array:
	var value: Array = row.get(key, [])
	return value


static func _rows_of(row: Dictionary, key: String) -> Array[Vector4i]:
	var result: Array[Vector4i] = []
	for item: Array in _list(row, key):
		var at: PackedInt32Array = SimJson.packed_ints(item)
		result.append(Vector4i(at[0], at[1], at[2], at[3]))
	return result
