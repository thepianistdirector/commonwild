extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Journal = preload("res://prototype/journal.gd")


func test_a_visit_is_not_an_offer_and_each_helper_can_decline() -> void:
	for n in range(2, 5):
		var a := Valley.new(n)
		assert_eq(a.offer(), "")
		for side in [1, 1, 2]:
			for seat in n:
				a.choose(seat, side)
			a.advance()
		var old: String = a.page()
		var guest = Valley.read_code(a.code())
		for seat in n:
			assert_false(guest.consent(seat, true))
		assert_eq(guest.offer(), "")
		assert_false(a.consent(n, true))
		for i in n - 1:
			a.consent(i, true)
		assert_eq(a.offer(), "")
		a.consent(n - 1, false)
		a.consent(n - 1, true)
		assert_eq(a.offer(), "", "Declining cancels earlier votes")
		for i in n:
			a.consent(i, true)
		assert_ne(a.offer(), "")
		assert_eq(a.page(), old)
		assert_eq(Valley.read_page(old).offer(), "", "No persistent consent")


func test_second_valley_has_its_own_choice_lineage_and_score() -> void:
	var source = Valley.read_page("C22-112-1")
	for i in 2:
		source.consent(i, true)
	var seed: String = source.offer()
	for bad in [seed+"x", seed.to_lower(), seed.replace("112", "122"), "C12-112", source.page()]:
		assert_eq(Valley.plant(bad, 2), null)
	var b = Valley.plant(seed, 3)
	var c = Valley.plant(seed, 3)
	for j in 3:
		b.choose(j, 1)
		c.choose(j, 2)
	assert_ne(b.notes(), c.notes())
	assert_ne(b.story(), c.story())
	assert_ne(b.notes(), source.notes())
	assert_eq(b.stage(1), 1)
	assert_eq(c.stage(2), 1)
	assert_true("Amberfold" in b.story()[0])
	var restored = Valley.read_page(b.page())
	assert_eq(restored.notes(), b.notes())
	assert_eq(restored.story(), b.story())
	assert_eq(restored.page(), b.page())
	assert_eq(restored.code(), "", "Cannot present a guest garden as a source")
	assert_eq(source.page(), "C22-112-1")
