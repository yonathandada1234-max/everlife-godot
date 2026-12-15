class_name Stranger
extends Node2D
## The hooded stranger of Frostmore (web ST, updFrost, drawStranger). Appears beside the first player who
## comes, says one thing and leaves. Strike at him and he freezes you solid. Never seen again.

const INK := Color("2e2418")
const SNOW := [Color("ffffff"), Color("dff3fa"), Color("bfe6f4")]

var world: ForestWorld
var st := ""
var t := 0.0
var a := 0.0
var fs := -1.0
var fl := 0.0
var _on := false
var _who: Node2D
var _beam := {}   # {"from", "to", "life"}
var _sky := Node2D.new()

func _ready() -> void:
	add_to_group("strikables")
	add_to_group("wards")   # arrows and bolts stop at him
	_sky.top_level = true
	_sky.z_index = 1600
	_sky.draw.connect(_draw_beam)
	add_child(_sky)
	visible = false

func _swirl(n: int, at: Vector2) -> void:
	SpellFx.burst(world.actors, at, SNOW, n, 90.0, 30.0)

func _appear(p: Node2D) -> void:
	_who = p
	_on = true
	visible = true
	st = "appear"
	t = 0.0
	a = 0.0
	var clear := func(q: Vector2) -> bool:
		if not Frostmore.walk(q):
			return false
		for o in get_tree().get_nodes_in_group("trees"):
			if Vector2(o.position.x - q.x, (o.position.y - q.y) / 0.78).length() < 70.0 or (o.position.y > q.y and o.position.y < q.y + 110.0 and absf(o.position.x - q.x) < 50.0):
				return false
		return true
	var at := p.global_position + Vector2(150, -12)
	for q in [[150, -12], [140, 40], [160, -60], [110, 70], [-150, -12], [0, -120], [200, 10], [-120, 60], [90, -100]]:
		var spot := p.global_position + Vector2(q[0], q[1])
		if clear.call(spot):
			at = spot
			break
	global_position = at
	_swirl(30, at)

## His one speech.
func _talk() -> void:
	var d: DialogBox = get_tree().get_first_node_in_group("dialog")
	var done := func() -> void:
		d.close()
		st = "wait"
		t = 7.0
	d.show_dialog("Hooded Stranger", FrostLayout.data()["stranger_line"], [["...", done]])

func _anger(p: Node) -> void:
	if not _on or st == "cast" or st == "leave":
		return
	world.story.stranger_met = true
	_who = p
	st = "cast"
	t = 0.55
	fl = 0.2
	Snd.play("shade", global_position)

## A swing near him (web stHitMelee).
func try_hit(p: Node, aim: float, rg: float) -> void:
	if not _on or a < 0.3:
		return
	var v := Vector2(global_position.x - p.global_position.x, (global_position.y - p.global_position.y) / 0.78)
	if v.length() < 80.0 * rg and absf(angle_difference(v.angle(), aim)) < 1.3:
		_anger(p)

func covers(at: Vector2, _r: float) -> bool:
	return _on and a > 0.3 and Vector2(at.x - global_position.x, (at.y - global_position.y) / 0.78).length() < 28.0

func hit(_at: Vector2) -> void:
	_anger(get_tree().get_first_node_in_group("players"))

func _physics_process(dt: float) -> void:
	if not _beam.is_empty():
		_beam["life"] -= dt
		if _beam["life"] <= 0.0:
			_beam = {}
		_sky.queue_redraw()
	fl -= dt
	if not _on:
		if not world.story.stranger_met and not DialogBox.is_open:
			for p in get_tree().get_nodes_in_group("players"):
				if p.is_alive() and Frostmore.inside(p.global_position):
					_appear(p)
					break
		return
	if not is_instance_valid(_who) or not Frostmore.inside(_who.global_position):
		return
	fs = 1.0 if _who.global_position.x > global_position.x else -1.0
	match st:
		"appear":
			t += dt
			a = minf(1.0, t)
			if randf() < dt * 14.0:
				_swirl(1, global_position)
			if t > 1.4 and not DialogBox.is_open:
				world.story.stranger_met = true
				st = "talk"
				_talk()
				SaveManager.request(get_tree())
		"talk":
			if not DialogBox.is_open:
				st = "wait"
				t = 7.0
		"wait":
			t -= dt
			if t <= 0.0:
				st = "leave"
				t = 1.0
		"cast":
			t -= dt
			if t <= 0.0:
				_beam = {"from": global_position + Vector2(fs * 22.0, -40), "to": _who.global_position + Vector2(0, -30), "life": 0.4}
				Afflictions.of(_who).freeze_solid(3.0)
				_who.inv = maxf(_who.inv, 3.2)
				_who.dash = 0.0
				_who.atk = 0.0
				Snd.play("mfreeze", _who.global_position)
				Snd.play("icex", _who.global_position)
				_swirl(16, _who.global_position)
				st = "leave"
				t = 1.0
				SaveManager.request(get_tree())
		"leave":
			t -= dt
			a = maxf(0.0, t)
			if randf() < dt * 30.0:
				_swirl(1, global_position)
			if t <= 0.0:
				_on = false
				visible = false
				_swirl(20, global_position)

