extends RefCounted

## A listening game for a returning group. Leave the actual page alone.
const Valley = preload("res://prototype/valley.gd")
const TITLES := ["Lark", "Heron", "Thrush", "Finch"]
const PAPER := "fff2cd"
const GOLD := "ffce72"
var tunes := []
var home: Array[int]
var votes := []
var people: int
var current := -1
var caption := false
var heard := []
var message := "Which call belongs to your pear tree?"


func _init(valley) -> void:
	people = valley.people
	home = valley.notes()
	for banks in ["11", "12", "21", "22"]:
		var other = Valley.read_code("C1%d-%s%s" % [people, banks, valley.history[2]])
		tunes.append(other.notes())
	# Shuffle only the presentation. Never advance a simulation RNG.
	var rng := RandomNumberGenerator.new()
	for i in range(3, 0, -1):
		var j := rng.randi_range(0, i)
		var item = tunes[i]
		tunes[i] = tunes[j]
		tunes[j] = item


func hear(index: int) -> Array[int]:
	if current != index:
		votes.clear()
	current = index
	if not heard.has(index):
		heard.append(index)
	message = "Is this our tune? Each friend can answer."
	return tunes[index]


func vote(seat: int, yes: bool) -> String:
	if current < 0:
		return "listen"
	if not yes:
		votes.clear()
		message = "Listen again together. Your tree can wait."
		return "declined"
	if seat >= 0 and seat < people and not votes.has(seat):
		votes.append(seat)
	if votes.size() < people:
		return "waiting"
	votes.clear()
	if tunes[current] == home:
		return "home"
	message = "Another hollow. Listen for the first two choices."
	return "retry"


func draw(screen) -> void:
	screen.draw_rect(Rect2(0, 285, 1152, 363), Color("153b34"))
	screen.label(0, 322, "FIND OUR HOLLOW     /     1 – 4   Play a call     /     C   Pitch guide     /     Esc   Title", 18, GOLD, 1152)
	for index in 4:
		var x := 46 + 268 * index
		var active := current == index
		screen.draw_rect(Rect2(x, 346, 256, 124), Color("376754" if active else "204b41"))
		screen.label(x, 380, "%d     %s" % [index + 1, TITLES[index]], 21, GOLD if active else PAPER, 256)
		if caption and index in heard:
			var last := Vector2.ZERO
			for i in 4:
				var hz: int = tunes[index][i]
				var point := Vector2(x + 42 + 57*i, 425 - 30 * log(hz / 294.0))
				if i > 0:
					screen.draw_line(last, point, Color("9be3c6"), 2, true)
				screen.draw_circle(point, 5, Color(GOLD))
				screen.label(int(point.x)-25, 456, str(hz), 15, PAPER, 50)
				last = point
		else:
			screen.label(x, 432, "Heard" if index in heard else "Listen", 17, "9be3c6", 256)
	screen.label(0, 514, message, 24, PAPER, 1152)
	for seat in people:
		var w: int = 1080 / people
		var keys: String = screen.LABELS[seat]
		var mark: String = "Yes" if seat in votes else keys
		screen.label(36+w*seat, 562, Valley.HELPERS[seat] + "    " + mark, 20, GOLD, w)
	screen.label(0, 610, "Left key   Try another     /     Right key   This one     /     All agree to return", 18, PAPER, 1152)
