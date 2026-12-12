extends "res://tests/test_case.gd"

const Journal = preload("res://prototype/journal.gd")


class Interrupted extends Journal:
	var denied := ""

	func _read(path: String) -> FileAccess:
		if path == denied:
			return null
		return FileAccess.open(path, FileAccess.READ)


func hashes(base: String) -> Array:
	return [FileAccess.get_sha256(base + ".1"), FileAccess.get_sha256(base + ".2")]


func test_one_unreadable_page_blocks_rotation_until_recovery() -> void:
	var base := "user://read-fault-" + str(Time.get_ticks_usec())
	var book := Interrupted.new(base)
	assert_true(book.save("C12-1"))
	assert_true(book.save("C12-12"))
	var before := hashes(base)
	for slot in [2, 1]:
		book.denied = base + "." + str(slot)
		assert_false(book.save("C12-121"))
		assert_eq(hashes(base), before)
	book.denied = ""
	assert_eq(book.load_latest().history, "12")
	assert_true(book.save("C12-121"))
	assert_eq(book.load_latest().history, "121")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func test_valid_future_pages_survive_two_attempted_bells() -> void:
	var base := "user://new-format-" + str(Time.get_ticks_usec())
	var book := Journal.new(base)
	for i in [1, 2]:
		var body := str(i) + "|C92-" + "1".repeat(i)
		var file := FileAccess.open(base + "." + str(i), FileAccess.WRITE)
		file.store_string(body + "|" + body.sha256_text())
		file.close()
	var before := hashes(base)
	assert_false(book.save("C12-1"))
	assert_false(book.save("C12-11"))
	assert_eq(hashes(base), before)
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


class DelayedRead extends Journal:
	var deny_new := true

	func _read(path: String) -> FileAccess:
		# Slot two does not exist until the second rename succeeds.
		if deny_new and path.ends_with(".2"):
			return null
		return FileAccess.open(path, FileAccess.READ)


func test_an_uncertain_read_never_offers_yesterdays_branch() -> void:
	var base := "user://resume-fault-" + str(Time.get_ticks_usec())
	var book := Interrupted.new(base)
	assert_true(book.save("C12-1"))
	assert_true(book.save("C12-12"))
	book.denied = base + ".2"
	assert_true(book.load_latest() == null)
	book.denied = ""
	assert_false(book.save("C12-11"))
	assert_eq(book.load_latest().history, "12")
	assert_true(book.save("C12-121"))
	assert_eq(Journal.new(base).load_latest().history, "121")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func test_retry_after_rename_only_verifies_the_same_page() -> void:
	var base := "user://verify-fault-" + str(Time.get_ticks_usec())
	var book := DelayedRead.new(base)
	assert_true(book.save("C12-1"))
	assert_false(book.save("C12-12"))
	var written := hashes(base)
	assert_eq(Journal.new(base).load_latest().history, "12")
	assert_false(book.save("C12-12"))
	book.deny_new = false
	assert_false(book.save("C12-11"))
	assert_true(book.save("C12-12"))
	assert_eq(hashes(base), written)
	assert_eq(Journal.new(base).load_latest().history, "12")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func test_stale_session_cannot_overwrite_a_newer_morning() -> void:
	var base := "user://two-homes-" + str(Time.get_ticks_usec())
	var first := Journal.new(base)
	var second := Journal.new(base)
	assert_true(first.save("C12-1"))
	assert_eq(first.load_latest().history, "1")
	assert_eq(second.load_latest().history, "1")
	assert_true(first.save("C12-12"))
	var written := hashes(base)
	assert_false(second.save("C12-11"))
	assert_false(second.save("C12-11"))
	assert_eq(hashes(base), written)
	assert_eq(second.load_latest().history, "12")
	assert_true(second.save("C12-121"))
	assert_eq(first.load_latest().history, "121")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))


func test_pending_page_lost_or_superseded_requires_reload() -> void:
	for replace in [false, true]:
		var base := "user://lost-page-" + str(Time.get_ticks_usec())
		var book := DelayedRead.new(base)
		assert_true(book.save("C12-1"))
		assert_false(book.save("C12-12"))
		assert_false(book.pending.is_empty())
		if replace:
			assert_true(Journal.new(base).save("C12-121"))
		else:
			var file := FileAccess.open(base + ".2", FileAccess.WRITE)
			file.store_string("2|")
			file.close()
		var before := hashes(base)
		book.deny_new = false
		assert_false(book.save("C12-12"))
		assert_true(book.pending.is_empty(), "a completed scan must end verification")
		assert_false(book.save("C12-12"), "explicitly reload before writing")
		assert_eq(hashes(base), before)
		var recovered = book.load_latest()
		assert_true(recovered != null and recovered.history == ("121" if replace else "1"))
		for suffix in [".1", ".2"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))
