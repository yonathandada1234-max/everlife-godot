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
var weight := 1          # 2 = a heavy stone (Titan's Grip)
var wear := 0            # Orbital Defense: blows a branch / charcoal still survives (stones: 0 = unbreakable)
var _hit_done: Array = []   # enemies already struck in this throw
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
	_hit_done = []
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
	_hold(dt)

## Its throw damage before the bounce factors.
func _damage(tk: Dictionary) -> float:
	var dmg: Dictionary = GameData.of("abilities")["feid"]["tk"]["dmg"]
	var base: float = tk["heavy"] if weight == 2 else dmg[kind]
	return base * float(tk["dmg"]) * FeidStats.mag(feid.caster.state(), FeidPowers.num("tk", "mag")) * feid.passives.ability_power()

## Carried beside the player, or circling and guarding (Orbital Defense).
func _hold(dt: float) -> void:
	var tk := FeidStats.tk(feid.caster.state())
	var ring: float = tk["orbit_r"]
	var list := feid.held()
	var k := list.find(self)
	var an := Time.get_ticks_msec() / 1000.0 * (2.6 if ring > 0.0 else 1.5) + k * TAU / maxi(1, list.size())
	var off := Vector2(cos(an) * ring, sin(an) * ring * TILT) if ring > 0.0 else Vector2(cos(an) * 40.0, sin(an) * 16.0)
	var goal := feid.player.global_position + off
	if st == "rise":
		_t += dt
		z = 46.0 * minf(1.0, _t / 0.4)
		if _t >= 0.4:
			st = "orbit"
	else:
		z = (26.0 if ring > 0.0 else 46.0) + sin(Time.get_ticks_msec() / 1000.0 * 2.2 + _ph) * 5.0
	position = goal if ring > 0.0 and st == "orbit" else position.lerp(goal, minf(1.0, dt * (4.0 if st == "rise" else 7.0)))
	if ring > 0.0 and st == "orbit":
		_guard(tk)

func _guard(tk: Dictionary) -> void:
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, position) > (38.0 if o.is_big() else 24.0):
			continue
		var key: int = o.get_instance_id()
		if feid.clock < float(feid.orbit_hits.get(key, 0.0)):
			continue
		feid.orbit_hits[key] = feid.clock + FeidPowers.num("tk", "hit_gap")
		feid.hit(o, _damage(tk) * float(tk["contact"]), AbilityWorld.toward(feid.player.global_position, o.global_position), 120.0)
		sparks(5)
		if _wear_out():
			return
	for a in get_tree().get_nodes_in_group("arrows"):
		if not a.is_queued_for_deletion() and AbilityWorld.dist(a.position + Vector2(0, 20), position) < 20.0:
			a.remove_from_group("arrows")
			a.queue_free()
			sparks(6)
			if _wear_out():
				return

## A branch or lump of charcoal crumbles after a few blows.
func _wear_out() -> bool:
	if wear <= 0:
		return false
	wear -= 1
	if wear > 0:
		return false
	SpellFx.burst(feid.caster.world(), position, [Color("2a2420" if kind == "coal" else "8a6a44")], 10, 120.0, 30.0)
	feid.floating.erase(self)
	queue_free()
	return true

func _fly(dt: float) -> void:
	if _delay > 0.0:
		_delay -= dt
		return
	var tk := FeidStats.tk(feid.caster.state())
	var o := _target if is_instance_valid(_target) and _target.hp > 0 else null
	if o == null:
		o = _next(220.0)
		_target = o
	if o:
		_last_target = o.global_position
	var v := Vector2(_last_target.x - position.x, (_last_target.y - position.y) / TILT)
	var d := v.length()
	var step := float(tk["speed"]) * dt
	z += (18.0 - z) * minf(1.0, dt * 6.0)
	if d > maxf(step, 30.0 if o and o.is_big() else 20.0):
		var u := v / d
		position += Vector2(u.x * step, u.y * step * TILT)
		return
	if o:
		var full := _damage(tk)
		var dm := full * float(tk["first"] if _hit_done.is_empty() else tk["bounce"])
		feid.hit(o, dm, v / d if d > 0.0 else Vector2.RIGHT)
		_hit_done.append(o)
		if weight == 2:
			for q in feid.foes():
				if q != o and AbilityWorld.dist(q.global_position, o.global_position) <= float(tk["splash_r"]):
					feid.hit(q, dm * float(tk["splash"]), AbilityWorld.toward(o.global_position, q.global_position))
			SpellFx.ring(feid.caster.world(), o.global_position, tk["splash_r"], 0.25, Color("aa96ff"))
		Snd.play("rock", o.global_position)
		SpellFx.burst(feid.caster.world(), o.global_position, FeidPassives.COLORS, 10, 120.0, 20.0)
		if _hit_done.size() < int(tk["targets"]):   # Ricochet
			var q := _next(float(tk["bounce_r"]))
			if q:
				_target = q
				return
	feid.floating.erase(self)
	if kind == "stone" or o == null:
		drop(_last_target)
		return
	SpellFx.burst(feid.caster.world(), _last_target, [Color("2a2420" if kind == "coal" else "8a6a44")], 10, 120.0, 20.0)
	queue_free()

## The closest enemy this throw has not struck yet.
func _next(limit: float) -> Node:
	return feid.nearest(feid.foes().filter(func(q): return not q in _hit_done), position, limit)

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
	var big := Vector2.ONE * (1.6 if weight == 2 else 1.0)
	_batch.draw_set_transform(Vector2(0, -z), _rot * 0.3, big)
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
