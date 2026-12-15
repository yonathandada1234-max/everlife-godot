class_name FloatText
extends Node2D
## Rising number/text over the world (web "nums"): "+14 XP".
## Finished ones wait hidden and are used again (no node is made or freed on every hit).

const DIGITS := "0123456789+-% XPManaLvlUp!"   # drawn once while the game loads, so the first hit has them ready

static var _free: Array[FloatText] = []

var text := ""
var color := Color.WHITE
var height := 80.0
var life := 1.0

static func spawn(parent: Node, pos: Vector2, z: float, s: String, col: Color, t: float) -> void:
	var f: FloatText = null
	while not _free.is_empty() and f == null:
		var q: FloatText = _free.pop_back()
		if is_instance_valid(q) and q.get_parent() == parent:
			f = q
	if f == null:
		f = FloatText.new()
		f.z_index = 2200   # over the dark of the cave
		parent.add_child(f)
	f.text = s
	f.color = col
	f.height = z
	f.life = t
	f.position = pos
	f.visible = true
	f.set_process(true)
	f.queue_redraw()

## Glyphs and outline ready before the first fight (the loading screen hides it).
static func warm(parent: Node, pos: Vector2) -> void:
	spawn(parent, pos, 80.0, DIGITS, Color(1, 1, 1, 0.02), 0.05)

func _process(dt: float) -> void:
	life -= dt
	height += 50.0 * dt   # web: q.z+=50*dt
	if life <= 0.0:
		visible = false
		set_process(false)
		_free.append(self)
		return
	queue_redraw()

func _draw() -> void:
	var font: Font = MenuStyle.FONT_TEXT   # web: 21px Patrick Hand, popping in
	var grow := 1.0 + maxf(0.0, life - 0.65) * 2.2
	var a := clampf(life * 2.5, 0.0, 1.0) * color.a
	draw_set_transform(Vector2(0, -height), 0, Vector2(grow, grow))
	var at := Vector2(-80, (font.get_ascent(21) - font.get_descent(21)) / 2.0)
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 160, 21, 4, Color(0.18, 0.14, 0.09, a))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 160, 21, Color(color, a))
