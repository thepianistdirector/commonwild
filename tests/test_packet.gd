extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Memory = preload("res://prototype/memory.gd")
const Packet = preload("res://prototype/packet.gd")


func test_share_only_selected_content_and_guard_a_return() -> void:
	var memory := Memory.new(Valley.read_page("C24-112-1"))
	memory.select("stone")
	var packet := Packet.build(memory)
	assert_eq(packet.chapters.keys(), ["stone"])
	assert_eq(packet.chapters.stone, {"text":"The last bell rang at Amberfold."})
	for secret in ["notes", "Moss", "Ash", "C24", "pear", "west", "Pip"]:
		assert_false(JSON.stringify(packet).contains(secret))
	var reply := memory.propose("orchard")
	assert_eq(Packet.review(memory, packet, reply), "outside")
	memory.toggle_context()
	assert_eq(Packet.review(memory, packet, reply), "stale")
	packet = Packet.build(memory)
	assert_eq(packet.chapters.size(), 3)
	assert_eq(Packet.review(memory, packet, memory.propose("orchard")), "ok")
	assert_eq(memory.focus, "stone")
	assert_true(memory.undo())
	assert_eq(Packet.build(memory).chapters.size(), 1)
	memory.toggle_notes()
	assert_eq(Packet.build(memory).chapters.stone.notes, [294, 659])
	assert_true(Packet.score(Packet.build(memory)).ends_with("D e |]\n"))
