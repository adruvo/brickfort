class_name Game
extends Control
## One run of Brickfort: builds the room view and the HUD around a TdSim, steps the sim
## at a fixed rate, turns sim events into effects and sound, saves the run in every build
## phase and books the result at the end. All rules are in src/sim.

const SPEEDS: Array[int] = [1, 2, 3]
## How long the end of a run is shown in the room before the results. A press skips it, and with
## reduced motion the results come at once.
const OUTRO_WON: float = 2.9
const OUTRO_LOST: float = 2.3
## Seconds between a cleared wave and the choice of a sticker, for the confetti.
const STICKER_WAIT: float = 0.9
const BOSS_TONE: Color = Color("8f1a2a")
const WON_TONE: Color = Color("b06a00")

## The speed the player chose last, kept between runs.
static var chosen_speed: int = 1

var sim: TdSim
var room: RoomView = RoomView.new()
var hud: GameHud = GameHud.new()
var build: BuildInput = BuildInput.new()
## Which run this is: daily, weekly or a puzzle box (see RunStart).
var start: RunStart
## The flow of a puzzle box, null in a run.
var puzzle: PuzzlePlay
## Extra speed for the scripted playtest and the tests.
var time_boost: int = 1
## Set by the scripted playtest: plays the build phases.
var bot: TdBot

var _ticker: FixedTick = FixedTick.new(TdSim.TICKS_PER_SECOND, 40)
var _shake: ScreenShake = ScreenShake.new()
var _lens: RoomLens = RoomLens.create(Vector2(0.03, 0.9))
var _pause_menu: PauseMenu
var _picker: StickerPicker
var _results: ResultsScreen
var _leaving: bool = false
## The run is in the save data, only its screens are left.
var _booked: bool = false
## Seconds left of the end of the run, and what comes after it.
var _outro_left: float = 0.0
var _after_outro: Callable


func _ready() -> void:
	GameSfx.register()
	var full_game: bool = Platform.entitlements.is_full_game()
	var now: int = int(Time.get_unix_time_from_system())
	start = RunStart.create(Save.data, full_game, now, Time.get_ticks_usec() ^ (now * 1000))
	sim = start.sim
	GameSfx.start_music(sim.room)
	room.room = sim.room
	add_child(room)
	add_child(_lens)
	add_child(hud)
	add_child(build)
	hud.furnish(sim.room)
	hud.tray_changed.connect(_layout_room)
	room.trophy.visible = MetaProgress.house_is_golden(Save.data)
	room.bind(sim)
	build.bind(sim, room, hud)
	build.changed.connect(_on_build_changed)
	hud.start_pressed.connect(_on_start)
	hud.speed_pressed.connect(_on_speed)
	hud.pause_pressed.connect(open_pause)
	hud.speed = chosen_speed
	if sim is TdPuzzleSim:
		var box: TdPuzzleSim = sim
		puzzle = PuzzlePlay.create(start.puzzle)
		add_child(puzzle)
		puzzle.bind(box, room, hud, build)
	get_viewport().size_changed.connect(_layout)
	Events.safe_area_changed.connect(_layout)
	_layout()
	build.update_view()
	_save_run()
	UiOverlay.focus(hud.first_focus())
	_check_sticker.call_deferred()
	if not sim.plan.twists.is_empty() and sim.wave == 1:
		hud.banner(_twist_line(), 8.0)
	elif sim.plan.gifts > 0 and sim.wave == 1:
		var gifts: String = HelpParcel.line(sim.plan.gifts, tr)
		hud.banner(tr("PARCEL_HERE").format({"gifts": gifts}), 5.0)


func _process(delta: float) -> void:
	var ticks: int = 0
	if sim.phase == TdSim.Phase.WAVE:
		ticks = _ticker.advance(delta * float(chosen_speed * time_boost))
		for tick: int in ticks:
			sim.step()
			_play_events()
			if sim.phase != TdSim.Phase.WAVE:
				break
	elif bot != null and sim.phase == TdSim.Phase.BUILD and _picker == null:
		_bot_build()
	room.hush(delta, sim.phase == TdSim.Phase.WAVE)
	var alpha: float = _ticker.alpha() if sim.phase == TdSim.Phase.WAVE else 1.0
	var still: bool = Juice.reduced_motion
	_shake.strength = 0.0 if still else Settings.data.screen_shake
	room.frame(alpha, delta, _shake.update(delta))
	_lens.dim(room.moments.night_share(), room.screen_fraction(room.toy_box()))
	if _outro_left > 0.0:
		_outro_left -= delta
		if _outro_left <= 0.0:
			_after_outro.call()
	if ticks > 0:
		hud.refresh(sim)


