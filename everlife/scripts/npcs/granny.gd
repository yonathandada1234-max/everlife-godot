class_name Granny
extends Node2D
## The old woman of Frostmore and her cat (web GR, talkGranny, updGranny, drawGranny). Ask after Mitzi,
## hurt her and Granny comes to fetch her home; kill her and Granny bursts.
## story.granny_st: 0 not asked, 1 looking, 2 Mitzi home, 3 gone.

const TILT := 0.78
const INK := Color("2e2418")

var world: ForestWorld
var prio := 25
var button_kind := "talk"
var mode := "sit"
var t := 0.0
var a := 1.0
var say := ""
var say_t := 0.0
var cat: Mitzi
var _home := Vector2.ZERO
var _voiced := false

func _ready() -> void:
	_home = Frostmore.place("granny")
	position = _home
	add_to_group("interactables")
	add_to_group("frost_reset")
	NpcGuard.add(self, 92.0, func(): return mode == "sit")
	var bones := Node2D.new()
	bones.position = Frostmore.place("cat_bones") + Vector2(0, -6)
	bones.draw.connect(func():
		bones.draw_set_transform(Vector2(24, 10))
		MitziArt.bones(bones))
	world.actors.add_child(bones)
	cat = Mitzi.new()
	cat.position = Frostmore.place("cat_bones")
	world.actors.add_child(cat)
	_init_pair()

## A load or a death (web grInit).
func reset() -> void:
	var st := world.story.granny_st
	if st < 2 or (st == 2 and cat.mode != "home") or (st == 3 and mode != "gone"):
		_init_pair()

func _init_pair() -> void:
	mode = "sit"
	position = _home
	t = 0.0
	a = 1.0
	say = ""
	say_t = 0.0
	visible = true
	cat.global_position = Frostmore.place("cat_bones")
	cat.hp = cat.max_hp
	cat.st = "chase"
	cat.cd = 1.0
	cat.kx = 0.0
	cat.ky = 0.0
	cat.fl = 0.0
	cat.dead = 0.0
	cat.ag = 0.0
	cat.walk = 0.0
	cat.foe = null
	cat.handled = false
	cat.status.clear()
	cat.mark_rewarded()
	cat._rewarded = false
	cat.set_mode("lick")
	if world.story.granny_st == 2:
		cat.set_mode("home")
		cat.global_position = _home + Vector2(40, 16)
	elif world.story.granny_st == 3:
		mode = "gone"
		visible = false
		cat.hp = 0
		cat.set_mode("dead")
		cat.mark_rewarded()

# ---- talking ----
func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT).length()

func can_interact(p: Node) -> bool:
	return mode == "sit" and Frostmore.inside(p.global_position) and interact_dist(p) < 90.0

func button_anchor() -> Vector2:
	return global_position + Vector2(0, -110)

func interact(_p: Node) -> void:
	var d: DialogBox = get_tree().get_first_node_in_group("dialog")
	var close := func(): d.close()
	var lines: Dictionary = FrostLayout.data()["granny_talk"]
	match world.story.granny_st:
		0:
			var yes := func():
				world.story.granny_st = 1
				SaveManager.request(get_tree())
				d.close()
			d.show_dialog("Old Woman", lines["ask"], [["I’ll look for him.", yes], ["Not now.", close]])
		1:
			d.show_dialog("Old Woman", lines["waiting"], [["Still looking.", close]])
		_:
			d.show_dialog("Old Woman", lines["thanks"], [["Goodbye.", close]])

func _shout(key: String, secs: float) -> void:
	say = FrostLayout.data()["granny_talk"][key]
	say_t = secs
	_voiced = true
	Snd.say("Old Woman", say)

# ---- the story ----
func _players() -> Array:
	return get_tree().get_nodes_in_group("players").filter(func(p): return p.is_alive())

