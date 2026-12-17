class_name HornedTribe
extends Node2D
## Three horned ones around their fire (web HT, updTribe, drawHorned). They do not fight: come close and
## they start and jabber at you in their own tongue.

const INK := Color("2e2418")
const SKIN := Color("e0b890")

class Horned extends Node2D:
	var tribe: Node
	var index := 0
	var info: Dictionary

	func _process(_dt: float) -> void:
		if ViewUtil.near_view(self, global_position, 140.0):
			queue_redraw()

	var _batch: Object = self

	func _draw() -> void:
		_batch = DrawBatch.new(self)
		_paint()
		_batch.flush()
		_batch = self

	func _paint() -> void:
		tribe.draw_one(self)

class Fire extends Node2D:
	func _ready() -> void:
		add_child(FireGlow.new())

	func _process(_dt: float) -> void:
		if ViewUtil.near_view(self, global_position, 100.0):
			queue_redraw()

	var _batch: Object = self

	func _draw() -> void:
		_batch = DrawBatch.new(self)
		_paint()
		_batch.flush()
		_batch = self

	func _paint() -> void:
		var t := Time.get_ticks_msec() / 1000.0
		_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 46, 16), Color(1.0, 170 / 255.0, 80 / 255.0, 0.18))
		_batch.draw_colored_polygon(SkelArt.ell_pts(0, 1, 22, 8), Color(HornedTribe.INK, 0.35))
		for i in 8:
			var a := i / 8.0 * TAU
			SkelArt.oval(_batch, cos(a) * 20.0, sin(a) * 7.5, 5, 3.6, Color("9a9586") if i % 2 else Color("8b8778"))
		for log_ in [[-13, 3, 12, -4], [-12, -4, 13, 3]]:
			_batch.draw_line(Vector2(log_[0], log_[1]), Vector2(log_[2], log_[3]), HornedTribe.INK, 8.0)
			_batch.draw_line(Vector2(log_[0], log_[1]), Vector2(log_[2], log_[3]), Color("6b5238"), 5.0)
		for f in [[0, -6, 13, 0], [-6, -3, 9, 2], [6, -3, 9, 4]]:
			var k := 1.0 + 0.2 * sin(t * 11.0 + f[3]) + 0.1 * sin(t * 17.0 + f[3] * 2.0)
			FireArt.draw(_batch, f[0], f[1], f[2] * 0.75 * k, f[2] * 1.55 * k)
		for i in 5:
			var ph := fmod(t * 0.8 + i * 0.21, 1.0)
			_batch.draw_rect(Rect2(sin(i * 2.3 + ph * 5.0) * 10.0 - 1.0, -14.0 - ph * 46.0, 2.2, 2.2), Color(Color("f6d35c"), 1.0 - ph))

var world: ForestWorld
var _near := false
var _who: Node2D
var _line := -1
var _speaker := 0
var _t := 0.0
var _seen := 0.0     # the moment of the "!"
var _voiced := false
var _people: Array = []
var _fire := Fire.new()

func _ready() -> void:
	var d: Dictionary = FrostLayout.data()["tribe"]
	var at := Vector2(Frostmore.x0() + d["fire"][0], d["fire"][1])
	_fire.position = at
	world.actors.add_child(_fire)
	var body := StaticBody2D.new()
	add_child(body)
	var spots := [[at, 26.0]]
	var i := 0
	for q in d["people"]:
		var h := Horned.new()
		h.tribe = self
		h.index = i
		h.info = q
		h.position = at + Vector2(q["at"][0], q["at"][1])
		world.actors.add_child(h)
		NpcGuard.add(h, 78.0)
		_people.append(h)
		spots.append([h.position, 20.0])
		i += 1
	for s in spots:
		var cs := Shapes.ellipse(s[1], s[1] * 0.78, 14)
		cs.position = s[0]
		body.add_child(cs)

func _physics_process(dt: float) -> void:
	var near := false
	for p in get_tree().get_nodes_in_group("players"):
		if p.is_alive() and Vector2(p.global_position.x - _fire.position.x, (p.global_position.y - _fire.position.y) / 0.78).length() < 290.0:
			near = true
			_who = p
	if near and not _near:
		_seen = 1.8
		_t = 0.6
	_near = near
	_seen -= dt
	if not near:
		_line = -1
		return
	_t -= dt
	if _t <= 0.0:
		_speaker = (_speaker + 1 + int(randf() * 2.0)) % 3
		var d: Dictionary = FrostLayout.data()["tribe"]
		_line = randi() % d["lines"].size()
		_t = 1.9
		var who: Dictionary = d["people"][_speaker]
		_voiced = Snd.voice.say(["%s%02d" % [who["voice"], _line + 1]], who["rate"])
		if not _voiced:
			Snd.play("mutter", _people[_speaker].global_position)

