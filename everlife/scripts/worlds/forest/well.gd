class_name Well
extends Node2D
## An old stone well in Lostgreen (world expansion): empty until the rain fills it, then it stays full.
## Nothing else is made of it yet. Painted only when its water changes.

const INK := Color("2e2418")
const STONE := Color("9a9586")
const WOOD := Color("7a5636")
const R := 30.0
const TILT := 0.6

var story: StoryState
var _full := false

func _ready() -> void:
	var at: Dictionary = GameData.of("weather")["well"]
	position = Vector2(at["x"], at["y"])
	add_to_group("wells")
	var body := StaticBody2D.new()
	body.add_child(Shapes.ellipse(R + 4.0, (R + 4.0) * TILT, 16))
	add_child(body)
	_full = story.well_full

func _process(_dt: float) -> void:
	if story.well_full != _full:
		_full = story.well_full
		queue_redraw()

func _oval(b: DrawBatch, c: Vector2, rx: float, col: Color, ink := 2.5) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * rx * TILT))
	b.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	b.draw_polyline(pts, INK, ink, true)

func _draw() -> void:
	var b := DrawBatch.new(self)
	b.round_caps = true
	_oval(b, Vector2(0, 4), R + 8.0, Color(0.18, 0.14, 0.09, 0.22), 0.1)
	# posts behind the rim
	for x in [-R, R]:
		b.draw_line(Vector2(x, -8), Vector2(x, -66), INK, 9.0, true)
		b.draw_line(Vector2(x, -8), Vector2(x, -66), WOOD, 5.0, true)
	# the round wall
	var wall := PackedVector2Array()
	for i in 13:
		var a := PI * i / 12.0
		wall.append(Vector2(cos(a) * R, sin(a) * R * TILT))
	for i in 13:
		var a := PI * (12 - i) / 12.0
		wall.append(Vector2(cos(a) * R, sin(a) * R * TILT - 20.0))
	b.draw_colored_polygon(wall, STONE)
	wall.append(wall[0])
	b.draw_polyline(wall, INK, 2.5, true)
	for k in 5:
		var a := PI * (k + 0.5) / 5.0
		var p := Vector2(cos(a) * R, sin(a) * R * TILT - 10.0)
		b.draw_line(p + Vector2(-5, 0), p + Vector2(5, 1), Color(INK, 0.5), 1.6, true)
	_oval(b, Vector2(0, -20), R, Color("b4ae9c"))
	_oval(b, Vector2(0, -20), R - 8.0, Color("15100b"))
	if _full:
		_oval(b, Vector2(0, -18), R - 9.5, Color("4f86b8"), 1.2)
		b.draw_line(Vector2(-12, -20), Vector2(-2, -22), Color(0.85, 0.93, 1.0, 0.9), 2.2, true)
		b.draw_line(Vector2(4, -15), Vector2(11, -16), Color(0.85, 0.93, 1.0, 0.7), 1.8, true)
	# little roof
	var roof := PackedVector2Array([Vector2(-R - 10, -62), Vector2(0, -86), Vector2(R + 10, -62)])
	b.draw_colored_polygon(roof, Color("8a4a34"))
	roof.append(roof[0])
	b.draw_polyline(roof, INK, 2.5, true)
	b.draw_line(Vector2(-R, -56), Vector2(R, -56), INK, 6.0, true)
	b.draw_line(Vector2(-R, -56), Vector2(R, -56), WOOD, 3.0, true)
	b.draw_line(Vector2(0, -56), Vector2(0, -40), Color("c9b48a"), 1.6, true)
	b.flush()
