class_name CardLayer
extends Node3D
## What the card of a wave puts into the room (TdAct): chalk rings, the two ends of a tunnel,
## torches, a lock and the way around the rug, a thread, and the dark. In the build phase all of
## it lies there already, so the player builds for it.

const CHALK: Color = Color("d9d3c4")
const WARM: Color = Color("d8a24a")
const THREAD: Color = Color("e6dfcc")
const EARTH: Color = Color("4a3524")
const IRON: Color = Color("3a3f45")
const BRASS: Color = Color("a8843c")
## The dark comes and goes this fast, a share of it in a second.
const DUSK: float = 0.8
const DOTS: int = 80
const THREADS: int = 40
## The thread hangs as high as EnemyLayer lifts who walks on it.
const THREAD_HIGH: float = EnemyLayer.BALLOON_HIGH

var _act: TdAct
var _marked: Vector2i = Vector2i(-1, -1)
var _rings: Array[MeshInstance3D] = []
var _torches: Array[Node3D] = []
var _ends: Array[Node3D] = []
var _lock: Node3D = Node3D.new()
var _padlock: Node3D = Node3D.new()
var _halo: MeshInstance3D
var _dots: MultiMesh = MultiMesh.new()
var _thread: MultiMesh = MultiMesh.new()
var _gloom: PackedFloat32Array = PackedFloat32Array()
var _deepest: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	_gloom.resize(TdGrid.SIZE)
	for index: int in MovingDayAct.RINGS:
		_rings.append(_circle(MovingDayAct.RADIUS, CHALK, 0.05))
	for index: int in LightsOutAct.TORCHES:
		_torches.append(_torch())
	for index: int in 2:
		var end: Node3D = Node3D.new()
		var mound: MeshInstance3D = RoomDecor.add(end, _mound_mesh(), GameMaterials.surface())
		mound.name = "Mound"
		var mark: MeshInstance3D = RoomDecor.add(end, _cross_mesh(), GameMaterials.surface())
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(end)
		_ends.append(end)
	RoomDecor.add(_lock, _bar_mesh(), GameMaterials.surface())
	RoomDecor.add(_padlock, _lock_mesh(), GameMaterials.surface())
	_padlock.position = Vector3(0.0, 0.7, 0.0)
	_padlock.top_level = true
	_lock.add_child(_padlock)
	add_child(_lock)
	_halo = _circle(0.62, WARM, 0.0)
	_strew(_dots, DOTS, Vector3(0.09, 0.012, 0.24), CHALK)
	_strew(_thread, THREADS, Vector3(0.022, 0.022, 1.0), THREAD)
	_hide_all()


## Shows what the card of the wave that comes or runs needs. Called when the room is drawn anew.
func sync(sim: TdSim) -> void:
	_act = sim.cards.act
	_hide_all()
	if _act is MovingDayAct:
		var moving: MovingDayAct = _act
		for index: int in mini(moving.rings.size(), _rings.size()):
			_rings[index].position = _at(moving.rings[index], 0.03)
			_rings[index].visible = true
	elif _act is LightsOutAct:
		var lights: LightsOutAct = _act
		for index: int in mini(lights.torches.size(), _torches.size()):
			_torches[index].position = _at(lights.torches[index], 0.0)
			_torches[index].visible = true
	elif _act is TunnelAct:
		_lay_tunnel(_act as TunnelAct)
	elif _act is LocksmithAct:
		var smith: LocksmithAct = _act
		_lock_up(sim, smith.locked_hole())
		_lock.visible = not smith.is_open
		_lay_dots(smith.way)
	elif sim.cards.shut_hole() >= 0:
		_lock_up(sim, sim.cards.shut_hole())


## Hangs the bar and the padlock before a hole.
func _lock_up(sim: TdSim, hole: int) -> void:
	_lock.visible = true
	_lock.position = _at(TdAct.outside(sim.grid, hole), 0.0)
	var out: Vector2i = RoomCatalog.outside(sim.grid.entries[hole])
	_lock.basis = Basis.looking_at(Vector3(float(out.x), 0.0, float(out.y)), Vector3.UP)
	_padlock.position = _lock.position + Vector3(0.0, 0.75, 0.0)
	_face_player(_padlock)


## Writes the dark into the map of the room, blue. Returns false when it stayed as it was.
func shade(sim: TdSim, map: Image, delta: float) -> bool:
	var dark: PackedByteArray = sim.combat.dark
	if dark.is_empty() and _deepest <= 0.0:
		return false
	var step: float = delta * DUSK
	var changed: bool = false
	_deepest = 0.0
	for index: int in TdGrid.SIZE:
		var wanted: float = 0.0 if dark.is_empty() else float(dark[index])
		var now: float = move_toward(_gloom[index], wanted, step)
		if now != _gloom[index]:
			_gloom[index] = now
			changed = true
		_deepest = maxf(_deepest, now)
	if changed:
		# With the lights out the whole room is dark, under the moth only its half of the rug.
		var around: float = _deepest if _act is LightsOutAct else minf(_deepest, 0.01)
		RenderingServer.global_shader_parameter_set(&"gloom", around)
		paint(map)
	return changed


