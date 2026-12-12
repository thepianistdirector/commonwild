extends "res://prototype/check_loop.gd"


func run() -> void:
	await boot()
	for k in [KEY_2, KEY_X, KEY_A, KEY_J, KEY_SPACE, KEY_A, KEY_J, KEY_SPACE, KEY_D, KEY_L]:
		await press(k)
	var home: String = game.book.load_latest().page()
	await press(KEY_K)
	await press(KEY_Q)
	for letter in "FIRST PEAR":
		await press(letter.unicode_at(0))
	await press(KEY_ENTER)
	expect(game.desk.proposal.focus == "water", "first pear finds the planting instead of the intended harvest")
	await show_frame("suggestion")
	await press(KEY_2)
	await press(KEY_ENTER)
	expect(game.desk.memory.focus == "orchard", "human keeps the pear instead")
	expect(game.desk.notice.contains("changed"), "stale suggestion rejected")
	await show_frame("stale")
	await press(KEY_U)
	expect(game.desk.memory.focus == "water", "undo restores the first chapter")
	await press(KEY_N)
	await press(KEY_Q)
	for letter in "FRUIT":
		await press(letter.unicode_at(0))
	await press(KEY_ENTER)
	await press(KEY_ENTER)
	expect(game.desk.memory.focus == "orchard" and game.desk.memory.with_notes, "explicit acceptance")
	await press(KEY_ESCAPE)
	expect(game.book.load_latest().page() == home, "editing a memory leaves the village intact")
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
