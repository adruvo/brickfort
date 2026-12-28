class_name EnemyModels
extends RefCounted
## Procedural meshes of the bugs and how big they are drawn. Insects as they are: bent legs with
## knees, feelers, plates, small dark eyes, no faces. Forward is +Z, the origin is on the floor.
## Legs carry the animation weight 1 / -1 and wings 2 for bug.gdshader.

## Bugs that are hit all the time would stay white with a full flash.
const FLASH_OF_KIND: PackedFloat32Array = [
	1.0,
	1.0,
	0.35,
	0.45,
	1.0,
	0.2,
	0.8,
	0.8,
	1.0,
	0.45,
	0.2,
	0.8,
	0.45,
	0.2,
	0.4,
	0.6,
	0.6,
	0.2,
	0.8,
	0.4,
	0.8,
	0.2,
	0.6,
	0.8,
	0.8,
	0.4,
	0.35,
	0.35,
	0.4,
	0.35,
	0.6,
	0.5,
	0.7,
	0.6,
	0.45,
	0.9,
	0.35,
	0.35,
	0.2,
	0.2,
	0.2,
	0.2,
	0.2,
	0.2
]

## Size multiplier of each kind when drawn (the queen and dustlings reuse other meshes).
const DRAW_SCALE: PackedFloat32Array = [
	1.45,
	1.4,
	1.3,
	1.35,
	1.4,
	1.75,
	0.8,
	1.4,
	1.15,
	1.35,
	1.6,
	1.2,
	1.4,
	1.5,
	1.5,
	1.45,
	1.1,
	1.5,
	1.2,
	1.35,
	1.5,
	1.45,
	1.6,
	1.45,
	1.5,
	1.5,
	1.5,
	1.35,
	1.55,
	1.5,
	1.55,
	1.5,
	1.5,
	1.45,
	1.35,
	1.4,
	1.6,
	1.6,
	1.35,
	1.4,
	1.45,
	1.35,
	1.35,
	1.4
]
## Height the kind is drawn at above the floor.
const DRAW_HEIGHT: PackedFloat32Array = [
	0.0,
	0.0,
	0.0,
	0.0,
	1.25,
	0.0,
	0.0,
	0.0,
	1.1,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	1.2,
	0.0,
	0.0,
	0.0,
	0.0,
	1.15,
	0.0,
	0.0,
	0.0,
	1.5,
	0.0,
	0.0,
	0.0,
	0.0,
	1.75,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	0.0,
	1.6,
	0.0,
	0.0,
	0.0,
	0.0
]
## Height of the health bar above the floor.
const BAR_HEIGHT: PackedFloat32Array = [
	0.62,
	0.7,
	1.0,
	0.8,
	1.95,
	2.1,
	0.65,
	0.65,
	1.6,
	1.05,
	2.0,
	0.6,
	0.75,
	1.8,
	0.95,
	1.85,
	1.3,
	1.8,
	0.65,
	0.85,
	1.8,
	2.1,
	1.05,
	0.65,
	2.0,
	0.85,
	1.15,
	1.25,
	0.75,
	2.4,
	0.85,
	0.7,
	0.7,
	0.75,
	0.75,
	0.75,
	1.5,
	1.0,
	1.3,
	2.9,
	1.7,
	1.9,
	1.6,
	1.4
]

## A boss drops in: ticks until it lands (the second drum of its call), and from how high.
const BOSS_DROP_TICKS: float = 13.0
const BOSS_DROP: float = 3.2


