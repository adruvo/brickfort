class_name WhimLayer
extends Node3D
## What the whims of the house (WhimCatalog) put on the rug: the biscuit and the crumbs on the backs
## of those who had theirs, the scent where the last bugs fell, and a sign over the toys that
## drowse or quarrel.

const CRUMBS: int = 96
const SIGN_SIZE: float = 0.72
const SIGN_HIGH: float = 1.7
const CRUMB: Color = Color("c08a4a")
const STAIN: Color = Color("6d2f3a")

var signs: MultiMesh = MultiMesh.new()
var stains: MultiMesh = MultiMesh.new()

var _crumbs: MultiMesh = MultiMesh.new()
var _biscuit: MeshInstance3D = MeshInstance3D.new()


func _ready() -> void:
	var card: QuadMesh = QuadMesh.new()
	card.size = Vector2.ONE * SIGN_SIZE
	var moon: ShaderMaterial = GameMaterials.moon_sign()
	moon.render_priority = 4
	_add(signs, card, WaterMarks.SIGNS, moon)
	_add(stains, _stain(), WhimCatalog.SCENT_CELLS, GameMaterials.surface())
	_add(_crumbs, _crumb(), CRUMBS, GameMaterials.surface())
	_biscuit.mesh = biscuit()
	_biscuit.material_override = GameMaterials.surface()
	_biscuit.visible = false
	add_child(_biscuit)


func sync(sim: TdSim) -> void:
	visible = not sim.plan.whims.is_empty()
	if not visible:
		return
	_biscuit.visible = sim.grid.plate >= 0
	if _biscuit.visible:
		_biscuit.position = RoomSpace.cell_center(TdGrid.cell_of(sim.grid.plate), 0.0)
	var shown: int = 0
	for tower: TdTower in sim.combat.towers:
		if tower.off and shown < WaterMarks.SIGNS:
			var at: Vector3 = RoomSpace.cell_center(tower.cell, SIGN_HIGH)
			var asleep: bool = sim.combat.moonlight and TdWhims.drowses(sim.grid, tower.cell)
			signs.set_instance_transform(shown, Transform3D(Basis.IDENTITY, at))
			signs.set_instance_custom_data(shown, Color(float(not asleep), 0.0, 0.0))
			shown += 1
	signs.visible_instance_count = shown
	shown = 0
	for cell: int in sim.grid.scent.size():
		if sim.grid.scent[cell] == 0 or shown >= WhimCatalog.SCENT_CELLS:
			continue
		var turn: Basis = Basis(Vector3.UP, float(cell % 5) * 1.3)
		var place: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), 0.016)
		stains.set_instance_transform(shown, Transform3D(turn, place))
		shown += 1
	stains.visible_instance_count = shown


## The crumbs ride along.
func update(sim: TdSim, alpha: float) -> void:
	if not visible or sim.grid.plate < 0:
		return
	var shown: int = 0
	var bugs: TdEnemies = sim.enemies
	for slot: int in bugs.alive.size():
		if bugs.alive[slot] == 0 or shown >= CRUMBS or not TdWhims.has_crumb(bugs, slot):
			continue
		var x: float = lerpf(bugs.prev_x[slot], bugs.x[slot], alpha)
		var y: float = lerpf(bugs.prev_y[slot], bugs.y[slot], alpha)
		var high: float = EnemyModels.DRAW_HEIGHT[bugs.kind[slot]] + 0.06
		var turn: Basis = Basis(Vector3.UP, float(slot) * 0.9)
		_crumbs.set_instance_transform(shown, Transform3D(turn, RoomSpace.world(x, y, high)))
		shown += 1
	_crumbs.visible_instance_count = shown


## A round tin-baked biscuit with a rim of teeth, holes in rows and a bite taken out of it.
static func biscuit() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	var dough: Color = Color("b98143")
	kit.cylinder(Vector3(0.0, 0.06, 0.0), 0.4, 0.12, dough, 28)
	kit.cylinder(Vector3(0.0, 0.125, 0.0), 0.34, 0.02, dough.lightened(0.16), 28)
	for tooth: int in 20:
		var a: float = TAU * float(tooth) / 20.0
		var at: Vector3 = Vector3(cos(a) * 0.4, 0.06, sin(a) * 0.4)
		kit.cylinder(at, 0.052, 0.11, dough.darkened(0.12), 8)
	for row: int in range(-1, 2):
		for place: int in range(-1, 2):
			var hole: Vector3 = Vector3(float(place) * 0.15, 0.137, float(row) * 0.15)
			kit.cylinder(hole, 0.026, 0.008, Color("4a2c14"), 8)
	for piece: int in 7:
		var a: float = 0.5 + float(piece) * 0.33
		var far: float = 0.47 + 0.05 * float(piece % 3)
		var size: Vector3 = Vector3(0.05, 0.04, 0.04) * (1.0 + 0.4 * float(piece % 2))
		kit.box(
			Vector3(cos(a) * far, 0.02, sin(a) * far),
			size,
			dough.lightened(0.08),
			Basis(Vector3.UP, a * 3.0)
		)
	return kit.commit()


static func _crumb() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.STONE)
	kit.box(Vector3.ZERO, Vector3(0.17, 0.1, 0.13), CRUMB)
	kit.box(
		Vector3(0.05, 0.05, 0.02),
		Vector3(0.09, 0.06, 0.09),
		CRUMB.lightened(0.2),
		Basis(Vector3.UP, 0.6)
	)
	return kit.commit()


## A dark splash with drops around it: somebody fell here, and the others know.
static func _stain() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	kit.finish(MeshKit.Finish.WAX)
	kit.ball(Vector3.ZERO, Vector3(0.27, 0.01, 0.23), STAIN, 14, 4)
	for drop: int in 7:
		var a: float = float(drop) * TAU / 7.0 + 0.3 * float(drop % 2)
		var far: float = 0.33 + 0.05 * float(drop % 3)
		var size: float = 0.07 - 0.012 * float(drop % 3)
		kit.ball(Vector3(cos(a) * far, 0.0, sin(a) * far), Vector3(size, 0.01, size), STAIN, 8, 4)
	return kit.commit()


func _add(many: MultiMesh, mesh: Mesh, count: int, material: Material) -> void:
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_custom_data = many == signs
	many.mesh = mesh
	many.instance_count = count
	many.visible_instance_count = 0
	var shape: MultiMeshInstance3D = MultiMeshInstance3D.new()
	shape.multimesh = many
	shape.material_override = material
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape.custom_aabb = AABB(Vector3(-12.0, -1.0, -12.0), Vector3(24.0, 6.0, 24.0))
	add_child(shape)
