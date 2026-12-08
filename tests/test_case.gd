class_name TestCase
extends RefCounted

var _failures: PackedStringArray = PackedStringArray()


func reset_failures() -> void:
	_failures = PackedStringArray()


func get_failures() -> PackedStringArray:
	return _failures


func has_failures() -> bool:
	return _failures.size() > 0


func fail(message: String) -> void:
	_failures.append(message)


func assert_true(condition: bool, message: String = "Expected condition to be true") -> void:
	if not condition:
		_failures.append(message)


func assert_false(condition: bool, message: String = "Expected condition to be false") -> void:
	if condition:
		_failures.append(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		var prefix: String = (message + ": ") if not message.is_empty() else ""
		_failures.append("%sexpected <%s>, got <%s>" % [prefix, str(expected), str(actual)])


func assert_ne(actual: Variant, unexpected: Variant, message: String = "") -> void:
	if actual == unexpected:
		var prefix: String = (message + ": ") if not message.is_empty() else ""
		_failures.append("%sexpected value different from <%s>" % [prefix, str(unexpected)])


func assert_has(container: Variant, key: Variant, message: String = "") -> void:
	if container is Dictionary:
		if not (container as Dictionary).has(key):
			var prefix: String = (message + ": ") if not message.is_empty() else ""
			_failures.append("%smissing dictionary key <%s>" % [prefix, str(key)])
		return
	if container is Array:
		if not (container as Array).has(key):
			var prefix: String = (message + ": ") if not message.is_empty() else ""
			_failures.append("%smissing array element <%s>" % [prefix, str(key)])
		return
	_failures.append("assert_has requires Dictionary or Array")
