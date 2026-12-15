class_name EntryLayer
extends Node3D
## Where the bugs come in: a red ring with a dark rim on the edge of the rug and an arrow
## that nudges onto it, one per open entry. Without it the bugs walked out of the bed or
## a door that the tray or the top bar hides, and a new player had to guess where the way
## starts. A door that opens later pops in with the wave that uses it.

const RED: Color = Color("ff4a3a")
const PALE: Color = Color("fff3e6")
## How far the marker sits outside the entry cell, in cells.
const OUT: float = 0.95
const PULSE_SPEED: float = 3.2

var _marks: Array[Node3D] = []
var _rings: Array[MeshInstance3D] = []
var _arrows: Array[MeshInstance3D] = []
var _ways: Array[Vector3] = []
var _shown: Array[bool] = []
var _grow: Array[float] = []
var _time: float = 0.0
## 1 while a wave runs: the markers step back like the bricks.
var _calm: float = 0.0


func _ready() -> void:
	var arrow_mesh: ArrayMesh = _arrow_mesh()
	for entry: int in TdGrid.ENTRY_COUNT:
		var mark: Node3D = Node3D.new()
		mark.visible = false
		add_child(mark)
		var ring: MeshInstance3D = MeshInstance3D.new()
		var plane: PlaneMesh = PlaneMesh.new()
		plane.size = Vector2(1.9, 1.9)
		ring.mesh = plane
		var material: ShaderMaterial = GameMaterials.ring(RED, 0.34)
		material.set_shader_parameter("outline", 1.0)
		ring.material_override = material
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.position.y = 0.035
		mark.add_child(ring)
		var arrow: MeshInstance3D = MeshInstance3D.new()
		arrow.mesh = arrow_mesh
		arrow.material_override = GameMaterials.plastic()
		arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mark.add_child(arrow)
		_marks.append(mark)
		_rings.append(ring)
		_arrows.append(arrow)
		_ways.append(Vector3.BACK)
		_shown.append(false)
		_grow.append(1.0)


## Puts a marker on every entry the bugs of this wave use. animate: a new one pops in.
func sync(grid: TdGrid, open: Array[int], animate: bool = true) -> void:
	for entry: int in TdGrid.ENTRY_COUNT:
		var active: bool = open.has(entry) and entry < grid.entries.size()
		var mark: Node3D = _marks[entry]
		if active:
			var cell: Vector2i = grid.entries[entry]
			var out: Vector2i = RoomCatalog.outside(cell)
			var way: Vector3 = Vector3(-float(out.x), 0.0, -float(out.y))
			_ways[entry] = way
			mark.position = RoomSpace.cell_center(cell) - way * OUT
			mark.basis = Basis.looking_at(way, Vector3.UP)
			if not _shown[entry]:
				_grow[entry] = 0.0 if animate and not Juice.reduced_motion else 1.0
		mark.visible = active
		_shown[entry] = active


## Index of the entries that show a marker, for the playtest.
func shown() -> Array[int]:
	var result: Array[int] = []
	for entry: int in _shown.size():
		if _shown[entry]:
			result.append(entry)
	return result


func update(delta: float, fighting: bool) -> void:
	_time += delta
	_calm = move_toward(_calm, 1.0 if fighting else 0.0, delta * 2.0)
	var beat: float = 0.0 if Juice.reduced_motion else sin(_time * PULSE_SPEED)
	for entry: int in _marks.size():
		if not _shown[entry]:
			continue
		_grow[entry] = minf(_grow[entry] + delta * 2.5, 1.0)
		var pop: float = (
			Tween.interpolate_value(0.0, 1.0, _grow[entry], 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
			if _grow[entry] < 1.0
			else 1.0
		)
		var size: float = lerpf(1.0, 0.8, _calm) * pop
		_rings[entry].scale = Vector3.ONE * size * (1.0 + 0.06 * beat)
		# The arrow walks onto the rug and fades back while a wave runs.
		_arrows[entry].position = Vector3(0.0, 0.0, -0.18 - 0.16 * beat)
		_arrows[entry].scale = Vector3.ONE * pop * lerpf(1.0, 0.0001, _calm)
		_arrows[entry].visible = _calm < 0.99


## A flat red chevron with a pale edge that points along -z (the way onto the rug).
static func _arrow_mesh() -> ArrayMesh:
	var kit: MeshKit = MeshKit.new()
	for side: float in [-1.0, 1.0]:
		var turn: Basis = Basis(Vector3.UP, side * 0.72)
		var center: Vector3 = Vector3(side * 0.27, 0.0, 0.0)
		kit.box(center + Vector3(0.0, 0.06, 0.0), Vector3(0.28, 0.08, 0.84), PALE, turn)
		kit.box(center + Vector3(0.0, 0.11, 0.0), Vector3(0.18, 0.06, 0.74), RED, turn)
	return kit.commit()
