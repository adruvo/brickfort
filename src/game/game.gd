class_name Game
extends Control
## One run of Brickfort: builds the room view and the HUD around a TdSim, steps the sim
## at a fixed rate, turns sim events into effects and sound, saves the run in every build
## phase and books the result at the end. All rules are in src/sim.

const SPEEDS: Array[int] = [1, 2, 3]
## How long the end of a run is shown in the room before the results. A press skips it, and with
## reduced motion the results come at once.
const OUTRO_WON: float = 2.9
const OUTRO_LOST: float = 3.2
## Seconds between a cleared wave and the choice of a sticker, for the paper scraps.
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
var evening: EveningPlay = EveningPlay.new()
var watch: WindowWatch = WindowWatch.new()
var deed: DeedPlay = DeedPlay.new()
## Set by the scripted playtest: plays the build phases.
var bot: TdBot

var _ticker: FixedTick = FixedTick.new(TdSim.TICKS_PER_SECOND, 40)
var _music: RoomMusic = RoomMusic.new()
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
	Audio.music.prepare(MusicBook.VICTORY)
	Audio.music.prepare(MusicBook.DEFEAT)
	room.room = sim.room
	add_child(room)
	add_child(_lens)
	add_child(hud)
	add_child(build)
	add_child(evening)
	add_child(watch)
	watch.gone.connect(open_pause)
	evening.bind(self)
	add_child(deed)
	hud.furnish(sim.room)
	hud.tray_changed.connect(_reframe)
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
	deed.bind(self)
	_save_run()
	UiOverlay.focus(hud.first_focus())
	_check_sticker.call_deferred()
	if not RunWords.twists(sim, tr).is_empty() and sim.wave == 1:
		hud.banner(RunWords.twists(sim, tr), 8.0)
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
	elif bot != null and sim.phase == TdSim.Phase.BUILD and not is_choosing():
		_bot_build()
	_music.listen(delta, sim)
	room.hush(delta, sim.phase == TdSim.Phase.WAVE)
	var alpha: float = _ticker.alpha() if sim.phase == TdSim.Phase.WAVE else 1.0
	room.frame(alpha, delta)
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
	if event.is_action_pressed(&"game_speed") and _pause_menu == null and not is_choosing():
		get_viewport().set_input_as_handled()
		_on_speed()
		return
	build.handle_room_input(event)


func is_pause_open() -> bool:
	return _pause_menu != null


func sticker_picker() -> StickerPicker:
	return _picker


## Is a page open on which the player picks a sticker or a card?
func is_choosing() -> bool:
	return _picker != null or evening.is_open()


func results() -> ResultsScreen:
	return _results


func start_wave() -> void:
	if not sim.start_wave():
		return
	if not sim.plan.is_puzzle():
		BuildTips.mark_wave(sim)
	_ticker.reset()
	# Old news would hide what comes now.
	hud.board.end_banner()
	build.reset()
	room.refresh()
	_play_events()
	if not sim.plan.is_puzzle():
		WaveNews.tell(self)
	hud.refresh(sim)
	keep_focus()


func open_pause() -> void:
	if _pause_menu != null or _leaving or _booked or SceneRouter.is_transitioning:
		return
	build.reset()
	build.blocked = true
	get_tree().paused = true
	Events.pause_changed.emit(true)
	_pause_menu = PauseMenu.new()
	_pause_menu.note = RunWords.twists(sim, tr) + DeedPlay.words(sim, tr)
	_pause_menu.keeps_run = not sim.plan.is_puzzle()
	_pause_menu.where = where_line()
	_pause_menu.resumed.connect(_on_resumed)
	_pause_menu.menu_requested.connect(leave)
	_pause_menu.restart_requested.connect(_on_again)
	UiOverlay.open(hud, _pause_menu, self)


## Steps the sim without waiting for real time (tests and the scripted playtest).
func fast_forward(ticks: int) -> void:
	for tick: int in ticks:
		if sim.phase != TdSim.Phase.WAVE:
			return
		sim.step()
		_play_events()


## On to the next room of a long night, which is in the save data.
func go_on() -> void:
	_leaving = true
	RunRequest.mode = RunRequest.Mode.CONTINUE
	SceneRouter.go_to_game()


func leave() -> void:
	_leaving = true
	SceneRouter.go_to_menu()


## Where the run stands, for the pause.
func where_line() -> String:
	return RunWords.where(sim, start, tr)


func _layout() -> void:
	hud.layout(get_viewport_rect().size.aspect() < 1.0)
	# A new layout sizes the tray for its toys first, or the room would be framed twice.
	hud.refresh(sim)
	_layout_room()


func _layout_room() -> void:
	var full: Vector2 = get_viewport_rect().size
	room.fit(hud.free_rect(), full.x / full.y, full.y <= full.x)
	room.moments.slide(Vector3.ZERO)


