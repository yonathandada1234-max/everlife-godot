class_name DarkWizard
extends EnemyBase
## The Dark Wizard in the cave (web WZ, updWZ): wanders among the dead, laughs when he sees you, raises
## them as skeletons and throws lightning. His look is in dark_wizard_art.gd. Numbers: data/enemies.json.

var cave: Cave
var story: StoryState
var act := ""          # "raise" or "cast" while he holds a pose
var at := 0.0
var cast := 0.0
var say := 0.0
var say_k := 0         # which of his lines
var laugh_again := 0.0 # web tc
var taunt := 0.0
var blink_cd := 0.0
var raise_cd := 0.0
var corpse := 0        # web tg: which body he is walking to
var orbit := 1.0
var _prev := {}        # player -> position last tick (to lead his spells)

static func n(key: String) -> float:
	return EnemyData.of("dark_wizard")[key]

func _enemy_ready() -> void:
	max_hp = int(n("hp"))
	hp = max_hp
	hit_reach = 80.0
	st = "idle"
	t = 2.0
	cd = 1.0
	add_to_group("bosses")
	add_to_group("boss_music")
	collision_layer = 4
	collision_mask = 0
	add_child(DarkWizardArt.Bubble.new())

func xp_value() -> float:
	return n("xp")

func class_xp_value() -> float:
	return n("xp")

func shot_radius() -> float:
	return 30.0

func shot_lift() -> float:
	return 20.0

func is_boss() -> bool:
	return true

func is_big() -> bool:
	return true

func boss_name() -> String:
	return "Dark Wizard"

func bar_on() -> bool:
	return hp > 0 and st == "fight" and not cave.players().is_empty()

func bar_colors() -> Array:
	return [Color("3d2a52"), Color("9a66e8")]

func music_track(p: Node2D) -> String:
	return "wiz" if bar_on() and Cave.inside(p.global_position) else ""

func hit_kind() -> String:
	return "blood"

func hit_scale() -> float:
	return 1.25

func hit_sound() -> String:
	return "flesh"

# ---- being hit: he does not get knocked back ----
func take_hit(dmg: int, _dir: Vector2) -> void:
	_damage(dmg, false)

func magic_hit(amount: int, _dir: Vector2, _kb: float, who: Node, soft := false) -> void:
	if hp > 0:
		last_hit_by = who
	_damage(amount, soft)

func _damage(amount: int, soft: bool) -> void:
	if hp <= 0:
		return
	hp -= amount
	fl = 0.15
	_impact(soft)

## Web updWZ on death: 20 Luz bones, his staff (the Thunder Wand) and the dead fall with him.
func _drop_loot() -> void:
	st = "dead"
	story.wizard_done = true
	cave.marks.clear()
	for m in cave.minions:
		if is_instance_valid(m) and m.hp > 0:
			m.hp = 0
			m.fl = 0.3
	cave.purple(global_position, 40, 30.0)
	for j in int(n("luz")):
		DropItem.spawn(get_parent(), global_position + Vector2((j - 9.5) * 16.0 + randf_range(-3, 3), 10.0 + randf_range(-4, 4)), "luz")
	var got: bool = get_tree().get_nodes_in_group("players").any(func(p): return p.state.bag.own.has("twand"))
	var h := get_tree().get_first_node_in_group("hud")
	if h:
		h.toast("The Dark Wizard has fallen." if got else "The Dark Wizard has fallen. His staff crackles on the ground.")
	if not got:
		DropItem.spawn(get_parent(), global_position + Vector2(0, 24), "twand")
	SaveManager.request(get_tree())

## Web caveReset().
func reset() -> void:
	var done := story.wizard_done
	global_position = Cave.CENTER + Vector2(60, -160)
	hp = 0 if done else max_hp
	if done:
		mark_rewarded()
	st = "dead" if done else "idle"
	t = 2.0
	act = ""
	at = 0.0
	cast = 0.0
	cd = 1.0
	blink_cd = 0.0
	raise_cd = 0.0
	corpse = 0
	say = 0.0
	fl = 0.0
	_prev.clear()
	status.clear()

func _dist_to(p: Vector2) -> float:
	return Vector2(p.x - global_position.x, (p.y - global_position.y) / TILT).length()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	var players := cave.players()
	if players.is_empty():
		return
	dt = status_dt(dt)
	fl -= dt
	cast -= dt
	say -= dt
	if hp <= 0:
		return
	var p: Node2D = players[0]
	for q in players:
		if _dist_to(q.global_position) < _dist_to(p.global_position):
			p = q
	if st == "fight":   # in the fight he aims at whoever is closest, summons included (only a player starts it)
		p = Allies.pick(get_tree(), global_position, p, Allies.BOSS_REACH, false)
	var vel: Vector2 = (p.global_position - _prev[p]) / dt if _prev.has(p) and dt > 0.0 else Vector2.ZERO
	_prev[p] = p.global_position
	var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
	var d := maxf(v.length(), 1.0)
	match st:
		"idle", "look":
			_wander(dt, p, d, v)
		"laugh":
			t -= dt
			fs = 1.0 if v.x > 0.0 else -1.0
			if t <= 0.0:
				st = "fight"
				act = "raise"
				at = 1.1
				cast = 1.1
				cd = 1.4
				raise_cd = 22.0
		"fight":
			_fight(dt, p, v, d, vel)

