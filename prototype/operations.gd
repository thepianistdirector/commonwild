extends RefCounted

## Public operations see just the exported selection. Never open a journal.
const Valley = preload("res://prototype/valley.gd")
const Memory = preload("res://prototype/memory.gd")
const Packet = preload("res://prototype/packet.gd")


static func run(name: String, data: Dictionary, query := "") -> Dictionary:
	if not valid(data):
		return {"error":"invalid_packet"}
	if query.length() > 160:
		return {"error":"query_too_long"}
	var topic: String = data.focus if query.is_empty() else Memory.rank(query, data.chapters.keys())
	if topic.is_empty():
		return {"error":"no_match"}
	var chapter: Dictionary = data.chapters[topic]
	match name:
		"village.recall":
			return {"focus":topic, "text":chapter.text}
		"motif.trace":
			if not chapter.has("notes"):
				return {"error":"notes_withheld"}
			var notes := [int(chapter.notes[0]), int(chapter.notes[1])]
			var interval := roundi(12 * log(float(notes[1]) / notes[0]) / log(2.0))
			return {"focus":topic, "hz":notes.duplicate(), "semitones":interval}
		"keepsake.draft":
			return {"focus":topic, "revision":data.revision}
	return {"error":"unknown_operation"}


static func valid(data: Dictionary) -> bool:
	if data.size() != 4 or not data.get("format") is String or data.format != Packet.FORMAT:
		return false
	if not data.get("focus") is String or not data.get("chapters") is Dictionary:
		return false
	if not data.get("revision") is String or data.revision.length() != 32:
		return false
	if not RegEx.create_from_string("^[0-9a-f]{32}$").search(data.revision):
		return false
	if not data.chapters.has(data.focus) or data.chapters.size() > 3:
		return false
	# An export includes pitches for every selected chapter or for none.
	var selected = data.chapters[data.focus]
	if not selected is Dictionary:
		return false
	for item in data.chapters.values():
		if not item is Dictionary or item.has("notes") != selected.has("notes"):
			return false
	# Match the entire selection against a possible public history. A valid
	# packet is internally consistent, never a certificate of authorship.
	for water in ["1", "2"]:
		for orchard in ["1", "2"]:
			for stone in ["1", "2"]:
				var v = Valley.read_code("C12-" + water + orchard + stone)
				if data.focus == "festival":
					v.credited = true
					v.consent(0, true)
					v.consent(1, true)
					var garden = Valley.plant(v.offer(), 2)
					for side in ["1", "2"]:
						garden.history = side
						garden.resting = true
						for landing in [0, 1, 2]:
							garden.landing = landing
							if matches(data.chapters, Memory.new(garden).events):
								return true
					continue
				if matches(data.chapters, Memory.new(v).events):
					return true
	return false


static func matches(chapters: Dictionary, events: Dictionary) -> bool:
	for key in chapters:
		var item = chapters[key]
		if not events.has(key) or not item is Dictionary:
			return false
		if not item.get("text") is String or item.text != events[key].text:
			return false
		if item.has("notes"):
			if item.size() != 2 or not item.notes is Array or item.notes.size() != 2:
				return false
			for i in 2:
				var hz = item.notes[i]
				if typeof(hz) not in [TYPE_FLOAT, TYPE_INT] or hz != events[key].notes[i]:
					return false
		elif item.size() != 1:
			return false
	return true
