extends Node2D

## Original cut-paper scenery, drawn back to front in a 1152 by 648 frame.
var rng := RandomNumberGenerator.new()
var clock := 0.0
var village
var menu := true


func _process(delta: float) -> void:
	var previous := floori(clock * 12)
	clock += delta
	if floori(clock * 12) != previous:
		queue_redraw()


func oval(x: float, y: float, w: float, h: float, ink: String) -> void:
	draw_set_transform(Vector2(x, y), 0, Vector2(w, h) / 40)
	draw_circle(Vector2.ZERO, 40, Color(ink), true, -1, false)
	draw_set_transform(Vector2.ZERO)


func poly(coords: Array, ink: String) -> void:
	var points := PackedVector2Array()
	for i in range(0, coords.size(), 2):
		points.append(Vector2(coords[i], coords[i + 1]))
	draw_colored_polygon(points, Color(ink))


func pine(x: float, y: float, h: float, ink: String) -> void:
	for i in 3:
		var w := h * (0.12 + i * 0.051)
		var top := y - h + h * i * 0.23
		poly([x, top, x+w, top+h*0.55, x-w, top+h*0.55], ink)


func cottage(x: float, y: float, w: float) -> void:
	oval(x, y, w, 8, "476e55")
	draw_rect(Rect2(x-w/2, y-w*0.54, w, w*0.54), Color("f5cb87"))
	draw_rect(Rect2(x+w/5, y-w*0.95, 8, w*0.52), Color("754c3e"))
	poly([x-w*0.64,y-w*0.45,x-w*0.28,y-w*0.91,x+w*0.26,y-w*0.91,x+w*0.65,y-w*0.45], "994834")
	poly([x-w*0.64,y-w*0.45,x-w*0.28,y-w*0.91,x,y-w*0.45], "d97743")
	draw_rect(Rect2(x-w*0.34, y-w*0.29, 10, w*0.29), Color("633e36"))
	draw_rect(Rect2(x+w*0.15, y-w*0.32, 12, 10), Color("fff4b4"))


func tree(x: float, growth: int) -> void:
	oval(x, 352, 103, 15, "466750")
	for sign_x in [-1, 1]:
		var branch: float = x + sign_x * 38
		poly([x-10,350,x-3,230,x+8,350], "653e34")
		draw_line(Vector2(x,306), Vector2(branch,253), Color("653e34"), 9, true)
		draw_line(Vector2(branch,253), Vector2(branch,230), Color("653e34"), 5, true)
		if not growth:
			oval(branch+7, 236, 10, 5, "dcc16e")
	if not growth:
		return
	for i in 11:
		var t := i * TAU / 11
		oval(x + 55*cos(t), 232+33*sin(t), 39, 39, "265544")
		oval(x + 53*cos(t), 222+32*sin(t), 34, 32, "4b8752")
	oval(x-9, 213, 65, 42, "80a94f")
	for i in 90:
		var px := x + rng.randf_range(-77,77)
		var py := 222 + rng.randf_range(-40,40)
		if Vector2((px-x)/78, (py-222)/45).length() > 1:
			continue
		oval(px,py,7,4,["bbce6d","68964f","f3a58c"][i%3])
		if i%3 == 0:
			oval(px,py-3,5,6,"fff0ce" if growth == 1 else "ffb338")
	for i in 9:
		oval(x + sin(i*32.1+clock)*67, 254+fmod(clock*22+i*15,100), 3, 2, "ffdeb1")


