class_name Animal
extends Node2D
## A rabbit or a deer of the forest (web ANIM, updAnimal, dmgAnimal): wanders by day, sleeps at night,
## runs from people (the Fawn Charm calms the deer) and leaves meat behind.

const TILT := 0.78
const INK := Color("2e2418")

var deer := false
var buck := false
var world: ForestWorld
var wildlife: Wildlife
var hp := 10
var max_hp := 10
var fs := 1.0
var st := "idle"
var t := 0.0
var fl := 0.0
var walk := 0.0
var sleep := false
var moving := false
var burnt := false          # killed by fire: the meat comes cooked
var _to := Vector2.ZERO
var _knock := Vector2.ZERO
var _phase := randf()

# the same hooks the melee swing uses on enemies
var hit_reach := 68.0
var quiet_hit := false
var last_hit_by: Node = null
var status := EnemyStatus.new()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	Smooth.on(self)
	add_to_group("animals")
	max_hp = 30 if deer else 10
	hp = max_hp
	hit_reach = 80.0 if deer else 68.0
	fs = 1.0 if randf() < 0.5 else -1.0
	t = randf() * 2.0
	_to = position

func take_hit(dmg: int, dir: Vector2) -> void:
	hurt(dmg, dir, last_hit_by)

func magic_hit(n: int, dir: Vector2, _kb: float, who: Node, _soft := false) -> void:
	hurt(n, dir, who)

func hit_by_rock(n: float, dir: Vector2, _big: bool) -> void:
	hurt(int(n), dir, null)

func hurt(dmg: int, dir: Vector2, who: Node, fire := false) -> void:
	if hp <= 0:
		return
	hp -= dmg
	fl = 0.15
	_knock = Vector2(dir.x, dir.y * TILT) * 230.0
	st = "flee"
	t = 2.5
	sleep = false
	burnt = fire
	HitFx.hit_animal(self, dmg, dir.normalized(), deer, fire and dir == Vector2.ZERO)
	if quiet_hit:
		quiet_hit = false
	else:
		Snd.play("flesh", global_position)
	if hp <= 0:
		_die(who)

func _die(who: Node) -> void:
	if is_instance_valid(who) and who.is_in_group("players"):
		Progression.gain_xp(who, 5.0 if deer else 2.0)
	var n := 2 if deer else 1
	var meat := ("cdmeat" if burnt else "dmeat") if deer else ("cmeat" if burnt else "meat")
	for j in n:
		DropItem.spawn(get_parent(), global_position + Vector2((j - (n - 1) / 2.0) * 18.0, 4.0), meat)
	wildlife.gone(deer)
	queue_free()

func _player() -> Node2D:
	var best: Node2D = null
	var bd := 1e9
	for p in get_tree().get_nodes_in_group("players"):
		if not p.is_alive():
			continue
		var d := global_position.distance_to(p.global_position)
		if d < bd:
			bd = d
			best = p
	return best

func _move(dir: Vector2, speed: float, dt: float) -> bool:
	var sx := position.x + dir.x * speed * dt
	var sy := position.y + dir.y * speed * dt * TILT
	var ok := false
	if sx > 30.0 and sx < world.WW - 30.0 and not AbilityWorld.blocked(self, Vector2(sx, position.y)):
		position.x = sx
		ok = true
	if sy > 30.0 and sy < world.WH - 30.0 and not AbilityWorld.blocked(self, Vector2(position.x, sy)):
		position.y = sy
		ok = true
	if absf(dir.x) > 0.15:
		fs = 1.0 if dir.x > 0.0 else -1.0
	walk += dt * (17.0 if speed > 100.0 else 9.0)
	return ok

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	dt = status.cold_dt(self, dt)
	if dt <= 0.0:
		return
	fl -= dt
	if _knock != Vector2.ZERO:
		var to := position + _knock * dt
		if not AbilityWorld.blocked(self, to):
			position = to
		_knock *= pow(0.01, dt)
		if _knock.length() < 1.0:
			_knock = Vector2.ZERO
	var night := DayNight.night > 0.7
	var p := _player()
	var away := Vector2.ZERO
	var d := 1e9
	var calm := false
	if p:
		away = Vector2(position.x - p.global_position.x, (position.y - p.global_position.y) / TILT)
		d = maxf(away.length(), 1.0)
		away /= d
		calm = deer and p.state.bag.is_worn("fawn")
	var scare := (220.0 if deer else 140.0) * (0.45 if night else 1.0)
	if p and d < scare and st != "flee" and not calm:
		st = "flee"
		t = 2.0 + randf()
	sleep = false
	moving = false
	if st == "flee":
		t -= dt
		var speed := 190.0 if deer else 175.0
		moving = true
		if not _move(away, speed, dt):
			_move(Vector2(-away.y, away.x), speed, dt)
		if t <= 0.0 and (d > scare or calm):
			st = "idle"
			t = 1.0 + randf() * 2.0
	elif night:
		sleep = true
		st = "idle"
	elif st == "walk":
		var v := Vector2(_to.x - position.x, (_to.y - position.y) / TILT)
		var left := v.length()
		t -= dt
		if left < 8.0 or t <= 0.0:
			st = "idle"
			t = 1.5 + randf() * 3.0
		else:
			moving = true
			if not _move(v / left, 40.0 if deer else 45.0, dt):
				t = 0.0
	else:
		t -= dt
		if t <= 0.0:
			var an := randf() * TAU
			var rr := 60.0 + randf() * 150.0
			if calm and d < 320.0 and randf() < 0.45:   # a charmed deer comes to say hello
				_to = p.global_position + Vector2(cos(an) * 48.0, sin(an) * 48.0 * TILT)
			else:
				_to = position + Vector2(cos(an) * rr, sin(an) * rr * TILT)
			st = "walk"
			t = 4.0

func _process(_dt: float) -> void:
	Smooth.step(self)
	if not Mobile.rest() and ViewUtil.near_view(self, global_position, 80.0):
		queue_redraw()

func _paint() -> void:
	if deer:
		AnimalArt.deer(_batch, Vector2.ZERO, buck, sleep, moving, fl > 0.0, walk, fs)
	else:
		AnimalArt.rabbit(_batch, sleep, moving, fl > 0.0, walk, fs)
	if sleep:
		var z := fmod(Time.get_ticks_msec() / 1400.0 + _phase, 1.0)
		var at := Vector2(-14 + 6 + z * 8.0, -28 - z * 14.0)
		_batch.draw_string_outline(MenuStyle.FONT_TEXT, at, "z", HORIZONTAL_ALIGNMENT_CENTER, 28, 15, 3, Color(INK, 1.0 - z))
		_batch.draw_string(MenuStyle.FONT_TEXT, at, "z", HORIZONTAL_ALIGNMENT_CENTER, 28, 15, Color(Color("f3e8c6"), 1.0 - z))
	if hp < max_hp:
		var y := -60.0 if deer else -34.0
		_batch.draw_rect(Rect2(-15, y - 2, 30, 8), INK)
		_batch.draw_rect(Rect2(-13, y, 26, 4), Color("6b3a3a"))
		_batch.draw_rect(Rect2(-13, y, 26.0 * maxi(0, hp) / max_hp, 4), Color("cf4b3a"))
