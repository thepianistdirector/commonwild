extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Journal = preload("res://prototype/journal.gd")


func test_swap_changes_credit_only_and_needs_new_agreement() -> void:
	for n in range(2, 5):
		var home := Valley.new(n)
		var other := Valley.new(n)
		other.choose(0, 1)
		assert_true(other.swap_helpers())
		assert_eq(other.picks[0], 0)
		for i in n:
			home.choose(i, 1)
			other.choose(i, 1)
		assert_false(other.swap_helpers())
		assert_eq(other.notes(), home.notes())
		assert_eq(other.stage(1), home.stage(1))
		assert_eq(other.code(), home.code(), "Public visits hide aliases")
		assert_ne(other.story(), home.story())
		assert_true("Ash dug" in home.story()[0])
		assert_true("Pip dug" in other.story()[0])
		assert_true("Ash planted" in other.story()[0])
		assert_false("Ash" in Valley.read_code(other.code()).story()[0])
		assert_false(other.advance() and other.swap_helpers())


func test_return_across_three_bells_and_read_old_page() -> void:
	var base := "user://credits-" + str(Time.get_ticks_usec())
	var book := Journal.new(base)
	assert_true(book.save("C12-1"))
	assert_false("Ash" in book.load_latest().story()[0], "No invented names for old saves")
	var home := Valley.new(4)
	home.swap_helpers()
	for day in [1, 2, 1]:
		for seat in 4:
			home.choose(seat, day)
		assert_true(book.save(home.page()))
		var returned = book.load_latest()
		assert_eq(returned.story(), home.story())
		assert_eq(returned.notes(), home.notes())
		assert_eq(returned.stage(1), 1)
		assert_true("Moss" in returned.story()[0] and "Wren" in returned.story()[0])
		home = returned
		home.advance()
	assert_false(book.save("C24-121-9"))
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func test_old_four_seat_page_keeps_the_exact_chronicle() -> void:
	var old = Valley.read_page("C14-112")
	assert_eq(old.story()[0], "The Digger led water west. The Planter's pear tree bloomed. The Mason braced it. The Piper answered.")
