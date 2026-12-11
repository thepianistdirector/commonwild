extends RefCounted

## Each day ends on a joint decision. Only committed days survive a restart.
const ROLES := ["Digger", "Planter", "Mason", "Piper"]
const BANKS := ["west", "east"]
const NAMES := ["Reedrest", "Amberfold"]

var people: int
var picks: Array[int] = []
var history := ""
var resting := false


func _init(count: int) -> void:
	people = count
	picks.resize(count)
	picks.fill(0)


func choose(seat: int, side: int) -> String:
	if resting:
		return "rest"
	if seat < 0 or seat >= people or side not in [1, 2]:
		return "invalid"
	if picks[seat] == side:
		return "repeat"
	picks[seat] = side
	if 0 in picks:
		return "waiting"
	if picks.count(side) != people:
		return "split"
	history += str(side)
	resting = true
	return "bell"


func advance() -> bool:
	if not resting or history.length() == 3:
		return false
	picks.fill(0)
	resting = false
	return true


func stage(side: int) -> int:
	return history.left(2).count(str(side))


func notes() -> Array[int]:
	var phrase: Array[int] = [294]
	for i in history.length():
		phrase.append([370, 440, 587][i] if history[i] == "1" else [392, 494, 659][i])
	return phrase


func story() -> PackedStringArray:
	var lines := PackedStringArray()
	if history.is_empty():
		return lines
	var first: String = BANKS[int(history[0]) - 1]
	lines.append("The Digger led water %s. The Planter's pear tree bloomed." % first)
	if people >= 3:
		lines[0] += " The Mason braced it."
	if people == 4:
		lines[0] += " The Piper answered."
	if history.length() >= 2:
		if history[0] == history[1]:
			lines.append("Through the dry spell, you kept the %s roots cool. The first pear ripened." % first)
		else:
			lines.append("You cut across the dust. Now both banks wear flowers.")
	if history.length() == 3:
		lines.append("At the last bell, %d friends met at %s." % [people, NAMES[int(history[2]) - 1]])
	return lines


func code() -> String:
	return "C1%d-%s" % [people, history]


static func read_code(value: String):
	if value.length() < 5 or value.length() > 7 or not value.begins_with("C1"):
		return null
	if value[2] not in ["2", "3", "4"] or value[3] != "-":
		return null
	for digit in value.substr(4):
		if digit not in ["1", "2"]:
			return null
	var valley = load("res://prototype/valley.gd").new(int(value[2]))
	valley.history = value.substr(4)
	valley.resting = true
	return valley