static func mesh(kind: int) -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	match kind:
		EnemyCatalog.Kind.ANT:
			CrawlerModels.ant(kit, 1.0, false)
		EnemyCatalog.Kind.SPIDER:
			CrawlerModels.spider(kit)
		EnemyCatalog.Kind.BEETLE:
			CrawlerModels.beetle(kit)
		EnemyCatalog.Kind.WASP:
			FlyerModels.wasp(kit)
		EnemyCatalog.Kind.QUEEN:
			CrawlerModels.ant(kit, 2.2, true)
		EnemyCatalog.Kind.ROACH:
			CrawlerModels.roach(kit, 1.0)
		EnemyCatalog.Kind.FRUIT_FLY:
			FlyerModels.fruit_fly(kit)
		EnemyCatalog.Kind.SNAIL:
			CrawlerModels.snail(kit, true)
		EnemyCatalog.Kind.ROACH_KING:
			CrawlerModels.roach(kit, 2.4)
		EnemyCatalog.Kind.SILVERFISH:
			LateCrawlerModels.silverfish(kit)
		EnemyCatalog.Kind.WOODLOUSE:
			LateCrawlerModels.woodlouse(kit)
		EnemyCatalog.Kind.CENTIPEDE:
			LateCrawlerModels.centipede(kit, true)
		EnemyCatalog.Kind.CENTI_PART:
			LateCrawlerModels.centipede(kit, false)
		EnemyCatalog.Kind.FIREFLY:
			FlyerModels.firefly(kit)
		EnemyCatalog.Kind.LONGLEGS:
			LateCrawlerModels.longlegs(kit)
		EnemyCatalog.Kind.STAG:
			LateCrawlerModels.stag(kit)
		EnemyCatalog.Kind.EARWIG:
			LateCrawlerModels.earwig(kit)
		EnemyCatalog.Kind.CATERPILLAR:
			LateCrawlerModels.caterpillar(kit)
		EnemyCatalog.Kind.BUTTERFLY:
			FlyerModels.moth(kit)
		EnemyCatalog.Kind.DUNG_BEETLE:
			LateCrawlerModels.dung_beetle(kit)
		EnemyCatalog.Kind.DRUMMER:
			GuestModels.drummer(kit)
		EnemyCatalog.Kind.THIEF:
			GuestModels.thief(kit)
		EnemyCatalog.Kind.MOTH:
			GuestModels.moth(kit)
		EnemyCatalog.Kind.MOLE:
			GuestModels.mole(kit)
		EnemyCatalog.Kind.LOCKSMITH:
			GuestModels.locksmith(kit)
		EnemyCatalog.Kind.WEAVER:
			GuestModels.weaver(kit)
		EnemyCatalog.Kind.TWIN:
			GuestModels.twin(kit)
		EnemyCatalog.Kind.LAMP_MOTH:
			GuestModels.lamp_moth(kit)
		EnemyCatalog.Kind.WOODWORM:
			LateCrawlerModels.woodworm(kit)
		EnemyCatalog.Kind.SLUG:
			LateModels.slug(kit)
		EnemyCatalog.Kind.CLICK_BEETLE:
			LateModels.click_beetle(kit)
		EnemyCatalog.Kind.BOMBARDIER:
			LateModels.bombardier(kit)
		EnemyCatalog.Kind.SHIELDBUG:
			LateModels.shieldbug(kit)
		EnemyCatalog.Kind.STRIDER:
			LateModels.strider(kit)
		EnemyCatalog.Kind.MANTIS:
			LateModels.mantis(kit)
		EnemyCatalog.Kind.SEXTON:
			LateModels.sexton(kit)
		EnemyCatalog.Kind.BEDBUG:
			SecondBossModels.bedbug(kit)
		EnemyCatalog.Kind.BLOWFLY:
			SecondBossModels.blowfly(kit)
		EnemyCatalog.Kind.ISOPOD:
			SecondBossModels.isopod(kit)
		EnemyCatalog.Kind.LONGHORN:
			SecondBossModels.longhorn(kit)
		EnemyCatalog.Kind.MOLE_CRICKET:
			SecondBossModels.mole_cricket(kit)
		EnemyCatalog.Kind.DIVER:
			SecondBossModels.diver(kit)
		_:
			CrawlerModels.lint(kit)
	return kit.commit()


static func rolled_woodlouse() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	LateCrawlerModels.rolled(kit)
	return kit.commit()


## The snail after its shell broke.
static func bare_snail() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	CrawlerModels.snail(kit, false)
	return kit.commit()


## A boss falls onto the rug and presses itself flat as it lands.
static func drop_height(age: float) -> float:
	var left: float = clampf(1.0 - age / BOSS_DROP_TICKS, 0.0, 1.0)
	return BOSS_DROP * (1.0 - (1.0 - left) * (1.0 - left)) * left


static func landing(age: float) -> Vector3:
	var after: float = age - BOSS_DROP_TICKS
	if after < 0.0:
		return Vector3(0.92, 1.12, 0.92)
	var ring: float = exp(-after * 0.16) * cos(after * 0.55) * 0.34
	return Vector3(1.0 + ring * 0.6, 1.0 - ring, 1.0 + ring * 0.6)
