class_name Bandit
extends EnemyBase
## The Bandit (web "BN"): sits at his spot until you come near, talks, may turn hostile.
## Port of updBN()/dmgBN()/hitBN()/openBandit()/drawBandit(). Home (380,1280). 160 HP.
## Not yet ported: the Cunning dialog option (needs attributes), dropping the longsword (needs items), his voice.

const SPEED := 132.0
const HOME_SPEED := 70.0
var sit := 1.0
var hostile := false
var talked := false
var did := false
var bn_target: Node2D
var _by_sk := false

func _enemy_ready() -> void:
	max_hp = 160
	hp = 160
	hit_reach = 82.0
	st = "idle"
	cd = 1.0
	fs = 1.0
	add_to_group("bandit")
	add_to_group("interactables")

func _on_hit() -> void:
	pass

# ---- interact button (web nearX(): alive, not hostile, within 95) ----
var prio := 20
var button_kind := "talk"

func interact_dist(p: Node) -> float:
	return _dist(p.global_position)

func can_interact(p: Node) -> bool:
	return hp > 0 and not hostile and interact_dist(p) < 95.0

func button_anchor() -> Vector2:
	return Vector2(global_position.x, global_position.y - 105.0)

func interact(_p: Node) -> void:
	open_bandit()

func _dialog() -> DialogBox:
	return get_tree().get_first_node_in_group("dialog")

func _hud() -> Node:
	return get_tree().get_first_node_in_group("hud")

## Player melee (web hitBN -> dmgBN(angle, 260) with the player's damage): he turns hostile.
func take_hit(dmg: int, dir: Vector2) -> void:
	bandit_damage(dir.angle(), 260.0, float(dmg), false)

## A rolling stone hits the bandit (web dmgBN(angle,320,n)): he turns hostile.
func hit_by_rock(n: float, dir: Vector2, _is_big: bool) -> void:
	bandit_damage(dir.angle(), 320.0, n, false)

## web dmgBN(a,k,amt,sk): sk=true means the damage came from skeletons (no hostility change).
func bandit_damage(a: float, k: float, amt: float, sk: bool) -> void:
	if hp <= 0:
		return
	hp -= int(amt)
	fl = 0.15
	if sk:
		_by_sk = true
	else:
		hostile = true
		talked = true
		_by_sk = false
	kx = cos(a) * k
	ky = sin(a) * k * TILT
	if hp <= 0:
		var h := _hud()
		if h:
			h.toast("Bandit defeated! He dropped his longsword.")
	if st == "wind":
		st = "idle"
		cd = 0.6

func open_bandit() -> void:
	var dlg := _dialog()
	if dlg == null:
		return
	var go := func(txt: String) -> Callable:
		return func() -> void:
			hostile = true
			talked = true
			dlg.show_dialog("Bandit", txt, [["Fight", dlg.close]])
	dlg.show_dialog("Bandit", "Well, look at that. A lost little human. Haven’t seen one of your kind in years. Empty your pockets and maybe you walk away from this.", [
		["I have nothing.", go.call("Shame. Then I’ll take it the hard way.")],
		["Not a chance.", go.call("Brave. Stupid, but brave.")]])

func _alive(n: Node) -> bool:
	return n.is_alive() if n.has_method("is_alive") else n.hp > 0

func _bn_target() -> Node2D:
	var best: Node2D = null
	var bd := 260.0
	for o in get_tree().get_nodes_in_group("enemies"):
		if o == self or o.hp <= 0:
			continue
		var d := _dist(o.global_position)
		if d < bd:
			bd = d
			best = o
	var p := nearest_player()
	if hostile and p != null:
		var dp := _dist(p.global_position)
		if dp < 520.0 and (best == null or dp < bd):
			return p
	return best

func _hurt(q: Node2D, dir: Vector2, knock: float, n_mult: float, flat: float) -> void:
	if q.has_method("take_damage"):
		q.take_damage(dir, knock, n_mult)
	elif q.has_method("hit_by_bandit"):
		q.hit_by_bandit(flat, dir, self)

