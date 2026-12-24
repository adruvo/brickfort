extends Node
## Performance bench: the real room with a late-game maze, every toy firing and N bugs
## walking (default 300). Steps the sim at 2x speed like a fast player and prints frame
## times, the sim step cost and the renderer monitors.
##
## Run: tools\bench.cmd 300            (or: godot --path . -- --bench=300)
## With --headless only the script time is measured, nothing is drawn.
## Phone profile: tools\bench.cmd 300 phone (portrait 1080x1920 at half size, MSAA 2x like the
## mobile setting). Every frame does the work of a frame at 60 fps, but the next one starts at
## once: with the cap of a phone every frame lasts 16.7 ms and p95 says nothing. It also prints
## how much of each 60 fps frame is busy, which is what costs battery.

## So many of the slowest frames are taken apart in the report.
const WORST: int = 4
const WARMUP_FRAMES: int = 90
const MEASURED_FRAMES: int = 600
const KINDS: Array[int] = [
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.ANT,
	EnemyCatalog.Kind.SPIDER,
	EnemyCatalog.Kind.BUNNY,
	EnemyCatalog.Kind.BEETLE,
	EnemyCatalog.Kind.WASP,
	EnemyCatalog.Kind.ROACH,
	EnemyCatalog.Kind.FRUIT_FLY,
	EnemyCatalog.Kind.SNAIL,
	EnemyCatalog.Kind.SILVERFISH,
	EnemyCatalog.Kind.WOODLOUSE,
	EnemyCatalog.Kind.FIREFLY,
	EnemyCatalog.Kind.LONGLEGS,
	EnemyCatalog.Kind.EARWIG,
	EnemyCatalog.Kind.CATERPILLAR,
	EnemyCatalog.Kind.CENTIPEDE,
]

## Bug count from --bench=N.
var argument: String = "300"

var _count: int = 300
var _sim: TdSim
var _room: RoomView = RoomView.new()
var _ticker: FixedTick = FixedTick.new(TdSim.TICKS_PER_SECOND, 8)
var _rng: SimRng = SimRng.new(42)
var _frame: int = 0
var _frame_usec: PackedInt64Array = PackedInt64Array()
var _sim_usec: int = 0
var _sim_ticks: int = 0
var _last_usec: int = 0
var _phone: bool = false
var _busy_usec: float = 0.0
## Per measured frame: milliseconds in the sim, in the view, in the draw calls and on the GPU. The
## renderer reports the frame before.
var _parts: Array[Vector4] = []


func _ready() -> void:
	_count = maxi(argument.to_int(), 1)
	var scene: Node = get_tree().current_scene
	if scene != null:
		scene.queue_free()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_phone = OS.get_cmdline_user_args().has("--phone")
	Engine.max_fps = 0
	var viewport: Viewport = get_viewport()
	if _phone:
		viewport.msaa_3d = Viewport.MSAA_2X
		# What a phone starts with.
		Settings.data.high_quality = false
	RenderingServer.viewport_set_measure_render_time(viewport.get_viewport_rid(), true)
	_sim = TdSim.new(1003, RunSetup.everything(), RoomCatalog.Room.BATHROOM)
	_room.room = RoomCatalog.Room.BATHROOM
	var bot: TdBot = TdBot.new(80, TdBot.Style.MAZER)
	for wave: int in 16:
		bot.play_build(_sim)
		_sim.start_wave()
		while _sim.phase == TdSim.Phase.WAVE:
			_sim.step()
			_sim.events.clear()
		if _sim.is_over():
			break
	bot.play_build(_sim)
	_sim.start_wave()
	_sim.enemies.hp_mult = 400.0
	add_child(_room)
	add_child(RoomLens.create())
	_room.bind(_sim)
	var full: Vector2 = get_viewport().get_visible_rect().size
	var portrait: bool = full.y > full.x
	var free: Rect2 = Rect2(0.02, 0.1, 0.96, 0.6) if portrait else Rect2(0.01, 0.1, 0.7, 0.88)
	_room.fit(free, full.x / full.y, not portrait)
	_last_usec = Time.get_ticks_usec()


