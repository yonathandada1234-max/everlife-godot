extends Node2D
## Small test map with walls (static collision + simple drawing).

const SIZE := Rect2(0, 0, 1600, 1000)
const WALLS: Array[Rect2] = [
	Rect2(0, 0, 1600, 40), Rect2(0, 960, 1600, 40), Rect2(0, 0, 40, 1000), Rect2(1560, 0, 40, 1000),
	Rect2(400, 200, 40, 400), Rect2(400, 200, 400, 40), Rect2(900, 400, 300, 40),
	Rect2(900, 400, 40, 400), Rect2(1250, 650, 200, 200), Rect2(500, 750, 300, 60),
]

func _ready() -> void:
	for r in WALLS:
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		cs.shape = shape
		body.position = r.position + r.size / 2.0
		body.add_child(cs)
		add_child(body)

func _draw() -> void:
	draw_rect(SIZE, Color("6b8f4e"))
	for x in range(0, 1600, 100):
		draw_line(Vector2(x, 0), Vector2(x, 1000), Color(0, 0, 0, 0.06))
	for y in range(0, 1000, 100):
		draw_line(Vector2(0, y), Vector2(1600, y), Color(0, 0, 0, 0.06))
	for r in WALLS:
		draw_rect(r, Color("5a4a3a"))
		draw_rect(r, Color("2e2418"), false, 2.0)
