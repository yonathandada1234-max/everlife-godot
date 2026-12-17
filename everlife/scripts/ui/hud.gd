class_name Hud
extends Control
## HUD for ONE local player: HP bar (web drawHP/bar), attack button (bottom-right), "You fell..." text.

@export var player_path: NodePath
var player: Node
var ghost := 1.0
var _toast := ""
var _toast_t := 0.0
var _fade := 0.0      # web FADE: the screen comes back from black after a door
var _finger := -1
var _dash_finger := -1
var _fps_t := 0.0
var _fps_log := OS.get_cmdline_user_args().has("--fpslog")
var _talk: Node = null  # what the interact button currently offers
var _shown := Vector4i()   # what was on screen at the last paint
var _moving := false
const INK := Color("2e2418")

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("hud")
	add_to_group("layout_users")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	player = get_node_or_null(player_path)
	var title := AreaTitle.new()
	var fx := ScreenFx.new()
	fx.player = player
	add_child(fx)
	add_child(FrameStats.new())   # frame time line at the top
	add_child(BossBar.new())
	add_child(title)
	title.show_title("forest", 0.4)
	var wmap := WorldMap.new()
	wmap.player = player
	var shop := ShopScreen.new()
	var pause := PauseMenu.new()
	pause.player = player
	add_child(pause)
	var quick := QuickButtons.new()
	quick.player = player
	add_child(quick)
	var ab := AbilityButtons.new()
	ab.player = player
	add_child(ab)
	add_child(wmap)   # its button is a HUD button; its screen has its own layer above everything
	var top := CanvasLayer.new()   # the shop covers the HUD buttons too
	top.layer = 5
	add_child(top)
	top.add_child(shop)

func _btn_center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("atk", Vector2(s.x - 58, s.y - 70), s)  # web: bA() = {x:W-58, y:H-70, r:38}

func _lock_center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("lock", Vector2(s.x - 50, s.y - 140), s)  # web: bLk() = {x:W-50, y:H-140, r:19}

## web talkBtnPos(): the button floats over the thing you can talk to / push (clamped to the screen).
func _talk_center() -> Vector2:
	var s := get_viewport_rect().size
	var sp: Vector2 = _talk.get_viewport().get_canvas_transform() * _talk.button_anchor()   # the world has its own view (WorldView), the same size in game units
	var m := 40.0 * Mobile.ui_k()
	return Vector2(clampf(sp.x, m, s.x - m), clampf(sp.y, m, s.y - m))

func _draw_talk() -> void:
	var c := _talk_center()
	ControlLayout.scale_around(_batch, c, Mobile.ui_k())
	var ok := true
	if _talk.button_kind == "crystal":   # web drawCrBtn()
		_draw_crystal(c)
		return
	if _talk.button_kind == "enchant":   # web drawEtBtn()
		_draw_enchant(c)
		return
	if _talk.button_kind == "chest":
		_draw_chest(c)
		return
	if _talk.button_kind == "sleep":
		_draw_moon(c)
		return
	if _talk.button_kind == "push":
		ok = _talk.button_ok_for(player)
		_batch.draw_circle(c, 26, Color(0.839, 0.788, 0.659, 0.96) if ok else Color(0.729, 0.698, 0.627, 0.9))
	else:
		_batch.draw_circle(c, 26, Color(0.902, 0.745, 0.353, 0.95))
	_batch.draw_arc(c, 26, 0, TAU, 32, INK, 3.5)
	var lab := "Push" if _talk.button_kind == "push" else "Talk"
	_batch.draw_string(ThemeDB.fallback_font, c + Vector2(-26, 5), lab, HORIZONTAL_ALIGNMENT_CENTER, 52, 14, INK if ok else Color(INK, 0.5))

func _draw_crystal(c: Vector2) -> void:
	_batch.draw_circle(c, 26, Color(0.588, 0.769, 0.941, 0.96))
	_batch.draw_arc(c, 26, 0, TAU, 32, INK, 3.5)
	var o := c + Vector2(0, 1)
	_batch.draw_colored_polygon(PackedVector2Array([o + Vector2(-9, 10), o + Vector2(9, 10), o + Vector2(6, 5), o + Vector2(-6, 5)]), Color("b08a4a"))
	_batch.draw_circle(o + Vector2(0, -3), 9, Color("4d63b8"))
	_batch.draw_circle(o + Vector2(-1, -4), 6, Color("9cc8f2"))
	_batch.draw_arc(o + Vector2(0, -3), 9, 0, TAU, 20, INK, 2.0)
	_batch.draw_circle(o + Vector2(-3, -6), 2, Color.WHITE)

func _draw_lock() -> void:
	var c := _lock_center()
	var r := 19.0
	_batch.draw_circle(c, r + 3.0, INK)
	_batch.draw_circle(c, r, Color("e8b23a") if LockOn.is_on() else Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.9))
	_batch.draw_arc(c, r * 0.5, 0, TAU, 24, INK, 2.4)
	for k in 4:
		var u := Vector2.from_angle(k * PI / 2.0)
		_batch.draw_line(c + u * r * 0.28, c + u * r * 0.78, INK, 2.4)
	_batch.draw_circle(c, 2.2, INK)

