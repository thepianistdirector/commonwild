extends RefCounted

## Local extractive chronicler. Only completed events have candidate lines.
const EXAMPLES := {
	"water": ["spring channel water", "first flower pear tree", "dig a bank", "plant the roots"],
	"orchard": ["fruit pear harvest", "dry spell orchard", "second flower", "keep both trees alive"],
	"stone": ["name the stone", "our meeting place", "last bell dusk", "landmark together"],
	"festival": ["our festival", "lanterns and reeds", "choir at high tide", "seed from another valley"]
}

var events := {}
var focus := ""
var with_context := false
var with_notes := false
var previous: Array[Dictionary] = []
var revision := ""


func _init(valley) -> void:
	if valley == null:
		return
	# Project only public, fixed vocabulary. Never copy a local page or free text.
	if valley.origin.is_empty():
		if valley.history.is_empty():
			return
		var bank: String = valley.BANKS[int(valley.history[0])-1]
		events.water = "Water ran %s. A pear tree bloomed." % bank
		if valley.history.length() >= 2:
			events.orchard = "One pear ripened." if valley.history[0] == valley.history[1] else "Both banks flowered."
		if valley.history.length() == 3:
			events.stone = "The last bell rang at %s." % valley.NAMES[int(valley.history[2])-1]
	elif valley.resting:
		events.festival = valley.story()[0]
		if valley.landing:
			events.festival += " " + valley.graft_line()
	var phrase: Array[int] = valley.notes()
	for i in events.size():
		var key: String = events.keys()[i]
		# The orchard interval and outcome together can identify both banks.
		var end := phrase.size()-1 if key == "festival" else i+1
		events[key] = {"text": events[key], "notes": [phrase[0], phrase[end]]}
	if not events.is_empty():
		focus = events.keys()[0]
	renew()


func renew() -> void:
	# An opaque editing revision cannot be used to guess the underlying save.
	revision = Crypto.new().generate_random_bytes(16).hex_encode()


static func words(value: String) -> PackedStringArray:
	var tokens := PackedStringArray()
	for item in RegEx.create_from_string("[a-z]+").search_all(value.to_lower()):
		tokens.append(item.get_string())
	return tokens


static func rank(query: String, available: Array) -> String:
	# Multinomial naive Bayes with equal priors and add-one smoothing.
	var vocabulary := {}
	var samples := {}
	for topic in EXAMPLES:
		samples[topic] = words(" ".join(EXAMPLES[topic]))
		for word in samples[topic]:
			vocabulary[word] = true
	var best := -INF
	var answer := ""
	var tokens := words(query.left(160))
	for topic in available:
		if not samples.has(topic):
			continue
		var score := 0.0
		var matched := false
		for token in tokens:
			if vocabulary.has(token):
				var hits: int = samples[topic].count(token)
				matched = matched or hits > 0
				score += log((hits + 1.0) / (samples[topic].size() + vocabulary.size()))
		if matched and score > best:
			best = score
			answer = topic
	return answer


func suggest(query: String) -> String:
	return rank(query, events.keys())


func propose(topic: String) -> Dictionary:
	return {"revision": revision, "focus": topic}


func preview(proposal: Dictionary) -> String:
	if proposal.size() != 2 or not proposal.get("revision") is String or not proposal.get("focus") is String:
		return "invalid"
	if proposal.revision != revision:
		return "stale"
	return "ok" if events.has(proposal.focus) else "unknown"


func accept(proposal: Dictionary) -> String:
	var status := preview(proposal)
	if status == "ok":
		select(proposal.focus)
	return status


func remember() -> void:
	if previous.size() >= 20:
		previous.pop_front()
	previous.append({"focus": focus, "notes": with_notes, "context": with_context})
	renew()


func select(topic: String) -> bool:
	if not events.has(topic):
		return false
	if topic != focus:
		remember()
		focus = topic
	else:
		# Keeping the current choice still supersedes pending suggestions.
		renew()
	return true


func toggle_context() -> void:
	remember()
	with_context = not with_context


func toggle_notes() -> void:
	remember()
	with_notes = not with_notes


func undo() -> bool:
	if previous.is_empty():
		return false
	var state: Dictionary = previous.pop_back()
	focus = state.focus
	with_notes = state.notes
	with_context = state.context
	renew()
	return true


func card() -> Dictionary:
	if focus.is_empty():
		return {}
	var result := {"focus": focus, "text": events[focus].text}
	if with_notes:
		result.notes = events[focus].notes.duplicate()
	return result
