class_name PlaytestHeaps
extends PlaytestRoad
## Heaps of bugs in the middle of a run, with a kit of six in every room: the moment of a wave with
## the most bugs on one spot, in color and in grey, and how much of the bodies is too close to what
## lies behind them (tools\autoplay.cmd 1280x800 heaps). Stricter than grey: thicker heaps.

const PAINT: String = """
	if (paint > 0.5 && limb < 0.5) {
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		EMISSION = paint < 1.5 ? vec3(1.0) : (paint < 2.5 ? vec3(0.0) : name);
	}
"""
## A color of its own for every body.
const NAMES: String = """
	name = vec3(mod(float(INSTANCE_ID), 5.0), mod(float(INSTANCE_ID / 5), 5.0), 0.0) / 5.0;
	name.b = fract(NODE_POSITION_WORLD.x * 0.37 + float(INSTANCE_ID) * 0.21);
"""
const HEAP_SEED: int = 4100
const HEAP_BOT: int = 77
const HEAP_WAVES: PackedInt32Array = [10, 12, 14, 17]
## So long before the thickest moment the picture starts, so that everybody found its place.
const HEAP_LEAD: int = 75
const HEAP_NEAR: float = 0.7
## So much of the bodies may be hard to see at most, in every room.
const HEAP_CLOSE: float = 0.12


func _heaps() -> void:
	RunRequest.all_toys = false
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	# After the ending the late bugs walk in every room too.
	MetaProgress.add_record(Save.data, LateBook.RUNS, LateCatalog.EVERY * LateCatalog.COUNT)
	for room: int in RoomCatalog.COUNT:
		await _heap_room(room)


func _heap_room(room: int) -> void:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = HEAP_SEED + room
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	if game.evening.together.page != null:
		UiOverlay.close(game.evening.together.page)
		game.evening.together.page = null
		game.build.blocked = false
	var bot: TdBot = TdBot.new(HEAP_BOT + room, TdBot.Style.MAZER)
	game.sim.lives = 999
	var sums: PackedInt32Array = [0, 0]
	for wave: int in HEAP_WAVES:
		_quiet_waves(game, bot, wave - 1)
		bot.play_build(game.sim)
		game.build.reset()
		game.build.changed.emit()
		var worst: int = _worst_tick(game.sim)
		game.start_wave()
		game.fast_forward(maxi(worst - HEAP_LEAD, 1))
		await _wait(float(HEAP_LEAD) / TdSim.TICKS_PER_SECOND)
		game.hud.end_banner()
		await _heap_seen(game, "%s_w%d" % [RoomCatalog.IDS[room], wave], sums)
		game.fast_forward(9000)
	var share: float = float(sums[1]) / float(maxi(sums[0], 1))
	print("heaps %-8s %2d%% hard to see" % [RoomCatalog.IDS[room], roundi(share * 100.0)])
	_expect(share < HEAP_CLOSE, "heaps in the %s stand out in grey" % RoomCatalog.IDS[room])


## After how many ticks of the next wave most bugs stand on one spot.
func _worst_tick(sim: TdSim) -> int:
	var copy: TdSim = TdSim.from_dict(sim.to_dict())
	copy.start_wave()
	var best: int = 0
	var worst: int = 0
	var ticks: int = 0
	while copy.phase == TdSim.Phase.WAVE:
		copy.step()
		copy.events.clear()
		ticks += 1
		var here: int = _heap_size(copy.enemies) if ticks % 10 == 0 else 0
		if here > worst:
			worst = here
			best = ticks
	print("heap of %d after %d ticks" % [worst, best])
	return best


## Most living bugs within HEAP_NEAR cells of one of them.
func _heap_size(bugs: TdEnemies) -> int:
	var most: int = 0
	for one: int in bugs.count:
		var near: int = 0
		for two: int in bugs.count:
			if bugs.alive[one] == 0 or bugs.alive[two] == 0:
				continue
			var off: Vector2 = Vector2(bugs.x[one] - bugs.x[two], bugs.y[one] - bugs.y[two])
			near += int(off.length_squared() < HEAP_NEAR * HEAP_NEAR)
		most = maxi(most, near)
	return most


func _heap_seen(game: Game, label: String, sums: PackedInt32Array) -> void:
	get_tree().paused = true
	await _judge(game.room.enemies, label, sums)
	get_tree().paused = false


