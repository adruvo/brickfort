class_name HeapLight
extends MultiMeshInstance3D
## Where many bugs stand on one spot, the floor under them is a little lighter: dark bodies on a
## dark floor were one black mass. It comes and goes slowly, one draw call for the whole rug.

## A heap of so many bugs begins to shine, and with so many it is as light as it gets.
const FROM: float = 1.0
const FULL: float = 5.0
const STRONGEST: float = 0.72
const SPEED: float = 1.6
const SIZE: float = 2.1
## Over the puddles of jam, which are dark too.
const HEIGHT: float = 0.075
## Dark water has no pale floor: there the light lies on it, already under a single bug.
const WET_LEAST: float = 1.0
const WET_SIZE: float = 1.15
const WET_HEIGHT: float = WaterLayer.HIGH + 0.02
const WET_TINT: Color = Color("afc6be")
const LIGHT: Shader = preload("res://src/game/shaders/heap_light.gdshader")
## By RoomCatalog.Room, after the color of the floor.
const TINTS: Array[Color] = [
	Color("e8cfa2"),
	Color("ead9b8"),
	Color("d5dfdc"),
	Color("e6d3ac"),
	Color("e4cfa4"),
	Color("e2d2ac")
]

var _strength: PackedFloat32Array = PackedFloat32Array()
var _tint: Color


func _init(room: int = 0) -> void:
	name = "HeapLight"
	_tint = TINTS[clampi(room, 0, TINTS.size() - 1)]
	_strength.resize(TdGrid.SIZE)
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(SIZE, SIZE)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = plane
	multimesh.instance_count = TdGrid.SIZE
	multimesh.visible_instance_count = 0
	material_override = GameMaterials.special(LIGHT, {})
	# After the water, which is seen through too.
	material_override.render_priority = 1
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## many: how many bugs stand in every cell (BugCrowd). grid says where the water stands.
func show_heaps(many: PackedInt32Array, delta: float, grid: TdGrid = null) -> void:
	var used: int = 0
	var water: bool = grid != null and grid.has_water
	for cell: int in TdGrid.SIZE:
		var wanted: float = clampf((float(many[cell]) - FROM) / (FULL - FROM), 0.0, 1.0)
		var wet: bool = water and grid.water[cell] != 0
		if wet and many[cell] > 0:
			wanted = maxf(wanted, WET_LEAST)
		var now: float = _strength[cell]
		if now == 0.0 and wanted == 0.0:
			continue
		now = move_toward(now, wanted, delta * SPEED)
		_strength[cell] = now
		var high: float = WET_HEIGHT if wet else HEIGHT
		var at: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(cell), high)
		var size: Vector3 = Vector3.ONE * (WET_SIZE if wet else 1.0)
		multimesh.set_instance_transform(used, Transform3D(Basis.from_scale(size), at))
		var tone: Color = WET_TINT if wet else _tint
		multimesh.set_instance_color(used, Color(tone, now * STRONGEST))
		used += 1
	multimesh.visible_instance_count = used


## How light the floor of a cell is, 0 to 1.
func strength(cell: int) -> float:
	return _strength[cell]
