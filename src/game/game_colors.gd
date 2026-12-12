class_name GameColors
extends RefCounted
## Colors of the toy room, shared by the 3D view and the HUD drawings.

const BRICKS: Array[Color] = [
	Color("e5383b"),
	Color("ffc61a"),
	Color("2f7fe6"),
	Color("3dba5c"),
	Color("ff8a1f"),
	Color("9d5bd6")
]
const STUD_BOOST: Color = Color("ff5a1f")
const STUD_SLOW: Color = Color("35c9d6")
const STUD_COIN: Color = Color("ffd23e")
const TOYS: Array[Color] = [
	Color("d9342b"), Color("3fb7c4"), Color("47c95e"), Color("f2efe6"), Color("7a56d8")
]
const SKIN: Color = Color("f2c79b")
const INK: Color = Color("2d2545")
const GOLD: Color = Color("ffcf3a")
const WOOD: Color = Color("b98352")
const ANT: Color = Color("5a2318")
const ANT_HEAD: Color = Color("8a2f1c")
const SPIDER: Color = Color("3b2a55")
const BUNNY: Color = Color("b9b6c4")
const BEETLE: Color = Color("1f9e86")
const WASP: Color = Color("ffc21a")
const QUEEN: Color = Color("6e1f2e")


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
