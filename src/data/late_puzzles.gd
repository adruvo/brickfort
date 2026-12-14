class_name LatePuzzles
extends RefCounted
## The puzzle boxes of the bathroom and the attic, continued from PuzzleCatalog, which
## explains the rows. floor_seed picks the pipe of the bathroom.

const A: int = EnemyCatalog.Kind.ANT
const S: int = EnemyCatalog.Kind.SPIDER
const B: int = EnemyCatalog.Kind.BUNNY
const T: int = EnemyCatalog.Kind.BEETLE
const V: int = EnemyCatalog.Kind.SILVERFISH
const O_LOUSE: int = EnemyCatalog.Kind.WOODLOUSE
const C: int = EnemyCatalog.Kind.CENTIPEDE
const LEGS: int = EnemyCatalog.Kind.LONGLEGS
const X: int = EnemyCatalog.Kind.STAG

const SOLDIER: int = ToyCatalog.Toy.SOLDIER
const ROBOT: int = ToyCatalog.Toy.ROBOT
const WATER: int = ToyCatalog.Toy.WATER
const MARBLE: int = ToyCatalog.Toy.MARBLE
const TOP: int = ToyCatalog.Toy.TOP
const CLAY: int = ToyCatalog.Toy.CLAY
const LENS: int = ToyCatalog.Toy.LENS
const TRAIN: int = ToyCatalog.Toy.TRAIN

const I4: int = BrickCatalog.Shape.I4
const O: int = BrickCatalog.Shape.O
const L: int = BrickCatalog.Shape.L
const J: int = BrickCatalog.Shape.J
const TE: int = BrickCatalog.Shape.T
const I3: int = BrickCatalog.Shape.I3
const CO: int = BrickCatalog.Shape.CORNER
const U: int = BrickCatalog.Shape.U

const BOOST: int = BrickCatalog.Stud.BOOST
const CARPET: int = BrickCatalog.Stud.SLOW