func _process(_dt: float) -> void:
	if _on:
		queue_redraw()

func _draw_beam() -> void:
	if _beam.is_empty():
		return
	var al: float = _beam["life"] / 0.4
	var from: Vector2 = _beam["from"]
	var d: Vector2 = _beam["to"] - from
	var n := Vector2(-d.y, d.x).normalized()
	var pts := PackedVector2Array()
	for i in 9:
		var j := (randf() - 0.5) * 10.0 if i % 8 else 0.0
		pts.append(from + d * (i / 8.0) + n * j)
	for q in [[12.0, Color(120 / 255.0, 200 / 255.0, 235 / 255.0, 0.45)], [6.0, Color("cdeffa")], [2.4, Color.WHITE]]:
		_sky.draw_polyline(pts, Color(q[1], q[1].a * al), q[0])

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	if not _on or a <= 0.0:
		return
	var tt := Time.get_ticks_msec() / 1000.0
	var f := fs
	var cloak := Color("e9f6fb") if fl > 0.0 else Color("3b4a63")
	var skin := Color("d6eef4")
	var cast := st == "cast"
	modulate.a = a
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 16, 6), Color(INK, 0.22))
	var body := Transform2D(0.0, Vector2(f, 1), 0.0, Vector2(0, sin(tt * 1.5) * 0.8))
	_batch.draw_set_transform_matrix(body)
	# the staff and the slab of ice on his back
	_batch.draw_line(Vector2(14, -6), Vector2(-16, -80), INK, 8.0)
	_batch.draw_line(Vector2(14, -6), Vector2(-16, -80), Color("6b5238"), 5.0)
	_batch.draw_set_transform_matrix(body * Transform2D(-0.42, Vector2(-19, -86)))
	SkelArt.poly(_batch, [[-22, -13], [22, -13], [24, 13], [-24, 13]], Color("7f93a8"))
	_batch.draw_rect(Rect2(-20, -11, 9, 22), Color("b5d3e3"))
	_batch.draw_line(Vector2(-7, -13), Vector2(-7, 13), INK, 1.8)
	_batch.draw_line(Vector2(9, -13), Vector2(9, 13), INK, 1.8)
	_batch.draw_set_transform_matrix(body)
	SkelArt.poly(_batch, [[-15, 0], [-12, -34], [-8, -52], [8, -52], [12, -34], [15, 0], [6, 2], [0, -2], [-6, 2]], cloak)
	SkelArt.poly(_batch, [[-4, -50], [4, -50], [3, -6], [-3, -6]], Color("2c3850"))
	for s in [-1.0, 1.0]:
		var hand := Vector2(20 + s * 2, -42 + s * 5) if cast else Vector2(s * 11, -22)
		_batch.draw_line(Vector2(s * 9, -46), hand, INK, 7.0)
		_batch.draw_line(Vector2(s * 9, -46), hand, cloak, 4.4)
		SkelArt.oval(_batch, hand.x, hand.y, 3.6, 3.6, skin)
	var talk := DialogBox.talk_amount(["Hooded Stranger"])
	_batch.draw_set_transform_matrix(body * Transform2D(0.0, Vector2(0, sin(tt * 4.5) * 0.8 if talk > 0.0 else sin(tt * 1.5 - 0.7) * 0.5)))
	SkelArt.poly(_batch, [[-12, -50], [-14, -66], [-8, -78], [0, -83], [8, -78], [14, -66], [12, -50]], cloak)
	SkelArt.oval(_batch, 1, -63, 7, 8, skin)
	for x in [-1.5, 4.5]:
		_batch.draw_circle(Vector2(x, -64), 3.6, Color(140 / 255.0, 220 / 255.0, 1.0, 0.35))
		_batch.draw_circle(Vector2(x, -64), 1.5, Color("c9f6ff"))
	if talk > 0.0:
		_batch.draw_colored_polygon(SkelArt.ell_pts(1.5, -58.5, 1.6, 0.3 + talk * 1.3, 10), Color(20 / 255.0, 30 / 255.0, 45 / 255.0, 0.8))
	_batch.draw_set_transform_matrix(Transform2D.IDENTITY)
	if cast:
		var p := 1.0 - t / 0.55
		_batch.draw_circle(Vector2(f * 21.0, -40), 5.0 + p * 11.0, Color(170 / 255.0, 235 / 255.0, 1.0, 0.3 + p * 0.5))
