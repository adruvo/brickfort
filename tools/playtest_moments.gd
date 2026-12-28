class_name PlaytestMoments
extends PlaytestTours
## The big moments in motion: an upgrade, a boss at the door, a felled boss and the paper scraps
## of a cleared wave, recorded as frame sequences. Run with a fixed frame time so the frames
## are evenly spaced even though saving a picture takes longer than a frame:
##   godot --path . --resolution 1920x1080 --fixed-fps 60 -- --autoplay=moments
## Every second frame for the length of the moment lands in out/autoplay/moments/<name>/,
## and a contact sheet of the part of the screen where it happens in moments/<name>.png.

const MOMENT_DIR: String = "res://out/autoplay/moments"
const SHEET_COLUMNS: int = 6
const SHEET_TILE: Vector2i = Vector2i(480, 270)
## The part of the screen a contact sheet cuts out, as a share of the screen height.
const SHEET_SPAN: float = 0.42
const MOMENT_ROOMS: Array[int] = [RoomCatalog.Room.BEDROOM, RoomCatalog.Room.ATTIC]
## Bugs on the rug before the pops in a crowd are recorded.
const CROWD: int = 12


func _moments() -> void:
	await _wait(0.5)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(MOMENT_DIR))
	Save.data["profile"]["best_wave"] = 20
	for id: String in RoomCatalog.IDS:
		Save.data["rooms"][id] = {"best_wave": 20, "wins": 1, "rung": 10, "losses": 0}
	for room: int in MOMENT_ROOMS:
		await _moments_in(room)
		if _failed:
			return


func _moments_in(room: int) -> void:
	var id: String = RoomCatalog.IDS[room]
	RunRequest.reset()
	RunRequest.room = room
	RunRequest.rung = LadderCatalog.Step.EARLY_BOSS
	RunRequest.forced_seed = ROOM_SEED
	SceneRouter.go_to_game()
	await _wait(1.6)
	var game: Game = _game()
	if game == null:
		return
	var bot: TdBot = TdBot.new(LATE_BOT_SEED, TdBot.Style.MAZER)
	# The way to the boss wave is not what is judged here.
	game.sim.lives = 999
	_quiet_waves(game, bot, LadderCatalog.EARLY_BOSS_WAVE)
	if game.sim.is_over():
		_fail("the bot lost before the boss wave in the %s" % id)
		return
	var before: PackedByteArray = game.sim.grid.brick.duplicate()
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	# The new brick snaps onto the floor.
	for index: int in TdGrid.SIZE:
		if game.sim.grid.brick[index] != before[index]:
			var spot: Vector3 = RoomSpace.cell_center(TdGrid.cell_of(index))
			await _record("%s_brick_snap" % id, 0.8, game, spot)
			break
	await _wait(0.6)
	# An upgrade: the first toy that can still get better.
	for tower: TdTower in game.sim.combat.towers:
		if game.sim.upgrade_price(tower) > 0:
			game.sim.coins += game.sim.upgrade_price(tower)
			var top: Vector3 = RoomSpace.cell_center(tower.cell, RoomSpace.BRICK_HEIGHT)
			game.sim.upgrade_toy(tower.cell, ToyCatalog.Branch.A)
			game.room.refresh()
			await _record("%s_upgrade" % id, 1.2, game, top)
			break
	# Where the bugs come in: the marker while building, then the first bugs walking past it.
	var doors: Array[int] = game.room.doors.shown()
	if doors.is_empty():
		_fail("no entry marker in the %s" % id)
		return
	var door: Vector3 = RoomSpace.cell_center(game.sim.grid.entries[doors[0]])
	await _record("%s_entry_build" % id, 1.0, game, door)
	game.start_wave()
	await _record("%s_entry_wave" % id, 1.6, game, door)
	# Wait for the boss at the door, then watch it come in.
	var boss: int = -1
	var left: float = 30.0
	while boss < 0 and left > 0.0:
		await get_tree().process_frame
		left -= 1.0 / 60.0
		boss = _boss_slot(game)
	if boss < 0:
		_fail("no boss walked in in the %s" % id)
		return
	await _record("%s_boss_arrive" % id, 2.8, game, _bug_at(game, boss))
	await _record("%s_crowd_pops" % id, 2.0, game, _crowd(game))
	# The next hit is its last one.
	game.time_boost = 3
	while game.sim.enemies.alive[boss] != 0 and game.sim.phase == TdSim.Phase.WAVE:
		game.sim.enemies.hp[boss] = minf(game.sim.enemies.hp[boss], 1.0)
		await get_tree().process_frame
	game.time_boost = 1
	await _record("%s_boss_down" % id, 2.8, game, _bug_at(game, boss))
	# The rest of the wave, then the paper scraps over the toy box.
	game.time_boost = 4
	while game.sim.phase == TdSim.Phase.WAVE:
		await get_tree().process_frame
	game.time_boost = 1
	await _record("%s_wave_clear_boss" % id, 2.0, game, _box(game))
	await _wait(0.5)
	if game.sticker_picker() != null:
		game.sticker_picker().button(0).pressed.emit()
		await _wait(0.4)
	bot.play_build(game.sim)
	game.build.reset()
	game.build.changed.emit()
	game.start_wave()
	game.time_boost = 4
	while game.sim.phase == TdSim.Phase.WAVE:
		await get_tree().process_frame
	game.time_boost = 1
	await _record("%s_wave_clear" % id, 2.0, game, _box(game))
	await _record_the_end(id, game, room == RoomCatalog.Room.BEDROOM)


