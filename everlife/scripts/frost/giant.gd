class_name Giant
extends Node2D
## The giant of Frostmore: only its legs are in sight (web GI, giHit, updGiant, drawGiantLeg). Bother it
## four times and it walks away, leaving the house key. Its shadow lies under this node, its words on top.

const TILT := 0.78
const INK := Color("2e2418")

class Leg extends Node2D:
	var giant: Node
	var index := 0
	var lift := 0.0
	var fx := 0.0
	var sh := 0.0
	var from_x := INF
	var collider: CollisionShape2D
	var _key := Node2D.new()   # it glints, so it is drawn apart from the still leg
	var _drawn := []

	func _ready() -> void:
		_key.show_behind_parent = true
		add_child(_key)
		_key.draw.connect(func(): giant.draw_key(_key, self))

	## The leg is a big drawing: only paint it again when something about it changes.
	func _process(_dt: float) -> void:
		_key.visible = index == 0 and giant.key_waiting()
		if _key.visible:
			_key.queue_redraw()
		var now := [position, lift, fx, sh if sh > 0.0 else 0.0, giant.leg_top(self), giant.leg_seen(self)]
		if now != _drawn:
			_drawn = now
			queue_redraw()

	func _draw() -> void:
		giant.draw_leg(self)

var world: ForestWorld
var legs: Array = []
var stage := 0
var st := "idle"
var t := 0.0
var say := ""
var say_t := 0.0
var dir := 1.0
var leg := 0
var kick_leg := 0
var _kicked := false
var _last := -9.0
var _keyed := false   # the key has fallen
var _body := StaticBody2D.new()
var _words := Control.new()

func _ready() -> void:
	add_to_group("strikables")
	add_to_group("wards")
	z_index = -3
	add_child(_body)
	var at := Frostmore.place("giant")
	for i in 2:
		var L := Leg.new()
		L.giant = self
		L.index = i
		L.position = at + Vector2(-62 if i == 0 else 62, 0 if i == 0 else 16)
		var cs := Shapes.ellipse(42.0, 42.0 * TILT, 20)
		cs.position = L.position
		_body.add_child(cs)
		L.collider = cs
		legs.append(L)
		world.actors.add_child(L)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_words.draw.connect(_draw_words)
	layer.add_child(_words)

## The key has fallen (web GI.key).
func key_out() -> bool:
	return _keyed

func _say(i: int) -> void:
	say = FrostLayout.data()["giant_lines"][i]
	say_t = 3.8
	Snd.say("Giant", say)

## Something bothered it (web giHit).
func bother(p: Node2D) -> void:
	if world.story.giant_gone or st == "walk" or not Frostmore.inside(p.global_position):
		return
	for L in legs:
		L.sh = 0.25
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last < 1.1:
		return
	_last = now
	stage += 1
	if stage == 1:
		_say(0)
	elif stage == 2:
		_say(1)
		st = "kick"
		t = 0.0
		_kicked = false
		kick_leg = 0 if p.global_position.distance_to(legs[0].position) < p.global_position.distance_to(legs[1].position) else 1
	elif stage == 3:
		_say(2)
	else:
		_say(3)
		st = "walk"
		t = 0.0
		stage = 4
		dir = 1.0 if p.global_position.x < (legs[0].position.x + legs[1].position.x) / 2.0 else -1.0
		leg = 0 if dir > 0 else 1
		SaveManager.request(get_tree())

func try_hit(p: Node, aim: float, rg: float) -> void:
	if world.story.giant_gone:
		return
	for L in legs:
		var v := Vector2(L.position.x - p.global_position.x, (L.position.y - p.global_position.y) / TILT)
		if v.length() < 95.0 * rg and absf(angle_difference(v.angle(), aim)) < 1.3:
			bother(p)
			return

func covers(at: Vector2, _r: float) -> bool:
	return not world.story.giant_gone and legs.any(func(L): return Vector2(at.x - L.position.x, (at.y - L.position.y) / TILT).length() < 36.0)

func hit(_at: Vector2) -> void:
	bother(get_tree().get_first_node_in_group("players"))

