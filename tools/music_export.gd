extends SceneTree
## Renders every theme of MusicBook into out/music so people can listen to it, and measures it:
##   <theme>.wav   building, waves that grow, the boss and building again, as in the game
##   <theme>.png   waveform and spectrogram of that
## Run: tools\music_export.cmd [theme]

const OUT_DIR: String = "res://out/music"
## Seconds of one scene in the file.
const SCENE: float = 24.0


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var only: PackedStringArray = OS.get_cmdline_user_args()
	var memory: int = 0
	var time: int = 0
	for theme: MusicTheme in MusicBook.themes():
		if not only.is_empty() and not only.has(String(theme.id)):
			continue
		for problem: String in theme.problems():
			printerr(problem)
		var started: int = Time.get_ticks_msec()
		var stems: Array[MusicStem] = MusicRenderer.new().render(theme)
		var spent: int = Time.get_ticks_msec() - started
		var bytes: int = 0
		for stem: MusicStem in stems:
			bytes += stem.to_stream(theme.loops).data.size()
		spent = Time.get_ticks_msec() - started
		memory += bytes
		time += spent
		_report(theme, stems, spent, bytes)
		_export(theme, stems)
	print("TOTAL render %d ms, memory %.1f MB" % [time, float(memory) / 1048576.0])
	quit()


func _report(theme: MusicTheme, stems: Array[MusicStem], spent: int, bytes: int) -> void:
	print(
		(
			"%s: %.1f s, %d layers, %.1f min until all meet again, rendered in %d ms, %.2f MB"
			% [
				theme.id,
				theme.seconds(),
				stems.size(),
				float(theme.round_bars()) * theme.bar_seconds / 60.0,
				spent,
				float(bytes) / 1048576.0
			]
		)
	)
	_measure("all", MusicAnalysis.mix(stems), false)
	if stems.size() > 1:
		for stem: MusicStem in stems:
			_measure(String(stem.id), stem.left, theme.loops)


func _measure(title: String, samples: PackedFloat32Array, loops: bool) -> void:
	var rate: int = MusicVoices.RATE
	print(
		(
			"  %-9s rms %6.1f dB  loudest %6.1f dB  peak %5.1f dB  dc %.5f  quiet %.2f s  click %.1f%s"
			% [
				title,
				linear_to_db(MusicAnalysis.rms(samples)),
				linear_to_db(MusicAnalysis.loudest_moment(samples, rate)),
				linear_to_db(MusicAnalysis.peak(samples)),
				MusicAnalysis.offset(samples),
				MusicAnalysis.longest_quiet(samples, 0.0005, rate),
				MusicAnalysis.worst_click(samples),
				"  seam %.2f" % MusicAnalysis.seam_roughness(samples) if loops else "",
			]
		)
	)


## The theme as somebody hears it who plays: its layers come and go like in the scenes of TOUR.
func _export(theme: MusicTheme, stems: Array[MusicStem]) -> void:
	var path: String = OUT_DIR.path_join(String(theme.id))
	var full: MusicStem = MusicStem.new()
	full.left = _tour(theme, stems, false)
	full.right = _tour(theme, stems, true)
	full.to_stream(false, false).save_to_wav(path + ".wav")
	MusicAnalysis.picture(full.left, MusicVoices.RATE).save_png(path + ".png")


func _tour(theme: MusicTheme, stems: Array[MusicStem], right: bool) -> PackedFloat32Array:
	var rate: float = float(MusicVoices.RATE)
	var scenes: Array[Dictionary] = _scenes(theme)
	var frames: int = stems[0].frames()
	if theme.loops:
		frames = int(SCENE * float(scenes.size()) * rate)
	var sum: PackedFloat32Array = PackedFloat32Array()
	sum.resize(frames)
	var fade: float = 1.0 / (theme.layer_fade * rate)
	for stem: MusicStem in stems:
		var samples: PackedFloat32Array = stem.right if right and stem.is_stereo() else stem.left
		var own: int = samples.size()
		var level: float = scenes[0].get(stem.id, 1.0)
		for frame: int in frames:
			var scene: int = mini(int(float(frame) / rate / SCENE), scenes.size() - 1)
			var wanted: float = scenes[scene].get(stem.id, 1.0)
			level = move_toward(level, wanted, fade)
			sum[frame] += samples[frame % own] * level
	return sum


## Building twice, waves 2, 9 and 18, the boss, and building again.
func _scenes(theme: MusicTheme) -> Array[Dictionary]:
	if theme.layer_index(&"boss") < 0:
		return [{&"answer": 0.0}, {}, {}]
	return [
		MusicPlan.levels(0, 1, false, 20, false),
		MusicPlan.levels(2, 1, false, 20, false),
		MusicPlan.levels(1, 2, true, 20, false),
		MusicPlan.levels(0, 9, true, 20, false),
		MusicPlan.levels(1, 18, true, 20, false),
		MusicPlan.levels(1, 20, true, 20, true),
		MusicPlan.levels(0, 1, false, 20, false),
	]
