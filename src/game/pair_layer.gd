class_name PairLayer
extends Node3D
## What two toys do together, on the rug (TdPairs): the painted track, clay pots, whipped marbles,
## the sparks between wet bugs, and a star where a pair happened.

const TRACKS: int = 80
const POTS: int = 12
const ROLLS: int = 24
const SPARK: Color = Color("bfe4f2")
const PAINTS: Array[Color] = [Color("2c7f7a"), Color("a9552f"), Color("d4a64b")]
## No toy, brick stud or warning on the floor has this color.
const GLASS: Color = Color("8f4fc9")
const POT: Color = Color("a4532f")
const GLOW: Color = Color("ff9d4a")
const FADE: float = 24.0
## A pot grows out of the floor in this many ticks.
const GROW: float = 8.0

var _tracks: MultiMesh = MultiMesh.new()
var _pots: MultiMesh = MultiMesh.new()
var _rolls: MultiMesh = MultiMesh.new()
var _grown: Dictionary[int, float] = {}
var _shut: int = -1
var _turned: float = 0.0


func _ready() -> void:
	var paint: StandardMaterial3D = StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.roughness = 0.35
	_add(_tracks, _stripe_mesh(), TRACKS, paint)
	_add(_pots, pot_mesh(), POTS, GameMaterials.surface())
	_add(_rolls, _glass_marble(), ROLLS, GameMaterials.surface())


## Returns true when a pot closed or opened a cell: then the way on the floor is another one.
func update(sim: TdSim, alpha: float, delta: float) -> bool:
	var pairs: TdPairs = sim.combat.pairs
	_draw_tracks(pairs, sim.enemies.tick)
	_draw_pots(pairs.pots, delta)
	_draw_rolls(pairs.rolls, alpha, delta)
	if sim.grid.shut == _shut:
		return false
	_shut = sim.grid.shut
	return true


func play_event(fx: FxLayer, events: TdEvents, index: int) -> void:
	var a: float = events.value(index, 0)
	var x: float = events.value(index, 1)
	var y: float = events.value(index, 2)
	var d: float = events.value(index, 3)
	match events.kind_at(index):
		TdEvents.Kind.SPARK:
			_spark(fx, RoomSpace.world(a, x, 0.55), RoomSpace.world(y, d, 0.55))
		TdEvents.Kind.ROLL:
			var from: Vector3 = RoomSpace.world(a, x, 0.2)
			fx.streak(from, RoomSpace.world(y, d, 0.2), GLASS, 0.3, 0.6, FxLayer.Shape.LASER)
		TdEvents.Kind.PAIR:
			_happen(fx, int(a), Vector2(x, y), int(d))
		TdEvents.Kind.POT:
			fx.ring(RoomSpace.world(x, y, 0.07), d, POT.lightened(0.2), 0.4)
			fx.burst(RoomSpace.world(x, y, 0.45), POT, 16, 3.6, 1.6)
			fx.burst(RoomSpace.world(x, y, 0.45), POT.darkened(0.35), 8, 3.0, 1.3)


func _happen(fx: FxLayer, pair: int, at: Vector2, how: int) -> void:
	var spot: Vector3 = RoomSpace.world(at.x, at.y, 0.6)
	match pair:
		PairCatalog.Pair.SPARK:
			fx.hit(spot, 0.8, SPARK, FxLayer.Hit.SPARKS, 0.3)
		PairCatalog.Pair.TRACK:
			fx.hit(spot, 1.0, PAINTS[how], FxLayer.Hit.SPLAT, 0.4)
			fx.burst(spot, PAINTS[how], 12, 2.8, 1.4)
		PairCatalog.Pair.POT:
			fx.ring(RoomSpace.world(at.x, at.y, 0.07), 0.8, GLOW, 0.5)
			fx.hit(spot, 0.8, Color("d8cdbb"), FxLayer.Hit.CLOUD, 0.5)
		PairCatalog.Pair.WHIP:
			fx.ring(RoomSpace.world(at.x, at.y, 0.1), 0.9, Color("9fb4c4"), 0.35)
			fx.hit(spot, 0.7, Color("e8eef2"), FxLayer.Hit.STAR, 0.26)
		PairCatalog.Pair.CATCH:
			fx.ring(RoomSpace.world(at.x, at.y, 0.7), 1.3, GameColors.GOLD, 0.5)
			fx.hit(spot + Vector3.UP * 0.4, 0.9, GameColors.GOLD, FxLayer.Hit.STAR, 0.36)
			fx.number(spot + Vector3.UP * 0.5, tr("CATCH_SHOUT"), GameColors.GOLD)


## A crooked line with a bright core, and a star where it strikes: no beam of the robot is blue.
static func _spark(fx: FxLayer, from: Vector3, to: Vector3) -> void:
	fx.streak(from, to, Color("4aa8d8"), 0.3, 0.32, FxLayer.Shape.LIGHTNING)
	fx.streak(from, to, SPARK, 0.07, 0.32, FxLayer.Shape.LASER)
	fx.hit(to, 0.42, SPARK, FxLayer.Hit.SPARKS, 0.3)


