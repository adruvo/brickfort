class_name Game
extends Control
## One run of Brickfort: builds the room view and the HUD around a TdSim, steps the sim
## at a fixed rate, turns sim events into effects and sound, saves the run in every build
## phase and books the result at the end. All rules are in src/sim.

const SPEEDS: Array[int] = [1, 2, 3]

## The speed the player chose last, kept between runs.
static var chosen_speed: int = 1

var sim: TdSim
var room: RoomView = RoomView.new()
var hud: GameHud = GameHud.new()
var build: BuildInput = BuildInput.new()
var daily_key: String = ""
## Extra speed for the scripted playtest and the tests.
var time_boost: int = 1
## Set by the scripted playtest: plays the build phases.
var bot: TdBot

var _ticker: FixedTick = FixedTick.new(TdSim.TICKS_PER_SECOND, 40)
var _shake: ScreenShake = ScreenShake.new()
var _pause_menu: PauseMenu
var _picker: StickerPicker
var _results: ResultsScreen
var _leaving: bool = false


func _ready() -> void:
	GameSfx.register()
	sim = _create_sim()
	GameSfx.start_music(sim.room)
	room.room = sim.room
	add_child(room)
	add_child(hud)
	add_child(build)
	room.bind(sim)
	build.bind(sim, room, hud)
	build.changed.connect(_on_build_changed)
	hud.start_pressed.connect(start_wave)
	hud.speed_pressed.connect(_on_speed)
	hud.pause_pressed.connect(open_pause)
	hud.speed = chosen_speed
	get_viewport().size_changed.connect(_layout)
	Events.safe_area_changed.connect(_layout)
	_layout()
	build.update_view()
	_save_run()
	UiOverlay.focus(hud.first_focus())
	_check_sticker.call_deferred()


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
	var alpha: float = _ticker.alpha() if sim.phase == TdSim.Phase.WAVE else 1.0
	var still: bool = Juice.reduced_motion
	_shake.strength = 0.0 if still else Settings.data.screen_shake
	room.frame(alpha, delta, _shake.update(delta))
	if ticks > 0:
		hud.refresh(sim)


func _input(event: InputEvent) -> void:
	if build.handle_input(event):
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
	MetaProgress.mark_hint(Save.data, "start")
	if sim.wave >= 2:
		MetaProgress.mark_hint(Save.data, "maze")
	if sim.entry_active(1):
		MetaProgress.mark_hint(Save.data, "door")
	if sim.grid.has_belts:
		MetaProgress.mark_hint(Save.data, "belt")
	_ticker.reset()
	build.reset()
	room.refresh()
	_play_events()
	_announce_bug(WaveTable.new_kind(sim.wave, sim.room, sim.rung))


## Introduces a bug the first time a run meets it.
func _announce_bug(kind: int) -> void:
	var known: bool = kind <= EnemyCatalog.Kind.ANT
	if known or (sim.room == RoomCatalog.Room.KITCHEN and kind < EnemyCatalog.Kind.ROACH):
		return
	hud.banner(tr("BUG_%s_TEXT" % EnemyCatalog.IDS[kind].to_upper()), 4.0)
	if EnemyCatalog.is_boss(kind):
		GameSfx.play(&"lose", 0.0)
		_shake.add_trauma(0.7)


func open_pause() -> void:
	if _pause_menu != null or _leaving or _results != null or SceneRouter.is_transitioning:
		return
	build.reset()
	build.blocked = true
	get_tree().paused = true
	Events.pause_changed.emit(true)
	_pause_menu = PauseMenu.new()
	_pause_menu.resumed.connect(_on_resumed)
	_pause_menu.menu_requested.connect(_on_menu_requested)
	UiOverlay.open(hud, _pause_menu, self)


## Steps the sim without waiting for real time (tests and the scripted playtest).
func fast_forward(ticks: int) -> void:
	for tick: int in ticks:
		if sim.phase != TdSim.Phase.WAVE:
			return
		sim.step()
		_play_events()


