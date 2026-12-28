extends GdUnitTestSuite
## The compositions of this game, measured: nobody can listen to them in a test.

const RATE: int = MusicVoices.RATE

var _stems: Dictionary[StringName, Array] = {}


func before() -> void:
	for theme: MusicTheme in MusicBook.themes():
		_stems[theme.id] = MusicRenderer.new().render(theme)


func _stems_of(theme: MusicTheme) -> Array[MusicStem]:
	var found: Array[MusicStem] = []
	found.assign(_stems[theme.id])
	return found


func test_the_notation_is_right_and_every_note_is_in_the_scale() -> void:
	for theme: MusicTheme in MusicBook.themes():
		assert_array(theme.problems()).is_empty()
		for layer: MusicLayer in theme.layers:
			for part: MusicPart in layer.parts:
				if MusicVoices.is_percussion(part.voice):
					continue
				for note: MusicNote in theme.notes_of(part):
					assert_bool(theme.is_in_scale(note.pitch)).is_true()
					assert_int(note.pitch).is_between(24, 100)


## Every combination of levels stays below full scale, not only the full mix.
func test_no_clipping_at_any_mix_of_layers() -> void:
	for theme: MusicTheme in MusicBook.themes():
		var left: float = 0.0
		var right: float = 0.0
		for stem: MusicStem in _stems_of(theme):
			left += MusicAnalysis.peak(stem.left)
			right += MusicAnalysis.peak(stem.right if stem.is_stereo() else stem.left)
		assert_float(maxf(left, right)).is_less_equal(MusicRenderer.CEILING + 0.001)


## What is heard together is quieter than the sounds of the game, and the moments of a run
## differ by a few decibels only: a wave is denser than building, not a shock.
func test_loudness_is_sane_next_to_the_sounds() -> void:
	for theme: MusicTheme in MusicBook.themes():
		if theme.layer_index(&"march") < 0:
			continue
		var stems: Array[MusicStem] = _stems_of(theme)
		var frames: int = stems[theme.layer_index(&"tune")].frames()
		var calm: float = _decibel(stems, MusicPlan.levels(0, 1, false, 20, false), frames)
		var wave: float = _decibel(stems, MusicPlan.levels(1, 10, true, 20, false), frames)
		var boss: float = _decibel(stems, MusicPlan.levels(1, 20, true, 20, true), frames)
		var text: String = "%s: %.1f, %.1f, %.1f dB" % [theme.id, calm, wave, boss]
		prints("loudness", text)
		assert_float(calm).override_failure_message(text).is_between(-33.0, -24.0)
		assert_float(wave - calm).override_failure_message(text).is_between(-1.0, 5.0)
		assert_float(boss - wave).override_failure_message(text).is_between(0.0, 6.0)
		assert_float(boss).override_failure_message(text).is_less(-19.0)


## A phone plays nothing below 500 Hz: what is left above it has to be heard there too.
func test_a_small_speaker_has_something_to_play() -> void:
	for theme: MusicTheme in MusicBook.themes():
		if theme.layer_index(&"march") < 0:
			continue
		var stems: Array[MusicStem] = _stems_of(theme)
		var frames: int = stems[theme.layer_index(&"tune")].frames()
		for levels: Dictionary[StringName, float] in [
			MusicPlan.levels(0, 1, false, 20, false),
			MusicPlan.levels(1, 1, false, 20, false),
			MusicPlan.levels(1, 10, true, 20, false),
			MusicPlan.levels(1, 20, true, 20, true),
		]:
			var sound: PackedFloat32Array = MusicAnalysis.mix(stems, false, levels, frames)
			var high: PackedFloat32Array = MusicAnalysis.above(sound, 500.0, MusicVoices.RATE)
			var loud: float = linear_to_db(MusicAnalysis.rms(high))
			prints("above 500 Hz", theme.id, snappedf(loud, 0.1))
			(
				assert_float(loud)
				. override_failure_message("%s has %.1f dB above 500 Hz" % [theme.id, loud])
				. is_greater_equal(-30.0)
			)


func _decibel(stems: Array[MusicStem], levels: Dictionary[StringName, float], frames: int) -> float:
	return linear_to_db(MusicAnalysis.rms(MusicAnalysis.mix(stems, false, levels, frames)))


