class_name YetiWarlord
extends YetiWarlordAttacks
## The Yeti Warlord (web YB, updBoss): comes for the player who drove the giant off. Claw flurry, hammer
## throw and a great leap; below half health he is faster. Beaten once, he never returns.
func _enemy_ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 14.0
	cs.shape = circle
	add_child(cs)
	for g in ["bosses", "boss_music", "warlords", "frost_reset"]:
		add_to_group(g)
	max_hp = int(roundf(float(EnemyData.of("bone_king")["hp"]) * float(stats()["hp_mult"])))
	hp = max_hp
	st = "wait" if stand else "fall"
	z = 0.0 if stand else 640.0
	cd = 1.2
	var layer := ScreenLayer.make(self, 2)
	var words := Control.new()
	words.name = "words"
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.draw.connect(_draw_words.bind(words))
	layer.add_child(words)

# ---- what the rest of the game asks a boss ----
func is_boss() -> bool:
	return true

func is_big() -> bool:
	return true

func bar_on() -> bool:
	return on and hp > 0 and Frostmore.inside(global_position) and get_tree().get_nodes_in_group("players").any(func(p): return p.is_alive())

func boss_name() -> String:
	return "Yeti Warlord"

func bar_colors() -> Array:
	return [Color("2f4a5e"), Color("7fc8e6")]

func music_track(p: Node) -> String:
	return "yeti" if bar_on() and Frostmore.inside(p.global_position) else ""

func xp_value() -> float:
	return stats()["xp"]

func class_xp_value() -> float:
	return stats()["xp"]

func hit_kind() -> String:
	return "blood"

func hit_sound() -> String:
	return "flesh"

func hit_scale() -> float:
	return 1.9

## The player came back to life: he is gone, to come again (web ybLeave).
func reset() -> void:
	queue_free()

func _owned(id: String) -> bool:
	return get_tree().get_nodes_in_group("players").any(func(p): return p.state.bag.has(id) or id in p.state.bag.gear.values()) \
			or get_tree().get_nodes_in_group("drops").any(func(d): return d.id == id)

func _drop_loot() -> void:
	_fell = true
	on = false
	say_t = 0.0
	Snd.voice.stop()
	world.story.yeti_boss_dead = true
	var at := global_position
	var n := int(stats()["luz"])
	for j in n:
		DropItem.spawn(get_parent(), at + Vector2((j - (n - 1) / 2.0) * 16.0, 10), "luz")
	for j in 3:
		DropItem.spawn(get_parent(), at + Vector2((j - 1) * 20.0, 12 + j * 4), "fur")
	if not _owned("yhammer"):
		DropItem.spawn(get_parent(), at + Vector2(0, 26), "yhammer")
		for p in get_tree().get_nodes_in_group("players"):
			p.abilities.toast("The Yeti Warlord dropped his hammer.")
	if not _owned("frostc"):
		DropItem.spawn(get_parent(), at + Vector2(36, 40), "frostc")
	ScreenFx.shake(8.0)
	Snd.play("boom", at, true)
	_snow(16, 110.0)
	SaveManager.request(get_tree())

func _shout() -> void:
	st = "shout"
	t = 3.4
	on = true
	say_t = 3.4
	Snd.voice.say(["yb01"], 1.0)