## Counts the pixels of bodies, and those of them too close to the ground behind them. Which pixels
## are bodies the bugs say themselves: once all of them are painted white and once black. The
## ground is the picture without them but with their shadows.
func _judge(layer: EnemyLayer, label: String, sums: PackedInt32Array) -> void:
	var full: Image = await _seen()
	var was: Dictionary[ShaderMaterial, Shader] = _tell_bodies(layer)
	var white: Image = await _painted(was, 1.0)
	var black: Image = await _painted(was, 2.0)
	var names: Image = await _painted(was, 3.0)
	var lines: Dictionary[ShaderMaterial, Material] = {}
	for material: ShaderMaterial in was:
		lines[material] = material.next_pass
		material.next_pass = null
	var bare: Image = await _painted(was, 4.0)
	for material: ShaderMaterial in was:
		material.next_pass = lines[material]
		material.shader = was[material]
	var body: int = 0
	var close: int = 0
	var light: float = 0.0
	var ground: float = 0.0
	for y: int in range(0, full.get_height(), 2):
		for x: int in range(0, full.get_width(), 2):
			if not _is_painted(white, black, Vector2i(x, y)):
				continue
			var here: float = full.get_pixel(x, y).get_luminance()
			var under: float = bare.get_pixel(x, y).get_luminance()
			body += 1
			light += here
			ground += under
			close += int(absf(here - under) < CLOSE)
	sums[0] += body
	sums[1] += close
	var seams: Vector2i = _seams(full, names, white, black)
	var many: float = float(maxi(body, 1))
	print(
		(
			"heap %-18s %5d px, %2d%% hard, %4d seams %2d%% lost, bug %.2f ground %.2f"
			% [
				label,
				body,
				roundi(close / many * 100.0),
				seams.x,
				roundi(100.0 * seams.y / maxi(seams.x, 1)),
				light / many,
				ground / many
			]
		)
	)
	_save_heap(full, label)
	_save_heap(bare, label + "_bare")
	_save_heap(white, label + "_white")
	_save_heap(black, label + "_black")
	full.convert(Image.FORMAT_L8)
	_save_heap(full, label + "_grey")


## Where one body ends and the next begins: how many such places there are, and at how many of them
## nothing says so, no line and no other tone.
func _seams(full: Image, names: Image, white: Image, black: Image) -> Vector2i:
	var found: Vector2i = Vector2i.ZERO
	for y: int in range(4, full.get_height() - 8, 2):
		for x: int in range(4, full.get_width() - 8, 2):
			for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var one: Vector2i = Vector2i(x, y)
				var two: Vector2i = one + way * 4
				if not (_is_painted(white, black, one) and _is_painted(white, black, two)):
					continue
				var off: Color = names.get_pixelv(one) - names.get_pixelv(two)
				if absf(off.r) + absf(off.g) + absf(off.b) < 0.12:
					continue
				var low: float = 1.0
				var high: float = 0.0
				for step: int in range(-2, 7):
					var tone: float = full.get_pixelv(one + way * step).get_luminance()
					low = minf(low, tone)
					high = maxf(high, tone)
				found += Vector2i(1, int(high - low < CLOSE))
	return found


## A pixel that is body all over: a soft edge is half floor by itself.
func _is_painted(white: Image, black: Image, at: Vector2i) -> bool:
	return white.get_pixelv(at).g - black.get_pixelv(at).g > 0.9


## Gives the bugs a shader that can paint their bodies (not their legs) or leave them away. Returns
## the shaders they had.
func _tell_bodies(layer: EnemyLayer) -> Dictionary[ShaderMaterial, Shader]:
	var was: Dictionary[ShaderMaterial, Shader] = {}
	var told: Shader = Shader.new()
	var code: String = GameMaterials.BUG.code
	# Without a path of its own a shader has no neighbours to include.
	code = code.replace('#include "', '#include "res://src/game/shaders/')
	var start: int = code.find("void fragment() {") + "void fragment() {".length()
	code = code.insert(code.rfind("}"), PAINT)
	code = code.insert(start, "if (paint > 3.5 && !IN_SHADOW_PASS) { discard; }")
	code = code.replace("void vertex() {", "void vertex() {\n" + NAMES)
	told.code = code.replace(
		"varying float flash;", "uniform float paint; varying vec3 name; varying float flash;"
	)
	for part: Node in layer.get_children():
		var bugs: MultiMeshInstance3D = part as MultiMeshInstance3D
		var material: ShaderMaterial = bugs.material_override as ShaderMaterial if bugs else null
		if material != null and material.shader == GameMaterials.BUG:
			was[material] = material.shader
			material.shader = told
	return was


func _painted(who: Dictionary[ShaderMaterial, Shader], paint: float) -> Image:
	for material: ShaderMaterial in who:
		material.set_shader_parameter("paint", paint)
	return await _seen()


func _save_heap(image: Image, label: String) -> void:
	_shot_index += 1
	var file: String = "%s/%02d_%s.png" % [OUT_DIR, _shot_index, label]
	image.save_png(ProjectSettings.globalize_path(file))
