extends "res://prototype/check_exchange.gd"


func run() -> void:
	await boot()
	for k in [KEY_3, KEY_X, KEY_A, KEY_J, KEY_F, KEY_SPACE, KEY_D, KEY_L, KEY_H, KEY_SPACE, KEY_D, KEY_L, KEY_H]:
		await press(k)
	var source := digest()
	var phrase: Array[int] = game.v.notes()
	var music: PackedByteArray = game.chime.stream.data
	game.queue_free()
	await process_frame
	await boot()
	await press(KEY_H)
	var correct: int = game.echo.tunes.find(phrase)
	for index in 4:
		await press(KEY_1 + index)
		expect((game.chime.stream.data == music) == (index == correct), "only the original PCM matches call %d" % (index+1))
	await press(KEY_C)
	await press(KEY_1 + (correct + 1) % 4)
	for k in [KEY_D, KEY_L, KEY_H]:
		await press(k)
	expect(game.echo.message.contains("Another") and game.v == null, "wrong tune keeps the door open")
	await show_frame("another")
	await press(KEY_1 + correct)
	await press(KEY_D)
	await press(KEY_L)
	expect(game.v == null, "waiting for the third friend")
	await press(KEY_H)
	expect(game.v.notes() == phrase and game.v.story()[0].contains("Pip dug west"), "revealed the exact group and bank")
	expect(digest() == source, "no save writes after a retry and return")
	await show_frame("found")
	for stage in ["before listening", "after a wrong guess", "during a vote"]:
		await press(KEY_ESCAPE)
		await press(KEY_H)
		await pad(0, JOY_BUTTON_A)
		expect(game.echo.current == -1, "pad confirm does not choose a tune")
		if stage != "before listening":
			var wrong: int = (game.echo.tunes.find(phrase) + 1) % 4
			await press(KEY_1 + wrong)
			await pad(0, JOY_BUTTON_DPAD_RIGHT)
			expect(game.echo.votes == [0], "pad can vote for its own seat")
			if stage == "after a wrong guess":
				await press(KEY_L)
				await press(KEY_H)
		await press(KEY_R)
		expect(game.echo == null and game.v != null and digest() == source, "return " + stage)
	for suffix in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
