extends SceneTree

const TESTS_DIR: String = "res://tests"
const TestCaseScript = preload("res://tests/test_case.gd")


func _init() -> void:
	var suite_filter: String = _parse_suite_filter(OS.get_cmdline_user_args())
	var suite_files: PackedStringArray = _discover_suites(suite_filter)

	if suite_files.is_empty():
		printerr("FAIL: 0 test suites matched (filter='%s'). Zero selected tests do not pass." % suite_filter)
		quit(1)
		return

	var total_tests: int = 0
	var passed_tests: int = 0
	var failed_tests: int = 0

	for file_name in suite_files:
		var script_path: String = "%s/%s" % [TESTS_DIR, file_name]
		var script_res: Resource = load(script_path)
		if script_res == null or not (script_res is GDScript):
			printerr("FAIL: Unable to load test script %s" % script_path)
			failed_tests += 1
			continue

		var instance: Object = (script_res as GDScript).new()
		if not is_instance_of(instance, TestCaseScript):
			printerr("FAIL: Test script %s must extend res://tests/test_case.gd" % script_path)
			failed_tests += 1
			continue

		var test_methods: PackedStringArray = _collect_test_methods(instance)
		if test_methods.is_empty():
			printerr("FAIL: Test script %s defines 0 test_* methods" % script_path)
			failed_tests += 1
			continue

		for method_name in test_methods:
			total_tests += 1
			instance.call("reset_failures")
			instance.call(method_name)
			if instance.call("has_failures"):
				failed_tests += 1
				printerr("FAIL %s::%s" % [file_name, method_name])
				for reason in instance.call("get_failures"):
					printerr("  - %s" % str(reason))
			else:
				passed_tests += 1
				print("PASS %s::%s" % [file_name, method_name])

	if total_tests == 0:
		printerr("FAIL: 0 tests executed. Zero selected tests do not pass.")
		quit(1)
		return

	print("SUMMARY: %d passed, %d failed, %d total" % [passed_tests, failed_tests, total_tests])
	quit(0 if failed_tests == 0 else 1)


func _parse_suite_filter(args: PackedStringArray) -> String:
	for i in range(args.size()):
		var arg: String = args[i]
		if arg.begins_with("--suite="):
			return arg.substr("--suite=".length()).strip_edges()
		if arg == "--suite" and i + 1 < args.size():
			return args[i + 1].strip_edges()
	return ""


func _discover_suites(suite_filter: String) -> PackedStringArray:
	var dir: DirAccess = DirAccess.open(TESTS_DIR)
	if dir == null:
		return PackedStringArray()

	var matches: Array[String] = []
	dir.list_dir_begin()
	while true:
		var entry: String = dir.get_next()
		if entry.is_empty():
			break
		if dir.current_is_dir():
			continue
		if not entry.begins_with("test_") or not entry.ends_with(".gd"):
			continue
		if entry == "test_case.gd":
			continue
		if not suite_filter.is_empty():
			var suite_name: String = entry.substr("test_".length(), entry.length() - "test_".length() - ".gd".length())
			if suite_name != suite_filter:
				continue
		matches.append(entry)
	dir.list_dir_end()
	matches.sort()
	return PackedStringArray(matches)


func _collect_test_methods(instance: Object) -> PackedStringArray:
	var names: Array[String] = []
	for method_info in instance.get_method_list():
		var name: String = str(method_info.get("name", ""))
		if name.begins_with("test_"):
			names.append(name)
	names.sort()
	return PackedStringArray(names)