func _come() -> void:
	var p: Node2D = cat.nearest_player()
	if mode != "sit" or p == null:
		return
	var v := Vector2(cat.global_position.x - p.global_position.x, (cat.global_position.y - p.global_position.y) / TILT).normalized()
	global_position = cat.global_position + Vector2(v.x * 80.0, v.y * 80.0 * TILT)
	if not Frostmore.walk(global_position):
		global_position = cat.global_position + Vector2(-70, 20)
	mode = "come"
	t = 0.0
	a = 0.0
	SpellFx.burst(world.actors, global_position, Stranger.SNOW, 18, 90.0, 30.0)

func _cat_died() -> void:
	if cat.handled:
		return
	cat.handled = true
	cat.set_mode("dead")
	if mode == "gone":
		return
	a = 1.0
	mode = "shock"
	t = 1.5
	_shout("shock", 1.5)

func _explode() -> void:
	mode = "gone"
	visible = false
	world.story.granny_st = 3
	say_t = 0.0
	var at := global_position
	Snd.play("boom", at, true)
	ScreenFx.shake(14.0)
	SpellFx.burst(world.actors, at, [Color("ff9a3c"), Color("f6d35c"), Color("e0552f"), Color("5a4a52")], 60, 280.0, 40.0)
	SpellFx.ring(world.actors, at, 150.0, 0.5, Color("ff9a3c"))
	for p in _players():
		var v := Vector2(p.global_position.x - at.x, (p.global_position.y - at.y) / TILT)
		if v.length() < 170.0:
			p.inv = 0.0
			p.take_damage(v.normalized(), 60.0, 2.2)
	SaveManager.request(get_tree())

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	say_t -= dt
	match cat.mode:
		"lick":
			cat.walk += dt * 3.0
			var near := _players().any(func(p): return Vector2(p.global_position.x - cat.global_position.x, (p.global_position.y - cat.global_position.y) / TILT).length() < 230.0)
			if near or cat.hp < cat.max_hp:
				cat.set_mode("fight")
				cat.st = "chase"
				cat.ag = 8.0
				Snd.play("flesh", cat.global_position, true)
		"fight":
			if cat.hp <= 0:
				_cat_died()
			elif cat.hp < cat.max_hp * 0.25 and mode == "sit":
				_come()
		"follow":
			if cat.hp <= 0:
				_cat_died()
			else:
				cat.fl -= dt
				var v := Vector2(global_position.x + 30.0 - cat.global_position.x, (global_position.y + 14.0 - cat.global_position.y) / TILT)
				var d := v.length()
				if d > 12.0:
					var sp := minf(d * 3.0, 82.0)
					cat.global_position += Vector2(v.x / d * sp * dt, v.y / d * sp * dt * TILT)
					cat.walk += dt * 8.0
					cat.fs = 1.0 if v.x > 0 else -1.0
				cat.st = "chase"
	match mode:
		"come":
			t += dt
			a = minf(1.0, t / 0.6)
			if t > 0.6:
				mode = "stop"
				t = 1.7
				_shout("stop", 2.8)
				cat.set_mode("follow")
				cat.st = "chase"
				cat.kx = 0.0
				cat.ky = 0.0
		"stop":
			t -= dt
			if t <= 0.0:
				mode = "walk"
		"walk":
			var v := Vector2(_home.x - global_position.x, (_home.y - global_position.y) / TILT)
			var d := v.length()
			if d < 6.0:
				global_position = _home
				mode = "sit"
				world.story.granny_st = 2
				cat.set_mode("home")
				cat.global_position = _home + Vector2(40, 16)
				SaveManager.request(get_tree())
			else:
				global_position += Vector2(v.x / d * 75.0 * dt, v.y / d * 75.0 * dt * TILT)
		"shock":
			t -= dt
			if t <= 0.0:
				_explode()

func _process(_dt: float) -> void:
	if visible and ViewUtil.near_view(self, global_position, 200.0):
		queue_redraw()

func _draw() -> void:
	GrannyArt.draw(self, self)