func _input(event: InputEvent) -> void:
	if _outro_left > 0.0 and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		_outro_left = 0.001
		return
	if InputHints.guard.blocks(event) or build.handle_input(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and _pause_menu == null:
		get_viewport().set_input_as_handled()
		open_pause()
		return
	if event.is_action_pressed(&"game_speed") and _pause_menu == null and _picker == null:
		get_viewport().set_input_as_handled()
		_on_speed()
		return
	build.handle_room_input(event)


func _notification(what: int) -> void:
	# Pause when the window loses focus or the app goes to the background.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_node_ready() and not DevTools.is_automated():
			# Deferred: the tree cannot take the menu while it passes the notification on.
			open_pause.call_deferred()


func is_pause_open() -> bool:
	return _pause_menu != null


func sticker_picker() -> StickerPicker:
	return _picker


func results() -> ResultsScreen:
	return _results


func start_wave() -> void:
	if not sim.start_wave():
		return
	if not sim.plan.is_puzzle():
		_mark_seen()
	_ticker.reset()
	# Old news would hide what comes now.
	hud.board.end_banner()
	build.reset()
	room.refresh()
	_play_events()
	if not sim.plan.is_puzzle():
		_announce_bug(sim.plan.new_kind(sim.wave))
	hud.refresh(sim)
	keep_focus()


func _mark_seen() -> void:
	MetaProgress.mark_hint(Save.data, "start")
	if sim.wave >= 2:
		MetaProgress.mark_hint(Save.data, "maze")
	for kind: Vector2i in sim.plan.summary(sim.wave):
		if EnemyCatalog.FLYING[kind.x]:
			MetaProgress.mark_hint(Save.data, "flyers")
	if sim.entry_active(1):
		MetaProgress.mark_hint(Save.data, "door")
	if sim.grid.has_belts:
		MetaProgress.mark_hint(Save.data, "belt")
	if sim.grid.has_pipe:
		MetaProgress.mark_hint(Save.data, "pipe")
	if sim.room == RoomCatalog.Room.ATTIC:
		MetaProgress.mark_hint(Save.data, "middle")
	if sim.room == RoomCatalog.Room.GARDEN:
		MetaProgress.mark_hint(Save.data, "wagon")


## Introduces a bug the first time a run meets it.
func _announce_bug(kind: int) -> void:
	# The bugs of the bedroom are old friends in the rooms behind it.
	var later: bool = sim.room != RoomCatalog.Room.BEDROOM
	if kind <= EnemyCatalog.Kind.ANT or (later and kind < EnemyCatalog.Kind.ROACH):
		return
	hud.banner(tr("BUG_%s_TEXT" % EnemyCatalog.IDS[kind].to_upper()), 4.0)


func open_pause() -> void:
	if _pause_menu != null or _leaving or _booked or SceneRouter.is_transitioning:
		return
	build.reset()
	build.blocked = true
	get_tree().paused = true
	Events.pause_changed.emit(true)
	_pause_menu = PauseMenu.new()
	if not sim.plan.twists.is_empty():
		_pause_menu.note = _twist_line()
	_pause_menu.keeps_run = not sim.plan.is_puzzle()
	_pause_menu.where = where_line()
	_pause_menu.resumed.connect(_on_resumed)
	_pause_menu.menu_requested.connect(_on_menu_requested)
	_pause_menu.restart_requested.connect(_on_again)
	UiOverlay.open(hud, _pause_menu, self)


## Steps the sim without waiting for real time (tests and the scripted playtest).
func fast_forward(ticks: int) -> void:
	for tick: int in ticks:
		if sim.phase != TdSim.Phase.WAVE:
			return
		sim.step()
		_play_events()


## Where the run stands, for the pause: the room, the kind of run and the wave.
func where_line() -> String:
	var parts: PackedStringArray = [tr(RoomCatalog.name_key(sim.room))]
	if not start.daily_key.is_empty():
		parts.append(tr("CHALLENGE_DAILY"))
	elif not start.week.is_empty():
		parts.append(tr("CHALLENGE_WEEKLY"))
	elif sim.plan.endless:
		parts.append(tr("ROOMS_ENDLESS"))
	elif sim.rung > 0:
		parts.append(tr("PAUSE_STEP").format({"step": sim.rung}))
	if sim.plan.is_puzzle():
		return "  -  ".join(parts)
	var values: Dictionary[String, int] = {"wave": sim.wave, "count": WaveTable.COUNT}
	parts.append(tr("HUD_WAVE_ENDLESS" if sim.plan.endless else "HUD_WAVE").format(values))
	return "  -  ".join(parts)


## The rules of this week, one per line.
func _twist_line() -> String:
	var lines: PackedStringArray = PackedStringArray()
	for twist: int in sim.plan.twists:
		lines.append(
			"%s: %s" % [tr(TwistCatalog.name_key(twist)), tr(TwistCatalog.text_key(twist))]
		)
	return "\n".join(lines)


func _layout() -> void:
	hud.layout(get_viewport_rect().size.aspect() < 1.0)
	# A new layout sizes the tray for its toys first, or the room would be framed twice.
	hud.refresh(sim)
	_layout_room()


func _layout_room() -> void:
	var full: Vector2 = get_viewport_rect().size
	room.fit(hud.free_rect(), full.x / full.y, full.y <= full.x)


func _play_events() -> void:
	var events: TdEvents = sim.events
	for index: int in events.count():
		room.play_event(events, index)
		match events.kind_at(index):
			TdEvents.Kind.FIRE:
				var tower_index: int = int(events.value(index, 0))
				if tower_index >= 0 and tower_index < sim.combat.towers.size():
					var toy: int = sim.combat.towers[tower_index].toy
					GameSfx.play(StringName("shot_%s" % ToyCatalog.IDS[toy]), 0.08)
			TdEvents.Kind.IMPACT:
				GameSfx.play(&"impact", 0.1)
				_shake.add_trauma(0.08)
			TdEvents.Kind.DIED:
				var bug: int = int(events.value(index, 0))
				GameSfx.play(ToyRoomSounds.pop_of(bug), 0.12)
				if EnemyCatalog.is_boss(bug):
					_boss_down(bug, events.value(index, 2))
					_shake.add_trauma(0.8)
					if not Juice.reduced_motion:
						HitStop.trigger(get_tree(), 0.3, 0.08)
				elif _is_last_bug():
					room.moments.last_bug(
						RoomSpace.world(events.value(index, 1), events.value(index, 2))
					)
					HitStop.trigger(get_tree(), 0.2, 0.22)
			TdEvents.Kind.LEAKED:
				GameSfx.play(&"leak")
				_shake.add_trauma(0.4)
			TdEvents.Kind.BOSS_IN:
				# The boss itself steps in, which can be seconds after the wave began.
				GameSfx.play(ToyRoomSounds.call_of(int(events.value(index, 0))), 0.0)
				GameSfx.play(&"boss_arrive", 0.0)
				_shake.add_trauma(0.7)
				_boss_in(int(events.value(index, 0)), events.value(index, 2))
			TdEvents.Kind.WAVE_STARTED:
				GameSfx.play(&"wave_start", 0.0)
			TdEvents.Kind.WAVE_CLEARED:
				_on_wave_cleared(int(events.value(index, 0)), int(events.value(index, 3)))
			TdEvents.Kind.STUD_COINS:
				GameSfx.play(&"coin")
			TdEvents.Kind.SHELL_BROKE:
				GameSfx.play(&"shell")
			TdEvents.Kind.STOMP:
				GameSfx.play(&"stomp", 0.0)
				_shake.add_trauma(0.6)
			TdEvents.Kind.BANG:
				GameSfx.play(&"bang", 0.1)
			TdEvents.Kind.LUMP:
				var cracker: bool = int(events.value(index, 0)) == ToyCatalog.Branch.B
				GameSfx.play(&"bang" if cracker else &"splat", 0.1)
			TdEvents.Kind.RAM:
				GameSfx.play(&"ram", 0.1)
			TdEvents.Kind.PIPE:
				GameSfx.play(&"pipe", 0.15)
			TdEvents.Kind.CHARGE:
				GameSfx.play(&"stomp", 0.0)
				_shake.add_trauma(0.4)
			TdEvents.Kind.RESCUE:
				GameSfx.play(&"win", 0.0)
				var left: int = int(events.value(index, 0))
				hud.banner(tr("RESCUE_SHOUT").format({"lives": left}), 3.5)
			TdEvents.Kind.GUARDED:
				GameSfx.play(&"bark")
			TdEvents.Kind.GULP:
				GameSfx.play(&"gulp", 0.1)
			TdEvents.Kind.SPLAT:
				pass
			TdEvents.Kind.KICK:
				GameSfx.play(&"kick", 0.0)
				_shake.add_trauma(0.5)
			TdEvents.Kind.ROLLED:
				GameSfx.play(&"wagon", 0.0)
				hud.banner(tr("TOAST_KICK"), 3.0)
			TdEvents.Kind.WON, TdEvents.Kind.LOST:
				_finish.call_deferred()
	events.clear()


func _on_wave_cleared(wave: int, bonus: int) -> void:
	var boss: bool = _had_boss(wave)
	GameSfx.play(&"boss_clear" if boss else &"wave_clear", 0.0)
	room.moments.celebrate(room.toy_box(), boss)
	if boss:
		_shake.add_trauma(0.35)
	if sim.plan.is_puzzle():
		return
	hud.banner(tr("TOAST_WAVE_CLEARED").format({"wave": wave, "coins": bonus}))
	_after_wave.call_deferred()


## Nobody is left on the rug and nobody comes any more.
func _is_last_bug() -> bool:
	return sim.enemies.alive_count == 0 and sim.enemies_waiting() == 0


## The name of a boss as it steps in. y: its row on the grid, for the free half in portrait.
func _boss_in(kind: int, y: float) -> void:
	var id: String = EnemyCatalog.IDS[kind].to_upper()
	# Its name is the title: "The stag beetle! It lowers its horns" starts at "It".
	var line: String = tr("BUG_%s_TEXT" % id).get_slice("! ", 1)
	var low: bool = y < TdGrid.HEIGHT * 0.5
	hud.show_moment(tr("BUG_%s" % id), line, BOSS_TONE, hud.bug_picture(kind), 2.0, low)


func _boss_down(kind: int, y: float) -> void:
	var title: String = tr("BOSS_DOWN").format(
		{"name": tr("BUG_%s" % EnemyCatalog.IDS[kind].to_upper())}
	)
	hud.show_moment(title, "", WON_TONE, null, 1.7, y < TdGrid.HEIGHT * 0.5)


## Did a boss walk in this wave?
func _had_boss(wave: int) -> bool:
	for kind: Vector2i in sim.plan.summary(wave):
		if EnemyCatalog.is_boss(kind.x):
			return true
	return false


func _after_wave() -> void:
	if sim.is_over():
		return
	build.reset()
	room.refresh()
	_save_run()
	if sim.belts_just_turned():
		hud.banner(tr("TOAST_BELTS"), 3.5)
		GameSfx.play(&"belts", 0.0)
	if sim.plan.box_just_moved(sim.wave):
		hud.banner(tr("TOAST_WAGON"), 4.5)
		GameSfx.play(&"wagon", 0.0)
	if sim.needs_sticker() and not Juice.reduced_motion:
		# The confetti first, then the choice.
		build.blocked = true
		create_tween().tween_callback(_offer_sticker).set_delay(STICKER_WAIT)
		return
	_offer_sticker()


func _offer_sticker() -> void:
	_check_sticker()
	if _picker == null:
		UiOverlay.focus(hud.first_focus())


func _on_build_changed() -> void:
	var fresh: Vector2i = room.refresh()
	if fresh.x > 0:
		GameSfx.play(&"brick_snap", 0.06)
		_shake.add_trauma(0.16)
	_save_run()


func _check_sticker() -> void:
	# The bot of the scripted playtest picks its own stickers.
	if not sim.needs_sticker() or _picker != null or _results != null or bot != null:
		return
	build.blocked = true
	_picker = StickerPicker.create(sim.sticker_offer)
	_picker.picked.connect(_on_sticker_picked)
	UiOverlay.open(hud, _picker, self)


func _on_sticker_picked(index: int) -> void:
	_picker = null
	build.blocked = false
	if sim.choose_sticker(index):
		GameSfx.play(&"sticker", 0.0)
	build.update_view()
	_save_run()
	UiOverlay.focus(hud.first_focus())


## Keeps the run for "Continue". Only build phases are saved: a wave in progress resumes
## from the build phase before it.
func _save_run() -> void:
	if sim.phase != TdSim.Phase.BUILD or _leaving or sim.plan.is_puzzle():
		return
	MetaProgress.save_run(Save.data, sim.to_dict(), start.daily_key, start.week)
	Save.save_game()


func _finish() -> void:
	if _results != null or _booked:
		return
	if puzzle != null:
		_finish_puzzle()
		return
	_booked = true
	build.reset()
	build.blocked = true
	hud.refresh(sim)
	hud.close_tray()
	var full_game: bool = Platform.entitlements.is_full_game()
	var now: int = int(Time.get_unix_time_from_system())
	var book: RunBook = RunBook.finish(Save.data, start, full_game, now)
	if not book.board.is_empty():
		Platform.backend.submit_score(book.board, book.score)
	Platform.backend.add_stat_int(GameConfig.STAT_RUNS, 1)
	Platform.backend.add_stat_int(GameConfig.STAT_WAVES, sim.waves_cleared)
	AchievementBook.sync(Save.data, Platform.backend)
	Platform.backend.store_stats()
	Save.save_game()
	GameSfx.play(&"win" if book.won else &"lose", 0.0)
	_after_outro = _show_end.bind(book)
	var seconds: float = OUTRO_WON if book.won else OUTRO_LOST
	room.moments.run_over(room.toy_box(), book.won, seconds)
	if Juice.reduced_motion:
		_show_end(book)
		return
	room.toys.run_over(book.won)
	var title: String = tr("RESULT_WON" if book.won else "RESULT_LOST")
	hud.show_moment(title, "", WON_TONE if book.won else BOSS_TONE, null, seconds - 0.7, false)
	if not book.won:
		_shake.add_trauma(0.8)
	_outro_left = seconds


func _show_end(book: RunBook) -> void:
	var house: HouseScreen = HouseScreen.for_book(book, Save.data, tr)
	if house != null:
		house.closed.connect(_show_results.bind(book))
		UiOverlay.open(hud, house, self)
		return
	_show_results(book)


func _show_results(book: RunBook) -> void:
	_results = ResultsScreen.create(book, sim)
	_results.icons = hud.icons()
	_results.again_pressed.connect(_on_again)
	_results.next_pressed.connect(_on_next)
	_results.menu_pressed.connect(_on_menu_requested)
	UiOverlay.open(hud, _results, self)
	if book.won and not Platform.entitlements.is_full_game():
		_results.open_upsell.call_deferred()


func _finish_puzzle() -> void:
	if sim.phase == TdSim.Phase.LOST:
		puzzle.lost()
		return
	build.blocked = true
	hud.close_tray()
	var id: String = PuzzleCatalog.ids()[puzzle.index]
	var stars: int = MetaProgress.record_puzzle(Save.data, id, puzzle.hints_used > 0)
	var fresh: PackedStringArray = AchievementBook.collect(Save.data)
	AchievementBook.sync(Save.data, Platform.backend)
	Save.save_game()
	GameSfx.play(&"win", 0.0)
	var done: PuzzleDoneScreen = PuzzleDoneScreen.create(
		puzzle.index, stars, puzzle.hints_used > 0, fresh
	)
	done.next_pressed.connect(_on_puzzle)
	done.menu_pressed.connect(_on_menu_requested)
	UiOverlay.open(hud, done, self)


func _bot_build() -> void:
	bot.play_build(sim)
	room.refresh()
	build.update_view()
	_save_run()
	start_wave()


func _on_speed() -> void:
	chosen_speed = SPEEDS[(SPEEDS.find(chosen_speed) + 1) % SPEEDS.size()]
	hud.speed = chosen_speed
	hud.refresh(sim)


func _on_resumed() -> void:
	_pause_menu = null
	build.blocked = _picker != null
	get_tree().paused = false
	Events.pause_changed.emit(false)
	# The button that had the focus may have gone while the pause was open.
	keep_focus.call_deferred()


## Keys and pads always have something to act on: when the focus is nowhere or on a control that
## was hidden (the start row as a wave begins), it goes to the first control on show.
func keep_focus() -> void:
	if build.blocked or build.mode != BuildInput.Mode.IDLE or not hud.is_tray_open():
		return
	if _pause_menu != null or _picker != null or results() != null:
		return
	if InputHints.device == InputGlyphs.Device.TOUCH:
		return
	var owner: Control = get_viewport().gui_get_focus_owner()
	if owner == null or not owner.is_visible_in_tree():
		UiOverlay.focus(hud.first_focus())


func _on_start() -> void:
	if puzzle != null and sim.phase != TdSim.Phase.BUILD:
		puzzle.retry()
	else:
		start_wave()


func _on_again() -> void:
	_leaving = true
	RunRequest.room = sim.room
	RunRequest.rung = sim.rung
	if not start.daily_key.is_empty():
		RunRequest.mode = RunRequest.Mode.DAILY
	elif not start.week.is_empty():
		RunRequest.mode = RunRequest.Mode.WEEKLY
	elif sim.plan.endless:
		RunRequest.mode = RunRequest.Mode.ENDLESS
	SceneRouter.go_to_game()


func _on_next(step: NextStep) -> void:
	_leaving = true
	step.request()
	SceneRouter.go_to_game()


func _on_puzzle(index: int) -> void:
	_leaving = true
	RunRequest.mode = RunRequest.Mode.PUZZLE
	RunRequest.puzzle = index
	SceneRouter.go_to_game()


func _on_menu_requested() -> void:
	_leaving = true
	SceneRouter.go_to_menu()
