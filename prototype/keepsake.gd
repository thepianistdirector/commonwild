extends RefCounted

const Memory = preload("res://prototype/memory.gd")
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


func key(k: int) -> bool:
	notice = ""
	if asking:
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
	elif k == KEY_Q:
		query = ""
		asking = true
		proposal = {}
	elif k == KEY_U:
		notice = "Restored the last edit." if memory.undo() else "No earlier edit."
	elif k == KEY_N:
		memory.toggle_notes()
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
	screen.label(0, 334, "KEEPSAKE     /     Local chronicler     /     Esc   Back", 17, GOLD, 1152)
	var keys := PackedStringArray()
	for i in memory.events.size():
		keys.append("%d   %s" % [i + 1, str(memory.events.keys()[i]).capitalize()])
	screen.label(0, 372, "         ".join(keys), 20, PAPER, 1152)
	var card := memory.card()
	screen.label(0, 415, card.text, 25, PAPER, 1152)
	var notes := "Text only"
	if memory.with_notes:
		notes = "Text and notes   %s Hz" % str(card.notes)
	screen.label(0, 450, notes, 17, MINT, 1152)
	var hint := "Ask about a memory, then review the suggested line before keeping it."
	if asking:
		hint = "Find a moment   /   " + query + "_"
	elif not proposal.is_empty():
		if memory.preview(proposal) == "ok":
			hint = "Suggestion   /   " + memory.events[proposal.focus].text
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
	screen.label(0, 608, "Only completed events are available. Seat names stay in your home journal.", 16, MINT, 1152)
