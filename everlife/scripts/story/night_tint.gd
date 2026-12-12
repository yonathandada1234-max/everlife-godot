class_name NightTint
extends Node2D
## The dark blue of the night over the forest (web rgba(20,24,62, nightF*.42)). Not indoors.

func _ready() -> void:
	z_index = 3000   # over the world, under the interface

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	if DayNight.night <= 0.0:
		return
	var view := ViewUtil.visible_rect(self)
	if House.inside(view.get_center()):
		return
	draw_rect(view.grow(60.0), Color(20 / 255.0, 24 / 255.0, 62 / 255.0, DayNight.night * 0.42))
