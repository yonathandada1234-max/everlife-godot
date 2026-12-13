class_name LayoutEditor
extends Control
## Settings > Controls layout (web LED, drawLayEd): drag the touch buttons, resize them, fix the joystick.

const INK := Color("2e2418")
const CREAM := Color("f3e8c6")
# id, name on the button, radius, where it normally stands (measured from the right and bottom edges)
const ITEMS := [["joy", "Joystick", 70.0], ["atk", "Attack", 38.0], ["dash", "Dash", 30.0], ["ab0", "Ability 1", 24.0],
	["ab1", "Ability 2", 24.0], ["q0", "Food 1", 22.0], ["q1", "Food 2", 22.0], ["lock", "Lock on", 19.0]]

signal done

var _drag := ""
var _sel := ""
var _grab := Vector2.ZERO

func _ready() -> void:
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_changed()

static func normal(id: String, s: Vector2) -> Vector2:
	match id:
		"joy": return Vector2(130, s.y - 130)
		"atk": return Vector2(s.x - 58, s.y - 70)
		"dash": return Vector2(s.x - 132, s.y - 40)
		"ab0": return Vector2(s.x - 140, s.y - 104)
		"ab1": return Vector2(s.x - 196, s.y - 98)
		"q0": return Vector2(s.x - 204, s.y - 34)
		"q1": return Vector2(s.x - 258, s.y - 34)
	return Vector2(s.x - 50, s.y - 140)

func _where(id: String) -> Vector2:
	return ControlLayout.at(id, normal(id, size), size)

func _bar() -> Array:   # web ledBtns()
	var labels := ["Smaller", "Bigger", "Joystick: Fixed" if ControlLayout.jf else "Joystick: Free", "Reset", "Done"]
	var widths := [84.0, 84.0, 150.0, 74.0, 74.0]
	var x := size.x / 2.0 - (466.0 + 4 * 8.0) / 2.0
	var out := []
	for i in 5:
		out.append([labels[i], Rect2(x, 12, widths[i], 38)])
		x += widths[i] + 8.0
	return out

func _changed() -> void:
	queue_redraw()
	get_tree().call_group("layout_users", "queue_redraw")

func _press(at: Vector2) -> void:
	var bar := _bar()
	for i in bar.size():
		if bar[i][1].has_point(at):
			match i:
				0: ControlLayout.sc = maxf(0.7, snappedf(ControlLayout.sc - 0.1, 0.01))
				1: ControlLayout.sc = minf(1.5, snappedf(ControlLayout.sc + 0.1, 0.01))
				2: ControlLayout.jf = not ControlLayout.jf
				3: ControlLayout.reset()
				4: done.emit()
			Snd.play("click")
			ControlLayout.save()
			_changed()
			return
	var best := ""
	var near := 1.0e9
	for item in ITEMS:
		var d := at.distance_to(_where(item[0]))
		if d < item[2] * ControlLayout.size_scale() + 16.0 and d < near:
			near = d
			best = item[0]
	if best != "":
		_drag = best
		_sel = best
		_grab = _where(best) - at
		if best == "joy":
			ControlLayout.jf = true
		_changed()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:   # touch arrives as the mouse too
		if e.pressed:
			_press(e.position)
		else:
			_drag = ""
			ControlLayout.save()
	elif e is InputEventMouseMotion and _drag != "":
		var to: Vector2 = e.position + _grab
		ControlLayout.p[_drag] = [clampf(to.x, 30.0, size.x - 30.0) / size.x, clampf(to.y, 60.0, size.y - 30.0) / size.y]
		_changed()

func _text(at: Vector2, s: String, px: int, col: Color, outline := 0) -> void:
	var f := MenuStyle.FONT_TEXT
	var from := at + Vector2(-200, px * 0.36)
	if outline > 0:
		draw_string_outline(f, from, s, HORIZONTAL_ALIGNMENT_CENTER, 400, px, outline, INK)
	draw_string(f, from, s, HORIZONTAL_ALIGNMENT_CENTER, 400, px, col)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(20 / 255.0, 16 / 255.0, 10 / 255.0, 0.45))
	var order := ITEMS.filter(func(i): return i[0] != _sel) + ITEMS.filter(func(i): return i[0] == _sel)
	for item in order:
		var id: String = item[0]
		var c := _where(id)
		var r: float = item[2] * ControlLayout.size_scale()
		var col := Color(CREAM, 0.85)
		if id == "atk":
			col = Color(210 / 255.0, 100 / 255.0, 70 / 255.0, 0.92)
		elif id == "dash":
			col = Color(126 / 255.0, 104 / 255.0, 160 / 255.0, 0.94)
		elif id == "joy":
			col = Color(CREAM, 0.35 if ControlLayout.jf else 0.19)
		elif id.begins_with("ab"):
			col = Color(196 / 255.0, 232 / 255.0, 242 / 255.0, 0.85)
		draw_circle(c, r, col)
		if _sel == id:
			draw_arc(c, r, 0, TAU, 48, Color("ffd76a"), 4.0, true)
		else:
			for k in 14:
				draw_arc(c, r, TAU * k / 14.0, TAU * (k + 0.6) / 14.0, 5, CREAM, 2.5, true)
		if id == "joy":
			draw_circle(c, 28.0 * ControlLayout.size_scale(), Color(CREAM, 0.8))
		var px := 16
		var wide: float = MenuStyle.FONT_TEXT.get_string_size(item[1], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		_text(c, item[1], int(clampf(px * r * 1.75 / wide, 9.0, 16.0)), Color("fff7dc"), 4)
	for i in 5:
		var b: Array = _bar()[i]
		var box := StyleBoxFlat.new()
		box.bg_color = Color("d9a441") if i == 4 else CREAM
		box.border_color = INK
		box.set_border_width_all(2)
		box.set_corner_radius_all(10)
		draw_style_box(box, b[1])
		_text(b[1].get_center(), b[0], 18, INK)
	_text(Vector2(size.x / 2.0, 70), "Drag the buttons to move them", 15, Color("fff7dc"), 4)