func _draw_tracks(pairs: TdPairs, tick: int) -> void:
	var used: int = 0
	for cell: int in pairs.track_until.size() if pairs.has_tracks() else 0:
		var left: float = float(pairs.track_until[cell] - tick)
		if left <= 0.0 or used >= TRACKS:
			continue
		var place: Vector2i = TdGrid.cell_of(cell)
		var turn: Basis = Basis(Vector3.UP, PI * 0.5 * float((place.x * 7 + place.y * 3) % 4))
		_tracks.set_instance_transform(used, Transform3D(turn, RoomSpace.cell_center(place, 0.035)))
		var tone: Color = PAINTS[pairs.track_branch[cell]]
		_tracks.set_instance_color(used, Color(tone, 0.82 * minf(left / FADE, 1.0)))
		used += 1
	_tracks.visible_instance_count = used


func _draw_pots(pots: TdPots, delta: float) -> void:
	var used: int = 0
	for index: int in mini(pots.cells.size(), POTS):
		var cell: int = pots.cells[index]
		var before: float = _grown.get(cell, 0.0)
		var high: float = minf(before + delta * 30.0 / GROW, 1.0)
		_grown[cell] = high
		# The one that closes the way stands taller than one that waits for a foot.
		var size: float = 1.0 if pots.ticks[index] > 0 else 0.66
		var shape: Basis = Basis(Vector3.UP, float(cell)).scaled(
			Vector3(size, size * lerpf(0.25, 1.0, high), size)
		)
		var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), 0.0)
		_pots.set_instance_transform(used, Transform3D(shape, at))
		used += 1
	if used == 0 and not _grown.is_empty():
		_grown.clear()
	_pots.visible_instance_count = used


func _draw_rolls(rolls: TdRolls, alpha: float, delta: float) -> void:
	_turned += delta * 14.0
	var many: int = mini(rolls.count, ROLLS)
	for index: int in many:
		var from: Vector2 = Vector2(rolls.prev_x[index], rolls.prev_y[index])
		var at: Vector2 = from.lerp(Vector2(rolls.x[index], rolls.y[index]), alpha)
		var turn: Basis = Basis(Vector3(0.8, 0.0, 0.6), _turned)
		_rolls.set_instance_transform(index, Transform3D(turn, RoomSpace.world(at.x, at.y, 0.3)))
	_rolls.visible_instance_count = many


## The marble a top whipped on: big glass with a white band, so the turning is seen.
static func _glass_marble() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WAX)
	kit.ball(Vector3.ZERO, Vector3.ONE * 0.31, GLASS.lightened(0.1), 16, 10)
	kit.cylinder(Vector3.ZERO, 0.318, 0.12, Color("fbf6ea"), 18)
	return kit.commit()


## Two rails and the sleepers between them, painted on the rug: a cross, because a cell can be
## passed in two ways and the corners have to meet.
static func _stripe_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WAX)
	kit.cylinder(Vector3.ZERO, 0.36, 0.01, Color.WHITE, 16, 0.34)
	for drop: int in 6:
		var angle: float = TAU * float(drop) / 6.0 + 0.3
		var out: float = 0.34 + 0.05 * float(drop % 3)
		var wide: float = 0.15 + 0.03 * float(drop % 2)
		kit.cylinder(
			Vector3(cos(angle) * out, 0.0, sin(angle) * out), wide, 0.01, Color.WHITE, 12, wide
		)
	return kit.commit()


## A belly, a neck and a rim that still glows.
static func pot_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	var belly: Array[Vector2] = [
		Vector2(0.0, 0.0),
		Vector2(0.24, 0.0),
		Vector2(0.4, 0.2),
		Vector2(0.43, 0.38),
		Vector2(0.34, 0.6),
		Vector2(0.23, 0.72),
		Vector2(0.24, 0.8)
	]
	kit.turned(Vector3.ZERO, belly, POT, 20)
	var band: Array[Vector2] = [Vector2(0.425, 0.3), Vector2(0.445, 0.34), Vector2(0.425, 0.39)]
	kit.turned(Vector3.ZERO, band, POT.darkened(0.4), 20)
	kit.finish(MeshKit.Finish.LAMP)
	var rim: Array[Vector2] = [
		Vector2(0.23, 0.79), Vector2(0.3, 0.83), Vector2(0.28, 0.88), Vector2(0.2, 0.85)
	]
	kit.turned(Vector3.ZERO, rim, GLOW, 20)
	kit.finish(MeshKit.Finish.STONE)
	kit.cylinder(Vector3(0.0, 0.8, 0.0), 0.21, 0.02, Color("1c0f0a"), 16)
	return kit.commit()


func _add(multi: MultiMesh, mesh: Mesh, capacity: int, material: Material) -> void:
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = capacity
	for index: int in capacity:
		multi.set_instance_color(index, Color.WHITE)
	multi.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)
