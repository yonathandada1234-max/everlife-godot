class_name FloatingObject
extends Node2D
## A stone, branch or lump of charcoal held or thrown by Telekinesis (web fwUpdFloat, fwDrawObj).
## A stone goes back to being a stone; a branch or charcoal that hits something breaks apart.

const TILT := 0.78
const INK := Color("2e2418")

var feid: FeidPowers
var kind := "stone"       # "stone", "branch" or "coal"
var stone: PushStone = null
var st := "rise"     # rise, orbit, fly
var z := 0.0
var _t := 0.0
var _delay := 0.0
var _target: Node = null
var _last_target := Vector2.ZERO
var _rot := randf() * 6.0
var _ph := randf() * 6.0

func sparks(n: int) -> void:
	SpellFx.burst(feid.caster.world(), position, FeidPassives.COLORS, n, 100.0, 30.0)

func throw_at(o: Node, delay: float) -> void:
	st = "fly"
	_target = o
	_delay = delay
	_last_target = o.global_position

## Put it back on the ground at (or near) a point.
func drop(at: Vector2) -> void:
	var p := at
	if AbilityWorld.blocked(feid.player, p):
		p = AbilityWorld.free_near(feid.player, at, 20.0)
	if kind == "stone":
		stone.put(p)
	else:
		DropItem.spawn(feid.player.get_parent(), p, kind, feid.player)   # web np: step away before picking it up
	queue_free()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	_rot += dt * (9.0 if st == "fly" else 1.2)
	queue_redraw()
	if st == "fly":
		_fly(dt)
		return
	# orbit beside the player
	var list := feid.held()
	var k := list.find(self)
	var an := Time.get_ticks_msec() / 1000.0 * 1.5 + k * TAU / maxi(1, list.size())
	var goal := feid.player.global_position + Vector2(cos(an) * 40.0, sin(an) * 16.0)
	if st == "rise":
		_t += dt
		z = 46.0 * minf(1.0, _t / 0.4)
		if _t >= 0.4:
			st = "orbit"
	else:
		z = 46.0 + sin(Time.get_ticks_msec() / 1000.0 * 2.2 + _ph) * 5.0
	position = position.lerp(goal, minf(1.0, dt * (4.0 if st == "rise" else 7.0)))

func _fly(dt: float) -> void:
	if _delay > 0.0:
		_delay -= dt
		return
	var o := _target if is_instance_valid(_target) and _target.hp > 0 else null
	if o == null:
		var bd := 220.0
		for q in feid.foes():
			var d := AbilityWorld.dist(q.global_position, position)
			if d < bd:
				bd = d
				o = q
		_target = o
	if o:
		_last_target = o.global_position
	var v := Vector2(_last_target.x - position.x, (_last_target.y - position.y) / TILT)
	var d := v.length()
	var step := FeidPowers.num("tk", "spd") * dt
	z += (18.0 - z) * minf(1.0, dt * 6.0)
	if d > maxf(step, 30.0 if o and o.is_big() else 20.0):
		var u := v / d
		position += Vector2(u.x * step, u.y * step * TILT)
		return
	if o:
		var dmg: Dictionary = GameData.of("abilities")["feid"]["tk"]["dmg"]
		var dm: float = dmg[kind] * (1.0 + FeidPowers.num("tk", "impR") * feid.rk("f_tk", "imp")) * feid.mag(FeidPowers.num("tk", "mag")) * feid.passives.empower()
		feid.hit(o, dm, v / d if d > 0.0 else Vector2.RIGHT)
		Snd.play("rock", o.global_position)
		SpellFx.burst(feid.caster.world(), o.global_position, FeidPassives.COLORS, 10, 120.0, 20.0)
	feid.floating.erase(self)
	if kind == "stone" or o == null:
		drop(_last_target)
		return
	SpellFx.burst(feid.caster.world(), _last_target, [Color("2a2420" if kind == "coal" else "8a6a44")], 10, 120.0, 20.0)
	queue_free()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.4))
	_batch.draw_circle(Vector2.ZERO, 10.0, Color(INK, 0.25))
	_batch.draw_set_transform(Vector2(0, -z))
	_batch.draw_circle(Vector2.ZERO, 22.0, Color(170 / 255.0, 140 / 255.0, 1.0, 0.25))
	_batch.draw_set_transform(Vector2(0, -z), _rot * 0.3)
	if kind == "branch":
		for seg in [[Vector2(-16, 6), Vector2(16, -6)], [Vector2(2, 0), Vector2(8, -12)]]:
			_batch.draw_line(seg[0], seg[1], INK, 7.0, true)
			_batch.draw_line(seg[0], seg[1], Color("8a6a44"), 4.0, true)
		return
	if kind == "coal":
		var lump := PackedVector2Array([Vector2(-9, -5), Vector2(-2, -9), Vector2(8, -6), Vector2(10, 3), Vector2(2, 8), Vector2(-8, 5)])
		_batch.draw_colored_polygon(lump, Color("2e2824"))
		lump.append(lump[0])
		_batch.draw_polyline(lump, INK, 3.0, true)
		_batch.draw_circle(Vector2(2, 0), 2.0, Color(0.94, 0.54, 0.21, 0.6))
		return
	var pts := PackedVector2Array()
	for i in 8:
		var a := i / 8.0 * TAU
		var r := 11.0 + sin(i * 2.1) * 2.0
		pts.append(Vector2(cos(a) * r, sin(a) * r * 0.85))
	_batch.draw_colored_polygon(pts, Color("9a968a"))
	pts.append(pts[0])
	_batch.draw_polyline(pts, INK, 3.0, true)
	_batch.draw_circle(Vector2(-3, -4), 3.5, Color("bdb9ad"))