func _draw_enchant(c: Vector2) -> void:
	_batch.draw_circle(c, 26, Color(206 / 255.0, 196 / 255.0, 240 / 255.0, 0.96))
	_batch.draw_arc(c, 26, 0, TAU, 32, INK, 3.5)
	var o := c + Vector2(0, 2)
	var top := PackedVector2Array([o + Vector2(-14, 4), o + Vector2(-10, -6), o + Vector2(10, -6), o + Vector2(14, 4)])
	_batch.draw_colored_polygon(top, Color("9a7048"))
	top.append(top[0])
	_batch.draw_polyline(top, INK, 1.6)
	var stone := Transform2D(0.3, o + Vector2(0, -10)) * SkelArt.ell_pts(0, 0, 6, 4.4)
	_batch.draw_colored_polygon(stone, Color("8f8a7f"))
	stone.append(stone[0])
	_batch.draw_polyline(stone, INK, 2.0)
	_batch.draw_polyline(PackedVector2Array([o + Vector2(-3, -9), o + Vector2(0, -13), o + Vector2(3, -9)]), Color("b69cff"), 2.0)

func _draw_chest(c: Vector2) -> void:
	_batch.draw_circle(c, 26, Color(0.769, 0.714, 0.941, 0.96))
	_batch.draw_arc(c, 26, 0, TAU, 32, INK, 3.5)
	var o := c + Vector2(0, 2)
	for part in [[[-11, 0], [11, 0], [11, -9], [-11, -9], "8f6b45"], [[-12, -9], [12, -9], [10, -15], [-10, -15], "a07a50"]]:
		var pts := PackedVector2Array()
		for i in 4:
			pts.append(o + Vector2(part[i][0], part[i][1]))
		_batch.draw_colored_polygon(pts, Color(part[4]))
		pts.append(pts[0])
		_batch.draw_polyline(pts, INK, 1.6)
	_batch.draw_rect(Rect2(o.x - 2, o.y - 11, 4, 5), Color("c9a24a"))
	for s in [Vector2(-12, -20), Vector2(13, -19), Vector2(0, -24)]:
		_batch.draw_colored_polygon(PackedVector2Array([o + s + Vector2(0, -4), o + s + Vector2(1.4, 0), o + s + Vector2(0, 4), o + s + Vector2(-1.4, 0)]), Color("6a4fc0"))

func _draw_moon(c: Vector2) -> void:
	_batch.draw_circle(c, 26, Color("464f82"))
	_batch.draw_arc(c, 26, 0, TAU, 32, INK, 3.5)
	_batch.draw_circle(c + Vector2(-2, 0), 11, Color("fff1bf"))
	_batch.draw_circle(c + Vector2(4, -4), 9, Color("464f82"))

func _dash_center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("dash", Vector2(s.x - 132, s.y - 40), s)  # web: bD() = {x:W-132, y:H-40, r:30}

func _input(e: InputEvent) -> void:
	var pos := Vector2.ZERO
	var down := false
	var id := -2
	if player and player.charge.on and _finger != -1 and ((e is InputEventScreenDrag and e.index == _finger) or (e is InputEventMouseMotion and _finger == 99)):
		player.charge.drag(e.position - _btn_center())
		return
	if e is InputEventScreenTouch:
		pos = e.position
		down = e.pressed
		id = e.index
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
		pos = e.position
		down = e.pressed
		id = 99
	else:
		return
	if down and _talk != null and player and pos.distance_to(_talk_center()) < 26.0 * Mobile.ui_k() + 12.0:
		player.request_interact()
		get_viewport().set_input_as_handled()
		return
	if down and player and pos.distance_to(_lock_center()) < 19.0 * ControlLayout.size_scale() + 6.0:
		LockOn.toggle()
		queue_redraw()
		get_viewport().set_input_as_handled()
		return
	var da := pos.distance_to(_btn_center())
	var dd := pos.distance_to(_dash_center())
	# web hit(): distance < r + 12; the nearest button wins
	var on_attack := da < 38.0 * ControlLayout.size_scale() + 12.0
	var on_dash := dd < 30.0 * ControlLayout.size_scale() + 12.0
	if down and (on_attack or on_dash):
		if on_dash and (not on_attack or dd < da):
			_dash_finger = id
			if player:
				player.request_dash()
		else:
			_finger = id
			if player:
				player.charge.press()   # the attack goes out on release
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif not down and id == _finger:
		_finger = -1
		if player:
			player.charge.release()
		queue_redraw()
	elif not down and id == _dash_finger:
		_dash_finger = -1
		queue_redraw()

func fade() -> void:
	_fade = 1.0

## Web toast(): short message at the top for 3.5 s.
func toast(s: String) -> void:
	_toast = s
	_toast_t = 3.5