## The end of the run: won in one room, lost in the other.
func _record_the_end(id: String, game: Game, won: bool) -> void:
	await _wait(1.0)
	if game.sticker_picker() != null:
		game.sticker_picker().button(0).pressed.emit()
		await _wait(0.4)
	if won:
		game.sim.wave = WaveTable.COUNT
	else:
		game.sim.lives = 1
	game.start_wave()
	game.time_boost = 6
	while game.sim.phase == TdSim.Phase.WAVE:
		for slot: int in game.sim.enemies.count if won else 0:
			game.sim.enemies.hp[slot] = minf(game.sim.enemies.hp[slot], 1.0)
		if not won:
			game.sim.enemies.hp_mult = 50.0
		await get_tree().process_frame
	game.time_boost = 1
	await _record("%s_run_%s" % [id, "won" if won else "lost"], 3.4, game, _box(game))


## Saves every second frame for this long, and a contact sheet around the point.
func _record(label: String, seconds: float, game: Game, focus: Vector3) -> void:
	var folder: String = "%s/%s" % [MOMENT_DIR, label]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var frames: int = roundi(seconds * 30.0)
	var rows: int = ceili(float(frames) / float(SHEET_COLUMNS))
	var sheet: Image = Image.create(
		SHEET_TILE.x * SHEET_COLUMNS, SHEET_TILE.y * rows, false, Image.FORMAT_RGB8
	)
	for index: int in frames:
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		image.save_png(ProjectSettings.globalize_path("%s/%03d.png" % [folder, index]))
		_check_size(image.get_size())
		var size: Vector2 = Vector2(image.get_size())
		var span: Vector2 = Vector2(SHEET_SPAN * size.y * 16.0 / 9.0, SHEET_SPAN * size.y)
		span = span.min(size)
		var middle: Vector2 = game.room.screen_fraction(focus) * size
		var corner: Vector2 = (middle - span * 0.5).clamp(Vector2.ZERO, size - span)
		var part: Image = image.get_region(Rect2i(Vector2i(corner), Vector2i(span)))
		part.convert(Image.FORMAT_RGB8)
		part.resize(SHEET_TILE.x, SHEET_TILE.y, Image.INTERPOLATE_BILINEAR)
		var place: Vector2i = Vector2i(
			(index % SHEET_COLUMNS) * SHEET_TILE.x, (index / SHEET_COLUMNS) * SHEET_TILE.y
		)
		sheet.blit_rect(part, Rect2i(Vector2i.ZERO, SHEET_TILE), place)
		await get_tree().process_frame
	sheet.save_png(ProjectSettings.globalize_path("%s/%s.png" % [MOMENT_DIR, label]))


func _box(game: Game) -> Vector3:
	return (
		game.room.wagon.middle()
		if game.room.wagon.visible
		else (RoomSpace.cell_center(game.sim.grid.goal))
	)


func _bug_at(game: Game, slot: int) -> Vector3:
	return RoomSpace.world(game.sim.enemies.x[slot], game.sim.enemies.y[slot], 0.0)


## The middle of the bugs on the rug.
func _crowd(game: Game) -> Vector3:
	var enemies: TdEnemies = game.sim.enemies
	var sum: Vector2 = Vector2.ZERO
	var count: int = 0
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0:
			sum += Vector2(enemies.x[slot], enemies.y[slot])
			count += 1
	if count == 0:
		return _box(game)
	return RoomSpace.world(sum.x / count, sum.y / count, 0.0)


func _boss_slot(game: Game) -> int:
	var enemies: TdEnemies = game.sim.enemies
	for slot: int in enemies.count:
		if enemies.alive[slot] != 0 and EnemyCatalog.is_boss(enemies.kind[slot]):
			return slot
	return -1
