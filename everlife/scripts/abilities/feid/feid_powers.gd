class_name FeidPowers
extends Node
## One player's Feidweaver: the five casts and their upkeep (web feid.js). Passives are in feid_passives.gd.

var caster: AbilityCaster
var clone: FeidClone = null
var floating: Array = []          # FloatingObject nodes (Telekinesis)
var hole: BlackHole = null
var shield: ShieldWall
var passives: FeidPassives

var player: Player:
	get:
		return caster.player

func _ready() -> void:
	shield = ShieldWall.new()
	shield.feid = self
	player.add_child.call_deferred(shield)
	passives = FeidPassives.new()
	passives.feid = self
	add_child(passives)

static func num(part: String, key: String) -> float:
	return float(GameData.of("abilities")["feid"][part][key])

func rk(id: String, node: String) -> int:
	return ClassRules.rank(caster.state().classes, id, node)

func passive(id: String) -> bool:
	return Creatures.worn_passive(caster.state(), id)

## Web fwMag(k)
func mag(k: float) -> float:
	return 1.0 + Stats.av(caster.state(), "mag") * k

func foes() -> Array:
	return AbilityWorld.foes(get_tree())

func face_dir(dir: Vector2) -> void:
	player.facing = dir
	if absf(dir.x) > 0.2:
		player.face_side = 1.0 if dir.x > 0 else -1.0

## Web fwHit(): damage plus a little class XP.
func hit(o: Node, n: float, dir: Vector2) -> void:
	if o == null or o.hp <= 0:
		return
	var dmg := maxi(1, int(roundf(n)))
	o.magic_hit(dmg, dir, -1.0, player)
	caster.ability_xp(dmg * 0.4)

## Web fwSz(): 0 small, 1 medium, 2 large, 3 boss (never moved).
func size_of(o: Node) -> int:
	if o.is_boss():
		return 3
	if o.is_big() or o.max_hp >= 100:
		return 2
	return 1 if o.max_hp >= 70 else 0

func movable(o: Node, lv: int) -> bool:
	var z := size_of(o)
	return z == 0 or (z == 1 and lv >= 2) or (z == 2 and lv >= 3)

func cast(id: String, target: Dictionary) -> bool:
	if not player.is_alive():
		return false
	match id:
		"f_clone":
			return _clone()
		"f_tk":
			return _telekinesis(target.get("node"))
		"f_shield":
			return shield.raise()
		"f_push":
			return _push(target.get("dir", player.facing))
		"f_hole":
			return _hole(target.get("pos"))
	return false

# ---- Feid Clone ----
func _clone() -> bool:
	if is_instance_valid(clone):
		clone.unravel()
	var pct := num("clone", "pct") + num("clone", "pctR") * rk("f_clone", "pow")
	clone = FeidClone.new()
	clone.feid = self
	clone.pct = pct
	clone.max_hp = roundf(caster.state().max_hp * pct)
	clone.hp = clone.max_hp
	clone.t = num("clone", "dur") + num("clone", "durR") * rk("f_clone", "dur")
	clone.fs = player.face_side
	clone.facing = player.facing
	clone.position = AbilityWorld.free_near(player, player.global_position, 40.0)
	caster.world().add_child(clone)
	clone.sparks(26)
	Snd.play("ward", clone.position)
	Snd.play("dash")
	caster.ability_xp(6)
	return true

# ---- Telekinesis: small stones, fallen branches and charcoal ----
func reach() -> float:
	return num("tk", "reach") * (1.0 + num("tk", "reachR") * rk("f_tk", "reach"))

func capacity() -> int:
	return mini(4, int(num("tk", "cap")) + rk("f_tk", "cap"))

func liftables() -> Array:
	var list: Array = get_tree().get_nodes_in_group("interactables").filter(func(q): return q is PushStone and not q.big and q.t >= 1.0 and q.position.x > -90000.0)
	list.append_array(get_tree().get_nodes_in_group("drops").filter(func(d): return (d.id == "branch" or d.id == "coal") and not d.is_queued_for_deletion()))
	return list

func held() -> Array:
	return floating.filter(func(f): return is_instance_valid(f) and f.st != "fly")

func _nearest(list: Array, from: Vector2, limit: float) -> Node:
	var best: Node = null
	var bd := limit
	for o in list:
		var d := AbilityWorld.dist(o.global_position, from)
		if d < bd:
			bd = d
			best = o
	return best

## Web fwTkPick(): what the dragged sight points at.
func pick(at: Vector2, R: float) -> Node:
	var me := player.global_position
	var best := _nearest(liftables().filter(func(o): return AbilityWorld.dist(o.global_position, me) <= R + 20.0), at, 62.0)
	if best and held().size() < capacity():
		return best
	if held().is_empty():
		return best
	var foe := _nearest(foes().filter(func(o): return AbilityWorld.dist(o.global_position, me) <= R + 80.0), at, 95.0)
	return foe if foe else best

