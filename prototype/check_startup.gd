extends "res://prototype/check_loop.gd"

const Valley = preload("res://prototype/valley.gd")
const EXAMPLE := "res://docs/first-water/example.json"


func run() -> void:
	if not OS.get_cmdline_user_args().has("--probe"):
		var broken := path + ".json"
		var packet: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXAMPLE))
		packet.chapters.stone.erase("notes")
		var file := FileAccess.open(broken, FileAccess.WRITE)
		file.store_string(JSON.stringify(packet))
		file.close()
		var cases := {
			"--keepsake=" + EXAMPLE: "valid startup",
			"--keepsake=" + broken: "invalid startup",
			"--visit=BAD": "invalid visit startup"
		}
		for argument in cases:
			var output := []
			var args := ["--headless", "--path", ProjectSettings.globalize_path("res://"),
				"--script", "res://prototype/check_startup.gd", "--", "--probe", argument]
			var status := OS.execute(OS.get_executable_path(), args, output, true)
			print("".join(output))
			expect(status == 0, cases[argument])
		DirAccess.remove_absolute(ProjectSettings.globalize_path(broken))
		quit(1 if failed else 0)
		return

	var home = Valley.read_page("C22-112-1")
	home.consent(0, true)
	home.consent(1, true)
	var marsh = Valley.plant(home.offer(), 2)
	marsh.choose(0, 1)
	marsh.choose(1, 1)
	expect(Journal.new(path).save(home.page()), "fixture home")
	expect(Journal.new(garden_path).save(marsh.page()), "fixture marsh")
	var before := pages()
	await boot()
	if OS.get_cmdline_user_args().has("--keepsake=" + EXAMPLE):
		expect(game.editing and game.saved == null and game.second == null, "detached startup")
		await pad(0, JOY_BUTTON_A)
		expect(game.desk.memory.focus == "water", "pad cannot silently choose chapter two")
		await press(KEY_ESCAPE)
	elif OS.get_cmdline_user_args().has("--visit=BAD"):
		expect("Unknown" in game.message and
			"Return" in game.title_hint() and "replaces" in game.title_hint(), "rejected visit keeps the warning")
	else:
		expect(not game.editing, "mixed packet rejected")
	expect(game.saved != null and game.second != null, "title knows about both journals")
	await press(KEY_R)
	expect(game.v != null and game.v.page() == home.page(), "home recoverable")
	await press(KEY_ESCAPE)
	await press(KEY_B)
	expect(game.v != null and game.v.page() == marsh.page(), "marsh recoverable")
	expect(pages() == before, "startup and recovery preserve original hashes")
	game.queue_free()
	for base in [path, garden_path]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(base + ".1"))
	await create_timer(0.2).timeout
	quit(1 if failed else 0)


func pages() -> Array:
	return [FileAccess.get_sha256(path + ".1"), FileAccess.get_sha256(garden_path + ".1")]