func _physics_process(dt: float) -> void:
	say_t -= dt
	if world.story.giant_gone:
		_vanish()
		return
	for L in legs:
		L.sh -= dt
		L.collider.position = L.position
		L.collider.disabled = L.lift >= 0.3
	if st == "kick":
		t += dt
		var L: Leg = legs[kick_leg]
		var u := minf(1.0, t / 0.8)
		var s := sin(u * PI)
		var p := get_tree().get_first_node_in_group("players") as Node2D
		L.lift = s
		L.fx = s * (1.0 if p.global_position.x >= L.position.x else -1.0) * 34.0
		if not _kicked and t > 0.38:
			_kicked = true
			for q in get_tree().get_nodes_in_group("players"):
				var v := Vector2(q.global_position.x - L.position.x, (q.global_position.y - L.position.y) / TILT)
				if v.length() < 150.0 and q.is_alive() and not Afflictions.is_frozen(q):
					q.inv = 0.0
					q.take_damage(v.normalized(), 70.0, 0.6)
			ScreenFx.shake(6.0)
			Snd.play("boom", L.position)
		if u >= 1.0:
			L.lift = 0.0
			L.fx = 0.0
			st = "idle"
	elif st == "walk":
		var home := Frostmore.place("giant")
		if not _keyed and absf(legs[0].position.x - (home.x - 62.0)) > 70.0:
			_keyed = true
			_drop_key()
		t += dt
		var L: Leg = legs[leg]
		var u := minf(1.0, t / 0.9)
		if L.from_x == INF:
			L.from_x = L.position.x
		L.lift = sin(u * PI)
		L.position.x = L.from_x + dir * 260.0 * u
		if u >= 1.0:
			L.lift = 0.0
			L.from_x = INF
			ScreenFx.shake(7.0)
			Snd.play("boom", L.position, true)
			SpellFx.burst(world.actors, L.position, [Color.WHITE, Color("e6eef5"), Color("cfdbe7")], 18, 110.0, 8.0)
			leg = 1 - leg
			t = 0.0
			if legs.all(func(q): return q.position.x > Frostmore.x0() + Frostmore.size().x + 260.0 if dir > 0 else q.position.x < Frostmore.x0() - 260.0):
				world.story.giant_gone = true
				st = "idle"
				SaveManager.request(get_tree())

func _drop_key() -> void:
	var have := get_tree().get_nodes_in_group("players").any(func(p): return p.state.bag.has("hkey"))
	var lying := get_tree().get_nodes_in_group("drops").any(func(d): return d.id == "hkey")
	if not have and not lying:
		DropItem.spawn(world.actors, Frostmore.place("giant") + Vector2(-62, 4), "hkey")

func _vanish() -> void:
	if legs.is_empty():
		return
	for L in legs:
		L.collider.queue_free()
		L.queue_free()
	legs = []
	queue_redraw()
	_words.queue_redraw()

func _process(_dt: float) -> void:
	queue_redraw()
	_words.queue_redraw()

## Web drawGiantShadow().
func _draw() -> void:
	if legs.is_empty():
		return
	var at: Vector2 = (legs[0].position + legs[1].position) / 2.0
	draw_set_transform(at, 0, Vector2(1, TILT))
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	for i in 24:
		pts.append(Vector2.from_angle(TAU * i / 24.0) * 300.0)
		cols.append(Color(60 / 255.0, 80 / 255.0, 110 / 255.0, 0.0))
	for i in 24:
		draw_primitive(PackedVector2Array([Vector2.ZERO, pts[i], pts[(i + 1) % 24]]),
				PackedColorArray([Color(60 / 255.0, 80 / 255.0, 110 / 255.0, 0.24), cols[i], cols[i]]), PackedVector2Array())

## How far up the leg is painted: past the top of the screen, in steps, so it seldom changes.
func leg_top(L: Leg) -> float:
	return floorf((ViewUtil.visible_rect(L).position.y - 90.0 - L.position.y) / 128.0) * 128.0

func leg_seen(L: Leg) -> bool:
	var view := ViewUtil.visible_rect(L)
	var x := L.position.x + L.fx
	return x + 90.0 >= view.position.x and x - 90.0 <= view.end.x

func key_waiting() -> bool:
	return not _keyed and not get_tree().get_nodes_in_group("players").any(func(p): return p.state.bag.has("hkey"))