## The tray takes more or less room than before: the camera slides there, it never jumps.
func _reframe() -> void:
	var full: Vector2 = get_viewport_rect().size
	room.reframe(hud.free_rect(), full.x / full.y, full.y <= full.x)


func _play_events() -> void:
	var events: TdEvents = sim.events
	for index: int in events.count():
		room.play_event(events, index)
		evening.play_event(events, index)
		match events.kind_at(index):
			TdEvents.Kind.FIRE:
				var tower_index: int = int(events.value(index, 0))
				if tower_index >= 0 and tower_index < sim.combat.towers.size():
					var toy: int = sim.combat.towers[tower_index].toy
					GameSfx.play(StringName("shot_%s" % ToyCatalog.IDS[toy]), 0.08)
			TdEvents.Kind.IMPACT:
				GameSfx.play(&"impact", 0.1)
			TdEvents.Kind.DIED:
				var bug: int = int(events.value(index, 0))
				GameSfx.play(ToyRoomSounds.pop_of(bug), 0.12)
				if EnemyCatalog.is_boss(bug):
					_boss_down(bug, events.value(index, 2))
					if not Juice.reduced_motion:
						HitStop.trigger(get_tree(), 0.3, 0.08)
				elif _is_last_bug():
					room.moments.last_bug(
						RoomSpace.world(events.value(index, 1), events.value(index, 2))
					)
			TdEvents.Kind.LEAKED:
				GameSfx.play(&"leak")
			TdEvents.Kind.BOSS_IN:
				# The boss itself steps in, which can be seconds after the wave began.
				GameSfx.play(ToyRoomSounds.call_of(int(events.value(index, 0))), 0.0)
				GameSfx.play(&"boss_arrive", 0.0)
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
			TdEvents.Kind.RESCUE:
				GameSfx.play(&"win", 0.0)
				var left: int = int(events.value(index, 0))
				hud.banner(tr("RESCUE_SHOUT").format({"lives": left}), 3.5)
			TdEvents.Kind.UNPACKED:
				GameSfx.play(ToyRoomSounds.load_of(int(events.value(index, 0))), 0.05)
			TdEvents.Kind.GUARDED:
				GameSfx.play(&"bark")
			TdEvents.Kind.GULP:
				GameSfx.play(&"gulp", 0.1)
			TdEvents.Kind.KICK:
				GameSfx.play(&"kick", 0.0)
			TdEvents.Kind.ROLLED:
				GameSfx.play(&"wagon", 0.0)
				hud.banner(tr("TOAST_KICK"), 3.0)
			TdEvents.Kind.WON, TdEvents.Kind.LOST:
				_finish.call_deferred()
			_:
				MoveNews.play(events, index)
	events.clear()


func _on_wave_cleared(wave: int, bonus: int) -> void:
	var boss: bool = _had_boss(wave)
	GameSfx.play(&"boss_clear" if boss else &"wave_clear", 0.0)
	room.moments.celebrate(room.toy_box(), boss)
	if sim.plan.is_puzzle():
		return
	var line: String = tr("TOAST_WAVE_CLEARED").format({"wave": wave, "coins": bonus})
	var best: Vector2i = room.tags.show_wave(sim.combat)
	var gift: String = RunWords.card(sim, tr)
	if best.x >= 0 and gift.is_empty():
		line += (
			"\n"
			+ tr("TOAST_BEST_TOY").format({"toy": tr(ToyCatalog.name_key(best.x)), "count": best.y})
		)
	hud.banner(line + gift, 3.4)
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
	MomentCard.over(hud, [tr("BUG_%s" % id), line], BOSS_TONE, hud.bug_picture(kind), 2.0, low)


func _boss_down(kind: int, y: float) -> void:
	var title: String = tr("BOSS_DOWN").format(
		{"name": tr("BUG_%s" % EnemyCatalog.IDS[kind].to_upper())}
	)
	MomentCard.over(hud, [title, ""], WON_TONE, null, 1.7, y < TdGrid.HEIGHT * 0.5)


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
	var moved: bool = MoveNews.after_wave(self)
	if sim.cards.is_choosing(sim) and not Juice.reduced_motion:
		# The paper scraps first, then the choice.
		build.blocked = true
		create_tween().tween_callback(_offer_sticker).set_delay(
			STICKER_WAIT + RoomMover.ROLL_SECONDS * float(moved)
		)
		return
	_offer_sticker()


func _offer_sticker() -> void:
	_check_sticker()
	if not is_choosing():
		UiOverlay.focus(hud.first_focus())


func _on_build_changed() -> void:
	var fresh: Vector2i = room.refresh()
	if fresh.x > 0:
		GameSfx.play(&"brick_snap", 0.06)
	_save_run()


