class_name FireGlow
extends Sprite2D
## The warm light around a fire at night (web fireGlow), added on top of the dark.

static var _tex: GradientTexture2D

func _ready() -> void:
	if _tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1.0, 170 / 255.0, 80 / 255.0, 0.34), Color(240 / 255.0, 120 / 255.0, 50 / 255.0, 0.14), Color(240 / 255.0, 120 / 255.0, 50 / 255.0, 0.0)])
		_tex = GradientTexture2D.new()
		_tex.gradient = g
		_tex.fill = GradientTexture2D.FILL_RADIAL
		_tex.fill_from = Vector2(0.5, 0.5)
		_tex.fill_to = Vector2(1.0, 0.5)
		_tex.width = 128
		_tex.height = 128
	texture = _tex
	position = Vector2(0, -14)
	z_index = 3001   # over the night tint
	z_as_relative = false
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat

func _process(_dt: float) -> void:
	visible = DayNight.night > 0.0
	modulate.a = DayNight.night
	var r := 240.0 * 0.95 + sin(Time.get_ticks_msec() / 1000.0 * 7.0) * 4.0
	scale = Vector2.ONE * (r / 64.0)
