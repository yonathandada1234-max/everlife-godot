class_name CreatureLook
extends Node2D
## How an awakened creature looks: its own tree / bush body on root legs, with arms and eyes (web drawCreature).

const INK := Color("2e2418")

var c: Creature
var _legs := Node2D.new()
var _top := Node2D.new()
var _body: ForestBody
var _face := Node2D.new()

func _ready() -> void:
	add_child(_legs)
	_legs.draw.connect(_draw_legs)
	add_child(_top)
	_body = ForestBody.new()
	_body.kind = c.src.kind
	_body.data = c.src.data
	_top.add_child(_body)
	_top.add_child(_face)
	_face.draw.connect(_draw_face)

func _vine(n: Node2D, a: Vector2, b: Vector2, col: Color, w: float) -> void:
	n.draw_line(a, b, INK, w + 3.0, true)
	n.draw_line(a, b, col, w, true)

func _process(_dt: float) -> void:
	var ts := Time.get_ticks_msec()
	var tr := c.kind == "tree"
	var run := c.moving
	var bob := absf(sin(c.walk)) * (3.0 if tr else 2.4) if run else sin(ts / 450.0 + c.seed_a) * 0.8
	var sw := sin((1.0 - c.swing / 0.28) * PI) if c.swing > 0.0 else 0.0
	_top.rotation = sw * 0.16 * c.fs + (sin(ts / 30.0) * 0.05 * c.wake if c.wake > 0.0 else 0.0)
	_top.position = Vector2(0, -bob)
	_legs.queue_redraw()
	_face.queue_redraw()

func _draw_legs() -> void:
	var tr := c.kind == "tree"
	var pul := 0.5 + sin(Time.get_ticks_msec() / 300.0 + c.seed_a) * 0.5
	_legs.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 11.0 / 32.0))
	var r := 32.0 if tr else 20.0
	_legs.draw_circle(Vector2.ZERO, r, Color(Color("a6e36a"), 0.16 + pul * 0.08))
	_legs.draw_arc(Vector2.ZERO, r, 0, TAU, 32, Color(Color("d6f5a0"), 0.55), 1.4)
	_legs.draw_set_transform(Vector2.ZERO)
	var st := sin(c.walk) if c.moving else 0.0
	for s in [-1.0, 1.0]:
		var lx: float = s * (8.0 if tr else 6.0)
		var fx: float = lx + s * 3.0 + st * s * (7.0 if tr else 5.0)
		_vine(_legs, Vector2(lx, -7), Vector2(fx, 2), Color("6b4a2c"), 4.2 if tr else 3.0)

func _oval(p: Vector2, rx: float, ry: float, col: Color, rot := 0.0, ink := 1.6) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var a := TAU * i / 16.0
		pts.append(p + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	_face.draw_colored_polygon(pts, col)
	if ink > 0.0:
		_face.draw_polyline(pts, INK, ink, true)

func _draw_face() -> void:
	var tr := c.kind == "tree"
	var fs := c.fs
	if c.flash > 0.0:
		_oval(Vector2(0, -50 if tr else -14), 26.0 if tr else 18.0, 40.0 if tr else 12.0, Color(1, 1, 1, minf(0.5, c.flash * 3.0)), 0.0, 0.0)
	var sw := sin((1.0 - c.swing / 0.28) * PI) if c.swing > 0.0 else 0.0
	var ey := (-44.0 if c.src.kind == "round" else -38.0) if tr else -13.0
	var ex := fs * (4.0 if tr else 3.0)
	var gap := 7.0 if tr else 5.0
	var er := 3.4 if tr else 2.6
	var mad := c.swing > 0.0 or c.moving
	if tr:
		for s in [-1.0, 1.0]:
			var a0 := Vector2(s * 5.0, -16.0)
			var an: float = s * (1.9 - (sw if s == fs else 0.0) * 1.4)
			var tip := a0 + Vector2(cos(-PI / 2 + an) * 20.0, sin(-PI / 2 + an) * 16.0 + 6.0)
			_vine(_face, a0, tip, Color("6b5238"), 3.6)
			_oval(tip + Vector2(0, -1), 4.0, 2.6, Color("7f9a4c"), an)
	for s in [-1.0, 1.0]:
		var p := Vector2(ex + s * gap, ey)
		_face.draw_circle(p, er * 2.1, Color(Color("f6e27a"), 0.35))
		_oval(p, er, er * (0.75 if mad else 1.0), Color("f6e27a"))
		_face.draw_circle(p + Vector2(fs * er * 0.35, 0.4), er * 0.42, INK)
		if mad:
			_face.draw_line(p + Vector2(s * er * 1.4, -er * 2.1), p + Vector2(-s * er * 0.9, -er * 1.2), INK, 1.8, true)
	_face.draw_arc(Vector2(ex, ey + er * 2.2), er * 1.1, 0.2, PI - 0.2, 10, INK, 1.6, true)
	if c.hp < c.max_hp or c.stacks > 0:
		var w := 40.0 if tr else 28.0
		var y := -(104.0 if c.src.kind == "round" else 100.0) if tr else -40.0
		_face.draw_rect(Rect2(-w / 2 - 1.5, y - 1.5, w + 3, 7), INK)
		_face.draw_rect(Rect2(-w / 2, y, w, 4), Color("3a2f22"))
		_face.draw_rect(Rect2(-w / 2, y, w * maxf(0.0, c.hp / c.max_hp), 4), Color("8fd06a"))
		if c.stacks > 0:
			var font := ThemeDB.fallback_font
			_face.draw_string_outline(font, Vector2(-30, y - 4), "✦%d" % c.stacks, HORIZONTAL_ALIGNMENT_CENTER, 60, 12, 3, INK)
			_face.draw_string(font, Vector2(-30, y - 4), "✦%d" % c.stacks, HORIZONTAL_ALIGNMENT_CENTER, 60, 12, Color("d7f5b0"))
