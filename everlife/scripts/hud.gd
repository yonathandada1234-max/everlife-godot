class_name Hud
extends Control
## HUD for ONE local player: HP bar (web drawHP/bar), attack button (bottom-right), "You fell..." text.

@export var player_path: NodePath
var player: Node
var ghost := 1.0
var _finger := -1
const INK := Color("2e2418")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	player = get_node_or_null(player_path)

func _btn_center() -> Vector2:
	var s := get_viewport_rect().size
	return Vector2(s.x - 58, s.y - 70)  # web: bA() = {x:W-58, y:H-70, r:38}

func _input(e: InputEvent) -> void:
	var pos := Vector2.ZERO
	var down := false
	var id := -2
	if e is InputEventScreenTouch:
		pos = e.position
		down = e.pressed
		id = e.index
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pos = e.position
		down = e.pressed
		id = 99
	else:
		return
	if down and pos.distance_to(_btn_center()) <= 38.0 * 1.3:
		_finger = id
		if player:
			player.request_attack()
		queue_redraw()
		get_viewport().set_input_as_handled()
	elif not down and id == _finger:
		_finger = -1
		queue_redraw()

func _process(_dt: float) -> void:
	queue_redraw()

func _bar(x: float, y: float, w: float, h: float, f: float, col: Color, gh: float) -> void:
	var frame := StyleBoxFlat.new()
	frame.bg_color = INK
	frame.set_corner_radius_all(int((h + 6) / 2))
	draw_style_box(frame, Rect2(x - 3, y - 3, w + 6, h + 6))
	var back := StyleBoxFlat.new()
	back.bg_color = Color("4a3650")
	back.set_corner_radius_all(int(h / 2))
	draw_style_box(back, Rect2(x, y, w, h))
	if gh > f:
		var g := StyleBoxFlat.new()
		g.bg_color = Color("f3e8c6")
		g.set_corner_radius_all(int(h / 2))
		draw_style_box(g, Rect2(x, y, w * gh, h))
	if f > 0.0:
		var fill := StyleBoxFlat.new()
		fill.bg_color = col
		fill.set_corner_radius_all(int(h / 2))
		draw_style_box(fill, Rect2(x, y, maxf(w * f, h), h))

func _draw() -> void:
	if player == null:
		return
	var st: PlayerState = player.state
	var f := clampf(float(st.hp) / st.max_hp, 0.0, 1.0)
	ghost = maxf(f, ghost - 0.004) if ghost > f else f
	var low := f <= 0.3 and st.hp > 0
	var pulse := 0.75 + 0.25 * sin(Time.get_ticks_msec() / 160.0) if low else 1.0
	_bar(30, 18, 170, 16, f, Color(0.9, 0.235 * pulse, 0.196) if low else Color("cf4b3a"), ghost)
	# attack button
	var c := _btn_center()
	var pressed := _finger != -1
	draw_circle(c, 38, Color(1, 1, 1, 0.28 if pressed else 0.14))
	draw_arc(c, 38, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.5)
	draw_string(ThemeDB.fallback_font, c + Vector2(-30, 5), "Attack", HORIZONTAL_ALIGNMENT_CENTER, 60, 14, Color(1, 1, 1, 0.8))
	if st.hp <= 0:
		var s := get_viewport_rect().size
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.18, 0.14, 0.09, 0.45))
		draw_string(ThemeDB.fallback_font, Vector2(0, s.y / 2 + 12), "You fell...", HORIZONTAL_ALIGNMENT_CENTER, s.x, 34, Color("f3e8c6"))
