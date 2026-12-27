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
	Color("59626f"),
	Color("a88a44"),
	Color("843a34"),
	Color("356259"),
	Color("8f5a38"),
	Color("5b6e3f"),
]
const INK: Color = Color("1a1719")
const GOLD: Color = Color("f0c46a")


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
	return BugLooks.BITS[kind].lightened(0.12)