func _check_sticker() -> void:
	# The bot of the scripted playtest picks for itself.
	if is_choosing() or _results != null or bot != null:
		return
	if not sim.needs_sticker():
		evening.offer()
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
		MoveNews.after_wave(self, true)
	build.update_view()
	_save_run()
	UiOverlay.focus(hud.first_focus())
	evening.offer()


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
	if NightRun.goes_on(sim):
		NightPlay.save_next(sim, NightRun.by_worth(sim), 0, NightRun.things(sim)[0])
		_end_run(true, NightPlay.stairs.bind(self))
		return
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
	_end_run(book.won, _show_end.bind(book))


## The last moment in the room, then what comes after it.
func _end_run(won: bool, after: Callable) -> void:
	GameSfx.play(&"win" if won else &"lose", 0.0)
	_music.end(won)
	_after_outro = after
	var seconds: float = OUTRO_WON if won else OUTRO_LOST
	room.moments.run_over(room.toy_box(), won)
	if Juice.reduced_motion:
		after.call()
		return
	room.toys.run_over(won)
	_reframe()
	_show_outcome(won, seconds - 0.7)
	_outro_left = seconds


## The ribbon at the end of a run. After a loss it names the bugs that got in, with a picture of the
## one that cost the most.
func _show_outcome(won: bool, seconds: float) -> void:
	if won:
		MomentCard.over(hud, [tr("RESULT_WON"), ""], WON_TONE, null, seconds, false)
		return
	var review: RunReview = RunReview.of(sim)
	var culprit: Texture2D = null
	if not review.leaks.is_empty():
		culprit = hud.bug_picture(review.leaks[0].x)
	var words: PackedStringArray = [tr("RESULT_LOST"), review.leak_line(tr)]
	MomentCard.over(hud, words, BOSS_TONE, culprit, seconds, false)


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
	_results.menu_pressed.connect(leave)
	UiOverlay.open(hud, _results, self)
	if book.toy:
		_results.open_gift.call_deferred()
	elif book.won and not Platform.entitlements.is_full_game():
		_results.open_upsell.call_deferred()


func _finish_puzzle() -> void:
	if sim.phase == TdSim.Phase.LOST:
		puzzle.lost()
		return
	build.blocked = true
	hud.close_tray()
	var id: String = PuzzleCatalog.ids()[puzzle.index]
	var stars: int = MetaProgress.record_puzzle(Save.data, id, puzzle.hints_used > 0)
	Road.rest(Save.data)
	var fresh: PackedStringArray = AchievementBook.collect(Save.data)
	AchievementBook.sync(Save.data, Platform.backend)
	Save.save_game()
	GameSfx.play(&"win", 0.0)
	var done: PuzzleDoneScreen = PuzzleDoneScreen.create(
		puzzle.index, stars, puzzle.hints_used > 0, fresh
	)
	done.next_pressed.connect(_on_puzzle)
	done.menu_pressed.connect(leave)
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
	build.blocked = is_choosing()
	get_tree().paused = false
	Events.pause_changed.emit(false)
	# The button that had the focus may have gone while the pause was open.
	keep_focus.call_deferred()


## Keys and pads always have something to act on: when the focus is nowhere or on a control that
## was hidden (the start row as a wave begins), it goes to the first control on show.
func keep_focus() -> void:
	if build.blocked or build.mode != BuildInput.Mode.IDLE or not hud.is_tray_open():
		return
	if _pause_menu != null or is_choosing() or results() != null:
		return
	if InputHints.device == InputGlyphs.Device.TOUCH:
		return
	var owner: Control = get_viewport().gui_get_focus_owner()
	if owner == null or not owner.is_visible_in_tree():
		UiOverlay.focus(hud.first_focus())


func _on_start() -> void:
	if puzzle != null and sim.phase != TdSim.Phase.BUILD:
		puzzle.retry()
	elif not deed.warns():
		start_wave()


func _on_again() -> void:
	_leaving = true
	RunRequest.room = sim.room
	RunRequest.rung = sim.rung
	RunRequest.keepsake = sim.setup.keepsake
	RunRequest.deed = sim.plan.deed
	if not start.daily_key.is_empty():
		RunRequest.mode = RunRequest.Mode.DAILY
	elif not start.week.is_empty():
		RunRequest.mode = RunRequest.Mode.WEEKLY
	elif sim.plan.endless:
		RunRequest.mode = RunRequest.Mode.ENDLESS
	elif NightRun.plan_of(sim) != null:
		var short: bool = NightRun.plan_of(sim).is_short()
		RunRequest.mode = RunRequest.Mode.SHORT_NIGHT if short else RunRequest.Mode.NIGHT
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
