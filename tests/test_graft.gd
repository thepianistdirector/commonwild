extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Memory = preload("res://prototype/memory.gd")
const Packet = preload("res://prototype/packet.gd")
const Operations = preload("res://prototype/operations.gd")


func garden(path: String, people: int):
	var home = Valley.read_page("C22-" + path + "-1")
	home.consent(0, true)
	home.consent(1, true)
	var v = Valley.plant(home.offer(), people)
	for i in people:
		v.choose(i, 1)
	return v


func test_opposite_banks_need_every_hand_and_only_complete_work_survives() -> void:
	for people in [2,3,4]:
		var v = garden("112", people)
		var first: String = v.page()
		assert_eq(v.graft(1, 1), "wait")
		assert_eq(v.graft(0, 1), "pass")
		assert_eq(v.graft(1, 1), "opposite")
		assert_eq(v.page(), first)
		for i in range(1, people):
			assert_eq(v.graft(i, 2 if i != 3 else 1), "grown" if i == people-1 else "pass")
		assert_ne(v.page(), first)
		assert_eq(v.graft(0, 1), "closed")
		var read = Valley.read_page(v.page())
		assert_eq(read.story(), v.story())
		assert_eq(read.notes(), v.notes())
		assert_eq(read.stage(2), 2)
		assert_eq(read.stage(1), 1)
		assert_eq(Valley.read_page(first).stage(2), 0)
		assert_eq(Valley.read_page(v.page() + "2"), null)
		for i in people:
			assert_true(Valley.HELPERS[i] in read.story()[-1])


func test_local_choice_and_inherited_orchard_both_change_the_result() -> void:
	var gold = garden("112", 2)
	var bloom = garden("122", 2)
	var west = garden("112", 2)
	for v in [gold, bloom, west]:
		var from := 2 if v == west else 1
		v.graft(0, from)
		v.graft(1, 3 - from)
		var desk := Memory.new(v)
		desk.toggle_notes()
		var packet := Packet.build(desk)
		assert_false(JSON.stringify(packet).contains("Ash"))
		assert_true(Operations.valid(packet))
	assert_ne(gold.notes(), bloom.notes())
	assert_ne(west.notes(), gold.notes())
	assert_ne(gold.story(), bloom.story())
	assert_eq(bloom.stage(2), 1)
	assert_eq(west.stage(1), 2)
	assert_eq(west.stage(2), 0)
