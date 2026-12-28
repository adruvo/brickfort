extends GdUnitTestSuite
## What a phone shows: words of at least eleven points on a screen 390 wide or high (Letters), and
## on its side an order of its own (HudBand). A long message stays as long as it takes to read.

const POINTS: float = 11.0
## Windows of a phone, ScreenFit does the rest.
const UPRIGHT: Vector2i = Vector2i(390, 844)
const SIDEWAYS: Vector2i = Vector2i(844, 390)
const PHONE: float = 390.0

var _before: Vector2i


func before_test() -> void:
	_before = get_tree().root.size
	DevTools.force_automated = true
	RunRequest.reset()
	RunRequest.all_toys = true
	Save.data = SaveMigrations.defaults()
	get_tree().root.size = UPRIGHT


func after_test() -> void:
	get_tree().root.size = _before
	ScreenFit.apply(get_tree().root)
	RunRequest.all_toys = false
	RunRequest.reset()
	DevTools.force_automated = false
	TranslationServer.set_locale("en")
	Save.data = SaveMigrations.defaults()


func test_a_phone_is_known_by_its_points() -> void:
	assert_bool(ScreenFit.is_small(Vector2(390.0, 844.0), 1.0)).is_true()
	assert_bool(ScreenFit.is_small(Vector2(844.0, 390.0), 1.0)).is_true()
	assert_bool(ScreenFit.is_small(Vector2(2532.0, 1170.0), 3.0)).is_true()
	# A tablet, a desk and the smallest window on it.
	assert_bool(ScreenFit.is_small(Vector2(2388.0, 1668.0), 2.0)).is_false()
	assert_bool(ScreenFit.is_small(Vector2(1920.0, 1080.0), 1.0)).is_false()
	assert_bool(ScreenFit.is_small(Vector2(1280.0, 720.0), 1.0)).is_false()


func test_letters_grow_on_a_phone_and_go_back() -> void:
	var label: Label = auto_free(Label.new())
	add_child(label)
	Letters.put(label, 24)
	assert_int(label.get_theme_font_size(&"font_size")).is_equal(Letters.LEAST_SMALL)
	assert_int(Letters.of(50)).is_equal(50)
	Letters.fit(get_tree(), false)
	assert_int(label.get_theme_font_size(&"font_size")).is_equal(24)
	assert_float(float(Letters.LEAST_SMALL) * PHONE / 1080.0).is_greater_equal(POINTS)


func test_long_news_stay_until_they_are_read() -> void:
	var board: TrayBoard = auto_free(TrayBoard.new())
	add_child(board)
	var long: String = " ".join(
		PackedStringArray(range(22).map(func(_i: int) -> String: return "bug"))
	)
	assert_float(Letters.reading(long)).is_between(5.8, 7.0)
	board.announce(long, 2.0)
	board._process(5.5)
	assert_str(board.news()).is_equal(long)
	board._process(1.5)
	assert_str(board.news()).is_empty()
	board.announce("Two words", 4.5)
	board._process(4.4)
	assert_str(board.news()).is_equal("Two words")


func test_no_page_writes_smaller_than_eleven_points() -> void:
	for base: Vector2i in [UPRIGHT, SIDEWAYS]:
		get_tree().root.size = base
		var pages: Array[Control] = [
			(load("res://src/ui/main_menu/main_menu.tscn") as PackedScene).instantiate(),
			(load("res://src/ui/settings/settings_screen.tscn") as PackedScene).instantiate(),
			RoomSelectScreen.new(),
			ShelfScreen.new(),
			PuzzleScreen.new(),
			AchievementsScreen.new(),
			ChallengesScreen.new(),
			HouseScreen.new(),
			CreditsScreen.new(),
			PairsPage.new(),
			UpsellScreen.new(),
			StatsScreen.create(RunStats.new()),
		]
		for page: Control in pages:
			get_tree().root.add_child(page)
			await _frames(3)
			_check(page, "%s at %s" % [page.name, base])
			page.free()


func test_no_moment_of_a_run_writes_smaller_than_eleven_points() -> void:
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		for base: Vector2i in [UPRIGHT, SIDEWAYS]:
			get_tree().root.size = base
			var game: Game = await _game()
			_check(game.hud, "building at %s" % base)
			game.sim.wave = 6
			game.start_wave()
			game.fast_forward(200)
			await _frames(3)
			_check(game.hud, "wave at %s" % base)
			game.free()


