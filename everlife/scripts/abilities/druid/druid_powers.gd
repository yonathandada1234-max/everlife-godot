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
var thorn_stored := 0.0   # Thorn Explosion: damage taken while the armor holds
var pool := 0.0           # Eternal Growth: stacks waiting for a creature
var auras: DruidAuras

var player: Player:
	get:
		return caster.player

func _ready() -> void:
	auras = DruidAuras.new()
	auras.dp = self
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
func hit(o: Node, n: float, dir: Vector2, kb := -1.0, summon := false) -> void:
	if o != null and o.hp > 0:
		o.magic_hit(maxi(1, int(roundf(n * o.status.taken(summon)))), dir, kb, player)

func poison(o: Node, dps: float, dur: float) -> bool:
	if o == null or o.hp <= 0:
		return false
	return o.status.poison(dps, dur, 0.0, player)

## Extra attack from the plants and the thorns (added to the other attack bonuses). `physical`: not a Magic weapon.
func attack_bonus(physical: bool) -> float:
	return auras.attack_bonus(physical)

func attack_speed_bonus() -> float:
	return auras.war_aspd()

## Overgrowth's bonus to the summons.
func over_dmg() -> float:
	return auras.over_dmg()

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
			return WakeCast.cast(self, target.get("node"))
		"d_root":
			return RootCast.cast(self, target.get("node"))
		"d_spore":
			return SporeCast.cast(self, target.get("pos"))
		"d_bloom":
			return BloomCast.cast(self, target.get("pos"))
		"d_thorn":
			return _thorn()
	return false

func _thorn() -> bool:
	var st := DruidStats.thorn(caster.state())
	caster.start_timer("d_thorn", st["dur"])
	thorn_xp = 0
	thorn_stored = 0.0
	Snd.play("rustle", player.global_position)
	Snd.play("crk", player.global_position)
	SpellFx.burst(caster.world(), player.global_position, SpellFx.LEAVES, 14, 140.0, 40.0)
	caster.ability_xp(num("thorn", "xp"))
	return true

## A Decomposition zone (poison, or healing with Cycle of Life); the oldest goes when there are too many.
func rot_zone(at: Vector2, R: float, dur: float, dps: float, st: Dictionary) -> RotPlant:
	while alive_list(rot_plants).size() >= int(num("dec", "max")):
		rot_plants.pop_front().queue_free()
	var t := RotPlant.new()
	t.powers = self
	t.R = R
	t.t = dur
	t.total = dur
	t.dps = dps
	t.slow = st["slow"]
	t.heal = st["heal"] if st["spec"] == "cycle" else 0.0
	spawn(t, at)
	rot_plants.append(t)
	SpellFx.burst(caster.world(), at, SpellFx.DIRT, 6)
	return t

## The class was reset: everything it grew leaves at once.
func clear() -> void:
	for c in alive_list(creatures).duplicate():
		c.die()
	for list in [roots, clouds, blooms, rot_plants]:
		for n in alive_list(list):
			n.queue_free()
		list.clear()
	caster.info("d_thorn")["t"] = 0.0
	pool = 0.0

# ---- aiming ----
func aim_target(kind: String, at: Vector2, R: float) -> Node:
	var best: Node = null
	if kind == "tree":
		var bd := 85.0
		for o in get_tree().get_nodes_in_group("trees"):
			if not WakeCast.wake_ok(self, o) or AbilityWorld.dist(o.global_position, player.global_position) > R + 20.0:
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

## A weapon blow of the Druid landed (Mutual Bond).
func on_weapon_hit(dealt: float) -> void:
	auras.weapon_hit(dealt)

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
	auras.tick(dt)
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
