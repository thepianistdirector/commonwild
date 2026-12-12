extends Node2D

const Echo = preload("res://prototype/echo.gd")
const Keepsake = preload("res://prototype/keepsake.gd")
const Valley = preload("res://prototype/valley.gd")
const Journal = preload("res://prototype/journal.gd")
const Hollow = preload("res://prototype/hollow.gd")
const KEYS := [[KEY_A,KEY_D],[KEY_J,KEY_L],[KEY_F,KEY_H],[KEY_N,KEY_M]]
const LABELS := ["A / D", "J / L", "F / H", "N / M"]
const ACTIONS := [["Dig","Plant","Brace","Sing"],["Route","Tend","Bank","Call"],["Mark","Name","Raise","Ring"]]
const CREAM := "fff2cd"
const GOLD := "ffce72"
const INK := "223d36"

var book := Journal.new()
var scene := Hollow.new()
var chime := AudioStreamPlayer.new()
var v
var saved
var marsh := Journal.new("user://reed-marsh")
var second
var offering := false
var entering := false
var typed := ""
var invitation := ""
var visiting := false
var message := ""
var muted := false
var desk: Keepsake
var editing := false
var echo: Echo
var grafting := false
var unsaved := false
var copy_rejected := false


func _ready() -> void:
	get_window().content_scale_size = Vector2i(1152,648)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	add_child(scene)
	add_child(chime)
	# Keep lettering above the landscape.
	move_child(scene,0)
	scene.show_behind_parent = true
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--keepsake="):
			open_copy(arg.trim_prefix("--keepsake="))
			return
	saved = book.load_latest()
	second = marsh.load_latest()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--visit="):
			visit(arg.trim_prefix("--visit="))


func open_copy(path: String) -> void:
	desk = Keepsake.read_copy(path)
	editing = desk != null
	if not editing:
		open(null)
		copy_rejected = true


func visit(code: String) -> void:
	var valley = Valley.read_code(code)
	invitation = ""
	if valley == null and Valley.inspect_seed(code) != null:
		invitation = code
		valley = Valley.inspect_seed(code)
	if valley == null:
		message = "Unknown village code. Try C12-121."
		return
	visiting = true
	open(valley)


func open(valley) -> void:
	copy_rejected = false
	echo = null
	grafting = false
	desk = null
	editing = false
	unsaved = false
	offering = false
	entering = false
	v = valley
	scene.village = valley
	scene.menu = valley == null
	message = ""
	if v == null:
		visiting = false
		invitation = ""
		second = marsh.load_latest()
		saved = book.load_latest()
		chime.stop()
	else:
		listen()
	queue_redraw()


func listen() -> void:
	play_phrase(v.notes())


func play_phrase(phrase: Array[int]) -> void:
	var pcm := PackedByteArray()
	const RATE := 22050
	const STEP := 5200
	pcm.resize(2*(phrase.size()+3)*STEP)
	for i in phrase.size():
		for j in 4*STEP:
			var t := float(j)/RATE
			var phase := TAU*phrase[i]*t
			var sample := sin(phase)+0.32*sin(phase*2.003)+0.12*sin(phase*3)
			var envelope := minf(1,t*130)*exp(-6*t)
			var at := (i*STEP+j)*2
			pcm.encode_s16(at, pcm.decode_s16(at)+int(sample*9400*envelope))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = pcm
	chime.stream = wav
	if not muted:
		chime.play()


func act(seat: int, side: int) -> void:
	if v == null or visiting or v.resting:
		return
	match v.choose(seat,side):
		"waiting": message = "Waiting for the other hands. You can change banks."
		"repeat": message = "Your choice is in. Another hand must answer."
		"split": message = "Two banks, one stream. Agree on a side and change one choice."
		"bell":
			save_bell()
			listen()
	queue_redraw()


func save_bell() -> void:
	var journal := book if v.origin.is_empty() else marsh
	unsaved = not journal.save(v.page())
	if journal.conflict:
		message = "Save changed. Reload the latest verified page."
	elif not journal.pending.is_empty():
		message = "Save written. Check storage to verify."
	elif unsaved:
		message = "Unsaved festival" if not v.origin.is_empty() else "Unsaved bell"
	else:
		message = "Saved at the bell"


func verifying() -> bool:
	return not book.pending.is_empty() or not marsh.pending.is_empty()


