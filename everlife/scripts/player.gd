class_name Player
extends CharacterBody2D
## Reusable player. Instance as many times as needed. Never looked up by path: it joins group "players".
## Input does NOT live here: any controller (keyboard, touch, network) calls request_move().

const BASE_SPEED := 150.0  # web: mv = 150 * MSPD()
const TILT := 0.78         # web: vertical speed is multiplied by TILT (top-down perspective)

@export var state: PlayerState = PlayerState.new()

var move_intent := Vector2.ZERO  # length 0..1
var facing := Vector2.RIGHT
var face_side := 1.0             # web: P.fs (+1 right / -1 left)
var walk := 0.0                  # web: P.walk phase
var moving_blend := 0.0          # web: P._mv

func _ready() -> void:
	add_to_group("players")

## Central action: apply a movement request (called by input controllers).
func request_move(dir: Vector2) -> void:
	move_intent = dir.limit_length(1.0)

func _physics_process(dt: float) -> void:
	var al := move_intent.length()
	if al > 0.12:
		facing = move_intent / al
		if absf(move_intent.x) > 0.2:
			face_side = 1.0 if move_intent.x > 0.0 else -1.0
	var mv := BASE_SPEED * state.move_speed_mult()
	velocity = Vector2(move_intent.x * mv, move_intent.y * mv * TILT)
	var before := global_position
	move_and_slide()
	var moved := global_position.distance_to(before)
	walk += dt * (12.0 if al > 0.12 else 0.0)
	moving_blend += ((1.0 if moved > 0.15 else 0.0) - moving_blend) * 0.15
	queue_redraw()

# ---- Look: ported from drawPlayer() in the web game (no armor/gear yet) ----
const INK := Color("2e2418")
const SK := Color("ecc9a0")
const HC := Color("5b3a24")
const TUNIC := Color("f3eee2")

func _poly(pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	draw_colored_polygon(p, fill)
	var closed := p.duplicate()
	closed.append(p[0])
	draw_polyline(closed, INK, 1.4, true)

func _draw() -> void:
	var f := face_side
	var s := sin(walk) * 5.0
	var t := Time.get_ticks_msec() / 1000.0
	var br := sin(t * 2.3)
	var iw := 1.0 - moving_blend
	var bob := absf(sin(walk)) * -2.5 * (0.4 + 0.6 * moving_blend)
	# shadow
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	draw_circle(Vector2.ZERO, 15, Color(INK, 0.22))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# legs
	for leg in [[-3.6, s], [3.6, -s]]:
		var a := Vector2(leg[0], -14)
		var b := Vector2(leg[0] + leg[1], -1)
		draw_line(a, b, INK, 6.5, true)
		draw_line(a, b, SK, 3.4, true)
	for fx in [-3.6 + s, 3.6 - s]:
		draw_set_transform(Vector2(fx + f * 1.4, 0), 0, Vector2(1, 2.2 / 3.9))
		draw_circle(Vector2.ZERO, 3.9, Color("3a2a1e"))
	draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	# back arm, shorts, tunic, neck
	var bx := -f * 8.5 + s * 0.5
	draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), INK, 6.4, true)
	draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), TUNIC, 3.6, true)
	draw_circle(Vector2(bx, -18.5), 2.6, SK)
	_poly([[-8.8,-16],[8.8,-16],[9.4,-9],[1.2,-9],[0,-11.5],[-1.2,-9],[-9.4,-9]], TUNIC)
	draw_line(Vector2(-8.6, -14), Vector2(8.6, -14), Color("9bb3c9"), 1.3)
	_poly([[-7.6,-13],[-7,-30],[-4.5,-34.5],[4.5,-34.5],[7,-30],[7.6,-13]], TUNIC)
	draw_rect(Rect2(-2.4, -38.5, 4.8, 4.5), SK)
	# head (mirrored by facing)
	draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(f * (1.0 + 0.025 * br * iw), 1.0 + 0.035 * br * iw))
	_ellipse(Vector2(0, -46), 9.6, 10.4, SK)
	_poly([[-10,-43],[-11,-50],[-8.5,-55.5],[-3,-58.5],[3.5,-58],[8.5,-54.5],[10.6,-49],[9.5,-48.4],[7.5,-51.6],[4,-50],[1.5,-52.2],[-1.5,-49.6],[-4.5,-48.6],[-5.6,-44],[-7.5,-39.5],[-10,-40]], HC)
	_ellipse(Vector2(-3.9, -44.5), 1.9, 2.7, SK)
	if fmod(t, 4.1) < 0.13:
		draw_line(Vector2(1.2, -45.4), Vector2(4, -45.4), INK, 1.4)
		draw_line(Vector2(5.4, -45.4), Vector2(8.2, -45.4), INK, 1.4)
	else:
		draw_circle(Vector2(2.6, -45.6), 1.5, INK)
		draw_circle(Vector2(6.8, -45.6), 1.5, INK)
	draw_line(Vector2(1.2, -48.6), Vector2(3.8, -49.1), HC, 1.5)
	draw_line(Vector2(5.6, -49.1), Vector2(8.2, -48.6), HC, 1.5)

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)
	draw_polyline(pts, INK, 2.0, true)
