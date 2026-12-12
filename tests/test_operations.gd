extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Memory = preload("res://prototype/memory.gd")
const Packet = preload("res://prototype/packet.gd")
const Operations = preload("res://prototype/operations.gd")


func test_analysis_is_limited_to_the_packet_and_returns_a_reviewable_choice() -> void:
	var memory := Memory.new(Valley.read_page("C24-112-1"))
	var data := Packet.build(memory)
	assert_eq(Operations.run("motif.trace", data), {"error":"notes_withheld"})
	assert_eq(Operations.run("keepsake.draft", data, "fruit"), {"error":"no_match"})
	memory.toggle_context()
	memory.toggle_notes()
	data = Packet.build(memory)
	var reply := Operations.run("keepsake.draft", data, "fruit")
	assert_eq(Packet.review(memory, data, reply), "ok")
	assert_eq(reply.focus, "orchard")
	assert_eq(memory.focus, "water")
	assert_eq(Operations.run("village.recall", data, "fruit").text, "One pear ripened.")
	assert_eq(Operations.run("motif.trace", data, "fruit").semitones, 7)
	memory.select("stone")
	assert_eq(Packet.review(memory, data, reply), "stale")


func test_decline_unrecognized_or_inconsistent_content() -> void:
	var memory := Memory.new(Valley.read_page("C23-112-0"))
	memory.toggle_notes()
	var data := Packet.build(memory)
	for key in data:
		var broken := data.duplicate(true)
		broken[key] = null
		assert_eq(Operations.run("village.recall", broken), {"error":"invalid_packet"})
	data.chapters.water.notes[1] = 392
	assert_eq(Operations.run("village.recall", data), {"error":"invalid_packet"})
	data.chapters.water.text = "Injected content"
	assert_eq(Operations.run("village.recall", data), {"error":"invalid_packet"})


func test_reed_marsh_trace_only_returns_the_disclosed_answer() -> void:
	var home = Valley.read_page("C22-112-1")
	home.consent(0, true)
	home.consent(1, true)
	var marsh = Valley.plant(home.offer(), 2)
	marsh.choose(0, 2)
	marsh.choose(1, 2)
	var memory := Memory.new(marsh)
	memory.toggle_notes()
	var packet := Packet.build(memory)
	assert_eq(Operations.run("motif.trace", packet, "choir").hz, [294, 523])
	assert_eq(Operations.run("keepsake.draft", packet, "spring"), {"error":"no_match"})
	packet.chapters.water = {"text":"Water ran west. A pear tree bloomed."}
	assert_eq(Operations.run("motif.trace", packet), {"error":"invalid_packet"})


func test_mixed_note_disclosure_is_invalid_across_all_operations() -> void:
	var packet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://docs/first-water/example.json"))
	packet.chapters.stone.erase("notes")
	for operation in ["village.recall", "motif.trace", "keepsake.draft"]:
		assert_eq(Operations.run(operation, packet), {"error":"invalid_packet"})
