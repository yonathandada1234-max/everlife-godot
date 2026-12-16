class_name FeidCasts
extends RefCounted
## Feid Push and Black Hole. `from` and `power` let a Feid copy cast them from where it stands, at its own strength.

static func push(feid: FeidPowers, from: Vector2, dir: Vector2, power: float) -> void:
	var st := FeidStats.push(feid.caster.state())
	var R: float = st["range"]
	var arc: float = st["arc"]
	var kind: String = st["spec"]
	var lv: int = st["level"]
	var n := 0
	for o in feid.foes():
		var v := Vector2(o.global_position.x - from.x, (o.global_position.y - from.y) / AbilityWorld.TILT)
		var d := v.length()
		if d > R + (30.0 if o.is_big() else 0.0) or (absf(v.angle_to(dir)) > arc and d > 40.0):
			continue
		var u := v / d if d > 0.0 else dir
		var size := feid.size_of(o)
		var kb: float = st["kb"]
		if not feid.movable(o, lv):
			kb = kb * 0.35 if kind == "crush" and size < 3 else 0.0
		if kind == "pull":   # drawn in, stopping short of the caster (a push of v travels about v / 4.6)
			u = -u
			kb = minf(kb, maxf(0.0, d - 55.0) * 4.6)
		feid.hit(o, st["dmg"] * power, u, kb)
		n += 1
		SpellFx.burst(feid.caster.world(), o.global_position, FeidPassives.COLORS, 6, 140.0, 26.0)
		if size == 3:
			o.fl = 0.15
		elif not feid.movable(o, lv):
			o.status.root_t = maxf(o.status.root_t, 0.6 if size == 1 else 0.4)
	var rings := [dir.angle(), arc] if kind != "pull" else [dir.angle(), arc * 0.6]
	PushWave.spawn(feid.caster.world(), from, rings[0], R, rings[1])
	Snd.play("boom", from)
	Snd.play("dash")
	feid.caster.ability_xp(4 + n * 3)

## One black hole per player: a new one replaces the old.
static func hole(feid: FeidPowers, at: Vector2, owner: Node2D, power: float) -> void:
	var st := FeidStats.hole(feid.caster.state())
	if is_instance_valid(feid.hole):
		feid.hole.queue_free()
	var h := BlackHole.new()
	h.feid = feid
	h.dur = st["dur"]
	h.R = st["R"]
	h.pull = st["pull"]
	h.level = st["level"]
	h.dps = st["dps"] * power
	h.boom = st["boom"] * power
	h.boom_r = st["boom_r"]
	if st["follow"]:
		h.follow = owner
		at = owner.global_position
	h.position = at
	feid.caster.world().add_child(h)
	feid.hole = h
	Snd.play("shade", at, true)
	Snd.play("ward", at)
