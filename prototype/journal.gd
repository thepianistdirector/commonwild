extends RefCounted

## Two alternating pages. Never open the newest verified page for writing.
const Valley = preload("res://prototype/valley.gd")
var base: String
var uncertain := false
var pending := {}
var conflict := false
# Bind continuations to the serial AND payload that this session observed.
var _predecessor := {}


func _init(path: String = "user://first-water") -> void:
	base = path


func _read(path: String) -> FileAccess:
	return FileAccess.open(path, FileAccess.READ)


func _latest() -> Dictionary:
	var last := {"serial": 0, "code": "", "safe": true}
	var directory := DirAccess.open(base.get_base_dir())
	if directory == null:
		last.safe = false
		return last
	var names := directory.get_files()
	for slot in [1, 2]:
		var path := base + "." + str(slot)
		if not names.has(path.get_file()) and not directory.file_exists(path.get_file()):
			continue
		var file := _read(path)
		if file == null:
			last.safe = false
			continue
		var length := file.get_length()
		if length > 120 or file.get_error() != OK:
			last.safe = false
			continue
		var bytes := file.get_buffer(length)
		if bytes.size() != length or file.get_error() != OK:
			last.safe = false
			continue
		var fields := bytes.get_string_from_ascii().split("|")
		if fields.size() != 3 or not fields[0].is_valid_int():
			continue
		var serial := fields[0].to_int()
		if serial <= 0 or (serial - 1) % 2 + 1 != slot:
			continue
		if (fields[0] + "|" + fields[1]).sha256_text() != fields[2]:
			continue
		# An intact but unknown payload may belong to a newer build.
		if Valley.read_code(fields[1]) == null:
			last.safe = false
		elif serial > last.serial:
			last.serial = serial
			last.code = fields[1]
	return last


func load_latest():
	var latest := _latest()
	uncertain = not latest.safe or not pending.is_empty()
	if uncertain:
		return null
	conflict = false
	_predecessor = latest
	return Valley.read_code(latest.code)


# After a successful rename a failed read cannot tell us the write failed.
# Retrying only checks the intended page. Never rotate over its backup.
func _verify() -> bool:
	var latest := _latest()
	if not latest.safe:
		return false
	# A complete scan can prove that the page is gone or has changed.
	# Only an explicit reload may resume play from a different page.
	conflict = latest.serial != pending.serial or latest.code != pending.code
	pending.clear()
	if conflict:
		return false
	_predecessor = latest
	uncertain = false
	return true


func save(code: String) -> bool:
	if not pending.is_empty():
		return pending.code == code and _verify()
	if conflict or uncertain or Valley.read_code(code) == null:
		return false
	var last := _latest()
	if not last.safe or last.serial == 9223372036854775807:
		return false
	if not _predecessor.is_empty() and last != _predecessor:
		conflict = true
		return false
	var serial: int = last.serial + 1
	var path := ProjectSettings.globalize_path(base + "." + str((serial - 1) % 2 + 1))
	var staging := path + "." + Crypto.new().generate_random_bytes(8).hex_encode() + ".tmp"
	var file := FileAccess.open(staging, FileAccess.WRITE)
	if file == null:
		return false
	var body := str(serial) + "|" + code
	var page := body + "|" + body.sha256_text()
	file.store_string(page)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	if not ok or FileAccess.get_file_as_string(staging) != page or _latest() != last:
		DirAccess.remove_absolute(staging)
		return false
	if DirAccess.rename_absolute(staging, path) != OK:
		DirAccess.remove_absolute(staging)
		return false
	pending = {"serial": serial, "code": code}
	return _verify()
