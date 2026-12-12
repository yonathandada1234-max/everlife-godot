class_name GhostArt
extends RefCounted
## The dark ghosts' look (web drawGhost): a tall ragged cloak and a carved mask.

const TILT := 0.78
const INK := Color("2e2418")
const COLS := {
	"frost": {"b": Color("1c2433"), "r": Color("7fcff0"), "e": Color("9fe3ff")},
	"fire": {"b": Color("2a1716"), "r": Color("e07040"), "e": Color("ffa04a")},
	"sup": {"b": Color("1b261f"), "r": Color("7fdc92"), "e": Color("b4ffbc")},
}

static func _P(a: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q in a:
		p.append(Vector2(q[0], q[1]))
	return p

## `g` is the ghost: kind, hp, max_hp, dead, st, t, fs, fl, buffed, anim_t().
static func draw(ci: CanvasItem, g: Node) -> void:
	var C: Dictionary = COLS[g.kind]
	var t: float = g.anim_t()
	var sup: bool = g.kind == "sup"
	var sc := 0.9 if sup else 1.0
	var al := 1.0
	var rise := 0.0
	if g.hp <= 0:
		var k: float = minf(1.0, (60.0 - g.dead) / 1.2)
		if k >= 1.0:
			return
		al = 1.0 - k
		rise = k * 30.0
	var bob := sin(t * 2.2) * 4.0
	var h := 14.0 + bob + rise
	var f: float = g.fs
	var st: String = g.st
	var body: Color = Color("eee6ff") if g.fl > 0.0 else C["b"]
	var ink := Color(INK, al)
	body.a = al
	ci.draw_colored_polygon(SkelArt.ell_pts(0, 0, 15.0 * sc - bob * 0.3, 5), Color(0, 0, 0, al * 0.55))
	if g.buffed and g.hp > 0:
		var ring := SkelArt.ell_pts(0, 0, 24, 24 * TILT * 0.6, 24)
		ring.append(ring[0])
		ci.draw_polyline(ring, Color(168 / 255.0, 1.0, 176 / 255.0, 0.35 + sin(t * 5.0) * 0.15), 2.0)
	var T := Transform2D(0.0, Vector2(sc, sc), 0.0, Vector2(0, -h * sc))
	ci.draw_set_transform_matrix(T)
	# arm positions
	var back := Vector2(-f * 20.0, -2)
	var front := Vector2(f * 20.0, -2)
	if g.kind == "frost":
		if st == "wind":
			front = Vector2(-f * 6.0, -62)
			back = Vector2(-f * 24.0, -40)
		elif st == "swing":
			var p := maxf(0.0, 1.0 - g.t / 0.14)
			front = Vector2(f * (14.0 + p * 16.0), -54.0 + p * 48.0)
			back.x = -f * 16.0
		else:
			front.y = -2.0 + sin(t * 1.7) * 2.0
			back.y = -2.0 + sin(t * 1.7 + 1.0) * 2.0
	elif g.kind == "fire" and st == "aim":
		front = Vector2(f * 18.0, -36)
	else:
		front.y = -2.0 + sin(t * 1.5) * 2.0
		back.y = -2.0 + sin(t * 1.5 + 1.2) * 2.0
	_arm(ci, -f, back, ink, body)
	if g.kind == "frost":
		_claws(ci, back, -f, Color(C["r"], al))
	# tall thin cloak with a ragged hem
	var w := func(k: float) -> float: return sin(t * 4.0 + k * 1.7) * 3.0
	var cloak := ReaperArt.quad(Vector2(-10, -70), Vector2(-24, -40), Vector2(-18, -6))
	cloak.append_array(_P([[-14 + w.call(0.0), 10], [-8, 0], [-3 + w.call(1.0), 14], [2, 0], [8 + w.call(2.0), 12], [12, -2], [18 + w.call(3.0), 8]]))
	cloak.append_array(ReaperArt.quad(Vector2(18 + w.call(3.0), 8), Vector2(22, -40), Vector2(10, -70)).slice(1))
	cloak.append_array(ReaperArt.quad(Vector2(10, -70), Vector2(0, -80), Vector2(-10, -70)).slice(1, -1))
	ReaperArt.shape(ci, cloak, body, ink, 3.0)
	var rim := cloak.duplicate()
	rim.append(rim[0])
	ci.draw_polyline(rim, Color(C["r"], al * 0.55), 1.3)
	var fold := ReaperArt.quad(Vector2(-9, -66), Vector2(-19, -40), Vector2(-14, -8), 6)
	fold.append_array(ReaperArt.quad(Vector2(-14, -8), Vector2(-9, -36), Vector2(-4, -68), 6).slice(1))
	ReaperArt.shape(ci, fold, Color(1, 1, 1, 0.06 * al), Color.WHITE, 0.0)
	# carved mask
	ci.draw_set_transform_matrix(T * Transform2D(0.0, Vector2(f * 1.5, -60)))
	var mask := ReaperArt.quad(Vector2(-9, -10), Vector2(0, -16), Vector2(9, -10))
	mask.append_array(ReaperArt.quad(Vector2(9, -10), Vector2(11, 4), Vector2(0, 12)).slice(1))
	mask.append_array(ReaperArt.quad(Vector2(0, 12), Vector2(-11, 4), Vector2(-9, -10)).slice(1, -1))
	var face: Color = Color.WHITE if g.fl > 0.0 else (Color("cfe6ef") if g.kind == "frost" else (Color("3a2420") if g.kind == "fire" else Color("d9d3bd")))
	ReaperArt.shape(ci, mask, Color(face, al), ink, 2.0)
	var eg := minf(1.0, (1.0 if g.buffed else 0.85) + sin(t * 3.0) * 0.12)
	var dark := Color(Color("07050a"), al)
	ci.draw_colored_polygon(_P([[-6, -4], [-2, -2], [-6, 0]]), dark)
	ci.draw_colored_polygon(_P([[6, -4], [2, -2], [6, 0]]), dark)
	for s in [-1.0, 1.0]:
		ci.draw_circle(Vector2(s * 4.6, -2.2), 3.4, Color(C["e"], al * eg * 0.3))
		ci.draw_colored_polygon(SkelArt.ell_pts(s * 4.6, -2.2, 1.3, 0.9, 8), Color(C["e"], al * eg))
	ci.draw_line(Vector2(-3, 6), Vector2(3, 6), ink, 1.2)
	if g.kind == "frost":
		ci.draw_multiline(_P([[-4, -12], [-2, -6], [5, -10], [3, -5]]), Color(Color("7fb8d0"), al), 1.0)
		for x in [-8.0, -3.0, 3.0, 8.0]:
			ReaperArt.shape(ci, _P([[x - 2, -12], [x, -20 - absf(x) * 0.3], [x + 2, -12]]), Color(C["r"], al), ink, 1.0)
	if g.kind == "fire":
		var crack := Color(Color("ff8a3c"), al * (0.8 + sin(t * 6.0) * 0.2))
		ci.draw_polyline(_P([[-2, -14], [1, -6], [-1, 2], [2, 10]]), crack, 1.4)
		ci.draw_line(Vector2(6, -8), Vector2(4, -2), crack, 1.4)
	if sup:
		ci.draw_colored_polygon(SkelArt.ell_pts(0, -9, 2, 2.6, 8), dark)
		ci.draw_colored_polygon(SkelArt.ell_pts(0, -9, 1.3, 1.8, 8), Color(C["e"], al))
	ci.draw_set_transform_matrix(T)
	_arm(ci, f, front, ink, body)
	if g.kind == "frost":
		_claws(ci, front, f, Color(C["r"], al))
	elif g.kind == "fire":
		var k: float = maxf(0.25, 1.0 - g.t / 0.65) if st == "aim" else 0.35
		var r := 2.5 + k * 4.0
		var at := front + Vector2(f * 2.0, -2)
		ci.draw_circle(at, r * 2.2, Color(1.0, 122 / 255.0, 44 / 255.0, 0.25 * al))
		ci.draw_circle(at, r, Color(Color("ff9a3c"), al))
		ci.draw_circle(at, r * 0.4, Color(Color("fff1c2"), al))
	else:
		for i in 5:
			var an := i / 5.0 * 6.283 + t * 0.9
			ci.draw_circle(Vector2(cos(an) * 22.0, -40.0 + sin(an) * 8.0), 1.6, Color(C["e"], al * (0.6 + sin(t * 3.0 + i) * 0.3)))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	if g.hp > 0 and g.hp < g.max_hp:
		var y := -h * sc - 98.0
		ci.draw_rect(Rect2(-18, y, 36, 8), INK)
		ci.draw_rect(Rect2(-16, y + 2, 32, 4), Color("3d2a52"))
		ci.draw_rect(Rect2(-16, y + 2, 32.0 * g.hp / g.max_hp, 4), Color("b07cff"))

static func _arm(ci: CanvasItem, side: float, hand: Vector2, ink: Color, body: Color) -> void:
	var mid := Vector2(side * 24.0 + (hand.x - side * 20.0) * 0.3, -28.0 + (hand.y + 2.0) * 0.3)
	var p := ReaperArt.quad(Vector2(side * 12.0, -48), mid, hand)
	ci.draw_polyline(p, ink, 5.0)
	ci.draw_polyline(p, body, 2.8)

static func _claws(ci: CanvasItem, hand: Vector2, dir: float, col: Color) -> void:
	for k in [-1.0, 0.0, 1.0]:
		ci.draw_line(hand, hand + Vector2(dir * 2.0 + k * 3.0, 8), col, 1.8)