func test_the_cards_of_an_evening_have_room_for_these_words() -> void:
	var icons: ToyIcons = auto_free(ToyIcons.new())
	add_child(icons)
	Settings.set_language("sk")
	for wide: bool in [true, false]:
		for card: int in CardCatalog.COUNT:
			var dealt: WaveCard = WaveCard.special(card, WaveCard.crowd(0, 12), 0)
			dealt.hard = true
			dealt.gift = CardCatalog.Gift.COINS
			var bugs: Array[Vector2i] = [Vector2i(0, 24), Vector2i(1, 12), Vector2i(2, 8)]
			var view: EveningCard = EveningCard.create(dealt, bugs, 180, icons, wide)
			get_tree().root.add_child(view)
			await await_idle_frame()
			var most: Vector2 = EveningCard.LYING if wide else EveningCard.UPRIGHT
			var need: Vector2 = (view.get_child(0) as Control).get_combined_minimum_size()
			var words: String = "%s %s of %s" % [CardCatalog.IDS[card], need, most]
			var fits: bool = need.x <= most.x and need.y <= most.y
			assert_bool(fits).override_failure_message(words).is_true()
			view.free()
	Settings.set_language("")


func test_on_its_side_numbers_and_words_lie_on_a_board_over_the_rug() -> void:
	get_tree().root.size = SIDEWAYS
	var game: Game = await _game()
	var hud: GameHud = game.hud
	var screen: Rect2 = hud.get_viewport_rect()
	assert_float(screen.size.x).is_equal_approx(2337.0, 3.0)
	assert_bool(hud.band.used).is_true()
	for part: Control in [hud.top.stats, hud.board]:
		assert_bool(hud.band.is_ancestor_of(part)).is_true()
		assert_bool(hud.band.get_global_rect().grow(1.0).encloses(part.get_global_rect())).is_true()
	for part: Control in [hud.start_button, hud.pause_button, hud.shop]:
		var words: String = "%s at %s on %s" % [part.name, part.get_global_rect(), screen]
		var inside: bool = screen.grow(1.0).encloses(part.get_global_rect())
		assert_bool(inside).override_failure_message(words).is_true()
	assert_float(hud.free_rect().position.y * screen.size.y).is_greater_equal(HudBand.HIGH - 1.0)
	(
		assert_bool(hud.band.get_global_rect().intersects(hud.pause_button.get_global_rect()))
		. is_false()
	)
	# A finger is 44 points high.
	for button: ToyButton in hud.toy_buttons:
		if button.visible:
			assert_float(button.size.y * PHONE / 1080.0).is_greater_equal(43.9)
	# The flicks hang under the pause button, and no word lies under them.
	hud.top.flicks.show()
	await _frames(2)
	var flicks: Rect2 = hud.top.flicks.get_global_rect()
	assert_bool(hud.band.get_global_rect().intersects(flicks)).is_false()
	assert_float(flicks.end.x).is_less_equal(screen.size.x - hud.tray_wide())
	# Turned upright both are back in the tray, and nothing is lost.
	get_tree().root.size = UPRIGHT
	await _frames(3)
	assert_bool(hud.band.visible).is_false()
	assert_bool(hud.board.is_visible_in_tree()).is_true()
	assert_int(hud.top.stats.get_index()).is_equal(0)
	assert_int(hud.board.get_index()).is_equal(1)
	game.free()


func _game() -> Game:
	RunRequest.forced_seed = 1003
	var game: Game = (load("res://src/game/game.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(game)
	await _frames(4)
	return game


func _frames(count: int) -> void:
	for frame: int in count:
		await await_idle_frame()


## Every word on show under a node.
func _check(root: Node, where: String) -> void:
	var small: PackedStringArray = PackedStringArray()
	for type: String in ["Label", "Button"]:
		for node: Node in root.find_children("*", type, true, false):
			var control: Control = node as Control
			var text: String = control.get(&"text")
			if text.is_empty() or not control.is_visible_in_tree():
				continue
			var points: float = float(control.get_theme_font_size(&"font_size")) * PHONE / 1080.0
			if points < POINTS:
				small.append("%s '%s' %.1f" % [control.name, text.left(24), points])
	(
		assert_str("\n".join(small))
		. override_failure_message(where + "\n" + "\n".join(small))
		. is_empty()
	)
