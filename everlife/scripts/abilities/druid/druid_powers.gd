class_name DruidPowers
extends Node
## One player's Druid: the five casts, and the creatures / zones they leave in the world (web cls_play.js).

var caster: AbilityCaster
var creatures: Array = []     # awake Creature nodes, oldest first
var sleeping: Array = []      # trees that were woken and have not regrown yet
var roots: Array = []         # RootGrip nodes
var clouds: Array = []        # SporeCloud nodes
var blooms: Array = []        # BloomFlower nodes
var rot_plants: Array = []    # RotPlant nodes
var trail: Array = []         # where the player walked: [pos, number] (creatures follow it round obstacles)
var trail_seq := 0
var now := 0.0                # game time (stops while paused)
var thorn_xp := 0
var _bond := 0.0

var player: Player:
	get:
		return caster.player

func _ready() -> void:
	for front in [false, true]:
		var t := ThornFx.new()
		t.powers = self
		t.front = front
		t.show_behind_parent = not front
		player.add_child.call_deferred(t)

static func num(part: String, key: String) -> float:
	return float(GameData.of("abilities")["druid"][part][key])

func rk(id: String, node: String) -> int:
	return ClassRules.rank(caster.state().classes, id, node)

func passive(id: String) -> bool:
	return Creatures.worn_passive(caster.state(), id)

func foes() -> Array:
	return AbilityWorld.foes(get_tree())

func alive_list(list: Array) -> Array:
	var i := list.size() - 1
	while i >= 0:
		if not is_instance_valid(list[i]) or list[i].is_queued_for_deletion():
			list.remove_at(i)
		i -= 1
	return list

func spawn(n: Node2D, at: Vector2) -> void:
	n.position = at
	caster.world().add_child(n)

func text(at: Vector2, z: float, s: String, col: String, t := 0.9) -> void:
	FloatText.spawn(caster.world(), at, z, s, Color(col), t)

## Web heal(): returns how much was really healed.
func heal(n: float, col := "8fe07a") -> float:
	var s := caster.state()
	if s.hp <= 0 or n <= 0.0:
		return 0.0
	var h := minf(s.max_hp - s.hp, n)
	if h <= 0.0:
		return 0.0
	s.hp += h
	text(player.global_position + Vector2(randf_range(-5, 5), 0), 70.0, "+%d" % int(roundf(h)), col, 1.0)
	return h

## Damage from an ability or creature (web hitFoe).
func hit(o: Node, n: float, dir: Vector2, kb := -1.0) -> void:
	if o != null and o.hp > 0:
		o.magic_hit(maxi(1, int(roundf(n))), dir, kb, player)

func poison(o: Node, dps: float, dur: float, rot := 0.0, burst := 0.0) -> bool:
	if o == null or o.hp <= 0:
		return false
	return o.status.poison(dps, dur, rot, player, burst)

## Web pickFoe(): the closest enemy, preferring the direction the player faces.
func pick_foe(R: float) -> Node:
	var best: Node = null
	var bs := 1e9
	for o in foes():
		var v: Vector2 = o.global_position - player.global_position
		v.y /= AbilityWorld.TILT
		var d := v.length()
		if d > R:
			continue
		var s := d - v.dot(player.facing) / maxf(d, 1.0) * 70.0
		if s < bs:
			bs = s
			best = o
	return best

func face(at: Vector2) -> void:
	if absf(at.x - player.global_position.x) > 4.0:
		player.face_side = 1.0 if at.x > player.global_position.x else -1.0

# ---- casting ----
func cast(id: String, target: Dictionary) -> bool:
	match id:
		"d_wake":
			return _wake(target.get("node"))
		"d_root":
			return _root(target.get("node"))
		"d_spore":
			return _spore(target.get("pos"))
		"d_bloom":
			return _bloom(target.get("pos"))
		"d_thorn":
			return _thorn()
	return false

func wake_ok(o: ForestObject) -> bool:
	return not o.awake and o.kind in ["pine", "round", "bush"] and o.global_position.distance_to(Tom.FOOT) >= 4.0   # not Tom's tree

func wake_target() -> ForestObject:
	var best: ForestObject = null
	var bs := 1e9
	for o in get_tree().get_nodes_in_group("trees"):
		if not wake_ok(o):
			continue
		var v: Vector2 = o.global_position - player.global_position
		v.y /= AbilityWorld.TILT
		var d := v.length()
		if d > num("wake", "range"):
			continue
		var s := d - v.dot(player.facing) / maxf(d, 1.0) * 60.0
		if s < bs:
			bs = s
			best = o
	return best