func pad_key(device: int, button: int) -> void:
	if button == JOY_BUTTON_B:
		key(KEY_ESCAPE)
	elif button == JOY_BUTTON_A and (unsaved or verifying() or (grafting and marsh.conflict)):
		key(KEY_R)
	elif entering or unsaved or editing:
		return
	elif button == JOY_BUTTON_A and not offering and not visiting and echo == null:
		if v == null and (book.uncertain or marsh.uncertain):
			key(KEY_R if book.uncertain else KEY_B)
		else:
			key(KEY_SPACE if v != null else KEY_2)
	elif button in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
		if device >= 0 and device < KEYS.size() and (v != null or echo != null) and not visiting:
			key(KEYS[device][int(button == JOY_BUTTON_DPAD_RIGHT)])


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		pad_key(event.device, event.button_index)
	if event is InputEventKey and event.pressed and not event.echo:
		key(event.keycode)


func vote(k: int) -> void:
	for seat in v.people:
		if k in KEYS[seat]:
			var allow: bool = k == KEYS[seat][1]
			v.consent(seat, allow)
			if not allow:
				offering = false
				message = "Offer cancelled"
			return


func key(k: int) -> void:
	if editing:
		editing = desk.key(k)
		if not editing and desk.detached:
			open(null)
	elif grafting:
		graft_key(k)
	elif entering:
		if k == KEY_ESCAPE:
			entering = false
		elif k == KEY_ENTER:
			entering = false
			visit(typed)
		elif k == KEY_BACKSPACE:
			typed = typed.left(-1)
		elif typed.length() < 14 and (k in [KEY_MINUS, KEY_S] or KEY_A <= k and k <= KEY_F or KEY_0 <= k and k <= KEY_9):
			typed += String.chr(k)
	elif offering:
		if k == KEY_ESCAPE:
			v.approvals.clear()
			offering = false
		elif v.offer().is_empty():
			vote(k)
	elif unsaved:
		var journal := book if v.origin.is_empty() else marsh
		if k == KEY_R and journal.conflict:
			open(journal.load_latest())
		elif k == KEY_R:
			save_bell()
		elif k == KEY_ESCAPE and not verifying():
			open(null)
	elif k == KEY_ESCAPE:
		open(null)
	elif k == KEY_S:
		muted = not muted
		if muted:
			chime.stop()
	elif echo != null:
		if k == KEY_R:
			open(saved)
		elif k >= KEY_1 and k <= KEY_4:
			play_phrase(echo.hear(k - KEY_1))
		elif k == KEY_C:
			echo.caption = not echo.caption
		else:
			for seat in echo.people:
				if k in KEYS[seat]:
					if echo.vote(seat, k == KEYS[seat][1]) == "home":
						open(saved)
						message = "You found your tune"
					break
	elif v == null:
		if k == KEY_H and saved != null and saved.history.length() == 3:
			echo = Echo.new(saved)
			echo.caption = muted
		elif not book.uncertain and k in [KEY_2,KEY_3,KEY_4]:
			open(Valley.new(k-KEY_0))
		elif k == KEY_V:
			entering = true
			typed = ""
		elif k == KEY_B:
			second = marsh.load_latest()
			if second != null:
				open(second)
		elif k == KEY_R:
			saved = book.load_latest()
			if saved != null:
				open(saved)
	elif visiting and invitation != "" and not marsh.uncertain and k in [KEY_2,KEY_3,KEY_4]:
		var garden = Valley.plant(invitation, k - KEY_0)
		invitation = ""
		visiting = false
		open(garden)
	elif k == KEY_G and v.resting and not v.origin.is_empty() and not v.landing:
		grafting = true
		message = ""
	elif k == KEY_K and not visiting and v.resting:
		if desk == null:
			desk = Keepsake.new(v)
		editing = true
	elif k == KEY_O and not visiting and v.credited and v.history.length() == 3:
		offering = true
	elif k == KEY_X and not visiting and v.swap_helpers():
		message = "Digger and Planter changed jobs. Choose again together."
	elif k == KEY_T:
		listen()
	elif k == KEY_SPACE and v.resting:
		desk = null
		if visiting or not v.advance():
			open(null)
		else:
			message = ""
	elif not v.resting:
		for seat in v.people:
			if k in KEYS[seat]:
				act(seat,KEYS[seat].find(k)+1)
	queue_redraw()


func label(x: int, y: int, value: String, size: int, ink: String = CREAM, width: int = 0) -> void:
	var font := ThemeDB.fallback_font
	var align := HORIZONTAL_ALIGNMENT_CENTER if width else HORIZONTAL_ALIGNMENT_LEFT
	while width and font.get_string_size(value,align,-1,size).x > width-12 and size > 13:
		size -= 1
	draw_string(font,Vector2(x,y),value,align,width if width else -1,size,Color(ink))


