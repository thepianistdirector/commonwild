extends "res://prototype/check_loop.gd"


class Fault extends Journal:
	var deny := true

	func _read(filename: String) -> FileAccess:
		if deny and filename.ends_with(".2"):
			return null
		return FileAccess.open(filename, FileAccess.READ)


func run() -> void:
	var seed := Journal.new(path)
	expect(seed.save("C12-1") and seed.save("C12-12"), "two different mornings")
	game = Play.instantiate()
	game.book = Fault.new(path)
	game.marsh = Journal.new(garden_path)
	root.add_child(game)
	await process_frame
	expect(game.saved == null, "an uncertain page hides the older choice")
	await press(KEY_2)
	expect(game.v == null, "no replacement during a read failure")
	if game.v != null:
		await press(KEY_ESCAPE)
	game.book.deny = false
	var retry := InputEventJoypadButton.new()
	retry.button_index = JOY_BUTTON_A
	retry.pressed = true
	game._input(retry)
	await process_frame
	expect(game.v != null and game.v.history == "12", "pad retries a failed title read")
	if game.v == null:
		await press(KEY_R)
	expect(game.v != null and game.v.history == "12", "return reloads the latest morning")
	if game.v != null and game.v.history == "12":
		for k in [KEY_SPACE, KEY_A, KEY_J]:
			await press(k)
		expect(seed.load_latest().history == "121", "continued from both flowering banks")
	await press(KEY_ESCAPE)
	game.visit("bad")
	expect("Unknown" in game.message and "replaces" in game.title_hint() and "Return" in game.title_hint(), "bad visit keeps the return and replacement warning")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	await press(KEY_ESCAPE)
	game.book.deny = true
	for k in [KEY_2, KEY_A, KEY_J, KEY_SPACE, KEY_D, KEY_L, KEY_ESCAPE]:
		await press(k)
	expect(game.v != null and not game.book.pending.is_empty(), "cannot discard a renamed page")
	var backup := FileAccess.get_sha256(path + ".1")
	game.book.deny = false
	await press(KEY_R)
	expect(game.book.pending.is_empty() and seed.load_latest().history == "12", "retry verifies both banks")
	expect(backup == FileAccess.get_sha256(path + ".1"), "retry kept the previous page")
	await press(KEY_ESCAPE)
	for k in [KEY_2, KEY_A, KEY_J]:
		await press(k)
	expect(seed.load_latest().history == "1", "explicit new village can replace a verified entry")
	expect(seed.save("C12-12"), "another session moves ahead")
	for k in [KEY_SPACE, KEY_A, KEY_J, KEY_R]:
		await press(k)
	expect(game.v != null and game.v.history == "12", "stale session reloads the other choice")
	expect(seed.load_latest().history == "12", "newer choice stays on disk")
	game.queue_free()
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	await process_frame
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
