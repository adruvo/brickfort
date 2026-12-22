class_name ToyShots
extends RefCounted
## What a toy looks like when it fires. Every toy has a shape and a color of its own, so a busy
## fight can be read: yellow darts from the soldiers, red beams from the robot, blue drops,
## pink and green blobs, the tongue of the frog. What the player has to see is the bugs, so nothing
## here is bigger or longer than it must be.

const TOP_RINGS: int = 4


static func play(view: RoomView, sim: TdSim, tower_index: int, at: Vector2, special: bool) -> void:
	if tower_index < 0 or tower_index >= sim.combat.towers.size():
		return
	var tower: TdTower = sim.combat.towers[tower_index]
	view.toys.fire(tower)
	var fx: FxLayer = view.fx
	var branch: int = tower.branch if tower.level > 0 else ToyCatalog.Branch.NONE
	var first: bool = branch == ToyCatalog.Branch.A
	var second: bool = branch == ToyCatalog.Branch.B
	var full: float = view.calm()
	var reach: float = sim.combat.reach_of(tower)
	var from: Vector3 = RoomSpace.cell_center(tower.cell, RoomSpace.BRICK_HEIGHT + 0.6)
	var to: Vector3 = RoomSpace.world(at.x, at.y, 0.25)
	var muzzle: Vector3 = from + (to - from).normalized() * 0.45
	var flat: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
	var floor_at: Vector3 = Vector3(from.x, RoomSpace.BRICK_HEIGHT + 0.12, from.z)
	if special:
		fx.hit(muzzle, 0.6, Color("ffe14d"), FxLayer.Hit.STAR, 0.22)
	match tower.toy:
		ToyCatalog.Toy.SOLDIER:
			if first:
				var end: Vector3 = Vector3(from.x, 0.3, from.z) + flat * reach
				fx.streak(muzzle, end, Color("4fc3ff"), 0.2, 0.2)
			else:
				fx.streak(muzzle, to, Color("ff9d2e") if second else Color("ffc928"), 0.17, 0.13)
				fx.hit(to, 0.32 * full + 0.08, Color("ffb52e"), FxLayer.Hit.STAR, 0.16)
		ToyCatalog.Toy.ROBOT:
			var high: Vector3 = muzzle + Vector3(0.0, 0.15, 0.0)
			if second:
				_lightning(fx, from + Vector3(0.0, 0.6, 0.0), flat * reach)
				return
			for turn: int in 4 if first else 1:
				var way: Vector3 = flat.rotated(Vector3.UP, float(turn) * PI * 0.5)
				var start: Vector3 = from + way * 0.4 if first else high
				var end: Vector3 = Vector3(from.x, 0.25, from.z) + way * reach
				fx.streak(start, end, Color("ff2f3f"), 0.16, 0.24, FxLayer.Shape.LASER)
			if not first:
				fx.hit(to, 0.34, Color("ff3b4a"), FxLayer.Hit.SPARKS, 0.22)
		ToyCatalog.Toy.WATER:
			if second:
				fx.ring(floor_at, reach, Color(Color("2f9df0"), full), 0.4)
			else:
				var color: Color = Color("7fdcf5") if first else Color("2f9df0")
				var low: Vector3 = muzzle - Vector3(0.0, 0.15, 0.0)
				fx.streak(low, to, color, 0.2, 0.2, FxLayer.Shape.WATER)
				fx.hit(to, 0.36, color, FxLayer.Hit.SPLASH, 0.22)
		ToyCatalog.Toy.TOP:
			var tone: Color = Color("ff8a3c") if second else Color("ff5fa2")
			# It spins all the time: a ring at every turn would pump over half the rug.
			if tower.shots % TOP_RINGS == 0:
				fx.ring(floor_at, reach, Color(tone, 0.5 * full), 0.6)
		ToyCatalog.Toy.DRUM:
			fx.ring(floor_at, reach, Color(Color("ffb21e"), 0.8 * full), 0.45)
		ToyCatalog.Toy.CLAY:
			var clay: Color = GameColors.TOYS[ToyCatalog.Toy.CLAY]
			fx.streak(from, to, clay, 0.34, 0.2, FxLayer.Shape.BLOB)
		ToyCatalog.Toy.TRAIN:
			fx.hit(Vector3(to.x, 0.6, to.z), 0.4, Color("f4eee2"), FxLayer.Hit.CLOUD, 0.35)
		ToyCatalog.Toy.LENS:
			pass
		ToyCatalog.Toy.PAINT:
			var wet: Color = GameColors.GOLD if second else Color("ff3f9a")
			fx.streak(from + Vector3(0.0, 0.2, 0.0), to, wet, 0.3, 0.18, FxLayer.Shape.BLOB)
		ToyCatalog.Toy.DOLL:
			fx.streak(muzzle, to, Color("ff7a3c"), 0.22, 0.15)
			fx.hit(to, 0.3, Color("ff7a3c"), FxLayer.Hit.STAR, 0.16)
		ToyCatalog.Toy.FROG:
			var mouth: Vector3 = from - Vector3(0.0, 0.1, 0.0)
			fx.streak(mouth, to, Color("ff4f8e"), 0.2, 0.26, FxLayer.Shape.TONGUE)
		ToyCatalog.Toy.JACK:
			fx.hit(from + Vector3(0.0, 0.4, 0.0), 0.6, Color("ffd23e"), FxLayer.Hit.STAR, 0.26)
			if second:
				for tint: Color in [Color("ff5fa2"), Color("53d3ff"), Color("ffcf3a")]:
					fx.burst(from + Vector3(0.0, 0.6, 0.0), tint, roundi(8.0 * full), 3.4)


## A jagged blue beam for the shock robot.
static func _lightning(fx: FxLayer, from: Vector3, way: Vector3) -> void:
	var side: Vector3 = way.cross(Vector3.UP).normalized()
	var last: Vector3 = from
	var pieces: int = 5
	for piece: int in range(1, pieces + 1):
		var t: float = float(piece) / float(pieces)
		var next: Vector3 = from + way * t
		next.y = lerpf(from.y, 0.3, t)
		if piece < pieces:
			next += side * (0.3 if piece % 2 == 0 else -0.3)
		fx.streak(last, next, Color("37b6ff"), 0.15, 0.24, FxLayer.Shape.LIGHTNING)
		last = next
