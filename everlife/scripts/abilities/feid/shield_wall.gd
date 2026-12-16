class_name ShieldWall
extends Node2D
## Feid Shield: a wall in front of the player with its own durability (web fwCastShield, fwUpdShield).

const TILT := 0.78

var feid: FeidPowers
var on := false
var dir := Vector2.RIGHT
var hp := 0.0
var max_hp := 0.0
# shares of a full wall and of a full hold: kept between raises, so lowering and raising never refills them
var _left := 1.0
var _time := 1.0
var _st: Dictionary = {}
var _got := 0.0          # Energy Conversion: Mana returned in the current second
var _got_at := 0.0
var _hit_t := 0.0
var _fade := 0.0

func _ready() -> void:
	add_to_group("domes")

func arc() -> float:
	return _st["arc"]

func radius() -> float:
	return _st["radius"]

func raise() -> bool:
	if on:
		return false
	var st := FeidStats.shield(feid.caster.state())
	if _left < 0.15 or _time < 0.15:
		feid.caster.info("f_shield")["nope"] = 0.35
		return false
	if not feid.caster.has_mana(st["open"]):
		feid.caster.info("f_shield")["nope"] = 0.35
		feid.caster.fail()
		return false
	feid.caster.spend(st["open"])
	_st = st
	on = true
	max_hp = st["hp"]
	hp = _left * max_hp
	_hit_t = 0.0
	_fade = 0.0
	var aim: Dictionary = feid.caster.aim
	dir = aim["dir"] if aim["on"] and aim["id"] == "f_shield" and aim["moved"] else feid.player.facing
	Snd.play("ward")
	var s := feid.caster.info("f_shield")
	s["t"] = _time * float(st["dur"])
	s["dur"] = st["dur"]
	SpellFx.burst(feid.caster.world(), feid.player.global_position + Vector2(dir.x * 40.0, dir.y * 30.0), FeidPassives.COLORS, 10, 100.0, 30.0)
	return true

func lower() -> void:
	if not on:
		return
	_left = clampf(hp / max_hp, 0.0, 1.0)
	_time = clampf(float(feid.caster.info("f_shield")["t"]) / float(_st["dur"]), 0.0, 1.0)
	on = false
	_fade = 0.3
	feid.caster.info("f_shield")["t"] = 0.0

func _break() -> void:
	var at := feid.player.global_position + Vector2(dir.x * radius(), dir.y * radius() * TILT)
	lower()
	_fade = 0.0
	Snd.play("shatter", at)
	SpellFx.burst(feid.caster.world(), at, FeidPassives.COLORS, 18, 180.0, 40.0)

## Returns how much of a blow gets through after the wall takes it (0 = all stopped).
func take(dmg: float) -> float:
	_convert(minf(hp, dmg))
	hp -= dmg
	_hit_t = 0.18
	feid.caster.ability_xp(dmg * 0.2)
	if hp >= 0.0:
		return 0.0
	var over := -hp / dmg
	_break()
	return minf(1.0, over)

## Energy Conversion: part of what the wall stops returns as Mana, up to a limit each second.
func _convert(stopped: float) -> void:
	if float(_st["convert"]) <= 0.0:
		return
	var now := FeidPassives.now_s()
	if now - _got_at >= 1.0:
		_got_at = now
		_got = 0.0
	var n := minf(stopped * float(_st["convert"]), float(_st["convert_cap"]) - _got)
	if n > 0.0:
		_got += n
		feid.caster.gain(n)

## Feid Fortress also shelters allies inside. Returns the share of the blow that gets through.
func shelter(a: Node2D, dmg: float) -> float:
	if not on or not _st["dome"] or AbilityWorld.dist(a.global_position, feid.player.global_position) > radius():
		return 1.0
	return take(dmg)

## A blow travelling along `from_dir`: only the side the wall faces is covered.
func block(from_dir: Vector2, dmg: float) -> float:
	if not on or from_dir.length() < 0.01:
		return 1.0
	if absf((-from_dir).angle_to(dir)) > arc():
		return 1.0
	return take(maxf(1.0, dmg))