func _wake(chosen: Variant) -> bool:
	var o: ForestObject = chosen if chosen != null else wake_target()
	if o == null:
		return false
	var kind := "bush" if o.kind == "bush" else "tree"
	var same: Array = alive_list(creatures).filter(func(a): return a.kind == kind)
	while same.size() >= Creatures.limit(caster.state(), kind):
		same.pop_front().die()
	var b := Creatures.base(caster.state(), kind)
	o.set_awake(true)
	Snd.play("rustle", o.global_position)
	Snd.play("crk", o.global_position)
	var a := Creature.new()
	a.powers = self
	a.kind = kind
	a.src = o
	a.max_hp = b["hp"]
	a.hp = b["hp"]
	a.atk0 = b["atk"]
	a.fs = -1.0 if player.global_position.x < o.global_position.x else 1.0
	spawn(a, o.global_position + Vector2(0, 1))
	creatures.append(a)
	face(o.global_position)
	var big := kind == "tree"
	SpellFx.burst(caster.world(), o.global_position, SpellFx.LEAVES, 30 if big else 14, 160.0, 60.0 if big else 20.0)
	SpellFx.burst(caster.world(), o.global_position, SpellFx.DIRT, 14)
	SpellFx.line(caster.world(), "link", player.global_position + Vector2(0, -30), o.global_position + Vector2(0, -50 if big else -14), 0.45)
	caster.ability_xp(num("wake", "xp"))
	return true

func _root(chosen: Variant) -> bool:
	var T: Node = chosen if chosen != null else pick_foe(num("root", "range"))
	if T == null:
		return false
	face(T.global_position)
	var hold := num("root", "hold") + num("root", "hold_r") * rk("d_root", "hold")
	if T.is_big():
		T.status.root_t = maxf(T.status.root_t, hold)
		_grip(T, "big", hold)
	else:
		var secs := num("root", "under") + rk("d_root", "deep")
		var grab := num("root", "grab")
		T.status.root_t = grab
		var g := _grip(T, "grab", secs + grab)
		g.dps = num("root", "dps") / num("root", "dps_secs") * (1.0 + num("root", "dps_r") * rk("d_root", "crush"))
		g.old = num("root", "old") * rk("d_root", "old")
	if rk("d_root", "web") > 0:
		var n := 0
		for o in foes():
			if o == T or n >= 2:
				continue
			if AbilityWorld.dist(o.global_position, T.global_position) < num("root", "web_r"):
				var t := num("root", "web_t")
				o.status.root_t = maxf(o.status.root_t, t)
				_grip(o, "web", t)
				n += 1
	SpellFx.burst(caster.world(), T.global_position, SpellFx.DIRT, 18)
	Snd.play("rock", T.global_position, true)
	Snd.play("crk", T.global_position)
	caster.ability_xp(num("root", "xp"))
	return true

func _grip(o: Node, ph: String, t: float) -> RootGrip:
	var g := RootGrip.new()
	g.powers = self
	g.foe = o
	g.ph = ph
	g.t = t
	g.total = t
	g.thorns = ph == "big" and rk("d_root", "thorn") > 0
	spawn(g, o.global_position)
	roots.append(g)
	return g

func _spore(at: Variant) -> bool:
	var pos := player.global_position + Vector2(player.facing.x * 110.0, player.facing.y * 110.0 * AbilityWorld.TILT)
	if at != null:
		pos = at
		face(pos)
	else:
		var T := pick_foe(num("spore", "range"))
		if T:
			pos = T.global_position
			face(pos)
	while alive_list(clouds).size() >= int(num("spore", "max")):
		clouds.pop_front().queue_free()
	var c := SporeCloud.new()
	c.powers = self
	c.R = num("spore", "R") * (1.0 + num("spore", "R_r") * rk("d_spore", "wide"))
	c.t = num("spore", "dur") + num("spore", "dur_r") * rk("d_spore", "lin")
	c.total = c.t
	c.dps = num("spore", "dps") + rk("d_spore", "vir")
	c.rot = num("spore", "rot") * rk("d_spore", "rot")
	c.choke = rk("d_spore", "choke") > 0
	c.burst = rk("d_spore", "burst") > 0
	c.drift = rk("d_spore", "drift") > 0
	spawn(c, pos)
	clouds.append(c)
	Snd.play("splash", pos)
	Snd.play("rustle", pos)
	SpellFx.line(caster.world(), "pod", player.global_position + Vector2(0, -30), pos + Vector2(0, -10), 0.3)
	return true

func _bloom(at: Variant) -> bool:
	var pos := player.global_position + Vector2(player.facing.x * 34.0, player.facing.y * 34.0 * AbilityWorld.TILT + 6.0)
	if at != null:
		pos = at
	var R := num("bloom", "R") * (1.0 + num("bloom", "R_r") * rk("d_bloom", "rad"))
	var n := int(num("bloom", "pulses") + num("bloom", "pulse_r") * rk("d_bloom", "pulse"))
	var h := num("bloom", "heal") + num("bloom", "heal_r") * rk("d_bloom", "nect")
	for b in alive_list(blooms):
		b.queue_free()
	blooms.clear()
	_flower(pos, R, n, h, num("bloom", "first"), 1.0)
	if rk("d_bloom", "twin") > 0:
		var off := Vector2(-70.0 if player.face_side > 0 else 70.0, 10.0)
		_flower(pos + off, R * num("bloom", "twin_R"), n, h * num("bloom", "twin_heal"), 1.2, 0.7)
	SpellFx.burst(caster.world(), pos, SpellFx.LEAVES, 16, 120.0, 20.0)
	Snd.play("ward", pos)
	return true

