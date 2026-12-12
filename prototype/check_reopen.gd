extends "res://prototype/check_loop.gd"


func run() -> void:
	await boot()
	for k in [KEY_2, KEY_A, KEY_J, KEY_SPACE, KEY_A, KEY_J, KEY_K, KEY_A, KEY_E, KEY_ENTER]:
		await press(k)
	var folder: String = game.desk.export_copy.folder
	if folder.is_empty():
		quit(1)
		return
	var source := folder.path_join("memory.json")
	var digest := FileAccess.get_sha256(source)
	var answer := JSON.stringify(game.desk.memory.propose("orchard"))
	game.queue_free()
	await process_frame
	var file := FileAccess.open(folder.path_join("proposal.json"), FileAccess.WRITE)
	file.store_string(answer)
	file.close()
	# Use a fresh journal to represent a second installation.
	path += "-other"
	await boot()
	game.open_copy(folder.path_join("proposal.json"))
	expect(not game.editing, "wrong file refused")
	game.open_copy(source)
	expect(game.editing and game.desk.detached, "reopened the selected chapters")
	await press(KEY_I)
	expect(game.desk.proposal.focus == "orchard", "original revision recognized")
	await show_frame("borrowed")
	await press(KEY_ENTER)
	await press(KEY_N)
	expect(game.desk.notice.contains("no music"), "withheld notes stay unavailable")
	await press(KEY_A)
	await press(KEY_E)
	await press(KEY_ENTER)
	var copy: String = game.desk.export_copy.folder
	expect(copy != folder and game.desk.export_copy.packet.chapters.size() == 1, "narrowed copy in a new directory")
	await press(KEY_ESCAPE)
	expect(game.saved == null and game.v == null, "no village imported")
	expect(FileAccess.get_sha256(source) == digest, "original export unchanged")
	for directory in [folder, copy]:
		for name in ["memory.json", "chapter.md", "proposal.json"]:
			DirAccess.remove_absolute(directory.path_join(name))
		DirAccess.remove_absolute(directory)
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path.trim_suffix("-other") + suffix))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
