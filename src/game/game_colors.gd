class_name GameColors
extends RefCounted
## Colors of the toy room, shared by the 3D view and the HUD drawings.

## The six colors of the bricks differ in how light they are as well, and each has a mark of its own
## (BrickModels.tint): red with plain studs, ochre with a ring, blue with a slot, moss with a cross,
## bone with a hole, plum with a triangle.
const BRICKS: Array[Color] = [
	Color("8e3427"),
	Color("c8a04a"),
	Color("2f4f74"),
	Color("5f8a50"),
	Color("b8b7ae"),
	Color("7b5480")
]
const STUD_BOOST: Color = Color("a8502c")
const STUD_SLOW: Color = Color("3f7288")
const STUD_COIN: Color = Color("a07c2e")
const TOYS: Array[Color] = [
	Color("7f2f28"),
	Color("3f6a73"),
	Color("4a6a4d"),
	Color("b9b09c"),
	Color("554a6b"),
	Color("7d4038"),
	Color("3a5378"),
	Color("a5713a"),
	Color("7c8068"),
	Color("a88a44"),
	Color("843a34"),
	Color("356259"),
	Color("8f5a38"),
	Color("5b6e3f"),
]
const INK: Color = Color("1a1719")
const GOLD: Color = Color("f0c46a")
## What a bug is made of: the bits that fly when it pops.
const BUGS: Dictionary[int, Color] = {
	EnemyCatalog.Kind.ANT: Color("4a1a10"),
	EnemyCatalog.Kind.SPIDER: Color("3a3138"),
	EnemyCatalog.Kind.BUNNY: Color("8d877d"),
	EnemyCatalog.Kind.DUSTLING: Color("8d877d"),
	EnemyCatalog.Kind.BEETLE: Color("1f4a46"),
	EnemyCatalog.Kind.WASP: Color("c49433"),
	EnemyCatalog.Kind.QUEEN: Color("5a1f1a"),
	EnemyCatalog.Kind.ROACH: Color("7a4423"),
	EnemyCatalog.Kind.FRUIT_FLY: Color("a06a2c"),
	EnemyCatalog.Kind.SNAIL: Color("8f7f63"),
	EnemyCatalog.Kind.ROACH_KING: Color("5a2c18"),
	EnemyCatalog.Kind.SILVERFISH: Color("8d99a6"),
	EnemyCatalog.Kind.WOODLOUSE: Color("5d6672"),
	EnemyCatalog.Kind.CENTIPEDE: Color("8a3a20"),
	EnemyCatalog.Kind.CENTI_PART: Color("8a3a20"),
	EnemyCatalog.Kind.FIREFLY: Color("a9c84a"),
	EnemyCatalog.Kind.LONGLEGS: Color("8f7f63"),
	EnemyCatalog.Kind.STAG: Color("5a2a20"),
	EnemyCatalog.Kind.EARWIG: Color("7a3a20"),
	EnemyCatalog.Kind.CATERPILLAR: Color("66704a"),
	EnemyCatalog.Kind.BUTTERFLY: Color("8a7355"),
	EnemyCatalog.Kind.DUNG_BEETLE: Color("2f4468"),
	EnemyCatalog.Kind.DRUMMER: Color("7a2620"),
	EnemyCatalog.Kind.THIEF: Color("b2541c"),
	EnemyCatalog.Kind.MOTH: Color("b7a57c"),
	EnemyCatalog.Kind.MOLE: Color("5a4230"),
	EnemyCatalog.Kind.LOCKSMITH: Color("39434c"),
	EnemyCatalog.Kind.WEAVER: Color("6e4a2c"),
	EnemyCatalog.Kind.TWIN: Color("9c2a1c"),
	EnemyCatalog.Kind.LAMP_MOTH: Color("a87a32"),
	EnemyCatalog.Kind.WOODWORM: Color("cbb891"),
}


static func stud(kind: int) -> Color:
	match kind:
		BrickCatalog.Stud.BOOST:
			return STUD_BOOST
		BrickCatalog.Stud.SLOW:
			return STUD_SLOW
		BrickCatalog.Stud.COIN:
			return STUD_COIN
	return Color.WHITE


static func brick(color_index: int) -> Color:
	return BRICKS[clampi(color_index, 0, BRICKS.size() - 1)]


## Main color of a bug: its bits when it pops. A little brighter than the bug, they are small.
static func bug(kind: int) -> Color:
	return BUGS[kind].lightened(0.12)
