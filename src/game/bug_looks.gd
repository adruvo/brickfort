class_name BugLooks
extends RefCounted
## What a bug looks and sounds like next to its model (EnemyModels), one row per kind: the bits that
## fly when it pops, its sound (ToyRoomSounds.POPS) and how it stands in a crowd.

enum Pop { PIP, TICK, PUFF, CRACK, BUZZ, SQUISH, ZIP }

const BITS: Dictionary[int, Color] = {
	EnemyCatalog.Kind.ANT: Color("4a1a10"),
	EnemyCatalog.Kind.SPIDER: Color("3a3138"),
	EnemyCatalog.Kind.BUNNY: Color("8d877d"),
	EnemyCatalog.Kind.BEETLE: Color("1f4a46"),
	EnemyCatalog.Kind.WASP: Color("c49433"),
	EnemyCatalog.Kind.QUEEN: Color("5a1f1a"),
	EnemyCatalog.Kind.DUSTLING: Color("8d877d"),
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
## The sound of a boss is its own.
const POPS: Dictionary[int, int] = {
	EnemyCatalog.Kind.ANT: Pop.PIP,
	EnemyCatalog.Kind.SPIDER: Pop.TICK,
	EnemyCatalog.Kind.BUNNY: Pop.PUFF,
	EnemyCatalog.Kind.BEETLE: Pop.CRACK,
	EnemyCatalog.Kind.WASP: Pop.BUZZ,
	EnemyCatalog.Kind.QUEEN: Pop.PIP,
	EnemyCatalog.Kind.DUSTLING: Pop.PUFF,
	EnemyCatalog.Kind.ROACH: Pop.CRACK,
	EnemyCatalog.Kind.FRUIT_FLY: Pop.BUZZ,
	EnemyCatalog.Kind.SNAIL: Pop.SQUISH,
	EnemyCatalog.Kind.SILVERFISH: Pop.ZIP,
	EnemyCatalog.Kind.WOODLOUSE: Pop.CRACK,
	EnemyCatalog.Kind.CENTI_PART: Pop.ZIP,
	EnemyCatalog.Kind.FIREFLY: Pop.BUZZ,
	EnemyCatalog.Kind.LONGLEGS: Pop.TICK,
	EnemyCatalog.Kind.EARWIG: Pop.CRACK,
	EnemyCatalog.Kind.CATERPILLAR: Pop.SQUISH,
	EnemyCatalog.Kind.BUTTERFLY: Pop.BUZZ,
	EnemyCatalog.Kind.DRUMMER: Pop.CRACK,
	EnemyCatalog.Kind.THIEF: Pop.CRACK,
	EnemyCatalog.Kind.MOTH: Pop.PUFF,
	EnemyCatalog.Kind.MOLE: Pop.SQUISH,
	EnemyCatalog.Kind.LOCKSMITH: Pop.CRACK,
	EnemyCatalog.Kind.WEAVER: Pop.TICK,
	EnemyCatalog.Kind.TWIN: Pop.CRACK,
	EnemyCatalog.Kind.LAMP_MOTH: Pop.PUFF,
	EnemyCatalog.Kind.WOODWORM: Pop.SQUISH,
}
## Ants and roaches come in the thickest rows and get smaller, or their bodies would touch. So do
## long-legs, or their legs would close to one dark net.
const THICK: Array[int] = [
	EnemyCatalog.Kind.ANT, EnemyCatalog.Kind.ROACH, EnemyCatalog.Kind.LONGLEGS
]
## Bugs that come in long rows keep their files always, or one would hide the next.
const SWARM: Array[int] = [
	EnemyCatalog.Kind.ROACH, EnemyCatalog.Kind.SILVERFISH, EnemyCatalog.Kind.EARWIG
]


## Every kind has a model of its own but the dustlings: they are small dust bunnies.
static func models() -> Array[int]:
	var kinds: Array[int] = []
	kinds.assign(range(EnemyCatalog.COUNT))
	kinds.erase(EnemyCatalog.Kind.DUSTLING)
	return kinds
