class_name EnemyBase
extends CharacterBody2D
## Shared enemy logic: HP, hit/knockback, death + respawn, nearest-player targeting, HP bar.
## Targets are always the nearest living node in group "players" (co-op ready).

const TILT := 0.78
const RESPAWN_TIME := 60.0        # web: dead = 60
const RESPAWN_BLOCK_DIST := 520.0 # web: respawns only if the player is farther than this from home
const INK := Color("2e2418")
const BONE := Color("e8e0c8")

var max_hp := 50
var hp := 50
var st := ""
var t := 0.0
var cd := 0.0
var fl := 0.0     # hit flash
var kx := 0.0
var ky := 0.0
var dead := 0.0
var fs := -1.0
var walk := 0.0
var ax := 1.0
var ay := 0.0
var ag := 0.0     # aggro timer (6 s after being hit)
var dmm := 1.0    # damage multiplier (1.1 in the first world)
var mvb := 0.0    # smoothed "is moving" (web aMv)
var home := Vector2.ZERO
var target: Node2D
var foe: Node2D          # web o.foe: the bandit, if the bandit hit this enemy
var soft_hit := 0        # web o._soft / o._pz: 1 = burning, 2 = poison (see HitFx)
var quiet_hit := false    # the weapon sample already covered this blow
var hit_reach := 80.0    # player melee reach before the fists factor
var _aph := 0.0
var _last := Vector2.ZERO

## Bosses (web isBoss): never pushed around, and worth more class XP.
var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.round_caps = true
	_paint()
	_batch.flush()
	_batch = self

## What this enemy looks like (subclasses draw here, into _batch).
func _paint() -> void:
	pass

func is_boss() -> bool:
	return false

## Web clsKill: o.xp, else 120 for a boss, else 10. Bosses set no o.xp there, so they all count 120.
func class_xp_value() -> float:
	return 120.0 if is_boss() else xp_value()

## Kill rewards go to the player who landed the last blow. Deaths caused by the bandit or skeletons give nothing (web _byBN/_bySk).
var status := EnemyStatus.new()   # rooted / slowed / poisoned / underground
var last_hit_by: Node = null
var _rewarded := false
var _tint_t := 0.0     # a short colour wash after a special hit (HitSplash)
var _tint_t0 := 1.0
var _tint := Color.WHITE
var no_loot := false   # felled by a townsperson (NpcGuard): nothing to farm

func xp_value() -> float:
	return 10.0

func _check_kill() -> void:
	if hp > 0:
		_rewarded = false
		return
	if _rewarded:
		return
	_rewarded = true
	status.sober()
	if not no_loot:
		_drop_loot()
	var by_player := is_instance_valid(last_hit_by) and last_hit_by.is_in_group("players")
	if by_player:
		Progression.on_kill(last_hit_by, self)
	last_hit_by = null
	for p in get_tree().get_nodes_in_group("players"):
		p.abilities.on_kill(self, by_player)

## What flies off this body (web TR: k and s).
func hit_kind() -> String:
	return "bone"

func hit_scale() -> float:
	return 1.0

## What a blow on this body sounds like (web impact()).
func hit_sound() -> String:
	return "bone"

func _impact(soft := false) -> void:
	soft_hit = 1 if soft else 0
	if quiet_hit:
		quiet_hit = false
		return
	Snd.play("crk" if soft else hit_sound(), global_position, hp <= 0 or is_big())

## A save says this one is already dead: no rewards for it.
func mark_rewarded() -> void:
	_rewarded = true

## Web: every skeleton leaves Luz bones behind, whoever killed it (now and then two).
func _drop_loot() -> void:
	var n := 2 if randf() < 0.2 else 1
	for j in n:
		DropItem.spawn(get_parent(), global_position + Vector2((j - (n - 1) / 2.0) * 16.0 + randf_range(-3, 3), 10.0 + randf_range(-4, 4)), "luz")

func tint(col: Color, time: float) -> void:
	_tint = col
	_tint_t = time
	_tint_t0 = maxf(time, 0.01)
	self_modulate = col

## Redraw once per rendered frame (not per physics tick), and only when on screen.
func _process(_dt: float) -> void:
	if _tint_t > 0.0:
		_tint_t -= _dt
		self_modulate = Color.WHITE.lerp(_tint, clampf(_tint_t / _tint_t0, 0.0, 1.0)) if _tint_t > 0.0 else Color.WHITE
	Smooth.step(self)
	_check_kill()
	if ViewUtil.near_view(self, global_position, 260.0):
		queue_redraw()

