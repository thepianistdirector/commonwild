extends RefCounted

const Memory = preload("res://prototype/memory.gd")
const Operations = preload("res://prototype/operations.gd")
const Packet = preload("res://prototype/packet.gd")
var export_copy := Packet.new()
var detached := false
var notes_available := true
var confirming := false
const PAPER := "fff2cd"
const GOLD := "ffce72"
const MINT := "9be3c6"
var memory: Memory
var asking := false
var query := ""
var proposal := {}
var notice := ""


func _init(valley) -> void:
	memory = Memory.new(valley)


static func from_copy(data: Dictionary):
	if not Operations.valid(data):
		return null
	var desk = load("res://prototype/keepsake.gd").new(null)
	desk.detached = true
	desk.notes_available = data.chapters[data.focus].has("notes")
	for name in ["water", "orchard", "stone", "festival"]:
		if not data.chapters.has(name):
			continue
		var item: Dictionary = data.chapters[name].duplicate(true)
		if item.has("notes"):
			item.notes = [int(item.notes[0]), int(item.notes[1])]
		desk.memory.events[name] = item
	desk.memory.focus = data.focus
	desk.memory.with_context = data.chapters.size() > 1
	desk.memory.with_notes = desk.notes_available
	desk.memory.revision = data.revision
	desk.export_copy.packet = Packet.build(desk.memory)
	return desk


static func read_copy(path: String):
	if path.get_extension().to_lower() != "json":
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > 8192:
		return null
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
		return null
	var desk = from_copy(json.data)
	if desk != null:
		desk.export_copy.folder = file.get_path_absolute().get_base_dir()
	return desk


func key(k: int) -> bool:
	notice = ""
	if confirming:
		if k == KEY_ESCAPE:
			confirming = false
		elif k == KEY_ENTER:
			confirming = false
			if export_copy.save(memory):
				notice = "Saved in user://keepsakes/" + export_copy.folder.get_file()
			else:
				notice = "Could not finish saving. Check storage and try again."
	elif asking:
		if k == KEY_ESCAPE:
			asking = false
		elif k == KEY_BACKSPACE:
			query = query.left(-1)
		elif k == KEY_ENTER:
			asking = false
			var topic := memory.suggest(query)
			if topic == "":
				notice = "No match in your village. Try a different word."
			else:
				proposal = memory.propose(topic)
		elif query.length() < 48 and (k == KEY_SPACE or k >= KEY_A and k <= KEY_Z):
			query += String.chr(k).to_lower()
	elif k == KEY_ESCAPE:
		return false
	elif k == KEY_E:
		proposal = {}
		confirming = true
	elif k == KEY_A:
		if memory.events.size() == 1:
			notice = "Only one chapter is available."
		else:
			memory.toggle_context()
	elif k == KEY_I:
		proposal = {}
		var reply := export_copy.read_reply()
		if reply.is_empty():
			notice = "No readable proposal.json in the last export."
		else:
			match Packet.review(memory, export_copy.packet, reply):
				"ok": proposal = reply
				"stale": notice = "An older card. Export again for a fresh suggestion."
				_: notice = "Invalid choice or outside your selection."
	elif k == KEY_Q:
		query = ""
		asking = true
		proposal = {}
	elif k == KEY_U:
		notice = "Restored the last edit." if memory.undo() else "No earlier edit."
	elif k == KEY_N:
		if notes_available:
			memory.toggle_notes()
		else:
			notice = "This copy has no music."
	elif k >= KEY_1 and k - KEY_1 < memory.events.size():
		memory.select(memory.events.keys()[k - KEY_1])
	elif k == KEY_ENTER and not proposal.is_empty():
		if memory.accept(proposal) == "ok":
			notice = "Kept your choice. The village is untouched."
		else:
			notice = "Your draft changed. Old suggestion discarded."
		proposal = {}
	return true


func draw(screen) -> void:
	screen.draw_rect(Rect2(0, 298, 1152, 350), Color("153b34"))
	var kind := "Offline copy" if detached else "Local chronicler"
	screen.label(0, 334, "KEEPSAKE     /     " + kind + "     /     Esc   Back", 17, GOLD, 1152)
	if confirming:
		draw_confirm(screen)
		return
	var keys := PackedStringArray()
	for i in memory.events.size():
		keys.append("%d   %s" % [i + 1, str(memory.events.keys()[i]).capitalize()])
	screen.label(0, 372, "         ".join(keys), 20, PAPER, 1152)
	var card := memory.card()
	if card.text.length() > 92:
		var lines: PackedStringArray = card.text.split(". ", true, 1)
		screen.label(0, 399, lines[0] + ".", 18, PAPER, 1152)
		screen.label(0, 422, lines[1], 18, PAPER, 1152)
	else:
		screen.label(0, 415, card.text, 25, PAPER, 1152)
	var notes := "Text only"
	if memory.with_notes:
		notes = "Text and notes   %s Hz" % str(card.notes)
	notes += "    /    " + ("All chapters" if memory.with_context else "One chapter")
	screen.label(0, 450, notes, 17, MINT, 1152)
	var hint := "Ask about a memory, then review the suggested line before keeping it."
	if asking:
		hint = "Find a moment   /   " + query + "_"
	elif not proposal.is_empty():
		if memory.preview(proposal) == "ok":
			hint = "Suggestion   /   " + memory.events[proposal.focus].text
			if proposal.focus == "festival":
				hint = "Suggestion   /   Keep the festival above."
		else:
			hint = "Earlier suggestion is out of date."
	elif notice != "":
		hint = notice
	screen.draw_rect(Rect2(50, 470, 1052, 52), Color("245446"))
	screen.label(50, 504, hint, 19, GOLD, 1052)
	var controls := "Q   Ask     /     N   Toggle notes     /     U   Undo     /     Enter   Accept suggestion"
	if asking:
		controls = "Try “fruit” or “last bell”    /    Enter   Suggest     /     Esc   Cancel"
	screen.label(0, 563, controls, 18, PAPER, 1152)
	screen.label(0, 608, "A   One or all     /     E   Review export     /     I   Read a reply from the latest copy", 16, MINT, 1152)


func disclosure() -> String:
	if memory.with_notes and Packet.build(memory).chapters.has("orchard"):
		return "Orchard notes and text reveal both banks you chose. Press Esc and N to omit notes."
	return ""


func draw_confirm(screen) -> void:
	var data := Packet.build(memory)
	screen.label(0, 381, "Save a local copy?    /    " + data.focus.capitalize() + " on the card", 23, PAPER, 1152)
	var y := 430
	for topic in data.chapters:
		var item: Dictionary = data.chapters[topic]
		var line: String = topic.capitalize() + "   /   " + item.text
		if item.has("notes"):
			line += "   " + str(item.notes) + " Hz"
		if line.length() > 110:
			var parts := line.split(". ", true, 1)
			screen.label(0, y, parts[0] + ".", 17, MINT, 1152)
			y += 38
			line = parts[1]
		screen.label(0, y, line, 17, MINT, 1152)
		y += 38
	screen.label(0, 539, disclosure(), 17, GOLD, 1152)
	screen.label(0, 568, "Includes a format and revision. No seat names, codes or questions.", 17, PAPER, 1152)
	screen.label(0, 607, "Enter   Save these lines     /     Esc   Cancel", 18, GOLD, 1152)