func title_hint() -> String:
	var hint := "V   Visit or bring a seed"
	if book.uncertain:
		hint += "   /   Cannot read home. R or pad A to retry"
	elif saved != null:
		hint += "     /     R   Return home     /     A new bell replaces home"
		if saved.history.length() == 3:
			hint += "     /     H   Find our tune"
	if marsh.uncertain:
		hint += "   /   Cannot read Reed Marsh. B to retry" if book.uncertain else "   /   Reed Marsh unreadable. B or pad A to retry"
	elif second != null:
		hint += "     /     B   Reed Marsh"
	return hint


func _draw() -> void:
	draw_rect(Rect2(0,425,1152,223),Color("153b34"))
	label(39,44,"C O M M O N W I L D     /     FIRST WATER",17,INK)
	var away: bool = v != null and not v.origin.is_empty()
	var place := "Reed Marsh" if away else "Mosslight Hollow"
	label(39,88,"A borrowed page" if editing and desk.detached else place,36,INK)
	label(922,44,"S   "+("Sound off" if muted else "Sound on"),17,INK,205)
	if echo != null:
		echo.draw(self)
		return
	if editing:
		desk.draw(self)
		return
	if grafting:
		draw_graft()
		return
	if entering:
		label(0,485,"Visit a village or preview a seed",31,CREAM,1152)
		label(0,541,typed + "_",27,GOLD,1152)
		label(0,595,"Type a C1 visit or S1 offer     /     Enter   Inspect     /     Esc   Cancel",18,CREAM,1152)
		return
	if offering:
		draw_offer()
		return
	if v == null:
		var title := "Unreadable keepsake. Check the file." if copy_rejected else "Which bank will remember you?"
		label(0,480,message if message else title,33,CREAM,1152)
		label(0,523,"Share one keyboard. Each friend takes a pair of keys. Choose together to ring the bell.",20,CREAM,1152)
		if not book.uncertain:
			label(0,575,"2    Two friends             3    Three friends             4    Four friends",23,GOLD,1152)
		label(0,618,title_hint(),17,CREAM,1152)
		return
	var day: int = v.history.length() - int(v.resting)
	var names := ["West", "East"] if day < 2 else Valley.NAMES
	for i in 2:
		var left := 201+i*580
		draw_rect(Rect2(left,366,170,36),Color(INK))
		label(left,391,names[i],19,CREAM,170)
	var caption: String = ["One low note","Two notes","Three notes","Four notes","Five notes"][v.notes().size()-1]
	if not unsaved:
		label(0,448,"DAY %d     /     %s     •     T   Listen     /     Esc   Title" % [day+1,caption],16,GOLD,1152)
	if v.resting:
		var lines: PackedStringArray = v.story()
		for i in lines.size():
			label(0,488+i*33,lines[i],21,CREAM,1152)
		if unsaved:
			var action := "R or pad A   Retry save     /     Esc   Discard and leave"
			if verifying():
				action = "R or pad A   Verify"
			elif (marsh if away else book).conflict:
				action = "R or pad A   Reload     /     Esc   Title"
			label(0,608,message + "     /     " + action,19,GOLD,1152)
			return
		var action := "Title" if visiting or day==2 or away else "Next morning"
		var state: String = "Read-only visit" if visiting else (message if message else "Welcome back")
		var token: String = v.code() if not away else "Reed Marsh"
		if not visiting:
			token += "     /     K   Keepsake"
		if away and not v.landing:
			token += "     /     G   Float a cutting"
		if not visiting and day == 2 and v.credited:
			token += "     /     O   Offer seed"
		if visiting and invitation != "":
			token = "Esc to title, then B to retry storage" if marsh.uncertain else "Plant in Reed Marsh with 2, 3 or 4 friends"
		label(0,608,"%s     /     %s     /     Space   %s" % [state,token,action],19,GOLD,1152)
		return
	var prompt := ["Meet at one bank to water a pear tree.","Dry spell. Stay for fruit or cross for a second bloom?","Raise a stone together. Which name will the valley keep?"]
	if away:
		prompt[0] = "West for Reed Lanterns or east for High Tide Choir?"
	label(0,490,prompt[day],28,CREAM,1152)
	var w: int = 1088 / int(v.people)
	for i in v.people:
		var x: int = 32+w*i
		var pick: int = v.picks[i]
		draw_rect(Rect2(x+4,510,w-8,76),Color("335e50" if pick else "204b41"))
		var role: int = v.role_for(i)
		label(x,539,"%s · %s   %s" % [Valley.HELPERS[i],Valley.ROLES[role],LABELS[i]],20,GOLD,w)
		label(x,569,ACTIONS[day][role]+"   "+(names[pick-1] if pick else names[0]+" / "+names[1]),18,CREAM,w)
	var hint := "Left key for the left bank, right key for the right."
	if day == 0:
		hint += "     /     X   Swap Digger and Planter"
	var feedback := message if message else hint
	label(0,621,bank_feedback() if away else feedback,18,CREAM,1152)