func _telekinesis(tg: Variant) -> bool:
	var me := player.global_position
	if tg is PushStone or tg is DropItem:
		return _lift(tg)
	if tg != null and tg.hp > 0:
		return _throw(tg)
	# a plain press: throw at the closest enemy if something floats, otherwise lift the closest object
	if not held().is_empty():
		var foe := _nearest(foes(), me, reach() + 60.0)
		if foe:
			return _throw(foe)
	var q := _nearest(liftables(), me, reach())
	if q and held().size() < capacity():
		return _lift(q)
	return false

func _lift(q: Node2D) -> bool:
	if held().size() >= capacity():
		return false
	var cost := caster.cost("f_tk")
	if not caster.has_mana(cost):
		caster.info("f_tk")["nope"] = 0.35
		caster.fail()
		return false
	caster.spend(cost)
	var f := FloatingObject.new()
	f.feid = self
	f.position = q.position
	if q is PushStone:
		f.stone = q
		q.take()
	else:
		f.kind = q.id
		q.remove_from_group("drops")
		q.queue_free()
	caster.world().add_child(f)
	f.sparks(12)
	Snd.play("ward", f.position)
	floating.append(f)
	caster.info("f_tk")["cd"] = num("tk", "lift")
	return true

func _throw(o: Node) -> bool:
	var list := held()
	if list.is_empty():
		return false
	for i in list.size():
		list[i].throw_at(o, i * 0.09)
	Snd.play("dash")
	face_dir(AbilityWorld.toward(player.global_position, o.global_position))
	return true

# ---- Feid Push ----
func push_range() -> float:
	return num("push", "range") * (1.0 + num("push", "rangeR") * rk("f_push", "reach"))

func _push(dir: Vector2) -> bool:
	dir = dir.normalized()
	face_dir(dir)
	var me := player.global_position
	var R := push_range()
	var force := rk("f_push", "force")
	var dm := num("push", "dmg") * (1.0 + num("push", "dmgR") * rk("f_push", "dest")) * mag(num("push", "mag")) * passives.empower()
	var kb := num("push", "kb") * (1.0 + (num("push", "kbR") if force >= 1 else 0.0))
	var arc := num("push", "arc")
	var n := 0
	for o in foes():
		var v := Vector2(o.global_position.x - me.x, (o.global_position.y - me.y) / AbilityWorld.TILT)
		var d := v.length()
		if d > R + (30.0 if o.is_big() else 0.0) or (absf(v.angle_to(dir)) > arc and d > 40.0):
			continue
		var u := v / d if d > 0.0 else dir
		hit(o, dm, u)
		n += 1
		SpellFx.burst(caster.world(), o.global_position, FeidPassives.COLORS, 6, 140.0, 26.0)
		if size_of(o) == 3:
			o.fl = 0.15
		elif movable(o, force):
			o.kx = u.x * kb
			o.ky = u.y * kb * AbilityWorld.TILT
		else:
			o.status.root_t = maxf(o.status.root_t, 0.6 if size_of(o) == 1 else 0.4)
	PushWave.spawn(caster.world(), me, dir.angle(), R, arc)
	Snd.play("boom")
	Snd.play("dash")
	caster.ability_xp(4 + n * 3)
	return true

# ---- Black Hole ----
func _hole(at: Variant) -> bool:
	var me := player.global_position
	if at == null:
		var o := _nearest(foes(), me, num("hole", "aim"))
		if o:
			at = o.global_position
	var pos := me + Vector2(player.facing.x * 150.0, player.facing.y * 150.0 * AbilityWorld.TILT)
	if at != null:
		pos = at
		if absf(pos.x - me.x) > 4.0:
			player.face_side = 1.0 if pos.x > me.x else -1.0
	if is_instance_valid(hole):
		hole.queue_free()
	var grav := rk("f_hole", "grav")
	hole = BlackHole.new()
	hole.feid = self
	hole.dur = num("hole", "dur") + num("hole", "durR") * rk("f_hole", "pers")
	hole.R = num("hole", "R") * (1.0 + (num("hole", "RR") if grav >= 1 else 0.0))
	hole.grav = grav
	hole.dps = num("hole", "dps") * (1.0 + num("hole", "dpsR") * rk("f_hole", "sing")) * mag(num("hole", "mag"))
	hole.position = pos
	caster.world().add_child(hole)
	Snd.play("shade", pos, true)
	Snd.play("ward", pos)
	return true

## Web fwClear(): the path was left or the player fell.
func clear() -> void:
	for f in floating:
		if is_instance_valid(f):
			f.drop(player.global_position + Vector2(randf_range(-15, 15), randf_range(-10, 10)))
	floating.clear()
	if is_instance_valid(clone):
		clone.unravel()
	if is_instance_valid(hole):
		hole.queue_free()
	shield.lower()
	passives.reset()

func _physics_process(dt: float) -> void:
	if caster.state().classes.current != "feid" or not player.is_alive():
		if is_instance_valid(clone) or is_instance_valid(hole) or not floating.is_empty() or shield.on or passives.distorting:
			clear()
		return
	# Telekinesis costs mana for every object held in the air
	var n := held().size()
	if n > 0:
		var c: float = n * float(GameData.of("abilities")["mana"]["tk_hold"]) * dt
		if caster.has_mana(c):
			caster.spend(c)
		else:
			caster.state().mana = 0.0
			caster.fail()
			for f in held():
				floating.erase(f)
				f.drop(f.position)
