extends RefCounted

## Each day ends on a joint decision. Only committed days survive a restart.
const ROLES := ["Digger", "Planter", "Mason", "Piper"]
const BANKS := ["west", "east"]
const NAMES := ["Reedrest", "Amberfold"]

## Seat aliases belong to this keyboard. The public C1 code never includes them.
const HELPERS := ["Ash", "Pip", "Moss", "Wren"]
var credited := true
var swapped := false
var people: int
var approvals: Array[int] = []
var origin := ""
var landing := 0
var passing: Array[int] = []
var picks: Array[int] = []
var history := ""
var resting := false


func _init(count: int) -> void:
	people = count
	picks.resize(count)
	picks.fill(0)


func swap_helpers() -> bool:
	if not history.is_empty() or resting or not origin.is_empty():
		return false
	swapped = not swapped
	picks.fill(0)
	return true


func role_for(seat: int) -> int:
	return 1 - seat if swapped and seat < 2 else seat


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
	if not resting or history.length() == 3 or not origin.is_empty():
		return false
	picks.fill(0)
	resting = false
	return true


func graft(seat: int, bank: int) -> String:
	if origin.is_empty() or not resting or landing != 0:
		return "closed"
	if seat != passing.size() or bank not in [1, 2]:
		return "wait"
	if seat == 1 and bank == passing[0]:
		return "opposite"
	if seat == 2 and bank != passing[1]:
		return "brace"
	if seat == 3 and bank != int(origin[4]):
		return "echo"
	passing.append(bank)
	if passing.size() < people:
		return "pass"
	landing = passing[1]
	passing.clear()
	return "grown"


func inherited_fruit() -> bool:
	return not origin.is_empty() and origin[4] == origin[5]


func stage(side: int) -> int:
	if side == landing and landing != 0:
		return 2 if inherited_fruit() else 1
	return history.left(2).count(str(side))


func notes() -> Array[int]:
	var phrase: Array[int] = [294]
	if not origin.is_empty():
		# Keep the first interval, then answer it with the marsh's own cadence.
		phrase.append(370 if origin[4] == "1" else 392)
		if not history.is_empty():
			phrase.append(494 if history == "1" else 440)
			phrase.append(330 if history == "1" else 523)
			if landing:
				phrase.append([440, 494][landing-1] if inherited_fruit() else [587, 659][landing-1])
		return phrase
	for i in history.length():
		phrase.append([370, 440, 587][i] if history[i] == "1" else [392, 494, 659][i])
	return phrase


func story() -> PackedStringArray:
	var lines := PackedStringArray()
	if history.is_empty():
		return lines
	if not origin.is_empty():
		var source: String = NAMES[int(origin[6]) - 1]
		var festival := "Reed Lanterns" if history == "1" else "High Tide Choir"
		lines.append("A pear from %s in Mosslight Hollow grew into our %s festival." % [source, festival])
		if landing:
			lines.append(graft_line())
			var hands := "Ash floated the cutting. Pip caught it."
			if people >= 3:
				hands += " Moss braced it."
			if people == 4:
				hands += " Wren echoed the spring."
			lines.append(hands)
		return lines
	var first: String = BANKS[int(history[0]) - 1]
	var digger: String = HELPERS[role_for(0)] if credited else "The Digger"
	var planter: String = HELPERS[role_for(1)] if credited else "The Planter"
	lines.append("%s dug %s. %s planted the flowering pear." % [digger, first, planter])
	if people >= 3:
		lines[0] += " Moss braced it." if credited else " The Mason braced it."
	if people == 4:
		lines[0] += " Wren played." if credited else " The Piper played."
	if history.length() >= 2:
		if history[0] == history[1]:
			lines.append("Through the dry spell, you kept the %s roots cool. The first pear ripened." % first)
		else:
			lines.append("You cut across the dust. Now both banks wear flowers.")
	if history.length() == 3:
		lines.append("At the last bell, %d friends met at %s." % [people, NAMES[int(history[2]) - 1]])
	return lines


func graft_line() -> String:
	var inherited := "A fruiting pear left us gold" if inherited_fruit() else "Two flowering banks left us a white garland"
	return "%s on the %s bank." % [inherited, BANKS[landing-1]]


func consent(seat: int, allow: bool) -> bool:
	if not credited or not origin.is_empty() or history.length() != 3 or not resting:
		return false
	if seat < 0 or seat >= people:
		return false
	if not allow:
		approvals.clear()
	elif not approvals.has(seat):
		approvals.append(seat)
	return true


func offer() -> String:
	if approvals.size() != people:
		return ""
	var value := "S1" + code().substr(2)
	return value + "-" + value.sha256_text().left(6).to_upper()


static func inspect_seed(value: String):
	# A transcription check for a trusted offline exchange, never identity proof.
	if value.length() != 14 or not value.begins_with("S1"):
		return null
	if value.substr(7) != "-" + value.left(7).sha256_text().left(6).to_upper():
		return null
	return read_code("C1" + value.substr(2, 5))


static func plant(seed_code: String, count: int):
	if count < 2 or count > 4 or inspect_seed(seed_code) == null:
		return null
	var garden = load("res://prototype/valley.gd").new(count)
	garden.origin = seed_code
	return garden


func code() -> String:
	if not origin.is_empty():
		return ""
	return "C1%d-%s" % [people, history]


func page() -> String:
	if not origin.is_empty():
		if landing:
			return "M2%d:%s:%s:%d" % [people, origin, history, landing]
		return "M1%d:%s:%s" % [people, origin, history]
	if not credited:
		return code()
	return "C2%d-%s-%d" % [people, history, int(swapped)]


static func read_page(value: String):
	if value.begins_with("M2"):
		var parts := value.split(":")
		if parts.size() != 4 or parts[3] not in ["1", "2"]:
			return null
		var grafted = read_page("M1" + value.substr(2).rsplit(":", true, 1)[0])
		if grafted != null:
			grafted.landing = int(parts[3])
		return grafted
	if value.begins_with("M1"):
		var fields := value.split(":")
		if fields.size() != 3 or fields[0] not in ["M12", "M13", "M14"] or fields[2] not in ["1", "2"]:
			return null
		var garden = plant(fields[1], int(value[2]))
		if garden != null:
			garden.history = fields[2]
			garden.resting = true
		return garden
	if not value.begins_with("C2"):
		return read_code(value)
	var parts := value.split("-")
	if parts.size() != 3 or parts[2] not in ["0", "1"]:
		return null
	var valley = read_code("C1" + parts[0].substr(2) + "-" + parts[1])
	if valley != null:
		valley.credited = true
		valley.swapped = parts[2] == "1"
	return valley


static func read_code(value: String):
	if value.length() < 5 or value.length() > 7 or not value.begins_with("C1"):
		return null
	if value[2] not in ["2", "3", "4"] or value[3] != "-":
		return null
	for digit in value.substr(4):
		if digit not in ["1", "2"]:
			return null
	var valley = load("res://prototype/valley.gd").new(int(value[2]))
	valley.credited = false
	valley.history = value.substr(4)
	valley.resting = true
	return valley
