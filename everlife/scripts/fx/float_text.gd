class_name FloatText
extends Node2D
## Rising number/text over the world (web "nums"): "+14 XP".

var text := ""
var color := Color.WHITE
var height := 80.0
var life := 1.0

static func spawn(parent: Node, pos: Vector2, z: float, s: String, col: Color, t: float) -> void:
	var f := FloatText.new()
	f.text = s
	f.color = col
	f.height = z
	f.life = t
	f.position = pos
	f.z_index = 50
	parent.add_child(f)

func _process(dt: float) -> void:
	life -= dt
	height += 50.0 * dt   # web: q.z+=50*dt
	if life <= 0.0:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var at := Vector2(-60, -height)
	var a := clampf(life * 2.0, 0.0, 1.0)
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 120, 15, 4, Color(0.18, 0.14, 0.09, a))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 120, 15, Color(color, a))