func _create_sim() -> TdSim:
	var mode: RunRequest.Mode = RunRequest.mode
	var forced: int = RunRequest.forced_seed
	var wanted_room: int = RunRequest.room
	var wanted_rung: int = RunRequest.rung
	RunRequest.reset()
	var full_game: bool = Platform.entitlements.is_full_game()
	if mode == RunRequest.Mode.CONTINUE and MetaCatalog.can_continue(Save.data, full_game):
		var saved: Dictionary = MetaProgress.saved_run(Save.data)
		var loaded: TdSim = TdSim.from_dict(SimJson.dict_of(saved.get("sim")))
		if loaded != null:
			daily_key = str(saved.get("daily", ""))
			return loaded
	if mode == RunRequest.Mode.DAILY:
		var today: Dictionary = Time.get_date_dict_from_system(true)
		var year: int = today["year"]
		var month: int = today["month"]
		var day: int = today["day"]
		daily_key = MetaProgress.date_key(year, month, day)
		# The same toys and bricks for everyone, so the scores can be compared.
		var fair: RunSetup = RunSetup.everything() if full_game else RunSetup.new()
		var daily_room: int = day % RoomCatalog.COUNT if full_game else RoomCatalog.Room.BEDROOM
		return TdSim.new(SimRng.daily_seed(year, month, day), fair, daily_room)
	var seed_value: int = forced
	if seed_value == 0:
		seed_value = int(Time.get_unix_time_from_system() * 1000.0) ^ Time.get_ticks_usec()
	var setup: RunSetup = MetaCatalog.setup_for(MetaProgress.unlocked(Save.data), full_game)
	# The request may come from an old menu: the rules of the profile decide.
	if not MetaCatalog.room_open(Save.data, wanted_room, full_game):
		wanted_room = RoomCatalog.Room.BEDROOM
	wanted_rung = clampi(wanted_rung, 0, MetaCatalog.open_rung(Save.data, wanted_room, full_game))
	MetaProgress.set_last_choice(Save.data, wanted_room, wanted_rung)
	return TdSim.new(seed_value, setup, wanted_room, wanted_rung)


func _layout() -> void:
	var full: Vector2 = get_viewport_rect().size
	var portrait: bool = full.y > full.x
	hud.layout(portrait)
	room.fit(hud.free_rect(), full.x / full.y, not portrait)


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
				GameSfx.play(&"pop", 0.15)
				if EnemyCatalog.is_boss(int(events.value(index, 0))):
					_shake.add_trauma(0.8)
					if not Juice.reduced_motion:
						HitStop.trigger(get_tree(), 0.12)
			TdEvents.Kind.LEAKED:
				GameSfx.play(&"leak")
				_shake.add_trauma(0.4)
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
			TdEvents.Kind.GUARDED:
				GameSfx.play(&"bark")
			TdEvents.Kind.WON, TdEvents.Kind.LOST:
				_finish.call_deferred()
	events.clear()


func _on_wave_cleared(wave: int, bonus: int) -> void:
	GameSfx.play(&"wave_clear", 0.0)
	hud.banner(tr("TOAST_WAVE_CLEARED").format({"wave": wave, "coins": bonus}))
	_after_wave.call_deferred()


func _after_wave() -> void:
	if sim.is_over():
		return
	build.reset()
	room.refresh()
	_save_run()
	if sim.belts_just_turned():
		hud.banner(tr("TOAST_BELTS"), 3.5)
		GameSfx.play(&"belts", 0.0)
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
	if sim.phase != TdSim.Phase.BUILD or _leaving:
		return
	MetaProgress.save_run(Save.data, sim.to_dict(), daily_key)
	Save.save_game()


func _finish() -> void:
	if _results != null:
		return
	var won: bool = sim.phase == TdSim.Phase.WON
	var score: int = sim.score()
	build.reset()
	build.blocked = true
	hud.refresh(sim)
	var ranked: int = -1 if not daily_key.is_empty() else sim.rung
	var kitchen_before: bool = _kitchen_open()
	var stars: int = MetaProgress.record_run(
		Save.data, sim.waves_cleared, won, sim.lives, score, sim.room, ranked
	)
	MetaProgress.clear_run(Save.data)
	if not daily_key.is_empty():
		MetaProgress.record_daily(Save.data, daily_key, score)
		Platform.backend.submit_score(GameConfig.daily_board(daily_key), score)
	Platform.backend.add_stat_int(GameConfig.STAT_RUNS, 1)
	Platform.backend.add_stat_int(GameConfig.STAT_WAVES, sim.waves_cleared)
	if won:
		Platform.backend.unlock_achievement(GameConfig.ACHIEVEMENT_FIRST_WIN)
	Platform.backend.store_stats()
	Save.save_game()
	GameSfx.play(&"win" if won else &"lose", 0.0)
	_results = ResultsScreen.create(won, sim.waves_cleared, score, stars, daily_key)
	_results.stats = sim.combat.stats
	if won and ranked >= 0:
		var open: int = MetaCatalog.open_rung(Save.data, sim.room, true)
		if open > sim.rung and Platform.entitlements.is_full_game():
			_results.news = tr("RESULT_NEXT_STEP").format({"step": sim.rung + 1})
	if _kitchen_open() and not kitchen_before:
		_results.news = tr("RESULT_KITCHEN")
	_results.again_pressed.connect(_on_again)
	_results.menu_pressed.connect(_on_menu_requested)
	UiOverlay.open(hud, _results, self)
	if won and not Platform.entitlements.is_full_game():
		_results.open_upsell.call_deferred()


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


func _kitchen_open() -> bool:
	var full_game: bool = Platform.entitlements.is_full_game()
	return MetaCatalog.room_open(Save.data, RoomCatalog.Room.KITCHEN, full_game)


func _on_again() -> void:
	_leaving = true
	RunRequest.room = sim.room
	RunRequest.rung = sim.rung
	SceneRouter.go_to_game()


func _on_menu_requested() -> void:
	_leaving = true
	SceneRouter.go_to_menu()
