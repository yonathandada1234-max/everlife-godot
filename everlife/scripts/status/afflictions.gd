class_name Afflictions
extends Node2D
## What clings to a player after a blow (web P.chill, P.burn): frost slows the legs, fire keeps biting once
## a second. One child per player, made the first time it is needed.

const INK := Color("2e2418")

var chill := 0.0
var burn := 0.0
var burn_hit := 6.0   # web pBurnTick: 6 a second (7 from the returned Athronos)
var _tick := 0.0

static func of(p: Node) -> Afflictions:
	for c in p.get_children():
		if c is Afflictions:
			return c
	var a := Afflictions.new()
	p.add_child(a)
	return a

static func speed_mult(p: Node) -> float:
	for c in p.get_children():
		if c is Afflictions:
			return 0.55 if c.chill > 0.0 else 1.0
	return 1.0

func freeze_legs(seconds: float) -> void:
	chill = maxf(chill, seconds)

func ignite(seconds: float) -> void:
	burn = maxf(burn, seconds)
	if _tick <= 0.0:
		_tick = 0.5

func clear() -> void:
	chill = 0.0
	burn = 0.0
	queue_redraw()

func _physics_process(dt: float) -> void:
	var p := get_parent()
	if DialogBox.is_open or (chill <= 0.0 and burn <= 0.0):
		return
	chill -= dt
	if burn > 0.0:
		if p.state.hp <= 0:
			burn = 0.0
		else:
			burn -= dt
			_tick -= dt
			if _tick <= 0.0:
				_tick = 1.0
				p.state.hp = maxf(0.0, p.state.hp - burn_hit)
				p.flash = 0.25
				if p.state.hp <= 0:
					p.dead_t = 0.0
					p.atk = 0.0
	queue_redraw()

func _draw() -> void:
	var p := get_parent()
	if p.state.hp <= 0:
		return
	var now := Time.get_ticks_msec()
	var t := now / 1000.0
	if chill > 0.0:
		var a := minf(1.0, chill)
		draw_colored_polygon(SkelArt.ell_pts(0, 0, 20, 7), Color(160 / 255.0, 215 / 255.0, 240 / 255.0, 0.28 * a))
		var col := Color(Color("dff4fb"), a)
		for k in 4:
			var an := t * 1.5 + k * 1.57
			var at := Vector2(cos(an) * 16.0, -22.0 + sin(an * 1.3) * 16.0)
			draw_line(at - Vector2(3, 0), at + Vector2(3, 0), col, 1.6)
			draw_line(at - Vector2(0, 3), at + Vector2(0, 3), col, 1.6)
	if burn > 0.0:
		var al := minf(1.0, burn * 1.5)
		for f in [[-6.0, -18.0, 7.0], [5.0, -28.0, 8.0], [-1.0, -38.0, 6.0]]:
			var fl := sin(now / 70.0 + f[0]) * 1.5
			var at := Vector2(f[0], f[1])
			var r: float = f[2]
			_drop(at, r * 1.9 + fl, r, r * 0.55, Color(240 / 255.0, 120 / 255.0, 40 / 255.0, 0.85 * al))
			_drop(at, r * 1.1 + fl * 0.5, r * 0.5, r * 0.3, Color(1.0, 215 / 255.0, 100 / 255.0, 0.95 * al))
		draw_circle(Vector2(0, -86), 7.5, Color(INK, al))
		_drop(Vector2(0, -86), 5.0, 3.0, 4.0, Color(Color("ff9a3c"), al))

func _drop(at: Vector2, up: float, w: float, down: float, col: Color) -> void:
	var tip := at + Vector2(0, -up)
	var low := at + Vector2(0, down)
	var pts := ReaperArt.quad(tip, at + Vector2(w, -w * 0.4), low, 7)
	pts.append_array(ReaperArt.quad(low, at + Vector2(-w, -w * 0.4), tip, 7).slice(1, 7))
	draw_colored_polygon(pts, col)
