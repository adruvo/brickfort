extends GdUnitTestSuite
## The words of the tray beside the rug have to fit in English and in Slovak: the names of all toys
## on their labels, and the trick of every bug on the lowest line of the wave note.

## The width of a niche with five in a row, and its least height (ToyShop).
const NICHE: Vector2 = Vector2(105.0, ToyShop.TILE_LABELLED)

var _locale: String = ""


func before() -> void:
	_locale = TranslationServer.get_locale()


func after() -> void:
	TranslationServer.set_locale(_locale)


func test_every_word_of_a_toy_name_fits_its_label() -> void:
	var font: Font = ToyButton.slim(
		ThemeDB.get_project_theme().get_font(&"font", &"SmallBoldLabel")
	)
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		var names: PackedStringArray = PackedStringArray()
		for toy: int in ToyCatalog.COUNT:
			names.append(tr(ToyCatalog.name_key(toy)))
		var letters: int = ToyButton.letters_for(names, font, NICHE)
		assert_int(letters).is_greater_equal(24)
		for full_name: String in names:
			assert_int(full_name.split(" ").size()).is_less_equal(2)
			for word: String in full_name.split(" "):
				var long: float = (
					font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
				)
				(
					assert_float(long)
					. override_failure_message("%s: %s is %d wide" % [locale, word, int(long)])
					. is_less_equal(NICHE.x - ToyButton.LABEL_EDGE * 2.0)
				)


func test_name_and_trick_of_every_bug_fit_beside_each_other() -> void:
	var theme: Theme = ThemeDB.get_project_theme()
	var bold: Font = theme.get_font(&"font", &"SmallBoldLabel")
	var slim: Font = ToyButton.slim(theme.default_font)
	# The note without its edges, the toys, the picture and the gaps between them.
	var note: float = GameHud.TRAY_WIDTH - 52.0 - WaveStrip.NOTE_EDGE * 2.0
	var free: float = note * (1.0 - WaveStrip.TOYS_WIDE_LOW) - 40.0 - 8.0 * 4.0
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		for kind: int in EnemyCatalog.COUNT:
			var head: String = tr("BUG_%s" % EnemyCatalog.IDS[kind].to_upper())
			var count: String = "x1" if EnemyCatalog.is_boss(kind) else "x24"
			var trick: String = tr(BugCounsel.trait_key(kind))
			var long: float = (
				bold.get_string_size(head + count, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26).x
				+ slim.get_string_size(trick, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24).x
			)
			(
				assert_float(long)
				. override_failure_message(
					"%s: %s, %s is %d wide, not %d" % [locale, head, trick, int(long), int(free)]
				)
				. is_less_equal(free)
			)