func _process(dt: float) -> void:
	super(dt)
	var words: Control = find_child("words", true, false)
	if words:
		words.queue_redraw()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if hp <= 0:
		dead -= dt
		if _fell and dead <= 49.0:
			queue_free()
		return
	dt = status_dt(dt)
	update_mv()
	fl -= dt
	say_t -= dt
	var p := boss_target(dt) if on else nearest_player()
	if p == null:   # everyone has fallen
		on = false
		if st != "walk":
			st = "walk"
			cd = 1.2
			z = 0.0
			length = 0.0
		return
	var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
	var d := maxf(v.length(), 0.001)
	var u := v / d
	var face := 1.0 if v.x > 0 else -1.0
	var rage := hp < max_hp * 0.5
	var spd := 1.18 if rage else 1.0
	if st == "fall":
		vz += 1900.0 * dt
		z -= vz * dt
		fs = face
		if z <= 0.0:
			z = 0.0
			_shout()
			ScreenFx.shake(14.0)
			Snd.play("yfall", global_position)
			_snow(30, 160.0)
			_around(95.0, 60.0, 1.4)
		return
	if st == "wait":
		fs = face
		if d < 560.0:
			_shout()
		return
	if on and d > 1150.0:
		on = false
		st = "wait"
		hp = max_hp
		global_position = home
		z = 0.0
		say_t = 0.0
		return
	match st:
		"shout":
			fs = face
			t -= dt
			if t <= 0.0:
				st = "walk"
				cd = 0.5
		"walk":
			fs = face
			cd -= dt
			if d > 96.0:
				_move(u, 130.0 * spd, dt)
				walk += dt * 10.0
			if cd <= 0.0:
				_choose(p, d, u, face)
		"cw":
			t -= dt
			ax = u.x
			ay = u.y
			fs = face
			if t <= 0.0:
				st = "cm"
				k = 0
				t = 0.2 if rage else 0.25
				h = false
		"cm":
			_flurry(dt, d, u, face, rage, spd)
		"tw":
			t -= dt
			if t > 0.18:
				ax = u.x
				ay = u.y
			fs = 1.0 if ax > 0 else -1.0
			if t <= 0.0:
				st = "tout"
				length = 0.0
				h_out = false
				h_back = false
				Snd.play("hthrow", global_position)
		"tout", "tback":
			_hammer_flight(dt, rage)
		"lw":
			t -= dt
			fs = face
			if t > 0.25:
				land = p.global_position
			if t <= 0.0:
				st = "lf"
				t = 0.55
				from = global_position
		"lf":
			t -= dt
			var q := minf(1.0, 1.0 - t / 0.55)
			var at := from.lerp(land, q)
			if not AbilityWorld.blocked(self, at):
				global_position = at
			z = sin(q * PI) * 150.0
			fs = 1.0 if land.x > from.x else -1.0
			if t <= 0.0:
				z = 0.0
				st = "lr"
				t = 0.8
				ScreenFx.shake(11.0)
				Snd.play("yland", global_position)
				_snow(28, 190.0)
				_around(105.0, 70.0, 2.8)
		"lr":
			t -= dt
			if t <= 0.0:
				st = "walk"
				cd = 0.7
		_:
			st = "walk"

func _paint() -> void:
	WarlordArt.draw(_batch, self)

## His words over his head (web drawYBSay).
func _draw_words(c: Control) -> void:
	if hp <= 0 or say_t <= 0.0 or not get_tree().get_nodes_in_group("players").any(func(p): return Frostmore.inside(p.global_position)):
		return
	var xf := get_viewport().get_canvas_transform()
	var at: Vector2 = xf * global_position
	var x := clampf(at.x, 120.0, c.size.x - 120.0)
	var y := maxf(54.0, minf(c.size.y - 120.0, at.y - 205.0 * xf.get_scale().y))
	var a := clampf(minf(say_t * 2.0, (3.4 - say_t) * 5.0), 0.0, 1.0)
	var font: Font = MenuStyle.FONT_TEXT
	var tw := font.get_string_size(HOME_LINE, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 24.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color(Color("f6ecd0"), a)
	box.border_color = Color(INK, a)
	box.set_border_width_all(2)
	box.set_corner_radius_all(10)
	c.draw_style_box(box, Rect2(x - tw / 2.0, y, tw, 30))
	c.draw_colored_polygon(PackedVector2Array([Vector2(x - 8, y + 28), Vector2(x, y + 43), Vector2(x + 8, y + 28)]), box.bg_color)
	c.draw_polyline(PackedVector2Array([Vector2(x - 8, y + 29), Vector2(x, y + 43), Vector2(x + 8, y + 29)]), box.border_color, 2.4)
	c.draw_string(font, Vector2(x - tw / 2.0, y + 15 + (font.get_ascent(17) - font.get_descent(17)) / 2.0), HOME_LINE, HORIZONTAL_ALIGNMENT_CENTER, tw, 17, Color(INK, a))
