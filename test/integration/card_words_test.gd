extends GdUnitTestSuite
## Every text of every card that lies over the room, in every language, on the two phones the
## pictures are taken with: no line may run out of its box and no box off the screen.

const GAME: String = "res://src/game/game.tscn"
const PHONES: Array[Vector2i] = [Vector2i(390, 844), Vector2i(540, 960)]
const TONE: Color = Color("ffd37a")

var _before: Vector2i


func before_test() -> void:
	_before = get_tree().root.size
	DevTools.force_automated = true
	# The cards stand where they come to rest.
	Juice.reduced_motion = true
	RunRequest.reset()
	RunRequest.all_toys = true
	Save.data = SaveMigrations.defaults()


func after_test() -> void:
	get_tree().root.size = _before
	ScreenFit.apply(get_tree().root)
	RunRequest.all_toys = false
	RunRequest.reset()
	DevTools.force_automated = false
	Juice.reduced_motion = false
	TranslationServer.set_locale("en")
	Save.data = SaveMigrations.defaults()


## Title, words and how many pictures stand beside them.
func _cards() -> Array[Array]:
	var cards: Array[Array] = []
	for pair: int in PairCatalog.COUNT:
		cards.append([tr(PairCatalog.name_key(pair)), tr(PairCatalog.text_key(pair)), 2])
	for card: int in CardCatalog.GUESTS + CardCatalog.LATE_GUESTS:
		cards.append([tr(CardCatalog.name_key(card)), tr(CardCatalog.text_key(card)), 1])
	for kind: int in EnemyCatalog.COUNT:
		if EnemyCatalog.is_boss(kind):
			var id: String = EnemyCatalog.IDS[kind].to_upper()
			var line: String = tr("BUG_%s_TEXT" % id).get_slice("! ", 1)
			cards.append([tr("BUG_%s" % id), line, 1])
			cards.append([tr("BOSS_DOWN").format({"name": tr("BUG_%s" % id)}), "", 0])
	for whim: int in WhimCatalog.COUNT:
		cards.append([tr(WhimCatalog.name_key(whim)), tr(WhimCatalog.text_key(whim)), 0])
	var review: RunReview = RunReview.new()
	for kind: int in [
		EnemyCatalog.Kind.CENTIPEDE, EnemyCatalog.Kind.DUNG_BEETLE, EnemyCatalog.Kind.BOMBARDIER
	]:
		review.leaks.append(Vector2i(kind, 88))
	cards.append([tr("RESULT_LOST"), review.leak_line(tr), 1])
	cards.append([tr("RESULT_WON"), "", 0])
	return cards


func test_no_card_over_the_room_lets_its_words_out() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	var picture: Texture2D = PlaceholderTexture2D.new()
	var wrong: PackedStringArray = PackedStringArray()
	for phone: Vector2i in PHONES:
		get_tree().root.size = phone
		await runner.simulate_frames(3)
		var game: Game = runner.scene()
		var screen: Rect2 = game.hud.get_viewport_rect()
		for language: String in TranslationServer.get_loaded_locales():
			TranslationServer.set_locale(language)
			for words: Array in _cards():
				var title: String = words[0]
				var line: String = words[1]
				var many: int = words[2]
				for low: bool in [false, true]:
					var shown: Texture2D = picture if many > 0 else null
					MomentCard.over(game.hud, [title, line], TONE, shown, 2.0, low)
					var card: MomentCard = game.hud.get_node(^"MomentCard")
					if many > 1:
						card.add_second(picture)
					if card.spills() > 0.5 or not screen.encloses(Rect2(card.position, card.size)):
						wrong.append("%s %s %s: %s" % [phone, language, low, title])
	assert_str("\n".join(wrong)).is_empty()


## The two cards before a wave lie one over the other on a phone, in boxes of one size.
func test_no_card_of_the_evening_is_smaller_than_its_words() -> void:
	var runner: GdUnitSceneRunner = scene_runner(GAME)
	var wrong: PackedStringArray = PackedStringArray()
	var bugs: Array[Vector2i] = []
	for kind: int in EveningCard.BUGS_SHOWN:
		bugs.append(Vector2i(kind, 88))
	for phone: Vector2i in PHONES:
		get_tree().root.size = phone
		await runner.simulate_frames(3)
		var game: Game = runner.scene()
		for language: String in TranslationServer.get_loaded_locales():
			TranslationServer.set_locale(language)
			for kind: int in CardCatalog.COUNT:
				var dealt: WaveCard = WaveCard.new()
				dealt.card = kind
				dealt.hard = true
				dealt.gift = CardCatalog.Gift.COINS
				var card: EveningCard = EveningCard.create(dealt, bugs, 390, game.hud.icons(), true)
				game.hud.add_child(card)
				card.size = EveningCard.LYING
				await runner.simulate_frames(1)
				var body: Control = card.get_child(0)
				var needs: Vector2 = body.get_combined_minimum_size()
				if needs.x > card.size.x + 0.5 or needs.y > card.size.y + 0.5:
					wrong.append("%s %s %s %s" % [phone, language, CardCatalog.IDS[kind], needs])
				card.free()
	assert_str("\n".join(wrong)).is_empty()