func _physics_process(dt: float) -> void:
	queue_redraw()
	if hp <= 0:
		return
	if DialogBox.is_open:
		return
	update_mv()
	fl -= dt
	slide(Vector2(kx, ky) * dt)
	var dk := pow(0.01, dt)
	kx *= dk
	ky *= dk
	var pl := nearest_player()
	var dp := _dist(pl.global_position) if pl != null else 1e9
	if hostile and dp > 800.0:
		hostile = false
		talked = false
	if not hostile and not talked and dp < 140.0 and st == "idle":
		fs = 1.0 if pl.global_position.x > global_position.x else -1.0
		sit = 0.0
		talked = true
		open_bandit()
		return
	var T := _bn_target()
	if st != "idle" and bn_target != null and is_instance_valid(bn_target) and _alive(bn_target):
		T = bn_target
	cd -= dt
	if T == null:
		st = "idle"
		var hx := home.x - global_position.x
		var hy := (home.y - global_position.y) / TILT
		var hd := sqrt(hx * hx + hy * hy)
		if hd > 12.0:
			sit = 0.0
			slide(Vector2(hx / hd * HOME_SPEED * dt, hy / hd * HOME_SPEED * dt * TILT))
			walk += dt * 10.0
			fs = 1.0 if hx > 0 else -1.0
		else:
			sit = minf(1.0, sit + dt * 2.0)
			fs = 1.0
		return
	sit = 0.0
	var dx := T.global_position.x - global_position.x
	var dy := (T.global_position.y - global_position.y) / TILT
	var d := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	match st:
		"idle":
			fs = 1.0 if dx > 0 else -1.0
			if d > 70.0:
				slide(Vector2(dx / d * SPEED * dt, dy / d * SPEED * dt * TILT))
				walk += dt * 11.0
			if cd <= 0.0:
				ax = dx / d
				ay = dy / d
				bn_target = T
				if d < 95.0:
					st = "wind"
					t = 0.4
				elif d > 120.0 and d < 320.0 and randf() < 0.65:
					st = "dashw"
					t = 0.42
				else:
					cd = 0.3
		"wind":
			t -= dt
			if t <= 0.0:
				st = "swing"
				t = 0.22
				var ddx := T.global_position.x - global_position.x
				var ddy := (T.global_position.y - global_position.y) / TILT
				if sqrt(ddx * ddx + ddy * ddy) < 108.0:
					var a := absf(angle_difference(atan2(ddy, ddx), atan2(ay, ax)))
					if a < 0.95:
						var l := maxf(sqrt(ddx * ddx + ddy * ddy), 0.0001)
						_hurt(T, Vector2(ddx / l, ddy / l), 32.0, 1.4, 24.0)
		"swing":
			t -= dt
			if t <= 0.0:
				st = "idle"
				cd = 0.8
		"dashw":
			t -= dt
			if t > 0.2:
				ax = dx / d
				ay = dy / d
			fs = 1.0 if ax > 0 else -1.0
			if t <= 0.0:
				st = "dash"
				t = 0.28
				did = false
		"dash":
			t -= dt
			slide(Vector2(ax * 960.0 * dt, ay * 960.0 * dt * TILT))
			if not did and _dist(T.global_position) < 34.0:
				did = true
				_hurt(T, Vector2(ax, ay), 24.0, 1.3, 20.0)
			if t <= 0.0:
				st = "idle"
				cd = 0.2

