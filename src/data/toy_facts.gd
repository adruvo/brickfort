class_name ToyFacts
extends RefCounted
## Everything a toy is besides its numbers (ToyCatalog): when the player gets it, what it is good
## against, the kits it belongs to and when a bot buys it. A new toy is a row in ToyCatalog, its
## places here, its shot (TdTricks) and the look of that (ToyShots), besides its model and its
## texts.

## The unlock of the save file that gives a toy. The others are there from the start.
const UNLOCKS: Dictionary[int, String] = {
	ToyCatalog.Toy.ROBOT: "toy_robot",
	ToyCatalog.Toy.PLANE: "toy_plane",
	ToyCatalog.Toy.TOP: "toy_top",
	ToyCatalog.Toy.DRUM: "toy_drum",
	ToyCatalog.Toy.JACK: "toy_jack",
	ToyCatalog.Toy.CLAY: "toy_clay",
	ToyCatalog.Toy.LENS: "toy_lens",
	ToyCatalog.Toy.TRAIN: "toy_train",
	ToyCatalog.Toy.PAINT: "toy_paint",
	ToyCatalog.Toy.DOLL: "toy_doll",
	ToyCatalog.Toy.FROG: "toy_frog",
}
## What comes when nothing was refused: first the answers to the rooms ahead and the partners of
## the toys everybody has, then whole pairs.
const GIFT_ORDER: Array[int] = [
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.CLAY,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.FROG,
	ToyCatalog.Toy.DRUM,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.DOLL,
	ToyCatalog.Toy.PAINT,
]
const HELPERS: Array[int] = [ToyCatalog.Toy.DRUM, ToyCatalog.Toy.PAINT]
const BUILD_ORDER: Array[int] = [
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.CLAY,
	ToyCatalog.Toy.DOLL,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.DRUM,
	ToyCatalog.Toy.FROG,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.PAINT,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.CLAY,
]
const KITS: Array[Array] = [
	[
		ToyCatalog.Toy.SOLDIER,
		ToyCatalog.Toy.WATER,
		ToyCatalog.Toy.DOLL,
		ToyCatalog.Toy.ROBOT,
		ToyCatalog.Toy.MARBLE,
		ToyCatalog.Toy.CLAY,
	],
	[
		ToyCatalog.Toy.SOLDIER,
		ToyCatalog.Toy.TOP,
		ToyCatalog.Toy.MARBLE,
		ToyCatalog.Toy.WATER,
		ToyCatalog.Toy.TRAIN,
		ToyCatalog.Toy.PAINT,
	],
	[
		ToyCatalog.Toy.SOLDIER,
		ToyCatalog.Toy.CLAY,
		ToyCatalog.Toy.LENS,
		ToyCatalog.Toy.WATER,
		ToyCatalog.Toy.PLANE,
		ToyCatalog.Toy.TRAIN,
	],
	[
		ToyCatalog.Toy.SOLDIER,
		ToyCatalog.Toy.WATER,
		ToyCatalog.Toy.FROG,
		ToyCatalog.Toy.JACK,
		ToyCatalog.Toy.PLANE,
		ToyCatalog.Toy.DRUM,
	],
]
## Fills a suggestion whose toys are not all owned.
const KIT_FILL: Array[int] = [
	ToyCatalog.Toy.SOLDIER,
	ToyCatalog.Toy.PLANE,
	ToyCatalog.Toy.MARBLE,
	ToyCatalog.Toy.WATER,
	ToyCatalog.Toy.TOP,
	ToyCatalog.Toy.ROBOT,
	ToyCatalog.Toy.LENS,
	ToyCatalog.Toy.DOLL,
	ToyCatalog.Toy.CLAY,
	ToyCatalog.Toy.TRAIN,
	ToyCatalog.Toy.FROG,
	ToyCatalog.Toy.JACK,
	ToyCatalog.Toy.PAINT,
	ToyCatalog.Toy.DRUM,
]
## Toys that hurt flyers of any size, and toys that hurt at all.
const REACH_UP: Array[int] = [
	ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.LENS
]
## The toys that answer a need of a kit (KitCatalog.Need), the best helper first.
const NEEDS: Array[Array] = [
	[ToyCatalog.Toy.SOLDIER],
	[ToyCatalog.Toy.WATER, ToyCatalog.Toy.CLAY],
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.FROG],
	[ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TOP, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.PLANE],
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.LENS, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.TRAIN],
]
const HARMLESS: Array[int] = [
	ToyCatalog.Toy.WATER, ToyCatalog.Toy.DRUM, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.FROG
]
## What a bot thinks of a toy before a wave, one row per toy: always, then for the share of flyers,
## big, small and armored bugs, then per toy on the rug up to how many, and per wave that passed.
## (Plain lists: a constant list of packed lists reads as zeros.)
const WISHES: Array[Array] = [
	[0.9, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.5, 0.0, 0.7, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.75, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.3, 1.8, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.5, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0],
	[0.4, 0.3, 0.0, 0.5, 1.2, 0.0, 0.0, 0.0],
	[-0.1, 0.0, 0.0, 0.0, 0.0, 0.1, 8.0, 0.0],
	[0.7, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.5, 0.0, 0.0, 0.5, 0.0, 0.0, 0.0, 0.0],
	[0.4, 0.0, 0.9, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.6, 0.0, 0.4, 0.0, 0.0, 0.0, 0.0, 0.0],
	[0.0, 0.0, 0.0, 0.0, 0.0, 0.08, 9.0, 0.0],
	[0.85, 0.0, 0.0, 0.3, 0.0, 0.0, 0.0, -0.04],
	[0.35, 0.8, 0.6, 0.0, 0.0, 0.0, 0.0, 0.0],
]
## Best answer first. Later ones step in for toys the player does not own yet.
const ANSWERS: Dictionary[int, Array] = {
	EnemyCatalog.Kind.ANT:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TRAIN],
	EnemyCatalog.Kind.SPIDER:
	[ToyCatalog.Toy.WATER, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP],
	EnemyCatalog.Kind.BUNNY:
	[ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.BEETLE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TOP, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TRAIN],
	EnemyCatalog.Kind.WASP:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.FROG, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.QUEEN:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.LENS, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.DUSTLING: [ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TOP, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.ROACH:
	[ToyCatalog.Toy.CLAY, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.FRUIT_FLY:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.SNAIL:
	[ToyCatalog.Toy.WATER, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.ROACH_KING:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.SILVERFISH:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.DOLL],
	EnemyCatalog.Kind.WOODLOUSE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.FROG, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.CENTIPEDE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.TOP],
	EnemyCatalog.Kind.FIREFLY:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.LONGLEGS:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.STAG:
	[ToyCatalog.Toy.CLAY, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.EARWIG:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.DOLL],
	EnemyCatalog.Kind.CATERPILLAR:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.BUTTERFLY:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.DUNG_BEETLE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.DRUMMER:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.FROG, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.PLANE],
	EnemyCatalog.Kind.THIEF:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.ROBOT],
	EnemyCatalog.Kind.MOTH:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.WATER],
	EnemyCatalog.Kind.MOLE:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.LENS, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.LOCKSMITH:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.LENS, ToyCatalog.Toy.ROBOT],
	EnemyCatalog.Kind.WEAVER:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.LENS, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.SOLDIER],
	EnemyCatalog.Kind.TWIN:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.LAMP_MOTH:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.FROG, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.WOODWORM:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.JACK, ToyCatalog.Toy.TOP, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.SLUG:
	[ToyCatalog.Toy.WATER, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.LENS, ToyCatalog.Toy.ROBOT],
	EnemyCatalog.Kind.CLICK_BEETLE:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.PLANE, ToyCatalog.Toy.WATER, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.BOMBARDIER:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.SHIELDBUG:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.LENS, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.STRIDER:
	[ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.TOP, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.MANTIS:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.LENS, ToyCatalog.Toy.PAINT],
	EnemyCatalog.Kind.SEXTON:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.CLAY, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.BEDBUG:
	[ToyCatalog.Toy.MARBLE, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.TRAIN],
	EnemyCatalog.Kind.BLOWFLY:
	[ToyCatalog.Toy.PLANE, ToyCatalog.Toy.SOLDIER, ToyCatalog.Toy.LENS, ToyCatalog.Toy.ROBOT],
	EnemyCatalog.Kind.ISOPOD:
	[ToyCatalog.Toy.CLAY, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.LENS],
	EnemyCatalog.Kind.LONGHORN:
	[ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.LENS, ToyCatalog.Toy.MARBLE],
	EnemyCatalog.Kind.MOLE_CRICKET:
	[ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.PAINT, ToyCatalog.Toy.TRAIN, ToyCatalog.Toy.PLANE],
	EnemyCatalog.Kind.DIVER:
	[ToyCatalog.Toy.PAINT, ToyCatalog.Toy.ROBOT, ToyCatalog.Toy.LENS, ToyCatalog.Toy.PLANE],
}
