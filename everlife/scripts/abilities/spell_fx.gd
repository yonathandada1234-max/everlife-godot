class_name SpellFx
extends Node2D
## Short-lived effects: light link, vine, thrown pod, ground ring, burst of bits (web LINKS, RINGS, parts).

const TILT := 0.78
const INK := Color("2e2418")
const LEAVES := [Color("7fae4c"), Color("a6e36a"), Color("5f7d36")]
const DIRT := [Color("6b5238"), Color("8a6a48"), Color("4f3c28")]

var kind := "link"
var life := 0.4
var max_life := 0.4
var a := Vector2.ZERO
var b := Vector2.ZERO
var radius := 0.0
var color := Color.WHITE
var bits: Array = []

static func _make(parent: Node, k: String, t: float, z: int) -> SpellFx:
	var f := SpellFx.new()
	f.kind = k
	f.life = t
	f.max_life = t
	f.z_index = z
	parent.add_child(f)
	return f

## kind: "link" (green light), "vine", "pod" (a thrown seed).
static func line(parent: Node, k: String, from: Vector2, to: Vector2, t: float) -> void:
	var f := _make(parent, k, t, 40)
	f.a = from
	f.b = to

static func ring(parent: Node, at: Vector2, r: float, t: float, col: Color, heal := false) -> void:
	var f := _make(parent, "heal" if heal else "ring", t, -5)
	f.position = at
	f.radius = r
	f.color = col

## Bits that fly out and fall: speed in px/s, start height z.
static func burst(parent: Node, at: Vector2, colors: Array, n: int, speed := 140.0, z := 30.0) -> void:
	var f := _make(parent, "bits", 0.9, 40)
	f.position = at
	for i in Mobile.fewer(n):
		var an := randf() * TAU
		var sp := speed * (0.3 + randf())
		f.bits.append([Vector2.ZERO, z * randf(), Vector2(cos(an), sin(an) * 0.6) * sp, 70.0 + randf() * 150.0, colors[i % colors.size()], 2.0 + randf() * 1.6])

func _process(dt: float) -> void:
	life -= dt
	if life <= 0.0:
		queue_free()
		return
	for q in bits:
		if q[1] > 0.0 or q[3] > 0.0:
			q[0] += q[2] * dt
			q[1] = maxf(0.0, q[1] + q[3] * dt)
			q[3] -= 520.0 * dt
	queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var al := clampf(life * 3.0, 0.0, 1.0)
	match kind:
		"bits":
			for q in bits:
				_batch.draw_circle(q[0] - Vector2(0, q[1]), q[5], Color(q[4], al))
		"ring", "heal":
			var p := 1.0 - life / max_life
			var r := radius * (0.2 + p * 0.8 if kind == "heal" else 0.4 + p * 0.6)
			_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
			if kind == "heal":
				_batch.draw_circle(Vector2.ZERO, r, Color(color, (1.0 - p) * 0.18))
			_batch.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(color, 1.0 - p), 3.0 if kind == "heal" else 6.0 * (1.0 - p) + 1.0)
		"pod":
			var t := 1.0 - minf(1.0, life / max_life)
			var at := a.lerp(b, t) - Vector2(0, sin(t * PI) * 50.0)
			_batch.draw_circle(at, 6.5, INK)
			_batch.draw_circle(at, 4.5, Color("7fae4c"))
		"vine":
			_batch.draw_line(a, b, Color(INK, al), 6.0, true)
			_batch.draw_line(a, b, Color(Color("6f9a42"), al), 3.0, true)
		"link":
			var c := Vector2((a.x + b.x) / 2.0, minf(a.y, b.y) - 30.0)
			var pts := PackedVector2Array()
			for i in 13:
				var t := i / 12.0
				pts.append(a.lerp(c, t).lerp(c.lerp(b, t), t))
			_batch.draw_polyline(pts, Color(Color("a6e36a"), 0.45 * al), 9.0, true)
			_batch.draw_polyline(pts, Color(Color("ebffc8"), 0.95 * al), 2.6, true)