func _process(real_delta: float) -> void:
	var delta: float = 1.0 / float(FramePacing.PHONE_FPS) if _phone else real_delta
	_sim.lives = 1000000
	_sim.phase = TdSim.Phase.WAVE
	while _sim.enemies.alive_count < _count:
		var kind: int = KINDS[_rng.pick_index(KINDS.size())]
		_sim.enemies.spawn_at_entry(kind, _rng.pick_index(TdGrid.ENTRY_COUNT))
	var started: int = Time.get_ticks_usec()
	var ticks: int = _ticker.advance(delta * 2.0)
	for tick: int in ticks:
		_sim.step()
		for index: int in _sim.events.count():
			_room.play_event(_sim.events, index)
		_sim.events.clear()
	var stepped: int = Time.get_ticks_usec()
	_room.frame(_ticker.alpha(), delta)
	var now: int = Time.get_ticks_usec()
	_frame += 1
	if _frame > WARMUP_FRAMES:
		_frame_usec.append(now - _last_usec)
		_sim_usec += now - started
		_sim_ticks += ticks
		var rid: RID = get_viewport().get_viewport_rid()
		var cpu: float = RenderingServer.viewport_get_measured_render_time_cpu(rid)
		var gpu: float = RenderingServer.viewport_get_measured_render_time_gpu(rid)
		_parts.append(
			Vector4(float(stepped - started) / 1000.0, float(now - stepped) / 1000.0, cpu, gpu)
		)
		_busy_usec += float(now - started) + maxf(cpu, gpu) * 1000.0
	_last_usec = now
	if _frame >= WARMUP_FRAMES + MEASURED_FRAMES:
		_report()
		get_tree().quit(0)


func _report() -> void:
	var sorted: Array = Array(_frame_usec)
	sorted.sort()
	var total: int = 0
	for value: int in _frame_usec:
		total += value
	var average_ms: float = float(total) / float(_frame_usec.size()) / 1000.0
	var p95: int = sorted[int(float(sorted.size()) * 0.95)]
	var worst: int = sorted[sorted.size() - 1]
	var size: Vector2i = get_viewport().get_visible_rect().size
	print(
		(
			"BENCH bugs=%d toys=%d bricks=%d frames=%d view=%dx%d renderer=%s"
			% [
				_sim.enemies.alive_count,
				_sim.combat.towers.size(),
				_sim.grid.brick_count(),
				_frame_usec.size(),
				size.x,
				size.y,
				str(ProjectSettings.get_setting("rendering/renderer/rendering_method")),
			]
		)
	)
	print("BENCH frame ms: avg=%.3f p95=%.3f max=%.3f" % [average_ms, p95 / 1000.0, worst / 1000.0])
	print("BENCH avg fps: %.1f" % (1000.0 / maxf(average_ms, 0.001)))
	print(
		(
			"BENCH sim and view script ms per frame: %.3f (%d sim ticks)"
			% [float(_sim_usec) / float(_frame_usec.size()) / 1000.0, _sim_ticks]
		)
	)
	_report_median()
	_report_worst()
	var frames: float = float(_frame_usec.size())
	var window: float = 1000000.0 / float(FramePacing.PHONE_FPS) * frames
	print(
		(
			"BENCH busy per frame ms: %.3f, busy share of a 60 fps frame: %d%% (profile %s)"
			% [
				_busy_usec / frames / 1000.0,
				roundi(100.0 * _busy_usec / window),
				"phone, 60 fps work, no cap, MSAA 2x" if _phone else "desktop, no cap",
			]
		)
	)
	print(
		(
			"BENCH monitors: nodes=%d draw_calls=%d static_mem_mb=%.1f"
			% [
				int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
			]
		)
	)


## The frame in the middle, part by part: a busy PC moves it far less than the average, so this is
## the line to compare two versions with.
func _report_median() -> void:
	var middle: PackedStringArray = PackedStringArray()
	var names: PackedStringArray = ["sim", "view", "draw", "gpu"]
	for index: int in names.size():
		var values: PackedFloat32Array = PackedFloat32Array()
		for part: Vector4 in _parts:
			values.append(part[index])
		middle.append("%s %.3f" % [names[index], _median(values)])
	var whole: PackedFloat32Array = PackedFloat32Array()
	for usec: int in _frame_usec:
		whole.append(float(usec) / 1000.0)
	print("BENCH median ms: %.3f = %s" % [_median(whole), ", ".join(middle)])


func _median(values: PackedFloat32Array) -> float:
	values.sort()
	@warning_ignore("integer_division")
	return values[values.size() / 2]


## What the slowest frames were made of. What is left over is outside of the game: the driver
## waiting for the GPU, or another program that had the core.
func _report_worst() -> void:
	var order: Array = range(_frame_usec.size())
	order.sort_custom(func(a: int, b: int) -> bool: return _frame_usec[a] > _frame_usec[b])
	for rank: int in mini(WORST, order.size()):
		var index: int = order[rank]
		var part: Vector4 = _parts[index]
		var whole: float = float(_frame_usec[index]) / 1000.0
		var left: float = whole - part.x - part.y - part.z
		var line: Array = [index, whole, part.x, part.y, part.z, part.w, left]
		print(
			(
				"BENCH worst: frame %d %.1f ms = sim %.1f, view %.1f, draw %.1f, gpu %.1f, else %.1f"
				% line
			)
		)
