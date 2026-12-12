extends "res://prototype/check_exchange.gd"


func run() -> void:
	await boot()
	for k in [KEY_2, KEY_A, KEY_J, KEY_SPACE, KEY_D, KEY_L, KEY_SPACE, KEY_D, KEY_L, KEY_O, KEY_D, KEY_L]:
		await press(k)
	var seed: String = game.v.offer()
	var source := digest()
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	await enter_code(seed)
	for k in [KEY_4, KEY_A, KEY_J, KEY_F, KEY_N]:
		await press(k)
	var festival: String = game.v.page()
	var original: PackedByteArray = game.chime.stream.data
	await press(KEY_ESCAPE)
	await press(KEY_B)
	await press(KEY_G)
	await press(KEY_A)
	await press(KEY_J)
	expect(game.message.contains("opposite"), "wrong bank can recover")
	await press(KEY_ESCAPE)
	expect(game.marsh.load_latest().page() == festival, "cancel preserves the festival")
	for k in [KEY_G, KEY_A, KEY_L, KEY_H, KEY_M]:
		await press(k)
	expect(game.message.contains("spring") and game.v.landing == 0, "wait for the source echo")
	await show_frame("afloat")
	var backup := FileAccess.get_sha256(garden_path + ".1")
	game.marsh = LateRead.new(garden_path)
	await press(KEY_N)
	var on_disk := Journal.new(garden_path)
	expect(on_disk.load_latest().landing == 2, "the graft reached disk before the read failed")
	await press(KEY_ESCAPE)
	expect(game.grafting and game.v.landing == 0, "a written graft cannot be cancelled during verification")
	if not game.grafting:
		quit(1)
		return
	game.marsh.blocked = false
	await pad(3, JOY_BUTTON_A)
	expect(not game.grafting and game.v.landing == 2, "pad verifies the pending landing")
	expect(backup == FileAccess.get_sha256(garden_path + ".1"), "verification preserves the festival backup")
	var score: PackedByteArray = game.chime.stream.data
	expect(game.v.landing == 2 and score != original, "east garland gets a new note")
	await show_frame("garland")
	game.queue_free()
	await process_frame
	await boot()
	await press(KEY_B)
	expect(game.v.landing == 2 and game.chime.stream.data == score, "restored graft and exact score")
	expect("Wren echoed" in game.v.story()[2], "credited fourth seat")
	await press(KEY_K)
	await press(KEY_N)
	await press(KEY_E)
	await show_frame("graft_export")
	expect(digest() == source, "home pages unchanged after return")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	await enter_code(seed)
	for k in [KEY_2, KEY_D, KEY_L, KEY_K, KEY_N, KEY_ESCAPE, KEY_G, KEY_A]:
		await press(k)
	var desk_before = game.desk
	var previous: String = game.v.page()
	var journal = game.marsh
	game.marsh = Journal.new(garden_path + "/missing/journal")
	await press(KEY_L)
	expect(game.grafting and game.v.landing == 0 and game.desk == desk_before, "failed write keeps the desk and pending landing")
	expect(journal.load_latest().page() == previous, "original festival still on disk")
	game.marsh = journal
	await pad(1, JOY_BUTTON_DPAD_RIGHT)
	expect(not game.grafting and game.v.landing == 2 and game.message == "Graft saved", "same seat retries with a pad")
	await press(KEY_ESCAPE)
	await press(KEY_B)
	expect(game.v.landing == 2 and digest() == source, "verified landing survives return")
	for superseded in [false, true]:
		var target := garden_path + "-fault-" + str(int(superseded))
		game.marsh = LateRead.new(target)
		expect(game.marsh.save(festival), "fresh festival fixture")
		for key in [KEY_ESCAPE, KEY_B, KEY_G, KEY_A, KEY_L, KEY_H, KEY_N]:
			await press(key)
		expect(game.grafting and not game.marsh.pending.is_empty(), "landing waits for a complete read")
		if superseded:
			expect(Journal.new(target).save(previous), "other session saved a different festival")
		else:
			var damaged := FileAccess.open(target + ".2", FileAccess.WRITE)
			damaged.store_string("2|")
			damaged.close()
		var intact := FileAccess.get_sha256(target + ".1")
		var written := FileAccess.get_sha256(target + ".2")
		game.marsh.blocked = false
		await press(KEY_R)
		expect(game.marsh.pending.is_empty() and game.message != "Graft saved", "mismatched landing never reports success")
		await pad(0, JOY_BUTTON_A)
		var expected := previous if superseded else festival
		expect(not game.grafting and game.v != null and game.v.page() == expected, "reload the verified garden after a lost landing")
		expect(intact == FileAccess.get_sha256(target + ".1") and written == FileAccess.get_sha256(target + ".2"),
			"recovery keeps both page hashes")
		expect(digest() == source, "failed graft leaves the source alone")
		for suffix in [".1", ".2"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(target + suffix))
	for suffix in [".1", ".2"]:
		for base in [path, garden_path]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + suffix))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
