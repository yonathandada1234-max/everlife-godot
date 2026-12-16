class_name BoneKingMoves
extends RefCounted
## The Bone King's attacks (web updB0, states idle / sweep / slam / throw / charge).

const TILT := 0.78

static func step(b: BoneKing, q: Node2D, dt: float) -> void:
	var v := Vector2(q.global_position.x - b.global_position.x, (q.global_position.y - b.global_position.y) / TILT)
	var d := maxf(v.length(), 0.001)
	var u := v / d
	b.cd -= dt
	match b.st:
		"idle":
			_idle(b, u, d, dt)
		"sweep":
			b.t -= dt
			if b.t > 0.18:
				_face(b, u)
			if b.t <= 0.0:
				b.st = "swing"
				b.t = 0.3
				Snd.play("hsmash", b.global_position + Vector2(b.ax * 70.0, b.ay * 40.0))
				for p in _players(b):
					var w := _to(b.global_position, p)
					if w.length() < 135.0 and absf(w.angle_to(Vector2(b.ax, b.ay))) < 1.5:
						p.take_damage(w.normalized(), 36.0, 1.5)
				Allies.hurt_area(b.get_tree(), b.global_position, func(at):
					var w := Vector2(at.x - b.global_position.x, (at.y - b.global_position.y) / TILT)
					return w.length() < 135.0 and absf(w.angle_to(Vector2(b.ax, b.ay))) < 1.5, 1.35)
		"slam":
			b.t -= dt
			if b.t > 0.25:
				_face(b, u)
				var k := minf(d, 125.0)
				b.sx = b.global_position.x + b.ax * k
				b.sy = b.global_position.y + b.ay * k * TILT
			if b.t <= 0.0:
				b.st = "slamhit"
				b.t = 0.35
				var at := Vector2(b.sx, b.sy)
				Snd.play("hsmash", at, true)
				ScreenFx.shake(6.0)
				SpellFx.ring(b.get_parent(), at, 108.0, 0.45, Color("c9a46a"))
				SpellFx.burst(b.get_parent(), at, SpellFx.DIRT, 18)
				for p in _players(b):
					var w := _to(at, p)
					if w.length() < 44.0:
						p.take_damage(w.normalized(), 30.0, 2.5)
				Allies.hurt_area(b.get_tree(), at, func(a): return Vector2(a.x - at.x, (a.y - at.y) / TILT).length() < 44.0, 2.25)
		"swing", "slamhit":
			b.t -= dt
			if b.t <= 0.0:
				b.cd = 1.0 if b.st == "swing" else 1.1
				b.st = "idle"
		"throw":
			b.t -= dt
			if b.t > 0.18:
				b.aim_ahead(q, minf(0.55, d / 620.0))
			if b.t <= 0.0:
				b.st = "out"
				b.len = 0.0
				b.hit_out = false
				b.hit_back = false
				Snd.play("hthrow", b.global_position)
		"chw":
			b.t -= dt
			if b.t > 0.12:
				b.aim_ahead(q, minf(0.4, d / 560.0))
			if b.t <= 0.0:
				b.st = "chg"
				b.t = 0.38
				b.hit_out = false
		"chg":
			_charge(b, dt)
		"out", "back":
			_flying(b, dt)

static func _idle(b: BoneKing, u: Vector2, d: float, dt: float) -> void:
	b.fs = 1.0 if u.x > 0.0 else -1.0
	if randf() < dt * 0.45:
		b.orbit = -b.orbit
	var m := u
	var sp := 138.0
	if d <= 110.0:
		m = Vector2(-u.y, u.x) * b.orbit
		sp = 82.0
	if not _move(b, Vector2(m.x, m.y * TILT) * sp * dt, 430.0):
		b.orbit = -b.orbit
	b.walk += dt * sp / 12.0
	if b.cd > 0.0:
		return
	b.ax = u.x
	b.ay = u.y
	var roll := randf()
	if d < 130.0:
		if roll < 0.5:
			b.st = "sweep"
			b.t = 0.62
		else:
			b.st = "slam"
			b.t = 0.68
			var k := minf(d, 125.0)
			b.sx = b.global_position.x + b.ax * k
			b.sy = b.global_position.y + b.ay * k * TILT
	elif d < 470.0 and roll < 0.55:
		b.st = "throw"
		b.t = 0.6
	elif roll < 0.85:
		b.st = "chw"
		b.t = 0.5
		b.aim_ahead(Allies.pick(b.get_tree(), b.global_position, b.nearest_player(), Allies.BOSS_REACH, false), 0.3)
	else:
		b.cd = 0.2

static func _charge(b: BoneKing, dt: float) -> void:
	b.t -= dt
	if not _move(b, Vector2(b.ax, b.ay * TILT) * 560.0 * dt, 450.0):
		b.t = 0.0
	b.walk += dt * 20.0
	for p in _players(b):
		if not b.hit_out and _to(b.global_position, p).length() < 50.0:
			b.hit_out = true
			p.take_damage(Vector2(b.ax, b.ay), 40.0, 1.6)
	for a in Allies.living(b.get_tree()):
		if not b.hit_out and _to(b.global_position, a).length() < 50.0:
			b.hit_out = true
			Allies.hurt(a, Vector2(b.ax, b.ay), 1.44)
	if b.t <= 0.0:
		b.st = "idle"
		b.cd = 0.9

static func _flying(b: BoneKing, dt: float) -> void:
	b.len += (620.0 if b.st == "out" else -520.0) * dt
	var head := b.global_position + Vector2(b.ax * b.len, b.ay * b.len * TILT)
	for p in _players(b):
		var w := _to(head, p)
		if w.length() < 30.0 and not (b.hit_out if b.st == "out" else b.hit_back):
			if b.st == "out":
				b.hit_out = true
			else:
				b.hit_back = true
			p.take_damage(w.normalized(), 26.0, 2.5)
	for a in Allies.living(b.get_tree()):
		var w := _to(head, a)
		if w.length() < 30.0 and not (b.hit_out if b.st == "out" else b.hit_back):
			if b.st == "out":
				b.hit_out = true
			else:
				b.hit_back = true
			Allies.hurt(a, w.normalized(), 2.25)
	if b.st == "out" and b.len >= 450.0:
		b.st = "back"
	if b.st == "back" and b.len <= 0.0:
		b.st = "idle"
		b.cd = 1.0
		b.len = 0.0

## He never leaves the ground around his throne.
static func _move(b: BoneKing, offset: Vector2, limit: float) -> bool:
	var at := b.global_position + offset
	if Vector2(at.x - b.home.x, (at.y - b.home.y) / TILT).length() >= limit or AbilityWorld.blocked(b, at):
		return false
	b.global_position = at
	return true

static func _face(b: BoneKing, u: Vector2) -> void:
	b.ax = u.x
	b.ay = u.y
	b.fs = 1.0 if u.x > 0.0 else -1.0

static func _to(from: Vector2, p: Node2D) -> Vector2:
	return Vector2(p.global_position.x - from.x, (p.global_position.y - from.y) / TILT)

static func _players(b: BoneKing) -> Array:
	return b.get_tree().get_nodes_in_group("players").filter(func(p): return p.is_alive())
