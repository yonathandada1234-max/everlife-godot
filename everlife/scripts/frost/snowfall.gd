class_name Snowfall
extends CanvasLayer
## Falling snow over the screen while this device's player is in Frostmore (web drawSnow): 150 flakes
## that drift with the wind and slide as the view moves. All of them in one draw call.

const COUNT := 150

var wind: Wind
var _flakes: Array = []
var _cam := Vector2.INF
var _zoom := 1.0
var _sheet := Node2D.new()
var _hex := SkelArt.ell_pts(0, 0, 1, 1, 8)

func _ready() -> void:
	layer = 0   # over the world, under the buttons
	add_child(_sheet)
	_sheet.draw.connect(_draw_flakes)

func _process(dt: float) -> void:
	var p := get_tree().get_first_node_in_group("players") as Node2D
	visible = p != null and Frostmore.inside(p.global_position)
	if not visible:
		_cam = Vector2.INF
		return
	var size := get_viewport().get_visible_rect().size
	var cam: Camera2D = p.get_node("Camera2D")
	_zoom = cam.zoom.x   # the web counts in its own pixels
	var at := cam.get_screen_center_position()
	while _flakes.size() < COUNT:
		_flakes.append([Vector2(randf() * size.x, randf() * size.y), .35 + randf() * .9, randf() * 6.0])
	var moved := Vector2.ZERO if _cam == Vector2.INF else (at - _cam) * _zoom
	_cam = at
	var now := Time.get_ticks_msec() / 1000.0
	for f in _flakes:
		var q: Vector2 = f[0]
		var z: float = f[1]
		if not get_tree().paused:
			q.y += (20.0 + 36.0 * z) * dt * _zoom
			q.x += (sin(now * .8 + f[2]) * 12.0 + (6.0 + wind.strength * 55.0)) * z * dt * _zoom
		q -= moved * z * .7
		if q.y > size.y + 6.0:
			q = Vector2(randf() * size.x, -6.0)
		elif q.y < -6.0:
			q.y = size.y + 6.0
		q.x = wrapf(q.x, -6.0, size.x + 6.0)
		f[0] = q
	_sheet.queue_redraw()

func _draw_flakes() -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for f in _flakes:
		var r: float = (.9 + f[1] * 1.9) * _zoom
		var col := Color(1, 1, 1, minf(1.0, .45 + .45 * f[1]))
		var base := pts.size()
		for h in _hex:
			pts.append(f[0] + h * r)
			cols.append(col)
		for i in range(1, _hex.size() - 1):
			idx.append_array([base, base + i, base + i + 1])
	if not idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(_sheet.get_canvas_item(), idx, pts, cols)