func paint(map: Image) -> void:
	for index: int in TdGrid.SIZE:
		var cell: Vector2i = TdGrid.cell_of(index)
		var before: Color = map.get_pixelv(cell)
		map.set_pixelv(cell, Color(before.r, before.g, _gloom[index]))


func update(sim: TdSim, layer: EnemyLayer, delta: float) -> void:
	_time += delta
	layer.on_thread.clear()
	_thread.visible_instance_count = 0
	_halo.visible = false
	if _act is WeaverAct:
		_spin(sim, _act as WeaverAct, layer)
	elif _act is TunnelAct:
		_dig(_act as TunnelAct, delta)
	elif _act is LocksmithAct:
		var smith: LocksmithAct = _act
		var works: float = smith.worked()
		_lock.visible = not smith.is_open
		if works > 0.0 and not Juice.reduced_motion:
			_face_player(_padlock)
			_padlock.rotate_object_local(Vector3.BACK, sin(_time * 11.0) * 0.12)
	elif _act is ParadeAct:
		var parade: ParadeAct = _act
		if parade.beats and parade.drummer >= 0:
			_ring_under(layer.spot(parade.drummer), 1.0 + 0.05 * sin(_time * 6.0))
	elif _act is TwinsAct:
		var pair: TwinsAct = _act
		if pair.ticks > 0 and pair.twins.size() == 1:
			# It closes in while the other one is brought back.
			var left: float = float(pair.ticks) / (TwinsAct.SECONDS / TdAct.DT)
			_ring_under(layer.spot(pair.twins[0]), 0.9 + 1.6 * left)


## The keyhole looks at whoever sits before the screen, from whichever side the room is seen.
func _face_player(thing: Node3D) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		thing.basis = Basis.looking_at(thing.global_position - camera.global_position, Vector3.UP)


func _ring_under(at: Vector3, size: float) -> void:
	_halo.visible = true
	_halo.position = Vector3(at.x, 0.04, at.z)
	_halo.scale = Vector3.ONE * size


## The thread from the hole over everybody who walks on it to the weaver.
func _spin(sim: TdSim, weave: WeaverAct, layer: EnemyLayer) -> void:
	if weave.weaver < 0:
		return
	layer.on_thread[weave.weaver] = true
	for slot: int in weave.followers():
		layer.on_thread[slot] = true
	var from: Vector3 = _at(TdAct.outside(sim.grid, weave.card.door), THREAD_HIGH)
	var to: Vector3 = layer.spot(weave.weaver)
	to.y = THREAD_HIGH
	var way: Vector3 = to - from
	var pieces: int = clampi(ceili(way.length()), 1, THREADS)
	if way.length() < 0.1:
		return
	var turn: Basis = Basis.looking_at(way, Vector3.UP)
	turn = turn.scaled_local(Vector3(1.0, 1.0, way.length() / float(pieces)))
	for piece: int in pieces:
		var middle: Vector3 = from + way * ((float(piece) + 0.5) / float(pieces))
		_thread.set_instance_transform(piece, Transform3D(turn, middle))
	_thread.visible_instance_count = pieces


## The marks are chalk crosses until the cricket opens them.
func _lay_tunnel(tunnel: TunnelAct) -> void:
	if tunnel.from.x < 0:
		return
	for index: int in 2:
		var cell: Vector2i = tunnel.from if index == 0 else tunnel.to
		_ends[index].position = RoomSpace.cell_center(cell)
		_ends[index].visible = true
	var line: PackedVector2Array = [TdAct.middle(tunnel.from), TdAct.middle(tunnel.to)]
	_lay_dots(line)
	_dig(tunnel, 1.0)


func _dig(tunnel: TunnelAct, delta: float) -> void:
	for index: int in 2:
		var mound: Node3D = _ends[index].get_node(^"Mound")
		var wanted: float = tunnel.dug() if index == 0 else floorf(tunnel.dug())
		if tunnel.mole < 0:
			wanted = 0.0
		var size: float = move_toward(mound.scale.x, maxf(wanted, 0.01), delta * 2.5)
		mound.scale = Vector3.ONE * size
		mound.visible = size > 0.02


## Short chalk strokes along a line of points.
func _lay_dots(points: PackedVector2Array) -> void:
	var used: int = 0
	for index: int in range(1, points.size()):
		var from: Vector3 = _at(points[index - 1], 0.03)
		var way: Vector3 = _at(points[index], 0.03) - from
		var many: int = floori(way.length() / 0.5)
		for step: int in many:
			if used >= DOTS:
				break
			var spot: Vector3 = from + way * ((float(step) + 0.5) / float(many))
			_dots.set_instance_transform(used, Transform3D(Basis.looking_at(way, Vector3.UP), spot))
			used += 1
	_dots.visible_instance_count = used


