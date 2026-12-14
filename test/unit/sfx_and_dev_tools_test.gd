extends GdUnitTestSuite


func test_tone_has_expected_format_and_length() -> void:
	var stream: AudioStreamWAV = SfxSynth.tone(440.0, 880.0, 0.1)
	assert_int(stream.format).is_equal(AudioStreamWAV.FORMAT_16_BITS)
	assert_int(stream.mix_rate).is_equal(SfxSynth.MIX_RATE)
	assert_bool(stream.stereo).is_false()
	assert_int(stream.data.size()).is_equal(4410 * 2)
	assert_float(stream.get_length()).is_equal_approx(0.1, 0.005)


func test_tone_is_audible_and_ends_silent() -> void:
	var data: PackedByteArray = SfxSynth.tone(440.0, 440.0, 0.1, 0.5).data
	var peak: int = 0
	for frame: int in data.size() / 2:
		peak = maxi(peak, absi(data.decode_s16(frame * 2)))
	assert_int(peak).is_between(3000, 17000)
	assert_int(absi(data.decode_s16(data.size() - 2))).is_less(50)


func test_tone_is_deterministic() -> void:
	var a: PackedByteArray = SfxSynth.tone(200.0, 100.0, 0.05, 0.4, 0.3, 5).data
	var b: PackedByteArray = SfxSynth.tone(200.0, 100.0, 0.05, 0.4, 0.3, 5).data
	assert_bool(a == b).is_true()


func test_presets_exist() -> void:
	var presets: Array[AudioStreamWAV] = [
		SfxSynth.hover(),
		SfxSynth.click(),
		SfxSynth.confirm(),
		SfxSynth.back(),
		SfxSynth.pickup(),
		SfxSynth.error(),
	]
	for stream: AudioStreamWAV in presets:
		assert_int(stream.data.size()).is_greater(100)


func test_zero_duration_still_gives_a_valid_stream() -> void:
	assert_int(SfxSynth.tone(440.0, 440.0, 0.0).data.size()).is_equal(2)


func test_dev_tools_argument_parsing() -> void:
	var arguments: PackedStringArray = PackedStringArray(["--autoplay=smoke", "--bench", "x"])
	assert_str(DevTools.argument(arguments, "--autoplay")).is_equal("smoke")
	assert_str(DevTools.argument(arguments, "--bench")).is_equal("1")
	assert_str(DevTools.argument(arguments, "--missing")).is_equal("")
	assert_str(DevTools.argument(PackedStringArray(["--autoplayer=1"]), "--autoplay")).is_equal("")


func test_dev_tools_scripts_exist_and_tests_are_not_automated() -> void:
	for flag: String in DevTools.TOOLS:
		assert_bool(ResourceLoader.exists(DevTools.TOOLS[flag])).is_true()
	assert_bool(DevTools.is_automated()).is_false()
	DevTools.force_automated = true
	assert_bool(DevTools.is_automated()).is_true()
	DevTools.force_automated = false


func test_music_loop_ends_inside_the_data() -> void:
	var music: AudioStreamWAV = GameSfx.make_music()
	@warning_ignore("integer_division")
	assert_int(music.loop_end).is_less(music.data.size() / 2)


func _peak(stream: AudioStreamWAV) -> int:
	var peak: int = 0
	for frame: int in stream.data.size() / 2:
		peak = maxi(peak, absi(stream.data.decode_s16(frame * 2)))
	return peak


func test_a_voice_has_exactly_the_peak_it_was_asked_for() -> void:
	var voice: SfxVoice = SfxVoice.new(1)
	voice.tone(220.0, 440.0, 0.1, 5.0).strike(900.0, 0.1, 3.0, SfxVoice.TIN).noise(
		4000.0, 400.0, 0.1, 9.0
	)
	assert_int(_peak(voice.stream(0.5))).is_between(13000, 16384)
	assert_int(_peak(voice.stream(7.0))).is_less(29500)


func test_every_toy_bug_and_boss_has_its_own_sound_without_clipping() -> void:
	var sounds: Dictionary[StringName, AudioStreamWAV] = ToyRoomSounds.all()
	for toy: int in ToyCatalog.COUNT:
		assert_bool(sounds.has(StringName("shot_" + ToyCatalog.IDS[toy]))).is_true()
	for kind: int in EnemyCatalog.COUNT:
		assert_bool(sounds.has(ToyRoomSounds.pop_of(kind))).is_true()
		if EnemyCatalog.is_boss(kind):
			assert_bool(sounds.has(ToyRoomSounds.call_of(kind))).is_true()
	var seen: Dictionary[int, StringName] = {}
	for sound: StringName in sounds:
		var stream: AudioStreamWAV = sounds[sound]
		# Loud enough to hear, with room for seven others, and it ends in silence.
		assert_int(_peak(stream)).is_between(1500, int(ToyRoomSounds.LOUD * 32767.0) + 1)
		assert_int(absi(stream.data.decode_s16(stream.data.size() - 2))).is_less(40)
		var print_of: int = hash(stream.data)
		assert_bool(seen.has(print_of)).is_false()
		seen[print_of] = sound
