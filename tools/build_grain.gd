extends SceneTree
## Paints the one texture of the game, assets/textures/grain.png: four kinds of wear that tile in
## both directions. The shaders of the room read it instead of working out noise for every pixel.
## R: soft blotches, G: fine grain, B: thin scratches, A: fibres of wood that run along v.
## Run: tools\build_grain.cmd

const SIZE: int = 512
const PATH: String = "res://assets/textures/grain.png"
const SCRATCHES: int = 90


func _init() -> void:
	var blotches: PackedFloat32Array = _layers(3, 3, 5, 11)
	var fine: PackedFloat32Array = _layers(48, 48, 3, 23)
	var fibres: PackedFloat32Array = _layers(40, 3, 3, 37)
	var scratched: PackedFloat32Array = _scratches()
	var image: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y: int in SIZE:
		for x: int in SIZE:
			var at: int = y * SIZE + x
			# Never quite 0: importers may repaint pixels without any alpha.
			var fibre: float = clampf(fibres[at], 0.02, 1.0)
			image.set_pixel(x, y, Color(blotches[at], fine[at], scratched[at], fibre))
	var error: int = image.save_png(PATH)
	print("GRAIN: ", error_string(error))
	quit(error)


## Noise in octaves whose lattice closes at the edges, stretched to the whole range from 0 to 1.
func _layers(wide: int, high: int, octaves: int, first: int) -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(SIZE * SIZE)
	var weight: float = 1.0
	for octave: int in octaves:
		var columns: int = wide << octave
		var rows: int = high << octave
		var random: RandomNumberGenerator = RandomNumberGenerator.new()
		random.seed = first + octave
		var lattice: PackedFloat32Array = PackedFloat32Array()
		for index: int in columns * rows:
			lattice.append(random.randf())
		for y: int in SIZE:
			var down: float = float(y) / float(SIZE) * float(rows)
			var row: int = int(down)
			var v: float = smoothstep(0.0, 1.0, down - float(row))
			var next: int = (row + 1) % rows
			for x: int in SIZE:
				var right: float = float(x) / float(SIZE) * float(columns)
				var column: int = int(right)
				var u: float = smoothstep(0.0, 1.0, right - float(column))
				var other: int = (column + 1) % columns
				var top: float = lerpf(
					lattice[row * columns + column], lattice[row * columns + other], u
				)
				var low: float = lerpf(
					lattice[next * columns + column], lattice[next * columns + other], u
				)
				result[y * SIZE + x] += lerpf(top, low, v) * weight
		weight *= 0.5
	var least: float = INF
	var most: float = -INF
	for value: float in result:
		least = minf(least, value)
		most = maxf(most, value)
	for index: int in result.size():
		result[index] = (result[index] - least) / (most - least)
	return result


## Straight thin lines of any length and direction, some deep and most of them faint.
func _scratches() -> PackedFloat32Array:
	var result: PackedFloat32Array = PackedFloat32Array()
	result.resize(SIZE * SIZE)
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 5
	for line: int in SCRATCHES:
		var at: Vector2 = Vector2(random.randf(), random.randf()) * float(SIZE)
		var way: Vector2 = Vector2.RIGHT.rotated(random.randf() * TAU)
		var long: int = random.randi_range(30, 190)
		var deep: float = 0.25 + 0.75 * pow(random.randf(), 2.0)
		way = way.rotated(-0.0008 * float(long))
		for step: int in long * 2:
			var share: float = float(step) / float(long * 2)
			var power: float = deep * sin(share * PI)
			var spot: Vector2 = at + way.rotated(share * 0.12) * float(step) * 0.5
			for side: int in 2:
				var x: int = posmod(int(spot.x) + side, SIZE)
				var y: int = posmod(int(spot.y), SIZE)
				var index: int = y * SIZE + x
				var part: float = 1.0 - absf(spot.x - floorf(spot.x) - float(side))
				result[index] = maxf(result[index], power * part)
	return result
