class_name YetiWarlordAttacks
extends YetiWarlordBase
## The Warlord's moves: choosing one, the claw flurry and the hammer throw (web updBoss).
## The fight itself (waking, hits, death, the main loop) is in yeti_warlord.gd.

## Which blow next.
func _choose(p: Node2D, d: float, u: Vector2, face: float) -> void:
	ax = u.x
	ay = u.y
	fs = face
	var q := randf()
	var a := ("cw" if q < 0.55 else ("lw" if q < 0.8 else "tw")) if d < 180.0 else ("tw" if q < 0.45 else ("lw" if q < 0.85 else "cw"))
	if a == last and randf() < 0.6:
		a = "lw" if a == "cw" else ("tw" if a == "lw" else "cw")
	last = a
	st = a
	t = 0.5 if a == "cw" else 0.62
	if a == "lw":
		land = p.global_position

## The claw and weapon flurry: four or five blows, the last one heavy.
func _flurry(dt: float, d: float, u: Vector2, face: float, rage: bool, spd: float) -> void:
	var D := 0.2 if rage else 0.25
	var q := 1.0 - t / D
	var lastk := 4 if rage else 3
	var final := k == lastk
	t -= dt
	if q < 0.6 and d > 70.0:
		_move(Vector2(ax, ay), 330.0 * spd, dt)
	if not h and q >= 0.5:
		h = true
		var R := 130.0 if final else 112.0
		var ang := 1.5 if final else 1.15
		for p in _players():
			var v := _to(p.global_position, global_position)
			if v.length() < R and absf(angle_difference(v.angle(), atan2(ay, ax))) < ang:
				p.take_damage(v.normalized(), 64.0 if final else 34.0, 2.4 if final else (1.9 if k % 2 else 1.3))
		Allies.hurt_area(get_tree(), global_position, func(at):
			var v := _to(at, global_position)
			return v.length() < R and absf(angle_difference(v.angle(), atan2(ay, ax))) < ang, (2.4 if final else (1.9 if k % 2 else 1.3)) * 0.9)
		var at := global_position + Vector2(ax * 70.0, ay * 50.0)
		if final:
			ScreenFx.shake(7.0)
			Snd.play("hsmash", at, true)
		else:
			Snd.play("hsmash" if k % 2 else "ysw", at if k % 2 else global_position)
	if t <= 0.0:
		k += 1
		if k > lastk:
			st = "walk"
			cd = 1.0 if rage else 1.35
		else:
			t = D
			h = false
			ax = u.x
			ay = u.y
			fs = face

## Out at 640, back at 560, striking once each way.
func _hammer_flight(dt: float, rage: bool) -> void:
	length += (640.0 if st == "tout" else -560.0) * dt
	var head := global_position + Vector2(ax * length, ay * length * TILT)
	var struck := false
	for p in _players():
		var v := _to(p.global_position, head)
		if v.length() < 38.0 and not (h_out if st == "tout" else h_back):
			struck = true
			p.take_damage(v.normalized(), 44.0, 3.0)
	for a in Allies.living(get_tree()):
		var v := _to(a.global_position, head)
		if v.length() < 38.0 and not (h_out if st == "tout" else h_back):
			struck = true
			Allies.hurt(a, v.normalized(), 2.7)
	if struck:
		if st == "tout":
			h_out = true
		else:
			h_back = true
	if st == "tout" and length >= 480.0:
		st = "tback"
	if st == "tback" and length <= 0.0:
		st = "walk"
		cd = 0.8 if rage else 1.1
		length = 0.0