func draw_one(h: Horned) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var i := h.index
	var near := _near and is_instance_valid(_who)
	var toward: float = _who.global_position.x if near else _fire.position.x
	var f := 1.0 if toward > h.position.x else -1.0
	var coat := Color(String(h.info["coat"]))
	var band := Color(String(h.info["band"]))
	var talking := near and _line >= 0 and _speaker == i and _seen <= 0.0
	var mouth := 0.0
	if talking:
		if _voiced:
			var l := Snd.voice.level()
			mouth = 0.0 if l < 0.012 else minf(1.0, l * 8.0)
		else:
			mouth = maxf(0.0, sin(t * 17.0) * 0.6 + sin(t * 7.3) * 0.5)
	var breath := sin(t * 1.6 + i * 1.3)
	var jit := Vector2(sin(t * 26.0 + i * 2) * 0.7 if near else 0.0, 0)
	h.draw_set_transform(jit)
	h.draw_colored_polygon(SkelArt.ell_pts(0, 0, 15, 5.5), Color(INK, 0.22))
	for s in [-1.0, 1.0]:
		var leg := PackedVector2Array([Vector2(s * 5, -6), Vector2(-s * 9, -2), Vector2(-s * 12, 2)])
		h.draw_polyline(leg, INK, 5.0)
		h.draw_polyline(leg, Color("3a2f28"), 2.6)
	SkelArt.poly(h, [[-10, -4], [-8, -28], [8, -28], [10, -4]], coat)
	SkelArt.poly(h, [[-9, -16], [9, -16], [9, -13], [-9, -13]], band)
	for s in [-1.0, 1.0]:
		var up: bool = near and s == f
		var hand := Vector2(f * 16, -40) if up else Vector2(s * 7 + f * 7, -10 + (-6.0 - sin(t * 3.0 + i) * 3.0 if talking and s == f else breath * 0.4))
		h.draw_line(Vector2(s * 8, -24), hand, INK, 6.0)
		h.draw_line(Vector2(s * 8, -24), hand, coat, 3.6)
		SkelArt.oval(h, hand.x, hand.y, 2.8, 2.8, SKIN)
	h.draw_set_transform(jit + Vector2(0, breath * 0.6 + (sin(t * 5.0) * 0.8 if talking else 0.0)))
	h.draw_circle(Vector2(0, -38), 10.0, SKIN)
	h.draw_arc(Vector2(0, -38), 10.0, 0, TAU, 24, INK, 2.4)
	SkelArt.poly(h, [[-12, -37], [-9, -52], [0, -56], [9, -52], [12, -37], [0, -44]], coat)
	var curl: bool = h.info["horns"] == "curl"
	var sc := 1.0 if curl else 0.8
	for sd in [-1.0, 1.0]:
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for k in 11:
			var tt := k / 10.0
			var cx: float = sd * (5.5 + 10.0 * sc * sin(tt * 1.25))
			var cy := -48.0 - 22.0 * tt * (1.0 if curl else 1.1)
			var dx: float = sd * 12.5 * sc * cos(tt * 1.25)
			var dy := -22.0
			var n := Vector2(-dy, dx).normalized()
			var w := (1.0 - tt) * 4.4 + 0.6
			outer.append(Vector2(cx, cy) + n * w)
			inner.append(Vector2(cx, cy) - n * w)
		var horn := outer.duplicate()
		for k in range(inner.size() - 1, -1, -1):
			horn.append(inner[k])
		ReaperArt.shape(h, horn, Color("e8dab4"), INK, 2.0)
		for k in [2, 4, 6]:
			h.draw_line(outer[k], inner[k], Color(INK, 0.4), 1.2)
	SkelArt.poly(h, [[-9, -31], [9, -31], [7, -26], [-7, -26]], band)
	if near:
		for s in [-1.0, 1.0]:
			h.draw_circle(Vector2(s * 4, -40), 2.6, Color.WHITE)
			h.draw_arc(Vector2(s * 4, -40), 2.6, 0, TAU, 12, INK, 1.0)
			h.draw_circle(Vector2(s * 4, -40), 1.1, INK)
		h.draw_line(Vector2(-7, -46), Vector2(-2, -46.5), INK, 1.8)
		h.draw_line(Vector2(7, -46), Vector2(2, -46.5), INK, 1.8)
		h.draw_colored_polygon(SkelArt.ell_pts(0, -34.5, 1.8, 0.5 + mouth * 2.0 if talking else 2.2, 10), INK)
	else:
		h.draw_circle(Vector2(-4, -40), 1.8, INK)
		h.draw_circle(Vector2(4, -40), 1.8, INK)
		h.draw_line(Vector2(-7, -44), Vector2(-2, -42), INK, 1.8)
		h.draw_line(Vector2(7, -44), Vector2(2, -42), INK, 1.8)
	h.draw_set_transform(jit)
	var font: Font = MenuStyle.FONT_TEXT
	if near and _seen > 0.0:
		h.draw_string_outline(font, Vector2(-10, -75), "!", HORIZONTAL_ALIGNMENT_CENTER, 20, 20, 7, INK)
		h.draw_string(font, Vector2(-10, -75), "!", HORIZONTAL_ALIGNMENT_CENTER, 20, 20, Color("cf4b3a"))
	elif near and _line >= 0 and _speaker == i:
		var text: String = FrostLayout.data()["tribe"]["lines"][_line]
		var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 16.0
		var by := -100.0
		var box := StyleBoxFlat.new()
		box.bg_color = Color("f6ecd0")
		box.border_color = INK
		box.set_border_width_all(2)
		box.set_corner_radius_all(8)
		h.draw_style_box(box, Rect2(-tw / 2.0, by, tw, 24))
		h.draw_colored_polygon(PackedVector2Array([Vector2(-5, by + 22), Vector2(0, by + 31), Vector2(5, by + 22)]), box.bg_color)
		h.draw_polyline(PackedVector2Array([Vector2(-5, by + 23), Vector2(0, by + 31), Vector2(5, by + 23)]), INK, 2.0)
		h.draw_string(font, Vector2(-tw / 2.0, by + 12 + (font.get_ascent(14) - font.get_descent(14)) / 2.0), text, HORIZONTAL_ALIGNMENT_CENTER, tw, 14, INK)
