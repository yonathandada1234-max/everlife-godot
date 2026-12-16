class_name FeidPowers
extends Node
## One player's Feidweaver: the casts that belong to the player alone (clones, shield, Telekinesis) and what
## they leave in the world (web feid.js). Push and Black Hole are in feid_casts.gd (clones use them too),
## passives in feid_passives.gd / feid_kills.gd, numbers in feid_stats.gd.

var caster: AbilityCaster
var clones: Array = []            # FeidClone nodes
var floating: Array = []          # FloatingObject nodes (Telekinesis)
var hole: BlackHole = null
var shield: ShieldWall
var passives: FeidPassives
var clock := 0.0                  # game time (stops while paused)
var clone_cast_at := 0.0          # the copies take turns: none casts before this
var _tk: Dictionary = {}           # Telekinesis numbers for the objects in the air (refreshed a few times a second)
var _tk_at := 0.0
var orbit_hits: Dictionary = {}   # enemy instance id -> when the orbiting objects may hit it again
var trail: Array = []             # where the player walked while copies were out (they follow it round obstacles)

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
	return FeidStats.base(part, key)

func passive(id: String) -> bool:
	return Creatures.worn_passive(caster.state(), id)

func foes() -> Array:
	return AbilityWorld.foes(get_tree())

func face_dir(dir: Vector2) -> void:
	player.facing = dir
	if absf(dir.x) > 0.2:
		player.face_side = 1.0 if dir.x > 0 else -1.0

## Feid damage to one enemy, plus a little class XP. kb < 0 = the default push; soft = no push (damage over time).
func hit(o: Node, n: float, dir: Vector2, kb := -1.0, soft := false) -> void:
	if o == null or o.hp <= 0:
		return
	var dmg := maxi(1, int(roundf(n * o.status.taken())))
	o.magic_hit(dmg, dir, kb, player, soft)
	caster.ability_xp(dmg * 0.4)

## Feid slow. Great foes shrug off half of it; the strongest slow wins, they are never added up.
func slow(o: Node, pct: float, secs: float) -> void:
	if o.is_boss():
		pct *= 0.5
	if o.status.fws_t <= 0.0:
		o.status.fws_p = 0.0
	o.status.fws_p = maxf(o.status.fws_p, pct)
	o.status.fws_t = maxf(o.status.fws_t, secs)

## Web fwSz(): 0 small, 1 medium, 2 large, 3 boss (never moved).
func size_of(o: Node) -> int:
	if o.is_boss():
		return 3
	if o.is_big() or o.max_hp >= 100:
		return 2
	return 1 if o.max_hp >= 70 else 0

## lv: 0 moves small foes only, 2 medium too, 3 large too.
func movable(o: Node, lv: int) -> bool:
	var z := size_of(o)
	return z == 0 or (z == 1 and lv >= 2) or (z == 2 and lv >= 3)

func nearest(list: Array, from: Vector2, limit: float) -> Node:
	var best: Node = null
	var bd := limit
	for o in list:
		var d := AbilityWorld.dist(o.global_position, from)
		if d < bd:
			bd = d
			best = o
	return best

## Share of a blow the player is spared while Moving Void circles them (never above the 70% cap).
func hole_guard() -> float:
	if is_instance_valid(hole) and hole.follow == player and hole.active():
		return minf(0.7, hole.dr)
	return 0.0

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
			var dir: Vector2 = target.get("dir", player.facing).normalized()
			face_dir(dir)
			FeidCasts.push(self, player.global_position, dir, passives.ability_power())
			return true
		"f_hole":
			return _hole(target.get("pos"))
	return false

# ---- Feid Clone ----
func alive_clones() -> Array:
	clones = clones.filter(func(c): return is_instance_valid(c) and not c.is_queued_for_deletion())
	return clones

func _clone() -> bool:
	for c in alive_clones():
		c.unravel()
	clones = []
	var st := FeidStats.clone(caster.state())
	for i in int(st["count"]):
		var c := FeidClone.new()
		c.feid = self
		c.setup(st, i)
		c.position = AbilityWorld.free_near(player, player.global_position + Vector2([0.0, -44.0, 44.0][i % 3], 8.0 * i), 40.0)
		caster.world().add_child(c)
		c.sparks(26 if i == 0 else 10)
		clones.append(c)
	clone_cast_at = clock + 1.0
	Snd.play("ward", player.global_position)
	Snd.play("dash")
	caster.ability_xp(6)
	return true

# ---- Black Hole ----
func _hole(at: Variant) -> bool:
	var me := player.global_position
	if at == null:
		var o := nearest(foes(), me, num("hole", "aim"))
		if o:
			at = o.global_position
	var pos := me + Vector2(player.facing.x * 150.0, player.facing.y * 150.0 * AbilityWorld.TILT)
	if at != null:
		pos = at
		if absf(pos.x - me.x) > 4.0:
			player.face_side = 1.0 if pos.x > me.x else -1.0
	FeidCasts.hole(self, pos, player, passives.ability_power())
	return true

