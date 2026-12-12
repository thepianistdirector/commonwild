extends RefCounted

const Memory = preload("res://prototype/memory.gd")
const FORMAT := "commonwild.keepsake/1"
const ABC := {294:"D", 370:"^F", 392:"G", 440:"A", 494:"B", 587:"d", 659:"e", 330:"E", 523:"c"}

var folder := ""
var packet := {}


static func build(memory: Memory) -> Dictionary:
	var chapters := {}
	for topic in memory.events:
		if topic == memory.focus or memory.with_context:
			var event: Dictionary = memory.events[topic]
			chapters[str(topic)] = {"text": event.text}
			if memory.with_notes:
				chapters[topic].notes = event.notes.duplicate()
	return {"format": FORMAT, "revision": memory.revision, "focus": memory.focus, "chapters": chapters}


static func review(memory: Memory, sent: Dictionary, reply: Dictionary) -> String:
	if sent.is_empty() or sent.revision != memory.revision:
		return "stale"
	var result := memory.preview(reply)
	if result == "ok" and not sent.chapters.has(reply.focus):
		return "outside"
	return result


static func score(data: Dictionary) -> String:
	var abc := ""
	for topic in data.chapters:
		var chapter: Dictionary = data.chapters[topic]
		if chapter.has("notes"):
			if not abc.is_empty():
				abc += "\n"
			abc += "X:%d\nT:%s\nM:2/4\nL:1/4\nK:C\n%s %s |]\n" % [
				data.chapters.keys().find(topic)+1, topic.capitalize(),
				ABC[chapter.notes[0]], ABC[chapter.notes[1]]]
	return abc


func save(memory: Memory) -> bool:
	var data := build(memory)
	if data.chapters.is_empty():
		return false
	var markdown: String = "# " + data.focus.capitalize() + "\n\n" + data.chapters[data.focus].text + "\n"
	var files := {"chapter.md":markdown, "memory.json":JSON.stringify(data, "  ") + "\n"}
	if memory.with_notes:
		files["motif.abc"] = score(data)
	var root := ProjectSettings.globalize_path("user://keepsakes")
	if DirAccess.make_dir_recursive_absolute(root) != OK:
		return false
	# A fresh directory per copy keeps earlier exports and replies intact.
	var target := root.path_join(Crypto.new().generate_random_bytes(8).hex_encode())
	var staging := target + ".partial"
	if DirAccess.make_dir_absolute(staging) != OK:
		return false
	var ready := true
	for name in files:
		if not _write(staging.path_join(name), files[name]):
			ready = false
			break
	if not ready or DirAccess.rename_absolute(staging, target) != OK:
		# Remove only known files in the directory created by this attempt.
		for name in files:
			DirAccess.remove_absolute(staging.path_join(name))
		DirAccess.remove_absolute(staging)
		return false
	packet = data
	folder = target
	return true


func _write(path: String, value: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(value)
	file.close()
	return FileAccess.get_file_as_string(path) == value


func read_reply() -> Dictionary:
	if folder.is_empty():
		return {}
	var path := folder.path_join("proposal.json")
	var directory := DirAccess.open(folder)
	if directory == null or directory.is_link("proposal.json"):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > 512:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
		return {}
	return json.data