func _line(i: int) -> void:
	Snd.cue("wizard", i)

## Before the fight: he walks from body to body and looks at each.
func _wander(dt: float, p: Node2D, d: float, v: Vector2) -> void:
	if (d < 300.0 and Cave.in_chamber(p.global_position, -20)) or hp < max_hp:
		st = "laugh"
		t = 2.9
		say = 3.3
		say_k = 0
		laugh_again = 10.0 + randf() * 6.0
		_line(0)
		fs = 1.0 if v.x > 0.0 else -1.0
		return
	if st == "look":
		t -= dt
		if t <= 0.0:
			st = "idle"
			corpse = (corpse + 1) % Cave.CORPSES.size()
		return
	var c := Cave.corpse_at(corpse)
	var to := c + Vector2(52.0 if Cave.CORPSES[corpse][2] > 0.0 else -52.0, -4)
	var h := Vector2(to.x - global_position.x, (to.y - global_position.y) / TILT)
	if h.length() < 8.0:
		st = "look"
		t = 3.0 + randf() * 1.5
		fs = 1.0 if c.x > global_position.x else -1.0
	else:
		var u := h.normalized()
		global_position += Vector2(u.x, u.y * TILT) * 42.0 * dt
		walk += dt * 5.0
		fs = 1.0 if h.x > 0.0 else -1.0

func _fight(dt: float, p: Node2D, v: Vector2, d: float, vel: Vector2) -> void:
	fs = 1.0 if v.x > 0.0 else -1.0
	var phase2 := hp < max_hp * 0.5
	blink_cd -= dt
	raise_cd -= dt
	taunt -= dt
	laugh_again -= dt
	if laugh_again <= 0.0 and say <= 0.0:
		laugh_again = 13.0 + randf() * 10.0
		say = 3.3
		say_k = 1 if randf() < 0.5 else 2
		taunt = 1.6
		_line(say_k)
	if act != "":
		at -= dt
		if at <= 0.0:
			if act == "raise":
				cave.raise_minions()
				cd = 1.0
			act = ""
		return
	# keep his distance, circling
	var u := v / d
	var m := u
	if d < 210.0:
		m = -u
	elif d <= 380.0:
		if randf() < dt * 0.4:
			orbit = -orbit
		m = Vector2(-u.y, u.x) * orbit
	var to := global_position + Vector2(m.x, m.y * TILT) * (125.0 if phase2 else 100.0) * dt
	if Cave.in_chamber(to, 40):
		global_position = to
		walk += dt * 8.0
	else:
		orbit = -orbit
	if d < 125.0 and blink_cd <= 0.0:
		_blink(phase2)
		cd = maxf(cd, 0.5)
		return
	cd -= dt
	if cd > 0.0:
		return
	var alive := cave.minions.filter(func(q): return is_instance_valid(q) and q.hp > 0).size()
	var roll := randf()
	var pp := p.global_position
	if alive < 2 and raise_cd <= 0.0:
		act = "raise"
		at = 1.2
		cast = 1.2
		raise_cd = 22.0
		return
	if d < 200.0 and roll < 0.45:
		_mark({"kind": "nova", "at": global_position, "r": 175.0}, 0.75)
		act = "cast"
		at = 0.75
		cast = 0.75
	elif roll < 0.62:
		var lead := pp + vel * 0.25
		var a := Vector2(lead.x - global_position.x, (lead.y - global_position.y) / TILT).normalized()
		_mark({"kind": "beam", "from": global_position + Vector2(a.x * 16.0, -2),
				"to": global_position + Vector2(a.x * 560.0, a.y * 560.0 * TILT)}, 0.7)
		act = "cast"
		at = 0.55
		cast = 0.7
	else:
		for i in (6 if phase2 else 4):
			var spot := pp + vel * 0.6
			if i > 0:
				var an := randf() * TAU
				var r := 50.0 + randf() * 120.0
				spot = pp + Vector2(cos(an) * r, sin(an) * r * TILT)
			if Cave.walk(spot):
				_mark({"kind": "bolt", "at": spot, "r": 48.0}, 0.95 + i * 0.12)
		act = "cast"
		at = 0.6
		cast = 0.8
	cd = (0.8 if phase2 else 1.2) + randf() * 0.5

func _mark(q: Dictionary, time: float) -> void:
	q["t"] = time
	q["t0"] = time
	cave.marks.append(q)

## Gone in a puff, somewhere else in the chamber.
func _blink(phase2: bool) -> void:
	cave.purple(global_position, 20, 30.0)
	global_position = cave.random_spot(50.0)
	cave.purple(global_position, 20, 30.0)
	blink_cd = 4.0 if phase2 else 6.0

func _paint() -> void:
	DarkWizardArt.body(self)
