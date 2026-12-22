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
	Color("d9342b"),
	Color("3fb7c4"),
	Color("47c95e"),
	Color("f2efe6"),
	Color("7a56d8"),
	Color("ff5fa2"),
	Color("2f5fd6"),
	Color("ff9d2e"),
	Color("5cc46a"),
	Color("e0b23c"),
	Color("d63d4f"),
	Color("e84fa0"),
	Color("f0803c"),
	Color("7ac143"),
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
const ROACH: Color = Color("b0602a")
const FRUIT_FLY: Color = Color("d8452f")
const SNAIL: Color = Color("f0c08a")
const SNAIL_SHELL: Color = Color("e0567a")
const ROACH_KING: Color = Color("7c3414")
const SILVERFISH: Color = Color("5b6f99")
const WOODLOUSE: Color = Color("55688c")
const WOODLOUSE_FACE: Color = Color("f2c79a")
const CENTIPEDE: Color = Color("c4502a")
const FIREFLY: Color = Color("d8f05a")
const LONGLEGS: Color = Color("f0dba8")
const LONGLEGS_BACK: Color = Color("6a3f86")
const STAG: Color = Color("4a2a3c")
const EARWIG: Color = Color("93301d")
const CATERPILLAR: Color = Color("6fc23a")
const BUTTERFLY: Color = Color("ff8a2a")
const DUNG_BEETLE: Color = Color("27406e")
const LATE_BUGS: Dictionary[int, Color] = {
	EnemyCatalog.Kind.SILVERFISH: SILVERFISH,
	EnemyCatalog.Kind.WOODLOUSE: WOODLOUSE,
	EnemyCatalog.Kind.CENTIPEDE: CENTIPEDE,
	EnemyCatalog.Kind.CENTI_PART: CENTIPEDE,
	EnemyCatalog.Kind.FIREFLY: FIREFLY,
	EnemyCatalog.Kind.LONGLEGS: LONGLEGS,
	EnemyCatalog.Kind.STAG: Color("7d4a63"),
	EnemyCatalog.Kind.EARWIG: EARWIG,
	EnemyCatalog.Kind.CATERPILLAR: CATERPILLAR,
	EnemyCatalog.Kind.BUTTERFLY: BUTTERFLY,
	EnemyCatalog.Kind.DUNG_BEETLE: Color("4f6fb0"),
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


## Main color of a bug: its bits when it pops.
static func bug(kind: int) -> Color:
	match kind:
		EnemyCatalog.Kind.SPIDER:
			return SPIDER.lightened(0.2)
		EnemyCatalog.Kind.BUNNY, EnemyCatalog.Kind.DUSTLING:
			return BUNNY
		EnemyCatalog.Kind.BEETLE:
			return BEETLE
		EnemyCatalog.Kind.WASP:
			return WASP
		EnemyCatalog.Kind.ROACH, EnemyCatalog.Kind.ROACH_KING:
			return ROACH
		EnemyCatalog.Kind.FRUIT_FLY:
			return FRUIT_FLY
		EnemyCatalog.Kind.SNAIL:
			return SNAIL_SHELL
	return LATE_BUGS.get(kind, ANT_HEAD)
