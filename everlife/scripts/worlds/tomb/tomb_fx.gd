class_name TombFx
extends Node2D
## The darkness of the tomb around this device's player, and the light that leaves the sarcophagus and
## enters them (web drawTombDark, the travelling light in drawTombStone).

const TILT := 0.78

var tomb: Node   # the Tomb
var _dark := Sprite2D.new()

func _ready() -> void:
	z_index = 2000
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.11, 0.5, 1.0])
	var clear := Color(8 / 255.0, 6 / 255.0, 4 / 255.0, 0.0)
	g.colors = PackedColorArray([clear, clear, Color(clear, 0.72), Color(clear, 0.72)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	_dark.texture = tex
	_dark.visible = false
	add_child(_dark)

func _physics_process(_dt: float) -> void:
	_dark.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON   # the dark follows the player smoothly
	var p := get_tree().get_first_node_in_group("players") as Node2D
	var on := p != null and Tomb.inside(p.global_position)
	_dark.visible = on
	if on:
		var cam: Camera2D = p.get_node("Camera2D")
		var view := get_viewport().get_visible_rect().size / cam.zoom
		var r := maxf(view.x, view.y) * 0.75
		_dark.position = p.global_position + Vector2(0, -30)
		_dark.scale = Vector2.ONE * (r * 2.0 / 128.0)

var _was := false

func _process(_dt: float) -> void:
	var on: bool = tomb.event_time() > 1.8
	if on or _was:
		queue_redraw()
	_was = on

func _light(at: Vector2, r: float, col: Color) -> void:
	for i in 6:
		_batch.draw_circle(at, r * (1.0 - i / 6.0), Color(col, col.a / 3.0))

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ev: float = tomb.event_time()
	var p: Node2D = tomb.event_player()
	if ev <= 1.8 or p == null:
		return
	var chest := p.global_position + Vector2(0, -34)
	if ev < 4.3:
		var k := minf(1.0, (ev - 1.8) / 2.2)
		var e := k * k * (3.0 - 2.0 * k)
		var from := Tomb.STONE + Vector2(0, -70)
		var mid := Vector2((from.x + chest.x) / 2.0, minf(from.y, chest.y) - 140.0)
		var at := from.lerp(mid, e).lerp(mid.lerp(chest, e), e)
		_light(at, 46.0, Color(1, 230 / 255.0, 160 / 255.0, 0.6))
		_batch.draw_circle(at, 9.0, Color(1, 1, 240 / 255.0, 0.95))
	if ev >= 4.2 and ev < 6.0:
		var k := maxf(0.0, 1.0 - (ev - 4.2) / 1.8)
		_light(chest, 90.0, Color(1, 248 / 255.0, 215 / 255.0, 0.85 * k))
		var r := 30.0 + (1.0 - k) * 60.0
		var ring := SkelArt.ell_pts(p.global_position.x, p.global_position.y, r, r * TILT * 0.5)
		ring.append(ring[0])
		_batch.draw_polyline(ring, Color(1, 236 / 255.0, 170 / 255.0, 0.8 * k), 3.0)