func _hide_all() -> void:
	for node: Node3D in _rings:
		node.visible = false
	for node: Node3D in _torches + _ends:
		node.visible = false
	_lock.visible = false
	_dots.visible_instance_count = 0
	_thread.visible_instance_count = 0


static func _at(point: Vector2, high: float) -> Vector3:
	return RoomSpace.world(point.x, point.y, high)


func _circle(radius: float, color: Color, fill: float) -> MeshInstance3D:
	var circle: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	circle.mesh = plane
	var material: ShaderMaterial = GameMaterials.ring(color, fill, true)
	material.set_shader_parameter("outline", 1.0 / radius)
	circle.material_override = material
	circle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	circle.visible = false
	add_child(circle)
	return circle


func _strew(multi: MultiMesh, capacity: int, size: Vector3, color: Color) -> void:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.LAMP)
	kit.box(Vector3.ZERO, size, color.darkened(0.55))
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = kit.commit()
	multi.instance_count = capacity
	multi.visible_instance_count = 0
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.multimesh = multi
	instance.material_override = GameMaterials.surface()
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(instance)


## A tin torch that stands on its end and throws its light down around it.
func _torch() -> Node3D:
	var torch: Node3D = Node3D.new()
	RoomDecor.add(torch, _torch_mesh(), GameMaterials.surface())
	var light: MeshInstance3D = MeshInstance3D.new()
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2.ONE * LightsOutAct.RADIUS * 2.4
	light.mesh = plane
	var glow: ShaderMaterial = GameMaterials.glow(Color("6b4a20"), true)
	light.material_override = glow
	light.position.y = 0.05
	torch.add_child(light)
	add_child(torch)
	return torch


static func _torch_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STEEL)
	kit.rod(Vector3(-0.34, 0.12, 0.0), Vector3(0.1, 0.12, 0.0), 0.085, 0.085, Color("6a2a22"), 14)
	for ring: float in [-0.28, -0.08]:
		kit.rod(Vector3(ring, 0.12, 0.0), Vector3(ring + 0.04, 0.12, 0.0), 0.094, 0.094, BRASS, 14)
	kit.rod(Vector3(0.1, 0.12, 0.0), Vector3(0.28, 0.14, 0.0), 0.09, 0.15, Color("8f959c"), 16)
	kit.finish(MeshKit.Finish.LAMP)
	kit.ball(Vector3(0.28, 0.14, 0.0), Vector3(0.03, 0.13, 0.13), Color("ffd890"), 14, 7)
	return kit.commit()


## Thrown up earth around a black hole.
static func _mound_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	for clod: int in 15:
		var a: float = TAU * float(clod) / 15.0
		var out: float = 0.4 + 0.04 * float(clod % 3)
		var size: float = 0.12 + 0.025 * float((clod * 7) % 4)
		kit.ball(
			Vector3(cos(a) * out, 0.03, sin(a) * out),
			Vector3(size, size * 0.8, size),
			EARTH.lightened(0.04 * float(clod % 4)),
			8,
			5
		)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.cylinder(Vector3(0.0, 0.05, 0.0), 0.36, 0.03, Color("070606"), 18)
	return kit.commit()


## A cross of chalk where the earth will open.
static func _cross_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.LAMP)
	for side: float in [-1.0, 1.0]:
		kit.box(
			Vector3(0.0, 0.025, 0.0),
			Vector3(0.1, 0.012, 0.8),
			CHALK.darkened(0.25),
			Basis(Vector3.UP, side * PI * 0.25)
		)
	return kit.commit()


## Two posts and a bar across the hole.
static func _bar_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STEEL)
	for side: float in [-1.0, 1.0]:
		kit.rod(
			Vector3(side * 0.62, 0.0, 0.0), Vector3(side * 0.62, 0.95, 0.0), 0.07, 0.07, IRON, 8
		)
	kit.rod(Vector3(-0.74, 0.86, 0.0), Vector3(0.74, 0.86, 0.0), 0.055, 0.055, IRON, 8)
	return kit.commit()


## A brass padlock that hangs there, its keyhole along +z.
static func _lock_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STEEL)
	for part: int in 10:
		var a: float = PI * float(part) / 10.0
		var b: float = PI * float(part + 1) / 10.0
		kit.rod(
			Vector3(cos(a) * 0.2, 0.14 + sin(a) * 0.26, 0.0),
			Vector3(cos(b) * 0.2, 0.14 + sin(b) * 0.26, 0.0),
			0.05,
			0.05,
			Color("8f959c"),
			7
		)
	kit.finish(MeshKit.Finish.BRASS)
	kit.bevel_box(Vector3(0.0, -0.12, 0.0), Vector3(0.64, 0.54, 0.2), 0.05, BRASS)
	kit.finish(MeshKit.Finish.CLOTH)
	kit.ball(Vector3(0.0, -0.06, 0.1), Vector3(0.075, 0.075, 0.02), Color("0b0908"), 10, 5)
	kit.box(Vector3(0.0, -0.19, 0.1), Vector3(0.06, 0.18, 0.03), Color("0b0908"))
	return kit.commit()
