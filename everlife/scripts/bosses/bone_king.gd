class_name BoneKing
extends EnemyBase
## The Bone King (web B: updB0, bossTarget, resetB, killB). Sits on his throne in the south-east corner,
## rises when a player comes within 260, fights with a chained hammer. Numbers in data/enemies.json.

const HOME := Vector2(4530, 2170)   # web BH = (WW-470, WH-430)

var story: StoryState
var on := false
var sit := 1.0
var rise := 0.0
var sx := 0.0        # where the slam lands
var sy := 0.0
var len := 0.0       # how far the thrown hammer is
var hit_out := false
var hit_back := false
var orbit := 1.0
var hammer := HOME + Vector2(50, 0)
var hammer_z := 0.0
var walking := 0.0   # smoothed "is moving", for the legs
var _prev := {}      # player -> position last tick (to lead throws)
var _vel := Vector2.ZERO
var _look := BoneKingParts.new()

static func n(key: String) -> float:
	return EnemyData.of("bone_king")[key]

func _enemy_ready() -> void:
	home = HOME
	max_hp = int(n("hp"))
	hp = max_hp
	hit_reach = 118.0
	st = "idle"
	cd = 1.5
	add_to_group("bosses")
	add_to_group("boss_music")
	collision_layer = 4
	collision_mask = 0
	_look.boss = self
	get_parent().add_child.call_deferred(_look)

## A loaded game where he is already dead: no rewards again.
func settle() -> void:
	hp = 0
	on = false
	mark_rewarded()
	hammer = global_position + Vector2(60, 14)

func xp_value() -> float:
	return n("xp")

func is_boss() -> bool:
	return true

func shot_radius() -> float:
	return 48.0

func shot_lift() -> float:
	return 20.0

func is_minion() -> bool:
	return false

func hit_scale() -> float:
	return 2.2

func is_big() -> bool:
	return true

func boss_name() -> String:
	return "Bone King"

func bar_on() -> bool:
	return on and hp > 0

func music_track(p: Node2D) -> String:
	return "bone" if bar_on() and not House.inside(p.global_position) and not Frostmore.inside(p.global_position) else ""

# ---- being hit: no knockback, and it wakes him ----
func take_hit(dmg: int, _dir: Vector2) -> void:
	_damage(dmg, false)

func magic_hit(amount: int, _dir: Vector2, _kb: float, who: Node, soft := false) -> void:
	if hp > 0:
		last_hit_by = who
	_damage(amount, soft)

func hit_by_rock(amount: float, _dir: Vector2, _big: bool) -> void:
	_damage(int(amount), false)

func _damage(amount: int, soft: bool) -> void:
	if hp <= 0:
		return
	hp -= amount
	fl = 0.12
	if not soft:
		on = true
	_impact(soft)

func tick_dead(_dt: float) -> bool:
	return hp <= 0   # he never comes back

## Web killB(): the crown falls; 5 Luz bones like every boss.
func _drop_loot() -> void:
	for j in 5:
		DropItem.spawn(get_parent(), global_position + Vector2((j - 2) * 16.0 + randf_range(-3, 3), 10.0 + randf_range(-4, 4)), "luz")
	story.bone_done = true
	on = false
	CrownDrop.spawn(get_parent(), global_position + Vector2(0, 36))
	var h := get_tree().get_first_node_in_group("hud")
	if h:
		h.toast("Boss defeated! Something dropped to the ground...")
	SaveManager.request(get_tree())

## Web resetB(): the fallen player wakes and the King is whole again on his throne.
func on_player_respawn() -> void:
	if hp <= 0 or (on and nearest_player() != null and _dist_from(nearest_player().global_position, HOME) < 680.0):
		return
	global_position = HOME
	hp = max_hp
	on = false
	st = "idle"
	cd = 1.5
	len = 0.0
	sit = 1.0
	rise = 0.0

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	dt = status_dt(dt)
	fl -= dt
	if hp <= 0:
		hammer = global_position + Vector2(60, 14)
		hammer_z = 0.0
		return
	var before := global_position
	_think(dt)
	_place_hammer()
	var moved := global_position.distance_to(before)
	walking += ((1.0 if moved > 0.1 else 0.0) - walking) * 0.15

func _think(dt: float) -> void:
	var q := nearest_player()
	if q == null:   # nobody left standing
		on = false
		st = "idle"
		rise = 0.0
		return
	_vel = (q.global_position - _prev[q]) / dt if _prev.has(q) and dt > 0.0 else Vector2.ZERO
	_prev[q] = q.global_position
	var from_throne := _dist_from(q.global_position, home)
	if not on:
		_go_home(dt, q, from_throne)
		return
	if rise > 0.0:
		rise -= dt
		sit = maxf(0.0, rise / 0.9)
		fs = 1.0 if q.global_position.x > global_position.x else -1.0
		return
	if from_throne > n("leash"):
		on = false
		st = "idle"
		cd = 1.2
		return
	BoneKingMoves.step(self, Allies.pick(get_tree(), global_position, q, Allies.BOSS_REACH, false), dt)
	if st != "idle":
		fs = 1.0 if ax > 0.0 else -1.0

func _go_home(dt: float, q: Node2D, from_throne: float) -> void:
	var v := Vector2(home.x - global_position.x, (home.y - global_position.y) / TILT)
	var d := v.length()
	if d > 18.0:
		global_position += Vector2(v.x / d, v.y / d * TILT) * 95.0 * dt
		walk += dt * 8.0
		fs = 1.0 if v.x > 0.0 else -1.0
		sit = 0.0
	else:
		sit = minf(1.0, sit + dt * 1.6)
		fs = 1.0 if q.global_position.x > global_position.x else -1.0
		if hp < max_hp:
			_heal += dt * 10.0
			if _heal >= 1.0:
				hp = mini(max_hp, hp + int(_heal))
				_heal -= int(_heal)
	if from_throne < n("wake") and d <= 18.0:
		on = true
		rise = 0.9
		st = "idle"
		cd = 1.1

var _heal := 0.0

## Where his aim points after `lead` seconds of the player's movement.
func aim_ahead(q: Node2D, lead: float) -> void:
	var v := q.global_position + _vel * lead - global_position
	v.y /= TILT
	var d := v.normalized() if v.length() > 0.001 else Vector2.RIGHT
	ax = d.x
	ay = d.y

## Web setHam(): where the hammer is for the current move.
func _place_hammer() -> void:
	var a := atan2(ay, ax)
	var h := global_position + Vector2(fs * 52.0, 10.0)
	hammer_z = 0.0
	match st:
		"sweep", "swing":
			var k := 0.0 if st == "sweep" else 1.0 - t / 0.3
			var an := a - 1.5 + 3.0 * k
			h = global_position + Vector2(cos(an) * 95.0, sin(an) * 95.0 * TILT)
			hammer_z = 24.0 if st == "swing" else 14.0
		"slam":
			hammer_z = 85.0 * (1.0 - t / 0.68)
		"slamhit":
			var k := minf(1.0, (0.35 - t) / 0.12)
			h = h.lerp(Vector2(sx, sy), k)
			hammer_z = 85.0 * (1.0 - k)
		"throw":
			hammer_z = 20.0 * (1.0 - t / 0.6)
		"out", "back":
			h = global_position + Vector2(ax * len, ay * len * TILT)
			hammer_z = 22.0
	hammer = h

## Redraw once per frame; the throne, hammer and warnings are drawn by their own nodes.
func _paint() -> void:
	BoneKingArt.body(self)
