extends "res://tests/test_case.gd"


func valid(names: Array) -> bool:
	if names.size() < 40:
		return false
	var seen := {}
	var pattern := RegEx.create_from_string("^[A-Za-z][A-Za-z '-]{1,22}[A-Za-z]$")
	for item in names:
		if typeof(item) != TYPE_STRING or item != item.strip_edges() or not pattern.search(item):
			return false
		var key: String = item.to_lower()
		if seen.has(key) or "todo" in key or "placeholder" in key or "tbd" in key:
			return false
		seen[key] = true
	return true


func test_names_and_invalid_additions() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://content/names/landmark_suggestions.json"))
	if typeof(data) != TYPE_DICTIONARY or data.get("version") != 1 or typeof(data.get("names")) != TYPE_ARRAY:
		fail("Expected a version 1 name list")
		return
	var names: Array = data.names
	assert_true(valid(names), "Check spelling, unique names and length")
	if names.is_empty():
		return
	for item in [names[0].to_upper(), "a".repeat(25), "TODO", "{name}", ""]:
		assert_false(valid(names + [item]), "Invalid addition accepted")
