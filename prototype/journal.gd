extends RefCounted

## Two alternating pages. Never open the newest verified page for writing.
const Valley = preload("res://prototype/valley.gd")
var base: String


func _init(path: String = "user://first-water") -> void:
	base = path


func _latest() -> Array:
	var last := [0, ""]
	for slot in [1, 2]:
		var file := FileAccess.open(base + "." + str(slot), FileAccess.READ)
		if file == null or file.get_length() > 120:
			continue
		var fields := file.get_as_text().split("|")
		if fields.size() != 3 or not fields[0].is_valid_int():
			continue
		var serial := fields[0].to_int()
		if serial <= last[0] or (serial - 1) % 2 + 1 != slot:
			continue
		if (fields[0] + "|" + fields[1]).sha256_text() != fields[2]:
			continue
		if Valley.read_code(fields[1]) != null:
			last = [serial, fields[1]]
	return last


func load_latest():
	return Valley.read_code(_latest()[1])


func save(code: String) -> bool:
	if Valley.read_code(code) == null:
		return false
	var serial: int = _latest()[0] + 1
	var file := FileAccess.open(base + "." + str((serial - 1) % 2 + 1), FileAccess.WRITE)
	if file == null:
		return false
	var body := str(serial) + "|" + code
	file.store_string(body + "|" + body.sha256_text())
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return ok and _latest() == [serial, code]
