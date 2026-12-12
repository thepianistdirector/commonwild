extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Journal = preload("res://prototype/journal.gd")


func test_every_hand_is_needed_and_a_split_can_recover() -> void:
	for n in range(2, 5):
		var v := Valley.new(n)
		var dry := v.notes()
		assert_eq(v.choose(n, 1), "invalid")
		for i in range(n - 1):
			assert_eq(v.choose(i, 1), "waiting")
		assert_eq(v.choose(0, 1), "repeat")
		assert_eq(v.choose(n - 1, 2), "split")
		assert_eq(v.history, "")
		assert_eq(v.notes(), dry)
		assert_eq(v.choose(n - 1, 1), "bell")
		assert_ne(v.notes(), dry)
		assert_eq(v.stage(1), 1)
		assert_eq(v.stage(2), 0)
		assert_true("west" in v.story()[0])
		assert_eq(v.choose(0, 1), "rest")
		assert_true(v.advance())
		assert_false(v.advance())


func test_forks_last_through_dusk_and_a_visit() -> void:
	for path in ["111", "112", "121", "122", "211", "212", "221", "222"]:
		var v := Valley.new(2)
		for digit in path:
			v.choose(0, int(digit))
			assert_eq(v.choose(1, int(digit)), "bell")
			v.advance()
		var other = Valley.read_code(v.code())
		assert_eq(Valley.read_page(v.page()).story(), v.story())
		assert_eq(other.story().slice(1), v.story().slice(1))
		assert_false(other.credited)
		assert_eq(other.notes(), v.notes())
		assert_eq(other.stage(1), v.stage(1))
		assert_eq(other.stage(2), v.stage(2))
		assert_eq(other.choose(1, 2), "rest")
		assert_eq(other.history, path)
		assert_eq(other.story().size(), 3)
	for bad in ["", "C15-11", "C12-130", "C12-1111", "C12-1\n"]:
		assert_eq(Valley.read_code(bad), null)


func test_interrupted_and_damaged_pages_preserve_previous_bell() -> void:
	var base := "user://test-water-" + str(Time.get_ticks_usec())
	var book := Journal.new(base)
	assert_eq(book.load_latest(), null)
	assert_true(book.save("C12-1"))
	assert_false(book.save("broken"))
	assert_true(book.save("C12-12"))
	assert_eq(book.load_latest().history, "12")
	var file := FileAccess.open(base + ".2", FileAccess.WRITE)
	file.store_string("C12-11")
	file.close()
	assert_eq(book.load_latest().history, "1")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))
	assert_false(Journal.new(base + "/absent").save("C12-1"))
