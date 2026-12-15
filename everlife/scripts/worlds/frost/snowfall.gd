class_name Snowfall
extends CanvasLayer
## Falling snow over the screen while this device's player is in Frostmore (web drawSnow): 150 flakes
## that drift with the wind and slide as the view moves. All of them in one draw call.

const COUNT := 150

var wind: Wind
var _flakes: Array = []
var _cam := Vector2.INF
var _zoom := 1.0
var _dots := MultiMesh.new()

func _ready() -> void:
	layer = 0   # over the world, under the buttons
	var brush := MeshBrush.new()
	brush.ell(0, 0, 1, 1, Color.WHITE, 8)
	_dots.use_colors = true
	_dots.mesh = brush.mesh()
	_dots.instance_count = COUNT
	var sheet := MultiMeshInstance2D.new()
	sheet.multimesh = _dots
	add_child(sheet)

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
		var z := .35 + randf() * .9
		_dots.set_instance_color(_flakes.size(), Color(1, 1, 1, minf(1.0, .45 + .45 * z)))
		_flakes.append([Vector2(randf() * size.x, randf() * size.y), z, randf() * 6.0])
	var moved := Vector2.ZERO if _cam == Vector2.INF else (at - _cam) * _zoom
	_cam = at
	var now := Time.get_ticks_msec() / 1000.0
	for i in COUNT:
		var f: Array = _flakes[i]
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
		var r: float = (.9 + z * 1.9) * _zoom
		_dots.set_instance_transform_2d(i, Transform2D(Vector2(r, 0), Vector2(0, r), q))
