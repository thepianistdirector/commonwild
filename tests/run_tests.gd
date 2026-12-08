extends SceneTree

const DEFAULT_TESTS_DIR: String = "res://tests"
const TestCaseScript = preload("res://tests/test_case.gd")


## Counts engine and script errors so a test that hits a runtime error
## (null dereference, bad call, failed built-in assert) cannot pass silently.
class ErrorCounter extends Logger:
	var count: int = 0
	var _mutex: Mutex = Mutex.new()

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == Logger.ERROR_TYPE_WARNING:
			return
		_mutex.lock()
		count += 1
		_mutex.unlock()

	func read() -> int:
		_mutex.lock()
		var value: int = count
		_mutex.unlock()
		return value


func _init() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var suite_filter: String = _parse_arg(user_args, "suite", "")
	var tests_dir: String = _parse_arg(user_args, "dir", DEFAULT_TESTS_DIR)
	var suite_files: PackedStringArray = _discover_suites(tests_dir, suite_filter)
	var errors: ErrorCounter = ErrorCounter.new()
	OS.add_logger(errors)

	if suite_files.is_empty():
		printerr("FAIL: 0 test suites matched (filter='%s'). Zero selected tests do not pass." % suite_filter)
		quit(1)
		return

	var total_tests: int = 0
	var passed_tests: int = 0
	var failed_tests: int = 0

	for file_name in suite_files:
		var script_path: String = "%s/%s" % [tests_dir, file_name]
		var script_res: Resource = load(script_path)
		if script_res == null or not (script_res is GDScript) or not (script_res as GDScript).can_instantiate():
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
			var errors_before: int = errors.read()
			instance.call(method_name)
			var runtime_errors: int = errors.read() - errors_before
			if runtime_errors > 0:
				instance.call("fail", "%d engine/script error(s) logged during the test" % runtime_errors)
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


func _parse_arg(args: PackedStringArray, name: String, default_value: String) -> String:
	var flag: String = "--%s" % name
	for i in range(args.size()):
		var arg: String = args[i]
		if arg.begins_with(flag + "="):
			return arg.substr(flag.length() + 1).strip_edges()
		if arg == flag and i + 1 < args.size():
			return args[i + 1].strip_edges()
	return default_value


func _discover_suites(tests_dir: String, suite_filter: String) -> PackedStringArray:
	var dir: DirAccess = DirAccess.open(tests_dir)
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
