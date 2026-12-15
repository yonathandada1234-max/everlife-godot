class_name Afflictions
extends Node2D
## What clings to a player after a blow (web P.chill, P.burn): frost slows the legs, fire keeps biting once
## a second. One child per player, made the first time it is needed.

const INK := Color("2e2418")

var chill := 0.0
var burn := 0.0
var burn_hit := 6.0   # web pBurnTick: 6 a second (7 from the returned Athronos)
var _tick := 0.0
var frozen := 0.0     # web P.frz: locked in a block of ice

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

static func is_frozen(p: Node) -> bool:
	for c in p.get_children():
		if c is Afflictions:
			return c.frozen > 0.0
	return false

func freeze_solid(seconds: float) -> void:
	frozen = maxf(frozen, seconds)
	queue_redraw()

func freeze_legs(seconds: float) -> void:
	chill = maxf(chill, seconds)

func ignite(seconds: float) -> void:
	burn = maxf(burn, seconds)
	if _tick <= 0.0:
		_tick = 0.5

func clear() -> void:
	chill = 0.0
	burn = 0.0
	frozen = 0.0
	queue_redraw()

func _physics_process(dt: float) -> void:
	var p := get_parent()
	if DialogBox.is_open or (chill <= 0.0 and burn <= 0.0 and frozen <= 0.0):
		return
	if frozen > 0.0:
		frozen -= dt
		if frozen <= 0.0:
			_shatter()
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

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var p := get_parent()
	if p.state.hp <= 0:
		return
	var now := Time.get_ticks_msec()
	var t := now / 1000.0
	if frozen > 0.0:
		_draw_ice()
	if chill > 0.0:
		var a := minf(1.0, chill)
		_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 20, 7), Color(160 / 255.0, 215 / 255.0, 240 / 255.0, 0.28 * a))
		var col := Color(Color("dff4fb"), a)
		for k in 4:
			var an := t * 1.5 + k * 1.57
			var at := Vector2(cos(an) * 16.0, -22.0 + sin(an * 1.3) * 16.0)
			_batch.draw_line(at - Vector2(3, 0), at + Vector2(3, 0), col, 1.6)
			_batch.draw_line(at - Vector2(0, 3), at + Vector2(0, 3), col, 1.6)
	if burn > 0.0:
		var al := minf(1.0, burn * 1.5)
		for f in [[-6.0, -18.0, 7.0], [5.0, -28.0, 8.0], [-1.0, -38.0, 6.0]]:
			var fl := sin(now / 70.0 + f[0]) * 1.5
			var at := Vector2(f[0], f[1])
			var r: float = f[2]
			_drop(at, r * 1.9 + fl, r, r * 0.55, Color(240 / 255.0, 120 / 255.0, 40 / 255.0, 0.85 * al))
			_drop(at, r * 1.1 + fl * 0.5, r * 0.5, r * 0.3, Color(1.0, 215 / 255.0, 100 / 255.0, 0.95 * al))
		_batch.draw_circle(Vector2(0, -86), 7.5, Color(INK, al))
		_drop(Vector2(0, -86), 5.0, 3.0, 4.0, Color(Color("ff9a3c"), al))

## Web iceBreak().
func _shatter() -> void:
	var p := get_parent()
	Snd.play("icebrk", p.global_position)
	SpellFx.burst(p.get_parent(), p.global_position, [Color.WHITE, Color("cdeef9"), Color("9fd6ea")], 26, 190.0, 40.0)

## Web drawIce().
func _draw_ice() -> void:
	var k := frozen
	var a := minf(0.94, (3.0 - k) * 6.0 + 0.2)
	var block := PackedVector2Array([Vector2(-22, 4), Vector2(-27, -28), Vector2(-15, -64), Vector2(4, -72), Vector2(21, -58), Vector2(27, -22), Vector2(21, 6), Vector2(0, 11)])
	_batch.draw_colored_polygon(block, Color(170 / 255.0, 222 / 255.0, 242 / 255.0, 0.58 * a))
	block.append(block[0])
	_batch.draw_polyline(block, Color(INK, a), 2.4)
	_batch.draw_colored_polygon(PackedVector2Array([Vector2(-17, -50), Vector2(-10, -62), Vector2(-6, -20), Vector2(-13, -14)]), Color(1, 1, 1, 0.55 * a))
	var shine := Color(1, 1, 1, 0.85 * a)
	_batch.draw_line(Vector2(11, -58), Vector2(19, -30), shine, 1.6)
	_batch.draw_line(Vector2(-20, -6), Vector2(-8, 2), shine, 1.6)
	if k < 1.3:   # cracks and drips before it breaks
		var c := (1.3 - k) / 1.3
		var dark := Color(INK, 0.65 * a)
		_batch.draw_polyline(PackedVector2Array([Vector2(-4, -70), Vector2(-9 + c * 4, -44), Vector2(2, -30), Vector2(-3, -30 + c * 24)]), dark, 1.4)
		_batch.draw_polyline(PackedVector2Array([Vector2(16, -52), Vector2(7, -40 + c * 12), Vector2(12, -28)]), dark, 1.4)
		for i in 3:
			var ph := fmod(Time.get_ticks_msec() / 600.0 + i / 3.0, 1.0)
			_batch.draw_circle(Vector2(-14 + i * 14, 8 + ph * 6), 1.6, Color(160 / 255.0, 215 / 255.0, 240 / 255.0, 0.8 * a))

func _drop(at: Vector2, up: float, w: float, down: float, col: Color) -> void:
	var tip := at + Vector2(0, -up)
	var low := at + Vector2(0, down)
	var pts := ReaperArt.quad(tip, at + Vector2(w, -w * 0.4), low, 7)
	pts.append_array(ReaperArt.quad(low, at + Vector2(-w, -w * 0.4), tip, 7).slice(1, 7))
	_batch.draw_colored_polygon(pts, col)