func _draw() -> void:
	rng.seed = 208
	var dusk: bool = village != null and (village.history.length() == 3 or not village.origin.is_empty())
	draw_rect(Rect2(0,0,1152,648),Color("e99070" if dusk else "ffda99"))
	oval(842, 113, 58, 58, "fff4cc")
	for layer in 3:
		var ink: String = ["d4946a","8a9971","4f7961"][layer]
		for x in range(-120,1300,95):
			var y := 226 + layer*18 + 31*sin(x*0.007+layer*2)
			oval(x,y,175,89,ink)
			if layer == 2:
				for j in 9:
					pine(x+j*10,y-72,rng.randf_range(20,67),ink)
	draw_rect(Rect2(0,236,1152,300),Color("779453"))
	oval(604,340,575,106,"94ab5e")
	for i in 240:
		var x := rng.randf_range(0,1152)
		var y := rng.randf_range(246,423)
		oval(x,y,6,2,["bcc471","778f47","ded87f"][i%3])
	for x in [111,195,905,995]:
		cottage(x,265,65)
	for x in [20,66,1077,1132]:
		pine(x,340,rng.randf_range(190,320),"254e42")
	if village != null and not village.origin.is_empty():
		draw_marsh()
	# The tower rises at the fork.
	draw_rect(Rect2(548,153,56,106), Color("6e4634"))
	draw_rect(Rect2(555,165,42,53), Color("312e2c"))
	poly([533,163,576,99,619,163],"963e30")
	poly([533,163,576,99,579,163],"d9693e")
	oval(576,191,11,14,"ffc056")
	oval(576,202,16,4,"ffe293")
	oval(576,208,44,3,"583e30")
	oval(576,268,84,22,"476553")
	oval(576,264,76,18,"72c6b2")
	for side in [1,2]:
		var sign_x: int = side*2-3
		var x := 576 + sign_x*290
		var stage: int = (1 if menu else 0) if village == null else village.stage(side)
		var route := PackedVector2Array([Vector2(576,269),Vector2(576+sign_x*76,302),Vector2(576+sign_x*100,341),Vector2(x,361)])
		for layer in 3:
			var inks := ["d2bc76","795637","68bfb3" if stage else "a8754d"]
			draw_polyline(route,Color(inks[layer]),32-layer*8,true)
		if stage:
			for i in 10:
				var dot := route[i%3].lerp(route[i%3+1], fmod(i*0.41+clock*0.52,1))
				oval(dot.x,dot.y,6,1.5,"bdf7d8")
		tree(x,stage)
		if village != null and village.landing == side:
			for i in 11:
				var bx := x - 75 + 15 * i
				var by := 234 + 19 * sin(i * PI / 10) + 2 * cos(clock + i)
				if village.inherited_fruit():
					if i % 2 == 0:
						draw_line(Vector2(bx,by-10), Vector2(bx+4,by-18), Color("69412e"), 3)
						oval(bx,by,8,11,"ffc438")
						oval(bx+2,by+4,9,8,"f89028")
				else:
					for petal in 5:
						var angle := TAU * petal / 5
						oval(bx+6*cos(angle),by+6*sin(angle),5,5,"fff4cc")
					oval(bx,by,4,4,"ff9d42")
	for x in range(-5,1170,18):
		oval(x,435,34,rng.randf_range(22,51),"214c40")
		if x%3:
			oval(x,408+sin(x)*11,3,3,"edb852")
	if village != null:
		if dusk and village.origin.is_empty():
			var x := 497 if village.history[2]=="1" else 655
			oval(x,380,43,8,"385642")
			poly([x-20,378,x-13,330,x,320,x+18,335,x+23,378],"645e53")
			poly([x-20,378,x-13,330,x,320,x+6,375],"bcac8a")
			oval(x-3,346,5,6,"ffd35d")
		for i in village.people:
			var side: int = village.picks[i]
			if village.resting:
				side = int(village.history[-1])
			var center: float = 576 + (side-1.5)*420 if side else 576.0
			var x: float = center + (i - (village.people-1)*0.5)*40
			var y: float = 333 + 6*sin(i+clock*1.4)
			oval(x,350,16,5,"476553")
			draw_rect(Rect2(x-8,y,16,15),Color("463a32"))
			poly([x-13,y+10,x-6,y-12,x+6,y-12,x+13,y+10],["ab482a","295981","744465","795124"][i])
			oval(x,y-16,10,11,["f5ba7f","ae6443","d9905b","955235"][i])
			oval(x,y-23,15,4,"ffe09b")
			oval(x,y-26,9,7,"e39c49")
			oval(x-3,y-16,1.5,2,"3d2921")
			oval(x+3,y-16,1.5,2,"3d2921")


func draw_marsh() -> void:
	oval(576, 305, 532, 104, "508380")
	for i in 60:
		var x := 576 + 483 * sin(i * 3.8)
		var y := 306 + 40 * cos(i * 2.3)
		oval(x + 6 * sin(clock + i), y, 8 + i % 21, 2, "7cb6a7")
	for x in [286, 866]:
		oval(x, 343, 165, 53, "85a262")
		for i in 11:
			var foot := Vector2(x - 104 + 20 * i, 386 + 6 * sin(i))
			var tip := foot + Vector2(5 * cos(i + clock), -26 - i % 4 * 5)
			draw_line(foot, tip, Color("396751"), 3)
			oval(tip.x, tip.y, 3, 7, "99543e")
	if village.history == "1":
		for i in 10:
			var x := 175 + 89 * i
			var y := 150 + 18 * sin(i + clock)
			oval(x, y + 1, 12, 15, "c76036")
			oval(x, y, 8, 12, "ffe691")
			draw_line(Vector2(x,y+14), Vector2(x,y+24), Color("bf572b"), 2)
	elif village.history == "2":
		for i in 7:
			var center := Vector2(580, 304)
			draw_arc(center, 30 + fmod(clock * 19 + 22 * i, 154), 0.2, 2.94, 44, Color("a6e2cd"), 2)