# ---- Look: port of drawBandit() / drawBNTele() ----
func _draw() -> void:
	var dead_b := hp <= 0
	var a0 := atan2(ay, ax)
	if not dead_b and st == "wind":
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			var an := a0 - 0.95 + 1.9 * i / 12.0
			pts.append(Vector2(cos(an) * 108.0, sin(an) * 108.0 * TILT))
		draw_colored_polygon(pts, Color(0.8, 0.27, 0.2, 0.12 + (0.5 - t) * 0.8))
		var edge := PackedVector2Array(pts)
		edge.append(pts[0])
		draw_polyline(edge, Color(0.8, 0.27, 0.2, 0.8), 3.0)
	elif not dead_b and st == "dashw":
		draw_line(Vector2.ZERO, Vector2(ax * 240.0, ay * 240.0 * TILT), Color(0.8, 0.27, 0.2, 0.2 + (0.5 - t) * 0.9), 16.0)
	draw_shadow(16.0)
	if dead_b:
		draw_set_transform(Vector2.ZERO, 1.45, Vector2.ONE)
	var f := fs
	var wl := sin(walk) * 4.0
	var flash := fl > 0.0
	var C := Color.WHITE if flash else Color("4a3d33")
	var SK := Color.WHITE if flash else Color("e0b890")
	var sv := 0.0 if dead_b else sit
	var sl := sv * 4.0
	var is_sit := sv > 0.5
	var mv := 0.0 if dead_b else mvb
	var iw := 0.0 if dead_b else 1.0 - mv
	var tt := anim_t()
	var bob := sin(tt * 1.6) * 0.5 if is_sit else -absf(sin(walk)) * 2.2 * mv + sin(tt * 2.3) * 0.7 * iw
	for sg in [-1.0, 1.0]:
		if not is_sit and not dead_b:
			SkelArt.bone_leg(self, sg * 3.0, walk, sg, f, Color("3a2f28"), mv)
			continue
		var lp := PackedVector2Array()
		if is_sit:
			lp = PackedVector2Array([Vector2(sg * 3, -12), Vector2(sg * 3 + f * 10, -8), Vector2(sg * 3 + f * 11, 1)])
		else:
			lp = PackedVector2Array([Vector2(sg * 3, -14), Vector2(sg * 3 + wl * sg, 0)])
		draw_polyline(lp, SkelArt.INK, 5.0)
		draw_polyline(lp, Color("3a2f28"), 2.6)
	var body := Transform2D(0.0, Vector2(0, sl + bob))
	if dead_b:
		body = Transform2D(1.45, Vector2.ZERO) * body
	draw_set_transform_matrix(body)
	if not is_sit:
		var bnx := -f * 8.0 - sin(walk) * 4.0 * mv + (f * 4.0 if st == "wind" else 0.0)
		var bny := -19.0
		SkelArt.j_limb(self, -f * 6.0, -33.0, bnx, bny, C, f, 1.25, 2.0 + sin(walk) * 0.8 * mv)
		_paw(bnx, bny, atan2(bny + 33.0, bnx + f * 6.0), SK, 1.1)
	SkelArt.poly(self, [[-10, -12], [-8, -36], [8, -36], [10, -12]], C)
	SkelArt.poly(self, [[-9, -24], [9, -24], [9, -21], [-9, -21]], Color("b8402f"))
	# head
	var hp_ := SkelArt.ell_pts(0, -46, 10, 10, 24)
	draw_colored_polygon(hp_, SK)
	var hl := hp_.duplicate()
	hl.append(hp_[0])
	draw_polyline(hl, SkelArt.INK, 2.4)
	SkelArt.poly(self, [[-12, -45], [-9, -60], [0, -64], [9, -60], [12, -45], [0, -52]], C)
	for sd in [-1.0, 1.0]:
		var HC := Color.WHITE if flash else Color("e8dab4")
		var A: Array = []
		var B2: Array = []
		for i in 11:
			var tt2 := i / 10.0
			var cx: float = sd * (5.5 + 10.0 * sin(tt2 * 1.25))
			var cy: float = -56.0 - 22.0 * tt2
			var dx2: float = sd * 12.5 * cos(tt2 * 1.25)
			var dy2 := -22.0
			var ln := sqrt(dx2 * dx2 + dy2 * dy2)
			var nx := -dy2 / ln
			var ny := dx2 / ln
			var w := (1.0 - tt2) * 4.4 + 0.6
			A.append([cx + nx * w, cy + ny * w])
			B2.append([cx - nx * w, cy - ny * w])
		var horn := PackedVector2Array()
		for q in A:
			horn.append(Vector2(q[0], q[1]))
		for i in range(B2.size() - 1, -1, -1):
			horn.append(Vector2(B2[i][0], B2[i][1]))
		draw_colored_polygon(horn, HC)
		var hc2 := horn.duplicate()
		hc2.append(horn[0])
		draw_polyline(hc2, SkelArt.INK, 2.0)
		for k in [2, 4, 6]:
			draw_line(Vector2(A[k][0], A[k][1]), Vector2(B2[k][0], B2[k][1]), Color(SkelArt.INK, 0.4), 1.2)
	SkelArt.poly(self, [[-9, -45], [9, -45], [7, -39], [-7, -39]], Color("b8402f"))
	draw_circle(Vector2(-4, -48), 1.8, SkelArt.INK)
	draw_circle(Vector2(4, -48), 1.8, SkelArt.INK)
	draw_line(Vector2(-7, -52), Vector2(-2, -50), SkelArt.INK, 1.8)
	draw_line(Vector2(7, -52), Vector2(2, -50), SkelArt.INK, 1.8)
	# sword arm
	var a := (0.5 if f > 0 else PI - 0.5)
	if is_sit:
		a = 0.03 if f > 0 else PI - 0.03
	if st == "wind":
		a = -1.3 if f > 0 else -1.84
	if st == "swing":
		a = atan2(ay, ax) - 1.0 + 2.0 * (1.0 - t / 0.22)
	if st == "dash" or st == "dashw":
		a = 0.15 if f > 0 else PI - 0.15
	if not is_sit and not dead_b and st != "swing" and st != "wind" and st != "dash" and st != "dashw":
		a += (1.0 if f > 0 else -1.0) * sin(tt * 2.3) * 0.04 * iw
	var hx := -f * 10.0 if is_sit else f * 6.0 + cos(a) * 11.0
	var hy := -17.0 if is_sit else -32.0 + sin(a) * 11.0 * TILT
	var L := 48.0
	if not is_sit:
		SkelArt.j_limb(self, f * 6.0, -33.0, hx, hy, C, f, 1.25, 2.5 + sin(tt * 2.3) * 0.4 * iw)
	if is_sit:
		var e := Vector2(hx + cos(a) * L, hy + sin(a) * L * TILT * 1.2)
		draw_line(Vector2(hx, hy), e, SkelArt.INK, 6.0)
		draw_line(Vector2(hx, hy), e, Color("cfd2d0"), 3.0)
	else:
		SkelArt.held_sword(self, hx, hy, a, L, Color("cfd2d0"))
		_paw(hx, hy, a, SK, 1.1)
	if is_sit:  # whittling
		var svv := sin(Time.get_ticks_msec() / 120.0)
		var k := 18.0 + (svv + 1.0) * 13.0
		var wx := hx + cos(a) * k
		var wy := hy - 3.5
		draw_rect(Rect2(wx - 4, wy - 2.5, 8, 5), Color("8a8f94"))
		draw_rect(Rect2(wx - 4, wy - 2.5, 8, 5), SkelArt.INK, false, 1.4)
		SkelArt.oval(self, wx, wy - 4, 3.2, 3.2, SK)
		if svv > 0.8 or svv < -0.8:
			for i in 3:
				var an := -1.2 - i * 0.45
				draw_line(Vector2(wx + f * 4, wy + 1), Vector2(wx + f * 4 + cos(an) * f * 7, wy + 1 + sin(an) * 7), Color("ffd56b"), 1.6)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if dead_b:
		return
	if st == "swing":
		var b := atan2(ay, ax)
		var p := 1.0 - t / 0.22
		var arc := PackedVector2Array()
		for i in 17:
			var an := b - 1.0 + 2.0 * p * i / 16.0
			arc.append(Vector2(cos(an) * 88.0, -20.0 + sin(an) * 88.0 * TILT))
		var al := minf(1.0, t * 8.0)
		draw_polyline(arc, Color(SkelArt.INK, al), 10.0)
		draw_polyline(arc, Color(Color("f6ecc8"), al), 5.0)
	if st == "dash":
		for o in [-12.0, -26.0]:
			draw_line(Vector2(-ax * 24.0, o - ay * 24.0 * TILT), Vector2(-ax * 70.0, o - ay * 70.0 * TILT), Color(0.95, 0.91, 0.78, 0.7), 3.0)
	if hostile or hp < max_hp:
		draw_bar(-74.0)

func _paw(x: float, y: float, a: float, c: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var an := TAU * i / 16.0
		pts.append(Vector2(x, y) + Vector2(cos(an) * 5.0 * w, sin(an) * 4.4 * w).rotated(a))
	draw_colored_polygon(pts, c)
	var l := pts.duplicate()
	l.append(pts[0])
	draw_polyline(l, SkelArt.INK, 1.4 * w)