## No sample stands alone: every tone rises and ends, every loop meets its own start.
func test_no_clicks() -> void:
	for theme: MusicTheme in MusicBook.themes():
		for stem: MusicStem in _stems_of(theme):
			var click: float = MusicAnalysis.worst_click(stem.left)
			(
				assert_float(click)
				. override_failure_message("%s/%s: %.1f" % [theme.id, stem.id, click])
				. is_less(9.0)
			)


## The long tones of a tune stand on the chord under them.
func test_the_tunes_belong_to_their_chords() -> void:
	for theme: MusicTheme in MusicBook.themes():
		var index: int = theme.layer_index(&"tune")
		if index < 0:
			continue
		var at_home: int = 0
		var all: int = 0
		for note: MusicNote in theme.notes_of(theme.layers[index].parts[0], theme.bar_count):
			if note.length < theme.bar_seconds * 0.45:
				continue
			all += 1
			var bar: int = int(note.start / theme.bar_seconds + 0.001)
			for tone: int in 3:
				var pitch: int = theme.root + theme.semitones(theme.chord_step(bar, tone))
				at_home += 1 if posmod(pitch - note.pitch, 12) == 0 else 0
		assert_int(all).is_greater(5)
		(
			assert_float(float(at_home) / float(all))
			. override_failure_message("%s: %d of %d" % [theme.id, at_home, all])
			. is_greater(0.85)
		)


func test_no_offset_no_holes_and_no_click_at_the_loop_point() -> void:
	for theme: MusicTheme in MusicBook.themes():
		if not theme.loops:
			continue
		for stem: MusicStem in _stems_of(theme):
			assert_float(absf(MusicAnalysis.offset(stem.left))).is_less(0.0002)
			(
				assert_float(MusicAnalysis.seam_roughness(stem.left))
				. override_failure_message("%s/%s clicks" % [theme.id, stem.id])
				. is_less(1.1)
			)
		var mix: PackedFloat32Array = MusicAnalysis.mix(_stems_of(theme))
		assert_float(MusicAnalysis.longest_quiet(mix, 0.0005, RATE)).is_less(1.0)


## No two neighbouring samples lie far apart, in no layer of no theme: that would be a tick. The
## high notes of the music box in the short pieces are steep by themselves.
func test_no_single_step_is_heard_as_a_click() -> void:
	for theme: MusicTheme in MusicBook.themes():
		for stem: MusicStem in _stems_of(theme):
			for side: PackedFloat32Array in [stem.left, stem.right]:
				var step: float = MusicAnalysis.biggest_step(side, 0, side.size())
				(
					assert_float(step)
					. override_failure_message("%s/%s steps %.3f" % [theme.id, stem.id, step])
					. is_less(0.12 if theme.loops else 0.16)
				)


## The energy of the spectrum sits on the notes of the scale.
func test_the_sound_is_in_the_scale_too() -> void:
	for theme: MusicTheme in MusicBook.themes():
		# Stings are too short and full of drums for this.
		if not theme.loops:
			continue
		var inside: float = 0.0
		var outside: float = 0.0
		var low: PackedFloat32Array = MusicAnalysis.thinned(_stems_of(theme)[0].left)
		for part: int in 24:
			var at: int = int(float(low.size() - MusicAnalysis.FFT_SIZE) * float(part) / 24.0)
			var bins: PackedFloat32Array = MusicAnalysis.spectrum(low, at)
			# From 150 Hz on, where a half tone is wider than two bins, to 470 Hz: above that
			# most peaks are overtones, and those are not in the scale.
			for bin: int in range(38, 120):
				if bins[bin] < bins[bin - 1] or bins[bin] < bins[bin + 1] or bins[bin] < 0.4:
					continue
				var bend: float = bins[bin - 1] - 2.0 * bins[bin] + bins[bin + 1]
				var exact: float = float(bin) + 0.5 * (bins[bin - 1] - bins[bin + 1]) / bend
				var hertz: float = exact * float(RATE) * 0.25 / float(MusicAnalysis.FFT_SIZE)
				var pitch: int = roundi(69.0 + 12.0 * log(hertz / 440.0) / log(2.0))
				if theme.is_in_scale(pitch):
					inside += bins[bin]
				else:
					outside += bins[bin]
		var share: float = outside / maxf(inside + outside, 0.001)
		assert_float(inside).is_greater(0.0)
		assert_float(share).override_failure_message("%s %.2f" % [theme.id, share]).is_less(0.2)
