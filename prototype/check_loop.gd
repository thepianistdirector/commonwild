extends SceneTree

## Exercise the real scene and input dispatcher. Use a disposable journal.
const Play = preload("res://prototype/first_water.tscn")
const Journal = preload("res://prototype/journal.gd")
var game
var path := "user://check-water-" + str(Time.get_ticks_usec())
var failed := false
var garden_path: String:
	get: return path + "-marsh"


func _initialize() -> void:
	run.call_deferred()


func expect(value: bool, description: String) -> void:
	print(("PASS " if value else "FAIL ") + description)
	failed = failed or not value


func show_frame(tag: String) -> void:
	if DisplayServer.get_name() != "headless" and "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		expect(image.save_png("user://" + tag + ".png") == OK, tag + " render")


func boot() -> void:
	game = Play.instantiate()
	game.book = Journal.new(path)
	game.marsh = Journal.new(garden_path)
	root.add_child(game)
	await process_frame


func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await process_frame
	if "--capture" in OS.get_cmdline_user_args() and "--fast" not in OS.get_cmdline_user_args():
		await create_timer(1.1).timeout


func pad(seat: int, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = seat
	event.button_index = button
	event.pressed = true
	game._input(event)
	await process_frame


func run() -> void:
	await boot()
	expect(game.marsh.base.begins_with(path), "boot never opens the default marsh journal")
	await press(KEY_2)
	await press(KEY_X)
	await show_frame("before")
	await press(KEY_A)
	await press(KEY_L)
	expect(game.v.history == "" and game.message.contains("Two banks"), "split, no bell")
	await show_frame("split")
	await press(KEY_J)
	expect(game.v.code() == "C12-1" and game.v.stage(1) == 1, "west bloom")
	expect(game.v.story()[0].contains("Pip dug west. Ash planted"), "credit follows the keys after a swap")
	var original: PackedByteArray = game.chime.stream.data
	var lines: PackedStringArray = game.v.story()
	expect(original.decode_s16(1100) != 0, "non-silent PCM")
	await show_frame("bloom")
	game.queue_free()
	await process_frame
	await boot()
	await press(KEY_R)
	expect(game.v.story() == lines and game.chime.stream.data == original, "same words and PCM on return")
	await show_frame("return")
	for k in [KEY_SPACE, KEY_A, KEY_J, KEY_SPACE, KEY_D, KEY_L]:
		await press(k)
	expect(game.v.code() == "C12-112" and game.v.stage(1) == 2, "fruit and dusk")
	await show_frame("dusk")
	await press(KEY_SPACE)
	game.visit("C13-212")
	await press(KEY_A)
	expect(not game.v.credited, "visitor gets no local helper list")
	expect(game.v.code() == "C13-212" and game.book.load_latest().code() == "C12-112", "visit leaves home intact")
	await press(KEY_ESCAPE)
	for slot in [".1", ".2"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + slot))
	game.queue_free()
	await create_timer(0.2).timeout
	quit(1 if failed else 0)
