class_name StuckArrows
extends Node2D
## Arrows that flew their whole range drop, stand in the ground for a few seconds and fade (data/hit_fx.json,
## not in the web game). One node with a fixed pool; it repaints only while an arrow is falling or fading.

const INK := Color("2e2418")
const TILT := 0.78
static var _me: StuckArrows

var _pos := PackedVector2Array()    # where the point goes into the ground
var _dir := PackedVector2Array()    # which way it was flying, on screen
var _tip := PackedColorArray()
var _age := PackedFloat32Array()    # seconds since it began to fall (< 0: free)
var _next := 0
var _live := 0
var _fall := 0.18
var _stay := 4.0
var _fade := 0.7

func _ready() -> void:
	_me = self
	var d: Dictionary = HitSplash.data()["stuck_arrows"]
	_fall = d["fall"]
	_stay = d["stay"]
	_fade = d["fade"]
	var n := Mobile.fewer(int(d["max"]))
	_pos.resize(n)
	_dir.resize(n)
	_tip.resize(n)
	_age.resize(n)
	_age.fill(-1.0)

func _exit_tree() -> void:
	if _me == self:
		_me = null

## An arrow ran out above this ground point. Nothing stands in water or inside a wall.
static func drop(from: Node2D, at: Vector2, vel: Vector2, tip: Color) -> void:
	if _me == null:
		return
	var dir := Vector2(vel.x, vel.y).normalized()
	var ground := at + dir * 16.0
	if AbilityWorld.blocked(from, ground):
		return
	var k := _me._next
	_me._next = (k + 1) % _me._pos.size()
	if _me._age[k] < 0.0:
		_me._live += 1
	_me._pos[k] = ground
	_me._dir[k] = dir
	_me._tip[k] = tip
	_me._age[k] = 0.0

func _process(dt: float) -> void:
	if _live <= 0:
		return
	var repaint := false
	for k in _age.size():
		var was := _age[k]
		if was < 0.0:
			continue
		var now := was + dt
		_age[k] = now
		if now >= _fall + _stay + _fade:
			_age[k] = -1.0
			_live -= 1
			repaint = true
		elif was < _fall or now > _fall + _stay:
			repaint = true
	if repaint:
		queue_redraw()

func _draw() -> void:
	var b := DrawBatch.new(self)
	for k in _age.size():
		var age := _age[k]
		if age < 0.0:
			continue
		var at := _pos[k]
		var d := _dir[k]
		var u := clampf(age / _fall, 0.0, 1.0)
		var al := clampf((_fall + _stay + _fade - age) / _fade, 0.0, 1.0)
		# standing: the point is in the earth, the shaft leans back the way it came
		var stuck := Vector2(-d.x * 14.0, -16.0 - d.y * 4.0)
		if u < 1.0:   # still falling: from level flight down into the ground
			var mid := at - d * 16.0 * (1.0 - u) + Vector2(0, -20.0 * (1.0 - u * u))
			var back := (-d * 24.0).lerp(stuck, u)
			_shaft(b, mid, mid + back, _tip[k], true, al)
		else:
			b.draw_colored_polygon(SkelArt.ell_pts(at.x, at.y, 6.0, 2.6), Color(INK, 0.3 * al))
			_shaft(b, at, at + stuck, _tip[k], false, al)
	b.flush()

static func _shaft(b: DrawBatch, head: Vector2, tail: Vector2, tip: Color, show_tip: bool, al: float) -> void:
	var along := (head - tail).normalized()
	var side := along.orthogonal() * 4.0
	b.draw_line(tail, head, Color(INK, al), 4.0)
	b.draw_line(tail, head, Color(Color("d9c9a0"), al), 2.0)
	if show_tip:
		b.draw_colored_polygon(PackedVector2Array([head + side, head + along * 8.0, head - side]), Color(tip, al))
	b.draw_line(tail, tail - along * 4.0 + side, Color(Color("c4553d"), al), 2.4)
	b.draw_line(tail, tail - along * 4.0 - side, Color(Color("c4553d"), al), 2.4)
