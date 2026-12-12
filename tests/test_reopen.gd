extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Memory = preload("res://prototype/memory.gd")
const Packet = preload("res://prototype/packet.gd")
const Desk = preload("res://prototype/keepsake.gd")


func test_offline_copy_cannot_expand_its_permissions() -> void:
	var source := Memory.new(Valley.read_page("C22-112-1"))
	source.select("orchard")
	var data := Packet.build(source)
	var other = Desk.from_copy(data)
	assert_eq(other.memory.suggest("last bell"), "")
	other.key(KEY_A)
	other.key(KEY_N)
	assert_eq(Packet.build(other.memory), data)
	assert_eq(other.memory.events.size(), 1)
	data.chapters.orchard.text = "Unexpected line"
	assert_eq(Desk.from_copy(data), null)
	assert_eq(other.memory.card().text, "One pear ripened.")


func test_open_a_copy_after_quitting_and_review_the_original_reply() -> void:
	var source := Memory.new(Valley.read_page("C22-112-1"))
	source.toggle_notes()
	source.toggle_context()
	var data := Packet.build(source)
	var other = Desk.from_copy(JSON.parse_string(JSON.stringify(data)))
	var reply := source.propose("stone")
	assert_eq(other.memory.preview(reply), "ok")
	other.key(KEY_2)
	assert_eq(other.memory.focus, "orchard")
	assert_eq(other.memory.accept(reply), "stale")
	assert_eq(source.focus, "water")
	other.key(KEY_N)
	assert_false(other.memory.with_notes)
	assert_true(other.memory.undo())
	assert_eq(other.memory.card().notes, [294, 440])
	data.chapters.stone.erase("notes")
	assert_eq(Desk.from_copy(data), null)
