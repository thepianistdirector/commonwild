extends "res://prototype/check_loop.gd"

class LateRead extends Journal:
	var blocked := true

	func _read(filename: String) -> FileAccess:
		if blocked and filename.ends_with(".2"):
			return null
		return FileAccess.open(filename, FileAccess.READ)


func enter_code(value: String) -> void:
	await press(KEY_V)
	for character in value:
		await press(character.unicode_at(0))
	await press(KEY_ENTER)


func digest() -> String:
	var pages := PackedStringArray()
	for suffix in [".1", ".2"]:
		pages.append(FileAccess.get_sha256(path + suffix))
	return "/".join(pages)


func run() -> void:
	await boot()
	for k in [KEY_2, KEY_A, KEY_J, KEY_SPACE, KEY_A, KEY_J, KEY_SPACE, KEY_D, KEY_L]:
		await press(k)
	var source := digest()
	await press(KEY_O)
	await pad(0, JOY_BUTTON_DPAD_RIGHT)
	expect(game.v.approvals == [0], "pad agrees only for its seat")
	await pad(1, JOY_BUTTON_DPAD_LEFT)
	expect(not game.offering, "pad can decline")
	if game.offering:
		await press(KEY_ESCAPE)
	expect(not game.offering and game.v.offer() == "", "decline clears the offer")
	await press(KEY_O)
	await press(KEY_D)
	await press(KEY_L)
	var offer: String = game.v.offer()
	expect(offer.length() == 14, "unanimous seed offer")
	await show_frame("offer")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	await enter_code("C12-112")
	await press(KEY_2)
	expect(game.visiting and game.marsh.load_latest() == null, "first visit is read-only")
	expect(digest() == source, "unchanged host after first visit")
	await press(KEY_ESCAPE)
	await enter_code(offer)
	await press(KEY_2)
	game.marsh = Journal.new(garden_path + "/missing/page")
	await press(KEY_A)
	await press(KEY_J)
	expect("Unsaved" in game.message and "code" not in game.message.to_lower(), "honest festival failure")
	game.marsh = Journal.new(garden_path)
	await pad(0, JOY_BUTTON_A)
	expect(game.marsh.load_latest() != null, "pad retries a failed save")
	if game.marsh.load_latest() == null:
		await press(KEY_R)
	expect(game.marsh.load_latest() != null, "retry writes the chosen bank")
	if game.marsh.load_latest() == null:
		quit(1)
		return
	expect(game.v.story()[0].contains("Reed Lanterns"), "new local festival")
	expect(game.v.story()[0].contains("Amberfold"), "source credited")
	await show_frame("festival")
	var score: PackedByteArray = game.chime.stream.data
	game.queue_free()
	await process_frame
	await boot()
	await press(KEY_B)
	expect(game.v.origin == offer and game.chime.stream.data == score, "reopened festival and score")
	expect(digest() == source, "unchanged host after second visit and restart")
	await press(KEY_ESCAPE)
	await enter_code("BAD")
	expect("Unknown" in game.message and
		"replaces" in game.title_hint() and "Return" in game.title_hint(), "bad typed visit keeps both hints")
	var first_page: String = game.second.page()
	var first_hash := FileAccess.get_sha256(garden_path + ".1")
	await enter_code(offer)
	await press(KEY_2)
	for step in [[KEY_A, "Waiting"], [KEY_A, "Your choice"], [KEY_L, "Two banks"]]:
		await press(step[0])
		var line: String = game.bank_feedback()
		expect(step[1] in line and "replaces Reed Marsh" in line, "warning during " + step[1])
	await press(KEY_ESCAPE)
	expect(first_hash == FileAccess.get_sha256(garden_path + ".1") and
		game.second.page() == first_page, "cancel after split keeps the original festival")

	await enter_code(offer)
	await press(KEY_2)
	game.marsh = LateRead.new(garden_path)
	await press(KEY_D)
	await press(KEY_L)
	expect(game.unsaved and not game.marsh.pending.is_empty(), "verification interrupted")
	var damaged := FileAccess.open(garden_path + ".2", FileAccess.WRITE)
	damaged.store_string("2|")
	damaged.close()
	game.marsh.blocked = false
	await press(KEY_R)
	expect(game.unsaved and game.marsh.pending.is_empty(), "complete scan releases the missing festival")
	await pad(1, JOY_BUTTON_A)
	expect(not game.unsaved and game.v != null and game.v.page() == first_page, "reload verified festival instead of retrying a lost choice")
	expect(first_hash == FileAccess.get_sha256(garden_path + ".1"), "recovery preserves original festival hash")
	if game.unsaved:
		quit(1)
		return
	await press(KEY_ESCAPE)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(garden_path + ".2"))
	await enter_code(offer)
	await press(KEY_2)
	game.marsh = LateRead.new(garden_path)
	await pad(0, JOY_BUTTON_DPAD_RIGHT)
	await pad(1, JOY_BUTTON_DPAD_RIGHT)
	var latest = Journal.new(garden_path).load_latest()
	var before := FileAccess.get_sha256(garden_path + ".1")
	expect(game.unsaved and "Discard" not in game.message and "High Tide" in latest.story()[0], "second festival reached disk")
	await press(KEY_ESCAPE)
	expect(game.v != null and game.unsaved, "cannot discard an unverified festival")
	game.marsh.blocked = false
	await pad(1, JOY_BUTTON_A)
	expect(not game.unsaved and game.v != null and game.v.page() == latest.page(), "pad verifies the same festival")
	expect(before == FileAccess.get_sha256(garden_path + ".1"), "first festival still available as backup")
	game.marsh.blocked = true
	await press(KEY_ESCAPE)
	expect(game.second == null, "no stale marsh at title")
	game.marsh.blocked = false
	await pad(0, JOY_BUTTON_A)
	expect(game.v != null and game.v.page() == latest.page(), "marsh reload recovers latest festival")
	for suffix in [".1", ".2"]:
		for base in [path, garden_path]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