func tk_now() -> Dictionary:
	if _tk.is_empty() or clock >= _tk_at:
		_tk_at = clock + 0.25
		_tk = FeidStats.tk(caster.state())
	return _tk

# ---- Telekinesis: small stones, fallen branches and charcoal ----
func reach() -> float:
	return FeidStats.tk(caster.state())["reach"]

func push_range() -> float:
	return FeidStats.push(caster.state())["range"]

func liftables() -> Array:
	var list: Array = get_tree().get_nodes_in_group("interactables").filter(func(q): return q is PushStone and not q.big and q.t >= 1.0 and q.position.x > -90000.0)
	list.append_array(get_tree().get_nodes_in_group("drops").filter(func(d): return (d.id == "branch" or d.id == "coal") and not d.is_queued_for_deletion()))
	return list

func held() -> Array:
	return floating.filter(func(f): return is_instance_valid(f) and f.st != "fly")

## Carrying slots in use (a heavy stone takes two).
func load_now() -> int:
	var n := 0
	for f in held():
		n += f.weight
	return n

func _weight(q: Node, st: Dictionary) -> int:
	return 2 if q is PushStone and float(st["heavy"]) > 0.0 else 1

func _fits(q: Node, st: Dictionary) -> bool:
	return load_now() + _weight(q, st) <= int(st["cap"])

## Web fwTkPick(): what the dragged sight points at.
func pick(at: Vector2, R: float) -> Node:
	var me := player.global_position
	var st := FeidStats.tk(caster.state())
	var best := nearest(liftables().filter(func(o): return AbilityWorld.dist(o.global_position, me) <= R + 20.0), at, 62.0)
	if best and _fits(best, st):
		return best
	if held().is_empty():
		return best
	var foe := nearest(foes().filter(func(o): return AbilityWorld.dist(o.global_position, me) <= R + 80.0), at, 95.0)
	return foe if foe else best

func _telekinesis(tg: Variant) -> bool:
	var me := player.global_position
	if tg is PushStone or tg is DropItem:
		return _lift(tg)
	if tg != null and tg.hp > 0:
		return _throw(tg)
	# a plain press: throw at the closest enemy if something floats, otherwise lift the closest object
	var R := reach()
	if not held().is_empty():
		var foe := nearest(foes(), me, R + 60.0)
		if foe:
			return _throw(foe)
	var q := nearest(liftables(), me, R)
	if q:
		return _lift(q)
	return false

func _lift(q: Node2D) -> bool:
	var st := FeidStats.tk(caster.state())
	if not _fits(q, st):
		return false
	var heavy := _weight(q, st) == 2
	var cost: int = int(st["heavy_cost"]) if heavy else caster.cost("f_tk")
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
		f.wear = 4 if q.id == "branch" else 3
		q.remove_from_group("drops")
		q.queue_free()
	f.weight = 2 if heavy else 1
	caster.world().add_child(f)
	f.sparks(12)
	Snd.play("ward", f.position)
	floating.append(f)
	caster.info("f_tk")["cd"] = num("tk", "lift")
	passives.on_cast()
	return true

func _throw(o: Node) -> bool:
	var list := held()
	if list.is_empty():
		return false
	for i in list.size():
		list[i].throw_at(o, i * 0.09)
	Snd.play("dash")
	face_dir(AbilityWorld.toward(player.global_position, o.global_position))
	passives.on_cast()
	return true

## Web fwClear(): the path was left or the player fell.
func clear() -> void:
	for f in floating:
		if is_instance_valid(f):
			f.drop(player.global_position + Vector2(randf_range(-15, 15), randf_range(-10, 10)))
	floating.clear()
	for c in alive_clones():
		c.unravel()
	clones = []
	trail.clear()
	if is_instance_valid(hole):
		hole.queue_free()
	shield.lower()
	orbit_hits.clear()
	passives.reset()
	passives.clear_buffs()

func _physics_process(dt: float) -> void:
	if caster.state().classes.current != "feid" or not player.is_alive():
		if not clones.is_empty() or is_instance_valid(hole) or not floating.is_empty() or shield.on or passives.busy():
			clear()
		return
	if DialogBox.is_open:
		return
	clock += dt
	if not clones.is_empty() and (trail.is_empty() or AbilityWorld.dist(player.global_position, trail.back()) > 26.0):
		trail.append(player.global_position)   # copies follow these round obstacles
		if trail.size() > 45:
			trail.pop_front()
	# holding anything in the air costs a steady trickle of mana
	if not floating.is_empty() and not held().is_empty():
		var c: float = float(GameData.of("abilities")["mana"]["tk_hold"]) * dt
		if caster.has_mana(c):
			caster.spend(c)
		else:
			caster.state().mana = 0.0
			caster.fail()
			for f in held():
				floating.erase(f)
				f.drop(f.position)
