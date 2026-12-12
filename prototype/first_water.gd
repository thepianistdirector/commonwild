extends Node2D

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
var visiting := false
var message := ""
var muted := false


func _ready() -> void:
	get_window().content_scale_size = Vector2i(1152,648)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	add_child(scene)
	add_child(chime)
	# Keep lettering above the landscape.
	move_child(scene,0)
	scene.show_behind_parent = true
	saved = book.load_latest()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--visit="):
			visit(arg.trim_prefix("--visit="))


func visit(code: String) -> void:
	var valley = Valley.read_code(code)
	if valley == null:
		message = "Unknown village code. Try C12-121."
		return
	visiting = true
	open(valley)


func open(valley) -> void:
	v = valley
	scene.village = valley
	scene.menu = valley == null
	message = ""
	if v == null:
		visiting = false
		saved = book.load_latest()
		chime.stop()
	else:
		listen()
	queue_redraw()


func listen() -> void:
	var phrase: Array[int] = v.notes()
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
	if book.save(v.page()):
		message = "Saved at the bell"
	elif book.conflict:
		message = "Save changed. R or pad A to reload. Esc for title."
	elif not book.pending.is_empty():
		message = "Checking the save. R or pad A to verify."
	else:
		message = "Save failed. Code keeps choices only."


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
			if event.device >= 0 and event.device < KEYS.size() and v != null:
				key(KEYS[event.device][int(event.button_index == JOY_BUTTON_DPAD_RIGHT)])
		elif event.button_index == JOY_BUTTON_A:
			if not book.pending.is_empty() or book.conflict or (v == null and book.uncertain):
				key(KEY_R)
			else:
				key(KEY_SPACE if v != null else KEY_2)
		elif event.button_index == JOY_BUTTON_B:
			key(KEY_ESCAPE)
	if event is InputEventKey and event.pressed and not event.echo:
		key(event.keycode)


func key(k: int) -> void:
	if book.conflict and v != null:
		if k == KEY_R:
			open(book.load_latest())
		elif k == KEY_ESCAPE:
			open(null)
	elif not book.pending.is_empty():
		if k == KEY_R:
			save_bell()
	elif k == KEY_ESCAPE:
		open(null)
	elif k == KEY_S:
		muted = not muted
		if muted:
			chime.stop()
	elif v == null:
		if k == KEY_R:
			saved = book.load_latest()
			if saved != null:
				open(saved)
		elif not book.uncertain and k in [KEY_2,KEY_3,KEY_4]:
			open(Valley.new(k-KEY_0))
	elif k == KEY_X and not visiting and v.swap_helpers():
		message = "Digger and Planter changed jobs. Choose again together."
	elif k == KEY_T:
		listen()
	elif k == KEY_SPACE and v.resting:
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
	if book.uncertain:
		return "Cannot read your village. Check storage. R or pad A to retry."
	if saved != null:
		return "R    Return to %s     /     A new bell replaces your last village." % saved.code()
	return "Your village saves at each bell. Send its code to a friend for a read-only visit."


func _draw() -> void:
	draw_rect(Rect2(0,425,1152,223),Color("153b34"))
	label(39,44,"C O M M O N W I L D     /     FIRST WATER",17,INK)
	label(39,88,"Mosslight Hollow",36,INK)
	label(922,44,"S   "+("Sound off" if muted else "Sound on"),17,INK,205)
	if v == null:
		label(0,480,message if message else "Which bank will remember you?",33,CREAM,1152)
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
	var caption: String = ["One low note","Two notes","Three notes","Four notes"][v.history.length()]
	if book.pending.is_empty() and not book.conflict:
		label(0,448,"DAY %d     /     %s     •     T   Listen     /     Esc   Title" % [day+1,caption],16,GOLD,1152)
	if v.resting:
		for i in v.history.length():
			label(0,488+i*33,v.story()[i],21,CREAM,1152)
		if book.conflict or not book.pending.is_empty():
			label(0,608,message,19,GOLD,1152)
			return
		var action := "Title" if visiting or day==2 else "Next morning"
		var state: String = "Read-only visit" if visiting else (message if message else "Welcome back")
		label(0,608,"%s     /     %s     /     Space   %s" % [state,v.code(),action],20,GOLD,1152)
		return
	var prompt := ["Meet at one bank to water a pear tree.","Dry spell. Stay for fruit or cross for a second bloom?","Raise a stone together. Which name will the valley keep?"]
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
	label(0,621,message if message else hint,18,CREAM,1152)
