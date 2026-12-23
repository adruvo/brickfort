extends GdUnitTestSuite
## The words of the tray beside the rug have to fit in English and in Slovak: the trick of every bug
## in a line of the wave note.

var _locale: String = ""


func before() -> void:
	_locale = TranslationServer.get_locale()


func after() -> void:
	TranslationServer.set_locale(_locale)


func test_name_and_trick_of_every_bug_fit_under_each_other() -> void:
	var theme: Theme = ThemeDB.get_project_theme()
	var bold: Font = theme.get_font(&"font", &"SmallBoldLabel")
	var slim: Font = BugFacts.slim()
	# The note without its edges, the toys, the picture and the gaps between them.
	var note: float = GameHud.TRAY_WIDTH - 52.0 - WaveStrip.NOTE_EDGE * 2.0
	var free: float = note * (1.0 - WaveStrip.TOYS_WIDE) - 96.0 - 8.0 * 2.0
	for locale: String in ["en", "sk"]:
		TranslationServer.set_locale(locale)
		for kind: int in EnemyCatalog.COUNT:
			var head: String = tr("BUG_%s" % EnemyCatalog.IDS[kind].to_upper())
			var count: String = " x1" if EnemyCatalog.is_boss(kind) else " x24"
			var trick: String = tr(BugCounsel.trait_key(kind))
			var name_long: float = _long(bold, head + count, 28)
			var long: float = maxf(name_long, _long(slim, trick, 24))
			(
				assert_float(long)
				. override_failure_message(
					"%s: %s, %s is %d wide, not %d" % [locale, head, trick, int(long), int(free)]
				)
				. is_less_equal(free)
			)


func _long(font: Font, text: String, letters: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, letters).x