## Distance from the player if a point is inside the covered arc, else 0.
func _in_arc(p: Vector2, pad: float) -> float:
	var me := feid.player.global_position
	var v := Vector2(p.x - me.x, (p.y - me.y) / TILT)
	var d := v.length()
	if d > radius() + pad or d < 4.0:
		return 0.0
	if _st["dome"]:
		return d
	return d if absf(v.angle_to(dir)) < arc() else 0.0

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if _fade > 0.0:
		_fade -= dt
	_hit_t -= dt
	if on or _fade > -0.1:   # one last repaint after the fade clears it
		queue_redraw()
	if not on:
		var back := float(GameData.of("abilities")["mana"]["shield_regen"]) * dt
		_left = minf(1.0, _left + back)
		_time = minf(1.0, _time + back)
		return
	if not feid.player.is_alive() or not feid.caster.state().classes.slots.values().has("f_shield") or feid.caster.state().classes.current != "feid":
		lower()
		return
	var cost: float = float(_st["upkeep"]) * dt
	if not feid.caster.has_mana(cost):
		feid.caster.state().mana = 0.0
		feid.caster.fail()
		lower()
		return
	feid.caster.spend(cost)
	var aim: Dictionary = feid.caster.aim
	if aim["on"] and aim["id"] == "f_shield" and aim["moved"]:
		dir = aim["dir"]
	var me := feid.player.global_position
	for o in feid.foes():   # enemies cannot walk through it
		var pad := 34.0 if o.is_big() else 16.0
		var d := _in_arc(o.global_position, pad)
		if d > 0.0:
			var u := AbilityWorld.toward(me, o.global_position)
			var q := me + Vector2(u.x, u.y * TILT) * (radius() + pad)
			if not AbilityWorld.blocked(o, q) or o.is_big():
				o.global_position = q
	for a in get_tree().get_nodes_in_group("arrows"):
		if _in_arc(a.position, 10.0) > 0.0:
			a.remove_from_group("arrows")
			a.queue_free()
			SpellFx.burst(feid.caster.world(), a.position + Vector2(0, 20), FeidPassives.COLORS, 6, 80.0, 20.0)
			_reflect(a)
			take(14.0 * a.n * (1.0 - float(_st["proj"])))
			if not on:
				break

func _reflect(a: Node2D) -> void:
	if float(_st["reflect"]) <= 0.0:
		return
	var r := ReflectedShot.new()
	r.feid = feid
	r.vel = -a.vel
	r.dmg = 20.0 * a.n * float(_st["reflect"])   # the arrow's own damage is n * 20
	r.position = a.position
	feid.caster.world().add_child(r)

var _batch: Object = self   # see DrawBatch

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var al := 1.0 if on else _fade / 0.3
	if al <= 0.0:
		return
	z_index = 1 if dir.y > 0.0 else 0
	var t := Time.get_ticks_msec() / 1000.0
	var R := radius()
	var hw := arc()
	var a0 := dir.angle()
	var dmg := 1.0 - hp / max_hp if on else 0.0
	if _st["dome"]:
		_draw_dome(al, R)
		return
	var line := PackedVector2Array()
	for i in 25:
		var a := a0 - hw + i / 24.0 * hw * 2.0
		line.append(Vector2(cos(a) * R, sin(a) * R * TILT))
	for h in 5:
		_batch.draw_set_transform(Vector2(0, -24 - h * 7 + 14))
		var col := Color(111 / 255.0, 182 / 255.0, 1.0) if h % 2 else Color(155 / 255.0, 124 / 255.0, 240 / 255.0)
		_batch.draw_polyline(line, Color(col, 0.32 * al), 11.0, true)
	var bright := Color(230 / 255.0, 220 / 255.0, 1.0, clampf((0.55 + 0.3 * sin(t * 9.0) + (0.4 if _hit_t > 0.0 else 0.0)) * al, 0.0, 1.0))
	for y in [-24.0, -52.0]:
		_batch.draw_set_transform(Vector2(0, y))
		_batch.draw_polyline(line, bright, 3.0, true)
	if dmg > 0.25:   # cracks
		_batch.draw_set_transform(Vector2(0, -24))
		for k in int(floorf(dmg * 8.0)):
			var a := a0 - hw * 0.8 + fmod(k * 0.37, 1.0) * hw * 1.6
			var p := Vector2(cos(a) * R, sin(a) * R * TILT - (k % 3) * 6)
			_batch.draw_polyline(PackedVector2Array([p + Vector2(0, 6), p + Vector2(5, -4), p + Vector2(-2, -12)]), Color(1, 1, 1, 0.85 * al), 1.6, true)

func _draw_dome(al: float, R: float) -> void:
	var glow := al * (1.0 if _hit_t <= 0.0 else 1.6)
	var health := hp / max_hp if on else 1.0
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	_batch.draw_arc(Vector2.ZERO, R, 0, TAU, 48, Color(190 / 255.0, 175 / 255.0, 1.0, 0.8 * al), 3.0, true)
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT * 1.05))
	_batch.draw_circle(Vector2(0, -12), R, Color(155 / 255.0, 124 / 255.0, 240 / 255.0, 0.1 * glow))
	_batch.draw_arc(Vector2(0, -12), R, PI, TAU, 32, Color(111 / 255.0, 182 / 255.0, 1.0, 0.7 * al), 4.0, true)
	_batch.draw_arc(Vector2.ZERO, R * 0.7, -PI / 2.0, -PI / 2.0 + TAU * health, 32, Color(230 / 255.0, 220 / 255.0, 1.0, 0.35 * al), 2.0, true)
