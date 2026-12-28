class_name PlaytestGrey
extends PlaytestTogether
## Can the bugs be told from the floor and from each other without any color? Every room with a full
## rug, once as it is and once in plain grey, and how much of the bodies on show is too close to
## what lies behind them (tools\autoplay.cmd 1280x800 grey).

const GREY_SEED: int = 2026
const GREY_BOT: int = 77
const GREY_WAVE: int = 9
const GREY_BUGS: int = 14
const GREY_TICKS: int = 1500
const GREY_TOUGH: float = 4.0
## A pixel belongs to a bug when hiding the bugs changes it by more than this.
const BODY: float = 0.02
## Bodies closer than this to the ground behind them are hard to see, and so much of them may be.
const CLOSE: float = 0.08
const MOST_CLOSE: float = 0.28


func _grey() -> void:
	Save.data["unlocked"] = Array(MetaCatalog.ids())
	_know_everything()
	# After the ending the late bugs walk in every room too.
	MetaProgress.add_record(Save.data, LateBook.RUNS, LateCatalog.EVERY * LateCatalog.COUNT)
	for room: int in RoomCatalog.COUNT:
		await _grey_room(room)
		if _failed:
			return


func _grey_room(room: int) -> void:
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.forced_seed = GREY_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	var bot: TdBot = TdBot.new(GREY_BOT, TdBot.Style.MAZER)
	game.sim.lives = 999
	_quiet_waves(game, bot, GREY_WAVE)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.start_wave()
	game.sim.enemies.hp_mult *= GREY_TOUGH
	for tick: int in GREY_TICKS:
		if game.sim.enemies.alive_count >= GREY_BUGS and game.sim.enemies_waiting() < GREY_BUGS:
			break
		game.fast_forward(1)
	await _wait(1.2)
	game.hud.end_banner()
	await _wait(0.4)
	var label: String = RoomCatalog.IDS[room]
	await _shot("full_%s" % label)
	get_tree().paused = true
	var full: Image = await _seen()
	_only_shadows(game.room.enemies)
	var shaded: Image = await _seen()
	# The light under a heap lies on the floor: it is ground, not a body.
	for part: Node in game.room.enemies.get_children():
		if part is Node3D and not part is HeapLight:
			(part as Node3D).visible = false
	var bare: Image = await _seen()
	get_tree().paused = false
	var body: int = 0
	var close: int = 0
	for y: int in range(0, full.get_height(), 2):
		for x: int in range(0, full.get_width(), 2):
			if not _is_body(full, shaded, x, y):
				continue
			var here: Color = full.get_pixel(x, y)
			var under: Color = bare.get_pixel(x, y)
			body += 1
			close += int(absf(here.get_luminance() - under.get_luminance()) < CLOSE)
	var share: float = float(close) / float(maxi(body, 1))
	print("grey %-9s %5d pixels of bugs, %2d%% hard to see" % [label, body, roundi(share * 100.0)])
	_expect(body > 0 and share < MOST_CLOSE, "the bugs in the %s stand out in grey" % label)
	_check_size(full.get_size())
	full.convert(Image.FORMAT_L8)
	_shot_index += 1
	var file: String = "%s/%02d_grey_%s.png" % [OUT_DIR, _shot_index, label]
	full.save_png(ProjectSettings.globalize_path(file))


## Is this pixel inside of a bug? Hairs, thin legs and soft edges are no body: nobody finds a bug by
## them, and they are half floor by themselves.
func _is_body(full: Image, without: Image, x: int, y: int) -> bool:
	for way: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var at: Vector2i = Vector2i(x, y) + way * 2
		if not Rect2i(Vector2i.ZERO, full.get_size()).has_point(at):
			return false
		var off: Color = full.get_pixelv(at) - without.get_pixelv(at)
		if maxf(absf(off.r), maxf(absf(off.g), absf(off.b))) < BODY:
			return false
	return true


## Hides the bugs but not their shadows: a soft shadow is no part of a body, and it is no ground
## that hides one either.
func _only_shadows(layer: Node3D) -> void:
	for part: Node in layer.get_children():
		var body: GeometryInstance3D = part as GeometryInstance3D
		if body != null and body.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		elif part is Node3D and not part is HeapLight:
			(part as Node3D).visible = false


## The picture as it is on the screen now.
func _seen() -> Image:
	for frame: int in 3:
		await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()