func bank_feedback() -> String:
	var progress := message if message else "Agree on a bank to plant."
	return "Planting replaces Reed Marsh. Esc cancels.     /     " + progress


func draw_offer() -> void:
	var code: String = v.offer()
	if code != "":
		label(0,480,"A pear for another valley",30,CREAM,1152)
		label(0,541,code,32,GOLD,1152)
		label(0,600,"Share this code yourself. Friends can type it under V.     /     Esc   Close",18,CREAM,1152)
		return
	label(0,468,"Offer this pear to another valley?",30,CREAM,1152)
	label(0,505,"Includes group size, banks and landmark. No aliases. Anyone with the code can reuse it.",18,CREAM,1152)
	for i in v.people:
		var w: int = 1088 / int(v.people)
		var legend := "%s    %s" % [Valley.HELPERS[i], "Yes" if i in v.approvals else LABELS[i]]
		label(32 + w*i,560,legend,21,GOLD,w)
	label(0,610,"Each left key declines. Each right key agrees.     /     Esc   Cancel",18,CREAM,1152)


func graft_key(k: int) -> void:
	if marsh.conflict:
		if k == KEY_R:
			open(marsh.load_latest())
		elif k == KEY_ESCAPE:
			open(null)
		return
	if not marsh.pending.is_empty():
		if k == KEY_R:
			var page: String = marsh.pending.code
			if marsh.save(page):
				open(Valley.read_page(page))
				message = "Graft saved"
		return
	if k == KEY_ESCAPE:
		v.passing.clear()
		grafting = false
		message = "Cutting returned"
		return
	for i in v.people:
		if k not in KEYS[i]:
			continue
		# Keep the live tree, prior votes and working card until storage verifies.
		var candidate = Valley.read_page(v.page())
		candidate.passing.assign(v.passing)
		match candidate.graft(i, KEYS[i].find(k)+1):
			"wait": message = "Wait for the other hands."
			"pass":
				v.passing.assign(candidate.passing)
				message = "The cutting is afloat."
			"opposite": message = "Catch it on the opposite bank."
			"brace": message = "Brace the bank where Pip caught it."
			"echo": message = "Listen for the first spring."
			"grown":
				if not marsh.save(candidate.page()):
					if not marsh.pending.is_empty():
						message = "Cutting written. Check storage to verify."
					else:
						message = "Could not save. Repeat the last move to retry or press Esc to cancel."
					return
				open(candidate)
				message = "Graft saved"
		return


func draw_graft() -> void:
	if marsh.conflict:
		label(0, 510, "The saved garden changed. Reload the latest verified page.", 24, CREAM, 1152)
		label(0, 560, "R or pad A   Reload     /     Esc   Title", 20, GOLD, 1152)
		return
	if not marsh.pending.is_empty():
		label(0, 510, message, 24, CREAM, 1152)
		label(0, 560, "R or pad A   Verify the landing", 20, GOLD, 1152)
		return
	var next: int = v.passing.size()
	var from_bank: String = Valley.BANKS[int(v.origin[4])-1]
	var inheritance := "golden fruit" if v.inherited_fruit() else "a garland of flowers"
	var destination := "east" if next and v.passing[0] == 1 else "west"
	var prompts := [
		"Ash   /   Choose a starting bank. The cutting will grow across the stream.",
		"Pip   /   Catch it on the %s bank." % destination,
		"Moss   /   Brace the %s bank." % destination,
		"Wren   /   Echo the old spring on the %s bank." % from_bank
	]
	label(0, 464, "A cutting from the %s spring carries %s." % [from_bank, inheritance], 20, GOLD, 1152)
	label(0, 512, prompts[next], 24, CREAM, 1152)
	var keys: Array = KEYS[next]
	var hint := "%s   West     /     %s   East     /     Esc   Send it back" % [String.chr(keys[0]), String.chr(keys[1])]
	label(0, 559, hint, 20, GOLD, 1152)
	label(0, 608, message, 17, CREAM, 1152)
