class_name DistortionRing
extends Node2D
## The ring of Feid Distortion on the ground around the player (web fwDrawDist).

const TILT := 0.78

var passives: FeidPassives

func _ready() -> void:
	top_level = true
	z_index = -4

func _physics_process(_dt: float) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON   # glides with the player
	visible = passives.distorting
	if visible:
		global_position = passives.feid.player.global_position

func _process(_dt: float) -> void:
	if visible:
		queue_redraw()

var _batch: Object = self   # see DrawBatch

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var R := passives.radius()
	var a := passives.ring_alpha()
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	_batch.draw_circle(Vector2.ZERO, R * 0.92, Color(120 / 255.0, 110 / 255.0, 230 / 255.0, 0.07 * a))
	var pts := PackedVector2Array()
	for i in 49:
		var an := i / 48.0 * TAU
		var r := R * (1.0 + 0.025 * sin(an * 6.0 + t * 3.0))
		pts.append(Vector2(cos(an), sin(an)) * r)
	_batch.draw_polyline(pts, Color(190 / 255.0, 175 / 255.0, 1.0, 0.5 * a), 2.0, true)
	for k in 20:
		var an := TAU * k / 20.0 + t * 0.4
		_batch.draw_arc(Vector2.ZERO, R * 0.72, an, an + 0.12, 4, Color(130 / 255.0, 190 / 255.0, 1.0, 0.3 * a), 2.0)