func _process(dt: float) -> void:
	_toast_t -= dt
	_fade -= dt * 2.0
	if _fps_log:
		_fps_t += dt
		if _fps_t >= 1.0:
			_fps_t = 0.0
			print("FPS ", Engine.get_frames_per_second(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " proc_ms ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1), " phys_ms ", snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.1))
	if Engine.get_process_frames() % 3 == 0 or (_talk != null and not is_instance_valid(_talk)):   # a search over everything you can talk to; a few times a second is enough
		_talk = Interact.pick(get_tree(), player) if player else null
	_repaint_if_changed()

## Painted again only while something moves or after something changed (and twice a second, to be safe).
func _repaint_if_changed() -> void:
	if player == null:
		return
	var st: PlayerState = player.state
	var moving := _talk != null or _toast_t > 0.0 or _fade > 0.0 or st.hp <= st.max_hp * 0.3 or ghost > float(st.hp) / st.max_hp + 0.001
	var size_now := get_viewport_rect().size
	var now := Vector4i(int(st.hp * 10), int(st.max_hp), int(_finger != -1) + 2 * int(_dash_finger != -1) + 4 * int(LockOn.is_on()), int(size_now.x) * 8192 + int(size_now.y))
	if moving or _moving or now != _shown or Engine.get_process_frames() % 30 == 0:
		_shown = now
		queue_redraw()
	_moving = moving

var _boxes := {}   # made once: color + corner -> StyleBoxFlat

func _box(col: Color, radius: int) -> StyleBoxFlat:
	var key := [col.to_rgba32(), radius]
	if not _boxes.has(key):
		var b := StyleBoxFlat.new()
		b.bg_color = col
		b.set_corner_radius_all(radius)
		_boxes[key] = b
	return _boxes[key]

func _bar(x: float, y: float, w: float, h: float, f: float, col: Color, gh: float) -> void:
	_batch.draw_style_box(_box(INK, int((h + 6) / 2)), Rect2(x - 3, y - 3, w + 6, h + 6))
	_batch.draw_style_box(_box(Color("4a3650"), int(h / 2)), Rect2(x, y, w, h))
	if gh > f:
		_batch.draw_style_box(_box(Color("f3e8c6"), int(h / 2)), Rect2(x, y, w * gh, h))
	if f > 0.0:
		_batch.draw_style_box(_box(col, int(h / 2)), Rect2(x, y, maxf(w * f, h), h))

func _paint() -> void:
	if player == null:
		return
	var st: PlayerState = player.state
	var f := clampf(float(st.hp) / st.max_hp, 0.0, 1.0)
	ghost = maxf(f, ghost - 0.004) if ghost > f else f
	var low := f <= 0.3 and st.hp > 0
	var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 160.0) if low else 1.0
	_bar(30, 18, 170, 16, f, Color(0.9, 0.235 * pulse, 0.196) if low else Color("cf4b3a"), ghost)
	if GameFlow.editor:   # web: "EDITOR MODE" under the health bar
		var tf := ThemeDB.fallback_font
		_batch.draw_string_outline(tf, Vector2(30, 77), "EDITOR MODE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, INK)
		_batch.draw_string(tf, Vector2(30, 77), "EDITOR MODE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("8fd3df"))
	# attack button
	var c := _btn_center()
	var pressed := _finger != -1
	ControlLayout.scale_around(_batch, c)
	_batch.draw_circle(c, 38, Color(1, 1, 1, 0.28 if pressed else 0.14))
	_batch.draw_arc(c, 38, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.5)
	_batch.draw_string(ThemeDB.fallback_font, c + Vector2(-30, 5), "Attack", HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color(1, 1, 1, 0.8))
	ControlLayout.scale_around(_batch, _lock_center())
	_draw_lock()
	var dc := _dash_center()
	var dp := _dash_finger != -1
	ControlLayout.scale_around(_batch, dc)
	_batch.draw_circle(dc, 30, Color(0.49, 0.41, 0.63, 0.55 if dp else 0.35))
	_batch.draw_arc(dc, 30, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.5)
	_batch.draw_string(ThemeDB.fallback_font, dc + Vector2(-30, 5), "Dash", HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color(1, 1, 1, 0.8))
	_batch.draw_set_transform(Vector2.ZERO)
	if _talk != null:
		_draw_talk()
		_batch.draw_set_transform(Vector2.ZERO)
	if _toast_t > 0.0:
		var vs := get_viewport_rect().size
		_batch.draw_string(ThemeDB.fallback_font, Vector2(0, 70), _toast, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 18, Color(1, 0.97, 0.86, clampf(_toast_t, 0.0, 1.0)))
	if _fade > 0.0:
		_batch.draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.07, 0.05, 0.04, minf(1.0, _fade)))
	if st.hp <= 0:
		var s := get_viewport_rect().size
		_batch.draw_rect(Rect2(Vector2.ZERO, s), Color(0.18, 0.14, 0.09, 0.45))
		_batch.draw_string(ThemeDB.fallback_font, Vector2(0, s.y / 2 + 12), "You fell...", HORIZONTAL_ALIGNMENT_CENTER, s.x, 34, Color("f3e8c6"))
