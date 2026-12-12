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


class FailedCopy extends Packet:
	var attempted := ""

	func _write(path: String, value: String) -> bool:
		attempted = path.get_base_dir()
		if path.ends_with("memory.json"):
			return false
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(value)
		file.close()
		return true


func test_partial_export_is_removed_and_orchard_notes_explain_the_inference() -> void:
	var memory := Memory.new(Valley.read_page("C22-112-1"))
	memory.select("orchard")
	var packet := FailedCopy.new()
	assert_false(packet.save(memory))
	assert_false(packet.attempted.is_empty())
	assert_false(DirAccess.dir_exists_absolute(packet.attempted))
	var desk = preload("res://prototype/keepsake.gd").new(Valley.read_page("C22-112-1"))
	desk.memory.select("orchard")
	assert_eq(desk.disclosure(), "")
	desk.memory.toggle_notes()
	assert_true("both banks" in desk.disclosure())
