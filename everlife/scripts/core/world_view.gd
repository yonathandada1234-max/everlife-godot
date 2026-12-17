class_name WorldView
extends TextureRect
## Shows the world, which is drawn in its own SubViewport (child "View"). The world keeps the screen's
## size in game units, but its pixel count follows Settings > Quality, while the HUD and menus stay at
## the screen's full sharpness. A phone with a dense screen can then draw the world with fewer pixels.

@onready var view: SubViewport = $View

func _ready() -> void:
	add_to_group("quality_users")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stretch_mode = TextureRect.STRETCH_SCALE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.audio_listener_enable_2d = true
	view.size_2d_override_stretch = true
	texture = view.get_texture()
	get_viewport().size_changed.connect(apply_quality)
	apply_quality()

## Pixels of the world for each screen pixel, along one side.
static func pixel_share(level: String, screen_px_height: float) -> float:
	var low := clampf(648.0 / maxf(screen_px_height, 1.0), 0.3, 1.0)
	match level:
		"low": return low
		"medium": return (1.0 + low) * 0.5
	return 1.0

func apply_quality() -> void:
	var logical := get_viewport().get_visible_rect().size
	var screen_px := logical * get_viewport().get_final_transform().get_scale()
	var k := pixel_share(QualitySettings.level(), screen_px.y)
	view.size = Vector2i(maxi(1, roundi(screen_px.x * k)), maxi(1, roundi(screen_px.y * k)))
	view.size_2d_override = Vector2i(roundi(logical.x), roundi(logical.y))
	DrawBatch.smooth = QualitySettings.level() != "low"
