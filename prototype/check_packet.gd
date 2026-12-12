extends "res://prototype/check_loop.gd"


func reply(folder: String, value: String) -> void:
	var file := FileAccess.open(folder.path_join("proposal.json"), FileAccess.WRITE)
	file.store_string(value)
	file.close()
	await press(KEY_I)


func run() -> void:
	await boot()
	for k in [KEY_2, KEY_A, KEY_J, KEY_SPACE, KEY_D, KEY_L, KEY_SPACE, KEY_D, KEY_L, KEY_K, KEY_3]:
		await press(k)
	var desk = game.desk
	var before: String = game.book.load_latest().page()
	await press(KEY_E)
	await press(KEY_ESCAPE)
	expect(desk.export_copy.folder.is_empty(), "cancel writes nothing")
	await press(KEY_E)
	await press(KEY_ENTER)
	var first: String = desk.export_copy.folder
	if first.is_empty():
		expect(false, "first export")
		quit(1)
		return
	var data: String = FileAccess.get_file_as_string(first.path_join("memory.json"))
	expect(not data.contains("water") and not data.contains("notes"), "one selected chapter")
	expect(not FileAccess.file_exists(first.path_join("motif.abc")), "no score by default")
	await reply(first, JSON.stringify(desk.memory.propose("water")))
	expect(desk.proposal.is_empty() and desk.notice.contains("outside"), "reject excluded chapter")
	await press(KEY_A)
	await press(KEY_N)
	await press(KEY_E)
	await show_frame("consent")
	await press(KEY_ENTER)
	await show_frame("exported")
	var second: String = desk.export_copy.folder
	if second == first:
		expect(false, "second export")
		quit(1)
		return
	expect(FileAccess.get_file_as_string(first.path_join("memory.json")) == data, "first copy unchanged")
	expect(FileAccess.get_file_as_string(second.path_join("motif.abc")).contains("D ^F"), "editable score")
	await reply(second, "{")
	expect(desk.proposal.is_empty(), "malformed reply ignored")
	await reply(second, " ".repeat(513))
	expect(desk.proposal.is_empty(), "oversize reply ignored")
	var answer := JSON.stringify(desk.memory.propose("water"))
	if "--cli" in OS.get_cmdline_user_args():
		var output := []
		var cli := ProjectSettings.globalize_path("res://scripts/memory.py")
		var status := OS.execute("python3", [cli, "keepsake.draft", second.path_join("memory.json"), "--query", "spring"], output)
		expect(status == 0, "CLI analyzed the scene export")
		if status != 0 or output.is_empty():
			quit(1)
			return
		answer = output[0]
	await reply(second, answer)
	expect(desk.proposal.focus == "water" and desk.memory.focus == "stone", "preview before accepting")
	await press(KEY_ENTER)
	expect(desk.memory.focus == "water", "accepted on card")
	await press(KEY_U)
	await press(KEY_I)
	expect(desk.proposal.is_empty() and desk.notice.contains("older"), "stale reply after undo")
	await press(KEY_E)
	await press(KEY_ENTER)
	var third: String = desk.export_copy.folder
	if third == second:
		quit(1)
		return
	await reply(third, JSON.stringify(desk.memory.propose("water")))
	await press(KEY_3)
	await press(KEY_ENTER)
	expect(desk.memory.focus == "stone" and desk.notice.contains("changed"), "explicitly retaining Stone overrides the reply")
	expect(game.book.load_latest().page() == before, "journal intact")
	for directory in [first, second, third]:
		for name in ["memory.json", "chapter.md", "motif.abc", "proposal.json"]:
			DirAccess.remove_absolute(directory.path_join(name))
		DirAccess.remove_absolute(directory)
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