func _ready() -> void:
	add_to_group("enemies")
	Smooth.on(self)
	home = global_position
	_last = global_position
	_aph = randf() * 9.0
	hp = max_hp
	_enemy_ready()

func _enemy_ready() -> void:
	pass

func anim_t() -> float:
	return Time.get_ticks_msec() / 1000.0 + _aph

func _dist(p: Vector2) -> float:
	return Vector2(p.x - global_position.x, (p.y - global_position.y) / TILT).length()

func _dist_from(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()

func nearest_player() -> Node2D:
	var best: Node2D = null
	var bd := 1e9
	for p in get_tree().get_nodes_in_group("players"):
		if p.has_method("is_alive") and not p.is_alive():
			continue
		var d := _dist(p.global_position)
		if d < bd:
			bd = d
			best = p
	return best

## How near an arrow or bolt has to pass, and how high above the feet (web o.hr).
func shot_radius() -> float:
	return 26.0

func shot_lift() -> float:
	return 0.0

## Large enemies and bosses (web isBig).
func is_big() -> bool:
	return false

## Rooted / slowed enemies get less time (web icD()). Every enemy passes its dt through this.
func status_dt(dt: float) -> float:
	var k := status.tick(self, dt)
	if status.drunk_t > 0.0 and k > 0.0:
		_stagger(k)
	return k

## Drunk: it weaves from side to side across its own path.
func _stagger(dt: float) -> void:
	var aim: Node2D = target if is_instance_valid(target) else nearest_player()
	if aim == null:
		return
	var to := aim.global_position - global_position
	var w: Dictionary = Ammo.of("warrow")["wine"]
	slide(Vector2(-to.y, to.x).normalized() * sin(status.drunk_t * 7.0) * float(w["boss_sway" if is_boss() else "sway"]) * dt)

## Whom a drunk foe lashes out at: the nearest other hostile creature, or null if it is alone.
func drunk_foe() -> Node2D:
	var best: Node2D = null
	var bd := float(Ammo.of("warrow")["wine"]["reach"])
	for o in AbilityWorld.foes(get_tree()):
		if o == self or o.hp <= 0 or o.status.under or not o.visible or o is FrostAnimal or (o.is_in_group("bandit") and not o.hostile):
			continue
		var d := _dist(o.global_position)
		if d < bd:
			bd = d
			best = o
	return best

func go_under() -> void:
	status.under = true
	visible = false
	collision_layer = 0

func surface() -> void:
	if not status.under:
		return
	status.under = false
	status.root_t = 0.0
	if hp > 0:
		Snd.play("rock", global_position)
	kx = 0.0
	ky = 0.0
	visible = true
	collision_layer = 4

## Damage from an ability or a summon. kb < 0 = the default push; soft = roots / poison (no push, no interrupt).
func magic_hit(n: int, dir: Vector2, kb: float, who: Node, soft := false) -> void:
	if hp <= 0:
		return
	last_hit_by = who
	hp -= n
	fl = 0.15
	ag = 6.0
	if not soft:
		var k := kb if kb >= 0.0 else 220.0
		kx = dir.x * k
		ky = dir.y * k * TILT
	if hp <= 0:
		dead = RESPAWN_TIME
	_impact(soft)
	if not soft:
		_on_hit()

## Central action: receive a hit from a player (melee).
func take_hit(dmg: int, dir: Vector2) -> void:
	if hp <= 0:
		return
	hp -= dmg
	fl = 0.15
	kx = dir.x * 260.0
	ky = dir.y * 260.0 * TILT
	ag = 6.0
	if hp <= 0:
		dead = RESPAWN_TIME
	_impact()
	_on_hit()

## The bandit hits this enemy (web hitAny(...,'bn')): flat damage, knockback 220, and it now fights the bandit.
func hit_by_bandit(n: float, dir: Vector2, who: Node) -> void:
	last_hit_by = null
	if hp <= 0 or status.under:
		return
	hp -= int(n)
	fl = 0.15
	kx = dir.x * 220.0
	ky = dir.y * 220.0 * TILT
	ag = 6.0
	foe = who
	if hp <= 0:
		dead = RESPAWN_TIME
	_impact()
	_on_hit()

## A rolling stone hits this enemy (web rockHits -> hitAny(...,'p'), then knockback 360 / big 520).
func hit_by_rock(n: float, dir: Vector2, is_big: bool) -> void:
	if hp <= 0 or status.under:
		return
	hp -= int(n)
	fl = 0.15
	var kb := 520.0 if is_big else 360.0
	kx = dir.x * kb
	ky = dir.y * kb * TILT
	ag = 6.0
	if hp <= 0:
		dead = RESPAWN_TIME
	_impact()
	_on_hit()

## Web skTarget(): the bandit if it hit us and is within 380, otherwise the nearest player or summon.
var _boss_t: Node2D
var _boss_wait := 0.0

## Web bossPick(): a great foe may turn on a summon, and keeps to its choice for 2.5 seconds.
func boss_target(dt: float) -> Node2D:
	if status.drunk_t > 0.0:
		var other := drunk_foe()
		if other:
			return other
	var p := nearest_player()
	if p == null:
		return null
	if _boss_wait > 0.0 and is_instance_valid(_boss_t) and (_boss_t.is_alive() if _boss_t.has_method("is_alive") else _boss_t.hp > 0):
		_boss_wait -= dt
		return _boss_t
	_boss_t = Allies.pick(get_tree(), global_position, p, Allies.BOSS_REACH, false)
	_boss_wait = 2.5
	return _boss_t

func pick_target() -> Node2D:
	if status.drunk_t > 0.0:
		var other := drunk_foe()
		if other:
			return other
	if foe != null and is_instance_valid(foe) and foe.hp > 0 and _dist(foe.global_position) < 380.0:
		return foe
	foe = null
	var pick := Allies.pick(get_tree(), global_position, nearest_player(), Allies.REACH, not is_boss())
	if ag <= 0.0 and not is_boss():   # a foe nobody has angered may go for a townsperson
		var npc := NpcGuard.pick(global_position, pick)
		if npc:
			return npc
	return pick

## Damage dealt to the bandit by this enemy's melee/arrows (web dmgBN with sk=true).
func hurt_target(q: Node2D, dir: Vector2, knock: float, n_mult: float, flat: float) -> void:
	if q is NpcGuard:
		q.struck()
	elif q.has_method("take_damage"):
		q.take_damage(dir, knock, n_mult)
	elif q.has_method("bandit_damage"):
		q.bandit_damage(dir.angle(), 200.0, flat, true)
	elif q.is_in_group("allies"):
		Allies.hurt(q, dir, dmm)
	elif q is EnemyBase and q != self:   # a drunken blow (nobody earns anything from it)
		q.magic_hit(maxi(1, int(flat)), dir, 220.0, null)

func _on_hit() -> void:
	pass

func _on_respawn() -> void:
	pass

func slide(v: Vector2) -> void:
	move_and_collide(Vector2(v.x, 0.0))
	move_and_collide(Vector2(0.0, v.y))

func blocked_at(offset: Vector2) -> bool:
	return test_move(global_transform, offset)

## Returns true while dead (and handles the respawn timer).
func tick_dead(dt: float) -> bool:
	if hp > 0:
		return false
	dead -= dt
	if dead <= 0.0:
		var near := false
		for p in get_tree().get_nodes_in_group("players"):
			if _dist_from(p.global_position, home) <= RESPAWN_BLOCK_DIST:
				near = true
		if not near:
			global_position = home
			hp = max_hp
			kx = 0.0
			ky = 0.0
			ag = 0.0
			status.clear()
			no_loot = false
			_on_respawn()
	return true

func tick_knock(dt: float) -> void:
	fl -= dt
	ag -= dt
	slide(Vector2(kx, ky) * dt)
	var dk := pow(0.01, dt)
	kx *= dk
	ky *= dk

func update_mv() -> void:
	var moved := global_position.distance_to(_last)
	_last = global_position
	mvb += ((1.0 if moved > 0.1 else 0.0) - mvb) * 0.15

func draw_dead_pile() -> void:
	var al := clampf(dead, 0.0, 1.0)
	var col := Color(BONE, al)
	_batch.draw_colored_polygon(PackedVector2Array([Vector2(-12, -3), Vector2(-4, -7), Vector2(6, -4), Vector2(12, -2), Vector2(4, 1), Vector2(-8, 1)]), col)
	_batch.draw_circle(Vector2(-2, -8), 5, col)

func draw_shadow(rx: float) -> void:
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, rx, Color(INK, 0.22))
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

func draw_bar(y_top: float) -> void:
	_batch.draw_rect(Rect2(-17, y_top, 34, 9), INK)
	_batch.draw_rect(Rect2(-15, y_top + 2, 30, 5), Color("6b3a3a"))
	_batch.draw_rect(Rect2(-15, y_top + 2, 30.0 * hp / max_hp, 5), Color("cf4b3a"))