## Web drawGiantLeg(), in the leg's own space.
func draw_leg(L: Leg) -> void:
	var fx: float = L.fx + (sin(L.sh * 80.0) * 2.5 if L.sh > 0.0 else 0.0)
	var fy: float = -L.lift * 48.0
	var top := leg_top(L)
	if fy - 20.0 < top or not leg_seen(L):
		return
	L.draw_colored_polygon(SkelArt.ell_pts(L.fx, 3, 46.0 - L.lift * 12.0, 14, 20), Color(60 / 255.0, 75 / 255.0, 100 / 255.0, 0.32 - L.lift * 0.15))
	var skin := Color("c4d0d8")
	var sole := SkelArt.ell_pts(fx, fy - 5, 35, 15, 24)
	ReaperArt.shape(L, sole, skin, INK, 2.6)
	for k in 5:
		var tx := fx - 25.0 + k * 12.5
		var ty := fy + 5.0
		ReaperArt.shape(L, SkelArt.ell_pts(tx, ty, 6.6 if k == 0 else 5.2, 5.2, 12), skin, INK, 2.6)
		L.draw_colored_polygon(SkelArt.ell_pts(tx, ty + 1.6, 2.5, 1.6, 8), Color("eaf0f3"))
	var w := 28.0
	var ank := fy - 17.0
	var p := PackedVector2Array([Vector2(fx - w - 4, ank + 4)])
	var y := ank
	while y > top:
		var j := 5.0 if (int(floor(y / 14.0)) + L.index) & 1 else -2.0
		p.append(Vector2(fx - w - 2 + j, y))
		y -= 14.0
	p.append(Vector2(fx - w, top))
	p.append(Vector2(fx + w, top))
	y = top
	while y < ank:
		var j := 5.0 if (int(floor(y / 14.0)) + L.index) & 1 else -2.0
		p.append(Vector2(fx + w + 2 - j, y))
		y += 14.0
	p.append(Vector2(fx + w + 4, ank + 4))
	for k in 8:
		var xa := fx + w + 4 - (k + 1) * (2 * w + 8) / 8.0
		p.append(Vector2(xa + (2 * w + 8) / 16.0, ank + (13.0 if k & 1 else 4.0)))
	ReaperArt.shape(L, p, Color("eef2f5"), INK, 3.0)
	for part in Geometry2D.intersect_polygons(PackedVector2Array([Vector2(fx + w * 0.3, top), Vector2(fx + w * 1.3, top), Vector2(fx + w * 1.3, ank + 20), Vector2(fx + w * 0.3, ank + 20)]), p):
		L.draw_colored_polygon(part, Color(150 / 255.0, 170 / 255.0, 195 / 255.0, 0.24))
	var crease := Color(150 / 255.0, 170 / 255.0, 190 / 255.0, 0.6)
	y = ank - 10.0
	while y > top:
		var o := float(posmod(int(floor(y / 17.0)) * 37, 20) - 10)
		L.draw_polyline(ReaperArt.quad(Vector2(fx - 14 + o * 0.4, y), Vector2(fx - 10 + o * 0.4, y - 8), Vector2(fx - 5 + o * 0.4, y - 12), 4), crease, 1.6)
		L.draw_polyline(ReaperArt.quad(Vector2(fx + 7 - o * 0.3, y - 6), Vector2(fx + 11 - o * 0.3, y - 12), Vector2(fx + 15 - o * 0.3, y - 18), 4), crease, 1.6)
		y -= 17.0

## The key glinting in the snow by its foot.
func draw_key(on: Node2D, L: Leg) -> void:
	var at := Frostmore.place("giant") + Vector2(-62 + 30, 5) - L.position
	var brass := Color("b8873e")
	on.draw_set_transform(at, -0.35)
	on.draw_line(Vector2(-12, 0), Vector2(4, 0), INK, 7.0)
	on.draw_line(Vector2(-12, 0), Vector2(4, 0), brass, 3.5)
	on.draw_circle(Vector2(9, 0), 6.0, brass)
	on.draw_arc(Vector2(9, 0), 6.0, 0, TAU, 20, INK, 2.2)
	var tw := fmod(Time.get_ticks_msec() / 700.0, 3.0)
	if tw < 1.0:
		var k := sin(tw * PI) * 4.0
		on.draw_line(Vector2(10, -5 - k), Vector2(10, -5 + k), Color("fff7dc"), 1.6)
		on.draw_line(Vector2(10 - k, -5), Vector2(10 + k, -5), Color("fff7dc"), 1.6)
	on.draw_set_transform(Vector2.ZERO)

## The giant speaks from above the screen (web drawGiantSay).
func _draw_words() -> void:
	if say_t <= 0.0 or say == "" or legs.is_empty():
		return
	var p := get_tree().get_first_node_in_group("players") as Node2D
	if p == null or not Frostmore.inside(p.global_position):
		return
	var W := _words.size.x
	var mid: Vector2 = (legs[0].position + legs[1].position) / 2.0
	var cx: float = (get_viewport().get_canvas_transform() * mid).x
	var x := clampf(cx, W * 0.3, W * 0.7)
	var y := maxf(70.0, _words.size.y * 0.2)
	var a := clampf(minf(say_t * 2.0, (3.8 - say_t) * 5.0), 0.0, 1.0)
	var font: Font = MenuStyle.FONT_TEXT
	var tw := font.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 24.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color(Color("f6ecd0"), a)
	box.border_color = Color(INK, a)
	box.set_border_width_all(2)
	box.set_corner_radius_all(10)
	_words.draw_style_box(box, Rect2(x - tw / 2.0, y, tw, 30))
	_words.draw_colored_polygon(PackedVector2Array([Vector2(x - 8, y + 2), Vector2(x, y - 14), Vector2(x + 8, y + 2)]), box.bg_color)
	_words.draw_polyline(PackedVector2Array([Vector2(x - 8, y + 1), Vector2(x, y - 14), Vector2(x + 8, y + 1)]), box.border_color, 2.4)
	_words.draw_string(font, Vector2(x - tw / 2.0, y + 15 + (font.get_ascent(17) - font.get_descent(17)) / 2.0), say, HORIZONTAL_ALIGNMENT_CENTER, tw, 17, Color(INK, a))