func _flower(pos: Vector2, R: float, n: int, h: float, first: float, s: float) -> void:
	var b := BloomFlower.new()
	b.powers = self
	b.R = R
	b.left = n
	b.heal_n = h
	b.next = first
	b.size = s
	spawn(b, pos)
	blooms.append(b)

func _thorn() -> bool:
	caster.start_timer("d_thorn", num("thorn", "dur") + num("thorn", "dur_r") * rk("d_thorn", "last"))
	thorn_xp = 0
	Snd.play("rustle", player.global_position)
	Snd.play("crk", player.global_position)
	SpellFx.burst(caster.world(), player.global_position, SpellFx.LEAVES, 14, 140.0, 40.0)
	caster.ability_xp(num("thorn", "xp"))
	return true

func rot_plant(at: Vector2) -> void:
	while alive_list(rot_plants).size() >= int(num("dec", "max")):
		rot_plants.pop_front().queue_free()
	var t := RotPlant.new()
	t.powers = self
	t.R = num("dec", "R") * (1.0 + num("dec", "R_r") * rk("d_dec", "area"))
	t.t = num("dec", "dur") + num("dec", "dur_r") * rk("d_dec", "life")
	t.total = t.t
	t.dps = num("dec", "dps") + num("dec", "dps_r") * rk("d_dec", "pot")
	spawn(t, at)
	rot_plants.append(t)
	SpellFx.burst(caster.world(), at, SpellFx.DIRT, 6)

## Web bondHeal(): part of the creatures' damage comes back as health.
func bond_heal(n: float, hits: int) -> void:
	if not passive("d_bond") or not player.is_alive():
		return
	var p := num("bond", "pct") + num("bond", "pct_r") * rk("d_bond", "pct")
	if rk("d_bond", "chorus") > 0:
		p += num("bond", "chorus") * maxf(0.0, alive_list(creatures).size() - 1)
	if hits > 1 and rk("d_bond", "sweep") > 0:
		p *= num("bond", "sweep")
	var s := caster.state()
	if rk("d_bond", "low") > 0 and s.hp < s.max_hp * num("bond", "low"):
		p *= 2.0
	_bond += n * p
	if _bond >= 1.0:
		var h := floorf(_bond)
		_bond -= h
		heal(h, "b9f08a")

# ---- aiming ----
func aim_target(kind: String, at: Vector2, R: float) -> Node:
	var best: Node = null
	if kind == "tree":
		var bd := 85.0
		for o in get_tree().get_nodes_in_group("trees"):
			if not wake_ok(o) or AbilityWorld.dist(o.global_position, player.global_position) > R + 20.0:
				continue
			var q := AbilityWorld.dist(o.global_position, at)
			if q < bd:
				bd = q
				best = o
	elif kind == "foe":
		var bd := 95.0
		for o in foes():
			if AbilityWorld.dist(o.global_position, player.global_position) > R + 30.0:
				continue
			var q := AbilityWorld.dist(o.global_position, at)
			if q < bd:
				bd = q
				best = o
	return best

# ---- hooks ----
func on_hurt(n: float) -> Variant:
	return DruidHooks.on_hurt(self, n)

func on_kill(enemy: Node) -> void:
	DruidHooks.on_kill(self, enemy)

func thorn_end() -> void:
	DruidHooks.thorn_end(self)

func _physics_process(dt: float) -> void:
	now += dt
	if passive("d_thorn") or caster.info("d_thorn")["t"] > 0.0:
		if not player.is_alive() or not caster.state().classes.slots.values().has("d_thorn"):
			caster.info("d_thorn")["t"] = 0.0
	if player.is_alive():
		var p := player.global_position
		if trail.is_empty() or AbilityWorld.dist(p, trail.back()[0]) > 26.0:
			trail_seq += 1
			trail.append([p, trail_seq])
			if trail.size() > 90:
				trail.pop_front()
	_regrow()

func _regrow() -> void:
	alive_list(creatures)
	var i := sleeping.size() - 1
	while i >= 0:
		var o: ForestObject = sleeping[i]
		if o.regrow_at > 0.0 and now > o.regrow_at and not creatures.any(func(a): return a.src == o):
			if AbilityWorld.dist(player.global_position, o.global_position) >= num("wake", "regrow_clear"):
				o.regrow_at = 0.0
				o.set_awake(false)
				SpellFx.burst(caster.world(), o.global_position, SpellFx.LEAVES, 10, 100.0, 40.0)
				sleeping.remove_at(i)
		i -= 1