const ROWS: Array[Dictionary] = [
	{
		"id": "pipe_dream",
		"room": RoomCatalog.Room.BATHROOM,
		"floor_seed": 2,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			".aaaaaaaaaa",
			"...........",
			"...........",
			"...........",
			"aaaaaaaaaa.",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[U, 1, 0, 0], [I3, 3, 0, 0]],
		"toys": [[SOLDIER, 0], [SOLDIER, 0], [WATER, 0]],
		"groups": [[A, 18, 0.6, 0.0, 0]],
		"hp": 1.75,
		"solution_bricks": [[0, 2, 4, 2], [1, 0, 0, 6]],
		"solution_toys": [[0, 0, 2, 4], [0, 0, 1, 4], [2, 0, 3, 4]],
		"naive_bricks": [[1, 0, 6, 6], [0, 2, 4, 2]],
		"naive_toys": [[0, 0, 4, 3], [0, 0, 5, 8], [2, 0, 6, 2]],
	},
	{
		"id": "slippery",
		"room": RoomCatalog.Room.BATHROOM,
		"floor_seed": 0,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"bbbbbbb....",
			"...........",
			"...........",
			"....bbbbbbb",
			"...........",
			"...........",
			"bbbbbbb....",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 3, 0, 0], [L, 4, CARPET, 1], [I3, 5, 0, 0]],
		"toys": [[WATER, 0], [TOP, 0], [SOLDIER, 1]],
		"groups": [[V, 16, 0.6, 0.0, 0]],
		"hp": 4.05,
		"solution_bricks": [[1, 1, 7, 3], [2, 2, 1, 13], [0, 0, 7, 1]],
		"solution_toys": [[2, 0, 1, 13], [5, 0, 7, 1], [0, 1, 7, 4]],
		"naive_bricks": [[1, 3, 0, 12], [0, 3, 3, 10], [2, 2, 7, 3]],
		"naive_toys": [[2, 0, 5, 3], [5, 0, 7, 3], [0, 1, 3, 10]],
	},
	{
		"id": "roly_poly",
		"room": RoomCatalog.Room.BATHROOM,
		"floor_seed": 1,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"ffff...ffff",
			"...........",
			"...........",
			"...........",
			".ffff.ffff.",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 0, 0, 0], [TE, 2, BOOST, 3], [CO, 5, 0, 0]],
		"toys": [[ROBOT, 0], [SOLDIER, 1], [WATER, 0]],
		"groups": [[O_LOUSE, 7, 1.6, 0.0, 0]],
		"hp": 1.75,
		"solution_bricks": [[0, 1, 6, 0], [1, 3, 7, 0], [2, 2, 2, 13]],
		"solution_toys": [[1, 0, 3, 13], [0, 1, 6, 3], [2, 0, 2, 13]],
		"naive_bricks": [[0, 3, 5, 11], [1, 2, 8, 0], [2, 1, 3, 10]],
		"naive_toys": [[1, 0, 7, 5], [0, 1, 2, 9], [2, 0, 9, 0]],
	},
	{
		"id": "sticky_floor",
		"room": RoomCatalog.Room.BATHROOM,
		"floor_seed": 2,
		"map":
		[
			"...........",
			"...........",
			"dddd....ddd",
			"...........",
			"...........",
			"...........",
			"...ddddd...",
			"...........",
			"...........",
			"ddd.....ddd",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [J, 0, 0, 0], [I3, 2, 0, 0]],
		"toys": [[CLAY, 0], [MARBLE, 0], [SOLDIER, 0]],
		"groups": [[A, 22, 0.5, 0.0, 0], [S, 8, 0.9, 3.0, 1]],
		"hp": 2.31,
		"solution_bricks": [[1, 3, 2, 13], [2, 3, 1, 11], [0, 3, 3, 8]],
		"solution_toys": [[8, 0, 1, 12], [4, 0, 2, 13], [0, 0, 1, 11]],
		"naive_bricks": [[0, 3, 4, 11], [1, 3, 1, 12], [2, 0, 4, 10]],
		"naive_toys": [[8, 0, 4, 10], [4, 0, 4, 6], [0, 0, 3, 12]],
	},
	{
		"id": "round_the_box",
		"room": RoomCatalog.Room.ATTIC,
		"map":
		[
			"...........",
			"...........",
			"..ccccccc..",
			"..c.....c..",
			"..c.....c..",
			"..c.....c..",
			"..c.....c..",
			"........c..",
			"..c.....c..",
			"..c.....c..",
			"..c.....c..",
			"..ccc.ccc..",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [L, 3, 0, 0], [I3, 5, 0, 0]],
		"toys": [[SOLDIER, 0], [TOP, 0], [WATER, 0]],
		"groups": [[A, 16, 0.6, 0.0, 0], [S, 6, 1.0, 3.0, 0]],
		"hp": 7.08,
		"solution_bricks": [[0, 1, 1, 6], [1, 3, 5, 0], [2, 2, 4, 9]],
		"solution_toys": [[0, 0, 2, 11], [5, 0, 4, 11], [2, 0, 3, 11]],
		"naive_bricks": [[0, 0, 0, 1], [2, 3, 9, 1], [1, 0, 5, 11]],
		"naive_toys": [[0, 0, 2, 9], [5, 0, 9, 2], [2, 0, 2, 10]],
	},
	{
		"id": "stilts",
		"room": RoomCatalog.Room.ATTIC,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"eeeee.eeeee",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"eeeee.eeeee",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 2, 0, 0], [O, 1, 0, 0], [I3, 3, BOOST, 1]],
		"toys": [[SOLDIER, 3], [WATER, 0], [MARBLE, 0]],
		"groups": [[LEGS, 6, 1.8, 0.0, 0], [A, 14, 0.7, 1.0, 1]],
		"hp": 2.66,
		"solution_bricks": [[1, 0, 4, 5], [0, 0, 5, 9], [2, 2, 3, 8]],
		"solution_toys": [[0, 3, 4, 8], [2, 0, 5, 5], [4, 0, 5, 8]],
		"naive_bricks": [[0, 0, 3, 9], [2, 0, 3, 6], [1, 1, 6, 7]],
		"naive_toys": [[0, 3, 7, 3], [2, 0, 3, 6], [4, 0, 2, 3]],
	},
	{
		"id": "hot_light",
		"room": RoomCatalog.Room.ATTIC,
		"map":
		[
			"...........",
			"...........",
			"bbbbbbb....",
			"...........",
			"...........",
			".....bbbbbb",
			"...........",
			"...........",
			"...........",
			"bbbb...bbbb",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 5, 0, 0], [I3, 4, CARPET, 1], [CO, 0, 0, 0]],
		"toys": [[LENS, 0], [LENS, 0]],
		"groups": [[T, 6, 2.2, 0.0, 0]],
		"hp": 8.14,
		"solution_bricks": [[0, 0, 1, 4], [1, 0, 7, 3], [2, 1, 3, 6]],
		"solution_toys": [[9, 0, 8, 3], [9, 0, 7, 3]],
		"naive_bricks": [[2, 1, 4, 6], [1, 3, 5, 8], [0, 0, 1, 11]],
		"naive_toys": [[9, 0, 4, 7], [9, 0, 2, 11]],
	},
	{
		"id": "last_stop",
		"room": RoomCatalog.Room.ATTIC,
		"map":
		[
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"...........",
			"..aaaaaaa..",
			"...........",
			"...........",
			"aaaaaaaaaa.",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 3, 0, 0], [I4, 5, 0, 0], [I3, 1, 0, 0]],
		"toys": [[TRAIN, 0], [WATER, 0]],
		"groups": [[B, 5, 1.8, 0.0, 1], [A, 16, 0.5, 2.0, 0]],
		"hp": 2.31,
		"solution_bricks": [[0, 2, 4, 3], [1, 3, 3, 1], [2, 0, 7, 7]],
		"solution_toys": [[10, 0, 7, 7], [2, 0, 8, 7]],
		"naive_bricks": [[2, 0, 5, 6], [0, 2, 1, 6], [1, 0, 6, 5]],
		"naive_toys": [[10, 0, 1, 6], [2, 0, 4, 8]],
	},
	{
		"id": "long_tail",
		"room": RoomCatalog.Room.BATHROOM,
		"floor_seed": 0,
		"map":
		[
			"...........",
			"...........",
			"ddddddd....",
			"...........",
			"...........",
			"...........",
			"...dddddddd",
			"...........",
			"...........",
			"...........",
			"dddddddd...",
			"...........",
			"...........",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [L, 2, 0, 0], [TE, 5, BOOST, 3], [O, 3, 0, 0]],
		"toys": [[TOP, 3], [SOLDIER, 1], [CLAY, 1]],
		"groups": [[C, 1, 1.0, 0.0, 0], [V, 8, 1.2, 3.0, 1]],
		"hp": 2.01,
		"solution_bricks": [[1, 2, 1, 4], [2, 2, 7, 11], [3, 2, 3, 13], [0, 2, 1, 12]],
		"solution_toys": [[5, 3, 9, 12], [0, 1, 4, 12], [8, 1, 2, 10]],
		"naive_bricks": [[0, 0, 3, 9], [1, 0, 7, 11], [3, 1, 1, 5], [2, 0, 2, 13]],
		"naive_toys": [[5, 3, 1, 5], [0, 1, 4, 10], [8, 1, 6, 9]],
	},
	{
		"id": "stag_night",
		"room": RoomCatalog.Room.ATTIC,
		"map":
		[
			"...........",
			"...........",
			"ccccc.ccccc",
			"...........",
			"...........",
			"..ff...ff..",
			"...........",
			"...........",
			"...........",
			"..ff...ff..",
			"...........",
			"...........",
			"ccccc.ccccc",
			"...........",
			"...........",
		],
		"pieces": [[I4, 1, 0, 0], [I4, 3, 0, 0], [I3, 2, BOOST, 1], [U, 5, 0, 0]],
		"toys": [[CLAY, 1], [LENS, 3], [SOLDIER, 1], [WATER, 1]],
		"groups": [[X, 1, 1.0, 0.0, 0], [S, 12, 0.9, 2.0, 1]],
		"hp": 9.36,
		"solution_bricks": [[3, 1, 4, 6], [0, 2, 6, 10], [1, 1, 6, 3], [2, 2, 4, 9]],
		"solution_toys": [[8, 1, 8, 9], [9, 3, 7, 10], [0, 1, 6, 10], [2, 1, 8, 10]],
		"naive_bricks": [[2, 0, 5, 10], [3, 1, 0, 6], [1, 1, 4, 6], [0, 0, 5, 6]],
		"naive_toys": [[8, 1, 7, 5], [9, 3, 4, 9], [0, 1, 8, 5], [2, 1, 8, 12]],
	},
]
