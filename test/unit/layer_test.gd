extends GdUnitTestSuite
## The folders of src/ are layers: a file only knows classes of its own layer and of the ones below
## it (docs/architecture.md). Comments and texts do not count.

const LAYERS: Dictionary[String, int] = {
	"core": 0,
	"data": 1,
	"sim": 2,
	"profile": 3,
}
## Everything else draws, plays or talks to a platform and lies above all of them.
const TOP: int = 4
const NAME: String = "[A-Za-z_][A-Za-z0-9_]*"


func test_no_file_knows_a_class_of_a_higher_layer() -> void:
	var files: PackedStringArray = _files("res://src")
	assert_int(files.size()).is_greater(200)
	var layer_of: Dictionary[String, int] = {}
	for file: String in files:
		for line: String in FileAccess.get_file_as_string(file).split("\n"):
			if line.begins_with("class_name "):
				layer_of[line.trim_prefix("class_name ").strip_edges()] = _layer(file)
	for setting: Dictionary in ProjectSettings.get_property_list():
		var key: String = setting["name"]
		if key.begins_with("autoload/"):
			layer_of[key.trim_prefix("autoload/")] = TOP
	var wrong: PackedStringArray = PackedStringArray()
	for file: String in files:
		for word: String in _words(FileAccess.get_file_as_string(file)):
			if layer_of.get(word, 0) > _layer(file):
				wrong.append("%s knows %s" % [file, word])
	assert_array(wrong).is_empty()


## A new toy is its row in the table, its facts, what it does and how its shot looks, next to its
## model and texts. These two came late and have nothing else of their own.
func test_a_toy_lives_in_four_files() -> void:
	for toy: String in ["LENS", "PAINT"]:
		var found: PackedStringArray = PackedStringArray()
		for file: String in _files("res://src"):
			var is_box: bool = file.contains("puzzle") or file.ends_with("pair_catalog.gd")
			if is_box or file.ends_with("toy_models.gd"):
				continue
			var code: String = FileAccess.get_file_as_string(file)
			if code.contains("Toy.%s" % toy) or code.contains("\t%s,\n" % toy):
				found.append(file.get_file())
		var most: Array = ["toy_catalog.gd", "toy_facts.gd", "td_tricks.gd", "toy_shots.gd"]
		assert_array(Array(found)).contains_exactly_in_any_order(most)


## The same for a bug: its row, the toys that answer it, its waves, its looks and its habit.
func test_a_bug_lives_in_six_files_at_most() -> void:
	for bug: String in ["EARWIG", "FIREFLY", "WOODLOUSE", "LONGLEGS", "CATERPILLAR", "STAG"]:
		var found: Array[String] = []
		for file: String in _files("res://src"):
			if file.contains("puzzle") or file.ends_with("enemy_models.gd"):
				continue
			if FileAccess.get_file_as_string(file).contains("EnemyCatalog.Kind.%s" % bug):
				found.append(file.get_file())
		# The catalog names it without its class.
		assert_int(found.size()).override_failure_message("%s: %s" % [bug, found]).is_less_equal(5)
	for kind: int in EnemyCatalog.COUNT:
		assert_bool(BugLooks.BITS.has(kind)).is_true()
		assert_bool(BugLooks.POPS.has(kind) or EnemyCatalog.is_boss(kind)).is_true()


func _layer(file: String) -> int:
	return LAYERS.get(file.trim_prefix("res://src/").get_slice("/", 0), TOP)


## Every name in the code, once.
func _words(code: String) -> Array[String]:
	var strings: RegEx = RegEx.create_from_string('"[^"\\n]*"')
	var names: RegEx = RegEx.create_from_string(NAME)
	var found: Dictionary[String, bool] = {}
	for line: String in code.split("\n"):
		for hit: RegExMatch in names.search_all(strings.sub(line, "", true).get_slice("#", 0)):
			found[hit.get_string()] = true
	return found.keys()


func _files(folder: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			found.append(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		found.append_array(_files(folder.path_join(inner)))
	return found
